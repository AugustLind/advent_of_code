values = {}

with open("input.txt", "r", encoding="utf-8") as file:
    for line in file:
        val = int(line.strip())
        if val in values:
            values[val] += 1
        else:
            values[val] = 1

val1 = max(values, key=values.get)
values.pop(val1)
val2 = max(values, key=values.get)
values.pop(val2)
val3 = max(values, key=values.get)
values.pop(val3)

print(val1 * val2 * val3)

# part 2

val4 = min(values, key=values.get)
values.pop(val4)
val5 = min(values, key=values.get)
values.pop(val5)
val6 = min(values, key=values.get)
values.pop(val6)

print(val4 * val5 * val6)
