using System.IO;
using System.Collections.Generic;

Dictionary<string, (int, int)> values = new Dictionary<string, (int, int)>();
Queue<string> pending = new Queue<string>(File.ReadLines("input.txt"));

while (!values.ContainsKey("SHOVEL") && pending.Count > 0)
{
    string line = pending.Dequeue();
    string[] words = line.Split(' ');

    if (words[2] == "at")
    {
        string[] pos = words[^1].Split(',');
        values.Add(words[0], (int.Parse(pos[0]), int.Parse(pos[1])));
    }
    else if (words[^2] == "from")
    {
        var relative_pos = words[^1];

        if (!values.ContainsKey(relative_pos))
        {
            pending.Enqueue(line);
            continue;
        }

        string[] change = words[2].Split(',');
        var x = values[relative_pos].Item1 + int.Parse(change[0]);
        var y = values[relative_pos].Item2 + int.Parse(change[1]);
        values.Add(words[0], (x, y));
    }
    else
    {
        var pos1 = words[^1];
        var pos2 = words[^3];

        if (!values.ContainsKey(pos1) || !values.ContainsKey(pos2))
        {
            pending.Enqueue(line);
            continue;
        }

        var x = (values[pos1].Item1 + values[pos2].Item1) / 2;
        var y = (values[pos1].Item2 + values[pos2].Item2) / 2;
        values.Add(words[0], (x, y));
    }
}

Console.WriteLine(values["SHOVEL"]);
