-- Anonymous functions and higher-order functions
local function map(t, f)
   local result = {}
   for i = 1, #t do
      result[i] = f(t[i])
   end
   return result
end

local function filter(t, pred)
   local result = {}
   for i = 1, #t do
      if pred(t[i]) then
         result[#result + 1] = t[i]
      end
   end
   return result
end

local function reduce(t, f, acc)
   for i = 1, #t do
      acc = f(acc, t[i])
   end
   return acc
end

local function show(t)
   print("{" .. table.concat(t, ", ") .. "}")
end

local nums = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
show(map(nums, function(x) return x * x end))
show(filter(nums, function(x) return x % 2 == 0 end))
print(reduce(nums, function(a, b) return a + b end, 0))
print(reduce(nums, function(a, b) return a * b end, 1))

-- Composition and currying
local function compose(f, g)
   return function(x) return f(g(x)) end
end
local inc = function(x) return x + 1 end
local double = function(x) return x * 2 end
print(compose(inc, double)(5), compose(double, inc)(5))

local add = function(a)
   return function(b)
      return function(c)
         return a + b + c
      end
   end
end
print(add(1)(2)(3))

-- Immediately invoked function expression
print((function(n) return n * 10 end)(7))

-- Functions stored in tables
local ops = {
   add = function(a, b) return a + b end,
   sub = function(a, b) return a - b end,
   mul = function(a, b) return a * b end,
}
local names = {"add", "sub", "mul"}
for i = 1, #names do
   print(names[i], ops[names[i]](12, 4))
end

-- Applying a function n times
local function times(n, f, x)
   for i = 1, n do
      x = f(x)
   end
   return x
end
print(times(10, double, 1), times(5, inc, 0))
