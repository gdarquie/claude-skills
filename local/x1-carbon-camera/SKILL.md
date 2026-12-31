---
name: x1-carbon-camera
description: ThinkPad X1 Carbon Gen 10 webcam (IPU6 + OV2740, libcamera) on Ubuntu 26.04 - setup, brightness, flicker, colors, Meet/Chrome. Use when camera is dark, too bright, flickers, has odd colors or is missing.
---

# X1 Carbon Gen 10 camera

Stack: in-kernel IPU6 isys + `ov2740` → libcamera 0.7 `simple` pipeline (soft ISP) → PipeWire → browser. Old Intel stack (`v4l2-relayd`, `libcamhal`, `icamerasrc`, `intel-ipu6-dkms`, oem-solutions PPA) purged; never reinstall it.

## Brightness

- AGC disabled (libcamera lacks OV2740 sensor delays → AGC oscillates, growing, ~2-3 s after start). Fixed sensor gain instead.
- `camera-gain <128-1983>` (default 1100, higher = brighter). Applies live, even mid-call. Fixed gain → no flicker.
- Default value: edit `G=${1:-1100}` in `~/.local/bin/camera-gain`.

## Files (all in ~, no sudo)

- `~/.config/libcamera/ipa/simple/ov2740.yaml`: copy of `/usr/share/libcamera/ipa/simple/uncalibrated.yaml` w/o `Agc`, + `Ccm` (ct 6500): `[1.42,-0.35,-0.07, -0.17,1.21,-0.07, -0.19,-0.36,1.59]` (sat ×1.6, less green).
- `~/.config/environment.d/50-libcamera.conf`: `LIBCAMERA_IPA_CONFIG_PATH=<home>/.config/libcamera/ipa`.
- `~/.local/bin/camera-gain`: finds subdev whose `/sys/class/video4linux/v4l-subdev*/name` has `ov2740` → `v4l2-ctl -d /dev/<subdev> -c analogue_gain=$G`.
- `~/.config/systemd/user/camera-gain.service`: oneshot `%h/.local/bin/camera-gain`, `WantedBy=default.target`.

## Requirements

- User in `video` group.
- No systemd linger for user (`loginctl show-user $USER -p Linger` → `no`). Linger starts PipeWire at boot before seat ACLs → libcamera `Permission denied` on `/dev/media0` / `/dev/udmabuf`, never retries.
- Chrome: `chrome://flags/#enable-webrtc-pipewire-camera` enabled. Firefox: `media.webrtc.camera.allow-pipewire` = true.

## Diagnose

- Sources: `wpctl status | grep -A3 Sources` → only `Built-in Front Camera` under Video. Many `ipu6 (V4L2)` → libcamera failed at boot (see linger/groups).
- Errors: `journalctl --user -b -u wireplumber -u pipewire | grep -E 'tuning file|DmaBuf|Permission'`. Both `pipewire` and `wireplumber` must log `Using tuning file .../ov2740.yaml`.
- Env changed → restart all: `systemctl --user restart pipewire pipewire-pulse wireplumber`, then relaunch browser. `pipewire` runs the camera, not only `wireplumber`.
- Gain drifts (`v4l2-ctl -d /dev/v4l-subdev4 -C analogue_gain` changes during stream) → some process still uses default tuning w/ AGC.
- Direct test: `cam -l`; capture `cam -c1 -s width=1280,height=720,pixelformat=RGB888 --capture=300 --file=<dir>/f#.ppm`, check per-frame mean brightness.
- `ov2740 ... Unable to get rectangle` / `PixelArraySize defaulted` warnings: harmless.

## Retire workaround

When libcamera knows OV2740 delays (no `No sensor delays found` warning): re-add `- Agc:` to yaml, `systemctl --user disable camera-gain`, restart PipeWire stack.
