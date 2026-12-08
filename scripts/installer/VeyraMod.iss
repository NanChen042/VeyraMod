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
  #define AppVersion "2.2.5-mod"
#endif
#ifndef NumericVersion
  #define NumericVersion "2.2.5"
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
DefaultDirName={localappdata}\Programs\VeyraMod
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
VersionInfoVersion={#NumericVersion}.0
VersionInfoProductName=VeyraMod
VersionInfoDescription=VeyraMod Setup ({#AppVersion})
VersionInfoCompany=VeyraMod (NanChen042)

[Languages]
#ifdef HasZhCN
Name: "zhcn"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
#endif
Name: "en"; MessagesFile: "compiler:Default.isl"

[Messages]
#ifdef HasZhCN
zhcn.WelcomeLabel2=此向导将为当前 Windows 用户安装或升级 VeyraMod {#AppVersion}。%n%n覆盖升级时将自动保留已有的显卡运行库（runtime）、游戏字幕库（GameSub）与全部个人配置。
#endif
en.WelcomeLabel2=This wizard will install or upgrade VeyraMod {#AppVersion} for your Windows account.%n%nUpgrading over an existing folder preserves your runtime/, GameSub/ databases, and personal settings.

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式 (Create a desktop shortcut)"; GroupDescription: "附加快捷方式 (Additional icons):"; Flags: checkedonce

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\VeyraMod"; Filename: "{app}\veyra_qml_ui.exe"; WorkingDir: "{app}"
Name: "{group}\卸载 VeyraMod (Uninstall)"; Filename: "{uninstallexe}"
Name: "{userdesktop}\VeyraMod"; Filename: "{app}\veyra_qml_ui.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\veyra_qml_ui.exe"; Description: "立即启动 VeyraMod (Launch VeyraMod)"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent
