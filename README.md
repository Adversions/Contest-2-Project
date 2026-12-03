# TETRIS (x86 Assembly)

A console-based Tetris game written in x86 Assembly (MASM) using the **Irvine32** library.

## Controls
* **Left Arrow (`←`)**: Move piece left
* **Right Arrow (`→`)**: Move piece right
* **Down Arrow (`↓`)**: Soft drop (move piece down faster)

## How to Build & Run in Visual Studio
1. Open the solution (`Tetris.sln`) in **Visual Studio 2026** (or any version configured for MASM).
2. Ensure the **Irvine32** library (`Irvine32.inc` and `Irvine32.lib`) is properly linked in your project settings.
3. Build and run `main.asm` (**Ctrl + F5** or **Local Windows Debugger**).

## Alternative: Run the Standalone Executable
You can play immediately without Visual Studio or MASM installed by running the pre-compiled executable included in this repository:
1. Download `Tetris.exe`.
2. Open **Command Prompt** or **Windows Terminal** in the folder containing `Tetris.exe`.
3. Run:
   ```
   ./Tetris.exe
   ```
*(Note: If Windows SmartScreen displays a warning because the executable is unsigned, click **More info** -> **Run anyway**.)*
