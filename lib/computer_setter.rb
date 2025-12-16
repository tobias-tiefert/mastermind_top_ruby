class ComputerSetter < Setter
  private

  def choose_code
    @code = Game.color_choices.sample(4)
  end
end
