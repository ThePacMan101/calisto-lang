-- Table constructors and the length operator
if #{} ~= 0 then local _ = nil + 1 end
if #{10, 20, 30} ~= 3 then local _ = nil + 1 end
if #{x = 1, y = 2} ~= 0 then local _ = nil + 1 end
if #{[1] = "a", [2] = "b", [3] = "c"} ~= 3 then local _ = nil + 1 end
if #{"a", "b", x = 1, "c"} ~= 3 then local _ = nil + 1 end
if #{nil} ~= 0 then local _ = nil + 1 end

-- Tables compare by identity
local t = {1, 2}
local u = t
if t ~= u then local _ = nil + 1 end
if {} == {} then local _ = nil + 1 end
