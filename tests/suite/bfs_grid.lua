-- Breadth-first search for shortest paths in a grid maze
local maze = {
   "S.#.......",
   ".##.####.#",
   "....#....#",
   "#.#.#.##..",
   "..#...#..#",
   ".####.#.#.",
   "......#..E",
}

local rows = #maze
local cols = #maze[1]

local function cell(r, c)
   return maze[r]:sub(c, c)
end

local function find_char(ch)
   for r = 1, rows do
      for c = 1, cols do
         if cell(r, c) == ch then
            return {r = r, c = c}
         end
      end
   end
   return nil
end

local start = find_char("S")
local goal = find_char("E")
local dr = {1, -1, 0, 0}
local dc = {0, 0, 1, -1}

local function bfs()
   local dist = {}
   local parent = {}
   for r = 1, rows do
      dist[r] = {}
      parent[r] = {}
   end
   local queue = {start}
   local head = 1
   dist[start.r][start.c] = 0
   while head <= #queue do
      local cur = queue[head]
      head = head + 1
      for k = 1, 4 do
         local nr = cur.r + dr[k]
         local nc = cur.c + dc[k]
         if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols
            and cell(nr, nc) ~= "#" and dist[nr][nc] == nil then
            dist[nr][nc] = dist[cur.r][cur.c] + 1
            parent[nr][nc] = cur
            queue[#queue + 1] = {r = nr, c = nc}
         end
      end
   end
   return {dist = dist, parent = parent}
end

local result = bfs()
local dist = result.dist
print("start:", start.r, start.c, "goal:", goal.r, goal.c)
print("shortest path length:", dist[goal.r][goal.c])

-- Print the distance map
for r = 1, rows do
   local line = {}
   for c = 1, cols do
      if cell(r, c) == "#" then
         line[c] = " ##"
      elseif dist[r][c] == nil then
         line[c] = "  ?"
      else
         line[c] = string.format("%3d", dist[r][c])
      end
   end
   print(table.concat(line))
end

-- Walk the parent links back from the goal to rebuild the path
local path = {}
local cur = goal
while cur do
   table.insert(path, 1, "(" .. cur.r .. "," .. cur.c .. ")")
   cur = result.parent[cur.r][cur.c]
end
print(#path - 1, "steps:", table.concat(path, " "))
