class Round
  attr_accessor :code, :number, :feedback

  def initialize(number, game)
    @number = number
    @game = game
    @code = ['      ', '      ', '      ', '      ']
    @feedback = ['     ', '     ', '     ', '     ']
  end

  def play_round
    show_breaker_prompt
    get_breaker_choice
  end

  def show_breaker_prompt
    puts '--------------'
    puts "| Round No #{@number} |"
    puts '--------------'
    puts 'Can you crack the secret code? Choose 4 colors (options: Red, Blue, Yellow, Green, White, Black)'
  end

  def get_breaker_choice
    @code.length.times { @code.pop }
    loop_breaker_question
  end

  def loop_breaker_question
    loop do
      @code = gets.chomp.split(' ')
      if check_breaker_choice(@code) && @code.length == 4
        @feedback = @game.setter.give_feedback(@code)
        break
      else
        puts 'Please choose 4 colors, seperate them with a blank space and check the spelling'
      end
    end
  end

  def check_breaker_choice(input_array)
    input_array.all? do |element|
      Game.color_choices.any? do |color|
        element == color
      end
    end
  end
end
