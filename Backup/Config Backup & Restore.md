# Config Backup and Restore

LLARS includes `Backup\Config Backup.bat` and `Backup\Config Restore.bat` to protect both the shared LLARS configuration and script-specific settings during updates or manual changes.

**Live storage:** LLARS uses only Windows Local AppData, normally `%LOCALAPPDATA%\LLARS` (AppData/Local/LLARS). Roaming `%APPDATA%\LLARS` is a legacy migration source only; LocalLow is not used. The snapshot subfolder named `AppData` is a portable backup directory, not the live Windows AppData directory.

The tools preserve:

- Personal Notes saved under `%LOCALAPPDATA%\LLARS\Personal Notes\`. Their exact per-script text files are copied into `Personal Notes` inside the rotated backup snapshot with SHA-256 checksums. This is a backup of the **current Windows user**, and the notes are not part of shareable script ZIPs.

- User-added `Assets/UI/header_*.png` files (the eighteen official headers are left to the release package), the Tools & Apps registration file from Local AppData (registered external files themselves are not copied), the Creator Selector registry, managed imports under `Scripts/Custom`, and script folders referenced by valid Creator registry entries. User files are staged inside `User Files` with SHA-256 hashes; restoration adds missing files but refuses to overwrite different existing files. Unknown unregistered projects and scripts outside the registry still require a complete installation backup.
- The three Local AppData INIs in `%LOCALAPPDATA%\LLARS`: Preferences.ini (shared hotkeys, logout, random sleep, applied movement settings, GUI positions, Launcher, theme, input backend, window targeting and schema), HelpCenter.ini and DeveloperMousePath.ini. These are backed up under `AppData` with SHA-256 checksums. Caches are excluded.
- Script Insights history from Local AppData (and any remaining history in the current installation), stored in a separately checksummed snapshot folder. Restore merges records, skips identical copies and preserves conflicting records under distinct names. No newer history is removed.
- Every script-local `Config.ini` found under `Scripts` and `Scripts - Menu Entry Swapper`. Older `LLARS Window Targeting - *.ini` files are still backed up for compatibility, but new targeting preferences are stored in Local AppData and these legacy files are ignored by the runtime.

The latest successful snapshot is stored under the runtime-created `Backup\Config Backup` folder beside these tools. LLARS also retains up to two previous successful snapshots as `Backup\Config Backup 1` and `Backup\Config Backup 2`. Script folder structure is preserved inside each snapshot under `Scripts\` and, when present, `Scripts - Menu Entry Swapper\`, while shared settings are stored as `AppData\Preferences.ini`.

## Saved script configurations

The script dashboard's **Config Settings > Saved Configurations** offers separate recovery of per-script setup. LLARS keeps modified Config.ini files and earlier distinct copies under `%LOCALAPPDATA%\LLARS\Script Config Backups`. Untouched distributed defaults and formatting-only changes are skipped automatically; partially filled settings and customized timings are protected. Open Launcher in an installation with your existing settings before replacing or deleting it. LLARS cannot recover a configuration that was lost before it was saved. Older factory snapshots remain available with Show factory copies. A new installation does not automatically replace a previous configured copy. Open the same script folder, select a saved version, and choose View and compare to see current versus saved values and read-only INI contents. When an unconfigured script is opened and a useful saved copy exists, LLARS offers to open Saved Configurations. Use Rename selected to label a snapshot without modifying its INI. Restore only compatible values; the current file is protected first. If either file changes during review, refresh and compare again before restoring. Folder identity includes the normal/MES family. This is same-PC recovery, not a replacement for the portable snapshot below. Copy the automatic recovery folder separately if you need its history on another computer.

## Config Backup

Run `Backup\Config Backup.bat` to create a new configuration snapshot. The tool builds the complete new snapshot in a staging folder first. Only after staging succeeds does it rotate the previous successful snapshots, so a failed backup does not intentionally replace the last known-good `Config Backup`.

You can also use **Information → Backup Config** from a running LLARS script. It invokes the same batch tool without opening a separate command window.

## Personal Notes and safe restoration

Standard configuration backups now include saved Personal Notes. On restoration, LLARS validates every note against its recorded SHA-256 digest and restores only missing notes. If an existing note has the same filename but different content, the restore stops before touching configuration files; it never silently overwrites another note. Older backups without a Personal Notes folder remain compatible. To move notes to a different Windows account or computer, copy the complete LLARS backup snapshot into the destination installation's `Backup` folder before restoring. Keep snapshots private because they may include personal note text.

## Config Restore

Run `Backup\Config Restore.bat` to copy the **latest** saved preference files into Local AppData and script-local configuration files from `Backup\Config Backup` into the current LLARS folder. The two older retained snapshots remain available as `Config Backup 1` and `Config Backup 2` for manual recovery if needed.

You can also use **Launcher → Settings → Run Settings → Restore backup** or **Setup → Config Settings → Restore Config** in an idle script. LLARS asks for confirmation before restoring because current configuration and saved preference files will be overwritten, then reloads so the restored shared settings take effect.

## Safe restoration of user-owned files

The restore tool first verifies the `User Files` snapshot and restores only missing user-owned files. A conflict with a changed installed file stops the restore without replacing that file; resolve it by reviewing both copies rather than deleting either. The restored Tools & Apps registry is staged at the legacy path and merged into Local AppData when Launcher next opens; current shortcuts are preserved. A snapshot created by older LLARS versions without the `User Files` folder remains usable for config restoration. Always keep a separate complete installation backup when migrating to a new folder or moving projects not registered in the Selector.

## Upgrading an older shared configuration

LLARS 2.4.14 and later initialize all shared settings in `%LOCALAPPDATA%\LLARS\Preferences.ini`. On initial upgrade from an existing installation, missing settings are imported from the old `LLARS Config.ini`; its exact original bytes are moved to `Migrated Configs` inside the Local AppData folder. Existing Local values win during automatic migration. Close older LLARS processes before upgrading. Explicitly restoring a legacy backup imports its shared settings into Local AppData instead of recreating a root file. Existing script-local `Config.ini` files remain activity-specific. If migration is blocked, keep the original file and contact support through Help Center.

## Updates

When LLARS finds a newer release and you choose to download it, LLARS automatically runs the same configuration backup before opening the Save As dialog. If the backup fails, the update download is not started and the current LLARS installation is left unchanged.

The runtime-created backup snapshot folders are not part of the public release archive, so extracting a newer LLARS release over the existing LLARS folder does not intentionally replace the saved backups. After updating, use `Backup\Config Restore.bat` or **Information → Restore Config** when you need to restore the saved settings.
