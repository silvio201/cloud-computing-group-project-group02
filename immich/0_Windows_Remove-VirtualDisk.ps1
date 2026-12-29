[CmdletBinding()]
param(
    [string]$ImagePath = (Join-Path $PWD "nextcloud.vhdx"),
    [string]$MountPath = "C:\mnt\nextcloud-disk"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ImagePath = [System.IO.Path]::GetFullPath($ImagePath)

if (Test-Path -LiteralPath $ImagePath) {
    $vhd = Get-VHD -Path $ImagePath -ErrorAction SilentlyContinue
    if ($vhd -and $vhd.Attached) {
        if (Test-Path -LiteralPath $MountPath) {
            Get-Partition -DiskNumber $vhd.DiskNumber -ErrorAction SilentlyContinue |
                Remove-PartitionAccessPath -AccessPath $MountPath -ErrorAction SilentlyContinue
        }
        Dismount-VHD -Path $ImagePath
    }
    Remove-Item -LiteralPath $ImagePath -Force
}

if (Test-Path -LiteralPath $MountPath) {
    $entries = Get-ChildItem -LiteralPath $MountPath -Force -ErrorAction SilentlyContinue
    if (-not $entries) {
        Remove-Item -LiteralPath $MountPath -Force
    } else {
        Write-Warning "Note: $MountPath is not empty; inspect before removing."
    }
}

Write-Host "Cleaned up $ImagePath and $MountPath"