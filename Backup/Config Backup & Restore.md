# Config Backup and Restore

LLARS includes `Backup\Config Backup.bat` and `Backup\Config Restore.bat` to protect both the shared LLARS configuration and script-specific settings during updates or manual changes.

The tools preserve:

- Personal Notes saved under `%APPDATA%\LLARS\Personal Notes\`. Their exact per-script text files are copied into `Personal Notes` inside the rotated backup snapshot with SHA-256 checksums. This is a backup of the **current Windows user**, and the notes are not part of shareable script ZIPs.

- User-added `Assets/UI/header_*.png` files (the eighteen official headers are left to the release package), the Tools & Apps registration file (registered external files themselves are not copied), the Creator Selector registry, managed imports under `Scripts/Custom`, and script folders referenced by valid Creator registry entries. User files are staged inside `User Files` with SHA-256 hashes; restoration adds missing files but refuses to overwrite different existing files. Unknown unregistered projects and scripts outside the registry still require a complete installation backup.
- The root `LLARS Config.ini` used for shared hotkeys, input-backend settings, GUI positions, framework options, and the installation-wide `[Targeting]` mode.
- Every script-local `Config.ini` found under `Scripts` and `Scripts - Menu Entry Swapper`. Older `LLARS Window Targeting - *.ini` files are still backed up for compatibility, but new targeting preferences are stored only in the shared root config and these legacy files are ignored by the runtime.

The latest successful snapshot is stored under the runtime-created `Backup\Config Backup` folder beside these tools. LLARS also retains up to two previous successful snapshots as `Backup\Config Backup 1` and `Backup\Config Backup 2`. Script folder structure is preserved inside each snapshot under `Scripts\` and, when present, `Scripts - Menu Entry Swapper\`, while the shared configuration is stored as `LLARS Config.ini`.

## Config Backup

Run `Backup\Config Backup.bat` to create a new configuration snapshot. The tool builds the complete new snapshot in a staging folder first. Only after staging succeeds does it rotate the previous successful snapshots, so a failed backup does not intentionally replace the last known-good `Config Backup`.

You can also use **Information → Backup Config** from a running LLARS script. It invokes the same batch tool without opening a separate command window.

## Personal Notes and safe restoration

Standard configuration backups now include saved Personal Notes. On restoration, LLARS validates every note against its recorded SHA-256 digest and restores only missing notes. If an existing note has the same filename but different content, the restore stops before touching configuration files; it never silently overwrites another note. Older backups without a Personal Notes folder remain compatible. To move notes to a different Windows account or computer, copy the complete LLARS backup snapshot into the destination installation's `Backup` folder before restoring. Keep snapshots private because they may include personal note text.

## Config Restore

Run `Backup\Config Restore.bat` to copy the **latest** saved shared configuration and script-local configuration files from `Backup\Config Backup` back into the current LLARS folder. The two older retained snapshots remain available as `Config Backup 1` and `Config Backup 2` for manual recovery if needed.

You can also use **Information → Restore Config**. LLARS asks for confirmation before restoring because current configuration files will be overwritten, then reloads so the restored shared settings take effect.

## Safe restoration of user-owned files

The restore tool first verifies the `User Files` snapshot and restores only missing user-owned files. A conflict with a changed installed file stops the restore without replacing that file; resolve it by reviewing both copies rather than deleting either. A snapshot created by older LLARS versions without the `User Files` folder remains usable for config restoration. Always keep a separate complete installation backup when migrating to a new folder or moving projects not registered in the Selector.

## Upgrading an older shared configuration

LLARS requires root `LLARS Config.ini` schema `2` and identifies older schema `1` configurations from v2.3.4 and earlier. If the startup warning appears, save a copy of your existing root config, copy `Documentation/LLARS Config.ini` to the LLARS root as `LLARS Config.ini`, then reconfigure shared hotkeys and other preferences through the LLARS GUI. The warning does not overwrite your file or start automation. Existing script-local `Config.ini` files can be kept. Restoring a root configuration from an older backup can bring back the incompatible layout; do not use an older root backup to replace the current template.

## Updates

When LLARS finds a newer release and you choose to download it, LLARS automatically runs the same configuration backup before opening the Save As dialog. If the backup fails, the update download is not started and the current LLARS installation is left unchanged.

The runtime-created backup snapshot folders are not part of the public release archive, so extracting a newer LLARS release over the existing LLARS folder does not intentionally replace the saved backups. After updating, use `Backup\Config Restore.bat` or **Information → Restore Config** when you need to restore the saved settings.
