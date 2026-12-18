-- Functions stored in tables, dotted function names and method calls

function add(a, b) return a + b end
function sub(a, b) return a - b end
function mul(a, b) return a * b end

-- A table of functions
local ops = {add = add, sub = sub, mul = mul}
if ops.add(2, 3) ~= 5 then local _ = nil + 1 end
if ops["sub"](10, 4) ~= 6 then local _ = nil + 1 end
if ops.mul(3, 3) ~= 9 then local _ = nil + 1 end

-- Dispatch by name
function calc(table_of_ops, op, a, b)
  return table_of_ops[op](a, b)
end
if calc(ops, "add", 1, 1) ~= 2 then local _ = nil + 1 end
if calc(ops, "mul", 4, 5) ~= 20 then local _ = nil + 1 end

-- Functions in an array
local list = {add, sub, mul}
local results = 0
for i = 1, #list do
  results = results + list[i](6, 2)
end
if results ~= 24 then local _ = nil + 1 end

-- Function expressions in a table constructor
local shapes = {
  square = function(s) return s * s end,
  rect = function(w, h) return w * h end,
}
if shapes.square(4) ~= 16 then local _ = nil + 1 end
if shapes.rect(2, 7) ~= 14 then local _ = nil + 1 end

-- Dotted function names
mathx = {}
function mathx.double(x)
  return x * 2
end
mathx.inner = {}
function mathx.inner.triple(x)
  return x * 3
end
if mathx.double(21) ~= 42 then local _ = nil + 1 end
if mathx.inner.triple(5) ~= 15 then local _ = nil + 1 end

-- Methods with an explicit self, called with ':'
Counter = {}
function Counter.new(start)
  return {count = start, inc = Counter.inc, get = Counter.get}
end
function Counter.inc(self, by)
  self.count = self.count + by
end
function Counter.get(self)
  return self.count
end
local c = Counter.new(10)
c:inc(5)
c:inc(1)
if c:get() ~= 16 then local _ = nil + 1 end
if c.get(c) ~= 16 then local _ = nil + 1 end

-- Two objects don't share state
local d = Counter.new(0)
d:inc(3)
if d:get() ~= 3 then local _ = nil + 1 end
if c:get() ~= 16 then local _ = nil + 1 end

-- Functions that build and return tables
function range(a, b)
  local t = {}
  for i = a, b do
    t[#t + 1] = i
  end
  return t
end
local r = range(3, 7)
if #r ~= 5 then local _ = nil + 1 end
if r[1] ~= 3 or r[5] ~= 7 then local _ = nil + 1 end
if #range(5, 1) ~= 0 then local _ = nil + 1 end

function make_point(x, y)
  return {x = x, y = y}
end
function dist2(p, q)
  local dx = p.x - q.x
  local dy = p.y - q.y
  return dx * dx + dy * dy
end
if dist2(make_point(0, 0), make_point(3, 4)) ~= 25 then local _ = nil + 1 end
if make_point(1, 2).y ~= 2 then local _ = nil + 1 end
