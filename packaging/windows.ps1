# Run in PowerShell with Qt 6 for MinGW, MinGW and NSIS 3 installed.
$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot\.."
$root = (Get-Location).Path
$stage = "$root\build\windows\app"
New-Item -ItemType Directory -Force "$root\dist" | Out-Null
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory $stage | Out-Null

function Build-QtProject($name, $project) {
    $out = "$root\build\windows\$name"
    New-Item -ItemType Directory -Force $out | Out-Null
    Push-Location $out
    try {
        qmake "$root\$project" 'CONFIG+=release' 'CONFIG-=debug_and_release' 'DESTDIR=.'
        if ($LASTEXITCODE) { throw "qmake failed for $name" }
        mingw32-make -j4
        if ($LASTEXITCODE) { throw "Build failed for $name" }
    } finally { Pop-Location }
}

Build-QtProject 'tests' 'tests\tests.pro'
Build-QtProject 'release' 'vanguard.pro'
$env:QT_QPA_PLATFORM = 'offscreen'
$env:QT_QUICK_BACKEND = 'software'
& "$root\build\windows\tests\vanguard-tests.exe" -o '-,txt'
if ($LASTEXITCODE) { throw 'Tests failed' }
Remove-Item Env:QT_QPA_PLATFORM, Env:QT_QUICK_BACKEND

Copy-Item "$root\build\windows\release\vanguard.exe" $stage
windeployqt --release --compiler-runtime --no-translations --qmldir "$root\ui" "$stage\vanguard.exe"
if ($LASTEXITCODE) { throw 'Qt deployment failed' }
Copy-Item LICENSE, packaging\THIRD-PARTY.txt $stage
Copy-Item -Recurse packaging\licenses $stage

# Only uninstall files from our package. Leave user-added files intact.
$cleanup = foreach ($item in (Get-ChildItem $stage -Recurse | Sort-Object FullName -Descending)) {
    $relative = $item.FullName.Substring($stage.Length + 1).Replace('$', '$$')
    $command = if ($item.PSIsContainer) { 'RMDir' } else { 'Delete' }
    '{0} "$INSTDIR\app\{1}"' -f $command, $relative
}
$cleanup | Set-Content "$root\build\windows\uninstall.nsh" -Encoding UTF8

$nsis = "${env:ProgramFiles(x86)}\NSIS\makensis.exe"
if (!(Test-Path $nsis)) { $nsis = 'makensis.exe' }
& $nsis /V2 packaging\windows.nsi
if ($LASTEXITCODE) { throw 'Installer creation failed' }
