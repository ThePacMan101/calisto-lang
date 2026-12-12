local function newcounter()
    local c = 0
    return function()
        c = c + 1
        return c
    end
end

counter = newcounter()

for _=1,10 do
    print(counter())
end

