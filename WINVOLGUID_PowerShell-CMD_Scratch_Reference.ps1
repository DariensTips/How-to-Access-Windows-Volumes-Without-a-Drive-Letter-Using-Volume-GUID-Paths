<#
.SYNOPSIS
    How to Access Windows Volumes Without a Drive Letter Using Volume GUID Paths
.DESCRIPTION
    Scratch file with raw PowerShell and Command Prompt Commands
.NOTES
    Author: Darien Hawkins
    Channel: Darien's Tips
    Purpose: Preserve the recorded volume GUID path demonstrations.
    Source: WINVOLGUID_Title-Script_20261206.txt
    Preparation date: 2026-12-06
    Recorded environment: Windows PowerShell 5.1.29706.1000, Desktop;
      BuildVersion 10.0.29706.1000. Script also reports PowerShell 7 compatibility
      and uses PowerShell 7 for final verification; point release unspecified.
      Windows product, edition, and release channel are not established.
    Prerequisites: Windows Storage module; online source/destination volumes;
      suitable file permissions; source media and optional applications/files.
    Warnings: Replace lab labels/GUIDs; verify the selected writable destination.
      Set-Content can overwrite files; copies can affect existing destinations.
      Expected failures and alternatives are labeled separately.
      No elevated-session requirement is added to the recorded standard session.
    Validation: Documentation and static source comparison only; no independent
      Windows command execution during package preparation.
#>

# (B) What is a Volume GUID Path

Get-Partition |
    Where-Object AccessPaths -Like "*volume*" |
    Select-Object DiskNumber,PartitionNumber,AccessPaths,Guid |
    Format-List

# (C) Retrieve Volume GUID Paths and Perform File System Operations Using PowerShell

Get-Volume | Sort-Object DriveType

$PSVersionTable

(Get-Volume -FileSystemLabel NoLetterAttachedDisk | Get-Partition).AccessPaths

Get-Volume | Sort-Object DriveType |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path | Format-Table -Wrap

$dvd1VolPath = Get-Volume -FileSystemLabel "CCCOMA_X64FRE_EN-US_DV9" |
    Select-Object -ExpandProperty Path

Get-ChildItem -LiteralPath "${dvd1VolPath}"

$NoLetVHDXVolPath = Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Select-Object -ExpandProperty Path
New-Item -ItemType Directory -Path "${NoLetVHDXVolPath}\SomeNewFilesPS"

Copy-Item -Recurse -LiteralPath "${dvd1VolPath}support" -Destination "${NoLetVHDXVolPath}SomeNewFilesPS"

Get-Content `
    -LiteralPath "${NoLetVHDXVolPath}SomeNewFilesPS\support\logging\microsoft-windows-oobeldr-instrumentation.man"

$DarsDemoFile = "${NoLetVHDXVolPath}SomeNewFilesPS\DarsDemo.txt"

Set-Content `
    -LiteralPath $DarsDemoFile `
    -Value "No drive letter required."

Add-Content `
    -LiteralPath $DarsDemoFile `
    -Value "Accessed using a Volume GUID Path."

Get-Content -LiteralPath $DarsDemoFile

notepad ${NoLetVHDXVolPath}GitHub\07-remove-pool-in-windows-setup.md

code ${NoLetVHDXVolPath}GitHub

Set-Location -LiteralPath "${NoLetVHDXVolPath}github"

Set-Location -LiteralPath "${NoLetVHDXVolPath}"


# (D) Retrieve Volume GUID Paths and Perform File System Operations Using Command Prompt

start cmd

fsutil volume list

mountvol.exe

set "dvd1VolPath=\\?\Volume{7c0e87dc-ed45-11f1-9abc-00155d01e4f2}\"

dir %dvd1VolPath%\

dir %dvd1VolPath%

set "NoLetVHDXVolPath=\\?\Volume{307a29d0-d056-48e3-a7db-93c75a5b4572}\"
mkdir "%NoLetVHDXVolPath%\SomeNewFilesCMD"
dir "%NoLetVHDXVolPath%\SomeNewFilesCMD"

copy "%dvd1VolPath%\bootmgr.efi" "%NoLetVHDXVolPath%\SomeNewFilesCMD"

echo No drive letter required for CMD. > "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
echo Accessed using a Volume GUID Path. >> "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
type "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"

cd "%NoLetVHDXVolPath%\SomeNewFilesCMD"


# (E) Access Volume GUID Paths in File Explorer

Start-Process -FilePath ${NoLetVHDXVolPath}

Start-Process -FilePath '\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\'

cmd /c start "" "\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\"


# (F) Verify the Volume Configuration

Get-Volume |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path |
    Sort-Object FileSystemLabel | Format-Table -Wrap

Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Get-Partition | Select-Object AccessPaths
