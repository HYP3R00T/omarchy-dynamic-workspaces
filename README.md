# Dynamic Workspaces

Dynamic Workspaces provides an Omarchy bar widget and a Hyprland Lua backend for per-monitor workspaces. The widget displays occupied workspaces and one empty workspace; the backend supports workspace navigation and layout cycling.

Install this repository using Omarchy's plugin command:

```sh
omarchy plugin add https://github.com/HYP3R00T/omarchy-dynamic-workspaces.git --yes
```

The installed plugin ID is `hyperoot.workspaces`. Installing it does not alter your Hyprland bindings or bar layout. To use the backend, load it from your Hyprland Lua bindings after Omarchy's defaults:

```lua
dofile(os.getenv("HOME") .. "/.config/omarchy/plugins/hyperoot.workspaces/backend.lua")
```

The plugin does not assign keyboard shortcuts. Configure your own bindings using `o.step_dynamic_workspace`, `o.focus_dynamic_workspace_index`, `o.move_dynamic_workspace_index`, and `o.cycle_workspace_layout`. Optionally add the widget with `omarchy bar put hyperoot.workspaces --section left`. Reload Hyprland and check `hyprctl configerrors` after editing bindings.

The plugin depends on Omarchy's Hyprland Lua configuration and bar widget API. Its workspace behavior was tested against Omarchy 4.6.0-1 and Hyprland 0.57.2; verify compatibility after updates. Installing the plugin runs its QML in the Omarchy shell. Review the source before installing it.

The repository is MIT licensed; `Workspaces.qml` includes attribution and license terms for the Omarchy widget it adapts.

## Development checks

Run `lua tests/backend.lua` and `lua tests/compaction.lua` from the repository root. The bar displays compact logical positions while underlying Hyprland workspace IDs stay stable.
