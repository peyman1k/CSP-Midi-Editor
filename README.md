<p align="center"><img src="ios/icons/AppIcon60x60@3x.png" width="120" alt="CSP Midi Editor icon"></p>

# CSP Midi Editor

A touch-friendly MIDI piano roll for iPhone, iPad and desktop browsers that plays on a Yamaha Clavinova CSP and drives its Stream Lights. Built and used with a CSP-170.

### 🎹 [Open the web app](https://peyman1k.github.io/CSP-Midi-Editor/)
### 📱 [Download the latest IPA](https://github.com/peyman1k/CSP-Midi-Editor/releases/latest/download/CSP.Midi.Editor.ipa)

> Unofficial hobby project. Not affiliated with or endorsed by Yamaha. Yamaha, Clavinova, Stream Lights and Smart Pianist are trademarks of their owner.

## Features
- Piano roll: add, move, resize, erase, box select, copy and paste between channels
- Record from the piano, play, pause, stop, seek, loop, 50–100% speed
- Up to 13 channels, General MIDI instruments, mute and solo
- Stream Lights follow the current channel or all channels
- Grid up to 1/32 and triplets, chord tool, scale highlight, velocity lane, quantize, legato, strum, transpose
- Metronome and tap tempo
- MIDI import and export, with right and left hand parts for Smart Pianist notation
- Named projects, English and Persian UI, simple built-in synth when no piano is connected
- Practice mode: playback waits for your notes, with one-hand practice
- Pedal recording and MIDI support, CSP-170 voices
- Project backup and restore
- Two-finger zoom, vertical and horizontal

## Install on iPhone
1. Download the IPA from **Releases** (or the **Actions** artifact).
2. Sideload it with [Sideloadly](https://sideloadly.io) using your Apple ID.
3. Enable **Settings → Privacy & Security → Developer Mode**, then trust your profile in **VPN & Device Management**.

With a free Apple ID the app must be reinstalled every 7 days.

## Connect the piano
Use an Apple Lightning to USB 3 Camera Adapter (on Lightning iPhones) and a USB cable to the piano's **USB TO HOST** port. Close Smart Pianist, then tap ⚙ → **Connect piano** → **Test lights**.

## Run on desktop
Install the Yamaha Steinberg USB Driver (Windows), then:

```bash
cd web
python -m http.server 8000
```

Open http://localhost:8000 in Chrome or Edge and allow MIDI access.

## Build
On macOS with Xcode: `bash scripts/build.sh`. GitHub Actions runs the same script.

**Touch-friendly MIDI piano roll for iPhone and desktop, with Yamaha Clavinova CSP Stream Lights support and recording (unofficial).**


- **Windows, Mac and Android:** open the web app in Chrome (or Edge on desktop) to connect the piano over USB.
- **iPhone and iPad:** install the IPA to connect the piano. The web version works without a piano connection.

## Project layout
| Path | Contents |
|---|---|
| `web/index.html` | The whole editor |
| `ios/main.m` | WKWebView shell and CoreMIDI bridge |
| `ios/icons/` | App icons |
| `scripts/build.sh` | Builds the unsigned IPA |

## Known limitations
Chord data is not kept, drum channel 10 is not imported, and there is no note split/glue yet. Only the CSP-170 has been tested.

## فارسی
ویرایشگر پیانو رول MIDI برای Yamaha CSP با کنترل چراغ‌های پیانو، ضبط، و خروجی سازگار با Smart Pianist. این پروژه غیررسمی است.

## License
MIT
