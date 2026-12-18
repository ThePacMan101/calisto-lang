-- Conway's Game of Life on a small wrapping board
local W = 12
local H = 10

local function new_board()
   local b = {}
   for y = 1, H do
      b[y] = {}
      for x = 1, W do
         b[y][x] = false
      end
   end
   return b
end

local function wrap(v, max)
   return (v - 1) % max + 1
end

local function neighbors(b, x, y)
   local n = 0
   for dy = -1, 1 do
      for dx = -1, 1 do
         if not (dx == 0 and dy == 0) and b[wrap(y + dy, H)][wrap(x + dx, W)] then
            n = n + 1
         end
      end
   end
   return n
end

local function step(b)
   local nb = new_board()
   for y = 1, H do
      for x = 1, W do
         local n = neighbors(b, x, y)
         nb[y][x] = n == 3 or (b[y][x] and n == 2)
      end
   end
   return nb
end

local function population(b)
   local count = 0
   for y = 1, H do
      for x = 1, W do
         if b[y][x] then count = count + 1 end
      end
   end
   return count
end

local function show(b, gen)
   print("generation " .. gen .. ", population " .. population(b))
   for y = 1, H do
      local row = {}
      for x = 1, W do
         if b[y][x] then row[x] = "#" else row[x] = "." end
      end
      print(table.concat(row))
   end
end

local board = new_board()
-- a glider
board[1][2] = true
board[2][3] = true
board[3][1] = true
board[3][2] = true
board[3][3] = true
-- a blinker
board[7][8] = true
board[7][9] = true
board[7][10] = true

show(board, 0)
for gen = 1, 4 do
   board = step(board)
end
show(board, 4)
for gen = 5, 40 do
   board = step(board)
end
show(board, 40)
