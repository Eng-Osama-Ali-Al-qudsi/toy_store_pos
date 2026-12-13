[CmdletBinding()]
param([switch]$Format, [switch]$Release, [switch]$SkipBuild, [switch]$HostTests)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$pubspec = Join-Path $PSScriptRoot 'pubspec.yaml'
if (!(Test-Path -LiteralPath $pubspec) -or !(Test-Path -LiteralPath 'lib\main.dart')) { throw 'Not the retail Flutter project root.' }
$spec = Get-Content -LiteralPath $pubspec -Raw
if ($spec -notmatch '(?m)^name:\s*toy_store_pos\s*$' -or $spec -notmatch '(?m)^version:\s*9\.1\.1\+15\s*$') { throw 'Wrong project or version; expected toy_store_pos 9.1.1+15.' }
$LogDir = Join-Path $PSScriptRoot ('verification_logs\' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff'))
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$Log = Join-Path $LogDir 'verification.txt'
$script:Results = @()
function Write-Evidence([string]$Message) {
    Write-Host $Message
    Add-Content -LiteralPath $Log -Value $Message -Encoding UTF8
}
function Invoke-Recorded([string]$Name, [string]$Exe, [string[]]$ArgsList) {
    $path = Join-Path $LogDir ($Name + '.txt')
    Write-Evidence ("`n> $Exe " + ($ArgsList -join ' '))
    try {
        $cmd = Get-Command $Exe -ErrorAction Stop
        Write-Evidence ('Executable: ' + $cmd.Source)
        $previous = $ErrorActionPreference
        try {
            # Windows PowerShell 5.1 can wrap native stderr as ErrorRecord.
            # Continue capturing it; LASTEXITCODE, not stderr presence, gates success.
            $ErrorActionPreference = 'Continue'
            $global:LASTEXITCODE = 999
            & $cmd.Source @ArgsList 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath $path
            $code = $LASTEXITCODE
        } finally { $ErrorActionPreference = $previous }
    } catch {
        $code = 998
        $_ | Out-String | Out-File -FilePath $path -Encoding UTF8 -Append
    }
    Write-Evidence ("$Name EXIT_CODE=$code LOG=$path")
    $script:Results += [pscustomobject]@{Stage=$Name;ExitCode=$code;Log=$path}
    if (Test-Path -LiteralPath $path) { Get-Content -LiteralPath $path | Add-Content -LiteralPath $Log -Encoding UTF8 }
    $script:LastStageCode = $code
}
Write-Evidence ('Project: ' + $PSScriptRoot)
Write-Evidence 'Version: toy_store_pos 9.1.1+15'
Write-Evidence ('Source pubspec SHA256: ' + (Get-FileHash -LiteralPath $pubspec -Algorithm SHA256).Hash)
try {
    if ($HostTests) {
        $env:PYTHONDONTWRITEBYTECODE = '1'
        Invoke-Recorded 'host_tests' 'python' @('-m','unittest','discover','-s','tools','-p','verify_*.py','-v')
    }
    Invoke-Recorded 'flutter_version' 'flutter' @('--version')
    Invoke-Recorded 'dart_version' 'dart' @('--version')
    Invoke-Recorded 'doctor' 'flutter' @('doctor','-v')
    Invoke-Recorded 'pub_get' 'flutter' @('pub','get')
    if ($script:LastStageCode -ne 0) { throw 'Dependency resolution failed; analyze, test and build were not run.' }
    # Inspect the freshly resolved lockfile, not a stale package-cache path.
    $lockPath = Join-Path $PSScriptRoot 'pubspec.lock'
    if (!(Test-Path -LiteralPath $lockPath)) { throw 'pub get did not produce pubspec.lock.' }
    Copy-Item -LiteralPath $lockPath -Destination (Join-Path $LogDir 'resolved_pubspec.lock')
    Write-Evidence ('Resolved lockfile SHA256: ' + (Get-FileHash -LiteralPath $lockPath -Algorithm SHA256).Hash)
    $locked = @{}
    $package = $null
    foreach ($line in Get-Content -LiteralPath $lockPath) {
        if ($line -match '^  ([A-Za-z0-9_]+):$') { $package = $Matches[1] }
        elseif ($line -match '^    version:\s*"?([^"\s]+)"?\s*$' -and $package) {
            $locked[$package] = $Matches[1]
        }
    }
    Write-Evidence ('Resolved FFI: ' + $locked['sqflite_common_ffi'] + '; sqlite3: ' + $locked['sqlite3'])
    if ($locked['sqflite_common_ffi'] -ne '2.3.5' -or $locked['sqlite3'] -ne '2.9.4') {
        throw 'Incompatible test dependency resolution; expected sqflite_common_ffi 2.3.5 and sqlite3 2.9.4.'
    }
    if ($Format) {
        Invoke-Recorded 'format' 'dart' @('format','lib','test')
    } else {
        Invoke-Recorded 'format' 'dart' @('format','lib/app.dart','lib/core/constants/app_constants.dart','lib/core/theme/appearance_picker.dart','lib/modules/manager/presentation/screens/wallets_screen.dart','lib/modules/manager/presentation/screens/display_preferences_screen.dart','test/v6_display_widget_test.dart','test/v911_picker_regression_test.dart')
    }
    if ($script:LastStageCode -ne 0) { throw 'Dart formatting/parsing failed; fix the reported source errors first.' }
    Invoke-Recorded 'analyze' 'flutter' @('analyze','--fatal-infos','--fatal-warnings')
    # Run test and build independently even if analysis reports diagnostics.
    Invoke-Recorded 'display_widget_test' 'flutter' @('test','test/v6_display_widget_test.dart','--reporter','expanded')
    Invoke-Recorded 'receipt_widget_test' 'flutter' @('test','test/v7_receipt_widget_test.dart','--reporter','expanded')
    Invoke-Recorded 'onboarding_widget_test' 'flutter' @('test','test/v8_experience_test.dart','--reporter','expanded')
    Invoke-Recorded 'v9_experience' 'flutter' @('test','test/v9_presentation_test.dart','--reporter','expanded')
    Invoke-Recorded 'v91_experience' 'flutter' @('test','test/v91_experience_test.dart','--reporter','expanded')
    Invoke-Recorded 'picker_regression_test' 'flutter' @('test','test/v911_picker_regression_test.dart','--reporter','expanded')
    Invoke-Recorded 'test' 'flutter' @('test','--reporter','expanded')
    if (!$SkipBuild) {
        Invoke-Recorded 'apk_debug' 'flutter' @('build','apk','--debug')
        if ($script:LastStageCode -eq 0) {
            $apk = Join-Path $PSScriptRoot 'build\app\outputs\flutter-apk\app-debug.apk'
            if (!(Test-Path -LiteralPath $apk)) { throw 'Build exit 0 but APK not found.' }
            Write-Evidence ('APK SHA256: ' + (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash)
        }
    } else { Write-Evidence 'APK DEBUG NOT RUN (-SkipBuild)' }
    Write-Evidence 'Android runtime: NOT RUN by this script; follow docs/ANDROID_RUNTIME_TEST_REPORT.md on a test device.'
    if ($Release) {
        Write-Evidence 'Release requires external RETAIL_* signing credentials; verify original certificate before update. Secrets are not logged.'
        Invoke-Recorded 'apk_release' 'flutter' @('build','apk','--release')
    }
} catch {
    Write-Evidence ('FATAL: ' + $_.Exception.Message)
    $script:Results += [pscustomobject]@{Stage='script';ExitCode=1;Log=$Log}
} finally {
    $script:Results | Export-Csv -LiteralPath (Join-Path $LogDir 'results.csv') -NoTypeInformation -Encoding UTF8
    $script:Results | Format-Table -AutoSize
    Write-Evidence ('Evidence directory: ' + $LogDir)
    if (@($script:Results | Where-Object {$_.ExitCode -ne 0}).Count -gt 0) {
        Write-Evidence 'FINAL RESULT: CHECKS FAILED'
    } elseif ($SkipBuild -and !$Release) {
        Write-Evidence 'FINAL RESULT: SELECTED CHECKS PASSED (APK NOT RUN)'
    } else {
        Write-Evidence 'FINAL RESULT: ALL REQUESTED CHECKS PASSED'
    }
    # Archive exact logs, exit-code CSV and resolved lockfile for the next review.
    try {
        $archive = $LogDir + '.zip'
        Compress-Archive -Path (Join-Path $LogDir '*') -DestinationPath $archive -ErrorAction Stop
        Write-Host ('Evidence ZIP: ' + $archive)
    } catch {
        Write-Warning ('Could not archive logs; raw evidence is still available: ' + $_.Exception.Message)
    }
}
if (@($script:Results | Where-Object {$_.ExitCode -ne 0}).Count -gt 0) { exit 1 }
exit 0
