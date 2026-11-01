-- Closures as iterators, state machines and private state
local function chars(s)
   local i = 0
   return function()
      i = i + 1
      if i > #s then return nil end
      return s:sub(i, i)
   end
end

local function filter_iter(iter, pred)
   return function()
      local v = iter()
      while v ~= nil and not pred(v) do
         v = iter()
      end
      return v
   end
end

local vowels = filter_iter(chars("closures are neat"), function(c)
   return c == "a" or c == "e" or c == "i" or c == "o" or c == "u"
end)
local v = vowels()
while v do
   io.write(v)
   v = vowels()
end
print()

-- A traffic light state machine with transitions stored in closures
local function make_light()
   local state = "red"
   local ticks = 0
   local transitions = {
      red = function() state = "green" end,
      green = function() state = "yellow" end,
      yellow = function() state = "red" end,
   }
   return {
      tick = function()
         ticks = ticks + 1
         transitions[state]()
         return state
      end,
      ticks = function() return ticks end,
   }
end
local light = make_light()
for i = 1, 7 do
   io.write(light.tick(), " ")
end
print(light.ticks())

-- Fibonacci generator that keeps its two previous values
local function fib_gen()
   local a = 0
   local b = 1
   return function()
      local r = a
      local nb = a + b
      a = b
      b = nb
      return r
   end
end
local fib = fib_gen()
local out = {}
for i = 1, 15 do out[i] = fib() end
print(table.concat(out, " "))

-- Closures created in a loop capture distinct variables
local adders = {}
for i = 1, 4 do
   adders[i] = function(x) return x + i * 100 end
end
print(adders[1](1), adders[2](2), adders[3](3), adders[4](4))

-- Closure counting how many times any of several functions was called
local function instrument(f, counter)
   return function(x)
      counter.n = counter.n + 1
      return f(x)
   end
end
local counter = {n = 0}
local sq = instrument(function(x) return x * x end, counter)
local neg = instrument(function(x) return -x end, counter)
print(sq(3), neg(sq(4)), sq(neg(5)), counter.n)
