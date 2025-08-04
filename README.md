# Ruby Maze Game

This is a Ruby implementation of a maze game based on the original J2ME maze game by Carol Hamer. The game features procedurally generated mazes using a randomized depth-first search algorithm.

## Features

- **Procedural Maze Generation**: Each maze is randomly generated using the same algorithm as the original J2ME game
- **Player Movement**: Navigate through the maze using keyboard controls
- **Game State Management**: Track player position, game completion, and maze state
- **Multiple Versions**: Two different implementations for different use cases

## Files

### 1. `maze_game.rb` - Advanced Version
- Uses the `curses` library for a more polished terminal interface
- Color-coded display (walls, paths, player, exit)
- Real-time input handling with arrow keys
- Smooth screen updates

**Requirements:**
- Ruby with `curses` library
- Terminal that supports curses

**To run:**
```bash
ruby maze_game.rb
```

**Controls:**
- Arrow keys: Move player
- `q`: Quit game
- `n`: Generate new maze

### 2. `simple_maze_game.rb` - Portable Version
- No external dependencies beyond standard Ruby
- Simple console-based interface
- Works on any system with Ruby installed

**Requirements:**
- Ruby (any version)

**To run:**
```bash
ruby simple_maze_game.rb
```

**Controls:**
- `w`: Move up
- `a`: Move left
- `s`: Move down
- `d`: Move right
- `q`: Quit game
- `n`: Generate new maze

## Game Mechanics

### Maze Generation Algorithm
The maze is generated using a randomized depth-first search algorithm:

1. **Initialize Grid**: Create a grid with walls and potential path squares
2. **Start Point**: Randomly select a starting point in the maze
3. **Path Creation**: Iteratively connect squares to create paths
4. **Linking**: Connect new squares to existing paths by breaking walls
5. **Completion**: Continue until all accessible squares are connected

### Game Rules
- The player starts at position (1, 1)
- The goal is to reach the exit at the bottom-right corner
- Players can only move through paths (white spaces)
- Walls (black spaces) block movement
- The game ends when the player reaches the exit

### Maze Structure
- **Walls (#)**: Impassable barriers
- **Paths (space)**: Walkable areas
- **Player (@)**: Current player position
- **Exit (E)**: Goal location

## Technical Details

### Key Classes and Methods

#### MazeGame/SimpleMazeGame
- `initialize`: Set up game state and generate initial maze
- `generate_maze`: Create the maze data structure
- `create_maze`: Implement the maze generation algorithm
- `link_square`: Connect squares during maze generation
- `draw`: Render the current game state
- `handle_input`: Process player input
- `run`: Main game loop

#### Maze Generation
- Uses a 2D array to represent the maze
- Values: 0 (wall), 1 (path), 2 (possible), 3 (undecided)
- Ensures mazes are always solvable
- Creates unique layouts for each generation

## Differences from Original J2ME Version

### Adapted Features
- **Display**: Terminal-based instead of graphical
- **Input**: Keyboard-based instead of mobile controls
- **Platform**: Cross-platform Ruby instead of J2ME
- **UI**: Simplified interface for terminal display

### Preserved Features
- **Maze Generation Algorithm**: Identical to original
- **Game Logic**: Same movement and collision detection
- **Game Flow**: Same start, play, and completion states
- **Randomization**: Same random maze generation

## Installation and Setup

### Prerequisites
- Ruby (2.0 or higher recommended)

### For Advanced Version (maze_game.rb)
```bash
# On macOS/Linux
gem install curses

# On Windows (may require additional setup)
gem install curses
```

### For Simple Version (simple_maze_game.rb)
No additional setup required - works with standard Ruby installation.

## Running the Game

1. **Choose your version**:
   - Use `simple_maze_game.rb` for maximum compatibility
   - Use `maze_game.rb` for better visual experience (if curses is available)

2. **Run the game**:
   ```bash
   ruby simple_maze_game.rb
   # or
   ruby maze_game.rb
   ```

3. **Play the game**:
   - Navigate to the exit (E) using the controls
   - Avoid walls (#)
   - Generate new mazes with 'n' key

## Troubleshooting

### Common Issues

**"Terminal doesn't support required features"**
- Use `simple_maze_game.rb` instead
- This version works on all terminals

**"curses library not found"**
- Install curses: `gem install curses`
- Or use the simple version which doesn't require curses

**Screen not clearing properly**
- The simple version uses `system('clear')` or `system('cls')`
- Should work on most Unix-like systems and Windows

## Contributing

Feel free to enhance the game with additional features:
- Different maze generation algorithms
- Multiple difficulty levels
- Score tracking
- Timer functionality
- Sound effects (if using a GUI framework)

## License

This implementation is based on the original J2ME maze game by Carol Hamer. The Ruby adaptation maintains the core game mechanics while adapting the interface for modern terminal environments. 