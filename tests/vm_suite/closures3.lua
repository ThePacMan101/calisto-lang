local function getfact_plus(s)
    local function fact(n)
        if n <= 1 then return 1 end
        return n*fact(n-1)
    end

    return function(n)
        return fact(n)+s
    end
end

local f = getfact_plus(5)
local g = getfact_plus(6)
for i=1,10 do
    print(i.."! + 5 = "..f(i))
    print(i.."! + 6 = "..g(i))
end

print(getfact_plus(5) ~= f)

print(getfact_plus(6) ~= g)

print(f ~= g)
