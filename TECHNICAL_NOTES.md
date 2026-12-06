# Technical Notes and Evidence Boundaries

**Title:** How to Access Windows Volumes Without a Drive Letter Using Volume GUID Paths  
**Author:** Darien Hawkins  
**Channel:** Darien's Tips  
**Prepared:** 2026-12-06  
**Source:** `WINVOLGUID_Title-Script_20261206.txt`

These notes preserve distinctions that matter when a recorded demonstration becomes reusable documentation. They are companion qualifications; the recorded script and command syntax have not been silently rewritten.

## 1. Documented functionality versus lab observations

| Topic | Evidence category | Treatment in this package |
|---|---|---|
| Volume GUID Path syntax and naming | Microsoft documentation | Uses the complete path, including the trailing backslash, independently of a drive-letter or mounted-folder assignment. |
| GUID versus GPT partition identifier | Microsoft defines separate fields; author shows matching values | Describes a match in the example, not an invariant relationship. |
| `-LiteralPath` and `${variable}` | PowerShell documentation | Separates literal path processing from string expansion and variable-name delimitation. |
| `New-Item -Path` | PowerShell documentation | Describes its documented literal treatment; preserves the extra separator as an observation. |
| Single quotes and `Start-Process -FilePath` | PowerShell documentation | Quotes suppress expansion; the parameter's lack of wildcard support explains literal `?` handling in this command. |
| File permissions | Microsoft security and ReFS documentation | States that the access path does not override existing NTFS/ReFS access controls. |
| Extra separators, working-location failures, Save As dialogs, Explorer address-bar entry, permanent-deletion dialog | Recorded author observations | Keeps the results scoped to the demonstrated environment. |
| CMD's internal reason for a UNC-related error | Inference in recorded narration | Retains the result but does not claim that the underlying parsing mechanism was established. |

Primary references are linked in [README.md](README.md#official-references). The final script and supplied screenshot establish the lab evidence; Microsoft documentation does not independently certify each application-specific result.

## 2. Material qualifications to the recorded narration

### CMD's UNC-related error

Section D explains the failure as the command processor mistaking the double-backslash prefix for UNC syntax. That is plausible, but the error message alone does not prove this implementation detail. What is established is the recorded failure and the actual classification of `\\?\Volume{GUID}\...` as a local device path. [Windows path formats](https://learn.microsoft.com/en-us/dotnet/standard/io/file-path-formats)

Suggested wording for a note or future revision: “CMD rejects this GUID-based working directory with a UNC-related error, even though the path identifies a local volume.”

### `AccessPaths` is not the bare Volume GUID

The section B display contains an array of access paths. One entry can be a complete Volume GUID Path; other entries can identify a drive letter or mounted folder. The GUID within that path and the GPT partition's `Guid` property have separate meanings. [MSFT_Partition](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/msft-partition)

The supplied filter `Where-Object AccessPaths -Like "*volume*"` is preserved as tested by the author. Its use of an array-valued property is not, by itself, evidence of a bug. Interpret the result as a filtered presentation, not proof that every partition on the machine was listed. No replacement predicate has been introduced.

### Missing drive letter versus hidden partition

The final distinction is sound. A partition's `IsHidden` property is a separate storage attribute; it is not simply a missing drive letter. The documentation describes different Mount Manager behavior for a partition marked hidden. This video does not demonstrate changing that attribute. [MSFT_Partition](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/msft-partition)

### Security tab availability

The video's Disk Management Security tab and Object name are useful observed UI behavior. The script's wording should not be interpreted as a guarantee that the tab appears in every Windows installation merely because the file system is NTFS or ReFS. A UI policy or other configuration can affect its visibility. The substantive security claim concerns the actual file-system permissions, not the presence of a particular tab.

### Standard session and FSUtil

The author explicitly confirmed `fsutil volume list` in a non-elevated CMD session. This package preserves that observation and does not impose an elevation requirement on the recorded example. Microsoft's general FSUtil guidance is broader; the result does not prove that every FSUtil operation works under a non-administrator account or a filtered token. Group membership, elevation, and permission to a specific file operation are different questions. [FSUtil](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil) · [FSUtil Volume](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-volume)

## 3. Versions and unsupported extrapolation

The screenshot establishes the Windows PowerShell edition/version and build values reported in README. It does not identify the Windows product, edition, or preview channel. The guide therefore does not claim that the complete recording was tested on a specific Windows Server or Windows client release.

The final script reports similar behavior in PowerShell 7 and uses it for verification. It does not name the installed PowerShell 7 point release. Default content encodings can differ from Windows PowerShell, even when the example's ASCII text looks identical. No explicit `-Encoding` argument has been added to the recorded sequence. [Character encoding](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_character_encoding)

Drive-letter independence also does not make a copied Volume GUID Path a portable identifier across every computer, disk format, or reconfiguration. Rediscover the appropriate path in the target environment instead of hard-coding the author's identifiers. [Naming a Volume](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-volume)

## 4. File editing and deletion

The recorded Notepad and VS Code Save As limitation concerns those dialogs in the demonstrated versions. It does not establish that every “create file” method or later release has the same limitation.

The recorded Explorer delete action requested confirmation of permanent deletion rather than recycling. Do not assume the Recycle Bin will protect a file accessed through this route. Conversely, “permanent deletion” here means it was not recycled; it is not a secure-erasure or data-unrecoverability guarantee.

`Set-Content`, CMD `>`, and copies require care with existing destinations. The reference files have been made inert to prevent an accidental double-click from applying an entire collection of examples. No automatic cleanup, partition manipulation, permission changes, or drive-letter changes were added.

## 5. Preserved commands and optional improvements

The recorded command bodies are preserved, including variable names, hard-coded example GUIDs, trailing separators, bare native-application arguments, default encodings, and expected failures. Only explanatory prose, grouping, and non-execution safeguards were added.

Optional future refinements are separate from the recorded workflow:

- Use unique, verified selections when adapting label-based lookups to production automation; this tutorial does not add selection logic.
- Quote substituted native-application arguments when the new folder/file names contain spaces. The recorded names do not require a new quoting scheme.
- Preserve one trailing separator in a discovered volume root and test each application's behavior; do not silently normalize away the extra separators demonstrated here.
- CMD's spaces before `>` and `>>` can become trailing spaces in output. They remain in the reference because the task is to reproduce the source sequence, not redesign it.

## 6. Validation performed and not performed

Performed during package preparation: the files were read, source command blocks were compared with the reference, Markdown structure and file contents were inspected, and the linked primary documentation was retrieved. The separate `.ps1` and `.cmd` files were checked for their non-execution safeguards.

Not performed: execution on Windows, retesting Explorer/Notepad/VS Code, verification of the installed PowerShell 7 point release, or validation of the destination GUIDs on a second computer. No independent Windows execution is claimed.

The only publishing placeholder inside the README is `VIDEO_URL`. All lab GUIDs and labels are examples requiring local substitution, not unpublished repository links.
