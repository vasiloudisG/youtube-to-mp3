# One-line install for Windows. In PowerShell run:
#   irm https://raw.githubusercontent.com/vasiloudisG/youtube-to-mp3/main/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # makes the download much faster
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072  # TLS 1.2

Write-Host "Downloading YouTube to MP3..."
$tmp = Join-Path $env:TEMP ("youtube-to-mp3-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $zip = Join-Path $tmp 'app.zip'
    Invoke-WebRequest 'https://github.com/vasiloudisG/youtube-to-mp3/archive/refs/heads/main.zip' -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $tmp
    $src = Join-Path $tmp 'youtube-to-mp3-main'
    Start-Process -FilePath (Join-Path $src 'install-windows.bat') -WorkingDirectory $src -Wait -NoNewWindow
}
finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
