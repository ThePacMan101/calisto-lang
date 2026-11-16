x = 1
print(x)
_G.x = 2
print(x)
do
    local y = x + 10
    print(x,y)
end
print(x,y)
