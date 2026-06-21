# SystemAudioInputDevice

SystemAudioInputDevice creates a Core Audio aggregate device that contains a process tap for system audio.

- Requires macOS 14.2 or later

## Install

```bash
curl -fsSL https://github.com/skw398/SystemAudioInputDevice/releases/latest/download/install.sh | sh
```

## Uninstall

```bash
curl -fsSL https://github.com/skw398/SystemAudioInputDevice/releases/latest/download/install.sh | sh -s -- uninstall
```

## Manual Install

Requires Swift 6.3 or later toolchain.

```bash
git clone https://github.com/skw398/SystemAudioInputDevice.git
cd SystemAudioInputDevice
swift run SystemAudioInputDevice install
```

```bash
swift run SystemAudioInputDevice uninstall
```

## License

MIT
