from collections import defaultdict

numbers = open('data/01').read().strip().split("\n")

freqs = defaultdict(int)
for number in numbers:
    freqs[number] += 1

freqs_sorted = sorted(freqs.items(), key=lambda item: item[1])

product = 1
for number, freq in freqs_sorted[-3:]:
    product *= int(number)

print(product)
