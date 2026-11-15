-- Shadowing and block scopes
local x = 1
do
   local x = 2
   if x ~= 2 then local _ = nil + 1 end
   x = 3
   if x ~= 3 then local _ = nil + 1 end
end
if x ~= 1 then local _ = nil + 1 end

do
   local y = x + 10
   x = y
end
if x ~= 11 then local _ = nil + 1 end

-- A local declared after a block must not see the block's locals
local z = 100
if z ~= 100 then local _ = nil + 1 end
if x ~= 11 then local _ = nil + 1 end

-- Locals inside a loop body get a fresh value every iteration
local total = 0
local i = 0
while i < 3 do
   i = i + 1
   local doubled = i * 2
   total = total + doubled
end
if total ~= 12 then local _ = nil + 1 end
