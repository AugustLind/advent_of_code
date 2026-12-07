import numpy as np

lines = open("input.txt", "r", encoding="utf-8").readlines()

names = set()
for line in lines:
    words = line.split()
    names.add(words[0])
    if words[2] != "at":
        names.add(words[-1])
    if words[2] == "between":
        names.add(words[-3])

names = list(names)
indexes = {name: i for i, name in enumerate(names)}
matrix = []
x_values = []
y_values = []

for line in lines:
    words = line.split()
    location = words[0]
    row = np.zeros(len(names))

    if words[2] == "at":
        x, y = map(int, words[-1].split(","))
        row[indexes[location]] = 1
    elif words[-2] == "from":
        other = words[-1]
        x, y = map(int, words[2].split(","))
        row[indexes[location]] = 1
        row[indexes[other]] = -1
    else:
        first = words[-3]
        second = words[-1]
        x = y = 0
        row[indexes[location]] = 2
        row[indexes[first]] = -1
        row[indexes[second]] = -1

    matrix.append(row)
    x_values.append(x)
    y_values.append(y)

x = np.linalg.lstsq(matrix, x_values, rcond=None)[0]
y = np.linalg.lstsq(matrix, y_values, rcond=None)[0]

print(round(x[indexes["X"]]), round(y[indexes["X"]]))
