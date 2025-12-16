# Class for the Breaker Player (the one who chooses the secret code)
class Setter < Player
  attr_reader :code

  def initialize(name)
    super
    @correct_color = 'White'
    @correct_color_and_place = 'Black'
    choose_code
  end

  def give_feedback(input_array)
    feedback = []
    return feedback if (@code - input_array).length >= 4

    checked_colors = []
    input_array.each_with_index do |element, index|
      if element == @code[index]
        feedback.push(@correct_color_and_place)
        checked_colors.push(element)
      end
    end
    input_array.each_with_index do |element, index|
      feedback.push(@correct_color) if @code.include?(element) && !checked_colors.include?(element)
      checked_colors.push(element)
    end
    feedback.shuffle
  end

  private

  def choose_code
    @code = Game.color_choices.sample(4)
  end
end
