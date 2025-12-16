class HumanSetter < Setter
  def choose_code
    loop do
      puts 'Choose your secret code (options: Red, Blue, Yellow, Green, White, Black)'
      @code = gets.chomp.split(' ')
      break if check_setter_choice(@code) && @code.length == 4

      puts 'Please choose 4 colors, seperate them with a blank space and check the spelling'
    end
  end

  def check_setter_choice(input_array)
    input_array.all? do |element|
      Game.color_choices.any? do |color|
        element == color
      end
    end
  end
end
