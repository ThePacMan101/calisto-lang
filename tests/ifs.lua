-- if / elseif / else
local x = 10
local r = 0
if x > 5 then r = 1 else r = 2 end
if r ~= 1 then local _ = nil + 1 end

if x < 5 then r = 1 else r = 2 end
if r ~= 2 then local _ = nil + 1 end

if x < 5 then
   r = 1
elseif x < 20 then
   r = 2
else
   r = 3
end
if r ~= 2 then local _ = nil + 1 end

if x < 5 then
   r = 1
elseif x < 8 then
   r = 2
else
   r = 3
end
if r ~= 3 then local _ = nil + 1 end

-- Nested ifs and conditions using and / or
if x > 0 then
   if x % 2 == 0 and x > 9 then
      r = 4
   else
      r = 5
   end
end
if r ~= 4 then local _ = nil + 1 end

if nil or false then r = 6 end
if r ~= 4 then local _ = nil + 1 end
