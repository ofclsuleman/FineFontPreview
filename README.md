# Fine Font Preview

Fine Font Preview shows your text in every font installed on your Windows PC. Search the fonts, select the ones you like, and save the selection as a list you can load later.

Developed by **Fine Soft & Tech**
Website: https://github.com/ofclsuleman
Contact: ofclsuleman@gmail.com

Version 1.0.0 · Licensed under the [MIT License](LICENSE.txt)

---

## Features

- Shows your sample text in every installed font, one card per font.
- Live search by font name.
- Preview size from 8 to 72 points.
- Select fonts with a click or the Space key, then switch to the **Selected Fonts** view.
- Save a selection to a plain text file and load it later. Fonts that are not installed on the PC are listed for you.
- Sidebar layout, status bar, keyboard shortcuts, and an About dialog.
- No internet connection needed. The program does not collect or send any data.

## Requirements

| Item | Requirement |
|---|---|
| Windows | Windows 7 SP1, 8.1, 10, or 11 |
| Architecture | 32-bit or 64-bit |
| PowerShell | Windows PowerShell 2.0 or later (included with Windows) |
| .NET Framework | 3.5 or later for the script. The prebuilt `FineFontPreview.exe` needs 4.0 or later. |

If the EXE does not start on an older PC, use `Launch-FineFontPreview.bat` instead. It needs no .NET Framework 4.

## Installation

### Option 1: Installer (recommended)

1. Run `installer\FineFontPreview-Setup.exe`.
2. Read and accept the MIT License, choose the install folder, and select the shortcuts you want.
3. Start the program from the Start menu or the desktop.

Setup asks for administrator permission, because it installs to Program Files.

### Option 2: Portable (no installation)

1. Copy the `app` folder anywhere, for example to a USB drive.
2. Double-click `FineFontPreview.exe` or `Launch-FineFontPreview.bat`.

Keep `FineFontPreview.exe` and `FineFontPreview.ps1` in the same folder.

### Option 3: Run the script directly

```bat
powershell -STA -ExecutionPolicy Bypass -File FineFontPreview.ps1
```

## How to use

1. Type or edit the sample text in **Preview text**. Every card updates as you type.
2. Change the size with the **Size** box.
3. Type part of a font name in the search box. The list narrows as you type.
4. Click a card, or highlight it and press **Space**, to select it. Selected fonts show a blue border and a tick.
5. Click **Selected Fonts** in the sidebar to see only your selection.
6. Click **Save List...** to save the selection as a `.txt` file. Click **Load List...** to restore a saved list.

### Sidebar buttons

| Button | What it does |
|---|---|
| All Fonts | Shows every installed font, filtered by the search box |
| Selected Fonts | Shows only the selected fonts |
| Select Visible | Selects every font in the current view |
| Clear Selection | Removes all selections |
| Save List... | Saves the selected font names to a text file |
| Load List... | Replaces the selection with the fonts in a text file |

### Keyboard shortcuts

| Keys | Action |
|---|---|
| Ctrl+F | Move to the search box |
| Down arrow (in the search box) | Move to the font list |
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

The `build` folder contains the scripts needed to build the EXE, the installer, and the release ZIP on Windows.

**Requirements for building**

- Windows 10 or 11 with Windows PowerShell 5.1 (recommended).
- The launcher EXE uses `csc.exe`, which comes with .NET Framework.
- The PS2EXE option downloads the PS2EXE module once from the PowerShell Gallery.
- The installer needs NSIS 3, from https://nsis.sourceforge.io

**Commands**, run from the `build` folder:

```bat
rem Launcher EXE only (default)
powershell -ExecutionPolicy Bypass -File build.ps1

rem Single-file EXE made with PS2EXE (does not need the .ps1 next to it)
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
├── README.md
├── LICENSE.txt
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
└── .gitignore
```

## Troubleshooting

- **Windows protected your PC (SmartScreen).** The program is not digitally signed yet. Click **More info**, then **Run anyway**.
- **Windows blocked the downloaded file.** Right-click the file, choose **Properties**, tick **Unblock**, and click **OK**.
- **The script does not start.** Use `Launch-FineFontPreview.bat`. It starts PowerShell with the execution policy it needs.
- **The EXE does not start on Windows 7.** Install .NET Framework 4.x, or use `Launch-FineFontPreview.bat`.
- **Some fonts show boxes or odd symbols.** The font does not contain those characters. This is normal.
- **A font is missing from the list.** Only fonts that Windows reports as installed are shown. Portable or private fonts may not appear.
- **Loading a large font library is slow.** The first start can take several seconds on PCs with many fonts. Scrolling is fast, because only the visible cards are drawn.

## License

Fine Font Preview is free software released under the MIT License. See [LICENSE.txt](LICENSE.txt).

## Contact

**Fine Soft & Tech**
- Website: https://github.com/ofclsuleman
- Email: ofclsuleman@gmail.com
