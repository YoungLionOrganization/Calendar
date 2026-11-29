# SPDX-License-Identifier: GPL-3.0-only
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$stage = Join-Path $env:RUNNER_TEMP 'calendar-stage'
$out = Join-Path $PWD 'dist'
New-Item -ItemType Directory -Force $out | Out-Null

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$env:RUNNER_TEMP/libical"
cmake --build build --parallel 3
ctest --test-dir build --output-on-failure
cmake --install build --prefix $stage
$exe = Join-Path $stage 'bin/CalendarApp.exe'
& "$env:QT_ROOT_DIR/bin/windeployqt.exe" --release --compiler-runtime --qmldir "$PWD" $exe
Move-Item -Path "$stage/bin/*" -Destination $stage
Copy-Item COPYING $stage
$asset = "younglion-calendar-$env:VERSION-windows-$env:ARCH"
Compress-Archive -Path "$stage/*" -DestinationPath "$out/$asset.zip"

$compiler = Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6/ISCC.exe'
if (-not (Test-Path $compiler)) {
    choco install innosetup --no-progress -y
}
& $compiler "/DVersion=$env:VERSION" "/DArchitecture=$env:SETUP_ARCH" "/DAssetArchitecture=$env:ARCH" "/DStage=$stage" "/O$out" 'packaging/release/Calendar.iss'

$env:QT_FORCE_STDERR_LOGGING = '1'
foreach ($variable in @('QT_PLUGIN_PATH', 'QT_QPA_PLATFORM_PLUGIN_PATH', 'QML_IMPORT_PATH', 'QML2_IMPORT_PATH')) {
    Remove-Item -Path "Env:$variable" -ErrorAction SilentlyContinue
}
$env:PATH = "$env:SystemRoot\System32;$env:SystemRoot"
$install = Join-Path $env:RUNNER_TEMP 'calendar-installed'
$p = Start-Process "$out/$asset-setup.exe" -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/DIR=$install") -PassThru -Wait
if ($p.ExitCode -ne 0) { throw "Installer failed with exit code $($p.ExitCode)" }
foreach ($folder in @($stage, $install)) {
    $started = Get-Date
    Write-Host "Testing $folder"
    $log = Join-Path $env:RUNNER_TEMP 'calendar-startup.log'
    $p = Start-Process "$folder/CalendarApp.exe" -WorkingDirectory $folder -ArgumentList '--smoke-test' -RedirectStandardError $log -PassThru
    if (-not $p.WaitForExit(30000)) { $p.Kill(); throw 'Calendar startup timed out' }
    if (Test-Path $log) { Get-Content $log }
    if ($p.ExitCode -ne 0) {
        Start-Sleep -Seconds 3
        Get-WinEvent -FilterHashtable @{LogName='Application'; Id=1000; StartTime=$started} -ErrorAction SilentlyContinue |
            Select-Object -First 3 -ExpandProperty Message
        throw "Calendar startup failed with exit code $($p.ExitCode)"
    }
}
