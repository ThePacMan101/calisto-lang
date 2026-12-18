-- Classic recursive functions
local function fact(n)
   if n <= 1 then
      return 1
   end
   return n * fact(n - 1)
end

local function fib(n)
   if n < 2 then
      return n
   end
   return fib(n - 1) + fib(n - 2)
end

function gcd(a, b)
   if b == 0 then
      return a
   end
   return gcd(b, a % b)
end

local function ackermann(m, n)
   if m == 0 then
      return n + 1
   elseif n == 0 then
      return ackermann(m - 1, 1)
   else
      return ackermann(m - 1, ackermann(m, n - 1))
   end
end

for i = 0, 10 do
   io.write(fact(i), " ")
end
print()
for i = 0, 20 do
   io.write(fib(i), " ")
end
print()
print(gcd(48, 18), gcd(17, 5), gcd(100, 75))
print(ackermann(2, 3), ackermann(3, 3))

-- Towers of Hanoi
local moves = 0
local function hanoi(n, from, to, via)
   if n == 0 then
      return
   end
   hanoi(n - 1, from, via, to)
   moves = moves + 1
   if n == 4 then
      print("move disk " .. n .. " from " .. from .. " to " .. to)
   end
   hanoi(n - 1, via, to, from)
end
hanoi(6, "A", "C", "B")
print("total moves:", moves)

-- Mutual recursion
local is_odd
local function is_even(n)
   if n == 0 then
      return true
   end
   return is_odd(n - 1)
end
is_odd = function(n)
   if n == 0 then
      return false
   end
   return is_even(n - 1)
end
print(is_even(10), is_odd(10), is_even(7), is_odd(7))

-- Recursive power by squaring
local function power(b, e)
   if e == 0 then
      return 1
   end
   local half = power(b, e // 2)
   if e % 2 == 0 then
      return half * half
   end
   return half * half * b
end
print(power(2, 10), power(3, 13), power(7, 0))
