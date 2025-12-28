# Voice Enhancer - Quick Start Guide

A tool that transforms video audio using ElevenLabs AI voices, creating multiple unique variants with customizable effects.

---

## ✨ Features

- **AI Voice Transformation** – Uses ElevenLabs Speech-to-Speech API
- **5 Voice Variants** – Generate multiple versions from one video
- **Speed Adjustments** – Fine-tune playback speed per variant
- **Visual Filters** – Apply contrast, saturation, sharpness effects
- **Auto Chunking** – Handles long videos (splits audio >5min automatically)
- **Batch Ready** – Process videos one at a time, auto-cleans input after completion

---

## 🚀 Installation

### Mac

```bash
chmod +x setup.sh
./setup.sh
```

### Windows

```powershell
.\setup.bat
```

> **Note:** Setup automatically installs Python, FFmpeg, and dependencies.

---

## ▶️ Usage

1. Place your video in the `input_videos/` folder
2. Run: `python3 main.py` (Mac) or `python main.py` (Windows)
3. Find outputs in `output_variants/`

---

## 🎤 Customizing Voice Variants

Edit the `VARIANTS` list in `main.py` (line 15-21):

```python
VARIANTS = [
    {"name": "Pablo",   "voice_id": "YOUR_VOICE_ID", "speed": 1.00, "filter": None},
    {"name": "Josh",    "voice_id": "YOUR_VOICE_ID", "speed": 1.01, "filter": "eq=contrast=1.1"},
    ...
]
```

### Parameters

| Parameter  | Description            | Example Values                                                    |
| ---------- | ---------------------- | ----------------------------------------------------------------- |
| `name`     | Output filename prefix | `"Pablo"`, `"CustomVoice"`                                        |
| `voice_id` | ElevenLabs voice ID    | Get from [ElevenLabs Voices](https://elevenlabs.io/voice-library) |
| `speed`    | Playback speed         | `0.98` (slower), `1.0` (normal), `1.02` (faster)                  |
| `filter`   | FFmpeg video filter    | See filter options below                                          |

### Filter Options

| Filter            | Effect            | Example                         |
| ----------------- | ----------------- | ------------------------------- |
| `None`            | No visual changes | `"filter": None`                |
| `eq=contrast=X`   | Adjust contrast   | `"filter": "eq=contrast=1.1"`   |
| `eq=saturation=X` | Color intensity   | `"filter": "eq=saturation=1.2"` |
| `eq=gamma=X`      | Brightness curves | `"filter": "eq=gamma=1.1"`      |
| `unsharp=5:5:X`   | Sharpening        | `"filter": "unsharp=5:5:1.0"`   |

### Example: Adding a New Voice

```python
{"name": "Emma", "voice_id": "abc123xyz", "speed": 0.97, "filter": "eq=saturation=1.3"}
```

---

## ⚙️ Configuration

Edit `main.py` line 9:

```python
API_KEY = "your_elevenlabs_api_key_here"
```

Get your API key from: [elevenlabs.io/api](https://elevenlabs.io)

---

## 📁 Folder Structure

```
voice-enhancing/
├── input_videos/      ← Drop videos here
├── output_variants/   ← Processed videos saved here
├── main.py            ← Main script (edit variants here)
├── setup.sh           ← Mac installer
└── setup.bat          ← Windows installer
```

---

**Need Help?** Check that FFmpeg is installed: `ffmpeg -version`
