# Builds one zip per plugin into dist/. Claude's "Upload a plugin" accepts exactly one plugin.json per archive, so the
# marketplace repo as a whole cannot be uploaded.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null

foreach ($plugin in Get-ChildItem (Join-Path $root 'plugins') -Directory)
{
    $zipPath = Join-Path $dist "$($plugin.Name).zip"
    if (Test-Path $zipPath)
    {
        Remove-Item $zipPath
    }

    $zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')
    try
    {
        foreach ($file in Get-ChildItem $plugin.FullName -Recurse -File -Force)
        {
            # Forward slashes: Windows PowerShell's Compress-Archive writes backslashes, which other tools read as part
            # of the file name instead of folders.
            $entry = $file.FullName.Substring($plugin.FullName.Length + 1).Replace('\', '/')
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $entry) | Out-Null
        }
    }
    finally
    {
        $zip.Dispose()
    }

    Write-Output "Built $zipPath"
}
