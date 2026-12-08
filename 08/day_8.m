lines = readlines('input.txt');

seed = extractAfter(lines(1), "Seed: ");
pw_start = str2double(extractAfter(lines(2), "Password start: "));
pw_length = str2double(extractAfter(lines(3), "Password length: "));

lp = 1;
rp = 1;

seed2 = seed;

while strlength(seed) < pw_start + pw_length
  for i = (lp + (rp - lp)):-1:lp
    tegn = extractBetween(seed, i, i);
    seed = seed + tegn;
  end
  lp = lp + 1;
  rp = rp + 2;
end

pw = extractBetween(seed, pw_start, pw_start + pw_length - 1);
disp(pw)

% part 2

% https://leetcode.com/problems/decoded-string-at-index/description/ makes it easier to solve

pw_start = pw_start + 100000000000000;

l = strlength(seed2);
pw = "";

for i = pw_start:pw_start + pw_length - 1

  p = i;

  while p > l

    n = ceil((sqrt(1 + 8*(p-l)) - 1)/2);

    lp = n;
    rp = 2*n - 1;

    prev_length = l + (n-1)*n/2;

    p = rp - (p - prev_length - 1);

  end

  tegn = extractBetween(seed2, p, p);
  pw = pw + tegn;

end

disp(pw)
