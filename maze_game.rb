#!/usr/bin/env ruby

require 'curses'
require 'io/console'

# Maze Game - Ruby Version
# Based on the J2ME maze game by Carol Hamer
# 
# This is a terminal-based maze game where the player navigates
# through a randomly generated maze using arrow keys.

class MazeGame
  # Game constants
  WALL = 0      # Black wall
  PATH = 1      # White path
  POSSIBLE = 2  # Square that could be appended to maze
  UNDECIDED = 3 # Square not yet decided

  def initialize
    @width = 40
    @height = 20
    @player_x = 1
    @player_y = 1
    @old_x = 1
    @old_y = 1
    @game_over = false
    @maze = nil
    @random = Random.new
    
    setup_display
    generate_maze
  end

  def setup_display
    Curses.init_screen
    Curses.crmode
    Curses.noecho
    Curses.curs_set(0)
    Curses.start_color
    Curses.init_pair(1, Curses::COLOR_WHITE, Curses::COLOR_BLACK)  # Path
    Curses.init_pair(2, Curses::COLOR_BLACK, Curses::COLOR_BLACK)  # Wall
    Curses.init_pair(3, Curses::COLOR_RED, Curses::COLOR_BLACK)    # Player
    Curses.init_pair(4, Curses::COLOR_GREEN, Curses::COLOR_BLACK)  # Exit
  rescue
    puts "Error: Terminal doesn't support required features"
    exit 1
  end

  def generate_maze
    @maze = Array.new(@width) { Array.new(@height, WALL) }
    
    # Initialize with a lattice framework
    (1...@width-1).each do |i|
      (1...@height-1).each do |j|
        if (i % 2 == 1) || (j % 2 == 1)
          @maze[i][j] = PATH
        end
      end
    end
    
    # Set entrance
    @maze[0][1] = PATH
    create_maze
  end

  def create_maze
    # Create initial framework of walls
    (1...@maze.length-1).each do |i|
      (1...@maze[i].length-1).each do |j|
        if (i + j) % 2 == 1
          @maze[i][j] = WALL
        end
      end
    end
    
    # Initialize undecided squares
    (1...@maze.length-1).step(2) do |i|
      (1...@maze[i].length-1).step(2) do |j|
        @maze[i][j] = UNDECIDED
      end
    end
    
    # Start maze generation from a random point
    possible_squares = []
    start_x = get_random_int(@maze.length / 2) * 2 + 1
    start_y = get_random_int(@maze[0].length / 2) * 2 + 1
    @maze[start_x][start_y] = POSSIBLE
    possible_squares << [start_x, start_y]
    
    # Generate maze by connecting squares
    while possible_squares.length > 0
      chosen_index = get_random_int(possible_squares.length)
      chosen_square = possible_squares[chosen_index]
      
      @maze[chosen_square[0]][chosen_square[1]] = PATH
      possible_squares.delete_at(chosen_index)
      link_square(chosen_square, possible_squares)
    end
    
    # Set exit
    @maze[@width-1][@height-2] = PATH
  end

  def link_square(chosen_square, possible_squares)
    i, j = chosen_square
    links = []
    
    # Check all four directions
    directions = [
      [-2, 0, -1, 0],   # Left
      [2, 0, 1, 0],     # Right
      [0, -2, 0, -1],   # Up
      [0, 2, 0, 1]      # Down
    ]
    
    directions.each do |dx, dy, link_x, link_y|
      new_x = i + dx
      new_y = j + dy
      link_x_pos = i + link_x
      link_y_pos = j + link_y
      
      if new_x >= 0 && new_x < @maze.length && new_y >= 0 && new_y < @maze[0].length
        if @maze[new_x][new_y] == PATH
          links << [link_x_pos, link_y_pos]
        elsif @maze[new_x][new_y] == UNDECIDED
          @maze[new_x][new_y] = POSSIBLE
          possible_squares << [new_x, new_y]
        end
      end
    end
    
    # Connect to a random adjacent path
    if links.length > 0
      link_choice = get_random_int(links.length)
      link_x, link_y = links[link_choice]
      @maze[link_x][link_y] = PATH
    end
  end

  def get_random_int(upper)
    @random.rand(upper)
  end

  def draw
    Curses.clear
    
    # Draw maze
    @height.times do |y|
      @width.times do |x|
        char = case @maze[x][y]
               when WALL
                 Curses.attron(Curses.color_pair(2))
                 '#'
               when PATH
                 Curses.attron(Curses.color_pair(1))
                 ' '
               else
                 Curses.attron(Curses.color_pair(1))
                 ' '
               end
        
        Curses.addstr(char)
        Curses.attroff(Curses.color_pair(1) | Curses.color_pair(2))
      end
      Curses.addstr("\n")
    end
    
    # Draw player
    Curses.setpos(@player_y, @player_x)
    Curses.attron(Curses.color_pair(3))
    Curses.addstr('@')
    Curses.attroff(Curses.color_pair(3))
    
    # Draw exit
    Curses.setpos(@height-2, @width-1)
    Curses.attron(Curses.color_pair(4))
    Curses.addstr('E')
    Curses.attroff(Curses.color_pair(4))
    
    # Draw instructions
    Curses.setpos(@height + 1, 0)
    Curses.addstr("Use arrow keys to move. Press 'q' to quit, 'n' for new maze")
    
    # Draw game over message
    if @game_over
      Curses.setpos(@height / 2, @width / 2 - 8)
      Curses.attron(Curses.color_pair(3))
      Curses.addstr("MAZE COMPLETED!")
      Curses.attroff(Curses.color_pair(3))
    end
    
    Curses.refresh
  end

  def handle_input
    case Curses.getch
    when Curses::KEY_LEFT
      move_player(-2, 0) if can_move?(@player_x - 1, @player_y)
    when Curses::KEY_RIGHT
      if can_move?(@player_x + 1, @player_y)
        move_player(2, 0)
      elsif at_exit?
        move_player(2, 0)
        @game_over = true
      end
    when Curses::KEY_UP
      move_player(0, -2) if can_move?(@player_x, @player_y - 1)
    when Curses::KEY_DOWN
      move_player(0, 2) if can_move?(@player_x, @player_y + 1)
    when 'q', 'Q'
      return false
    when 'n', 'N'
      new_maze
    end
    true
  end

  def can_move?(x, y)
    return false if x < 0 || x >= @width || y < 0 || y >= @height
    @maze[x][y] == PATH
  end

  def at_exit?
    @player_x == @width - 2 && @player_y == @height - 2
  end

  def move_player(dx, dy)
    @old_x = @player_x
    @old_y = @player_y
    @player_x += dx
    @player_y += dy
  end

  def new_maze
    @player_x = 1
    @player_y = 1
    @old_x = 1
    @old_y = 1
    @game_over = false
    generate_maze
  end

  def run
    begin
      loop do
        draw
        break unless handle_input
      end
    ensure
      Curses.close_screen
    end
  end
end

# Main game loop
if __FILE__ == $0
  begin
    game = MazeGame.new
    game.run
  rescue Interrupt
    puts "\nGame interrupted. Goodbye!"
  rescue => e
    puts "Error: #{e.message}"
    puts e.backtrace.join("\n")
  end
end 