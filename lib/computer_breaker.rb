class ComputerBreaker < Breaker
  def guess_code
    @code = Game.color_choices.sample(4)
  end
end
