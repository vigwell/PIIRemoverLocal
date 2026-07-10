; PIIRemover Installer Script
; Created with Inno Setup
; This script creates a professional Windows installer for PIIRemover

[Setup]
AppName=PIIRemover
AppVersion=1.0.0
AppPublisher=Vig S
AppPublisherURL=https://github.com/vigwell/PIIRemoverLocal
AppSupportURL=https://github.com/vigwell/PIIRemoverLocal
AppUpdatesURL=https://github.com/vigwell/PIIRemoverLocal
DefaultDirName={pf}\PIIRemover
DefaultGroupName=PIIRemover
AllowNoIcons=yes
LicenseFile=LICENSE
OutputBaseFilename=PIIRemover-Setup-v1.0.0
OutputDir=dist\installer
Compression=lzma
SolidCompression=yes
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
SetupIconFile=
WizardStyle=modern
UninstallDisplayIcon={app}\PIIRemover.exe
Uninstallable=yes

; Show finish page with launch option
ShowLanguageDialog=no
LanguageDetectionMethod=none
MinVersion=0,6.1

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIconTask}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "quicklaunchicon"; Description: "{cm:CreateQuickLaunchIconTask}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked, skipifsolutionexists
Name: "startmenu"; Description: "Create Start Menu shortcuts"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checked

[Files]
; Copy executable files
Source: "dist\PIIRemover.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\pii-remover-cli.exe"; DestDir: "{app}"; Flags: ignoreversion

; Copy Tesseract OCR engine and dependencies
Source: "dist\tesseract\*"; DestDir: "{app}\tesseract"; Flags: ignoreversion recursesubdirs createallsubdirs

; Copy documentation
Source: "LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "guides\QUICKSTART_EXE.md"; DestDir: "{app}\docs"; DestName: "QuickStart.md"; Flags: ignoreversion
Source: "guides\USAGE_EXAMPLES.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "guides\MULTILINGUAL_GUIDE.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "deployment\DEPLOYMENT_READY.md"; DestDir: "{app}\docs"; DestName: "Features.md"; Flags: ignoreversion

; Copy sample files
Source: "samples\sample_input.txt"; DestDir: "{app}\samples"; Flags: ignoreversion

[Icons]
Name: "{group}\PIIRemover (GUI)"; Filename: "{app}\PIIRemover.exe"; IconIndex: 0; Comment: "PII Remover - Graphical Interface"
Name: "{group}\PIIRemover (CLI)"; Filename: "{cmd}"; Parameters: "/K cd /d ""{app}"" && echo Use: pii-remover-cli.exe <file.txt> --detect-only"; Comment: "PII Remover - Command Line"
Name: "{group}\Documentation"; Filename: "{app}\docs"; Comment: "User Guide and Documentation"
Name: "{group}\Uninstall PIIRemover"; Filename: "{uninstallexe}"; Comment: "Remove PIIRemover"
Name: "{autodesktop}\PIIRemover"; Filename: "{app}\PIIRemover.exe"; Tasks: desktopicon; Comment: "PII Remover - Double-click to launch"
Name: "{userappdata}\Microsoft\Internet Explorer\Quick Launch\PIIRemover"; Filename: "{app}\PIIRemover.exe"; Tasks: quicklaunchicon; Comment: "PIIRemover"

[Run]
Filename: "{app}\PIIRemover.exe"; Description: "{cm:LaunchProgram,PIIRemover}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: dirifempty; Name: "{app}"
Type: dirifempty; Name: "{app}\docs"
Type: dirifempty; Name: "{app}\samples"
Type: dirifempty; Name: "{app}\tesseract"

[Code]
{ Optional: Custom code for advanced features }
procedure InitializeWizard;
begin
  { Custom initialization if needed }
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    { Post-installation tasks }
    MsgBox('PIIRemover installed successfully!' + #13 + #13 +
           'GUI: Click PIIRemover on your desktop or Start Menu' + #13 +
           'CLI: Open command prompt in the installation folder' + #13 + #13 +
           'For help, see: ' + ExpandConstant('{app}') + '\docs\QuickStart.md',
           mbInformation, MB_OK);
  end;
end;

[Messages]
BeveledLabel=PIIRemover v1.0.0 - Professional PII Detection & Removal
SetupWindowTitle=PIIRemover Setup
WelcomeLabel1=Welcome to PIIRemover Setup
WelcomeLabel2=This will install PIIRemover on your computer.%n%nPIIRemover detects and removes personally identifiable information (PII) from your files.%n%nNo additional setup required - everything is included.
