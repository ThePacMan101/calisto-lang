local x = 10

for i=1,5 do
    local x = x + i
    print("i,x: ",i,x)
    y = math.cos(x)
    print("y: ",y)
end

print("x: "..x)
