# Brick Breaker

A classic Brick Breaker game developed from scratch in **x86-64 Assembly** for Windows.

The project uses the native Windows API to create the game window and GDI (Graphics Device Interface) for 2D rendering. It is built with NASM and MinGW-w64.

## Features

- Native Windows application with a Win32 window.
- Minimalist monochrome graphics.
- Real-time game updates using a Windows timer.
- Paddle movement using **A / D** or the **Left / Right arrow keys**.
- Ball launch using **SPACE**.
- Ball collisions with walls and the paddle.
- Progressive ball rebound based on the paddle impact position.
- Brick collision detection and destruction.
- Dynamic rendering of the game state.
- Game Over when the ball falls below the play area.

## Technologies

| Technology | Purpose |
|---|---|
| x86-64 Assembly | Game logic and application code |
| NASM | Assembler |
| Win32 API | Window creation and event handling |
| GDI | 2D graphics rendering |
| MinGW-w64 / GCC | Linking |
| PowerShell | Build automation |

## Project Structure

```text
BrickBreaker/
├── src/
│   ├── main.asm
│   ├── window.asm
│   ├── renderer.asm
│   ├── game.asm
│   └── input.asm
├── build/
├── build.ps1
└── README.md
```

*Note: Some directories and modules represent the planned modular structure and may not yet be implemented.*

## Requirements

To build the project, you need:

- Windows 10 or Windows 11.
- [NASM](https://www.nasm.us/).
- [MinGW-w64](https://www.mingw-w64.org/) with GCC.
- PowerShell.

Make sure both `nasm` and `gcc` are available through your system's PATH.

## Build

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/BrickBreaker.git
cd BrickBreaker
```

Run the build script from the project root:

```powershell
.\build.ps1
```

If PowerShell prevents script execution, you can temporarily change the execution policy for the current session:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

The executable will be generated in:

```text
build/BrickBreaker.exe
```

## Controls

| Key | Action |
|---|---|
| A / Left Arrow | Move paddle left |
| D / Right Arrow | Move paddle right |
| SPACE | Launch ball |

## Graphics

The game uses a simple monochrome visual style:

- Black background.
- White bricks.
- White rectangular paddle.
- White circular ball.

The playfield contains a grid of 32 bricks arranged in 4 rows and 8 columns.

## Learning Objectives

This project was developed to explore low-level programming and gain practical experience with:

- x86-64 Assembly programming.
- The Microsoft x64 calling convention.
- Register management and stack alignment.
- Modular Assembly programming.
- Windows API integration.
- GDI rendering.
- Game loops and real-time input handling.
- Basic 2D collision detection and physics.

## License

This project is open-source. A license can be added to specify the terms under which the code may be used and distributed.