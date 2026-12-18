-- Depth-first search on a directed graph: topological sort and cycle detection
local function new_graph(names)
   local g = {names = names, edges = {}, index = {}}
   for i = 1, #names do
      g.edges[i] = {}
      g.index[names[i]] = i
   end
   return g
end

local function add_edge(g, from, to)
   local list = g.edges[g.index[from]]
   list[#list + 1] = g.index[to]
end

-- state: nil = unvisited, 1 = in progress, 2 = done
local function topo_sort(g)
   local state = {}
   local order = {}
   local has_cycle = false
   local function visit(v)
      if state[v] == 2 then
         return
      end
      if state[v] == 1 then
         has_cycle = true
         return
      end
      state[v] = 1
      local adj = g.edges[v]
      for i = 1, #adj do
         visit(adj[i])
      end
      state[v] = 2
      table.insert(order, 1, g.names[v])
   end
   for v = 1, #g.names do
      visit(v)
   end
   if has_cycle then
      return nil
   end
   return order
end

local courses = new_graph({"intro", "algebra", "calculus", "data_structures",
   "algorithms", "compilers", "automata", "networks"})
add_edge(courses, "intro", "data_structures")
add_edge(courses, "algebra", "calculus")
add_edge(courses, "data_structures", "algorithms")
add_edge(courses, "calculus", "algorithms")
add_edge(courses, "algorithms", "compilers")
add_edge(courses, "automata", "compilers")
add_edge(courses, "intro", "networks")

local order = topo_sort(courses)
print(table.concat(order, " -> "))

local cyclic = new_graph({"a", "b", "c", "d"})
add_edge(cyclic, "a", "b")
add_edge(cyclic, "b", "c")
add_edge(cyclic, "c", "a")
add_edge(cyclic, "c", "d")
print("cyclic graph order:", topo_sort(cyclic))

-- Counting reachable nodes with an explicit stack
local function reachable(g, from)
   local seen = {}
   local stack = {g.index[from]}
   local count = 0
   while #stack > 0 do
      local v = table.remove(stack)
      if not seen[v] then
         seen[v] = true
         count = count + 1
         local adj = g.edges[v]
         for i = #adj, 1, -1 do
            stack[#stack + 1] = adj[i]
         end
      end
   end
   return count
end
for i = 1, #courses.names do
   local name = courses.names[i]
   print(string.format("%-16s reaches %d", name, reachable(courses, name)))
end
