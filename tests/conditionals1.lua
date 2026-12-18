-- if/elseif/else chains and short-circuit logic
local function classify(n)
   if n < 0 then
      return "negative"
   elseif n == 0 then
      return "zero"
   elseif n < 10 then
      return "small"
   elseif n < 100 then
      return "medium"
   else
      return "large"
   end
end

local samples = {-5, 0, 7, 42, 1000}
for i = 1, #samples do
   print(samples[i], classify(samples[i]))
end

local function fizzbuzz(n)
   if n % 15 == 0 then
      return "FizzBuzz"
   elseif n % 3 == 0 then
      return "Fizz"
   elseif n % 5 == 0 then
      return "Buzz"
   end
   return tostring(n)
end
local out = {}
for i = 1, 20 do
   out[i] = fizzbuzz(i)
end
print(table.concat(out, " "))

-- and / or return values
print(nil or "default", false or nil, 0 or "zero is truthy")
print(1 and 2, nil and 2, false and error("not evaluated"))
print(1 == 1 and "yes" or "no", 1 == 2 and "yes" or "no")

-- Short-circuit avoids side effects
local calls = 0
local function touch(v)
   calls = calls + 1
   return v
end
local r = touch(false) and touch(true)
r = touch(true) or touch(false)
r = touch(nil) or touch("x") and touch("y")
print(r, calls)

-- Nested ifs and leap years
local function is_leap(y)
   if y % 4 == 0 then
      if y % 100 == 0 then
         if y % 400 == 0 then
            return true
         end
         return false
      end
      return true
   end
   return false
end
local years = {1900, 2000, 2023, 2024, 2100}
for i = 1, #years do
   io.write(years[i], ":", tostring(is_leap(years[i])), " ")
end
print()

-- if without else, single-statement bodies
local x = 5
if x > 3 then x = x * 2 end
if x > 100 then x = 0 end
print(x)

-- Truthiness of various values
local values = {0, "", false}
for i = 1, 3 do
   if values[i] then
      io.write("truthy ")
   else
      io.write("falsy ")
   end
end
print()
