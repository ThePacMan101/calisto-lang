-- Floor division and modulo round towards -infinity in Lua
local a = -7 // 2
if a ~= -4 then local _ = nil + 1 end

local b = -7 % 3
if b ~= 2 then local _ = nil + 1 end

local c = 7 % -3
if c ~= -2 then local _ = nil + 1 end

local d = -7.5 // 2
if d ~= -4.0 then local _ = nil + 1 end

local e = -2 ^ 2
if e ~= -4.0 then local _ = nil + 1 end

local f = 3 - 10
if f ~= -7 then local _ = nil + 1 end
