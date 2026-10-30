-- Basic arithmetic, precedence and associativity
print(1 + 2 * 3)
print((1 + 2) * 3)
print(10 - 4 - 3)
print(2 ^ 3 ^ 2)
print(-2 ^ 2)
print(7 / 2)
print(7 // 2)
print(-7 // 2)
print(7 % 3)
print(-7 % 3)
print(7.5 % 2)
print(1e3, 1.5e2, 0x10, 0xff)
print(3 * 4 + 5 * 6 - 7 / 7)
print(100 // 7 * 7 + 100 % 7)

local a = 17
local b = 5
print(a + b, a - b, a * b, a / b, a // b, a % b)
print(math.floor(a / b), math.ceil(a / b))
print(math.max(a, b, 42), math.min(a, b, -3))
print(math.abs(-12), math.abs(12))
print(math.type(a), math.type(a / b), math.type("x"))
print(math.tointeger(8.0), 3 == 3.0)

-- Running sums with integers and floats
local sum = 0
local fsum = 0.0
for i = 1, 10 do
   sum = sum + i * i
   fsum = fsum + 1 / i
end
print(sum)
print(string.format("%.6f", fsum))

-- Integer limits
print(math.maxinteger, math.mininteger)
print(math.maxinteger + 1 == math.mininteger)
