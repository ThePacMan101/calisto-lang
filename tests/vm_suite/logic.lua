-- and / or return one of their operands and short-circuit
local a = 1 and 2
if a ~= 2 then local _ = nil + 1 end

local b = nil and 2
if b ~= nil then local _ = nil + 1 end

local c = false or "x"
if c ~= "x" then local _ = nil + 1 end

local d = 0 or 5
if d ~= 0 then local _ = nil + 1 end

local e = nil or false
if e ~= false then local _ = nil + 1 end

local f = 1 and nil or 3
if f ~= 3 then local _ = nil + 1 end

-- The right side must not run (it would crash)
local g = false and nil + 1
if g ~= false then local _ = nil + 1 end

local h = true or nil + 1
if h ~= true then local _ = nil + 1 end

-- Truthiness
local i = not nil
if i ~= true then local _ = nil + 1 end

local j = not 0
if j ~= false then local _ = nil + 1 end

local k = not not "x"
if k ~= true then local _ = nil + 1 end
