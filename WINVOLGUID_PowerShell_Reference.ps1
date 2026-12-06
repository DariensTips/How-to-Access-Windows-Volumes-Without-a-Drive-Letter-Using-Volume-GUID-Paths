<#
.SYNOPSIS
    How to Access Windows Volumes Without a Drive Letter Using Volume GUID Paths
.DESCRIPTION
    Interactive PowerShell reference examples, intentionally non-executable.
    Every command below is inside a block comment. Running this file does nothing.
    Copy only the selected command lines into a suitable PowerShell session after
    reading README.md and COMMAND_REFERENCE.md. Do not uncomment the entire file.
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

# B6 - Inspect matching partition access paths and GPT identifiers; filtered inventory.
<#
Get-Partition |
    Where-Object AccessPaths -Like "*volume*" |
    Select-Object DiskNumber,PartitionNumber,AccessPaths,Guid |
    Format-List
#>

# C1 - List volumes.
<#
Get-Volume | Sort-Object DriveType
#>

# C2 - Show the current PowerShell version.
<#
$PSVersionTable
#>

# C5 - Inspect the comparison volume with a mounted folder.
<#
(Get-Volume -FileSystemLabel NoLetterAttachedDisk | Get-Partition).AccessPaths
#>

# C7 - Display volume paths.
<#
Get-Volume | Sort-Object DriveType |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path | Format-Table -Wrap
#>

# C14 - Assign the DVD source path; verify your label identifies the intended volume.
<#
$dvd1VolPath = Get-Volume -FileSystemLabel "CCCOMA_X64FRE_EN-US_DV9" |
    Select-Object -ExpandProperty Path
#>

# C15 - List the DVD root.
<#
Get-ChildItem -LiteralPath "${dvd1VolPath}"
#>

# C17 - List the boot folder; braces delimit the variable name.
<#
Get-ChildItem -LiteralPath "${dvd1VolPath}boot"
#>

# C19 - Assign the writable destination and create the test folder; WRITE operation.
<#
$NoLetVHDXVolPath = Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Select-Object -ExpandProperty Path
#>
<#
New-Item -ItemType Directory -Path "${NoLetVHDXVolPath}\SomeNewFilesPS"
#>

# C22 - Copy the support folder; WRITE operation, inspect existing destination contents.
<#
Copy-Item -Recurse -LiteralPath "${dvd1VolPath}support" -Destination "${NoLetVHDXVolPath}SomeNewFilesPS"
#>

# C24 - List the copied contents.
<#
Get-ChildItem -Recurse -LiteralPath "${NoLetVHDXVolPath}SomeNewFilesPS"
#>

# C25 - Read the copied manifest if present on your media.
<#
Get-Content `
    -LiteralPath "${NoLetVHDXVolPath}SomeNewFilesPS\support\logging\microsoft-windows-oobeldr-instrumentation.man"
#>

# C26 - Create/replace, append, and read DarsDemo.txt. WARNING: Set-Content overwrites.
<#
$DarsDemoFile = "${NoLetVHDXVolPath}SomeNewFilesPS\DarsDemo.txt"
#>
<#
Set-Content `
    -LiteralPath $DarsDemoFile `
    -Value "No drive letter required."
#>
<#
Add-Content `
    -LiteralPath $DarsDemoFile `
    -Value "Accessed using a Volume GUID Path."
#>
<#
Get-Content -LiteralPath $DarsDemoFile
#>

# C27 - Optional Notepad example; this lab file must already exist.
<#
notepad ${NoLetVHDXVolPath}GitHub\07-remove-pool-in-windows-setup.md
#>

# C28 - Optional VS Code example; code command and folder must exist.
<#
code ${NoLetVHDXVolPath}GitHub
#>

# C31 - Working-location example that succeeded in the recording.
<#
Set-Location -LiteralPath "${NoLetVHDXVolPath}github"
#>

# C32 - EXPECTED FAILURE in the recording: set the GUID root as working location.
<#
Set-Location -LiteralPath "${NoLetVHDXVolPath}"
#>

# E2 - Explorer launch alternative: PowerShell variable assigned in this session.
<#
Start-Process -FilePath ${NoLetVHDXVolPath}
#>

# E3 - Explorer launch alternative: literal PowerShell path; substitute target GUID.
<#
Start-Process -FilePath '\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\'
#>

# F1 - Read-only final verification; the recording uses PowerShell 7.
<#
Get-Volume |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path |
    Sort-Object FileSystemLabel | Format-Table -Wrap
#>

# F2 - Read-only final verification of the destination access paths.
<#
Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Get-Partition | Select-Object AccessPaths
#>
