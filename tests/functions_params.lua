-- Parameters behave like locals of the function

-- Assigning to a parameter doesn't change the caller's variable
function bump(n)
  n = n + 1
  return n
end
local v = 10
if bump(v) ~= 11 then local _ = nil + 1 end
if v ~= 10 then local _ = nil + 1 end

-- Tables are passed by reference
function fill(t, n)
  for i = 1, n do
    t[i] = i * i
  end
end
local squares = {}
fill(squares, 5)
if #squares ~= 5 then local _ = nil + 1 end
if squares[4] ~= 16 then local _ = nil + 1 end

-- Rebinding a table parameter doesn't affect the caller
function replace(t)
  t = {1, 2, 3}
  return #t
end
local empty = {}
if replace(empty) ~= 3 then local _ = nil + 1 end
if #empty ~= 0 then local _ = nil + 1 end

-- Parameter order
function first(a, b, c) return a end
function second(a, b, c) return b end
function third(a, b, c) return c end
if first(1, 2, 3) ~= 1 then local _ = nil + 1 end
if second(1, 2, 3) ~= 2 then local _ = nil + 1 end
if third(1, 2, 3) ~= 3 then local _ = nil + 1 end

-- Many parameters
function sum8(a, b, c, d, e, f, g, h)
  return a + b + c + d + e + f + g + h
end
if sum8(1, 2, 3, 4, 5, 6, 7, 8) ~= 36 then local _ = nil + 1 end

-- Locals declared after the parameters
function hyp2(a, b)
  local aa = a * a
  local bb = b * b
  local total = aa + bb
  return total
end
if hyp2(3, 4) ~= 25 then local _ = nil + 1 end

-- Locals in nested blocks inside the function
function classify(n)
  local result = "zero"
  if n > 0 then
    local tmp = "positive"
    result = tmp
  elseif n < 0 then
    local tmp = "negative"
    result = tmp
  end
  return result
end
if classify(5) ~= "positive" then local _ = nil + 1 end
if classify(-5) ~= "negative" then local _ = nil + 1 end
if classify(0) ~= "zero" then local _ = nil + 1 end

-- Arguments are evaluated left to right
function record(log, value)
  log[#log + 1] = value
  return value
end
function join3(a, b, c)
  return a .. b .. c
end
local log = {}
if join3(record(log, "a"), record(log, "b"), record(log, "c")) ~= "abc" then local _ = nil + 1 end
if log[1] ~= "a" or log[2] ~= "b" or log[3] ~= "c" then local _ = nil + 1 end

-- A parameter with the same name as a global shadows it
g = "global"
function shadow(g)
  return g
end
if shadow("param") ~= "param" then local _ = nil + 1 end
if g ~= "global" then local _ = nil + 1 end

-- The same function called with different argument types
function identity(x) return x end
if identity(1) ~= 1 then local _ = nil + 1 end
if identity("s") ~= "s" then local _ = nil + 1 end
if identity(nil) ~= nil then local _ = nil + 1 end
if identity(false) ~= false then local _ = nil + 1 end
