local UIMainTab = {}

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local CONFIG_DIR = "KepAroya/configs"

local function resolveLibrary()
    local environment = _G
    if type(getgenv) == "function" then
        local envOk, envValue = pcall(getgenv)
        if envOk and type(envValue) == "table" then
            environment = envValue
        end
    end

    local globalLibrary = environment.KepAroyaLibrary
    if type(globalLibrary) == "table" and type(globalLibrary.new) == "function" then
        return globalLibrary
    end

    local container = environment.KepAroyaUI
    if type(container) == "table"
        and type(container.Library) == "table"
        and type(container.Library.new) == "function" then
        return container.Library
    end

    local ok, result = pcall(function()
        if not script or not script.Parent then
            return nil
        end
        local module = script.Parent:FindFirstChild("KepAroyaUI") or script.Parent
        return require(module)
    end)
    if ok and type(result) == "table" then
        return result
    end
    return nil
end

local function grabGlobal(name)
    local environment = _G
    if type(getgenv) == "function" then
        local envOk, envValue = pcall(getgenv)
        if envOk and type(envValue) == "table" then
            environment = envValue
        end
    end
    local value = environment and environment[name] or nil
    if type(value) ~= "function" then
        value = rawget(_G, name)
    end
    if type(value) == "function" then
        return value
    end
    return nil
end

local function clamp(value, minimum, maximum)
    if value < minimum then
        return minimum
    elseif value > maximum then
        return maximum
    end
    return value
end

local function sanitizeConfigName(name)
    name = tostring(name or "")
    name = string.gsub(name, "[^%w_%-%s]", "")
    name = string.gsub(name, "^%s+", "")
    name = string.gsub(name, "%s+$", "")
    if name == "" then
        name = "default"
    end
    return string.sub(name, 1, 32)
end

local function serializeValue(value)
    local kind = typeof(value)
    if kind == "Color3" then
        return {
            __type = "Color3",
            r = value.R,
            g = value.G,
            b = value.B,
        }
    elseif kind == "EnumItem" then
        return value.Name
    elseif type(value) == "table" then
        local output = {}
        for key, entry in pairs(value) do
            output[key] = serializeValue(entry)
        end
        return output
    end
    return value
end

local function deserializeValue(value)
    if type(value) ~= "table" then
        return value
    end

    if value.__type == "Color3" then
        return Color3.new(
            clamp(tonumber(value.r) or 0, 0, 1),
            clamp(tonumber(value.g) or 0, 0, 1),
            clamp(tonumber(value.b) or 0, 0, 1)
        )
    end

    local output = {}
    for key, entry in pairs(value) do
        output[key] = deserializeValue(entry)
    end
    return output
end

