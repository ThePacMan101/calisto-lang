-- Operator overloading with metatables, plus pcall/error
local Vec = {}
Vec.__index = Vec

function Vec.new(x, y)
   return setmetatable({x = x, y = y}, Vec)
end

Vec.__add = function(a, b) return Vec.new(a.x + b.x, a.y + b.y) end
Vec.__sub = function(a, b) return Vec.new(a.x - b.x, a.y - b.y) end
Vec.__mul = function(a, b)
   if type(a) == "number" then
      return Vec.new(a * b.x, a * b.y)
   elseif type(b) == "number" then
      return Vec.new(a.x * b, a.y * b)
   end
   return a.x * b.x + a.y * b.y
end
Vec.__unm = function(a) return Vec.new(-a.x, -a.y) end
Vec.__eq = function(a, b) return a.x == b.x and a.y == b.y end
Vec.__lt = function(a, b) return a:len2() < b:len2() end
Vec.__le = function(a, b) return a:len2() <= b:len2() end
Vec.__len = function(a) return 2 end
Vec.__tostring = function(a) return "(" .. a.x .. ", " .. a.y .. ")" end
Vec.__concat = function(a, b) return tostring(a) .. tostring(b) end
Vec.__call = function(self, k) return self[k] end

function Vec.len2(self)
   return self.x * self.x + self.y * self.y
end

local a = Vec.new(1, 2)
local b = Vec.new(3, 4)
print(tostring(a + b), tostring(a - b), tostring(-a))
print(a * b, tostring(a * 3), tostring(2 * b))
print(a == Vec.new(1, 2), a == b, a < b, b <= a, #a)
print(a .. b, a("x"), b("y"))

-- __index as a function and __newindex
local defaults = setmetatable({}, {__index = function(t, k) return k .. "?" end})
defaults.real = "value"
print(defaults.real, defaults.missing, rawget(defaults, "missing"))

local log = {}
local guarded = setmetatable({}, {__newindex = function(t, k, v)
   log[#log + 1] = k
   rawset(t, k, v * 2)
end})
guarded.a = 1
guarded.b = 21
guarded.a = 100
print(guarded.a, guarded.b, table.concat(log, ","))

-- Errors and pcall
local function safe_div(x, y)
   if y == 0 then
      error("division by zero", 0)
   end
   return x / y
end
print(pcall(safe_div, 10, 4))
print(pcall(safe_div, 1, 0))
local function fail_with_code() error({code = 42}) end
print(select(2, pcall(fail_with_code)).code)
local ok = pcall(function() error({code = 7}) end)
print(ok)
print(select(2, pcall(error, "plain message", 0)))
