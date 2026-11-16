
print(({f=math.sin,g=math.cos}).g(10))

print(math.pi)

print(math.huge)

print(math.maxinteger)

print(math.mininteger)

print("--------------------------")

for x=0,360,0.1 do
    local rad = math.rad(x)
    print("",x..": "..math.abs(math.cos(rad)))
end