function UIMainTab.Build(options)
    options = options or {}

    local Library = options.Library or resolveLibrary()
    if not Library then
        error("KepAroyaUI library not found. Pass Library = <library module> to UIMainTab.Build.")
    end

    local Window = Library.new({
        Title = "KepAroya",
        Subtitle = "Beta Script",
        Logo = options.Logo or "https://i.postimg.cc/XYkTs39g/Logo-graffiti-KA-xanh-dien-neon.png",
        ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
        User = options.User,
        Parent = options.Parent,
        Accent = options.Accent,
        Notifications = options.Notifications,
        DisplayOrder = options.DisplayOrder,
    })

    local writeFile = grabGlobal("writefile")
    local readFile = grabGlobal("readfile")
    local makeFolder = grabGlobal("makefolder")
    local isFolder = grabGlobal("isfolder")
    local isFile = grabGlobal("isfile")
    local deleteFile = grabGlobal("delfile")
    local listFiles = grabGlobal("listfiles")
    local hasFileAccess = writeFile ~= nil
        and readFile ~= nil
        and makeFolder ~= nil
        and isFolder ~= nil

    local memoryConfigs = {}

    local function ensureConfigFolder()
        if not hasFileAccess then
            return false
        end
        return pcall(function()
            if not isFolder("KepAroya") then
                makeFolder("KepAroya")
            end
            if not isFolder(CONFIG_DIR) then
                makeFolder(CONFIG_DIR)
            end
        end)
    end

    local function configPath(name)
        return CONFIG_DIR .. "/" .. name .. ".json"
    end

    local function listConfigs()
        local names = {}
        local seen = {}

        if hasFileAccess and listFiles and ensureConfigFolder() then
            local ok, files = pcall(listFiles, CONFIG_DIR)
            if ok and type(files) == "table" then
                for _, fullPath in ipairs(files) do
                    local name = string.match(tostring(fullPath), "([^/\\]+)%.json$")
                    if name and not seen[name] then
                        seen[name] = true
                        table.insert(names, name)
                    end
                end
            end
        end

        for name in pairs(memoryConfigs) do
            if not seen[name] then
                seen[name] = true
                table.insert(names, name)
            end
        end

        table.sort(names)
        return names
    end

    local function applyWindowSettings()
        local accent = Window:GetFlag("accent")
        if typeof(accent) == "Color3" then
            Window:SetAccent(accent)
            Library.Theme.Accent = accent
        end
        Window:SetNotifications(Window:GetFlag("ui_notifications") ~= false)
        Window:SetScale((tonumber(Window:GetFlag("ui_scale")) or 100) / 100)

        local menuKey = Window:GetFlag("menu_key")
        if menuKey ~= nil then
            Window:SetToggleKey(menuKey)
        end
    end

    local function saveConfig(name)
        name = sanitizeConfigName(name)
        local ok, encoded = pcall(function()
            return HttpService:JSONEncode(serializeValue(Window:GetFlags()))
        end)
        if not ok or type(encoded) ~= "string" then
            return false, "The current flags could not be encoded."
        end

        if hasFileAccess and ensureConfigFolder() then
            local writeOk = pcall(writeFile, configPath(name), encoded)
            if writeOk then
                return true, "Saved to " .. configPath(name) .. ".", name
            end
        end

        memoryConfigs[name] = Window:GetFlags()
        return true, "File access is unavailable, so this config lasts for the session.", name
    end

    local function loadConfig(name)
        name = sanitizeConfigName(name)
        local data = nil

        if hasFileAccess and ensureConfigFolder() then
            local path = configPath(name)
            local exists = true
            if isFile then
                exists = isFile(path)
            end
            if exists then
                local readOk, content = pcall(readFile, path)
                if readOk and type(content) == "string" and content ~= "" then
                    local decodeOk, decoded = pcall(function()
                        return HttpService:JSONDecode(content)
                    end)
                    if decodeOk and type(decoded) == "table" then
                        data = deserializeValue(decoded)
                    end
                end
            end
        end

        if not data and memoryConfigs[name] then
            data = memoryConfigs[name]
        end
        if not data then
            return false, "No config named \"" .. name .. "\" was found."
        end

        Window:LoadFlags(data)
        applyWindowSettings()
        return true, "Loaded config \"" .. name .. "\".", name
    end

    local function removeConfig(name)
        name = sanitizeConfigName(name)
        local removed = false

        if hasFileAccess and ensureConfigFolder() then
            local path = configPath(name)
            local exists = false
            if isFile then
                exists = isFile(path)
            end
            if exists then
                if not deleteFile then
                    return false, "This executor cannot delete files."
                end
                local deleteOk = pcall(deleteFile, path)
                removed = deleteOk or removed
            end
        end

        if memoryConfigs[name] then
            memoryConfigs[name] = nil
            removed = true
        end

        if removed then
            return true, "Deleted config \"" .. name .. "\"."
        end
        return false, "No config named \"" .. name .. "\" was found."
    end

    local combat = Window:CreateTab({
        Name = "Combat",
        Subtitle = "Aim, targeting & weapon helpers",
        Icon = "combat",
    })

    local function announceToggle(name)
        return function(value)
            Window:Notify({
                Title = name,
                Text = value and "Enabled for this session." or "Disabled.",
                Type = value and "success" or "info",
                Duration = 2,
            })
        end
    end

    local aim = combat:CreateSection({ Name = "Aim Assist", Column = 1 })
    aim:AddToggle({
        Name = "Master Switch",
        Description = "Enable the aim assist module.",
        Default = false,
        Flag = "aim_enabled",
        Callback = announceToggle("Aim Assist"),
    })
    aim:AddDropdown({
        Name = "Aim Part",
        Options = { "Head", "Torso", "Nearest" },
        Descriptions = {
            Head = "Lock onto the head hitbox.",
            Torso = "Steadier aim on the torso.",
            Nearest = "Use whichever part is closest.",
        },
        Default = "Head",
        Flag = "aim_part",
    })
    aim:AddSlider({
        Name = "Smoothness",
        Min = 1,
        Max = 100,
        Default = 32,
        Suffix = "%",
        Flag = "aim_smooth",
    })
    aim:AddSlider({
        Name = "Field of View",
        Min = 10,
        Max = 360,
        Default = 120,
        Suffix = "°",
        Flag = "aim_fov",
    })
    aim:AddToggle({
        Name = "Team Check",
        Description = "Skip players on your own team.",
        Default = true,
        Flag = "aim_team",
    })
    aim:AddToggle({
        Name = "Visible Check",
        Description = "Only target characters in view.",
        Default = true,
        Flag = "aim_visible",
    })

    local targeting = combat:CreateSection({ Name = "Targeting", Column = 2 })
    targeting:AddToggle({
        Name = "Silent Aim",
        Description = "Redirect shots silently.",
        Default = false,
        Flag = "silent_enabled",
        Callback = announceToggle("Silent Aim"),
    })
    targeting:AddSlider({
        Name = "Hit Chance",
        Min = 0,
        Max = 100,
        Default = 80,
        Suffix = "%",
        Flag = "silent_hit",
    })
    targeting:AddSlider({
        Name = "Prediction",
        Min = 0,
        Max = 0.35,
        Step = 0.01,
        Default = 0.12,
        Suffix = "s",
        Flag = "silent_prediction",
    })
    targeting:AddDropdown({
        Name = "Target Mode",
        Options = { "Cursor", "Lowest Health", "Nearest" },
        Default = "Cursor",
        Flag = "silent_mode",
    })
    targeting:AddKeybind({
        Name = "Aim Key",
        Default = Enum.KeyCode.Q,
        Flag = "aim_key",
    })

    local weapon = combat:CreateSection({ Name = "Weapon", Column = 1 })
    weapon:AddToggle({
        Name = "No Recoil",
        Default = true,
        Flag = "weapon_recoil",
        Callback = announceToggle("No Recoil"),
    })
    weapon:AddToggle({
        Name = "Auto Reload",
        Default = true,
        Flag = "weapon_reload",
    })
    weapon:AddSlider({
        Name = "Fire Rate",
        Min = 1,
        Max = 20,
        Default = 8,
        Suffix = " rps",
        Flag = "weapon_firerate",
    })
    weapon:AddParagraph({
        Title = "Generic by design",
        Content = "Every value is exposed as a flag so you can connect it to whichever weapon system your game uses.",
    })

    local feedback = combat:CreateSection({ Name = "Feedback", Column = 2 })
    feedback:AddDropdown({
        Name = "Hit Markers",
        Options = { "Visual", "Sound", "Damage", "Kill Feed" },
        Default = { "Visual", "Damage" },
        Multi = true,
        Placeholder = "Choose markers",
        Flag = "hit_markers",
    })
    feedback:AddKeybind({
        Name = "Panic Key",
        Default = Enum.KeyCode.Delete,
        Flag = "panic_key",
    })
    feedback:AddLabel("The panic key is a placeholder. Bind it to your own emergency stop.")
    feedback:AddButton({
        Name = "Reset combat flags",
        Callback = function()
            Window:SetFlag("aim_enabled", false)
            Window:SetFlag("aim_part", "Head")
            Window:SetFlag("aim_smooth", 32)
            Window:SetFlag("aim_fov", 120)
            Window:SetFlag("aim_team", true)
            Window:SetFlag("aim_visible", true)
            Window:SetFlag("silent_enabled", false)
            Window:SetFlag("silent_hit", 80)
            Window:SetFlag("silent_prediction", 0.12)
            Window:SetFlag("silent_mode", "Cursor")
            Window:SetFlag("weapon_recoil", true)
            Window:SetFlag("weapon_reload", true)
            Window:SetFlag("weapon_firerate", 8)
            Window:SetFlag("hit_markers", { "Visual", "Damage" })
            Window:Notify({
                Title = "Combat reset",
                Text = "Combat flags are back to their defaults.",
                Type = "success",
                Duration = 2.5,
            })
        end,
    })

    local visuals = Window:CreateTab({
        Name = "Visuals",
        Subtitle = "Player ESP, world & crosshair",
        Icon = "visuals",
    })

    local esp = visuals:CreateSection({ Name = "Player ESP", Column = 1 })
    esp:AddToggle({
        Name = "Enabled",
        Description = "Draw an overlay around players.",
        Default = true,
        Flag = "esp_enabled",
        Callback = announceToggle("Player ESP"),
    })
    esp:AddDropdown({
        Name = "Elements",
        Options = { "Box", "Name", "Health", "Distance", "Tracer" },
        Default = { "Box", "Name", "Health" },
        Multi = true,
        Placeholder = "ESP elements",
        Flag = "esp_elements",
    })
    esp:AddSlider({
        Name = "Max Distance",
        Min = 50,
        Max = 2000,
        Step = 10,
        Default = 500,
        Suffix = "m",
        Flag = "esp_distance",
    })
    esp:AddToggle({
        Name = "Team Colors",
        Description = "Use the player's team color.",
        Default = true,
        Flag = "esp_team",
    })
    esp:AddButton({
        Name = "Refresh player cache",
        Callback = function()
            Window:Notify({
                Title = "Cache refreshed",
                Text = "The next ESP frame will rebuild the player list.",
                Type = "success",
                Duration = 2.4,
            })
        end,
    })

    local world = visuals:CreateSection({ Name = "World", Column = 2 })
    world:AddToggle({
        Name = "Full Bright",
        Default = false,
        Flag = "world_bright",
        Callback = announceToggle("Full Bright"),
    })
    world:AddToggle({
        Name = "Remove Fog",
        Default = false,
        Flag = "world_fog",
    })
    world:AddSlider({
        Name = "Ambient",
        Min = 0,
        Max = 100,
        Default = 60,
        Suffix = "%",
        Flag = "world_ambient",
    })
    world:AddDropdown({
        Name = "Time of Day",
        Options = { "Default", "Dawn", "Noon", "Dusk", "Night" },
        Default = "Default",
        Flag = "world_time",
    })

    local crosshair = visuals:CreateSection({ Name = "Crosshair", Column = 1 })
    crosshair:AddToggle({
        Name = "Custom Crosshair",
        Default = false,
        Flag = "crosshair_enabled",
        Callback = announceToggle("Crosshair"),
    })
    crosshair:AddDropdown({
        Name = "Style",
        Options = { "Cross", "Dot", "Circle", "T-Shape" },
        Default = "Cross",
        Flag = "crosshair_style",
    })
    crosshair:AddSlider({
        Name = "Size",
        Min = 2,
        Max = 20,
        Default = 6,
        Suffix = "px",
        Flag = "crosshair_size",
    })
    crosshair:AddColorPicker({
        Name = "Color",
        Default = Color3.fromRGB(62, 156, 255),
        Flag = "crosshair_color",
    })
    crosshair:AddToggle({
        Name = "Center Dot",
        Default = true,
        Flag = "crosshair_dot",
    })

    local movement = Window:CreateTab({
        Name = "Movement",
        Subtitle = "Character, travel & camera",
        Icon = "movement",
    })

    local character = movement:CreateSection({ Name = "Character", Column = 1 })
    character:AddSlider({
        Name = "Walk Speed",
        Min = 8,
        Max = 100,
        Default = 16,
        Flag = "move_speed",
    })
    character:AddSlider({
        Name = "Jump Power",
        Min = 50,
        Max = 200,
        Default = 50,
        Flag = "move_jump",
    })
    character:AddToggle({
        Name = "Infinite Jump",
        Default = false,
        Flag = "move_infinite_jump",
        Callback = announceToggle("Infinite Jump"),
    })
    character:AddToggle({
        Name = "No Clip",
        Default = false,
        Flag = "move_noclip",
        Callback = announceToggle("No Clip"),
    })

    local travel = movement:CreateSection({ Name = "Travel", Column = 2 })
    travel:AddToggle({
        Name = "Fly",
        Default = false,
        Flag = "fly_enabled",
        Callback = announceToggle("Fly"),
    })
    travel:AddSlider({
        Name = "Fly Speed",
        Min = 10,
        Max = 200,
        Default = 60,
        Flag = "fly_speed",
    })
    travel:AddLabel("Waypoints stay in memory for this session only.")

    local waypoint = nil
    travel:AddButton({
        Name = "Save current position",
        Callback = function()
            local localPlayer = Players.LocalPlayer
            local characterModel = localPlayer and localPlayer.Character
            local root = characterModel and characterModel:FindFirstChild("HumanoidRootPart")
            if root then
                waypoint = root.CFrame
                Window:Notify({
                    Title = "Waypoint saved",
                    Text = "Use the button below to return to this spot.",
                    Type = "success",
                    Duration = 2.2,
                })
            else
                Window:Notify({
                    Title = "No character",
                    Text = "Spawn in before saving a waypoint.",
                    Type = "error",
                    Duration = 2.5,
                })
            end
        end,
    })
    travel:AddButton({
        Name = "Return to waypoint",
        Callback = function()
            if not waypoint then
                Window:Notify({
                    Title = "No waypoint",
                    Text = "Save a position first.",
                    Type = "warning",
                    Duration = 2.5,
                })
                return
            end
            local localPlayer = Players.LocalPlayer
            local characterModel = localPlayer and localPlayer.Character
            local root = characterModel and characterModel:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = waypoint
                Window:Notify({
                    Title = "Waypoint reached",
                    Text = "Moved back to the saved position.",
                    Type = "success",
                    Duration = 2,
                })
            end
        end,
    })
    travel:AddButton({
        Name = "Clear waypoint",
        Callback = function()
            waypoint = nil
            Window:Notify({
                Title = "Waypoint cleared",
                Text = "The saved position was removed.",
                Type = "info",
                Duration = 2,
            })
        end,
    })

    local camera = movement:CreateSection({ Name = "Camera", Column = 1 })
    camera:AddSlider({
        Name = "Field of View",
        Min = 40,
        Max = 120,
        Default = 70,
        Suffix = "°",
        Flag = "camera_fov",
    })
    camera:AddToggle({
        Name = "Camera Shake",
        Default = true,
        Flag = "camera_shake",
    })
    camera:AddSlider({
        Name = "Sensitivity",
        Min = 0.1,
        Max = 2,
        Step = 0.05,
        Default = 1,
        Format = function(value)
            return string.format("%.2f", value)
        end,
        Flag = "camera_sensitivity",
    })

    local automation = movement:CreateSection({ Name = "Automation", Column = 2 })
    automation:AddToggle({
        Name = "Auto Clicker",
        Description = "Repeat clicks at the chosen rate.",
        Default = false,
        Flag = "auto_clicker",
        Callback = announceToggle("Auto Clicker"),
    })
    automation:AddSlider({
        Name = "Clicks / Second",
        Min = 1,
        Max = 25,
        Default = 10,
        Suffix = " cps",
        Flag = "auto_cps",
    })
    automation:AddToggle({
        Name = "Auto Sprint",
        Default = false,
        Flag = "auto_sprint",
    })
    automation:AddToggle({
        Name = "Anti AFK",
        Default = true,
        Flag = "anti_afk",
    })

    local utility = Window:CreateTab({
        Name = "Utility",
        Subtitle = "Automation, interface & extras",
        Icon = "utility",
    })

    local quick = utility:CreateSection({ Name = "Quick Actions", Column = 1 })
    quick:AddButton({
        Name = "Minimize to launcher",
        Callback = function()
            Window:Minimize()
        end,
    })
    quick:AddButton({
        Name = "Reset window position",
        Callback = function()
            Window:ResetPosition()
            Window:Notify({
                Title = "Position reset",
                Text = "The window is back in the center of the screen.",
                Type = "success",
                Duration = 2,
            })
        end,
    })
    quick:AddButton({
        Name = "Open configs tab",
        Callback = function()
            Window:SelectTab("Configs")
        end,
    })
    quick:AddButton({
        Name = "Send test notification",
        Accent = true,
        Callback = function()
            Window:Notify({
                Title = "Test notification",
                Text = "Everything is wired up. This toast will close itself.",
                Type = "success",
                Duration = 4,
            })
        end,
    })
    quick:AddParagraph({
        Title = "Tip",
        Content = "Use the menu key shown in the Interface section to hide or reopen the window.",
    })

    local interface = utility:CreateSection({ Name = "Interface", Column = 2 })
    interface:AddKeybind({
        Name = "Menu Toggle",
        Default = options.ToggleKey or Enum.KeyCode.RightShift,
        Flag = "menu_key",
        Callback = function(key)
            Window:SetToggleKey(key)
        end,
    })
    interface:AddSlider({
        Name = "UI Scale",
        Min = 80,
        Max = 110,
        Default = 100,
        Suffix = "%",
        Flag = "ui_scale",
        Callback = function(value)
            Window:SetScale(value / 100)
        end,
    })
    interface:AddParagraph({
        Title = "Search",
        Content = "Use the search icon in the header to filter features in the current tab.",
    })

    local extras = utility:CreateSection({ Name = "Extras", Column = 1 })
    local function copyText(text)
        local clipboard = grabGlobal("setclipboard")
        if clipboard then
            local ok = pcall(clipboard, text)
            if ok then
                Window:Notify({
                    Title = "Copied",
                    Text = "The text is on your clipboard.",
                    Type = "success",
                    Duration = 2,
                })
                return
            end
        end
        Window:Notify({
            Title = "Clipboard unavailable",
            Text = "This executor does not expose setclipboard.",
            Type = "warning",
            Duration = 2.5,
        })
    end
    extras:AddButton({
        Name = "Copy current flags",
        Callback = function()
            local ok, encoded = pcall(function()
                return HttpService:JSONEncode(serializeValue(Window:GetFlags()))
            end)
            if ok and encoded then
                copyText(encoded)
            else
                Window:Notify({
                    Title = "Copy failed",
                    Text = "The flags could not be encoded.",
                    Type = "error",
                    Duration = 2.5,
                })
            end
        end,
    })
    extras:AddButton({
        Name = "Join community",
        Callback = function()
            Window:Notify({
                Title = "Community",
                Text = "Drop your invite link here when the release page is ready.",
                Type = "info",
                Duration = 3,
            })
        end,
    })
    extras:AddButton({
        Name = "Rejoin server",
        Callback = function()
            Window:Notify({
                Title = "Rejoin",
                Text = "Hook this button to TeleportService when you ship.",
                Type = "info",
                Duration = 3,
            })
        end,
    })
    extras:AddParagraph({
        Title = "Multi-game build",
        Content = "No watermarks, no locked sections. Customise it for any game.",
    })

    local configs = Window:CreateTab({
        Name = "Configs",
        Subtitle = "Save, load & manage your setup",
        Icon = "configs",
    })

    local configuration = configs:CreateSection({ Name = "Configuration", Column = 1 })
    local nameBox = configuration:AddTextbox({
        Name = "Config name",
        Placeholder = "default",
        Default = "default",
    })

    local configDropdown = configuration:AddDropdown({
        Name = "Saved configs",
        Options = listConfigs(),
        Placeholder = "No configs yet",
    })

    local refreshConfigs

    configuration:AddButton({
        Name = "Save config",
        Accent = true,
        Callback = function()
            local name = nameBox:Get()
            if name == "" then
                name = configDropdown:Get() or "default"
            end
            name = sanitizeConfigName(name)
            local ok, message = saveConfig(name)
            nameBox:Set(name)
            refreshConfigs()
            if ok then
                configDropdown:Set(name, true)
                Window:Notify({
                    Title = "Config saved",
                    Text = message,
                    Type = "success",
                    Duration = 3,
                })
            else
                Window:Notify({
                    Title = "Save failed",
                    Text = message,
                    Type = "error",
                    Duration = 3,
                })
            end
        end,
    })

    configuration:AddButton({
        Name = "Load config",
        Callback = function()
            local name = configDropdown:Get() or nameBox:Get()
            if not name or name == "" then
                Window:Notify({
                    Title = "No config selected",
                    Text = "Save a config first, then pick it from the list.",
                    Type = "warning",
                    Duration = 2.5,
                })
                return
            end
            local ok, message = loadConfig(name)
            if ok then
                nameBox:Set(name)
                Window:Notify({
                    Title = "Config loaded",
                    Text = message,
                    Type = "success",
                    Duration = 3,
                })
            else
                Window:Notify({
                    Title = "Load failed",
                    Text = message,
                    Type = "error",
                    Duration = 3,
                })
            end
        end,
    })

    configuration:AddButton({
        Name = "Delete config",
        Callback = function()
            local name = configDropdown:Get() or nameBox:Get()
            if not name or name == "" then
                return
            end
            local ok, message = removeConfig(name)
            refreshConfigs()
            Window:Notify({
                Title = ok and "Config deleted" or "Delete failed",
                Text = message,
                Type = ok and "success" or "error",
                Duration = 3,
            })
        end,
    })

    configuration:AddButton({
        Name = "Refresh list",
        Callback = function()
            refreshConfigs()
            Window:Notify({
                Title = "Config list refreshed",
                Text = "Found " .. tostring(#listConfigs()) .. " config(s).",
                Type = "info",
                Duration = 2,
            })
        end,
    })

    configuration:AddParagraph({
        Title = "Storage",
        Content = hasFileAccess
            and "Configs are stored in KepAroya/configs. Flags are saved as readable JSON."
            or "This executor has no file access, so configs only last until you close the game.",
    })

    refreshConfigs = function()
        configDropdown:SetOptions(listConfigs())
    end

    local appearance = configs:CreateSection({ Name = "Appearance", Column = 2 })
    local accentPicker = appearance:AddColorPicker({
        Name = "Accent color",
        Default = Window.Accent,
        Flag = "accent",
        Callback = function(color)
            Window:SetAccent(color)
            Library.Theme.Accent = color
        end,
    })
    Window:_onAccent(function(color)
        accentPicker:Set(color, true)
    end)

    local notificationsToggle = appearance:AddToggle({
        Name = "Notifications",
        Description = "Keep the toast stack enabled.",
        Default = Window.NotificationsEnabled,
        Flag = "ui_notifications",
        Callback = function(value)
            Window:SetNotifications(value)
        end,
    })
    Window:BindNotifications(notificationsToggle)

    appearance:AddDivider()
    appearance:AddParagraph({
        Title = "About",
        Content = "KepAroya is a multi-game interface. This beta build has no watermark.",
    })

    local scripts = Window:CreateTab({
        Name = "Scripts",
        Subtitle = "Local scripts & developer tools",
        Icon = "scripts",
    })

    local localScripts = scripts:CreateSection({ Name = "Local Scripts", Column = 1 })
    localScripts:AddTextbox({
        Name = "Script name",
        Placeholder = "example",
        Default = "example",
        Flag = "script_name",
    })
    localScripts:AddButton({
        Name = "Run selected script",
        Accent = true,
        Callback = function()
            Window:Notify({
                Title = "Loader hook",
                Text = "Attach your loader to this button before release.",
                Type = "warning",
                Duration = 3,
            })
        end,
    })
    localScripts:AddButton({
        Name = "Open scripts folder",
        Callback = function()
            Window:Notify({
                Title = "Scripts folder",
                Text = "Point this action at your local scripts directory.",
                Type = "info",
                Duration = 3,
            })
        end,
    })
    localScripts:AddToggle({
        Name = "Console output",
        Description = "Mirror loader messages to console.",
        Default = true,
        Flag = "script_console",
    })
    localScripts:AddLabel("The script library is intentionally empty — this tab is a shell for your own modules.")

    local developer = scripts:CreateSection({ Name = "Developer", Column = 2 })
    developer:AddKeybind({
        Name = "Toggle console",
        Default = Enum.KeyCode.F9,
        Flag = "console_key",
    })
    developer:AddButton({
        Name = "Print current flags",
        Callback = function()
            local ok, encoded = pcall(function()
                return HttpService:JSONEncode(serializeValue(Window:GetFlags()))
            end)
            if ok and encoded then
                print("[KepAroya] " .. encoded)
                Window:Notify({
                    Title = "Flags printed",
                    Text = "Output was written to the developer console.",
                    Type = "success",
                    Duration = 2.5,
                })
            end
        end,
    })
    developer:AddToggle({
        Name = "Verbose callbacks",
        Default = false,
        Flag = "verbose_callbacks",
    })
    developer:AddParagraph({
        Title = "Flags",
        Content = "Every named control is available through Window:GetFlag, SetFlag, GetFlags and LoadFlags.",
    })

    local thanks = scripts:CreateSection({ Name = "Notes", Column = 1 })
    thanks:AddParagraph({
        Title = "Built for multi-game use",
        Content = "No game-specific endpoints are baked in. Copy the folder into any project and wire the flags to your own modules.",
    })
    thanks:AddDivider()
    thanks:AddLabel("KepAroya · Beta Script")

    local function attachFlagApply(flag, apply)
        local entry = Window.Flags[flag]
        if not entry then
            return
        end
        local original = entry.set
        entry.set = function(value, silent)
            pcall(original, value, true)
            local ok, err = pcall(apply, value)
            if not ok then
                warn("[KepAroyaUI] flag apply failed: " .. tostring(err))
            end
        end
    end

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

    task.delay(0.9, function()
        if Window.Destroyed then
            return
        end
        local keyName = "RightShift"
        if Window.ToggleKey and Window.ToggleKey.Name then
            keyName = Window.ToggleKey.Name
        end
        Window:Notify({
            Title = "KepAroya loaded",
            Text = "Press " .. keyName .. " to hide or reopen the menu.",
            Type = "success",
            Duration = 5,
        })
    end)

    return Window
end

return UIMainTab
