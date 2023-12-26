# 🐍 x86 Assembly Snake Game

A terminal-based **Snake Game** written entirely in **x86 Assembly (NASM)** for Linux systems.  
This project demonstrates low-level system programming concepts such as direct terminal control, system calls, and basic game loop logic — all implemented without any high-level libraries.

---

## 🧠 Overview

The game runs directly in the Linux terminal using `int 0x80` system calls for:

- Rendering graphics using ANSI escape sequences
- Reading keyboard input in real time
- Handling timing, delays, and random number generation

Gameplay is simple and nostalgic:

- Move the snake to eat apples ❤️
- Avoid crashing into yourself or the walls
- Watch your score grow as the snake gets longer!

---

## 🧱 Project Structure

```

├── Snake.asm       # Main assembly source file
├── Makefile        # Build system using NASM + LD
├── .gitignore      # Ignores Build/ directory
└── Build/
    ├── obj/        # Object files (.o)
    └── Snake       # Final executable (after build)

```

---

## ⚙️ Build Instructions

### 🧩 Requirements

Make sure you have:

- **NASM** (Netwide Assembler)
- **ld** (GNU linker)
- A **Linux terminal** that supports ANSI escape codes

Install on Debian/Ubuntu-based systems:

```bash
sudo apt install nasm make
```

### 🏗️ Build and Run

Run the following commands in the project root:

```bash
make
./Build/Snake
```

To clean the build artifacts:

```bash
make clean
```

---

## 🎮 Controls

| Key       | Action     |
| --------- | ---------- |
| **W / w** | Move Up    |
| **S / s** | Move Down  |
| **A / a** | Move Left  |
| **D / d** | Move Right |
| **Q / q** | Quit Game  |

---

## 🖥️ Features

- Fully functional Snake game implemented in **pure assembly**
- Real-time keyboard input handling via Linux **syscalls**
- Dynamic terminal resizing and cursor control
- Colorful rendering using **ANSI escape sequences**
- Random apple placement and growing snake mechanics
- Score tracking system displayed at runtime

---

## 🧩 Technical Details

- **Architecture:** x86 (32-bit)
- **Assembler:** NASM
- **Linker:** GNU LD (`ld -m elf_i386`)
- **System Calls Used:**

  - `int 0x80` for I/O, timing, and process control

- **Terminal Control:** Uses ANSI escape sequences for cursor movement and color

---

## 🧹 Clean Up

Remove all generated files:

```bash
make clean
```

---

## 🧑‍💻 Author

**Marwan Mohamed Shaban**
Developed as a personal project to explore **low-level programming**, **system calls**, and **real-time input handling** using pure Assembly.

---

## 📜 License

This project is provided for **educational and personal use**.
You are free to study, modify, and distribute it with proper credit.

---
