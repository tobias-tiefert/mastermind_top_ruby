class ComputerBreaker < Breaker
  def initialize(name)
    super(name)
    @code = [nil, nil, nil, nil]
    @colors = {
      hashes: [
        @red = create_color_hash('red'),
        @blue = create_color_hash('blue'),
        @yellow = create_color_hash('yellow'),
        @green = create_color_hash('green'),
        @black = create_color_hash('black'),
        @white = create_color_hash('white')
      ],
      untested: %w[Red Blue Yellow Green Black White],
      in_evaluation: [],
      excluded: [],
      included: []
    }
  end

  def code
    if @code.none?(nil)
      @code
    elsif !@colors[:in_evaluation].empty? || !@colors[:included].empty?
      evaluate
    else
      test_two_colors
    end
  end

  def analyze(input_code, feedback)
    case @current_strategy
    when 'test_two_colors' then analyze_two_colors(input_code, feedback)
    when 'evaluate' then analyze_evaluate(input_code, feedback)
    end
  end

  private

  def create_color_hash(color)
    {
      name: color.capitalize,
      positions: [{ if_true: [], if_false: [] }, { if_true: [], if_false: [] }, { if_true: [], if_false: [] },
                  { if_true: [], if_false: [] }],
      exclusion: []
    }
  end

  def test_two_colors
    @current_strategy = 'test_two_colors'
    color1 = @colors[:untested][0]
    color2 = @colors[:untested][1]
    @colors[:untested] -= [color1, color2]
    @colors[:in_evaluation] = (@colors[:in_evaluation] + [color1, color2]).uniq
    [color1, color1, color2, color2]
  end

  def evaluate
    @current_strategy = 'evaluate'
    color1 = if !@colors[:in_evaluation].empty?
               @colors[:in_evaluation].first
             else
               @colors[:untested].first
             end

    color2 = if !@colors[:untested].empty? && !@colors[:in_evaluation].empty?
               @colors[:untested].first
             elsif !@colors[:untested].empty? && @colors[:in_evaluation].empty?
               @colors[:untested][1]
             else
               @colors[:in_evaluation][1]
             end

    @evalutate_color1 = color1
    @evalutate_color2 = color2
    @colors[:untested] -= [color1, color2]
    @colors[:in_evaluation] = (@colors[:in_evaluation] + [color1]).uniq if @colors[:in_evaluation].empty?
    @colors[:in_evaluation] = (@colors[:in_evaluation] + [color2]).uniq

    color1_position = translate_colors(color1)[:positions].index { |position| position != false }
    output = @code.map { |position| position.nil? ? color2 : position }
    output[color1_position] = color1
    output
  end

  def analyze_two_colors(input_code, feedback)
    if feedback.empty?
      exclude_colors(input_code)
    else
      set_color_attributes(input_code, feedback)
    end
  end

  def analyze_evaluate(input_code, feedback)
    adjusted_code = input_code - @code.compact
    adjusted_feedback = adjust_feedback(feedback)
    color1 = @evalutate_color1
    color2 = @evalutate_color2
    color1_positions = find_positions(input_code, color1)
    color2_positions = find_positions(input_code, color2)

    if adjusted_feedback.empty?
      exclude_colors(adjusted_code)

    elsif adjusted_feedback.length == 1 && adjusted_feedback.include?('Black')
      if @colors[:included].include?(color1)
        @colors[:excluded] = (@colors[:excluded] + [color2]).uniq
        @colors[:in_evaluation] -= [color2, color1]
        @code[color1_positions.first] = color1
        run_if_true(color1, color1_positions.first)
        update_other_colors(color1_positions.first)
      else
        translate_colors(color1)[:exclusion] += [color2]
        translate_colors(color2)[:exclusion] += [color1]
      end

    elsif adjusted_feedback.length == 1 && adjusted_feedback.include?('White')
      if @colors[:included].include?(color1)
        @colors[:excluded] = (@colors[:excluded] + [color2]).uniq
        @colors[:in_evaluation] -= [color2]
        run_if_false(color1, color1_positions.first)
      else
        translate_colors(color1)[:exclusion] += [color2]
        translate_colors(color2)[:exclusion] += [color1]
      end
    elsif adjusted_feedback.length == 2 && adjusted_feedback.include?('Black') && adjusted_feedback.include?('White')
      if @colors[:excluded].length < 2
        run_exclusions(color1)
        run_exclusions(color2)
      end
      same_color_alternative_positions(color2, color2_positions)

      to_false(color2, color1_positions)
      to_false(color1, color1_positions)

    elsif adjusted_feedback.length == 2 && adjusted_feedback.include?('Black')
      @colors[:included] = (@colors[:included] + [color1, color2]).uniq
      if @colors[:excluded].length < 2
        run_exclusions(color1)
        run_exclusions(color2)
      end
      same_color_alternative_positions(color2, color2_positions)
      to_false(color2, color1_positions)
      @code[color1_positions.first] = color1
      @colors[:in_evaluation] -= [color1]
      update_other_colors(color1_positions.first)
    elsif adjusted_feedback.length == 2 && adjusted_feedback.include?('White')
      @colors[:included] = (@colors[:included] + [color1, color2]).uniq
      if @colors[:excluded].length < 2
        run_exclusions(color1)
        run_exclusions(color2)
      end
      same_color_alternative_positions(color1, color2_positions)
      to_false(color1, color1_positions)
      @code[color1_positions.first] = color2
      @colors[:in_evaluation] -= [color2]
      update_other_colors(color1_positions.first)
    end
    check_exclusion_length(color1)
    check_excluded
  end

  def check_excluded
    return unless @colors[:excluded].length == 2

    @colors[:included] = (@colors[:included] + @colors[:untested] + @colors[:in_evaluation]).uniq
    @colors[:in_evaluation] = @colors[:included] - @code.compact
  end

  def check_exclusion_length(color)
    color_hash = translate_colors(color)
    return unless color_hash[:exclusion].length == 3

    # Color muss raus
    color_hash[:exclusion].uniq.each do |color_name|
      @colors[:included] = (@colors[:included] + [color_name]).uniq
    end
    @colors[:excluded] = (@colors[:excluded] + [color]).uniq
    @colors[:in_evaluation] = (@colors[:in_evaluation] - [color]).uniq
  end

  def adjust_feedback(input_feedback)
    output = []
    input_feedback.each do |item|
      output << item
    end
    if input_feedback.include?('Black')
      @code.compact.each do
        index_black = output.index('Black')
        output.delete_at(index_black)
      end
    end

    output
  end

  def exclude_colors(input_code)
    @colors[:in_evaluation] -= input_code.uniq
    @colors[:excluded] = (@colors[:excluded] + input_code.uniq).uniq
    exclude_conclusion
  end

  def exclude_conclusion
    return unless @colors[:excluded].length == 2

    @colors[:included] += (@colors[:in_evaluation] + @colors[:untested]).uniq
    @colors[:in_evaluation] = @colors[:included] - @code.compact
    @colors[:untested] = []
  end

  def run_exclusions(color)
    color_hash = translate_colors(color)
    color_hash[:exclusion].each do |exclusion_color|
      @colors[:excluded] = (@colors[:excluded] + [exclusion_color]).uniq
      @colors[:in_evaluation] -= [exclusion_color]
    end
    exclude_conclusion
  end

  def run_all_if_falses(color)
    color_hash = translate_colors(color)
    color_hash[:positions].each do |position|
      next if [false, true].include?(position)

      position[:if_false].each do |statement|
        if statement[2] == true
          @colors[:included] = (@colors[:included] + [statement[0]]).uniq
          @colors[:in_evaluation] = (@colors[:in_evaluation] - [statement[0]]).uniq
          run_exclusions(statement[0])

          @code[statement[1]] = statement[0]
          update_other_colors(statement[1])
          translate_colors(statement[0])[:positions][statement[1]] = statement[2]
        else
          translate_colors(statement[0])[:positions][statement[1]] = statement[2]
        end
      end
    end
  end

  def run_if_true(color, position)
    color_hash = translate_colors(color)
    color_hash[:positions][position][:if_true].each do |statement|
      if statement[2] == true
        @colors[:included] = (@colors[:included] + [statement[0]]).uniq
        @colors[:in_evaluation] = (@colors[:in_evaluation] - [statement[0]]).uniq
        run_exclusions(statement[0])

        @code[statement[1]] = statement[0]
        update_other_colors(statement[1])
        translate_colors(statement[0])[:positions][statement[1]] = statement[2]
      else
        translate_colors(statement[0])[:positions][statement[1]] = statement[2]
      end
    end
    check_position_conclusions(color)
  end

  def check_position_conclusions(color)
    color_hash = translate_colors(color)
    falses_count = color_hash[:positions].count(false)
    if falses_count == 3 && @colors[:included].include?(color)
      color_position = color_hash[:positions].index { |position| position != false }
      @code[color_position] = color
      @colors[:in_evaluation] = @colors[:in_evaluation] - [color]
    elsif color_hash[:positions].any?(true)
      color_position = color_hash[:positions].index { |position| position == true }
      @code[color_position] = color
      @colors[:in_evaluation] = @colors[:in_evaluation] - [color]
    end
  end

  def run_if_false(color, position)
    color_hash = translate_colors(color)
    color_hash[:positions][position][:if_false].each do |statement|
      if statement[2] == true
        @colors[:included] = (@colors[:included] + [statement[0]]).uniq
        @colors[:in_evaluation] = (@colors[:in_evaluation] - [statement[0]]).uniq
        run_exclusions(statement[0])

        @code[statement[1]] = statement[0]
        update_other_colors(statement[1])
        translate_colors(statement[0])[:positions][statement[1]] = statement[2]
      else
        translate_colors(statement[0])[:positions][statement[1]] = statement[2]
      end
    end
  end

  def update_other_colors(position)
    @colors[:hashes].each do |color_hash|
      color_hash[:positions][position] = false
    end
  end

  def set_color_attributes(input_code, feedback)
    color1 = input_code.uniq[0]
    color2 = input_code.uniq[1]
    color1_positions = find_positions(input_code, color1)
    color2_positions = find_positions(input_code, color2)

    if feedback.length == 1 && feedback.include?('Black')
      translate_colors(color1)[:exclusion] += [color2]
      translate_colors(color2)[:exclusion] += [color1]
      to_false(color1, color2_positions)
      to_false(color2, color1_positions)
      same_color_two_positions(color1, color1_positions)
      same_color_two_positions(color2, color2_positions)
    elsif feedback.length == 1 && feedback.include?('White')
      translate_colors(color1)[:exclusion] += [color2]
      translate_colors(color2)[:exclusion] += [color1]
      to_false(color1, color1_positions)
      to_false(color2, color2_positions)
      same_color_two_positions(color1, color2_positions)
      same_color_two_positions(color2, color1_positions)

    elsif feedback.length == 2 && feedback.include?('Black') && feedback.include?('White')
      @colors[:included] = (@colors[:included] + [color1, color2]).uniq
      two_colors_if_true_then_true_same_postion(color1, color2, color1_positions)
      two_colors_if_true_then_true_same_postion(color1, color2, color2_positions)
      two_colors_if_true_then_false_different_positions(color1, color2, color1_positions, color2_positions)
      two_colors_if_true_then_false_different_positions(color2, color1, color2_positions, color1_positions)
      # two_colors_if_false_then_true_same_postion(color1, color2, color1_positions)
      # two_colors_if_false_then_true_same_postion(color1, color2, color2_positions)

    elsif feedback.length == 2 && feedback.include?('Black')
      @colors[:included] = (@colors[:included] + [color1, color2]).uniq
      same_color_two_positions(color1, color1_positions)
      same_color_two_positions(color2, color2_positions)
      to_false(color1, color2_positions)
      to_false(color2, color1_positions)

    elsif feedback.length == 2 && feedback.include?('White')
      @colors[:included] = (@colors[:included] + [color1, color2]).uniq
      to_false(color1, color1_positions)
      to_false(color2, color2_positions)
      same_color_two_positions(color1, color2_positions)
      same_color_two_positions(color2, color1_positions)
    end
  end

  def find_positions(input_code, color)
    output = []
    input_code.each_with_index do |item, index|
      output.push(index) if item == color
    end
    output
  end

  def same_color_two_positions(color, positions)
    color_hash = translate_colors(color)
    positions.each do |position1|
      positions.each do |position2|
        next if position1 == position2 || color_hash[:positions][position1] == false

        color_hash[:positions][position1][:if_true] += [[color_hash[:name], position2, false]]
        color_hash[:positions][position1][:if_false] += [[color_hash[:name], position2, true]]
      end
    end
  end

  def same_color_alternative_positions(color, positions)
    color_hash = translate_colors(color)
    positions.each do |position1|
      positions.each do |position2|
        next if position1 == position2 || color_hash[:positions][position1] == false

        color_hash[:positions][position1][:if_true] += [[color_hash[:name], position2, false]]
      end
    end
  end

  def two_colors_if_true_then_true_same_postion(color1, color2, positions)
    color_hash1 = translate_colors(color1)
    color_hash2 = translate_colors(color2)
    positions.each do |position1|
      positions.each do |position2|
        unless position1 == position2
          color_hash1[:positions][position1][:if_true] += [[color_hash2[:name], position2,
                                                            true]]
        end
        unless position1 == position2
          color_hash2[:positions][position1][:if_true] += [[color_hash1[:name], position2,
                                                            true]]
        end
      end
    end
  end

  def two_colors_if_false_then_true_same_postion(color1, color2, positions)
    color_hash1 = translate_colors(color1)
    color_hash2 = translate_colors(color2)
    positions.each do |position|
      color_hash1[:positions][position][:if_false] += [[color_hash2[:name], position, true]]
      color_hash2[:positions][position][:if_false] += [[color_hash1[:name], position, true]]
    end
  end

  def two_colors_if_true_then_false_different_positions(color1, color2, color1_positions, color2_positions)
    color_hash1 = translate_colors(color1)
    color_hash2 = translate_colors(color2)
    color1_positions.each do |position1|
      color2_positions.each do |position2|
        unless position1 == position2
          color_hash1[:positions][position1][:if_true] += [[color_hash2[:name], position2,
                                                            false]]
        end
      end
    end
  end

  def to_false(color, positions)
    color_hash = translate_colors(color)
    positions.each do |position|
      unless color_hash[:positions][position] == false || color_hash[:positions][position][:if_false].empty?
        positions.each do |position|
          run_if_false(color, position)
        end
      end
      color_hash[:positions][position] = false
    end
  end

  def translate_colors(color)
    if color == 'Red'
      @red
    elsif color == 'Blue'
      @blue
    elsif color == 'Yellow'
      @yellow
    elsif color == 'Green'
      @green
    elsif color == 'Black'
      @black
    elsif color == 'White'
      @white
    end
  end
end
