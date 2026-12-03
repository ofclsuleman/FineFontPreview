# Fine Font Preview

<img width="1920" height="1032" alt="image" src="https://github.com/user-attachments/assets/0f3f6102-737d-4f09-85cd-0cef7cd04cce" />

**Fine Font Preview** shows your text in every font installed on your Windows PC. Search the fonts, select the ones you like, and save the selection as a list you can load later.

Developed by **Fine Soft & Tech**
Website: https://github.com/ofclsuleman
Email: ofclsuleman@gmail.com

Version 1.0.0 · [MIT License](LICENSE.txt) · [Changelog](CHANGELOG.md)

---

## Features

- Shows your text in every installed font, one card per font.
- Type in **Preview text** and every card updates. Change the size from 8 to 72 pt with the **Size** box.
- Live search by font name.
- Select fonts with a click or the Space key, then switch to **Selected Fonts** to see only your choices.
- Save the selection as a plain text file and load it later. Fonts that are not installed on the PC are listed for you.
- Splash screen with a progress bar while the fonts load.
- Scrolling and size changes are optimized for large font libraries.
- Installer with Start menu and desktop shortcuts and an uninstaller, or a portable copy that needs no installation.
- No internet connection needed. The program does not collect or send any data.

## Highlights in 1.0.0

- Splash screen while the fonts are read.
- Each card is as tall as its font needs, so large previews are not cut off.
- Faster size changes and smoother scrolling.
- The program shows its own icon on the taskbar, not the PowerShell icon.
- "Fine Soft & Tech" is shown correctly in the window and in the About dialog.
- Loading a font list reports any fonts that are not installed.

## Requirements

| Item | Requirement |
|---|---|
| Windows | Windows 7 SP1, 8.1, 10 or 11 |
| Architecture | 32-bit or 64-bit |
| PowerShell | Windows PowerShell 2.0 or later (included with Windows) |
| .NET Framework | 3.5 or later for the script. 4.0 or later for the prebuilt `FineFontPreview.exe`. |

If the EXE does not start, use `Launch-FineFontPreview.bat` instead. It does not need .NET Framework 4.

## Installation

### Option 1: Installer (recommended)

1. Run `FineFontPreview-Setup.exe`. Windows asks for administrator permission, because the program installs to Program Files.
2. Read and accept the MIT License, choose the install folder, and pick the shortcuts you want.
3. Start the program from the Start menu or the desktop.

### Option 2: Portable (no installation)

1. Copy the `app` folder anywhere, for example to a USB drive.
2. Double-click `FineFontPreview.exe` or `Launch-FineFontPreview.bat`.

Keep `FineFontPreview.exe` and `FineFontPreview.ps1` in the same folder.

### Option 3: Run the script directly

```bat
powershell -STA -ExecutionPolicy Bypass -File FineFontPreview.ps1
```

## How to use

1. Start the program. A splash screen shows while the fonts load.
2. Type or edit the sample text in **Preview text**. Every card updates.
3. Change the size with the **Size** box.
4. Type part of a font name in the search box. The list narrows as you type.
5. Click a card, or highlight it and press **Space**, to select it. Selected cards show a blue border and a tick.
6. Click **Selected Fonts** in the sidebar to see only your selection.
7. Click **Save List...** to save the selection as a `.txt` file, or **Load List...** to restore a saved one.

### Sidebar buttons

| Button | What it does |
|---|---|
| All Fonts | Shows every installed font, filtered by the search box |
| Selected Fonts | Shows only the selected fonts |
| Select Visible | Selects every font in the current view |
| Clear Selection | Removes all selections |
| Save List... | Saves the selected font names to a text file |
| Load List... | Replaces the selection with the fonts listed in a text file |
| About | Shows the version, website, email and license |

### Keyboard shortcuts

| Keys | Action |
|---|---|
| Ctrl+F | Move to the search box |
| Down arrow (in the search box) | Move into the font list |
| Arrow keys (in the list) | Move through the fonts |
| Space | Select or deselect the highlighted font |
| Esc (in the search box) | Clear the search |

