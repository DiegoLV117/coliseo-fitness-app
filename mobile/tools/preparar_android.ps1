# Prepara el proyecto Android generado por "flutter create":
#  - agrega el permiso de INTERNET
#  - permite HTTP sin cifrar (la API de desarrollo corre en http://, no https://)
# Ejecutar desde la carpeta mobile:   powershell -ExecutionPolicy Bypass -File tools\preparar_android.ps1

$ruta = "android\app\src\main\AndroidManifest.xml"
if (-not (Test-Path $ruta)) {
    Write-Host "No encuentro $ruta. Primero ejecuta: flutter create --org com.coliseo --project-name coliseo_fitness ." -ForegroundColor Red
    exit 1
}

$xml = Get-Content $ruta -Raw -Encoding UTF8

if ($xml -notmatch "android.permission.INTERNET") {
    $xml = $xml -replace "(<manifest[^>]*>)", "`$1`r`n    <uses-permission android:name=`"android.permission.INTERNET`"/>"
    Write-Host "Permiso INTERNET agregado."
} else {
    Write-Host "El permiso INTERNET ya estaba."
}

if ($xml -notmatch "usesCleartextTraffic") {
    $xml = $xml -replace "<application", "<application android:usesCleartextTraffic=`"true`""
    Write-Host "usesCleartextTraffic agregado."
} else {
    Write-Host "usesCleartextTraffic ya estaba."
}

# UTF-8 sin BOM
[System.IO.File]::WriteAllText((Resolve-Path $ruta), $xml, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Listo. Ahora ejecuta: flutter pub get ; flutter run" -ForegroundColor Green
