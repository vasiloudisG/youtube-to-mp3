# Creates "YouTube to MP3" icons on the Desktop and in the Start menu.
param([Parameter(Mandatory = $true)][string]$AppDir)
$ErrorActionPreference = 'Stop'
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    $lnk = $shell.CreateShortcut((Join-Path $folder 'YouTube to MP3.lnk'))
    $lnk.TargetPath = Join-Path $AppDir '.venv\Scripts\pythonw.exe'
    $lnk.Arguments = '"' + (Join-Path $AppDir 'youtube_mp3.py') + '"'
    $lnk.WorkingDirectory = $AppDir
    $lnk.IconLocation = (Join-Path $AppDir 'icon.ico') + ',0'
    $lnk.Description = 'Download YouTube songs as MP3'
    $lnk.Save()
}
