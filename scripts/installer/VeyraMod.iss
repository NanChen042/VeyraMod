; VeyraMod Windows Installer (Inno Setup 6)
; Lightweight (~50 MB) per-user installer & in-place updater.
; Preserves existing runtime/, runtime_local/, GameSub/, logs/, and user data on upgrade/uninstall.

#ifndef StageDir
  #error StageDir must be defined via /DStageDir=...
#endif
#ifndef OutputDir
  #error OutputDir must be defined via /DOutputDir=...
#endif
#ifndef AppVersion
  #define AppVersion "2.2.5.1-mod"
#endif
#ifndef NumericVersion
  #define NumericVersion "2.2.5.1"
#endif
#ifndef OutputBaseName
  #define OutputBaseName "VeyraMod-" + AppVersion + "-win64-Setup"
#endif
#ifndef AppIcon
  #define AppIcon "..\..\assets\veyra.ico"
#endif

[Setup]
AppId={{7B6A9F12-4D3C-4E81-A95B-2C1E8D04F6A1}}
AppName=VeyraMod
AppVersion={#AppVersion}
AppVerName=VeyraMod {#AppVersion}
AppPublisher=VeyraMod (NanChen042)
AppPublisherURL=https://github.com/NanChen042/VeyraMod
AppSupportURL=https://github.com/NanChen042/VeyraMod/issues
AppUpdatesURL=https://github.com/NanChen042/VeyraMod/releases
DefaultDirName={code:DefaultInstallDir}
DefaultGroupName=VeyraMod
PrivilegesRequired=lowest
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
MinVersion=10.0.19041
SetupMutex=VeyraMod.Windows.Setup
DisableWelcomePage=no
DisableDirPage=no
DisableProgramGroupPage=yes
UsePreviousAppDir=yes
UsePreviousTasks=yes
DirExistsWarning=no
AllowRootDirectory=no
CloseApplications=yes
CloseApplicationsFilter=veyra_qml_ui.exe,veyra_frame_analyzer.exe
RestartApplications=no
UninstallDisplayName=VeyraMod
UninstallDisplayIcon={app}\veyra_qml_ui.exe
SetupIconFile={#AppIcon}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseName}
VersionInfoVersion={#NumericVersion}
VersionInfoProductName=VeyraMod
VersionInfoDescription=VeyraMod 安装程序 ({#AppVersion})
VersionInfoCompany=VeyraMod (NanChen042)

[Languages]
Name: "zhcn"; MessagesFile: "compiler:Default.isl,ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加快捷方式："; Flags: checkedonce

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\VeyraMod"; Filename: "{app}\veyra_qml_ui.exe"; WorkingDir: "{app}"
Name: "{group}\卸载 VeyraMod"; Filename: "{uninstallexe}"
Name: "{userdesktop}\VeyraMod"; Filename: "{app}\veyra_qml_ui.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\veyra_qml_ui.exe"; Description: "安装完成后立即启动 VeyraMod"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\veyra_qml_ui.exe"; WorkingDir: "{app}"; Flags: nowait skipifnotsilent; Check: WantsSilentRelaunch

[Code]
function DefaultInstallDir(Param: String): String;
begin
  if DirExists('D:\') then
    Result := 'D:\Game\VeyraMod'
  else
    Result := ExpandConstant('{localappdata}\Programs\VeyraMod');
end;

function WantsSilentRelaunch: Boolean;
begin
  Result := ExpandConstant('{param:AUTOSTART|0}') = '1';
end;
