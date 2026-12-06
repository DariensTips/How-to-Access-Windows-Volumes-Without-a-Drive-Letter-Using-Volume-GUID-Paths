@rem Title: How to Access Windows Volumes Without a Drive Letter Using Volume GUID Paths
@rem Author: Darien Hawkins
@rem Channel: Darien's Tips
@rem Purpose: Interactive CMD reference, not an unattended script.
@rem Source: WINVOLGUID_Title-Script_20261206.txt
@rem Preparation date: 2026-12-06
@rem Recorded environment: Windows Command Prompt, non-elevated session.
@rem Windows product, edition, and release channel are not established.
@rem Usage: Open in a text editor. Copy selected examples into cmd.exe.
@rem Replace lab GUIDs, inspect the intended target, and retain shell separation.
@rem Read README.md and COMMAND_REFERENCE.md before any write operation.
@rem Warnings: file writes and copies may overwrite existing data.
@rem Expected failures and launch alternatives are labeled separately.
@rem No partition modification, permission changes, or automatic cleanup is added.
@rem Validation: static source comparison, not independent Windows execution.
@rem SAFEGUARD: exit before the examples so double-clicking does not run them.
@exit /b 0

rem D2 - Alternative enumeration method: fsutil volume list, recorded non-elevated.
fsutil volume list

rem D3 - Alternative enumeration method: mountvol.
mountvol.exe

rem D4 - Assign the DVD path; substitute your own full source GUID path.
set "dvd1VolPath=\\?\Volume{7c0e87dc-ed45-11f1-9abc-00155d01e4f2}\"

rem D6 - Successful recorded DIR example with the additional separator.
dir %dvd1VolPath%\

rem D7 - EXPECTED FAILURE in the recording: DIR without the additional separator.
dir %dvd1VolPath%

rem D8 - Assign the destination, create and inspect the folder; WRITE operation.
set "NoLetVHDXVolPath=\\?\Volume{307a29d0-d056-48e3-a7db-93c75a5b4572}\"
mkdir "%NoLetVHDXVolPath%\SomeNewFilesCMD"
dir "%NoLetVHDXVolPath%\SomeNewFilesCMD"

rem D9 - Copy a sample file; WRITE operation, inspect existing destination contents.
copy "%dvd1VolPath%\bootmgr.efi" "%NoLetVHDXVolPath%\SomeNewFilesCMD"

rem D10 - Create/replace, append, display text. WARNING: single redirection overwrites.
echo No drive letter required for CMD. > "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
echo Accessed using a Volume GUID Path. >> "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"
type "%NoLetVHDXVolPath%\SomeNewFilesCMD\DarsCMDDemo.txt"

rem D11 - EXPECTED FAILURE in the recording: CMD GUID-based current directory.
cd "%NoLetVHDXVolPath%\SomeNewFilesCMD"

rem E4 - Explorer launch alternative: CMD START with an empty window-title argument.
start "" "\\?\Volume{307A29D0-D056-48E3-A7DB-93C75A5B4572}\"
