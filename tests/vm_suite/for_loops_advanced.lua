-- Numeric for loops: negative steps, locals in the body and break
local down = 0
for i = 10, 1, -1 do
   down = down + i
end
if down ~= 55 then local _ = nil + 1 end

local squares = 0
for i = 1, 4 do
   local sq = i * i
   squares = squares + sq
end
if squares ~= 30 then local _ = nil + 1 end

local last = 0
for i = 1, 100 do
   last = i
   if i == 5 then break end
end
if last ~= 5 then local _ = nil + 1 end

local after = 7
if after ~= 7 then local _ = nil + 1 end
