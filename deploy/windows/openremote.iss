; OpenRemote Custom Windows x64 Installer (Inno Setup)
; Packages the complete Release bundle including bundled EasyTier no-TUN core.

#ifndef AppVersion
  #define AppVersion "0.4.2-custom"
#endif

#ifndef SourceDir
  #define SourceDir "..\..\apps\openremote\build\windows\x64\runner\Release"
#endif

#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif

[Setup]
AppId={{9B7F5F2E-7C64-4C93-A25D-8F59C8C7E201}
AppName=OpenRemote
AppVersion={#AppVersion}
AppPublisher=OpenRemote Custom Build
AppPublisherURL=https://github.com/lsx626/open-remote
AppSupportURL=https://github.com/lsx626/open-remote
DefaultDirName={autopf}\OpenRemote
DefaultGroupName=OpenRemote
AllowNoIcons=yes
LicenseFile={#SourceDir}\LICENSE.txt
OutputDir={#OutputDir}
OutputBaseFilename=OpenRemote-Setup-x64-custom
SetupIconFile=..\..\apps\openremote\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\OpenRemote.exe
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Default.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\OpenRemote"; Filename: "{app}\OpenRemote.exe"
Name: "{autodesktop}\OpenRemote"; Filename: "{app}\OpenRemote.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\OpenRemote.exe"; Description: "{cm:LaunchProgram,OpenRemote}"; Flags: nowait postinstall skipifsilent
