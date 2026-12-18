-- Numeric for loops, while loops, break and nesting
for i = 1, 5 do
   io.write(i, " ")
end
print()

for i = 10, 1, -3 do
   io.write(i, " ")
end
print()

for i = 0, 1, 0.25 do
   io.write(i, " ")
end
print()

for i = 5, 1 do
   print("never printed")
end

local n = 0
while n < 5 do
   n = n + 1
   io.write(n * n, " ")
end
print()

-- break out of a while loop
local i = 0
while true do
   i = i + 1
   if i * i > 200 then
      break
   end
end
print("first square over 200:", i, i * i)

-- break only exits the innermost loop
for a = 1, 4 do
   for b = 1, 4 do
      if b > a then
         break
      end
      io.write(a, "", b, " ")
   end
end
print()

-- Multiplication table
for r = 1, 5 do
   local row = ""
   for c = 1, 5 do
      row = row .. string.format("%4d", r * c)
   end
   print(row)
end

-- Collatz sequence lengths
local function collatz(x)
   local steps = 0
   while x ~= 1 do
      if x % 2 == 0 then
         x = x // 2
      else
         x = 3 * x + 1
      end
      steps = steps + 1
   end
   return steps
end
local best = 1
local best_len = 0
for x = 1, 1000 do
   local len = collatz(x)
   if len > best_len then
      best = x
      best_len = len
   end
end
print("longest collatz below 1000:", best, best_len)

-- Loop bounds are evaluated once
local limit = 3
for k = 1, limit do
   limit = limit + 1
   io.write(k, " ")
end
print(limit)
