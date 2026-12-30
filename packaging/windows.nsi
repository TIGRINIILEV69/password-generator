Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
Name "Vanguard"
OutFile "..\dist\Vanguard-Setup-x64.exe"
RequestExecutionLevel user
SetCompressor /SOLID lzma
!define MUI_ICON "..\assets\vanguard.ico"
!define MUI_UNICON "..\assets\vanguard.ico"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Vanguard"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\app\vanguard.exe"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Vanguard requires 64-bit Windows."
    Abort
  ${EndIf}
  StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Vanguard"
FunctionEnd

Section "Vanguard"
  SetOutPath "$INSTDIR\app"
  File /r "..\build\windows\app\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Vanguard.lnk" "$INSTDIR\app\vanguard.exe"
  CreateShortcut "$DESKTOP\Vanguard.lnk" "$INSTDIR\app\vanguard.exe"
  WriteRegStr HKCU "${KEY}" "DisplayName" "Vanguard"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "1.3.0"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\app\vanguard.exe"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\Vanguard.lnk"
  Delete "$DESKTOP\Vanguard.lnk"
  DeleteRegKey HKCU "${KEY}"
  !include "..\build\windows\uninstall.nsh"
  RMDir "$INSTDIR\app"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
