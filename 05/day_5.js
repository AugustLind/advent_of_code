const fs = require('fs');

const rawInput = fs.readFileSync('input.txt', 'utf8').trim();

console.log(rawInput);

const buttonTokens = rawInput
  .split(/\s+/)
  .map(token => token.slice(1, -1));

const buttons = buttonTokens.map(createButton);

const allVisited = new Set([0n]);
let currentLayer = new Set([0n]);

for (let i = 0; i < 3; i++) {

  let newLayer = new Set([0n]);

  for (const val of currentLayer) {
    for (const btn of buttons) {
      allVisited.add(btn(val));
      newLayer.add(btn(val));
    }
  }
  currentLayer = newLayer;
}

let totalSum = 0n;
for (const val of allVisited) {
  totalSum += val;
}

console.log("Svar:", totalSum.toString());

function createButton(token) {
  if (token === 'oct') {
    return (x) => BigInt(x.toString(8));
  }
  if (token === 'bksp') {
    return (x) => x / 10n;
  }
  if (token.slice(0, 1) === "*") {
    return (x) => x * BigInt(token.slice(1));
  }
  if (token.slice(0, 1) === "/") {
    return (x) => x / BigInt(token.slice(1));
  }
  if (token.slice(1, 3) === "->") {
    return (x) => BigInt(String(x).replaceAll(token.slice(0, 1), token.slice(3, 4)));
  }
  if (token.length === 1) {
    const val = BigInt(token);
    return (x) => (x === 0n ? val : BigInt(x.toString() + token));
  }

  throw new Error(`Ukjent knapp: ${token}`);
}

// part 2

const allVisited2 = new Set([0n]);
let currentLayer2 = new Set([0n]);

do {

  let newLayer = new Set([]);

  for (const val of currentLayer2) {
    for (const btn of buttons) {
      let newVal = btn(val);
      if (allVisited2.has(newVal) || newVal > 9999n) {
        continue;
      }
      allVisited2.add(newVal);
      newLayer.add(newVal);
    }
  }
  currentLayer2 = newLayer;
} while (currentLayer2.size != 0);


let totalSum2 = 0n;
for (const val of allVisited2) {
  totalSum2 += val;
}

console.log("Svar på del 2:", totalSum2.toString());


