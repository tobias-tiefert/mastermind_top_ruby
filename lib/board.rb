class Board
  def initialize(name, game)
    @name = name
    @game = game
  end

  def draw_board
    @game.winner ? draw_revealed_code : draw_secret_code
    @game.rounds.reverse.each do |round|
      draw_round(round)
    end
  end

  def draw_round(round)
    puts "ROUND #{round.number}"
    puts "(#{round.feedback[0]}) (#{round.feedback[1]}) | [#{round.code[0]}] [#{round.code[1]}] [#{round.code[2]}] [#{round.code[3]}] "
    puts "(#{round.feedback[2]}) (#{round.feedback[3]}) | "
    puts '--------------------------------------------------------'
  end

  def draw_secret_code
    puts '--------------------------------------------------------'
    puts 'Secret code:    | [??????] [??????] [??????] [??????] '
    puts '--------------------------------------------------------'
  end

  def draw_revealed_code
    puts '--------------------------------------------------------'
    puts "Secret code:    | [#{@game.setter.code[0]}] [#{@game.setter.code[1]}] [#{@game.setter.code[2]}] [#{@game.setter.code[3]}] "
    puts '--------------------------------------------------------'
  end
end
