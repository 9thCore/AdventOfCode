lines = open("input.txt", "r").readlines()
acc = 2026
for line in lines:
    exec((line.removesuffix("\n") + " else acc") if ("if" in line) else line)
print(acc)