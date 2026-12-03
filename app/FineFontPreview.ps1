<#
    Fine Font Preview  v1.0.0
    Developed by Fine Soft & Tech
    Website : https://github.com/ofclsuleman
    Email   : ofclsuleman@gmail.com
    License : MIT (see LICENSE.txt)

    Windows 7 SP1 and later, 32-bit and 64-bit, Windows PowerShell 2.0 or later.

    Start:            FineFontPreview.exe or Launch-FineFontPreview.bat
    Run directly:     powershell -STA -ExecutionPolicy Bypass -File FineFontPreview.ps1
    Create the icon:  powershell -ExecutionPolicy Bypass -File FineFontPreview.ps1 -CreateIcon
#>
param([switch]$CreateIcon)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------- Application information ----------
$script:AppName     = 'Fine Font Preview'
$script:AppVersion  = '1.0.0'
$script:Company     = 'Fine Soft & Tech'
$script:Website     = 'https://github.com/ofclsuleman'
$script:Email       = 'ofclsuleman@gmail.com'
$script:DefaultText = 'The quick brown fox jumps over the lazy dog 1234567890'

if ($MyInvocation.MyCommand.Path) {
    $script:AppDir = Split-Path -Parent $MyInvocation.MyCommand.Path
} else {
    # Compiled with PS2EXE: the running file is the executable itself
    $script:AppDir = Split-Path -Parent ([System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName)
}
$script:IconPath = Join-Path $script:AppDir 'FineFontPreview.ico'

# ---------- Native helpers: search placeholder text and DPI awareness ----------
if (-not ('FineNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class FineNative {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, string lParam);
    [DllImport("user32.dll")]
    public static extern bool SetProcessDPIAware();
    [DllImport("shell32.dll")]
    public static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string appId);
}
'@
}

# ---------- Colours and shared GDI+ objects (created once) ----------
$script:ColorAccent = [System.Drawing.Color]::FromArgb(30, 111, 217)
$script:ColorSide   = [System.Drawing.Color]::FromArgb(248, 249, 251)
$script:ColorActive = [System.Drawing.Color]::FromArgb(219, 234, 254)
$script:ColorCanvas = [System.Drawing.Color]::FromArgb(241, 243, 246)
$script:ColorBorder = [System.Drawing.Color]::FromArgb(222, 226, 232)
$script:ColorText   = [System.Drawing.Color]::FromArgb(17, 24, 39)
$script:ColorMuted  = [System.Drawing.Color]::FromArgb(100, 116, 139)

$script:UiFont       = New-Object System.Drawing.Font -ArgumentList 'Segoe UI', 9
$script:BoldFont     = New-Object System.Drawing.Font -ArgumentList 'Segoe UI', 10, ([System.Drawing.FontStyle]::Bold)
$script:TitleFont    = New-Object System.Drawing.Font -ArgumentList 'Segoe UI', 14, ([System.Drawing.FontStyle]::Bold)
$script:BrushText    = New-Object System.Drawing.SolidBrush -ArgumentList $script:ColorText
$script:BrushMuted   = New-Object System.Drawing.SolidBrush -ArgumentList $script:ColorMuted
$script:BrushAccent  = New-Object System.Drawing.SolidBrush -ArgumentList $script:ColorAccent
$script:BrushActive  = New-Object System.Drawing.SolidBrush -ArgumentList $script:ColorActive
$script:BrushCard    = New-Object System.Drawing.SolidBrush -ArgumentList ([System.Drawing.Color]::White)
$script:BrushCanvas  = New-Object System.Drawing.SolidBrush -ArgumentList $script:ColorCanvas
$script:PenBorder    = New-Object System.Drawing.Pen -ArgumentList $script:ColorBorder, 1
$script:PenAccent    = New-Object System.Drawing.Pen -ArgumentList $script:ColorAccent, 2
$script:PenWhite     = New-Object System.Drawing.Pen -ArgumentList ([System.Drawing.Color]::White), 2
$script:SampleFormat = New-Object System.Drawing.StringFormat
$script:SampleFormat.FormatFlags = [System.Drawing.StringFormatFlags]::NoWrap
$script:SampleFormat.Trimming    = [System.Drawing.StringTrimming]::EllipsisCharacter

