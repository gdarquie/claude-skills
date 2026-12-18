import type { Register } from 'claude-code'

// Keeps the 5 newest sessions in a "récent" sidebar section, titled "1 · " (newest) to "5 · ".
// A session leaving it gets its number stripped and goes back to the section it came from.

const RECENT = 'récent'
const SIZE = 5
const PREFIX = /^\d+ · /
const SIDEBAR = 'ccd_sidebar'
const SESSIONS = 'ccd_session_mgmt'

type Session = {
  sessionId: string
  title: string
  cwd?: string
  isArchived?: boolean
  nestedUnder?: string
  group?: { id: string; name: string } | null
}
type Section = { id: string; kind: string; name: string }
type Origins = Record<string, string>

let running = false
let again = false

export const register: Register = on => {
  // Start of a turn: this session was just written in, so it is the newest.
  on('turn.start', async ($, e, next) => {
    const r = await next(e)
    if (e.agentId === undefined) void run($, false)
    return r
  })
  // End of a turn: the app has had time to title a new session, so number it too.
  on('turn.complete', async ($, e, next) => {
    const r = await next(e)
    if (e.agentId === undefined) void run($, true)
    return r
  })
}

async function run($: any, renameSelf: boolean) {
  if (running) {
    again = true
    return
  }
  running = true
  try {
    do {
      again = false
      await sort($, renameSelf)
    } while (again)
  } catch (err) {
    $.ui.log(`sort-sessions: ${String(err)}`)
  } finally {
    running = false
  }
}

async function call($: any, server: string, tool: string, args: object) {
  const res = await $.mcp.call(server, tool, args)
  const text = (res.content ?? []).filter((b: any) => b.type === 'text').map((b: any) => b.text).join('\n')
  return { text, isError: res.isError === true }
}

async function json<T>($: any, server: string, tool: string, args: object): Promise<T> {
  const { text, isError } = await call($, server, tool, args)
  if (isError) throw new Error(`${tool}: ${text}`)
  return JSON.parse(text) as T
}

// Ids the app refused to move (scheduled task runs nobody wrote in).
function refused(text: string): string[] {
  return [...text.matchAll(/Session "([^"]+)" is a scheduled task run/g)].map(m => m[1] as string)
}

async function move($: any, ids: string[], sectionId: string, stuck: Set<string>) {
  if (ids.length === 0) return
  const { text } = await call($, SIDEBAR, 'move_sessions', { session_ids: ids, section_id: sectionId })
  for (const id of refused(text)) stuck.add(id)
}

async function rename($: any, id: string, title: string) {
  await call($, SESSIONS, 'set_session_title', { session_id: id, title })
}

async function sort($: any, renameSelf: boolean) {
  const sections = await json<Section[]>($, SIDEBAR, 'list_sections', {})
  let recent = sections.find(s => s.kind === 'manual' && s.name.toLowerCase() === RECENT)
  if (!recent) {
    const made = await json<{ id: string }>($, SIDEBAR, 'create_section', { name: RECENT })
    await call($, SIDEBAR, 'set_view', { section_id: made.id, sort_by: 'alpha', ascending: true, group_by: 'none' })
    recent = { id: made.id, kind: 'manual', name: RECENT }
  }
  const recentId = recent.id

  const self = await json<Session>($, SESSIONS, 'get_session', { session_id: 'self' })
  const others = await json<Session[]>($, SESSIONS, 'list_sessions', { limit: 100 })
  const origins: Origins = ((await $.store.get('origins')) as Origins) ?? (await seed($))
  const stuck = new Set<string>(((await $.store.get('stuck')) as string[]) ?? [])

  const eligible = others.filter(s => !s.isArchived && !s.nestedUnder && !stuck.has(s.sessionId))
  const top: Session[] = [self, ...eligible.slice(0, SIZE - 1)]
  const topIds = new Set(top.map(s => s.sessionId))

  // Leaving: in récent but no longer in the top 5.
  const leaving = others.filter(s => s.group?.id === recentId && !topIds.has(s.sessionId))
  const back = new Map<string, string[]>()
  for (const s of leaving) {
    if (PREFIX.test(s.title)) await rename($, s.sessionId, s.title.replace(PREFIX, ''))
    const dest = origins[s.sessionId] ?? guess(s, others, recentId) ?? 'sessions'
    back.set(dest, [...(back.get(dest) ?? []), s.sessionId])
    delete origins[s.sessionId]
  }
  for (const [dest, ids] of back) await move($, ids, dest, stuck)

  // Entering: in the top 5 but not in récent yet. Remember where each came from.
  const entering = top.filter(s => s.group?.id !== recentId)
  for (const s of entering) if (s.group?.id) origins[s.sessionId] = s.group.id
  await move(
    $,
    entering.map(s => (s.sessionId === self.sessionId ? 'self' : s.sessionId)),
    recentId,
    stuck,
  )

  // Number the 5. This session only at turn end, once the app has titled it.
  for (const [i, s] of top.entries()) {
    if (stuck.has(s.sessionId)) continue
    const isSelf = s.sessionId === self.sessionId
    if (isSelf && !renameSelf) continue
    const want = `${i + 1} · ${s.title.replace(PREFIX, '')}`
    if (s.title !== want) await rename($, isSelf ? 'self' : s.sessionId, want)
  }

  await $.store.set('origins', origins)
  await $.store.set('stuck', [...stuck])
}

// No recorded origin: the section most sessions of the same folder are filed in.
function guess(s: Session, all: Session[], recentId: string): string | undefined {
  const counts = new Map<string, number>()
  for (const o of all) {
    const g = o.group?.id
    if (o.cwd === s.cwd && g && g !== recentId) counts.set(g, (counts.get(g) ?? 0) + 1)
  }
  return [...counts.entries()].sort((a, b) => b[1] - a[1])[0]?.[0]
}

// First run: take the origins the sort-sessions skill wrote, if any.
async function seed($: any): Promise<Origins> {
  try {
    return JSON.parse(await $.fs.read('~/.local/state/sort-sessions/origins.json')) as Origins
  } catch {
    return {}
  }
}