### Font list file format

A list is a plain text file with one font name per line:

```text
Arial
Garamond
Segoe UI
```

Spaces at the start or end of a line are ignored, and empty lines are skipped.

## Building from source

The `build` folder has the scripts that create the EXE, the installer and the release ZIP. Run them on Windows.

**Requirements for building**

- Windows 10 or 11 with Windows PowerShell 5.1 (recommended).
- The launcher EXE is compiled with `csc.exe`, which comes with .NET Framework.
- The PS2EXE option downloads the PS2EXE module once from the PowerShell Gallery.
- The installer needs NSIS 3 from https://nsis.sourceforge.io

```bat
rem Launcher EXE only (default)
powershell -ExecutionPolicy Bypass -File build.ps1

rem Single-file EXE made with PS2EXE
powershell -ExecutionPolicy Bypass -File build.ps1 -ExeMethod Ps2Exe

rem Installer (builds the EXE first)
powershell -ExecutionPolicy Bypass -File build.ps1 -Installer

rem Installer and release ZIP
powershell -ExecutionPolicy Bypass -File build.ps1 -Installer -Zip
```

| Parameter | Values | Default | Purpose |
|---|---|---|---|
| `-ExeMethod` | `Launcher`, `Ps2Exe`, `None` | `Launcher` | How the EXE is built |
| `-Installer` | switch | off | Builds `installer\FineFontPreview-Setup.exe` |
| `-Zip` | switch | off | Builds `dist\FineFontPreview-v<version>.zip` |
| `-Version` | text | `1.0.0` | Version used in the installer and ZIP name |

## Project structure

```text
FineFontPreview-v1.0.0/
├── app/
│   ├── FineFontPreview.ps1          Main program
│   ├── FineFontPreview.exe          Launcher EXE
│   ├── FineFontPreview.ico          Application icon
│   ├── FineFontPreview-icon.svg     Icon artwork
│   └── Launch-FineFontPreview.bat   Starts the program without the EXE
├── build/
│   ├── build.ps1                    Build script (EXE, installer, ZIP)
│   ├── FineFontPreview.nsi          Installer script (NSIS)
│   └── launcher/
│       └── FineFontPreview.cs       Launcher source code
├── installer/
│   └── FineFontPreview-Setup.exe    Windows installer
├── docs/
│   └── screenshot.png               Screenshot used in this README
├── README.md
├── LICENSE.txt
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
└── .gitignore
```

## Troubleshooting

- **Windows protected your PC (SmartScreen).** The installer and EXE are not digitally signed yet. Click **More info**, then **Run anyway**.
- **Windows blocked the downloaded file.** Right-click the file, choose **Properties**, tick **Unblock**, and click **OK**.
- **The script does not start.** Use `Launch-FineFontPreview.bat`. It starts PowerShell with the execution policy it needs.
- **The EXE does not start on Windows 7.** Install .NET Framework 4.x, or use `Launch-FineFontPreview.bat`.
- **Some fonts show boxes or odd symbols.** The font does not contain those characters. This is normal.
- **A font is missing from the list.** Only fonts that Windows reports as installed are shown. Portable or private fonts may not appear.
- **The first start takes a few seconds.** Windows has to read every installed font. The splash screen shows the progress.

## Limits

- Fonts are only previewed, selected and saved. Installing, editing or deleting fonts is not supported.

## License

Fine Font Preview is free software released under the MIT License. See [LICENSE.txt](LICENSE.txt).

## Contributing and security

- To contribute, read [CONTRIBUTING.md](CONTRIBUTING.md).
- To report a security problem, read [SECURITY.md](SECURITY.md). Please do not report it in a public issue.

## Contact

**Fine Soft & Tech**
- Website: https://github.com/ofclsuleman
- Email: ofclsuleman@gmail.com
