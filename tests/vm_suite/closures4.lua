local x = 10
local function foo(y)
    local function bar(z)
        local function baz(w)
            return w+y+x+z
        end
        return baz
    end
    return bar
end

print(foo(11)(12)(13))
