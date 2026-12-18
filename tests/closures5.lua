-- Closures capturing and sharing upvalues
local function make_counter()
   local count = 0
   return function()
      count = count + 1
      return count
   end
end

local c1 = make_counter()
local c2 = make_counter()
print(c1(), c1(), c1(), c2(), c1(), c2())

-- Two closures sharing the same upvalue
local function make_account(balance)
   local acc = {}
   acc.deposit = function(v)
      balance = balance + v
      return balance
   end
   acc.withdraw = function(v)
      if v > balance then
         return "insufficient funds"
      end
      balance = balance - v
      return balance
   end
   acc.get = function() return balance end
   return acc
end

local a = make_account(100)
print(a.deposit(50), a.withdraw(30), a.withdraw(500), a.get())

-- Each loop iteration gets a fresh local
local fns = {}
for i = 1, 5 do
   local j = i * 10
   fns[i] = function() return i + j end
end
for i = 1, #fns do
   io.write(fns[i](), " ")
end
print()

-- Memoization through a closure
local function memoize(f)
   local cache = {}
   return function(n)
      if cache[n] == nil then
         cache[n] = f(n)
      end
      return cache[n]
   end
end

local calls = 0
local slow_square = function(n)
   calls = calls + 1
   return n * n
end
local fast_square = memoize(slow_square)
print(fast_square(4), fast_square(4), fast_square(5), fast_square(4), calls)

-- Generator-like closure
local function range(from, to)
   local cur = from - 1
   return function()
      if cur >= to then
         return nil
      end
      cur = cur + 1
      return cur
   end
end
local nxt = range(3, 7)
local v = nxt()
while v do
   io.write(v, ",")
   v = nxt()
end
print()
