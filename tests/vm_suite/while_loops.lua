-- while loops and break
local i = 0
local sum = 0
while i < 10 do
   i = i + 1
   sum = sum + i
end
if i ~= 10 then local _ = nil + 1 end
if sum ~= 55 then local _ = nil + 1 end

-- A loop whose condition is false from the start
local ran = false
while false do
   ran = true
end
if ran ~= false then local _ = nil + 1 end

-- Collatz steps for 27
local n = 27
local steps = 0
while n ~= 1 do
   if n % 2 == 0 then
      n = n // 2
   else
      n = 3 * n + 1
   end
   steps = steps + 1
end
if steps ~= 111 then local _ = nil + 1 end

-- break
local k = 0
while true do
   k = k + 1
   if k == 7 then break end
end
if k ~= 7 then local _ = nil + 1 end

-- Nested loops
local a = 0
local count = 0
while a < 4 do
   local b = 0
   while b < 3 do
      count = count + 1
      b = b + 1
   end
   a = a + 1
end
if count ~= 12 then local _ = nil + 1 end
