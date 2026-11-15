-- Unary operators applied to locals
local x = 5
local neg = -x
if neg ~= -5 then local _ = nil + 1 end

local t = true
local nt = not t
if nt ~= false then local _ = nil + 1 end

local s = "hello"
local len = #s
if len ~= 5 then local _ = nil + 1 end

local b = 0
local nb = ~b
if nb ~= -1 then local _ = nil + 1 end