# ---------- Application state ----------
$script:AllFonts     = @()
$script:VisibleFonts = @()
$script:Selected     = @{}
$script:ViewMode     = 'All'
$script:FontCache    = @{}
$script:PreviewSize  = 28

# ---------- Icon ----------
function New-FineIcon {
    param([int]$Size = 256)

    $bmp = New-Object System.Drawing.Bitmap -ArgumentList $Size, $Size
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $m = [single]($Size * 0.04)
    $w = [single]($Size - 2 * $m)
    $d = [single]($Size * 0.44)
    $x = $m
    $y = $m

    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $w - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $w - $d, $d, $d, 90, 90)
    $path.CloseFigure()

    $rect  = New-Object System.Drawing.RectangleF -ArgumentList $x, $y, $w, $w
    $c1    = [System.Drawing.Color]::FromArgb(30, 111, 217)
    $c2    = [System.Drawing.Color]::FromArgb(11, 61, 145)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $rect, $c1, $c2, ([single]90)
    $g.FillPath($brush, $path)

    $font = New-Object System.Drawing.Font -ArgumentList 'Segoe UI', ([single]($Size * 0.40)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $sf   = New-Object System.Drawing.StringFormat
    $sf.Alignment     = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString('Aa', $font, [System.Drawing.Brushes]::White, $rect, $sf)

    $sf.Dispose(); $font.Dispose(); $brush.Dispose(); $path.Dispose(); $g.Dispose()
    return $bmp
}

function Save-AppIcon {
    param([string]$Path)
    $bmp = New-FineIcon -Size 256
    $ms  = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $png = $ms.ToArray()

    # ICO container with one 256x256 PNG image (supported from Windows Vista onward)
    $fs     = [System.IO.File]::Create($Path)
    $writer = New-Object System.IO.BinaryWriter -ArgumentList $fs
    $writer.Write([UInt16]0)                 # reserved
    $writer.Write([UInt16]1)                 # type 1 = icon
    $writer.Write([UInt16]1)                 # one image inside
    $writer.Write([byte]0)                   # width  (0 means 256)
    $writer.Write([byte]0)                   # height (0 means 256)
    $writer.Write([byte]0)                   # palette size
    $writer.Write([byte]0)                   # reserved
    $writer.Write([UInt16]1)                 # colour planes
    $writer.Write([UInt16]32)                # bits per pixel
    $writer.Write([UInt32]$png.Length)
    $writer.Write([UInt32]22)                # image data starts after the 22-byte header
    $writer.Write($png)
    $writer.Close()
    $fs.Close()
    $ms.Close()
    $bmp.Dispose()
}

# ---------- Fonts ----------
function Get-InstalledFontNames {
    $names      = New-Object System.Collections.ArrayList
    $collection = New-Object System.Drawing.Text.InstalledFontCollection
    foreach ($family in $collection.Families) {
        [void]$names.Add($family.Name)
    }
    $collection.Dispose()
    $names.Sort()
    return ,([string[]]$names.ToArray())
}

function Get-PreviewFont {
    param([string]$Name, [int]$Size)
    $key = $Name + '|' + $Size
    if ($script:FontCache.ContainsKey($key)) { return $script:FontCache[$key] }

    $font = $null
    try {
        $family = New-Object System.Drawing.FontFamily -ArgumentList $Name
        $styles = @(
            [System.Drawing.FontStyle]::Regular,
            [System.Drawing.FontStyle]::Bold,
            [System.Drawing.FontStyle]::Italic,
            [System.Drawing.FontStyle]3
        )
        $chosen = $null
        $found  = $false
        foreach ($style in $styles) {
            if (-not $found -and $family.IsStyleAvailable($style)) {
                $chosen = $style
                $found  = $true
            }
        }
        if ($found) {
            $font = New-Object System.Drawing.Font -ArgumentList $family, ([single]$Size), $chosen, ([System.Drawing.GraphicsUnit]::Point)
        }
    } catch {
        $font = $null
    }
    $script:FontCache[$key] = $font
    return $font
}

