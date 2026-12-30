<h1 align="center">
  <strong>LLARS</strong>
</h1>

<h3 align="center">
  <strong>L</strong>ocal <strong>L</strong>ibrary of <strong>A</strong>utomated <strong>R</strong>outines and <strong>S</strong>cripts
</h3>

<p align="center">
  <img
    width="250"
    height="250"
    src="https://raw.githubusercontent.com/Gubna-Tech/RuneScape/main/Assets/Logo/LLARS/LLARS%20Logo.png"
    alt="LLARS Logo"
  >
  <a href="https://www.autohotkey.com">
    <img
      width="250"
      height="250"
      src="https://raw.githubusercontent.com/Gubna-Tech/RuneScape/main/Assets/Logo/LLARS/AHK%20Logo.png"
      alt="AutoHotkey Logo"
    >
  </a>
</p>

<p align="center">
  <a href="https://github.com/Gubna-Tech/RuneScape/archive/main.zip">
    <img
      src="https://raw.githubusercontent.com/Gubna-Tech/RuneScape/main/Assets/LLARS%20Download.png"
      alt="Download LLARS"
      width="400"
      height="120"
    >
  </a>
</p>

<p align="center">
  <a href="https://discord.gg/Wmmf65myPG">
    <img
      src="https://raw.githubusercontent.com/Gubna-Tech/RuneScape/a0b944fa0adb2ff6251545e43360c004e3b12819/Assets/LLARS%20Discord.png"
      alt="Join the LLARS Discord"
      width="400"
      height="120"
    >
  </a>
</p>

---

## What is LLARS?

LLARS is a free, open-source AutoHotkey framework and script-building toolkit for **RuneScape 3 (RS3/EoC)** and **Old School RuneScape (OSRS)**, released under the MIT License. It runs locally with no telemetry or data collection.

LLARS is designed for both:

- **Script Users** — Browse, configure, and run bundled or imported scripts, manage favorites, and organize personal scripts and tools through the Launcher.
- **Script Creators** — Build scripts in Creator Studio or use the shared framework, Creator API, templates, and reusable libraries to create and maintain their own routines.

The Launcher also includes customizable themes, window targeting, input settings, and **Movement Studio** for previewing, comparing, analyzing, and adjusting mouse movement before applying settings to scripts.

---

## Table of Contents

- [Important Note for Script Use](#important-note-for-script-use)
- [LLARS Documentation](#llars-documentation)
  - [Setup Guide](#setup-guide)
  - [Script Creator Documentation](#script-creator-documentation)
  - [Script Instructions](#script-instructions)
  - [Configuration Backup & Restore](#configuration-backup--restore)
- [Requirements](#requirements)
- [Support](#support)

---

## Important Note for Script Use

> ### Script Configuration
>
> **You do not need to modify scripts or manually edit configuration files for routine setup.** Follow the script's Instructions and configure its required settings through the LLARS setup editors.

**The included scripts are designed for RuneScape 3 (RS3/EoC) only.** LLARS recognizes OSRS through the official client and RuneLite, and creators can build OSRS scripts using its framework. No ready-made OSRS scripts are included.

Use scripts with the appropriate game version and understand the risks and responsibilities associated with automation. Read the **[LLARS Usage & Safety Tip](Documentation/LLARS%20Usage%20%26%20Safety%20Tip.md)**, including the project disclaimer.

---

## LLARS Documentation

The searchable, offline **Help Center**, available under **Settings > Help Center** in the Launcher, is the primary reference for setup, troubleshooting, script guides, Creator API references, Movement Studio, and other LLARS features.

### Setup Guide

For a short introduction, read **[LLARS - Setup Guide](Documentation/LLARS%20-%20Setup%20Guide.pdf)**, then continue with Help Center. It covers:

- Installing LLARS and configuring your scripts
- Hotkeys, coordinates, colors, timers, and Check Setup
- Run durations, run counts, pausing, resuming, and stopping
- Game interface requirements and troubleshooting common setup problems

### Script Creator Documentation

Use Help Center for Creator Studio, the searchable Creator API catalog, and practical script authoring recipes. For an optional framework overview, see:

- **[LLARS - Script Creator & Framework Guide](Documentation/LLARS%20-%20Script%20Creator%20%26%20Framework%20Guide.pdf)**

Open **Create a Script** in the Launcher to access Creator Studio and build routines using the guided script builder.

### Script Instructions

1. In the Launcher, select a script from **Script Library** and review its Overview and Setup Checklist.
2. Choose **Open Script / Setup**, then open **Instructions** in the idle script window.
3. Read **Before You Start**, follow **Steps to Run**, and review any optional settings or additional notes.
4. Configure the applicable **Hotkeys**, **Coordinates**, **Colors**, and **Timer** through Setup or the Instructions shortcuts. To capture a coordinate, select the named field and right-click the instructed target.
5. Use **Setup > Check Setup** before starting.

Always follow the instructions for the exact script variant you select. Standard banking and Menu Entry Swapper (MES) variants may require different preset configurations.

Manage shared hotkeys, logout, random sleep and other preferences through **Launcher > Settings**. LLARS saves shared settings in Local AppData; activity-specific `Config.ini` files remain with each script. Use the Setup editors and back up your configuration before making changes.

### Configuration Backup & Restore

Use **Settings > Backup Config + Notes** or the **[Backup](Backup/Config%20Backup%20%26%20Restore.md)** folder to protect your settings. LLARS also backs up configuration files automatically before downloading an update.

---

## Requirements

| Requirement | Version / Information |
| :--- | :--- |
| **Operating System** | Windows |
| **AutoHotkey** | v1.1.37.02 |
| **Game clients** | RS3/EoC; OSRS official client or RuneLite (custom scripts only) |
| **Script Format** | Uncompiled `.ahk` scripts |

Extract the complete LLARS archive, install AutoHotkey v1.1.37.02, and open `LLARS Launcher.ahk`. **AutoHotkey v2 is not compatible with LLARS’s AutoHotkey v1 scripts.**

<p align="center">
  <a href="https://www.autohotkey.com/download/1.1/AutoHotkey_1.1.37.02_setup.exe">
    <strong>Download AutoHotkey v1.1.37.02</strong>
  </a>
</p>

### Input backend

LLARS recommends **AutoHotInterception (AHI)** for mouse and keyboard input. AHI and the Interception installer are bundled, and setup is offered when needed. Installing the driver requires administrator approval and a Windows restart.

**Standard AutoHotkey** is available as a fallback. Open **Settings > Input Settings** in the Launcher or **Setup > Input Settings** in an idle script to select an input backend, check device routes and last input transport, run Test AHI, or repair and uninstall AHI.

---

## Support

For questions, setup help, script support, or information about the framework, join **[Gubna's Script Support Discord Server](https://discord.gg/Wmmf65myPG)**.

**Discord Contact:** `Gubna`  
*Formerly `Gubna#0001`*

<p align="center">
  <strong><a href="https://discord.gg/Wmmf65myPG">Join the Discord Server</a></strong>
</p>
