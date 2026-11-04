# Nine Feet Downward

Welcome to the **Nine Feet Downward** development repository! This project is a 2D pixel platformer built with **Godot 4** and edited using **Visual Studio Code**.

Follow this setup guide to get your local environment properly configured for coding, art, and audio collaboration.

---

## 📋 Prerequisites

Before starting, make sure you have the following installed on your machine:

1. **Godot Engine 4.x** (Download from [godotengine.org](https://godotengine.org/))
2. **Visual Studio Code** (Download from [code.visualstudio.com](https://code.visualstudio.com/))
3. **Git** & **Git LFS** (Download from [git-scm.com](https://git-scm.com/) and [git-lfs.github.com](https://git-lfs.github.com/))
4. **VS Code Extensions**:
   * [Godot Tools](https://marketplace.visualstudio.com/items?itemName=geequlim.godot-tools) (by *geequlim*)

---

## 🚀 Quick Setup Guide

### 1. Clone the Repository & Initialize Git LFS

Open your terminal or command prompt and run:

```bash
# Clone the repository
git clone https://github.com/YOUR_ORGANIZATION/NINE-FEET-DOWNWARD.git
cd NINE-FEET-DOWNWARD

# Initialize Git LFS (CRITICAL for art & audio assets)
git lfs install
git lfs pull
```

> ⚠️ **IMPORTANT:** Always ensure `git lfs install` is executed. If skipped, game assets (`.png`, `.wav`, `.ogg`) will load as plain text pointers instead of actual game files.

---

### 2. Configure VS Code (Local Godot Path)

To enable GDScript syntax highlighting, code completion, and debugging inside VS Code, you must tell VS Code where your local Godot executable lives.

1. Open **VS Code**.
2. Press `Ctrl + ,` (or `Cmd + ,` on macOS) to open **Settings**.
3. At the top left of the Settings tab, select the **User** tab (not Workspace).
4. Search for `godotTools.editorPath.godot4`.
5. Enter the full path to your Godot executable:
   * **Windows Example:** `C:\Users\<YourName>\Desktop\Godot_v4.x-stable_win64.exe`
   * **macOS Example:** `/Applications/Godot.app/Contents/MacOS/Godot`
   * **Linux Example:** `/usr/bin/godot`

---

### 3. Configure Godot (External Editor)

To make Godot open files directly in VS Code when you double-click a script:

1. Open **Godot Engine** and open the `NINE-FEET-DOWNWARD` project.
2. In the top menu, go to **Editor > Editor Settings**.
3. In the left panel, scroll down to **Text Editor > External**.
4. Set the following settings:
   * **Use External Editor:** `ON` (Checked)
   * **Exec Path:** Path to your local VS Code executable:
     * **Windows:** `C:\Users\<YourName>\AppData\Local\Programs\Microsoft VS Code\Code.exe`
     * **macOS:** `/Applications/Visual Studio Code.app/Contents/MacOS/Electron`
     * **Linux:** `/usr/bin/code`
   * **Exec Flags:** `{project} --goto {file}:{line}:{col}`
5. Click **Close**.

---

## 📂 Project Structure

```text
res://
├── assets/          <-- Raw sprites, background art, audio (.wav, .ogg), fonts
│   ├── audio/
│   └── sprites/
├── scenes/          <-- Godot scenes (.tscn)
│   ├── player/
│   ├── enemies/
│   └── levels/
├── scripts/         <-- GDScript files (.gd)
│   ├── player/
│   └── singletons/
└── project.godot    <-- Main project configuration
```

---

## 🛠️ Collaboration Guidelines & Workflow

* **Always Pull Before Working:** Run `git pull` before starting a work session to avoid merge conflicts with team members.
* **Avoid Editing the Same Scene File Simultaneously:** Godot `.tscn` files are text-based scene graphs. If two people modify the same level/scene at the same time, resolving git merge conflicts can be difficult. Keep scenes small and modular.
* **Naming Conventions:** Use lowercase `snake_case` for all folder and file names (e.g., `player_movement.gd`, `coin_pickup.wav`).