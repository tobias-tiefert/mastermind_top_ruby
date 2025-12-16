class Game
  MAX_ROUNDS = 12
  COLOR_CHOICES = %w[Red Blue Yellow Green White Black].freeze

  attr_reader :rounds, :setter, :winner

  def self.color_choices
    COLOR_CHOICES
  end

  def initialize
    initialize_players('Computer', 'User')
    initialize_rounds
    initialize_board
    play_game
  end

  private

  # Initialize Methods
  def initialize_board
    @board = Board.new('board', self)
    @board.draw_board
  end

  def initialize_players(name1, name2)
    @setter = Setter.new(name1)
    @breaker = Breaker.new(name2)
    @winner = nil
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
      puts '| You won the game |'
      puts '--------------------'
    elsif @current_round == 12
      @winner = @setter
      @board.draw_board
      puts '------------------------------'
      puts "| The #{@setter.name} won the game |"
      puts '------------------------------'
    end
  end
end
