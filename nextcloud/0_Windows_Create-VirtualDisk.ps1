[CmdletBinding()]
param(
    [string]$Size = "2GB",
    [string]$ImagePath = (Join-Path $PWD "nextcloud.vhdx"),
    [string]$MountPath = "C:\mnt\nextcloud-disk",
    [string]$OwnerUidGid = "33:33",
    [ValidateSet("NTFS", "ReFS")][string]$FileSystem = "NTFS"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Convert-SizeToBytes([string]$Value) {
    if ($Value -match '^(\d+(?:\.\d+)?)([KMGTP])B?$') {
        $num = [double]$Matches[1]
        $mult = switch ($Matches[2]) {
            "K" { 1KB }
            "M" { 1MB }
            "G" { 1GB }
            "T" { 1TB }
            "P" { 1PB }
        }
        return [int64]($num * $mult)
    }
    throw "Unsupported size format: $Value"
}

$ImagePath = [System.IO.Path]::GetFullPath($ImagePath)
$parentDir = Split-Path -Parent $ImagePath
New-Item -ItemType Directory -Force -Path $parentDir | Out-Null

if (Test-Path -LiteralPath $MountPath) {
    $existing = Get-Volume -Path $MountPath -ErrorAction SilentlyContinue
    if ($existing) {
        throw "Error: $MountPath is already mounted."
    }
}
New-Item -ItemType Directory -Force -Path $MountPath | Out-Null

$sizeBytes = Convert-SizeToBytes $Size
New-VHD -Path $ImagePath -SizeBytes $sizeBytes -Dynamic | Out-Null

$vhd = Mount-VHD -Path $ImagePath -PassThru
try {
    $disk = $vhd | Get-Disk
    if ($disk.PartitionStyle -eq "RAW") {
        $disk | Initialize-Disk -PartitionStyle GPT -PassThru | Out-Null
    }
    $partition = $disk | New-Partition -UseMaximumSize
    $partition | Format-Volume -FileSystem $FileSystem -NewFileSystemLabel "Nextcloud" -Confirm:$false | Out-Null
    $partition | Add-PartitionAccessPath -AccessPath $MountPath
}
catch {
    Dismount-VHD -Path $ImagePath -ErrorAction SilentlyContinue
    throw
}

Write-Host "Created and mounted $ImagePath ($Size) at $MountPath (note: UID/GID $OwnerUidGid is not enforced on NTFS/ReFS)"