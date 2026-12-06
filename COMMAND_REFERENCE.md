# Command Reference — Volume GUID Paths

**Title:** How to Access Windows Volumes Without a Drive Letter Using Volume GUID Paths  
**Author:** Darien Hawkins  
**Channel:** Darien's Tips  
**Prepared:** 2026-12-06  
**Source:** `WINVOLGUID_Title-Script_20261206.txt`

**Purpose:** Preserve the recorded command examples and explain when to use them. Follow the labeled subsequences interactively; alternatives and expected-failure examples are not deployment steps. All examples target the local Windows lab computer, not a remote server.

**Recorded environment:** Windows PowerShell 5.1.29706.1000 (`Desktop`; BuildVersion 10.0.29706.1000) is visible in the supplied screenshot. The source also reports PowerShell 7 compatibility and uses PowerShell 7 for final verification; its exact point release is unspecified. The Windows product/edition is not established by these inputs.

## Before using the examples

1. Read [README.md](README.md#environment-specific-values) and replace the recorded labels, GUID paths, and sample file locations with values appropriate to your computer.
2. Confirm the label lookup identifies the intended volume. The commands do not implement unique-label validation.
3. Keep the source DVD read-only and use a disposable data folder for writes. Existing destination files may be overwritten.
4. The author used a standard Windows PowerShell session and a non-elevated CMD session. Access still depends on file permissions and system policy. These examples do not prove all storage commands work without administrative rights.
5. The extra separators shown below are intentional reproductions of the recording. Do not generalize them into a requirement for every GUID path or every application.

| Group | Shell / interface | Sequence relationship | Access required |
|---|---|---|---|
| B | Windows PowerShell / PowerShell 7 on Windows | Independent identification example | Permission to enumerate local storage information. |
| C | PowerShell on Windows | Variable assignments precede related operations | Read access to source; create/write access to destination; GUI/installed application for editor examples. |
| D | `cmd.exe` | Variable assignments precede related operations | As above; `fsutil volume list` is recorded as succeeding without elevation. |
| E | PowerShell, CMD, or Run | Alternative ways to open the same volume | GUI Windows session and access to the target directory. |
| F | PowerShell 7 on Windows | Verification after demonstrations | Permission to query the target volume and partition. |

## B. Inspect partition and volume identifiers

**Purpose:** Show partitions with matching access paths and compare `AccessPaths` with the GPT partition's `Guid`.

```powershell
Get-Partition |
    Where-Object AccessPaths -Like "*volume*" |
    Select-Object DiskNumber,PartitionNumber,AccessPaths,Guid |
    Format-List
```

The filter is reproduced exactly. `AccessPaths` is an array, and this is a filtered display rather than a complete inventory of every partition. The complete Volume GUID Path appears inside `AccessPaths`; `Guid` is a separate GPT partition identifier. Matching values in the demonstrated example do not establish a universal equivalence. [MSFT_Partition](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/msft-partition) · [Where-Object](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/where-object)

## C. PowerShell file-system operations

### C1–C7. Enumerate volumes and inspect access paths

```powershell
Get-Volume | Sort-Object DriveType
```

Show the edition/version of the current PowerShell session:

```powershell
$PSVersionTable
```

Inspect the separate comparison volume, which has a mounted folder:

```powershell
(Get-Volume -FileSystemLabel NoLetterAttachedDisk | Get-Partition).AccessPaths
```

Display the volume GUID paths with identifying context:

```powershell
Get-Volume | Sort-Object DriveType |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path | Format-Table -Wrap
```

The recording identifies the unlabeled volume as its Windows Recovery partition; a missing label by itself does not identify a recovery partition. `Format-Table -Wrap` is for display, not a path value to pass to other commands. [Get-Volume](https://learn.microsoft.com/en-us/powershell/module/storage/get-volume)

### C8–C12. Optional GUI inspection

In Disk Management's lower pane, right-click the demonstrated volume, open **Properties**, and inspect the **Security** tab. The displayed object name and Security tab availability are recorded GUI observations; policies, file systems, and shell versions can affect the available interface.

### C14–C18. Save the source path and list contents

The following commands belong to the same PowerShell session:

```powershell
$dvd1VolPath = Get-Volume -FileSystemLabel "CCCOMA_X64FRE_EN-US_DV9" |
    Select-Object -ExpandProperty Path

Get-ChildItem -LiteralPath "${dvd1VolPath}"

Get-ChildItem -LiteralPath "${dvd1VolPath}boot"
```

`-ExpandProperty Path` produces the path string. `-LiteralPath` avoids wildcard interpretation of the received path. `${dvd1VolPath}` delimits the variable name so `boot` can follow it directly; the stored root path already ends in a backslash. Variable expansion inside the double-quoted string happens before the path is processed by the cmdlet. [Get-ChildItem](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-childitem) · [Quoting rules](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules)

### C19–C21. Create the PowerShell demonstration folder

**Write operation:** Verify the destination before running this pair of commands. The folder must not contain valuable preexisting demonstration content.

```powershell
$NoLetVHDXVolPath = Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Select-Object -ExpandProperty Path
New-Item -ItemType Directory -Path "${NoLetVHDXVolPath}\SomeNewFilesPS"
```

`New-Item` has no `-LiteralPath` parameter; its `-Path` argument is passed literally to the provider. The additional separator after the root-path variable is the author's observed requirement for this command in the recorded environment. [New-Item](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/new-item?view=powershell-5.1)

### C22–C25. Copy the source folder and read a copied file

**Write operation:** The destination folder was created in the preceding step. Inspect existing contents before copying; repeated demonstrations may produce different results or overwrite files.

```powershell
Copy-Item -Recurse -LiteralPath "${dvd1VolPath}support" -Destination "${NoLetVHDXVolPath}SomeNewFilesPS"
```

Read-only verification:

```powershell
Get-ChildItem -Recurse -LiteralPath "${NoLetVHDXVolPath}SomeNewFilesPS"

Get-Content `
    -LiteralPath "${NoLetVHDXVolPath}SomeNewFilesPS\support\logging\microsoft-windows-oobeldr-instrumentation.man"
```

`-Recurse` includes children of the source folder. The recorded media provides this manifest; check your media rather than assuming the same filename is always present. [Copy-Item](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/copy-item) · [Get-Content](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-content)

### C26. Create/replace, append, and read a demonstration text file

**Overwrite warning:** `Set-Content` replaces existing contents at the specified filename. Use a disposable file and verify the variable first.

```powershell
$DarsDemoFile = "${NoLetVHDXVolPath}SomeNewFilesPS\DarsDemo.txt"

Set-Content `
    -LiteralPath $DarsDemoFile `
    -Value "No drive letter required."

Add-Content `
    -LiteralPath $DarsDemoFile `
    -Value "Accessed using a Volume GUID Path."

Get-Content -LiteralPath $DarsDemoFile
```

Expected visible text after this sequence:

```text
No drive letter required.
Accessed using a Volume GUID Path.
```

The sequence creates/replaces, appends, and reads in that order. The commands retain the recording's default encodings; identical visible ASCII text is not evidence that Windows PowerShell and PowerShell 7 use the same encoding defaults. [Set-Content](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/set-content) · [Add-Content](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/add-content) · [Character encoding](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_character_encoding)

### C27–C30. Open existing content in applications

**Independent application examples.** The files/folders below must already exist, and VS Code must be installed with its launcher available.

```powershell
notepad ${NoLetVHDXVolPath}GitHub\07-remove-pool-in-windows-setup.md
```

```powershell
code ${NoLetVHDXVolPath}GitHub
```

These commands retain the source's unquoted argument syntax. If you substitute a path that contains spaces, review the application's quoting requirements. The recorded versions allowed saving edits to existing files but did not accept the GUID path in the demonstrated Save As dialogs; that observation does not establish a universal restriction on all file-creation methods in either application.

### C31–C32. Compare working-location behavior

**Successful in the recording:**

```powershell
Set-Location -LiteralPath "${NoLetVHDXVolPath}github"
```

**Separate expected-failure example from the recording:**

```powershell
Set-Location -LiteralPath "${NoLetVHDXVolPath}"
```

The root example is included to reproduce the observation, not as a required step. PowerShell's current working location is distinct from the process-level current directory, which matters when launching external programs. [Set-Location](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/set-location)

## D. Command Prompt file-system operations

Run these examples in **`cmd.exe`**. PowerShell's `start` alias and `$variable` syntax are different. PowerShell variables do not populate a separate CMD session; assign the CMD variables explicitly.

### D2–D3. Enumerate volume paths

**Alternatives; running both is for comparison:**

```cmd
fsutil volume list
```

```cmd
mountvol.exe
```

The recording shows `fsutil volume list` succeeding in a non-elevated session. This is a command-specific observation. [FSUtil Volume](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-volume) · [Mountvol](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/mountvol)

### D4–D7. Assign the source and compare root listings

```cmd
set "dvd1VolPath=\\?\Volume{7c0e87dc-ed45-11f1-9abc-00155d01e4f2}\"
```

The enclosing quotes cover the entire assignment. They are not included in the stored value.

**Successful listing in the recording, including the additional backslash:**

```cmd
dir %dvd1VolPath%\
```

**Separate expected-failure example:**

```cmd
dir %dvd1VolPath%
```

The latter produced `The parameter is incorrect` in the author's lab. Do not infer a universal root-path rule from these two examples.

### D8–D9. Create the CMD folder and copy a file

**Write operations:** Confirm that the GUID belongs to the intended writable data volume. The source and destination GUIDs below are lab-specific.

```cmd
set "NoLetVHDXVolPath=\\?\Volume{307a29d0-d056-48e3-a7db-93c75a5b4572}\"
mkdir "%NoLetVHDXVolPath%\SomeNewFilesCMD"
dir "%NoLetVHDXVolPath%\SomeNewFilesCMD"
copy "%dvd1VolPath%\bootmgr.efi" "%NoLetVHDXVolPath%\SomeNewFilesCMD"
```

All additional separators and quotation marks are retained from the script. `copy` may encounter an existing file when the demo is repeated; inspect the destination and any overwrite prompt.

### D10. Create/replace, append, and display text

**Overwrite warning:** The single `>` replaces the target file's contents. The double `>>` appends.

```cmd
echo No drive letter required for CMD. > "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
echo Accessed using a Volume GUID Path. >> "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
type "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
```

The recorded spaces before the redirection operators are preserved. They can add a trailing space to each text line; the example is a file-operation demonstration, not a byte-for-byte content specification. [ECHO](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/echo) · [TYPE](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/type)

### D11–D12. Current-directory limitation

**Expected failure in the recording; not a required operation:**

```cmd
cd "%NoLetVHDXVolPath%\SomeNewFilesCMD"
```

CMD returned `CMD does not support UNC paths as current directories.` This error is an observed result; it does not make the path a network UNC path. The explanation that CMD mistakes the leading backslashes for UNC syntax is an inference, not an independently established implementation detail. [Windows path classification](https://learn.microsoft.com/en-us/dotnet/standard/io/file-path-formats)

## E. File Explorer launch alternatives

Each example is an **alternative**, not a step that must follow the previous one. For a consistent demonstration, use the same destination GUID discovered for `NoLetterVHDX`.

### E2. PowerShell variable

Requires `$NoLetVHDXVolPath` to be assigned in the current PowerShell session:

```powershell
Start-Process -FilePath ${NoLetVHDXVolPath}
```

### E3. PowerShell literal string

```powershell
Start-Process -FilePath '\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\'
```

Single quotes suppress variable substitution and backtick escape interpretation. Wildcard support is a separate parameter behavior: `Start-Process -FilePath` does not support wildcards, so the prefix's question mark is literal here. [Start-Process](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process)

### E4. Command Prompt START

```cmd
start "" "\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\"
```

The first quoted argument is the window title. The empty title `""` allows the following quoted path to be treated as the target. [START](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/start)

### E7. Windows Run dialog

Press **Win+R**, enter the path, and press Enter:

```text
\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\
```

This is an entry for the Run dialog, not a standalone PowerShell command. The author observed that Explorer could navigate the opened volume but rejected direct address-bar entry of the same path. The deletion example prompted for permanent deletion rather than using the Recycle Bin. Reproduce deletion only with expendable files.

## F. Verify the volume configuration in PowerShell 7

Read-only final checks, copied from the source:

```powershell
Get-Volume |
    Select-Object DriveLetter,FileSystemLabel,FileSystem,DriveType,Path |
    Sort-Object FileSystemLabel | Format-Table -Wrap
```

```powershell
Get-Volume -FileSystemLabel "NoLetterVHDX" |
    Get-Partition | Select-Object AccessPaths
```

Confirm that the destination still has no drive letter and no mounted folder, while its Volume GUID Path remains present. Compare with Disk Management and inspect the demonstration folders to connect the final state to the earlier operations.

## Preservation and validation notes

- Commands above retain the source's logic, argument spelling, variable names, paths, GUIDs, case variants, explicit extra separators, and sequence within each relevant subsequence.
- Headings, comments, warnings, and expected-failure labels are documentation additions. They do not introduce a new storage configuration or automated cleanup.
- The separate reference files add only non-execution safeguards; do not launch them expecting an automated demonstration.
- Documentation checking and static source comparisons are separate from Darien's lab execution. No independent Windows command execution is claimed.
- See [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md) before generalizing the recorded observations to another installation.
