; Inno Setup script for PythonIDE.
;
; Builds PythonIDE-Setup-<version>.exe. When run, the installer:
;   1. looks for Python 3.8 or newer (with Tkinter) on the computer;
;   2. if none is found, installs a bundled Python (32-bit, so it runs on
;      both 32-bit and 64-bit Windows):
;        - Windows 10 / 11:  Python 3.12.10
;        - Windows 7 / 8:    Python 3.8.10 (the last version for these)
;   3. installs PythonIDE and creates Start menu / desktop shortcuts.
;
; Build (on Windows):  ISCC.exe /DAppVersion=1.0.0 installer\PythonIDE.iss
; The Python installers must be in the installer folder. The GitHub workflow
; in .github/workflows/build-installer.yml downloads them.
;
; For testing, "/FORCEPYTHON38=1" on the setup command line makes it choose
; Python 3.8 as it would on Windows 7, and "/TESTPYTHONFAIL=1" makes it act as
; if Python's installer had failed.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#define PythonOld "python-3.8.10.exe"
#define PythonNew "python-3.12.10.exe"

[Setup]
AppId={{8F3C2A51-6B7D-4E2A-9C1F-5D4B3A2E1F00}
AppName=PythonIDE
AppVersion={#AppVersion}
AppVerName=PythonIDE {#AppVersion}
AppPublisher=PythonIDE
DefaultDirName={autopf}\PythonIDE
DefaultGroupName=PythonIDE
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=PythonIDE-Setup-{#AppVersion}
SetupIconFile=..\pythonide\icon.ico
UninstallDisplayIcon={app}\pythonide\icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
; Windows 7 SP1 or newer (Python 3.8 needs SP1).
MinVersion=6.1sp1

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
; Shown on Windows 7 without Service Pack 1 (see MinVersion). Python 3.8
; cannot be installed there, so tell the teacher exactly what to download.
WindowsServicePackRequired=PythonIDE needs Windows 7 Service Pack 1 (SP1). This computer does not have it yet, and Python cannot be installed without it.%n%nHow to fix it (free updates from Microsoft):%n%n1. On a computer with internet, open www.catalog.update.microsoft.com%n2. Search for KB976932 (this is SP1) and download the file for this computer:%n     X86 = 32-bit Windows,  X64 = 64-bit Windows%n     (right-click Computer > Properties > System type shows which)%n3. Also download KB3020369 and KB3125574 (Windows 7, same X86 or X64). Python needs them too.%n4. Copy them to this computer (a pen drive is fine). Install SP1, restart, then KB3020369, then KB3125574, and restart again.%n5. Run this PythonIDE setup again.

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"

[Files]
; Python is installed right after this file is copied (AfterInstall), so it
; is ready before the shortcuts below are created.
Source: "{#PythonOld}"; DestDir: "{tmp}"; Flags: deleteafterinstall; Check: NeedPythonOld; AfterInstall: InstallPython
Source: "{#PythonNew}"; DestDir: "{tmp}"; Flags: deleteafterinstall; Check: NeedPythonNew; AfterInstall: InstallPython
Source: "..\pythonide\*.py"; DestDir: "{app}\pythonide"; Flags: ignoreversion
Source: "..\pythonide\icon.ico"; DestDir: "{app}\pythonide"; Flags: ignoreversion
Source: "..\start.pyw"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Start PythonIDE.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Dirs]
; Teachers drop their own example programs here.
Name: "{app}\examples"; Permissions: users-modify

[Icons]
Name: "{group}\PythonIDE"; Filename: "{code:LaunchFile}"; Parameters: "{code:LaunchParams}"; WorkingDir: "{app}"; IconFilename: "{app}\pythonide\icon.ico"; Comment: "Python editor for students"
Name: "{group}\Teacher examples folder"; Filename: "{app}\examples"
Name: "{group}\Uninstall PythonIDE"; Filename: "{uninstallexe}"
Name: "{autodesktop}\PythonIDE"; Filename: "{code:LaunchFile}"; Parameters: "{code:LaunchParams}"; WorkingDir: "{app}"; IconFilename: "{app}\pythonide\icon.ico"; Comment: "Python editor for students"; Tasks: desktopicon

[Run]
Filename: "{code:LaunchFile}"; Parameters: "{code:LaunchParams}"; WorkingDir: "{app}"; Description: "Start PythonIDE now"; Flags: postinstall nowait skipifsilent; Check: PythonFound

[UninstallDelete]
Type: filesandordirs; Name: "{app}\pythonide\__pycache__"

[Code]
var
  PythonWPath: String;

{ True for registry tags like "3.8", "3.8-32", "3.11" (Python 3.8 or newer). }
function ParseVersion(Tag: String; var Minor: Integer): Boolean;
var
  Dash, Dot, Major: Integer;
  V: String;
begin
  Result := False;
  V := Tag;
  Dash := Pos('-', V);
  if Dash > 0 then
    V := Copy(V, 1, Dash - 1);
  Dot := Pos('.', V);
  if Dot = 0 then
    Exit;
  Major := StrToIntDef(Copy(V, 1, Dot - 1), 0);
  Minor := StrToIntDef(Copy(V, Dot + 1, Length(V)), 0);
  Result := (Major = 3) and (Minor >= 8);
end;

{ Look through one registry view for the newest suitable Python. }
procedure ScanRegistry(Root: Integer; var Best: String; var BestMinor: Integer);
var
  Names: TArrayOfString;
  I, Minor: Integer;
  Dir: String;
begin
  if not RegGetSubkeyNames(Root, 'SOFTWARE\Python\PythonCore', Names) then
    Exit;
  for I := 0 to GetArrayLength(Names) - 1 do
  begin
    if ParseVersion(Names[I], Minor) and (Minor > BestMinor) then
    begin
      if RegQueryStringValue(Root, 'SOFTWARE\Python\PythonCore\' + Names[I] + '\InstallPath', '', Dir) then
      begin
        Dir := AddBackslash(Dir);
        { PythonIDE needs Tkinter, which is an optional part of Python. }
        if FileExists(Dir + 'pythonw.exe') and FileExists(Dir + 'Lib\tkinter\__init__.py') then
        begin
          Best := Dir + 'pythonw.exe';
          BestMinor := Minor;
        end;
      end;
    end;
  end;
end;

function FindPython(): String;
var
  Minor: Integer;
begin
  Result := '';
  Minor := 7;
  if IsWin64 then
    ScanRegistry(HKLM64, Result, Minor);
  ScanRegistry(HKLM32, Result, Minor);
  ScanRegistry(HKCU, Result, Minor);
end;

function IsWindows7(): Boolean;
begin
  Result := (GetWindowsVersion shr 16) = $0601;
end;

{ Python 3.8 on Windows 7 needs update KB2533623 (replaced by KB3063858).
  The Windows 7 "convenience rollup" KB3125574 and later rollups include it.
  Only KB3125574 is still offered for Windows 7 on the Microsoft Update
  Catalog, so that is the one the messages recommend. Look for any of them among the
  installed Windows update packages. If we cannot tell, assume it is there. }
function HasPythonUpdateForWindows7(): Boolean;
var
  Names: TArrayOfString;
  I, Root: Integer;
begin
  Result := True;
  if not IsWindows7() then
    Exit;
  if IsWin64 then
    Root := HKLM64
  else
    Root := HKLM;
  if not RegGetSubkeyNames(Root, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages', Names) then
    Exit;
  for I := 0 to GetArrayLength(Names) - 1 do
  begin
    if (Pos('KB2533623', Names[I]) > 0) or (Pos('KB3063858', Names[I]) > 0) or
       (Pos('KB3125574', Names[I]) > 0) or (Pos('RollupFix', Names[I]) > 0) then
      Exit;
  end;
  Result := False;
end;

function InitializeSetup(): Boolean;
begin
  PythonWPath := FindPython();
  Result := True;
  if (PythonWPath = '') and IsWindows7() and not HasPythonUpdateForWindows7() then
    { SuppressibleMsgBox: a silent install (/SUPPRESSMSGBOXES) does not stop
      here; it carries on, as answering Yes would. }
    Result := SuppressibleMsgBox(
      'Python needs Windows 7 updates that this computer does not seem to have.' + #13#10 + #13#10 +
      'Without them, installing Python will probably fail.' + #13#10 + #13#10 +
      'How to fix it (free, from Microsoft):' + #13#10 +
      '1. On a computer with internet, open www.catalog.update.microsoft.com' + #13#10 +
      '2. Download KB3020369 and KB3125574 for Windows 7: X86 = 32-bit, X64 = 64-bit Windows' + #13#10 +
      '    (right-click Computer > Properties > System type shows which).' + #13#10 +
      '3. Install KB3020369 first, then KB3125574, restart, and run this PythonIDE setup again.' + #13#10 + #13#10 +
      'Do you want to continue anyway?',
      mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDYES) = IDYES;
end;

function NeedPython(): Boolean;
begin
  Result := PythonWPath = '';
end;

{ Windows 7 and 8 cannot run Python newer than 3.8. }
function UseOldPython(): Boolean;
begin
  Result := ((GetWindowsVersion shr 24) < 10) or
            (ExpandConstant('{param:FORCEPYTHON38|0}') = '1');
end;

function NeedPythonOld(): Boolean;
begin
  Result := NeedPython() and UseOldPython();
end;

function NeedPythonNew(): Boolean;
begin
  Result := NeedPython() and not UseOldPython();
end;

function PythonVersionName(): String;
begin
  if UseOldPython() then
    Result := '3.8.10'
  else
    Result := '3.12.10';
end;

function PythonInstallerName(): String;
begin
  if UseOldPython() then
    Result := '{#PythonOld}'
  else
    Result := '{#PythonNew}';
end;

function PythonDir(): String;
begin
  if UseOldPython() then
    Result := ExpandConstant('{commonpf32}\Python38-32')
  else
    Result := ExpandConstant('{commonpf32}\Python312-32');
end;

function PythonLogFile(): String;
begin
  Result := ExpandConstant('{commonappdata}\PythonIDE\python-install.log');
end;

procedure InstallPython();
var
  Code: Integer;
  Params, Advice: String;
begin
  WizardForm.StatusLabel.Caption := 'Installing Python ' + PythonVersionName() + '. This can take a few minutes...';
  { /passive shows Python's progress bar; a silent setup stays fully silent.
    The "py" launcher is left out: PythonIDE does not need it, and an
    existing newer launcher makes the Python 3.8 installer stop and ask. }
  if WizardSilent() then
    Params := '/quiet'
  else
    Params := '/passive';
  Params := Params + ' InstallAllUsers=1 PrependPath=1 Include_tcltk=1 Include_pip=1 ' +
            'Include_launcher=0 Include_test=0 Include_doc=0 AssociateFiles=0 ' +
            'Shortcuts=1 TargetDir="' + PythonDir() + '"';
  { Python's installer writes its own log, so a failure can be looked into. }
  ForceDirectories(ExtractFileDir(PythonLogFile()));
  Params := Params + ' /log "' + PythonLogFile() + '"';
  if ExpandConstant('{param:TESTPYTHONFAIL|0}') = '1' then
    Code := 1  { for the automatic tests: behave as if Python's installer failed }
  else if not Exec(ExpandConstant('{tmp}\') + PythonInstallerName(), Params, '', SW_SHOW,
                   ewWaitUntilTerminated, Code) then
    Code := -1;
  if (Code <> 0) and (Code <> 3010) then
  begin
    if IsWindows7() then
      Advice := 'On Windows 7 this is usually because a Windows update Python needs is missing. ' +
                'From www.catalog.update.microsoft.com download KB3020369 and KB3125574 for Windows 7 ' +
                '(X86 = 32-bit, X64 = 64-bit Windows), install them in that order, restart, and run this ' +
                'PythonIDE setup again.'
    else
      Advice := 'Restart the computer and run this PythonIDE setup again. If it still fails, install ' +
                'Python ' + PythonVersionName() + ' from python.org, then run this setup again.';
    SuppressibleMsgBox('Python could not be installed (error code ' + IntToStr(Code) + ').' + #13#10 + #13#10 +
           Advice + #13#10 + #13#10 +
           'Details are in ' + PythonLogFile() + #13#10 + #13#10 +
           'PythonIDE itself will still be installed. Until Python is installed, its shortcut ' +
           'explains what to do.',
           mbError, MB_OK, IDOK);
  end;
  PythonWPath := FindPython();
end;

{ Used by the shortcuts. With Python: pythonw.exe start.pyw. Without Python
  (its install failed): "Start PythonIDE.bat", which says what to do, instead
  of a shortcut to a pythonw.exe that does not exist. Running this setup again
  after Python is installed fixes the shortcuts. }
function LaunchFile(Param: String): String;
begin
  if PythonWPath = '' then
    PythonWPath := FindPython();
  if PythonWPath <> '' then
    Result := PythonWPath
  else
    Result := ExpandConstant('{app}\Start PythonIDE.bat');
end;

function LaunchParams(Param: String): String;
begin
  if PythonWPath <> '' then
    Result := '"' + ExpandConstant('{app}\start.pyw') + '"'
  else
    Result := '';
end;

function PythonFound(): Boolean;
begin
  Result := PythonWPath <> '';
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo,
  MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: String): String;
begin
  Result := MemoDirInfo + NewLine + NewLine;
  if MemoTasksInfo <> '' then
    Result := Result + MemoTasksInfo + NewLine + NewLine;
  Result := Result + 'Python:' + NewLine;
  if PythonWPath = '' then
    Result := Result + Space + 'Python ' + PythonVersionName() + ' will be installed (no suitable Python was found).'
  else
    Result := Result + Space + 'Already installed, will be used: ' + PythonWPath;
end;
