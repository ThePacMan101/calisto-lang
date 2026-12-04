-- return from inside if, loops and blocks

function sign(n)
  if n > 0 then
    return 1
  elseif n < 0 then
    return -1
  else
    return 0
  end
end
if sign(10) ~= 1 then local _ = nil + 1 end
if sign(-3) ~= -1 then local _ = nil + 1 end
if sign(0) ~= 0 then local _ = nil + 1 end

-- return from inside a numeric for loop
function index_of(t, value)
  for i = 1, #t do
    if t[i] == value then
      return i
    end
  end
  return nil
end
local t = {5, 8, 13, 21}
if index_of(t, 13) ~= 3 then local _ = nil + 1 end
if index_of(t, 5) ~= 1 then local _ = nil + 1 end
if index_of(t, 99) ~= nil then local _ = nil + 1 end

-- return from inside a while loop
function first_power_above(base, limit)
  local p = 1
  while true do
    if p > limit then
      return p
    end
    p = p * base
  end
end
if first_power_above(2, 100) ~= 128 then local _ = nil + 1 end
if first_power_above(10, 5) ~= 10 then local _ = nil + 1 end

-- return from nested loops
function find_pair(t, target)
  for i = 1, #t do
    for j = i + 1, #t do
      if t[i] + t[j] == target then
        return i * 10 + j
      end
    end
  end
  return -1
end
if find_pair({2, 4, 6, 9}, 10) ~= 23 then local _ = nil + 1 end
if find_pair({1, 2}, 100) ~= -1 then local _ = nil + 1 end

-- return from a loop with locals declared inside it
function first_square_over(n)
  for i = 1, n do
    local sq = i * i
    local doubled = sq * 2
    if sq > n then
      return sq
    end
  end
  return 0
end
if first_square_over(50) ~= 64 then local _ = nil + 1 end

-- return from inside a do block
function in_do(x)
  do
    local y = x * 2
    return y
  end
end
if in_do(21) ~= 42 then local _ = nil + 1 end

-- Code after a taken return never runs
function guard(t)
  if #t == 0 then
    return "empty"
  end
  t[#t + 1] = "touched"
  return "ok"
end
local e = {}
if guard(e) ~= "empty" then local _ = nil + 1 end
if #e ~= 0 then local _ = nil + 1 end

-- break inside a function only leaves the loop
function count_until(limit)
  local n = 0
  while true do
    n = n + 1
    if n >= limit then
      break
    end
  end
  return n
end
if count_until(7) ~= 7 then local _ = nil + 1 end

-- A caller's loop keeps working when the callee returns from inside its own loop
local hits = 0
for i = 1, 4 do
  if index_of(t, t[i]) == i then
    hits = hits + 1
  end
end
if hits ~= 4 then local _ = nil + 1 end
