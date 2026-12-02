use std::collections::HashMap;
use std::fs;

fn main() {
    let file_path = "input.txt";

    let contents = fs::read_to_string(file_path).expect("Should have been able to read the file");

    let mut tot_dist: i32 = 0;
    let mut values = HashMap::new();

    values.insert('r', 0);
    values.insert('o', 1);
    values.insert('y', 2);
    values.insert('g', 3);
    values.insert('b', 4);
    values.insert('v', 5);

    let mut prev_char = 'r';

    for c in contents.trim().chars() {
        let mut val: i32 = (values.get(&c).copied().unwrap_or(0)
            - values.get(&prev_char).copied().unwrap_or(0)
            + 6)
            % 6;
        if val == 0 {
            val = 6;
        }
        prev_char = c;
        tot_dist += val;
    }
    println!("{tot_dist}");

    // part 2

    let mut dict = HashMap::new();

    dict.insert('r', 0);
    dict.insert('o', 0);
    dict.insert('y', 0);
    dict.insert('g', 0);
    dict.insert('b', 0);
    dict.insert('v', 0);

    for c in contents.trim().chars() {
        dict.insert(c, dict.get(&c).copied().unwrap_or(0) + 1);
    }

    let colors = ['r', 'o', 'y', 'g', 'b', 'v'];
    let mut curr_idx = 0;
    let mut tot_dist_2: i32 = 0;

    for _ in 0..contents.trim().len() {
        for dist in (1..=6).rev() {
            let next_idx = (curr_idx + dist) % 6;
            let next_char = colors[next_idx];

            if dict.get(&next_char).copied().unwrap_or(0) > 0 {
                dict.insert(next_char, dict.get(&next_char).copied().unwrap_or(0) - 1);
                tot_dist_2 += dist as i32;
                curr_idx = next_idx;
                break;
            }
        }
    }
    println!("{tot_dist_2}");
}