function Clear-FontCache {
    foreach ($f in $script:FontCache.Values) {
        if ($null -ne $f) { $f.Dispose() }
    }
    $script:FontCache = @{}
}

# ---------- List, selection and status ----------
function Update-FontList {
    $query  = $script:SearchBox.Text.Trim()
    $result = New-Object System.Collections.ArrayList
    foreach ($name in $script:AllFonts) {
        if ($script:ViewMode -eq 'Selected' -and -not $script:Selected.ContainsKey($name)) { continue }
        if ($query.Length -gt 0 -and $name.IndexOf($query, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
        [void]$result.Add($name)
    }
    $script:VisibleFonts = $result.ToArray()

    $script:List.BeginUpdate()
    $script:List.Items.Clear()
    foreach ($name in $script:VisibleFonts) { [void]$script:List.Items.Add($name) }
    $script:List.EndUpdate()
    Update-Status
}

function Update-Status {
    $script:CountLabel.Text = ('Fonts: {0}     Showing: {1}     Selected: {2}' -f $script:AllFonts.Count, $script:VisibleFonts.Count, $script:Selected.Count)
}

function Refresh-Selection {
    if ($script:ViewMode -eq 'Selected') {
        Update-FontList
    } else {
        $script:List.Invalidate()
        Update-Status
    }
}

function Toggle-FontAt {
    param([int]$Index)
    if ($Index -lt 0 -or $Index -ge $script:VisibleFonts.Count) { return }
    $name = [string]$script:VisibleFonts[$Index]
    if ($script:Selected.ContainsKey($name)) {
        [void]$script:Selected.Remove($name)
    } else {
        $script:Selected[$name] = $true
    }
    Refresh-Selection
}

function Select-Visible {
    foreach ($name in $script:VisibleFonts) { $script:Selected[$name] = $true }
    Refresh-Selection
}

function Set-ViewMode {
    param([string]$Mode)
    $script:ViewMode = $Mode
    Update-NavButtons
    Update-FontList
}

function Set-PreviewSize {
    $script:PreviewSize = [int]$script:SizeBox.Value
    Clear-FontCache
    $script:List.ItemHeight = [int][Math]::Max(84, [Math]::Round($script:PreviewSize * 2.2))
    $script:List.Invalidate()
}

# ---------- Save and load lists ----------
function Save-SelectionList {
    if ($script:Selected.Count -eq 0) {
        [void][System.Windows.Forms.MessageBox]::Show('Select at least one font first.', $script:AppName, [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Title            = 'Save font list'
    $dlg.Filter           = 'Text file (*.txt)|*.txt'
    $dlg.FileName         = 'my-fonts.txt'
    $dlg.InitialDirectory = [Environment]::GetFolderPath('MyDocuments')

    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $lines = New-Object System.Collections.ArrayList
        foreach ($name in $script:AllFonts) {
            if ($script:Selected.ContainsKey($name)) { [void]$lines.Add($name) }
        }
        [System.IO.File]::WriteAllLines($dlg.FileName, [string[]]$lines.ToArray())
        [void][System.Windows.Forms.MessageBox]::Show(('Saved {0} fonts.' -f $lines.Count), $script:AppName, [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    }
    $dlg.Dispose()
}

function Load-SelectionList {
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title  = 'Load font list'
    $dlg.Filter = 'Text file (*.txt)|*.txt|All files (*.*)|*.*'
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
        $dlg.Dispose()
        return
    }

    $installed = @{}
    foreach ($name in $script:AllFonts) { $installed[$name] = $name }

    $script:Selected.Clear()
    $loaded  = 0
    $missing = New-Object System.Collections.ArrayList
    foreach ($line in [System.IO.File]::ReadAllLines($dlg.FileName)) {
        $name = $line.Trim()
        if ($name.Length -eq 0) { continue }
        if ($installed.ContainsKey($name)) {
            $script:Selected[$installed[$name]] = $true
            $loaded++
        } else {
            [void]$missing.Add($name)
        }
    }
    $dlg.Dispose()

    $message = 'Loaded {0} fonts.' -f $loaded
    if ($missing.Count -gt 0) {
        $shown    = @($missing | Select-Object -First 10)
        $message += "`r`n`r`nNot installed on this PC:`r`n" + ($shown -join ', ')
        if ($missing.Count -gt 10) { $message += ' ...' }
    }
    [void][System.Windows.Forms.MessageBox]::Show($message, $script:AppName, [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    Refresh-Selection
}

# ---------- UI helpers ----------
function New-UiLabel {
    param([string]$Text, [int]$X, [int]$Y, [System.Drawing.Color]$Color, [System.Drawing.Font]$Font = $null)
    $label = New-Object System.Windows.Forms.Label
    $label.Text      = $Text
    $label.AutoSize  = $true
    $label.Location  = New-Object System.Drawing.Point -ArgumentList $X, $Y
    $label.ForeColor = $Color
    if ($null -ne $Font) { $label.Font = $Font } else { $label.Font = $script:UiFont }
    return $label
}

function New-LinkLabel {
    param([string]$Text, [int]$X, [int]$Y, [string]$Url)
    $link = New-Object System.Windows.Forms.LinkLabel
    $link.Text     = $Text
    $link.Font     = $script:UiFont
    $link.AutoSize = $true
    $link.Location = New-Object System.Drawing.Point -ArgumentList $X, $Y
    $link.Tag      = $Url
    $link.Add_LinkClicked({ param($s, $e) Start-Process $s.Tag })
    return $link
}

function New-SideButton {
    param([string]$Text, [int]$Top, [scriptblock]$OnClick)
    $b = New-Object System.Windows.Forms.Button
    $b.Text      = $Text
    $b.Location  = New-Object System.Drawing.Point -ArgumentList 12, $Top
    $b.Size      = New-Object System.Drawing.Size -ArgumentList 186, 34
    $b.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize = 0
    $b.FlatAppearance.MouseOverBackColor = $script:ColorActive
    $b.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $b.Padding   = New-Object System.Windows.Forms.Padding -ArgumentList 10, 0, 0, 0
    $b.BackColor = $script:ColorSide
    $b.ForeColor = $script:ColorText
    $b.Cursor    = [System.Windows.Forms.Cursors]::Hand
    $b.Add_Click($OnClick)
    return $b
}

function Set-NavStyle {
    param([System.Windows.Forms.Button]$Button, [bool]$Active)
    if ($Active) {
        $Button.BackColor = $script:ColorActive
        $Button.ForeColor = $script:ColorAccent
    } else {
        $Button.BackColor = $script:ColorSide
        $Button.ForeColor = $script:ColorText
    }
}

function Update-NavButtons {
    Set-NavStyle -Button $script:BtnAll      -Active ($script:ViewMode -eq 'All')
    Set-NavStyle -Button $script:BtnSelected -Active ($script:ViewMode -eq 'Selected')
}

# ---------- About dialog ----------
function Show-About {
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text            = 'About ' + $script:AppName
    $dlg.ClientSize      = New-Object System.Drawing.Size -ArgumentList 400, 290
    $dlg.StartPosition   = 'CenterParent'
    $dlg.FormBorderStyle = 'FixedDialog'
    $dlg.MaximizeBox     = $false
    $dlg.MinimizeBox     = $false
    $dlg.ShowInTaskbar   = $false
    $dlg.BackColor       = [System.Drawing.Color]::White
    $dlg.Font            = $script:UiFont

    $pic = New-Object System.Windows.Forms.PictureBox
    $pic.Image    = New-FineIcon -Size 128
    $pic.SizeMode = 'Zoom'
    $pic.Location = New-Object System.Drawing.Point -ArgumentList 24, 24
    $pic.Size     = New-Object System.Drawing.Size -ArgumentList 64, 64
    [void]$dlg.Controls.Add($pic)

    [void]$dlg.Controls.Add((New-UiLabel -Text $script:AppName -X 104 -Y 26 -Color $script:ColorText -Font $script:TitleFont))
    [void]$dlg.Controls.Add((New-UiLabel -Text ('Version ' + $script:AppVersion) -X 104 -Y 58 -Color $script:ColorMuted))
    [void]$dlg.Controls.Add((New-UiLabel -Text ('Developed by ' + $script:Company) -X 104 -Y 80 -Color $script:ColorText))
    [void]$dlg.Controls.Add((New-UiLabel -Text 'Website:' -X 104 -Y 120 -Color $script:ColorMuted))
    [void]$dlg.Controls.Add((New-LinkLabel -Text $script:Website -X 165 -Y 120 -Url $script:Website))
    [void]$dlg.Controls.Add((New-UiLabel -Text 'Contact:' -X 104 -Y 146 -Color $script:ColorMuted))
    [void]$dlg.Controls.Add((New-LinkLabel -Text $script:Email -X 165 -Y 146 -Url ('mailto:' + $script:Email)))
    [void]$dlg.Controls.Add((New-UiLabel -Text 'Copyright (c) 2026 Fine Soft & Tech.' -X 24 -Y 196 -Color $script:ColorMuted))
    [void]$dlg.Controls.Add((New-UiLabel -Text 'Licensed under the MIT License. See LICENSE.txt.' -X 24 -Y 214 -Color $script:ColorMuted))

    $ok = New-Object System.Windows.Forms.Button
    $ok.Text         = 'OK'
    $ok.Size         = New-Object System.Drawing.Size -ArgumentList 88, 30
    $ok.Location     = New-Object System.Drawing.Point -ArgumentList 288, 246
    $ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
    [void]$dlg.Controls.Add($ok)
    $dlg.AcceptButton = $ok

    [void]$dlg.ShowDialog($script:Form)
    $dlg.Dispose()
}

# ---------- Icon-only mode ----------
if ($CreateIcon) {
    Save-AppIcon -Path $script:IconPath
    Write-Host ('Icon saved to: ' + $script:IconPath)
    return
}

# ---------- Start the application ----------
[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
try { [void][FineNative]::SetProcessDPIAware() } catch { }

# Give this program its own taskbar identity. Without it, Windows groups the window
# under powershell.exe and shows the PowerShell icon on the taskbar.
try { [void][FineNative]::SetCurrentProcessExplicitAppUserModelID('FineSoftTech.FineFontPreview.1') } catch { }

try {
    $script:AllFonts = Get-InstalledFontNames
} catch {
    [void][System.Windows.Forms.MessageBox]::Show('Could not read the installed fonts: ' + $_.Exception.Message, $script:AppName, [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    return
}

# ---------- Window and taskbar icon ----------
function Get-AppIcon {
    # Use the shipped .ico file (all sizes) when it is present and readable
    if (Test-Path $script:IconPath) {
        try {
            return (New-Object System.Drawing.Icon -ArgumentList $script:IconPath)
        } catch {
            # Fall back to the generated icon below
        }
    }
    return [System.Drawing.Icon]::FromHandle((New-FineIcon -Size 32).GetHicon())
}

# ---------- Build the window ----------
$script:Form = New-Object System.Windows.Forms.Form
$script:Form.Text          = $script:AppName
$script:Form.ClientSize    = New-Object System.Drawing.Size -ArgumentList 1100, 700
$script:Form.MinimumSize   = New-Object System.Drawing.Size -ArgumentList 900, 560
$script:Form.StartPosition = 'CenterScreen'
$script:Form.BackColor     = [System.Drawing.Color]::White
$script:Form.Font          = $script:UiFont
$script:Form.KeyPreview    = $true
$script:Form.Icon          = Get-AppIcon

# Left sidebar: branding, library views, selection actions
$script:Side = New-Object System.Windows.Forms.Panel
$script:Side.Dock      = 'Left'
$script:Side.Width     = 210
$script:Side.BackColor = $script:ColorSide

$logo = New-Object System.Windows.Forms.PictureBox
$logo.Image    = New-FineIcon -Size 128
$logo.SizeMode = 'StretchImage'
$logo.Location = New-Object System.Drawing.Point -ArgumentList 14, 16
$logo.Size     = New-Object System.Drawing.Size -ArgumentList 44, 44
[void]$script:Side.Controls.Add($logo)
[void]$script:Side.Controls.Add((New-UiLabel -Text $script:AppName -X 66 -Y 16 -Color $script:ColorText -Font $script:BoldFont))
[void]$script:Side.Controls.Add((New-UiLabel -Text $script:Company -X 66 -Y 37 -Color $script:ColorMuted))
[void]$script:Side.Controls.Add((New-UiLabel -Text 'LIBRARY' -X 16 -Y 80 -Color $script:ColorMuted))

$script:BtnAll      = New-SideButton -Text 'All Fonts'      -Top 102 -OnClick { Set-ViewMode 'All' }
$script:BtnSelected = New-SideButton -Text 'Selected Fonts' -Top 142 -OnClick { Set-ViewMode 'Selected' }
[void]$script:Side.Controls.Add($script:BtnAll)
[void]$script:Side.Controls.Add($script:BtnSelected)

[void]$script:Side.Controls.Add((New-UiLabel -Text 'SELECTION' -X 16 -Y 186 -Color $script:ColorMuted))
[void]$script:Side.Controls.Add((New-SideButton -Text 'Select Visible'   -Top 208 -OnClick { Select-Visible }))
[void]$script:Side.Controls.Add((New-SideButton -Text 'Clear Selection' -Top 248 -OnClick { $script:Selected.Clear(); Refresh-Selection }))
[void]$script:Side.Controls.Add((New-SideButton -Text 'Save List...'    -Top 288 -OnClick { Save-SelectionList }))
[void]$script:Side.Controls.Add((New-SideButton -Text 'Load List...'    -Top 328 -OnClick { Load-SelectionList }))

$aboutBtn = New-SideButton -Text ('About ' + $script:Company) -Top 0 -OnClick { Show-About }
$aboutBtn.Dock   = 'Bottom'
$aboutBtn.Height = 40
[void]$script:Side.Controls.Add($aboutBtn)

# Top bar: search, size and preview text
$script:TopBar = New-Object System.Windows.Forms.Panel
$script:TopBar.Dock      = 'Top'
$script:TopBar.Height    = 104
$script:TopBar.BackColor = [System.Drawing.Color]::White

$script:SearchBox = New-Object System.Windows.Forms.TextBox
$script:SearchBox.Location = New-Object System.Drawing.Point -ArgumentList 16, 14
$script:SearchBox.Size     = New-Object System.Drawing.Size -ArgumentList 340, 26
$script:SearchBox.AccessibleName        = 'Search fonts'
$script:SearchBox.AccessibleDescription = 'Type part of a font name to filter the list.'

$script:SizeBox = New-Object System.Windows.Forms.NumericUpDown
$script:SizeBox.Location = New-Object System.Drawing.Point -ArgumentList 412, 14
$script:SizeBox.Size     = New-Object System.Drawing.Size -ArgumentList 72, 26
$script:SizeBox.Minimum  = 8
$script:SizeBox.Maximum  = 72
$script:SizeBox.Value    = 28
$script:SizeBox.AccessibleName        = 'Preview size'
$script:SizeBox.AccessibleDescription = 'Font size of the preview text, from 8 to 72 points.'

$script:PreviewBox = New-Object System.Windows.Forms.TextBox
$script:PreviewBox.Location = New-Object System.Drawing.Point -ArgumentList 16, 68
$script:PreviewBox.Size     = New-Object System.Drawing.Size -ArgumentList 858, 26
$script:PreviewBox.Text     = $script:DefaultText
$script:PreviewBox.Anchor   = 'Top, Left, Right'
$script:PreviewBox.AccessibleName        = 'Preview text'
$script:PreviewBox.AccessibleDescription = 'The text shown in every font.'

$topLine = New-Object System.Windows.Forms.Panel
$topLine.Dock      = 'Bottom'
$topLine.Height    = 1
$topLine.BackColor = $script:ColorBorder

[void]$script:TopBar.Controls.Add($topLine)
[void]$script:TopBar.Controls.Add($script:SearchBox)
[void]$script:TopBar.Controls.Add((New-UiLabel -Text 'Size' -X 372 -Y 18 -Color $script:ColorMuted))
[void]$script:TopBar.Controls.Add($script:SizeBox)
[void]$script:TopBar.Controls.Add((New-UiLabel -Text 'Preview text' -X 16 -Y 50 -Color $script:ColorMuted))
[void]$script:TopBar.Controls.Add($script:PreviewBox)

# Status bar: counts and company link
$script:StatusBar = New-Object System.Windows.Forms.Panel
$script:StatusBar.Dock      = 'Bottom'
$script:StatusBar.Height    = 30
$script:StatusBar.BackColor = [System.Drawing.Color]::White

$script:CountLabel = New-UiLabel -Text '' -X 12 -Y 7 -Color $script:ColorMuted

$script:Brand = New-Object System.Windows.Forms.LinkLabel
$script:Brand.Text     = $script:Company
$script:Brand.Font     = $script:UiFont
$script:Brand.AutoSize = $true
$script:Brand.Top      = 7
$script:Brand.Add_LinkClicked({ Show-About })

[void]$script:StatusBar.Controls.Add($script:CountLabel)
[void]$script:StatusBar.Controls.Add($script:Brand)
$script:StatusBar.Add_Resize({ $script:Brand.Left = $script:StatusBar.Width - $script:Brand.Width - 12 })

# Font list: owner-drawn cards (only visible cards are painted)
$script:List = New-Object System.Windows.Forms.ListBox
$script:List.Dock           = 'Fill'
$script:List.DrawMode       = [System.Windows.Forms.DrawMode]::OwnerDrawFixed
$script:List.SelectionMode  = [System.Windows.Forms.SelectionMode]::One
$script:List.IntegralHeight = $false
$script:List.BorderStyle    = [System.Windows.Forms.BorderStyle]::None
$script:List.BackColor      = $script:ColorCanvas
$script:List.Font           = $script:UiFont
$script:List.ItemHeight     = 84
$script:List.AccessibleName        = 'Font list'
$script:List.AccessibleDescription = 'Installed fonts. Press Space to select the highlighted font.'

# Add the Fill control first, then the docked panels, so the sidebar spans the full height
[void]$script:Form.Controls.Add($script:List)
[void]$script:Form.Controls.Add($script:StatusBar)
[void]$script:Form.Controls.Add($script:TopBar)
[void]$script:Form.Controls.Add($script:Side)

# ---------- Events ----------
$script:List.Add_DrawItem({
    param($s, $e)
    if ($e.Index -lt 0) { return }
    $g = $e.Graphics
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.FillRectangle($script:BrushCanvas, $e.Bounds)

    $name      = [string]$s.Items[$e.Index]
    $card      = New-Object System.Drawing.Rectangle -ArgumentList ($e.Bounds.X + 10), ($e.Bounds.Y + 6), ($e.Bounds.Width - 20), ($e.Bounds.Height - 12)
    $isChecked = $script:Selected.ContainsKey($name)
    $isCurrent = (($e.State -band [System.Windows.Forms.DrawItemState]::Selected) -eq [System.Windows.Forms.DrawItemState]::Selected)

    if ($isCurrent) { $g.FillRectangle($script:BrushActive, $card) } else { $g.FillRectangle($script:BrushCard, $card) }
    if ($isChecked) {
        $g.DrawRectangle($script:PenAccent, $card.X, $card.Y, $card.Width - 2, $card.Height - 2)
    } else {
        $g.DrawRectangle($script:PenBorder, $card.X, $card.Y, $card.Width - 1, $card.Height - 1)
    }

    # Font name (top left)
    $g.DrawString($name, $script:UiFont, $script:BrushMuted, [single]($card.X + 12), [single]($card.Y + 8))

    # Tick box (top right)
    $box = New-Object System.Drawing.Rectangle -ArgumentList ($card.Right - 28), ($card.Y + 8), 16, 16
    if ($isChecked) {
        $g.FillRectangle($script:BrushAccent, $box)
        $tick = [System.Drawing.Point[]]@(
            (New-Object System.Drawing.Point -ArgumentList ($box.X + 3), ($box.Y + 8)),
            (New-Object System.Drawing.Point -ArgumentList ($box.X + 7), ($box.Y + 12)),
            (New-Object System.Drawing.Point -ArgumentList ($box.X + 13), ($box.Y + 4))
        )
        $g.DrawLines($script:PenWhite, $tick)
    } else {
        $g.DrawRectangle($script:PenBorder, $box)
    }

    # Sample text drawn in that font
    $text = $script:PreviewBox.Text
    if ($text.Trim().Length -eq 0) { $text = $script:DefaultText }
    $font = Get-PreviewFont -Name $name -Size $script:PreviewSize
    if ($null -eq $font) { $font = $script:UiFont }
    $rect = New-Object System.Drawing.RectangleF -ArgumentList ([single]($card.X + 12)), ([single]($card.Y + 32)), ([single]($card.Width - 24)), ([single]($card.Height - 38))
    $g.DrawString($text, $font, $script:BrushText, $rect, $script:SampleFormat)
})

$script:List.Add_MouseDown({
    param($s, $e)
    $index = $script:List.IndexFromPoint($e.Location)
    if ($index -ge 0) {
        $script:List.SelectedIndex = $index
        Toggle-FontAt $index
    }
})

$script:List.Add_KeyDown({
    param($s, $e)
    if ($e.KeyCode -eq [System.Windows.Forms.Keys]::Space) {
        Toggle-FontAt $script:List.SelectedIndex
        $e.SuppressKeyPress = $true
    }
})

$script:SearchBox.Add_TextChanged({ Update-FontList })
$script:SearchBox.Add_KeyDown({
    param($s, $e)
    if ($e.KeyCode -eq [System.Windows.Forms.Keys]::Escape) {
        $script:SearchBox.Text = ''
        $e.SuppressKeyPress = $true
    } elseif ($e.KeyCode -eq [System.Windows.Forms.Keys]::Down) {
        [void]$script:List.Focus()
        if ($script:List.SelectedIndex -lt 0 -and $script:List.Items.Count -gt 0) { $script:List.SelectedIndex = 0 }
        $e.SuppressKeyPress = $true
    }
})

$script:SizeBox.Add_ValueChanged({ Set-PreviewSize })
$script:PreviewBox.Add_TextChanged({ $script:List.Invalidate() })

$script:Form.Add_KeyDown({
    param($s, $e)
    if ($e.Control -and $e.KeyCode -eq [System.Windows.Forms.Keys]::F) {
        [void]$script:SearchBox.Focus()
        $script:SearchBox.SelectAll()
        $e.SuppressKeyPress = $true
    }
})

$script:Form.Add_Shown({
    [void][FineNative]::SendMessage($script:SearchBox.Handle, 0x1501, [IntPtr]1, 'Search fonts...')
    [void]$script:SearchBox.Focus()
})

$script:Form.Add_FormClosed({ Clear-FontCache })

# ---------- Initial state and run ----------
Set-PreviewSize
Update-NavButtons
Update-FontList

try {
    [System.Windows.Forms.Application]::Run($script:Form)
} catch {
    [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, $script:AppName, [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
}
