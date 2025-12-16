class Game
  MAX_ROUNDS = 12
  COLOR_CHOICES = %w[Red Blue Yellow Green White Black].freeze

  attr_reader :rounds, :setter, :breaker, :winner, :mode

  def self.color_choices
    COLOR_CHOICES
  end

  def initialize
    get_mode
    @winner = nil
    start_game(@mode)
  end

  private

  def get_mode
    puts 'Do you want to try to crack the code (1) or set the code (2)'
    puts 'Type the coresponding number'
    loop do
      @mode = gets.chomp.to_i
      break if @mode == 1 || @mode == 2

      puts 'Please choose either option 1 or option 2'
    end
  end

  def start_game(mode)
    initialize_players(mode)
    initialize_rounds
    initialize_board
    play_game
  end

  # Initialize Methods
  def initialize_board
    @board = Board.new('board', self)
  end

  def initialize_players(mode)
    case mode
    when 1
      @setter = ComputerSetter.new('The Computer')
      @breaker = HumanBreaker.new('You')
    when 2
      @setter = HumanSetter.new('You')
      @breaker = ComputerBreaker.new('The Computer')
    end
  end

  def initialize_rounds
    @rounds = []
    12.times do |number|
      @rounds.push(Round.new(number + 1, self))
    end
    @current_round = 1
  end

  # Playing Methods
  def play_game
    until @winner || @current_round > 12
      @board.draw_board
      @rounds[@current_round - 1].play_round
      check_result
      @current_round += 1
    end
  end

  def check_result
    if @rounds[@current_round - 1].feedback == %w[Black Black Black Black]
      @winner = @breaker
      @board.draw_board
      puts '--------------------'
      puts "| #{@breaker.name} won the game |"
      puts '--------------------'
    elsif @current_round == 12
      @winner = @setter
      @board.draw_board
      puts '------------------------------'
      puts "| #{@setter.name} won the game |"
      puts '------------------------------'
    end
  end
end
