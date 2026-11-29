; SPDX-License-Identifier: GPL-3.0-only
[Setup]
AppId=xyz.younglion.Calendar
AppName=YoungLion Calendar
AppVersion={#Version}
DefaultDirName={autopf}\YoungLion Calendar
DefaultGroupName=YoungLion Calendar
ArchitecturesAllowed={#Architecture}
ArchitecturesInstallIn64BitMode={#Architecture}
PrivilegesRequired=lowest
OutputDir=dist
OutputBaseFilename=younglion-calendar-{#Version}-windows-{#AssetArchitecture}-setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\CalendarApp.exe
LicenseFile=..\..\COPYING

[Files]
Source: "{#Stage}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\YoungLion Calendar"; Filename: "{app}\CalendarApp.exe"
