-- Bitwise operators
local x = 0xF0
local y = 0x3C
if x & y ~= 0x30 then local _ = nil + 1 end
if x | y ~= 0xFC then local _ = nil + 1 end
if x ~ y ~= 0xCC then local _ = nil + 1 end
if 1 << 10 ~= 1024 then local _ = nil + 1 end
if 1024 >> 3 ~= 128 then local _ = nil + 1 end
if 0xFF >> 4 << 4 ~= 0xF0 then local _ = nil + 1 end
if 5 & 3 | 8 ~= 9 then local _ = nil + 1 end
if 1 + 2 << 3 ~= 24 then local _ = nil + 1 end
if 2.0 | 1 ~= 3 then local _ = nil + 1 end

local bnot = ~0
if bnot ~= -1 then local _ = nil + 1 end
