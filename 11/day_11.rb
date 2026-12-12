value = 2026

File.foreach("input.txt") do |line|
  _, eq = line.chomp.split("=")
  if eq.include?("if")
    _, condition = eq.split(" if ")
    num = condition.split(" ").last.to_i
    if condition.include?("<") and value >= num  
        next
    end
    if condition.include?(">") and value <= num  
        next
    end
  end
  pos1,_,pos2 = eq.split(" ")
  if pos1.include?("acc")
    value = value + pos2.to_i 
  else
    value = pos1.to_i - value
  end 
  puts "(#{eq})"
end

puts "#{value}" 

intervals = [[2026, 2026]]

File.readlines("input.txt").reverse_each do |line|
  _, equation = line.chomp.split("=")
  operation, condition = equation.split(" if ")
  left, _, right = operation.split(" ")

  previous_intervals = []

  for from, to in intervals
    if left == "acc"
      previous_from = from - right.to_i
      previous_to = to - right.to_i
    else
      previous_from = left.to_i - to
      previous_to = left.to_i - from
    end

    if condition.nil?
      previous_intervals.append([previous_from, previous_to])
      next
    end

    limit = condition.split(" ").last.to_i

    if condition.include?("<")
      executed_from = previous_from
      executed_to = [previous_to, limit - 1].min

      skipped_from = [from, limit].max
      skipped_to = to
    else
      executed_from = [previous_from, limit + 1].max
      executed_to = previous_to

      skipped_from = from
      skipped_to = [to, limit].min
    end

    if executed_from <= executed_to
      previous_intervals.append([executed_from, executed_to])
    end
    if skipped_from <= skipped_to
      previous_intervals.append([skipped_from, skipped_to])
    end
  end

  previous_intervals.sort_by! { |from, to| from }
  merged_intervals = []

  for from, to in previous_intervals
    if merged_intervals.empty? || from > merged_intervals.last[1] + 1
      merged_intervals.append([from, to])
    else
      merged_intervals.last[1] = [merged_intervals.last[1], to].max
    end
  end

  intervals = merged_intervals
end

total = 0
for from, to in intervals
  total += to - from + 1
end

puts "#{total}"
