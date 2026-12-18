-- Calling a function with a different number of arguments than parameters

-- Missing arguments are nil
function three(a, b, c)
  return c
end
if three(1, 2) ~= nil then local _ = nil + 1 end
if three() ~= nil then local _ = nil + 1 end

function default_to_ten(x)
  if x == nil then
    return 10
  end
  return x
end
if default_to_ten() ~= 10 then local _ = nil + 1 end
if default_to_ten(3) ~= 3 then local _ = nil + 1 end

-- Missing arguments followed by locals
function missing_then_local(a, b)
  local c = 100
  if b ~= nil then return -1 end
  return a + c
end
if missing_then_local(1) ~= 101 then local _ = nil + 1 end

-- Extra arguments are ignored
function one(a)
  return a
end
if one(1, 2, 3) ~= 1 then local _ = nil + 1 end

function none()
  return "none"
end
if none(1, 2) ~= "none" then local _ = nil + 1 end

-- Extra arguments followed by locals
function extra_then_local(a)
  local b = 5
  return a + b
end
if extra_then_local(1, 2, 3) ~= 6 then local _ = nil + 1 end

function extra_then_loop(n)
  local total = 0
  for i = 1, n do
    total = total + i
  end
  return total
end
if extra_then_loop(4, "junk", "junk") ~= 10 then local _ = nil + 1 end
