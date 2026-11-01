-- Conversions between number systems: roman numerals and arbitrary bases
local values = {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1}
local symbols = {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"}

local function to_roman(n)
   local out = ""
   for i = 1, #values do
      while n >= values[i] do
         out = out .. symbols[i]
         n = n - values[i]
      end
   end
   return out
end

local digit_value = {I = 1, V = 5, X = 10, L = 50, C = 100, D = 500, M = 1000}

local function from_roman(s)
   local total = 0
   for i = 1, #s do
      local v = digit_value[s:sub(i, i)]
      local next_v = digit_value[s:sub(i + 1, i + 1)]
      if next_v and next_v > v then
         total = total - v
      else
         total = total + v
      end
   end
   return total
end

local tests = {1, 4, 9, 14, 40, 90, 400, 1994, 2024, 3999}
for i = 1, #tests do
   local r = to_roman(tests[i])
   print(tests[i], r, from_roman(r))
end

-- Round trip for every number from 1 to 3999
local all_ok = true
for n = 1, 3999 do
   if from_roman(to_roman(n)) ~= n then
      all_ok = false
   end
end
print("round trip ok:", all_ok)

local digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

local function to_base(n, base)
   if n == 0 then return "0" end
   local negative = n < 0
   if negative then n = -n end
   local out = ""
   while n > 0 do
      local d = n % base
      out = digits:sub(d + 1, d + 1) .. out
      n = n // base
   end
   if negative then out = "-" .. out end
   return out
end

local function from_base(s, base)
   local n = 0
   for i = 1, #s do
      local c = s:sub(i, i)
      local d = 0
      for k = 1, #digits do
         if digits:sub(k, k) == c then d = k - 1 end
      end
      n = n * base + d
   end
   return n
end

local nums = {0, 7, 255, 1000, -42, 123456789}
local bases = {2, 8, 16, 36}
for i = 1, #nums do
   local parts = {}
   for j = 1, #bases do
      parts[j] = to_base(nums[i], bases[j])
   end
   print(nums[i], table.concat(parts, " "))
end
print(from_base("11111111", 2), from_base("FF", 16), from_base("ZZ", 36), tonumber("ZZ", 36))
