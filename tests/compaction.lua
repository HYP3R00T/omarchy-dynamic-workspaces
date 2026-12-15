-- Run with: lua tests/compaction.lua
local test_dir = os.tmpname()
os.remove(test_dir)
assert(os.execute("mkdir -p " .. test_dir .. "/hypr/test"))
local getenv = os.getenv
os.getenv = function(name)
  if name == "XDG_RUNTIME_DIR" then return test_dir end
  if name == "HYPRLAND_INSTANCE_SIGNATURE" then return "test" end
  return getenv(name)
end
local one = { name = "one", focused = true }
local two = { name = "two", focused = false }
local workspaces = {}
local focused, moved
local function workspace(id, monitor, windows)
  return { id = id, name = tostring(id), monitor = monitor, windows = windows }
end
local function keys(monitor)
  local keys = {}
  for key in o.dynamic_workspace_model(monitor.name):gmatch('"key":"([^"]+)"') do
    keys[#keys + 1] = key
  end
  return table.concat(keys, ",")
end
o = { workspaces = {
  slots = 10,
  workspace_id = function(monitor) return monitor == one and 1 or 11 end,
  focus = function(slot) return function() focused = slot end end,
  move_window = function(slot, follow) return function() moved = { slot, follow } end end,
}, bind_expressions = {} }
hl = {
  get_monitor = function(name) return name == "one" and one or two end,
  get_active_monitor = function() return one end,
  get_workspaces = function() return workspaces end,
  get_active_window = function() return { address = "1", workspace = one.active_workspace } end,
  dsp = { focus = function(x) return x end, window = { move = function(x) return x end } },
  dispatch = function() end,
}
dofile("backend.lua")
local a, b, c = workspace(1, one, 1), workspace(2, one, 1), workspace(3, one, 1)
local d = workspace(11, two, 1)
one.active_workspace, two.active_workspace = b, d
workspaces = { a, b, c, d }
assert(keys(one) == "1,2,3,4")
assert(keys(two) == "11,12")
-- Closing the first workspace compacts the visible indices without changing IDs.
workspaces = { b, c, d }
assert(keys(one) == "2,3,1")
o.focus_dynamic_workspace_index(1)(); assert(focused == 2)
o.focus_dynamic_workspace_index(3)(); assert(focused == 1)
focused = nil; o.focus_dynamic_workspace_index(4)(); assert(focused == nil)
o.move_dynamic_workspace_index(3, false)(); assert(moved[1] == 1 and moved[2] == false)
moved = nil; o.move_dynamic_workspace_index(4, false)(); assert(moved == nil)
-- Occupying the reused physical ID appends it rather than moving it to the front.
a.windows = 1
workspaces = { a, b, c, d }
assert(keys(one) == "2,3,1,4")
-- A reload must not change that logical order.
dofile("backend.lua")
assert(keys(one) == "2,3,1,4")
-- An active empty workspace is the sole trailing empty entry.
one.active_workspace = workspace(8, one, 0)
workspaces = { a, b, c, d, one.active_workspace }
assert(keys(one) == "2,3,1,8")
-- A slot currently used on another monitor must never be allocated as empty.
one.active_workspace = b
workspaces = { b, c, d, workspace(1, two, 1) }
assert(keys(one) == "2,3,4")
assert(keys(one) == "2,3,4")
-- All ten physical slots occupied: the immediate empty slot uses a name.
workspaces = {}
for id = 1, 10 do workspaces[#workspaces + 1] = workspace(id, one, 1) end
one.active_workspace = workspaces[1]
assert(keys(one):match(",name:omarchy%-dynamic%-0%-11$"))
focused = nil; o.focus_dynamic_workspace_index(12)(); assert(focused == nil)
os.getenv = getenv
os.remove(test_dir .. "/hypr/test/hypershell-workspace-order")
os.remove(test_dir .. "/hypr/test")
os.remove(test_dir .. "/hypr")
os.remove(test_dir)
print("Dynamic workspace ordering and shortcut checks passed")
