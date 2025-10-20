![Banner](images/banner.png)  

![Bash](https://img.shields.io/badge/language-Bash-yellow)

# Chess Simulator ♟️

🧩 Terminal-based chess game viewer with move controls in Bash

## Table of Contents

1. [About](#about)  
2. [Features](#features)  
3. [Requirements](#requirements)  
4. [Installation](#installation)  
5. [Usage](#usage)  
6. [Chess Pieces Legend](#chess-pieces-legend)

---

## About

**Chess Simulator** is a Bash-based chess simulation tool that lets users explore chess games move by move.  
It reads PGN files and gives the player various options to navigate through the game interactively.

---

## Features

- Load and parse PGN chess files  
- Navigate through moves: forward, backward, start, and end of the game  
- Display move numbers and metadata from the PGN  
- Print informative messages for invalid actions or end of game  
- Exit the simulation at any time

---

## Requirements

- A Linux, macOS, or Windows system with Bash  
- PGN files containing chess games  
- Git to clone the repository  
- Python library `chess`

---

## Installation

Follow these steps to set up the project locally:

---

### 1. Clone the repository
```bash
git clone https://github.com/Amit-Bruhim/Chess-Simulator.git
```
### 2. Navigate into the src folder
```bash
cd Chess-Simulator/src
```
### 3. Install dependencies
```bash
pip install chess
```

### 4. Run the simulator
```bash
./chess_sim.sh <PGN_file_path>
```

---

## Usage

After running the simulator, the metadata of the game will be printed first.  
For example, for the game `capmemel24_1`, we get:  

![Metadata Example](images/metadata_example.png)

Then, the program will ask for the next move, and the user must choose an action:  
At this point, the current move and board are displayed (e.g., `Move 1/110`):

![Menu Example](images/menu_example.png)

The available options are:

- `d` - move forward  
- `a` - move backward  
- `w` - go to the start of the game  
- `s` - go to the end of the game  
- `q` - quit the simulator  

For example, pressing `d` in this game:  

![Move Forward Example](images/move_forward_example.png)


> Note: If an invalid key is pressed (e.g., a character not in the menu or trying to move forward after the last move), an error message will be displayed.

For user convenience, the `pgns` directory contains several preloaded PGN files that you can run immediately.  
To test the simulator with one of these games, navigate into the `src` directory and run the following command:

```bash
./chess_sim.sh ../pgns/capmemel24_1.pgn
```

## Chess Pieces Legend

The chess board uses the following symbols to represent pieces:

| Symbol | Piece            | Color  |
|--------|------------------|-------|
| P      | Pawn             | White  |
| R      | Rook             | White  |
| N      | Knight           | White  |
| B      | Bishop           | White  |
| Q      | Queen            | White  |
| K      | King             | White  |
| p      | Pawn             | Black  |
| r      | Rook             | Black  |
| n      | Knight           | Black  |
| b      | Bishop           | Black  |
| q      | Queen            | Black  |
| k      | King             | Black  |
| .      | Empty square     | -      |

shows all white pieces in uppercase and all black pieces in lowercase.

