-- Numeric for loops
local sum = 0
for i = 1, 10 do
   sum = sum + i
end
if sum ~= 55 then local _ = nil + 1 end

local evens = 0
for i = 0, 10, 2 do
   evens = evens + i
end
if evens ~= 30 then local _ = nil + 1 end

local never = 0
for i = 5, 1 do
   never = never + 1
end
if never ~= 0 then local _ = nil + 1 end

-- Nested loops
local cells = 0
for r = 1, 3 do
   for c = 1, 4 do
      cells = cells + r * c
   end
end
if cells ~= 60 then local _ = nil + 1 end

-- Locals after a loop still work
local after = 42
if after ~= 42 then local _ = nil + 1 end
