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
    @code.length.times { @code.pop } # empty the empty default answer for the round
    case @game.mode
    when 1
      loop_breaker_question
    when 2
      get_computer_breaker_code
    end
  end

  def get_computer_breaker_code
    @code = @game.breaker.code
    @feedback = @game.setter.give_feedback(@code)
    @game.breaker.analyze(@code, @feedback)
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
