-- Bitwise operators, comparisons and unary operators
local x = 0xF0
local y = 0x3C
print(x & y, x | y, x ~ y)
print(~0, ~x)
print(1 << 10, 1024 >> 3, 0xFF >> 4 << 4)
print(5 & 3 | 8, 5 | 3 & 8)
print(1 + 2 << 3)

print(1 < 2, 2 <= 2, 3 > 4, 4 >= 5, 5 == 5, 5 ~= 6)
print("a" < "b", "abc" < "abd", "Z" < "a")
print(not nil, not false, not 0, not not true)
print(- -5, -(-(-5)))
print(#"hello", #{1, 2, 3})

-- Counting set bits
local function popcount(n)
   local count = 0
   while n ~= 0 do
      count = count + (n & 1)
      n = n >> 1
   end
   return count
end

for i = 0, 16 do
   io.write(popcount(i), " ")
end
print()

-- Converting numbers to binary strings
local function tobinary(n)
   if n == 0 then
      return "0"
   end
   local s = ""
   while n > 0 do
      s = (n % 2) .. s
      n = n // 2
   end
   return s
end

print(tobinary(0), tobinary(5), tobinary(255), tobinary(1024))
