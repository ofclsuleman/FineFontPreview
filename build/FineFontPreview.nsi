; Fine Font Preview - installer script (NSIS 3.x)
;
; Build from the build folder:
;   makensis FineFontPreview.nsi
; build.ps1 passes APP_VERSION and APP_VERSION4 automatically.
; The source and output paths can be overridden with /D on the makensis command
; line (for example on non-Windows machines that use forward slashes).

!ifndef APP_VERSION
  !define APP_VERSION "1.0.0"
!endif
!ifndef APP_VERSION4
  !define APP_VERSION4 "1.0.0.0"
!endif

!ifndef SRC_APP_EXE
  !define SRC_APP_EXE   "..\app\FineFontPreview.exe"
!endif
!ifndef SRC_PS1
  !define SRC_PS1       "..\app\FineFontPreview.ps1"
!endif
!ifndef SRC_ICO
  !define SRC_ICO       "..\app\FineFontPreview.ico"
!endif
!ifndef SRC_README
  !define SRC_README    "..\README.md"
!endif
!ifndef SRC_LICENSE
  !define SRC_LICENSE   "..\LICENSE.txt"
!endif
!ifndef SRC_CHANGELOG
  !define SRC_CHANGELOG "..\CHANGELOG.md"
!endif
!ifndef OUT_FILE
  !define OUT_FILE      "..\installer\FineFontPreview-Setup.exe"
!endif

!define APP_NAME    "Fine Font Preview"
!define APP_EXE     "FineFontPreview.exe"
!define COMPANY     "Fine Soft & Tech"
!define APP_WEB     "https://github.com/ofclsuleman"
!define REG_KEY     "Software\${COMPANY}\${APP_NAME}"
!define UNINST_KEY  "Software\Microsoft\Windows\CurrentVersion\Uninstall\FineFontPreview"

Name "${APP_NAME} ${APP_VERSION}"
OutFile "${OUT_FILE}"
InstallDir "$PROGRAMFILES\${COMPANY}\${APP_NAME}"
InstallDirRegKey HKLM "${REG_KEY}" "InstallDir"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
Unicode true
BrandingText "${COMPANY}"

VIProductVersion "${APP_VERSION4}"
VIAddVersionKey "ProductName"     "${APP_NAME}"
VIAddVersionKey "CompanyName"     "${COMPANY}"
VIAddVersionKey "FileDescription" "${APP_NAME} Setup"
VIAddVersionKey "FileVersion"     "${APP_VERSION}"
VIAddVersionKey "ProductVersion"  "${APP_VERSION}"
VIAddVersionKey "LegalCopyright"  "Copyright (c) 2026 ${COMPANY}"

!include "MUI2.nsh"

!define MUI_ABORTWARNING
!define MUI_ICON    "${SRC_ICO}"
!define MUI_UNICON  "${SRC_ICO}"
!define MUI_FINISHPAGE_RUN       "$INSTDIR\${APP_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT  "Start ${APP_NAME}"
!define MUI_FINISHPAGE_LINK      "Visit ${COMPANY} on GitHub"
!define MUI_FINISHPAGE_LINK_LOCATION "${APP_WEB}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${SRC_LICENSE}"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

; Install for all users, so Start menu and desktop shortcuts are shared
Function .onInit
  SetShellVarContext all
FunctionEnd

Function un.onInit
  SetShellVarContext all
FunctionEnd

Section "Program files (required)" SEC_MAIN
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${SRC_APP_EXE}"
  File "${SRC_PS1}"
  File "${SRC_ICO}"
  File "${SRC_README}"
  File "${SRC_LICENSE}"
  File "${SRC_CHANGELOG}"

  WriteUninstaller "$INSTDIR\Uninstall.exe"

  WriteRegStr HKLM "${REG_KEY}" "InstallDir" "$INSTDIR"

  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayName"     "${APP_NAME}"
  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayVersion"  "${APP_VERSION}"
  WriteRegStr   HKLM "${UNINST_KEY}" "Publisher"       "${COMPANY}"
  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayIcon"     "$INSTDIR\FineFontPreview.ico"
  WriteRegStr   HKLM "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr   HKLM "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr   HKLM "${UNINST_KEY}" "URLInfoAbout"    "${APP_WEB}"
  WriteRegStr   HKLM "${UNINST_KEY}" "HelpLink"        "${APP_WEB}"
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "Start Menu shortcuts" SEC_START
  CreateDirectory "$SMPROGRAMS\${COMPANY}"
  CreateShortcut  "$SMPROGRAMS\${COMPANY}\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\FineFontPreview.ico" 0
  CreateShortcut  "$SMPROGRAMS\${COMPANY}\Uninstall ${APP_NAME}.lnk" "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Desktop shortcut" SEC_DESKTOP
  CreateShortcut "$DESKTOP\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\FineFontPreview.ico" 0
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_MAIN}    "The application files and the uninstaller."
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_START}   "Shortcuts in the Start menu."
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_DESKTOP} "A shortcut on the desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  Delete "$INSTDIR\${APP_EXE}"
  Delete "$INSTDIR\FineFontPreview.ps1"
  Delete "$INSTDIR\FineFontPreview.ico"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\CHANGELOG.md"
  Delete "$INSTDIR\Uninstall.exe"

  Delete "$SMPROGRAMS\${COMPANY}\${APP_NAME}.lnk"
  Delete "$SMPROGRAMS\${COMPANY}\Uninstall ${APP_NAME}.lnk"
  RMDir  "$SMPROGRAMS\${COMPANY}"
  Delete "$DESKTOP\${APP_NAME}.lnk"

  RMDir "$INSTDIR"

  DeleteRegKey HKLM "${UNINST_KEY}"
  DeleteRegKey HKLM "${REG_KEY}"
SectionEnd
