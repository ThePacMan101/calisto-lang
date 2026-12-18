-- Scoping rules that don't involve closures

-- Locals inside a function don't leak out
function make_local()
  local hidden = 123
  return hidden
end
if make_local() ~= 123 then local _ = nil + 1 end
if hidden ~= nil then local _ = nil + 1 end

-- A function body reads globals at call time, not definition time
function read_later()
  return defined_later
end
if read_later() ~= nil then local _ = nil + 1 end
defined_later = "now"
if read_later() ~= "now" then local _ = nil + 1 end

-- Functions can write globals
function set_global(v)
  written_global = v
end
set_global(7)
if written_global ~= 7 then local _ = nil + 1 end

-- A function's locals don't clash with caller locals of the same name
function same_names(x)
  local y = x * 10
  return y
end
local x = 1
local y = 2
if same_names(5) ~= 50 then local _ = nil + 1 end
if x ~= 1 or y ~= 2 then local _ = nil + 1 end

-- Calling a function from inside a for loop doesn't disturb the loop
function loop_inside(n)
  local s = 0
  for i = 1, n do
    s = s + i
  end
  return s
end
local total = 0
for i = 1, 5 do
  total = total + loop_inside(i)
end
if total ~= 35 then local _ = nil + 1 end

-- Calling a function in the middle of a call's argument list
function add3(a, b, c) return a + b + c end
if add3(1, loop_inside(3), 10) ~= 17 then local _ = nil + 1 end

-- Redefining a global function
function version() return 1 end
if version() ~= 1 then local _ = nil + 1 end
function version() return 2 end
if version() ~= 2 then local _ = nil + 1 end

-- A local function shadows a global one with the same name
function greet() return "global" end
do
  local function greet() return "local" end
  if greet() ~= "local" then local _ = nil + 1 end
end
if greet() ~= "global" then local _ = nil + 1 end

-- A function defined inside another one, used only by it
function sum_of_squares(n)
  local function sq(v)
    return v * v
  end
  local s = 0
  for i = 1, n do
    s = s + sq(i)
  end
  return s
end
if sum_of_squares(3) ~= 14 then local _ = nil + 1 end
if sq ~= nil then local _ = nil + 1 end

-- Each call gets fresh locals
function counter_fresh()
  local c = 0
  c = c + 1
  return c
end
counter_fresh()
counter_fresh()
if counter_fresh() ~= 1 then local _ = nil + 1 end
