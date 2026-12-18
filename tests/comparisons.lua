-- Relational operators on numbers and strings
if 1 < 2 ~= true then local _ = nil + 1 end
if 2 <= 2 ~= true then local _ = nil + 1 end
if 3 > 4 ~= false then local _ = nil + 1 end
if 4 >= 5 ~= false then local _ = nil + 1 end
if 5 == 5 ~= true then local _ = nil + 1 end
if 5 ~= 6 ~= true then local _ = nil + 1 end
if 1 < 1.5 ~= true then local _ = nil + 1 end
if 2.5 >= 2 ~= true then local _ = nil + 1 end
if "a" < "b" ~= true then local _ = nil + 1 end
if "abc" < "abd" ~= true then local _ = nil + 1 end
if "Z" < "a" ~= true then local _ = nil + 1 end
if "abc" == "abc" ~= true then local _ = nil + 1 end
if "1" == 1 ~= false then local _ = nil + 1 end
if nil == false ~= false then local _ = nil + 1 end
if nil == nil ~= true then local _ = nil + 1 end
