-- Shadowing and block scopes

x = 100
local x = 10
local x = x + 5
print(x)

do
    local x = 50
    local y = 20
    print(x, y)
    do
        local x = 99
        print(x, y)
    end
    print(x, y)
end

local z = 77
print(x, z)

local x = 1
do
   local x = 2
   if not (x == 2) then local _ = nil + 1 end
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
