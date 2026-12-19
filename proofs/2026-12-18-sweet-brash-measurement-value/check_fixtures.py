"""Independent finite payoff-table oracle for the synthetic Lean fixtures."""
from itertools import product

def worst(values):
    xs = tuple(values)
    return min(xs) if all(v is not None for v in xs) else None

def best(rules, worlds, evaluate):
    results = [worst(evaluate(rule, w) for w in worlds) for rule in rules]
    return max(v for v in results if v is not None)

bits = (0, 1)
worlds = tuple(product(bits, repeat=2))
tables = tuple(product(bits, repeat=2))

# Opposite optimum, one observation class. Both constant decoders are exhausted.
opposite = best(bits, bits, lambda rule, w: (4 if rule == w else -4)-1)
assert opposite == -5
assert all(max((4 if rule == w else -4)-1 for rule in bits) == 3 for w in bits)

# With one bit, exhaust the four deterministic binary policies.
def xor(w):
    return int(w[0] + w[1] == 1)

only_first = best(tables, worlds, lambda t, w: (4 if t[w[0]] == xor(w) else -4)-1)
only_second = best(tables, worlds, lambda t, w: (4 if t[w[1]] == xor(w) else -4)-1)
assert (only_first, only_second) == (-5, -5)

# Exhaust all policies for two binary first-stage decisions and six observable
# terminal histories: first-bit times {no purchase, returned 0, returned 1}.
def paired(rule, w):
    buy_table, final_table = rule
    buy = buy_table[w[0]]
    history = 3*w[0] + (1+w[1] if buy else 0)
    return (4 if final_table[history] == xor(w) else -4) - 1 - buy

pairs = tuple(product(tables, tuple(product(bits, repeat=6))))
assert len(pairs) == 256
assert best(pairs, worlds, paired) == 2

# Terminal action must agree with follow-up; enumerate three fixed choices and
# nine visibility-dependent choices. None means infeasible, not zero benefit.
stop, still, movie = range(3)
payoffs = ((0, 3, None), (0, 1, 7))
prices = (0, 1, 3)
def visibility(rule, readable):
    a = rule[readable]
    p = payoffs[readable][a]
    return None if p is None else p-1-prices[a]

fixed = tuple((a,a) for a in range(3))
adaptive = tuple(product(range(3), repeat=2))
assert best(fixed, bits, visibility) == -1
assert best(adaptive, bits, visibility) == 1
assert tuple(visibility((still, movie), w) for w in bits) == (1, 3)
assert visibility((movie, movie), 0) is None

print("PASS: opposite decoder, one-bit and paired histories, visibility and costs")
print("Exact best worst-case gains: opposite -5; either single bit -5; pair +2; fixed visibility -1; adaptive visibility +1")
