# V8 Android release signing — not executed in host
The existing release build used debug signing. `android/app/build.gradle` now requires an existing external absolute keystore path outside the repository and four environment variables for any app release task. Debug builds use the normal debug signing configuration; release never falls back to debug. No credentials, keys, or signing configuration files are included. AGP, Gradle, Kotlin, SDK, application ID and dependencies remain unchanged.

Use the SAME signing certificate as the installed application if distributing an in-place update (or the original Play signing path if Play App Signing applies). Changing signing keys can prevent Android updating the existing application. Do not uninstall a real store's app to bypass signature errors. A debug APK signed with a development key is not necessarily update-compatible with a production APK. A new key only works for a new installation unless an authorized Android key rotation/distribution mechanism is correctly configured.

PowerShell, from project root (use a separate private terminal; do not use Start-Transcript or pass secrets as CLI arguments):
```powershell
$env:RETAIL_KEYSTORE_PATH = Read-Host 'Absolute path to existing keystore outside project'
$env:RETAIL_KEY_ALIAS = Read-Host 'Existing key alias'
$storeSecret = Read-Host 'Keystore password' -AsSecureString
$keySecret = Read-Host 'Key password' -AsSecureString
$env:RETAIL_KEYSTORE_PASSWORD = [System.Net.NetworkCredential]::new('', $storeSecret).Password
$env:RETAIL_KEY_PASSWORD = [System.Net.NetworkCredential]::new('', $keySecret).Password
try {
    flutter build apk --release
    if ($LASTEXITCODE -ne 0) { throw 'Release failed' }
} finally {
    'RETAIL_KEYSTORE_PATH','RETAIL_KEY_ALIAS','RETAIL_KEYSTORE_PASSWORD','RETAIL_KEY_PASSWORD' | ForEach-Object { Remove-Item "Env:$_" -ErrorAction SilentlyContinue }
    Push-Location android
    try { .\gradlew.bat --stop } finally { Pop-Location }
}
```
Environment variables are plain strings inside the process and its children while building; do not share environment dumps, build scans or verbose debug output. Keep the keystore offline/backed up securely, and never upload it here. The signing config is not verified in Gradle on this host. Before any real installation compare certificate digests using `apksigner verify --print-certs` on both original signed artifact and candidate release APK, using your Android SDK build-tools executable. Check actual installed certificate when original APK provenance is uncertain. Do not install unless certificates and applicationId are compatible and migration/backup acceptance passed.

Acceptance: no credentials => release fails; wrong password => fails; correct external key => release build succeeds and certificate verifies; debug build succeeds without variables. These checks are pending on Windows/Android.
