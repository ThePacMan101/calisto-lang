-- Basic user defined functions: definition, parameters and return values

-- Global function
function add(a, b)
  return a + b
end
if add(2, 3) ~= 5 then local _ = nil + 1 end
if add(-1, 1) ~= 0 then local _ = nil + 1 end
if add(1.5, 2.25) ~= 3.75 then local _ = nil + 1 end

-- Local function
local function mul(a, b)
  return a * b
end
if mul(6, 7) ~= 42 then local _ = nil + 1 end

-- No parameters
function answer()
  return 42
end
if answer() ~= 42 then local _ = nil + 1 end

-- Function expression assigned to a variable
local sub = function(a, b)
  return a - b
end
if sub(10, 4) ~= 6 then local _ = nil + 1 end

-- Falling off the end returns nil
function nothing(x)
  local y = x + 1
end
if nothing(1) ~= nil then local _ = nil + 1 end

-- A bare return returns nil
function bare(x)
  return
end
if bare(1) ~= nil then local _ = nil + 1 end

-- Returning values of every type
function get_string() return "hello" end
function get_true() return true end
function get_false() return false end
function get_table() return {10, 20, 30} end
if get_string() ~= "hello" then local _ = nil + 1 end
if get_true() ~= true then local _ = nil + 1 end
if get_false() ~= false then local _ = nil + 1 end
if #get_table() ~= 3 then local _ = nil + 1 end
if get_table()[2] ~= 20 then local _ = nil + 1 end
if get_table() == get_table() then local _ = nil + 1 end

-- Calls inside expressions
if add(1, 2) * mul(3, 4) ~= 36 then local _ = nil + 1 end
if add(add(1, 2), add(3, 4)) ~= 10 then local _ = nil + 1 end
if mul(add(1, 1), sub(5, 1)) ~= 8 then local _ = nil + 1 end
if "x=" .. add(1, 2) ~= "x=3" then local _ = nil + 1 end
if #get_string() ~= 5 then local _ = nil + 1 end
if -answer() ~= -42 then local _ = nil + 1 end
if get_false() or not get_true() then local _ = nil + 1 end
if add(1, 2) < answer() == false then local _ = nil + 1 end

-- Arguments can be any expression
local x = 4
if add(x * 2, x - 1) ~= 11 then local _ = nil + 1 end

-- Calls inside loops
local s = 0
for i = 1, 10 do
  s = add(s, i)
end
if s ~= 55 then local _ = nil + 1 end

local n = 0
while n < answer() do
  n = add(n, 7)
end
if n ~= 42 then local _ = nil + 1 end

-- Calls as statements discard the return value
add(1, 2)
answer()
nothing(5)

-- Functions are values: aliases call the same function
local plus = add
if plus(10, 20) ~= 30 then local _ = nil + 1 end
if plus ~= add then local _ = nil + 1 end
if add == mul then local _ = nil + 1 end
