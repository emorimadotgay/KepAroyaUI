# KepAroyaUI

A hand-built Roblox interface library for executor clients and Studio. It gives you a complete, animated menu with tabs, sections, controls, flags, notifications, search, a launcher, and a working config panel, while leaving all game logic to you.

The project is intentionally generic. It does not contain aimbot logic, ESP logic, movement exploits, or game-specific endpoints. Every control writes to a named flag or callback that you connect to your own systems.

> The Lua source files in this folder ship without comments by design. This README is the single reference for the library, the starter interface, and the bundled build.

---

## Table of Contents

1. [What This Is](#1-what-this-is)
2. [File Map](#2-file-map)
3. [Quick Start](#3-quick-start)
4. [Creating a Window](#4-creating-a-window)
5. [Window API](#5-window-api)
6. [Tabs](#6-tabs)
7. [Sections](#7-sections)
8. [Controls](#8-controls)
9. [Flags and Runtime State](#9-flags-and-runtime-state)
10. [Config System](#10-config-system)
11. [Notifications](#11-notifications)
12. [Search](#12-search)
13. [Window Chrome and Interactions](#13-window-chrome-and-interactions)
14. [Theme, Fonts, and Visual System](#14-theme-fonts-and-visual-system)
15. [Included UIMainTab](#15-included-uimaintab)
16. [Executor Compatibility](#16-executor-compatibility)
17. [Lifecycle and Cleanup](#17-lifecycle-and-cleanup)
18. [Performance](#18-performance)
19. [Recipes](#19-recipes)
20. [Troubleshooting](#20-troubleshooting)
21. [FAQ](#21-faq)
22. [Design Notes and License](#22-design-notes-and-license)
23. [API Cheat Sheet](#23-api-cheat-sheet)

---

## 1. What This Is

KepAroyaUI is a client-side Roblox GUI library. It is written for two environments:

- **Executor clients** using the generated single-file build, `KepAroya.lua`, loaded with `loadstring` and `game:HttpGet`.
- **Roblox Studio** using the modular files, `KepAroyaUI.lua` and `UIMainTab.lua`, as ModuleScripts.

The included interface is a complete multi-game shell:

- Six starter tabs: Combat, Visuals, Movement, Utility, Configs, Scripts.
- Nineteen starter sections.
- Fifty named flags.
- Toggles, sliders, dropdowns, multi-dropdowns, textboxes, keybinds, buttons, color pickers, labels, paragraphs, and dividers.
- Live search inside the current tab.
- A top-center launcher when the window is minimized.
- A notification stack with success, warning, error, and info styles.
- A config panel that saves every flag to JSON when the executor exposes file APIs, with an in-memory fallback when it does not.
- A consistent accent system, custom rounded font, scale-aware layout, and touch support.

### What It Is Not

KepAroyaUI is a UI layer, not a game cheat package.

- It does not implement combat, ESP, movement, or automation behavior.
- It does not bypass anti-cheat systems or validate whether a game allows client modifications.
- It does not provide a server-side component.
- It does not auto-save settings. Saving is manual through the Configs tab or your own code.
- It does not include a license file. Add a license before redistributing it.

The starter tab content is a demonstration. Flags and callbacks are wired; the actual gameplay systems are yours.

### Highlights

| Area | Details |
| --- | --- |
| Window | 780 × 540 window, 800 × 560 root, rounded corners, stroke-based depth, no outer shadow |
| Layout | Sidebar with user card and FPS footer, two-column content area, scrollable tab pages |
| Controls | Toggle, slider, dropdown, multi-dropdown, textbox, keybind, button, color picker, label, paragraph, divider |
| State | Named flags with `GetFlag`, `SetFlag`, `GetFlags`, and `LoadFlags` |
| Config | JSON files in `KepAroya/configs`, memory fallback, accent/notification/scale/menu-key re-application |
| Search | Case-insensitive filter for the current tab, section-aware visibility, empty state |
| Notifications | Top-right stack, four visible cards, progress bars, manual dismiss, optional custom color |
| Launcher | Separate ScreenGui, top-center pill, logo, title, FPS, click to restore |
| Input | Mouse, touch, keyboard menu key, draggable header/sidebar, reset position |
| Fonts | M PLUS Rounded 1c through `Font.fromId`, with fallbacks |
| Code style | No comments in shipped Lua sources; no external icon packs; icons are drawn from Frames |

---

## 2. File Map

```text
KepAroyaUI/
├── KepAroya.lua          Generated single-file executor build
├── KepAroyaUI.lua        Core library (ModuleScript)
├── UIMainTab.lua         Starter interface and demo wiring (ModuleScript)
├── Example.client.lua    Studio LocalScript example
└── README.md             This document
```

| File | Role | Edit It? |
| --- | --- | --- |
| `KepAroyaUI.lua` | Core library. Returns the `Library` table. Contains the window, tabs, sections, controls, flags, notifications, launcher, and theme. | Yes |
| `UIMainTab.lua` | Starter UI. Returns a table with `Build(options)`. Creates the six tabs and the demo flags. | Yes |
| `KepAroya.lua` | Generated bundle. Contains the library plus `UIMainTab` and builds the window immediately. | No, regenerate it |
| `Example.client.lua` | Small Studio example that requires `UIMainTab` from ReplicatedStorage. | Yes, for your project |
| `README.md` | Documentation. | Yes |

### Generated Build Warning

`KepAroya.lua` is assembled from `KepAroyaUI.lua` and `UIMainTab.lua`. If you edit either source file, rebuild the bundle. Do not patch the bundle directly unless you also mirror the change in the source files.

### Runtime GUI Tree

The library creates two ScreenGuis under the chosen parent:

```text
KepAroyaUI                 Main ScreenGui
└── Root                   Scale-aware root
    ├── Window             Rounded main body
    │   ├── Sidebar        Logo, title, tab list, footer card
    │   └── Content        Header, search, tab pages
    └── NotificationList   Top-right toast stack

KepAroyaUILauncher         Separate ScreenGui
└── Launcher               Top-center pill shown while minimized
```

The launcher has its own ScreenGui so it can sit at the top of the viewport with `IgnoreGuiInset` enabled, independent of the main window.

---

## 3. Quick Start

### 3.1 Executor: Single File

Host `KepAroya.lua` at a raw URL and load it:

```lua
local url = "https://raw.githubusercontent.com/emorimadotgay/KepAroyaUI/refs/heads/main/KepAroya.lua?v="
    .. tostring(os.time())

loadstring(game:HttpGet(url))()
```

The bundle:

1. Resolves `getgenv().KepAroyaOptions` when present.
2. Destroys the previous `KepAroyaWindow` if it exists.
3. Removes leftover `KepAroyaUI` and `KepAroyaUILauncher` ScreenGuis from the default executor GUI parent (`gethui()` or `PlayerGui`).
4. Builds the library and the six-tab interface.
5. Exposes the new window as `getgenv().KepAroyaWindow` and `getgenv().KepAroyaUI`.
6. Returns the window object.

The cache buster in the URL is important. Without it, a CDN or executor cache may serve an older build.

### 3.2 Bundle Options

Set options before loading the bundle:

```lua
getgenv().KepAroyaOptions = {
    Logo = "rbxassetid://12188570269",
    ToggleKey = Enum.KeyCode.RightShift,
    User = {
        Name = "YourName",
        Sub = "Loaded",
    },
    Accent = Color3.fromRGB(62, 156, 255),
    Notifications = true,
    DisplayOrder = 999,
}
```

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Logo` | `string` | Demo graffiti logo URL | `rbxassetid://`, `rbxthumb://`, or an HTTP URL. Remote URLs need executor file APIs. |
| `ToggleKey` | `Enum.KeyCode` | `RightShift` | Keyboard key that hides and restores the window. |
| `User.Name` | `string` | Local display name | Name shown in the footer card. |
| `User.Sub` | `string` | `Ready` | Status line under the name. |
| `Accent` | `Color3` | `Color3.fromRGB(62, 156, 255)` | Initial accent color. |
| `Notifications` | `boolean` | `true` | Enables the toast stack. `false` disables it. |
| `DisplayOrder` | `number` | `999` | Main ScreenGui order. Launcher uses the value + 1. |
| `Parent` | `Instance` | `gethui()` then `PlayerGui` | Container for the ScreenGuis. |

`UIMainTab.Build` hardcodes the window title **KepAroya** and subtitle **Beta Script**. The options above do not override those strings. To rebrand, edit the `Library.new` call in `UIMainTab.lua` or build your own interface with the library directly.

### 3.3 Studio: Modular Files

1. Create a folder in `ReplicatedStorage` named `KepAroyaUI`.
2. Put `KepAroyaUI.lua` inside it as a **ModuleScript** named `KepAroyaUI`.
3. Put `UIMainTab.lua` inside the same folder as a **ModuleScript** named `UIMainTab`.
4. Put a **LocalScript** in `StarterPlayerScripts` with this code:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local folder = ReplicatedStorage:WaitForChild("KepAroyaUI")
local UIMainTab = require(folder:WaitForChild("UIMainTab"))

local Window = UIMainTab.Build({
    User = {
        Name = Players.LocalPlayer.DisplayName,
        Sub = "Loaded",
    },
    ToggleKey = Enum.KeyCode.RightShift,
})

_G.KepAroyaWindow = Window
```

`UIMainTab` resolves the library automatically when it is a sibling ModuleScript named `KepAroyaUI`. If your module names or locations differ, pass it explicitly:

```lua
local Library = require(ReplicatedStorage:WaitForChild("MyUILibrary"))
local Window = UIMainTab.Build({
    Library = Library,
})
```

### 3.4 Library-Only Build

If you want to design your own tab layout instead of using the starter interface:

```lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Library = require(ReplicatedStorage.KepAroyaUI.KepAroyaUI)

local Window = Library.new({
    Title = "KepAroya",
    Subtitle = "Beta Script",
    Logo = "rbxassetid://YOUR_LOGO_ID",
    ToggleKey = Enum.KeyCode.RightShift,
    Accent = Color3.fromRGB(62, 156, 255),
    User = {
        Name = "You",
        Sub = "Ready",
    },
    Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
    Notifications = true,
    DisplayOrder = 999,
})

local Main = Window:CreateTab({
    Name = "Main",
    Subtitle = "Your first tab",
    Icon = "utility",
})

local General = Main:CreateSection({
    Name = "General",
    Column = 1,
})

General:AddToggle({
    Name = "Example toggle",
    Description = "Connect this flag to your own module.",
    Default = false,
    Flag = "example_toggle",
})

General:AddButton({
    Name = "Say hello",
    Accent = true,
    Callback = function()
        Window:Notify({
            Title = "Hello",
            Text = "The interface is working.",
            Type = "success",
            Duration = 3,
        })
    end,
})
```

### 3.5 Reloading

In Studio, stop and start Play mode, or keep one global window and destroy it before rebuilding:

```lua
if _G.KepAroyaWindow then
    _G.KepAroyaWindow:Destroy()
end
```

With the bundle, simply run the loader again. It destroys the previous window and cleans up leftover GUI names automatically.

---

## 4. Creating a Window

### 4.1 `Library.new(options)`

Creates the ScreenGuis, window chrome, sidebar, content area, notifications, and launcher. Returns a `Window` object.

```lua
local Window = Library.new({
    Title = "KepAroya",
    Subtitle = "Beta Script",
    Logo = "rbxassetid://YOUR_ASSET_ID",
    Accent = Color3.fromRGB(62, 156, 255),
    ToggleKey = Enum.KeyCode.RightShift,
    Notifications = true,
    DisplayOrder = 999,
    User = { Name = "Player", Sub = "Ready" },
    Parent = playerGui,
})
```

| Option | Type | Default | Notes |
| --- | --- | --- | --- |
| `Title` | `string` | `KepAroya` | Sidebar title and launcher title. |
| `Subtitle` | `string` | `Beta Script` | Sidebar subtitle. |
| `Logo` | `string` | empty | Asset ID, thumbnail, or HTTP URL. Empty shows the drawn `KA` monogram; remote URLs are cached through executor file APIs when available. |
| `Accent` | `Color3` | `(62, 156, 255)` | Pass a Color3. Invalid values are ignored by the accent setter. |
| `ToggleKey` | `Enum.KeyCode` | `RightShift` | Pass an Enum.KeyCode. Use `SetToggleKey` if you want to pass a string name. |
| `Notifications` | `boolean` | `true` | `false` disables the toast stack. |
| `DisplayOrder` | `number` | `999` | ScreenGui display order. Launcher is +1. |
| `User` | `table` | Local player | `{ Name = string, Sub = string }`. |
| `Parent` | `Instance` | `gethui()` / `PlayerGui` | Must be able to host a ScreenGui. |

### 4.2 Parent Resolution

If `Parent` is omitted, the library tries:

1. `getgenv().gethui()` or the global `gethui()`.
2. `Players.LocalPlayer:WaitForChild("PlayerGui")`.

If neither is available, `Library.new` raises:

```text
KepAroyaUI must be created on the client, or pass a Parent.
```

For executor use, `gethui()` is preferred when the executor exposes it because it keeps the UI out of common game GUI scans. For Studio, pass `PlayerGui` explicitly or let the LocalPlayer fallback handle it.

### 4.3 Logo Resolution

`Logo` accepts:

- `rbxassetid://123456789`
- `rbxthumb://...`
- An HTTP or HTTPS URL

For a remote URL, the library tries to download and cache the file with executor globals:

- `getcustomasset`
- `writefile`
- `isfile` / `isfolder` / `makefolder`
- `game:HttpGet` or `httpget`

The cached path is `KepAroyaUI/logo_<hash>.png`. If those APIs are unavailable, the remote image is skipped and the monogram remains visible. This is why the default graffiti logo may not appear in plain Studio.

The image is loaded asynchronously. If `ContentProvider:PreloadAsync` succeeds, the monogram is hidden and the logo is shown. If preloading fails, the monogram stays as a safe fallback.

### 4.4 Initial Animation

The window scales in over 0.5 seconds with a Quint tween. The initial UI scale is based on the current camera viewport and then multiplied by `ScaleMultiplier` (1 by default).

---

## 5. Window API

### 5.1 Public Properties

Most properties are available for advanced integrations. Treat them as read-only unless a method exists for the change.

| Property | Type | Description |
| --- | --- | --- |
| `Window.Gui` | `ScreenGui` | Main interface container. |
| `Window.LauncherGui` | `ScreenGui` | Separate launcher container. |
| `Window.Root` | `Frame` | Scale-aware root frame. |
| `Window.Main` | `Frame` | Rounded window body. |
| `Window.Sidebar` | `Frame` | Sidebar container. |
| `Window.Content` | `Frame` | Main content region. |
| `Window.Tabs` | `table` | Array of created tabs. |
| `Window.Current` | `Tab` | Currently selected tab. |
| `Window.Flags` | `table` | Flag registry: `{ [name] = { get, set } }`. |
| `Window.Accent` | `Color3` | Current accent color. |
| `Window.IsOpen` | `boolean` | `false` while minimized. |
| `Window.Launcher` | `Frame` | Launcher frame. |
| `Window.SearchInput` | `TextBox` | Header search field. |
| `Window.PageTitle` | `TextLabel` | Current tab title. |
| `Window.PageSubtitle` | `TextLabel` | Current tab subtitle. |
| `Window.StatusLabel` | `TextLabel` | Footer status text. |
| `Window.FPSLabel` | `TextLabel` | Footer FPS counter. |
| `Window.Destroyed` | `boolean` | Set by `Destroy`. |

### 5.2 Methods

| Method | Returns | Description |
| --- | --- | --- |
| `Window:CreateTab(config)` | `Tab` | Creates and registers a tab. Accepts a table or a name string. |
| `Window:SelectTab(tabOrName, instant?)` | nothing | Switches tabs, closes an open dropdown, updates the header, re-applies search. |
| `Window:GetTab(name)` | `Tab?` | Exact, case-sensitive tab lookup. |
| `Window:Notify(config)` | `record?` | Creates a toast. Returns `nil` when notifications are disabled or destroyed. |
| `Window:SetAccent(color)` | nothing | Updates the accent and every registered accent target. Invalid values are ignored. |
| `Window:SetNotifications(state)` | nothing | Enables/disables notifications and updates bound toggles silently. |
| `Window:BindNotifications(switch)` | nothing | Binds a toggle API object to the notification state. Duplicate binds are ignored. |
| `Window:SetToggleKey(key)` | nothing | Accepts an Enum.KeyCode or a string key name. Invalid names disable the menu key. |
| `Window:SetScale(multiplier)` | nothing | Sets the scale multiplier. Clamped to `0.65`–`1.2`. |
| `Window:ResetPosition()` | nothing | Centers the root on the screen. |
| `Window:SetStatus(text, color?)` | nothing | Updates footer status text and, when a Color3 is passed, the status dot. |
| `Window:Toggle()` | nothing | Minimizes if open, restores if minimized. |
| `Window:Minimize()` | nothing | Hides the main window and reveals the launcher. |
| `Window:Restore()` | nothing | Hides the launcher and reveals the main window. |
| `Window:GetFlag(name)` | any | Reads a flag value. Returns `nil` for unknown flags or getter errors. |
| `Window:SetFlag(name, value)` | nothing | Applies a flag silently. Unknown flags are ignored. |
| `Window:GetFlags()` | `table` | Returns a table of every readable flag. |
| `Window:LoadFlags(data)` | nothing | Applies a table of flag values silently. Unknown keys are ignored. |
| `Window:Destroy()` | nothing | Disconnects managed connections, destroys both ScreenGuis, clears tabs/flags. Safe to call twice. |

### 5.3 Window Examples

```lua
Window:SetAccent(Color3.fromRGB(128, 90, 255))
Window:SetStatus("Ready", Color3.fromRGB(52, 211, 153))
Window:SetScale(1)
Window:SetToggleKey(Enum.KeyCode.RightShift)

Window:Notify({
    Title = "Loaded",
    Text = "Press RightShift to hide the menu.",
    Type = "success",
    Duration = 4,
})

Window:SelectTab("Configs")
```

### 5.4 Minimize vs Destroy

The header has two window buttons:

- **Minus** (`-`) minimizes.
- **Close** (`X`) also minimizes, by design. It does not destroy the window.

This keeps the interface one keypress away and matches the launcher workflow. To remove the UI permanently, call:

```lua
Window:Destroy()
```

### 5.5 Scaling Behavior

The base scale is computed from the viewport:

```text
fit = min(1, max(0.45, (viewportX - 40) / 800), max(0.45, (viewportY - 40) / 560))
baseScale = max(fit, 0.45)
finalScale = baseScale * scaleMultiplier
```

`SetScale` changes only `scaleMultiplier`, which is clamped to `0.65`–`1.2`. The viewport fit is recalculated when the camera viewport size changes or the active camera changes. This keeps the 800 × 560 root usable on smaller screens.

---

## 6. Tabs

### 6.1 `Window:CreateTab(config)`

```lua
local tab = Window:CreateTab({
    Name = "Main",
    Subtitle = "Main features",
    Icon = "utility",
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Tab` | Sidebar label and page title. |
| `Subtitle` | `string` | `KepAroya` | Page subtitle. |
| `Icon` | `string` | `utility` | One of the built-in icon keys. |

String shorthand is supported:

```lua
local tab = Window:CreateTab("Main")
```

The first tab created is selected automatically. Later tabs are created hidden.

### 6.2 Built-In Icon Keys

Icons are drawn from small Frames and labels; no image pack is required.

| Key | Shape |
| --- | --- |
| `combat` | Crosshair |
| `visuals` | Eye-like ring with center square |
| `movement` | Arrow |
| `utility` | Four-square grid |
| `configs` | Sliders |
| `scripts` | `</>` text |
| `search` | Magnifier |
| `close` | X |
| `min` | Minus |
| `chevron` | Chevron |
| `check` | Checkmark |
| `brush` | Brush |
| `bolt` | Lightning |
| `crown` | Crown |

Tab icons support the first six keys in normal use. The rest are used by the chrome and controls.

### 6.3 Tab Properties

| Property | Description |
| --- | --- |
| `tab.Button` | Sidebar button. |
| `tab.Page` | Page container. |
| `tab.Scroll` | Scrollable page area. |
| `tab.Content` | Two-column content frame. |
| `tab.ColumnLeft` / `tab.ColumnRight` | Column containers. |
| `tab.Sections` | Array of sections. |
| `tab.Name` / `tab.Subtitle` / `tab.Icon` | Metadata. |

### 6.4 `Tab:Filter(query)`

Filters the tab immediately. This is the same method used by the header search field.

```lua
tab:Filter("esp")
tab:Filter("")
```

- Empty query restores every row and section.
- Non-empty query is matched case-insensitively as a substring.
- Section names are matched as well as control names.
- Sections without searchable controls hide unless the section name matches.
- Labels, paragraphs, and dividers are not indexed.
- The tab's empty state appears when nothing matches.

### 6.5 Switching Tabs

```lua
Window:SelectTab("Visuals")
Window:SelectTab(tabObject)
```

`SelectTab` is exact and case-sensitive. Invalid names are ignored. Switching tabs:

- Collapses any open dropdown or color picker.
- Updates sidebar active states.
- Updates the page title and subtitle.
- Re-applies the current search query to the new tab.

`Window:GetTab("Visuals")` returns the tab or `nil`.

---

## 7. Sections

### 7.1 `Tab:CreateSection(config)`

```lua
local section = tab:CreateSection({
    Name = "Aim Assist",
    Column = 1,
    Collapsed = false,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Section` | Section header title. |
| `Column` | `1` or `2` | auto | `1` = left, `2` = right. Omit for alternating columns. |
| `Collapsed` | `boolean` | `false` | Starts collapsed when true. |

String shorthand:

```lua
local section = tab:CreateSection("General")
```

Auto-column behavior: the first automatic section goes left, the next goes right, and the pattern alternates for that tab.

### 7.2 Section Behavior

- Clicking the header toggles collapse with a 0.24s Quint animation.
- The chevron rotates between open and collapsed states.
- The section card uses an accent bar and a subtle hover highlight.
- Section cards auto-size to their content.
- Each section has its own body list layout.

### 7.3 Methods

| Method | Description |
| --- | --- |
| `Section:SetCollapsed(state)` | Collapses or expands the card. |
| `Section:RefreshHeight()` | Recomputes the card wrap height from the body. Useful after adding custom content. |
| `Section:AddToggle(config)` | Adds a toggle row. |
| `Section:AddSlider(config)` | Adds a slider row. |
| `Section:AddDropdown(config)` | Adds a dropdown block. |
| `Section:AddTextbox(config)` | Adds a textbox row. |
| `Section:AddKeybind(config)` | Adds a keybind row. |
| `Section:AddButton(config)` | Adds a button row. |
| `Section:AddColorPicker(config)` | Adds a color picker row and inline panel. |
| `Section:AddLabel(text)` | Adds a wrapped text label. |
| `Section:AddParagraph(config)` | Adds a title/content paragraph. |
| `Section:AddDivider()` | Adds a horizontal divider. |

### 7.4 Section Example

```lua
local General = tab:CreateSection({
    Name = "General",
    Column = 1,
})

General:AddToggle({
    Name = "Enabled",
    Description = "Turn the module on or off.",
    Default = false,
    Flag = "module_enabled",
})

General:AddSlider({
    Name = "Strength",
    Min = 0,
    Max = 100,
    Default = 50,
    Suffix = "%",
    Flag = "module_strength",
})
```

---

## 8. Controls

### 8.1 Common Contract

Every named control can register a flag:

```lua
Section:AddToggle({
    Name = "Enabled",
    Flag = "feature_enabled",
})
```

Flags are stored in `Window.Flags` and can be read or written from anywhere:

```lua
Window:GetFlag("feature_enabled")
Window:SetFlag("feature_enabled", true)
```

Every control API supports both method and static invocation:

```lua
toggle:Set(true)
toggle.Set(true)

local value = toggle:Get()
```

For controls with a `Set` method, an optional `silent` argument suppresses the control callback:

```lua
toggle:Set(false, true)
```

Important semantics:

- `Window:SetFlag` and `Window:LoadFlags` are always silent. They update the UI but do not call control callbacks.
- `api:Set(value)` is **not** silent by default; it calls the callback unless the second argument is `true`.
- Textbox and keybind `Set` methods update the visible value but do not call their callback.
- Callbacks are executed asynchronously through `task.spawn` and protected with `pcall`. An error is printed as `[KepAroyaUI] ...` and does not break the window.
- Duplicate flag names overwrite earlier registrations. Use unique names.
- Controls with no `Name` are not indexed by search.

### 8.2 Toggle

```lua
local toggle = Section:AddToggle({
    Name = "Enabled",
    Description = "Optional second line.",
    Default = false,
    Flag = "feature_enabled",
    Callback = function(value)
        print("enabled:", value)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Toggle` | Row label. |
| `Description` | `string` | none | Optional description under the label. |
| `Default` | `boolean` | `false` | Only `true` enables it; other values count as false. |
| `Flag` | `string` | none | Registers the toggle state. |
| `Callback` | `function(value)` | none | Called on click and non-silent `Set`. |

Returns:

| Field | Description |
| --- | --- |
| `toggle.Frame` | Row frame. |
| `toggle.Switch` | Internal switch object with `Get`/`Set`/`Frame`. |
| `toggle:Get()` | Current boolean. |
| `toggle:Set(value, silent?)` | Applies boolean state. |

Rows with a description are taller (56 px) than plain rows (42 px).

### 8.3 Slider

```lua
local slider = Section:AddSlider({
    Name = "Smoothness",
    Min = 1,
    Max = 100,
    Step = 1,
    Default = 32,
    Suffix = "%",
    Flag = "aim_smooth",
    Callback = function(value)
        print("value:", value)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Slider` | Row label. |
| `Min` | `number` | `0` | Minimum value. |
| `Max` | `number` | `100` | If `Max <= Min`, it becomes `Min + 1`. |
| `Step` | `number` | `1` | Values snap to this step. Non-positive values become `1`. |
| `Default` | `number` | `Min` | Clamped and rounded to the step. |
| `Suffix` | `string` | empty | Appended to the displayed value. |
| `Format` | `function(value)` | none | Custom formatter. Errors or `nil` fall back to the default. |
| `Flag` | `string` | none | Registers the numeric state. |
| `Callback` | `function(value)` | none | Fires continuously while dragging and on non-silent `Set`. |

Returns `Frame`, `Get`, and `Set`.

```lua
local value = slider:Get()
slider:Set(45)
slider:Set(45, true)
```

Because the callback fires for every drag step, keep drag callbacks lightweight or throttle expensive work.

### 8.4 Dropdown

The dropdown is the full-width component introduced in the current build: a label above the trigger, an animated inline menu, two-line options when descriptions are provided, and a checkmark on the selected option.

```lua
local dropdown = Section:AddDropdown({
    Name = "Mode",
    Options = { "Off", "Farm", "Phone" },
    Descriptions = {
        Off = "Disable the module.",
        Farm = "Stop and start every managed clone.",
        Phone = "Reboot; clones come back on their own.",
    },
    Default = "Off",
    Flag = "mode",
    Callback = function(value)
        print("mode:", value)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Dropdown` | Label above the field. |
| `Options` | `table` | empty | Strings, option tables, or a value-to-label dictionary. |
| `Default` | any or table | none | Single value, or array for `Multi = true`. |
| `Multi` | `boolean` | `false` | Enables multi-select behavior. |
| `Placeholder` | `string` | `Select...` | Shown when nothing is selected. |
| `Descriptions` | `table` | none | Maps option value or label to a description line. |
| `EmptyText` | `string` | `No options available` | Text shown for an empty option list. |
| `Flag` | `string` | none | Registers the selected value or array. |
| `Callback` | `function(value)` | none | Single value or array, depending on `Multi`. |

Supported option formats:

```lua
Options = { "Head", "Torso", "Nearest" }

Options = {
    { Value = "head", Label = "Head", Description = "Lock onto the head hitbox." },
    { Value = "torso", Label = "Torso", Description = "Steadier aim on the torso." },
}

Options = {
    head = "Head",
    torso = "Torso",
}
```

A value-to-label dictionary is sorted alphabetically by label.

Returns:

| Field | Description |
| --- | --- |
| `dropdown:Get()` | Selected value, or an array in multi mode. |
| `dropdown:Set(value, silent?)` | Applies a value. `nil` clears a single selection or all multi selections. |
| `dropdown:SetOptions(options)` | Replaces options and prunes selections that no longer exist. Returns the dropdown. |
| `dropdown:Collapse()` | Closes the menu. |
| `dropdown:Expand()` | Opens the menu. |
| `dropdown.Frame` | Full field frame (label + trigger + menu wrapper). |
| `dropdown.Panel` | Animated menu wrapper. |
| `dropdown.Trigger` | TextButton used as the field. |

Behavior notes:

- Single-select menus collapse after choosing an option.
- Multi-select menus stay open so the user can toggle several rows.
- The trigger shows the selected label, the placeholder, or `N selected`.
- The menu is inline: it grows inside the section and pushes content down. This avoids being clipped by section cards and scroll containers.
- The menu is capped at 214 px and scrolls when there are many options.
- Opening one dropdown closes any other open dropdown or color picker.
- Clicking outside closes the menu.
- Selected rows use a subtle filled background and a white checkmark.
- Options with descriptions are 48 px tall; plain options are 34 px.
- `SetOptions` keeps a single selection only if it still exists; multi selections are intersected with the new list.
- The menu is anchored directly below the trigger with a small gap; the chevron rotates up while open.

### 8.5 Textbox

```lua
local textbox = Section:AddTextbox({
    Name = "Config name",
    Placeholder = "default",
    Default = "default",
    Flag = "config_name",
    Callback = function(text)
        print("committed:", text)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Textbox` | Row label. |
| `Placeholder` | `string` | `Type here...` | Placeholder text. |
| `Default` | `string` | empty | Initial text. |
| `Flag` | `string` | none | Registers the live text. |
| `Callback` | `function(text)` | none | Called on focus lost, and on non-silent flag set. |

Returns `Frame`, `TextBox`, `Get`, and `Set`.

- `textbox:Get()` returns the current text.
- `textbox:Set(text)` updates the field but does **not** call the callback.
- Text is not cleared when the field gains focus.

### 8.6 Keybind

```lua
local keybind = Section:AddKeybind({
    Name = "Aim key",
    Default = Enum.KeyCode.Q,
    Flag = "aim_key",
    Callback = function(key)
        print("key:", key.Name)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Keybind` | Row label. |
| `Default` | `Enum.KeyCode` | none | Initial key. `nil` shows `None`. |
| `Flag` | `string` | none | Registers the key value. |
| `Callback` | `function(key)` | none | Called after a key is captured and on non-silent flag set. |

Interaction:

1. Click the field to start listening. The label shows `Press a key...`.
2. Press a keyboard key to record it.
3. Press `Escape` to cancel.
4. Clicking the field again cancels.
5. Listening automatically cancels after four seconds.
6. Keys pressed while `gameProcessed` is true, such as while typing in chat, are ignored.

Returns `Frame`, `Button`, `Get`, and `Set`.

`keybind:Set(value)` changes the displayed value without firing the callback.

Config caveat: the demo config serializer stores keybinds as Enum names (`"Q"`, `"RightShift"`) and loads them as strings. The keybind UI displays them correctly, but your gameplay code should normalize strings:

```lua
local value = Window:GetFlag("aim_key")
if type(value) == "string" then
    value = Enum.KeyCode[value]
end
```

### 8.7 Button

```lua
local button = Section:AddButton({
    Name = "Refresh",
    Accent = true,
    Callback = function()
        Window:Notify("Refreshed")
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Button` | Button label. |
| `Accent` | `boolean` | `false` | Uses the current accent color for the button surface. |
| `Callback` | `function()` | none | Called asynchronously on click. |

Returns `Frame`, `Button`, and `SetText`.

```lua
button:SetText("Working...")
button.SetText("Refresh")
```

Buttons have hover, press-scale, and release-scale animations. Accent buttons lighten slightly on hover and follow `Window:SetAccent`.

### 8.8 Color Picker

```lua
local picker = Section:AddColorPicker({
    Name = "Accent color",
    Default = Color3.fromRGB(62, 156, 255),
    Flag = "accent",
    Callback = function(color)
        Window:SetAccent(color)
    end,
})
```

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Name` | `string` | `Color` | Row label. |
| `Default` | `Color3` | Current accent | Invalid values fall back to `Window.Accent`. |
| `Flag` | `string` | none | Registers the current Color3. |
| `Callback` | `function(color)` | none | Fires while dragging, when a preset is clicked, and on non-silent `Set`. |

Returns:

| Field | Description |
| --- | --- |
| `picker:Get()` | Current Color3. |
| `picker:Set(color, silent?)` | Applies a Color3. Non-Color3 values are ignored. |
| `picker:Collapse()` | Closes the picker panel. |
| `picker.Frame` | Row frame. |
| `picker.Panel` | Animated panel wrapper. |

The inline panel contains:

- A saturation/brightness square.
- A hue bar.
- A live `HEX #RRGGBB` readout.
- Six preset swatches: current accent, cyan, green, orange, pink, and red.

The swatch grows slightly on hover. Click the swatch to open or close the panel. Opening the picker closes any open dropdown, and vice versa. There is no public `Expand` method; click the swatch or use the panel behavior.

Callbacks fire continuously while dragging. Throttle expensive color updates if needed.

### 8.9 Label

```lua
Section:AddLabel("Waypoints stay in memory for this session only.")
```

- Wrapped text.
- 11 px medium weight.
- Subtext color.
- Returns the created TextLabel.
- Labels are not searchable.

### 8.10 Paragraph

```lua
Section:AddParagraph({
    Title = "Storage",
    Content = "Configs are stored in KepAroya/configs when file APIs are available.",
})
```

- Optional title.
- Wrapped content.
- Title uses the primary text color; content uses subtext.
- Returns nothing.
- Paragraphs are not searchable.

### 8.11 Divider

```lua
Section:AddDivider()
```

Adds a 13 px row with a subtle horizontal line. Returns nothing. Dividers are not searchable.

---

## 9. Flags and Runtime State

### 9.1 Registering Flags

Add `Flag = "name"` to any named control. The library stores:

```lua
Window.Flags["name"] = {
    get = function() ... end,
    set = function(value, silent) ... end,
}
```

Flags are live views of the controls, not a separate settings database. Reading a flag reads the current control value.

### 9.2 Reading and Writing

```lua
local enabled = Window:GetFlag("esp_enabled")
Window:SetFlag("esp_enabled", false)

local all = Window:GetFlags()
Window:LoadFlags(all)
```

- `GetFlag` returns `nil` for unknown names or getter errors.
- `SetFlag` silently applies the value. It does not fire the control callback.
- `GetFlags` returns a new table containing every readable flag.
- `LoadFlags` silently applies every matching key and ignores the rest.

This is intentional: configuration loading should restore the UI without replaying every side effect. If your external systems need to react to a loaded config, resync them after loading or wrap the flag setter.

### 9.3 Silent Updates

```lua
toggle:Set(false, true)
slider:Set(50, true)
dropdown:Set("Head", true)
picker:Set(Color3.new(1, 1, 1), true)
```

The `silent` argument suppresses the callback. The control still visually updates and the flag still changes.

Textbox and keybind are special:

```lua
textbox:Set("new value")
keybind:Set(Enum.KeyCode.E)
```

They update the display but never call the callback from `Set`.

### 9.4 Reacting to External Updates

If a config load or `SetFlag` changes a flag that drives an external module, the module will not receive a callback. Two common patterns:

**Read after load**

```lua
Window:LoadFlags(saved)
local enabled = Window:GetFlag("esp_enabled")
updateESP(enabled)
```

**Wrap the setter**

```lua
local entry = Window.Flags["esp_enabled"]
local original = entry.set

entry.set = function(value, silent)
    original(value, true)
    updateESP(value == true)
end
```

The included `UIMainTab` uses this wrapping pattern for `accent`, `ui_notifications`, `ui_scale`, and `menu_key`, so those window settings update even when loaded from a config.

### 9.5 Flag Value Types

Flags can hold:

- `boolean`
- `number`
- `string`
- Arrays and tables
- `Color3`
- `Enum.KeyCode` / other EnumItems

The demo config serializer handles Color3 and EnumItem values, but only Color3 has a tagged round-trip format. Keybinds are stored as Enum names and loaded as strings; normalize them in your code if you compare against Enum values.

---

## 10. Config System

The config system lives in `UIMainTab.lua`, not in the core library. It is part of the starter interface.

### 10.1 Storage Location

```text
KepAroya/configs/<name>.json
```

The folder is created on demand. If the executor does not expose the required file APIs, configs are kept in a session-only memory table.

Required for file storage:

- `writefile`
- `readfile`
- `makefolder`
- `isfolder`

Optional:

- `isfile`
- `delfile`
- `listfiles`

`HttpService:JSONEncode` and `JSONDecode` handle serialization.

### 10.2 Name Rules

Config names are sanitized:

- Only letters, digits, underscores, hyphens, and spaces are kept.
- Leading and trailing whitespace is removed.
- An empty name becomes `default`.
- Names are truncated to 32 characters.

The file is always `<sanitized-name>.json`.

### 10.3 UI Workflow

The Configs tab contains:

- A config-name textbox.
- A saved-configs dropdown.
- Save, Load, Delete, and Refresh buttons.
- A storage note that changes based on file access.

Save behavior:

1. Uses the textbox name.
2. If empty, uses the selected dropdown value.
3. If still empty, uses `default`.
4. Writes JSON when file access exists.
5. Falls back to memory when file access does not exist.

Load behavior:

1. Tries the selected config or the textbox name.
2. Reads and decodes the file.
3. Falls back to the memory table.
4. Applies flags silently.
5. Re-applies accent, notifications, UI scale, and menu key.

Delete behavior:

1. Deletes the file when `delfile` is available.
2. Removes the memory copy.
3. Reports failure when the config does not exist.

Refresh lists the config directory plus memory entries, sorted alphabetically.

### 10.4 JSON Shape

A saved file contains a flat object of flag names and values:

```json
{
  "aim_enabled": false,
  "aim_part": "Head",
  "aim_smooth": 32,
  "hit_markers": ["Visual", "Damage"],
  "crosshair_color": {
    "__type": "Color3",
    "r": 0.243,
    "g": 0.612,
    "b": 1
  },
  "menu_key": "RightShift",
  "ui_scale": 100
}
```

Serialization rules:

- `Color3` becomes `{ "__type": "Color3", r, g, b }` with channels in `0..1`.
- `EnumItem` becomes its `.Name` string.
- Tables are encoded recursively.
- Everything else is passed through to JSON.

Decoding rules:

- `__type = "Color3"` is rebuilt into a Color3 with clamped channels.
- Other tables are decoded recursively.
- Strings stay strings.

### 10.5 Config Limitations

- Only flags are saved. Tab selection, window position, and open panels are not.
- Configs are not auto-saved.
- The config helpers are local to `UIMainTab.Build`; they are not exposed as library methods.
- A config file can be edited by hand, but invalid JSON is rejected gracefully.
- Deleting a file config requires `delfile`; without it, the UI reports that deletion is unavailable.
- Keybind values loaded from JSON are strings. Normalize them before comparing to `Enum.KeyCode`.

---

## 11. Notifications

### 11.1 Basic Usage

```lua
Window:Notify({
    Title = "Config saved",
    Text = "Your settings were written to disk.",
    Type = "success",
    Duration = 3,
})
```

String shorthand:

```lua
Window:Notify("Something happened")
```

### 11.2 Options

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `Title` | `string` | `KepAroya` | Bold card title. |
| `Text` | `string` | empty | Wrapped body text. |
| `Type` | `string` | `info` | `info`, `success`, `warning`/`warn`, or `error`. |
| `Color` | `Color3` | type color | Overrides the type color, including the progress bar. |
| `Duration` | `number` | `4.5` | Seconds before auto-dismiss. `0` or negative keeps it open. |

Type colors:

| Type | Color |
| --- | --- |
| `info` | Current accent |
| `success` | Green `(52, 211, 153)` |
| `warning` / `warn` | Orange `(255, 184, 107)` |
| `error` | Red `(255, 94, 112)` |
| custom `Color3` | Your color |

### 11.3 Stack Behavior

- Notifications appear in the top-right of the main ScreenGui.
- Cards are 300 × 74 px.
- Up to four cards are visible.
- Creating a fifth card dismisses the oldest.
- Each card has a close button and a progress bar.
- The stack uses a list layout and grows downward.
- The entrance animation uses a scale-in Back tween.

### 11.4 Return Value

`Notify` returns a record:

```lua
local toast = Window:Notify({
    Title = "Working",
    Text = "This one stays until dismissed.",
    Type = "info",
    Duration = 0,
})

toast.Dismiss()
```

The record contains `Card` and `Dismiss`. `Notify` returns `nil` when notifications are disabled or the window is destroyed.

### 11.5 Disabling and Binding

```lua
Window:SetNotifications(false)
Window:SetNotifications(true)
```

To bind a toggle control:

```lua
local switch = Section:AddToggle({
    Name = "Notifications",
    Default = Window.NotificationsEnabled,
    Flag = "ui_notifications",
})

Window:BindNotifications(switch)
```

`BindNotifications` sets the switch to the current state silently and keeps it in sync when `SetNotifications` is called. Duplicate binds are ignored.

The demo calls `SetNotifications` from the toggle callback and also wraps the `ui_notifications` flag setter so config loads keep the toggle and behavior in sync.

---

## 12. Search

The header search icon expands a 176 px text field. Typing filters the current tab immediately.

### 12.1 Behavior

- Matching is case-insensitive substring matching.
- Control names and section names are indexed.
- A matching section name reveals all of its controls.
- A matching control keeps its section visible.
- Sections with no searchable controls hide on a non-empty query unless the section name matches.
- Labels, paragraphs, and dividers are not indexed.
- The empty state appears when no section matches.
- The empty state text includes the active query.
- Switching tabs re-applies the active query.
- Closing search with `Escape` clears the query and restores the tab.
- Clicking the search icon again closes and clears search.

### 12.2 Programmatic Filtering

```lua
local tab = Window:GetTab("Visuals")
tab:Filter("esp")
tab:Filter("")
```

`Tab:Filter` is the same path used by the input field. It updates `tab.Empty` and section heights.

### 12.3 Search Limitations

- Search is per tab, not global.
- Only controls registered through `_searchable` participate. Named toggles, sliders, dropdowns, textboxes, keybinds, buttons, and color pickers are registered.
- If you build custom controls, they will not be searchable unless you register them through the library's internal path.
- The search field itself stays open when switching tabs; the query filters the new tab.

---

## 13. Window Chrome and Interactions

### 13.1 Dragging

The window can be dragged from:

- The top-left 232 × 60 region.
- The top 92 px of the sidebar.

Dragging supports mouse and touch. The position is clamped to the viewport, respecting `GuiService:GetGuiInset()`.

```lua
Window:ResetPosition()
```

`ResetPosition` centers the root with `UDim2.fromScale(0.5, 0.5)`.

### 13.2 Minimize and Restore

- Minus button: `Window:Minimize()`.
- Close button: also minimizes, by design.
- Launcher click: `Window:Restore()`.
- Menu key: toggles minimize/restore.
- `Window:Toggle()` does the same.

While minimized:

- The main ScreenGui root is hidden.
- The launcher ScreenGui shows a 176 × 44 pill at the top center.
- The launcher displays the logo or monogram, the window title, and live FPS.
- The launcher is ignored by GUI inset so it sits at the top edge.

### 13.3 Menu Key

The default key is `RightShift`.

```lua
Window:SetToggleKey(Enum.KeyCode.RightShift)
Window:SetToggleKey("RightShift")
Window:SetToggleKey(nil)
```

- String names are resolved through `Enum.KeyCode[name]`.
- Invalid names disable the menu key.
- Key presses with `gameProcessed = true` are ignored, so typing in chat does not toggle the menu.

### 13.4 Search Key

`Escape` closes the search field when it is open. It does not close the window.

### 13.5 FPS Counter

- Updated every 0.5 seconds.
- Displayed in the sidebar footer and the launcher.
- Calculated from `RunService.RenderStepped` frames, rounded to the nearest integer.
- This is a UI frame counter, not a game performance profiler.

### 13.6 Status Line

```lua
Window:SetStatus("Ready", Color3.fromRGB(52, 211, 153))
Window:SetStatus("Scanning")
```

- `StatusLabel` text updates immediately.
- The status dot changes color only when a Color3 is provided.
- The initial subtitle comes from `User.Sub` or `Ready`.

### 13.7 User Card

- Shows the local player's display name by default.
- Shows initials as a fallback avatar.
- Loads the Roblox headshot asynchronously through `Players:GetUserThumbnailAsync`.
- Shows the FPS counter on the right.
- Shows the status dot and status text below the name.

### 13.8 Touch Support

Drag regions, sliders, dropdowns, color picker SV/hue areas, and buttons accept touch input. The window auto-scales to fit smaller viewports. There is no separate mobile layout; the two-column content remains, scaled down.

---

## 14. Theme, Fonts, and Visual System

### 14.1 Theme Table

`Library.Theme` is the global palette. It is set before the window is created for full effect.

| Key | RGB | Role |
| --- | --- | --- |
| `Accent` | `62, 156, 255` | Primary accent. |
| `AccentSoft` | `126, 216, 255` | Accent gradient partner. |
| `Window` | `10, 13, 18` | Window base. |
| `WindowTop` | `17, 22, 30` | Window gradient top. |
| `Sidebar` | `8, 11, 15` | Sidebar base. |
| `SidebarTop` | `13, 18, 25` | Sidebar gradient top. |
| `Panel` | `17, 22, 30` | Section and card surface. |
| `PanelTop` | `21, 27, 37` | Panel gradient top. |
| `PanelHover` | `25, 32, 43` | Hover surface. |
| `Field` | `12, 16, 22` | Inputs and dark fields. |
| `Stroke` | `35, 44, 58` | Borders and tracks. |
| `StrokeSoft` | `25, 32, 43` | Dividers. |
| `Text` | `242, 247, 252` | Primary text. |
| `SubText` | `154, 167, 187` | Secondary text. |
| `Muted` | `121, 135, 155` | Tertiary text. |
| `Good` | `52, 211, 153` | Success. |
| `Warn` | `255, 184, 107` | Warning. |
| `Bad` | `255, 94, 112` | Error. |

Changing `Library.Theme.Accent` alone does not recolor existing controls. Use:

```lua
Window:SetAccent(Color3.fromRGB(128, 90, 255))
Library.Theme.Accent = Color3.fromRGB(128, 90, 255)
```

`SetAccent` updates every registered accent target: active tab icon, section accent bars, toggle tracks, sliders, value labels, knobs, button accents, gradients, and more. The demo's accent picker updates both.

Other theme values are read when controls are created. For a full custom palette, set `Library.Theme` values before `Library.new` or before creating the relevant tab and controls.

### 14.2 Fonts

The UI uses **M PLUS Rounded 1c**:

```text
rbxassetid://12188570269
```

Font resolution:

1. `Font.fromId(12188570269, weight, Enum.FontStyle.Normal)`.
2. `Font.new("rbxassetid://12188570269", weight, Enum.FontStyle.Normal)`.
3. `Enum.Font.Gotham` family fallbacks.

Font keys:

| Key | Weight | Fallback |
| --- | --- | --- |
| `regular` | Regular | Gotham |
| `medium` | Medium | GothamMedium |
| `bold` | Bold | GothamBold |
| `black` | ExtraBold | GothamBlack |
| `mono` | Medium rounded | Code |

There is no separate monospaced custom asset; `mono` uses the rounded medium face when available and falls back to Code.

If the asset is blocked or unavailable, the UI still renders with the fallback font.

### 14.3 Geometry

| Element | Size / Position |
| --- | --- |
| Root | 800 × 560 |
| Main window | 780 × 540 |
| Sidebar | 205 × 538 frame (206 px content column), offset `(1, 1)` |
| Window corner | 18 px |
| Sidebar corner | 17 px |
| Content top bar | 61 px |
| Tab content padding | 16 px |
| Column gap | 12 px |
| Launcher | 176 × 44, top center, 16 px from top |
| Launcher corner | 22 px |
| Notification card | 300 × 74 |
| Dropdown menu cap | 214 px |
| Color picker panel | roughly 174 px content height |

### 14.4 Depth and Clarity

- No `CanvasGroup` anywhere. This keeps text crisp and avoids transparency blur.
- No `BlurEffect`.
- No outer drop shadow wrapping the window.
- Depth comes from gradients, 1 px strokes, and contrast.
- UI corners, strokes, and gradients are drawn with Roblox primitives.
- Icons are drawn from Frames and TextLabels; no external icon pack is required.
- The window is fully rounded; the sidebar is rounded separately with two edge patches so its right divider stays straight.
- Text uses high-contrast theme colors and the custom rounded font.

### 14.5 Animation Summary

| Element | Motion |
| --- | --- |
| Window open | 0.5s scale-in, Quint |
| Tab change | 0.24s horizontal slide |
| Section collapse | 0.24s height tween, Quint |
| Dropdown | 0.24s height expand, 0.18s collapse, chevron rotation |
| Color picker | 0.24s height expand, 0.18s collapse |
| Notifications | 0.32s Back scale-in, 0.16s shrink-out |
| Hover states | 0.12–0.18s color and scale tweens |
| Minimize / restore | 0.16s / 0.28s scale transitions |

---

## 15. Included UIMainTab

`UIMainTab.lua` is the ready-made interface. It is deliberately generic: flags and callbacks are present, but no gameplay modules are attached.

### 15.1 `UIMainTab.Build(options)`

```lua
local Window = UIMainTab.Build({
    Library = Library,
    Logo = "rbxassetid://YOUR_LOGO_ID",
    ToggleKey = Enum.KeyCode.RightShift,
    User = { Name = "You", Sub = "Loaded" },
    Parent = playerGui,
    Accent = Color3.fromRGB(62, 156, 255),
    Notifications = true,
    DisplayOrder = 999,
})
```

| Option | Type | Notes |
| --- | --- | --- |
| `Library` | table | Explicit library module. Optional when the sibling/global resolution works. |
| `Logo` | string | Passed to `Library.new`. |
| `ToggleKey` | `Enum.KeyCode` | Menu key. |
| `User` | table | `{ Name, Sub }`. |
| `Parent` | `Instance` | GUI parent. |
| `Accent` | `Color3` | Initial accent. |
| `Notifications` | `boolean` | Enables/disables the stack. |
| `DisplayOrder` | `number` | ScreenGui order. |

It returns the created `Window`. Titles are fixed to **KepAroya** and **Beta Script** inside this file.

### 15.2 Library Resolution Order

`UIMainTab.Build` resolves the library in this order:

1. The `Library` option.
2. `getgenv().KepAroyaLibrary`.
3. `getgenv().KepAroyaUI.Library`.
4. A sibling ModuleScript named `KepAroyaUI`, or the parent module.

If none is found, it raises an error explaining how to pass the library.

### 15.3 Tab Overview

| Tab | Subtitle | Icon | Sections |
| --- | --- | --- | --- |
| Combat | Aim, targeting & weapon helpers | `combat` | Aim Assist, Targeting, Weapon, Feedback |
| Visuals | Player ESP, world & crosshair | `visuals` | Player ESP, World, Crosshair |
| Movement | Character, travel & camera | `movement` | Character, Travel, Camera, Automation |
| Utility | Automation, interface & extras | `utility` | Quick Actions, Interface, Extras |
| Configs | Save, load & manage your setup | `configs` | Configuration, Appearance |
| Scripts | Local scripts & developer tools | `scripts` | Local Scripts, Developer, Notes |

### 15.4 Flag Reference

The starter interface registers exactly fifty flags.

#### Combat

| Control | Flag | Default | Details |
| --- | --- | --- | --- |
| Master Switch | `aim_enabled` | `false` | Toggle |
| Aim Part | `aim_part` | `"Head"` | Dropdown: Head, Torso, Nearest |
| Smoothness | `aim_smooth` | `32` | Slider 1–100, `%` |
| Field of View | `aim_fov` | `120` | Slider 10–360, `°` |
| Team Check | `aim_team` | `true` | Toggle |
| Visible Check | `aim_visible` | `true` | Toggle |
| Silent Aim | `silent_enabled` | `false` | Toggle |
| Hit Chance | `silent_hit` | `80` | Slider 0–100, `%` |
| Prediction | `silent_prediction` | `0.12` | Slider 0–0.35, step 0.01, `s` |
| Target Mode | `silent_mode` | `"Cursor"` | Dropdown: Cursor, Lowest Health, Nearest |
| Aim Key | `aim_key` | `Q` | Keybind |
| No Recoil | `weapon_recoil` | `true` | Toggle |
| Auto Reload | `weapon_reload` | `true` | Toggle |
| Fire Rate | `weapon_firerate` | `8` | Slider 1–20, `rps` |
| Hit Markers | `hit_markers` | `{"Visual", "Damage"}` | Multi-dropdown: Visual, Sound, Damage, Kill Feed |
| Panic Key | `panic_key` | `Delete` | Keybind |

#### Visuals

| Control | Flag | Default | Details |
| --- | --- | --- | --- |
| Enabled | `esp_enabled` | `true` | Toggle |
| Elements | `esp_elements` | `{"Box", "Name", "Health"}` | Multi-dropdown: Box, Name, Health, Distance, Tracer |
| Max Distance | `esp_distance` | `500` | Slider 50–2000, step 10, `m` |
| Team Colors | `esp_team` | `true` | Toggle |
| Full Bright | `world_bright` | `false` | Toggle |
| Remove Fog | `world_fog` | `false` | Toggle |
| Ambient | `world_ambient` | `60` | Slider 0–100, `%` |
| Time of Day | `world_time` | `"Default"` | Dropdown: Default, Dawn, Noon, Dusk, Night |
| Custom Crosshair | `crosshair_enabled` | `false` | Toggle |
| Style | `crosshair_style` | `"Cross"` | Dropdown: Cross, Dot, Circle, T-Shape |
| Size | `crosshair_size` | `6` | Slider 2–20, `px` |
| Color | `crosshair_color` | `Color3(62, 156, 255)` | Color picker |
| Center Dot | `crosshair_dot` | `true` | Toggle |

#### Movement

| Control | Flag | Default | Details |
| --- | --- | --- | --- |
| Walk Speed | `move_speed` | `16` | Slider 8–100 |
| Jump Power | `move_jump` | `50` | Slider 50–200 |
| Infinite Jump | `move_infinite_jump` | `false` | Toggle |
| No Clip | `move_noclip` | `false` | Toggle |
| Fly | `fly_enabled` | `false` | Toggle |
| Fly Speed | `fly_speed` | `60` | Slider 10–200 |
| Field of View | `camera_fov` | `70` | Slider 40–120, `°` |
| Camera Shake | `camera_shake` | `true` | Toggle |
| Sensitivity | `camera_sensitivity` | `1.00` | Slider 0.1–2, step 0.05, two-decimal format |
| Auto Clicker | `auto_clicker` | `false` | Toggle |
| Clicks / Second | `auto_cps` | `10` | Slider 1–25, `cps` |
| Auto Sprint | `auto_sprint` | `false` | Toggle |
| Anti AFK | `anti_afk` | `true` | Toggle |

#### Utility and Configs

| Control | Flag | Default | Details |
| --- | --- | --- | --- |
| Menu Toggle | `menu_key` | `RightShift` (or Build `ToggleKey`) | Keybind |
| UI Scale | `ui_scale` | `100` | Slider 80–110, `%` |
| Accent color | `accent` | Current accent | Color picker |
| Notifications | `ui_notifications` | Current notifications state | Toggle |

#### Scripts

| Control | Flag | Default | Details |
| --- | --- | --- | --- |
| Script name | `script_name` | `"example"` | Textbox |
| Console output | `script_console` | `true` | Toggle |
| Toggle console | `console_key` | `F9` | Keybind |
| Verbose callbacks | `verbose_callbacks` | `false` | Toggle |

### 15.5 Demo Buttons and Placeholders

The starter interface includes actions that are intentionally placeholders:

- Reset combat flags sets a set of flags back to defaults.
- Refresh player cache, Join community, Rejoin server, Run selected script, Open scripts folder, and similar buttons show informational notifications.
- Save current position / Return to waypoint use the local character's `HumanoidRootPart` for a real session-only waypoint demo.
- Copy current flags uses `setclipboard` when the executor provides it.
- Print current flags encodes flags with `HttpService:JSONEncode` and prints to the developer console.
- Minimize to launcher and Reset window position operate on the window.
- Send test notification demonstrates the toast stack.
- Accent color and Notifications update the actual window behavior.

The waypoint buttons are the only demo actions that touch the character. They store and restore a CFrame for the current session and do not implement any broader movement system.

### 15.6 Window Flag Synchronization

The starter interface wraps four flag setters so programmatic changes and loaded configs update the window:

```lua
attachFlagApply("ui_notifications", function(value)
    Window:SetNotifications(value ~= false)
end)

attachFlagApply("ui_scale", function(value)
    Window:SetScale((tonumber(value) or 100) / 100)
end)

attachFlagApply("menu_key", function(value)
    if value ~= nil then
        Window:SetToggleKey(value)
    end
end)

attachFlagApply("accent", function(value)
    if typeof(value) == "Color3" then
        Window:SetAccent(value)
        Library.Theme.Accent = value
    end
end)
```

This is why loading a config restores accent, notifications, scale, and menu key behavior, not only the visible controls.

### 15.7 Startup Notification

After the interface is built, the demo waits 0.9 seconds and shows:

> KepAroya loaded — Press RightShift to hide or reopen the menu.

The key name is read from the actual toggle key, so a custom key is reflected in the toast.

---

## 16. Executor Compatibility

### 16.1 Required Runtime

The core UI expects a standard Roblox client environment with:

- `task.spawn`, `task.defer`, `task.delay`
- `TweenService`
- `UserInputService`
- `RunService`
- `Players`
- `ContentProvider`
- `GuiService`
- `HttpService` (only for the demo config/flag JSON features)

Roblox provides all of these. Executors generally do as well.

### 16.2 Optional Executor APIs

| API | Used For | Behavior When Missing |
| --- | --- | --- |
| `gethui` | Preferred GUI parent | Falls back to `PlayerGui`. |
| `getcustomasset` + `writefile` | Caching HTTP logos | Remote logo is skipped; monogram stays. |
| `writefile`, `readfile`, `makefolder`, `isfolder` | Config files | Configs use a session-only memory table. |
| `isfile` | Config existence check | Load assumes the path exists. |
| `delfile` | Deleting config files | Delete reports that file deletion is unavailable. |
| `listfiles` | Listing config files | Lists only memory configs. |
| `setclipboard` | Demo "Copy current flags" button | Shows a warning notification. |
| `getgenv` | Shared environment and bundle globals | Falls back to `_G`. |

### 16.3 Global Fallbacks

`UIMainTab` can find the library through:

```lua
getgenv().KepAroyaLibrary = Library
```

or:

```lua
getgenv().KepAroyaUI = {
    Library = Library,
    UIMainTab = UIMainTab,
}
```

The bundle sets both `getgenv().KepAroyaWindow` and `getgenv().KepAroyaUI.Library`, plus `_G` mirrors, so `UIMainTab` can resolve its library when loaded through the bundle.

### 16.4 Studio Differences

- Remote HTTP logos need executor file APIs; plain Studio will show the monogram.
- `loadstring` is not normally available in Studio; use the ModuleScript path.
- `gethui` is not available; pass `PlayerGui`.
- Config file APIs are not available; configs use the memory fallback.
- Font assets may fall back if the asset is not available to the place.
- The starter bundle is designed for executor clients, not for a published Roblox game.

### 16.5 Security and Privacy

- No analytics, telemetry, or hidden network calls are built in.
- The core UI does not modify the game state.
- The demo config system writes local JSON files through executor APIs.
- The optional logo feature downloads the URL you provide and caches it locally.
- The footer avatar uses Roblox's official thumbnail API.
- Your callbacks run in the executor environment with your privileges. Treat input and remote data carefully.
- Use the library in accordance with the rules of the game and platform you are using it with.

---

## 17. Lifecycle and Cleanup

### 17.1 Creation Flow

1. `Library.new` validates options and resolves the parent.
2. Creates the main ScreenGui and launcher ScreenGui.
3. Builds the root, window, sidebar, content, notifications, and launcher.
4. Applies accent targets.
5. Binds menu input and drag input.
6. Computes the initial scale.
7. Starts logo loading and the FPS loop.
8. Returns the Window.

### 17.2 Destroy

```lua
Window:Destroy()
```

`Destroy`:

- Sets `Destroyed = true`.
- Sets `IsOpen = false`.
- Disconnects connections registered through the library.
- Cancels tweens stored in the window's tween list.
- Destroys the main and launcher ScreenGuis.
- Clears tabs, flags, and notification records.

Calling it twice is safe. Do not use the window after destroying it.

### 17.3 Bundle Reload

The bundle handles reload for you:

1. Reads `getgenv().KepAroyaWindow`.
2. Calls `Destroy` on the previous window if possible.
3. Searches the GUI parent for `KepAroyaUI` and `KepAroyaUILauncher` and destroys leftovers.
4. Builds a fresh window.

This is why re-running the loader does not stack duplicate menus.

### 17.4 Modular Reload Pattern

```lua
local previous = _G.KepAroyaWindow
if previous and previous.Destroy then
    previous:Destroy()
end

local Window = UIMainTab.Build({ ... })
_G.KepAroyaWindow = Window
```

### 17.5 Multiple Windows

The library can create more than one window if you call `Library.new` multiple times, but the bundle only tracks the latest window. Multiple instances share the global theme defaults and can overlap input regions. For normal use, keep one window and destroy it before rebuilding.

---

## 18. Performance

KepAroyaUI is built from Frames, TextLabels, TextButtons, UIGradients, UICorners, and UIStrokes. It does not use image icon packs or per-frame effect rendering.

Practical notes:

- The FPS counter runs every frame but updates text twice per second.
- Notifications are capped at four visible cards.
- Hidden tab pages are not rendered by the GUI.
- Search only changes visibility and section heights.
- Dropdown and color picker panels are inline and measured lazily.
- Each control creates a small number of instances. Hundreds of controls will increase draw calls and layout work.
- Keep drag callbacks on sliders and color pickers lightweight; they fire continuously.
- Call `Destroy` on unused windows, especially in reload loops.
- Avoid creating a new window every frame or on every remote event.

If you need a very large feature set, split it across tabs and hide sections by default. Use compact rows and avoid unnecessary descriptions in large lists.

---

## 19. Recipes

### 19.1 Add a Feature End-to-End

```lua
local Visuals = Window:CreateTab({
    Name = "Visuals",
    Subtitle = "Your modules",
    Icon = "visuals",
})

local ESP = Visuals:CreateSection({
    Name = "Player ESP",
    Column = 1,
})

ESP:AddToggle({
    Name = "Enabled",
    Description = "Draw your own ESP overlay.",
    Default = false,
    Flag = "my_esp_enabled",
    Callback = function(value)
        if value then
            startESP()
        else
            stopESP()
        end
    end,
})

ESP:AddSlider({
    Name = "Distance",
    Min = 50,
    Max = 2000,
    Step = 10,
    Default = 500,
    Suffix = "m",
    Flag = "my_esp_distance",
    Callback = function(value)
        setESPDistance(value)
    end,
})
```

### 19.2 Read Flags in a Loop

```lua
task.spawn(function()
    while _G.KepAroyaWindow and not _G.KepAroyaWindow.Destroyed do
        local enabled = _G.KepAroyaWindow:GetFlag("my_esp_enabled")
        local distance = _G.KepAroyaWindow:GetFlag("my_esp_distance")
        updateESP(enabled, distance)
        task.wait(0.1)
    end
end)
```

### 19.3 Rebrand the Starter Interface

Edit the `Library.new` call in `UIMainTab.lua`:

```lua
local Window = Library.new({
    Title = "Your Name",
    Subtitle = "Your subtitle",
    Logo = "rbxassetid://YOUR_LOGO_ID",
    ToggleKey = Enum.KeyCode.RightShift,
})
```

The bundle uses the edited `UIMainTab.lua`, so rebuild it after the change.

### 19.4 Dynamic Dropdown Options

```lua
local modes = Section:AddDropdown({
    Name = "Mode",
    Options = { "A", "B" },
    Default = "A",
    Flag = "mode",
})

modes:SetOptions({ "A", "B", "C", "D" })
```

If a single selection no longer exists, it is cleared. If a multi selection contains removed values, only the remaining values stay selected.

### 19.5 Programmatic Control

```lua
local toggle = Section:AddToggle({
    Name = "Enabled",
    Default = false,
    Flag = "feature_enabled",
})

toggle:Set(true)
print(toggle:Get())
print(Window:GetFlag("feature_enabled"))
```

To apply without firing the callback:

```lua
toggle:Set(false, true)
```

### 19.6 Resync After a Config Load

```lua
Window:LoadFlags(savedFlags)
Window:SelectTab("Visuals")
syncAllModules(Window:GetFlags())
```

Or wrap a specific flag setter as shown in [Flags and Runtime State](#9-flags-and-runtime-state).

### 19.7 Custom Notification

```lua
Window:Notify({
    Title = "Custom color",
    Text = "This toast uses a purple accent.",
    Type = "info",
    Color = Color3.fromRGB(160, 100, 255),
    Duration = 5,
})
```

### 19.8 Change Accent at Runtime

```lua
Window:SetAccent(Color3.fromRGB(128, 90, 255))
Library.Theme.Accent = Color3.fromRGB(128, 90, 255)
```

The first call updates existing controls. The second keeps future components on the same accent when they read the theme.

### 19.9 Disable Notifications

```lua
Window:SetNotifications(false)
```

The bound toggle updates silently. Existing cards are not removed retroactively; they remain until dismissed or expired. New `Notify` calls return `nil`.

### 19.10 Add a Collapsed Section

```lua
local Advanced = Tab:CreateSection({
    Name = "Advanced",
    Column = 2,
    Collapsed = true,
})
```

### 19.11 Use a String Menu Key

```lua
Window:SetToggleKey("F2")
```

Invalid names disable the key:

```lua
Window:SetToggleKey("NotAKey")
```

---

## 20. Troubleshooting

| Symptom | Likely Cause | Fix |
| --- | --- | --- |
| `KepAroyaUI must be created on the client` | No LocalPlayer and no `Parent` passed | Pass `Parent = PlayerGui` or run on the client. |
| `KepAroyaUI library not found` | `UIMainTab` cannot resolve the library | Pass `Library = Library` to `UIMainTab.Build` or set `getgenv().KepAroyaLibrary`. |
| Window does not appear | Wrong parent, hidden GUI, or low display order | Use `PlayerGui`, check `DisplayOrder`, and verify `gethui()` behavior. |
| `X` does not close the UI | By design, `X` minimizes | Call `Window:Destroy()` for permanent removal. |
| Logo shows `KA` instead of the image | Remote URL needs executor file APIs, or the asset failed | Use `rbxassetid://` / `rbxthumb://`, or provide the file APIs. |
| Font looks wrong | Custom font asset unavailable | The library falls back to Gotham; this is expected. |
| Text looks soft or blurry | A parent GUI or executor overlay may be scaling it | Remove external blur/CanvasGroup wrappers; use the built-in scale. |
| Config does not persist | Executor lacks file APIs | Expected; configs fall back to memory for the session. |
| Config delete fails | `delfile` is missing | Use an executor with `delfile`, or delete the file manually. |
| Keybind toggle does nothing | Chat is focused (`gameProcessed`) or the key is invalid | Click the game, use a valid `Enum.KeyCode`, and check `SetToggleKey`. |
| Callback does not fire after loading a config | Config loads apply flags silently | Resync from `GetFlags` or wrap the flag setter. |
| Dropdown pushes content down | The menu is inline by design | Scroll the tab; place long dropdowns higher if needed. |
| A section disappears during search | It has no searchable controls and its name does not match | Search for the section name or a control name. |
| Notifications do not appear | Notifications disabled or window destroyed | Call `SetNotifications(true)` and verify the window exists. |
| Duplicate windows after reload | Old window not destroyed | Use the bundle cleanup or call `Destroy` before rebuilding. |
| Window is off-screen | Dragged outside the viewport | `Window:ResetPosition()`. |
| Loaded keybind is a string | Config serialization stores Enum names | Normalize with `Enum.KeyCode[value]`. |
| Accent changed only partly | Some controls cached theme colors | Use `Window:SetAccent` and update `Library.Theme.Accent` for future controls. |

---

## 21. FAQ

**Is KepAroyaUI plug-and-play?**  
Yes for the interface. No for game behavior. The starter tabs expose flags; you connect those flags to your own modules.

**Does it work in Studio?**  
Yes with the modular ModuleScript setup. Remote logos and executor file APIs are unavailable in plain Studio, so the monogram and memory configs are used.

**Does it work on mobile?**  
Touch input is supported for dragging, sliders, dropdowns, color picking, and buttons. The window auto-scales. There is no dedicated mobile layout.

**Does it support gamepads?**  
Not explicitly. Keyboard, mouse, and touch are the supported input paths.

**Can I change the title and subtitle?**  
Yes when using `Library.new`. `UIMainTab.Build` hardcodes **KepAroya** / **Beta Script**; edit its `Library.new` call or build your own tabs.

**Can I add or remove tabs?**  
Yes. Create tabs with `Window:CreateTab`; remove them by not creating them or by managing the tab objects yourself. The bundle expects the `UIMainTab` starter layout.

**Can I save configs from my own code?**  
The config helpers are local to `UIMainTab.Build`. Use `Window:GetFlags()` / `LoadFlags` with your own JSON or wrap the demo functions. The library does not expose a public save/load method.

**Are configs saved automatically?**  
No. Use the Configs tab or your own timer/event to call the save path.

**Why does the close button minimize?**  
It keeps the UI one click or keypress away. Use `Destroy` when you actually want to remove it.

**Is there a watermark or badge?**  
The shipped interface has no watermark or badge. The sidebar shows the title, subtitle, logo/monogram, user card, FPS, and the live status line.

**Does it use external icon packs?**  
No. Tab and chrome icons are drawn from Frames and TextLabels.

**Does it collect data?**  
No analytics or telemetry are built in. The only network activity is the optional logo URL you provide and the optional Roblox avatar thumbnail call.

**Can I use it in a published game?**  
That depends on the game's rules and your executor environment. The library is a client UI and does not grant permission to modify a game.

**Can I run two windows?**  
Technically yes with multiple `Library.new` calls, but the bundle tracks only the latest. One window is recommended.

**Does destroying the window delete config files?**  
No. Config files are independent of the GUI lifecycle.

**Why are the Lua files comment-free?**  
The project keeps documentation in this README and keeps shipped code clean. Comments were intentionally removed from the library, starter interface, example, and bundle.

---

## 22. Design Notes and License

### 22.1 Design Direction

- Calm dark surface, electric blue accent, crisp thin strokes.
- Rounded geometry without an outer shadow.
- Dense but readable two-column layout.
- Clear hierarchy: sidebar navigation, page title/subtitle, section cards, row labels, muted descriptions.
- Motion used for orientation, not decoration: tab slides, menu expansion, toggles, hover states.
- No CanvasGroup or blur effects; text remains sharp.
- The sidebar and window are rounded separately so both left corners stay clean.
- The launcher is compact and centered, with only the logo, title, and FPS.

### 22.2 Assets

- Icons are drawn locally with Frames and TextLabels.
- The font is loaded from the Roblox asset ID `12188570269`.
- The default demo logo is a remote graffiti image URL. Replace it with your own asset for production.
- No third-party UI code, icon pack, or image library is required.

### 22.3 License

No license file is included in this folder. Before distributing the interface, add a license that matches your project. The documentation, code, and branding should be reviewed and licensed by the project owner.

### 22.4 Maintenance

- Edit `KepAroyaUI.lua` for core behavior.
- Edit `UIMainTab.lua` for the starter tabs and demo wiring.
- Rebuild `KepAroya.lua` after either change.
- Keep the README updated when behavior changes.
- Run syntax and smoke tests after edits if you have them.

---

## 23. API Cheat Sheet

### Constructors

```lua
local Library = require(path)
local Window = Library.new(options)

local Tab = Window:CreateTab({ Name = "...", Subtitle = "...", Icon = "utility" })
local Section = Tab:CreateSection({ Name = "...", Column = 1, Collapsed = false })
```

### Window

```lua
Window:SelectTab("Combat")
Window:GetTab("Combat")
Window:Notify({ Title = "...", Text = "...", Type = "success", Duration = 3 })
Window:SetAccent(Color3.fromRGB(62, 156, 255))
Window:SetNotifications(true)
Window:BindNotifications(toggle)
Window:SetToggleKey(Enum.KeyCode.RightShift)
Window:SetScale(1)
Window:ResetPosition()
Window:SetStatus("Ready", Color3.fromRGB(52, 211, 153))
Window:Toggle()
Window:Minimize()
Window:Restore()
Window:GetFlag("name")
Window:SetFlag("name", value)
Window:GetFlags()
Window:LoadFlags(data)
Window:Destroy()
```

### Sections

```lua
Section:AddToggle(config)
Section:AddSlider(config)
Section:AddDropdown(config)
Section:AddTextbox(config)
Section:AddKeybind(config)
Section:AddButton(config)
Section:AddColorPicker(config)
Section:AddLabel(text)
Section:AddParagraph({ Title = "...", Content = "..." })
Section:AddDivider()
Section:SetCollapsed(true)
Section:RefreshHeight()
```

### Controls

```lua
toggle:Get()
toggle:Set(value, silent)

slider:Get()
slider:Set(value, silent)

dropdown:Get()
dropdown:Set(value, silent)
dropdown:SetOptions(options)
dropdown:Expand()
dropdown:Collapse()

textbox:Get()
textbox:Set(value)

keybind:Get()
keybind:Set(value)

button:SetText(text)

picker:Get()
picker:Set(color, silent)
picker:Collapse()
```

### Flag Shortcuts

```lua
local enabled = Window:GetFlag("feature_enabled")
Window:SetFlag("feature_enabled", true)

local snapshot = Window:GetFlags()
Window:LoadFlags(snapshot)
```

### Standard Callback Shape

```lua
Callback = function(value)
    handleValue(value)
end
```

The callback value is a boolean, number, string, array, Color3, or Enum.KeyCode depending on the control.

### Documentation Contract

This README is the reference for the current build. The shipped Lua files are intentionally free of comments. If behavior and documentation disagree, inspect the source of truth in `KepAroyaUI.lua` and `UIMainTab.lua`, then update both the code and this document.
