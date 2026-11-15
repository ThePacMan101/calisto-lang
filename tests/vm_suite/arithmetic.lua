-- Integer and float arithmetic, precedence and associativity
local a = 1 + 2 * 3
if a ~= 7 then local _ = nil + 1 end

local b = (1 + 2) * 3
if b ~= 9 then local _ = nil + 1 end

local c = 10 - 4 - 3
if c ~= 3 then local _ = nil + 1 end

local d = 2 ^ 3 ^ 2
if d ~= 512.0 then local _ = nil + 1 end

local e = 7 / 2
if e ~= 3.5 then local _ = nil + 1 end

local f = 7 // 2
if f ~= 3 then local _ = nil + 1 end

local g = 7.5 // 2
if g ~= 3.0 then local _ = nil + 1 end

local h = 7 % 3
if h ~= 1 then local _ = nil + 1 end

local i = 7.5 % 2
if i ~= 1.5 then local _ = nil + 1 end

local j = 1.5 + 2
if j ~= 3.5 then local _ = nil + 1 end

local k = 2 * 0.25
if k ~= 0.5 then local _ = nil + 1 end

local l = 3 == 3.0
if l ~= true then local _ = nil + 1 end

local m = 100 // 7 * 7 + 100 % 7
if m ~= 100 then local _ = nil + 1 end

local n = 0x10 + 0xff
if n ~= 271 then local _ = nil + 1 end

local o = 1e3 + 1.5e2
if o ~= 1150.0 then local _ = nil + 1 end

-- Using locals as operands
local x = 17
local y = 5
if x + y ~= 22 then local _ = nil + 1 end
if x - y ~= 12 then local _ = nil + 1 end
if x * y ~= 85 then local _ = nil + 1 end
if x / y ~= 3.4 then local _ = nil + 1 end
if x // y ~= 3 then local _ = nil + 1 end
if x % y ~= 2 then local _ = nil + 1 end
