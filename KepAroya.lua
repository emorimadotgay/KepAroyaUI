local LOGO_URL = "https://i.postimg.cc/XYkTs39g/Logo-graffiti-KA-xanh-dien-neon.png"
local WINDOW_NAME = "KepAroya [ Main ] - Beta Version"
local CONFIG_FOLDER = "KepAroya"

local TweenService = game:GetService("TweenService")

local function getEnvironment()
    if type(getgenv) == "function" then
        local ok, environment = pcall(getgenv)
        if ok and type(environment) == "table" then
            return environment
        end
    end
    return _G
end

local environment = getEnvironment()

local function getGlobal(name)
    local value = environment[name]
    if type(value) == "function" then
        return value
    end
    local ok, fallback = pcall(function()
        return _G[name]
    end)
    if ok and type(fallback) == "function" then
        return fallback
    end
    return nil
end

local function getGuiParents()
    local parents = {}
    local seen = {}

    local function add(parent)
        if parent and not seen[parent] then
            seen[parent] = true
            table.insert(parents, parent)
        end
    end

    local gethuiFunction = getGlobal("gethui")
    if gethuiFunction then
        local ok, parent = pcall(gethuiFunction)
        if ok then
            add(parent)
        end
    end

    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok then
        add(coreGui)
        local robloxGui = coreGui and coreGui:FindFirstChild("RobloxGui")
        add(robloxGui)
    end

    return parents
end

local function cleanupOldInterfaces()
    local oldWindow = environment.KepAroyaWindow
    if oldWindow and type(oldWindow.Destroy) == "function" then
        pcall(function()
            oldWindow:Destroy()
        end)
    end

    local oldLuna = environment.KepAroyaLuna
    if oldLuna and type(oldLuna.Destroy) == "function" then
        pcall(function()
            oldLuna:Destroy()
        end)
    end

    local oldNames = {
        ["Luna UI"] = true,
        ["Luna-Old"] = true,
        ["KepAroyaUI"] = true,
        ["KepAroyaUILauncher"] = true,
        ["KepAroyaToggle"] = true,
    }

    for _, parent in ipairs(getGuiParents()) do
        local ok, children = pcall(function()
            return parent:GetChildren()
        end)
        if ok then
            for _, child in ipairs(children) do
                if child:IsA("ScreenGui") and oldNames[child.Name] then
                    pcall(function()
                        child:Destroy()
                    end)
                end
            end
        end
    end
end

local function resolveLogo(url)
    if type(url) ~= "string" or url == "" then
        return nil
    end
    if string.match(url, "^rbxasset") or string.match(url, "^rbxthumb") then
        return url
    end
    if string.match(url, "^%d+$") then
        return "rbxassetid://" .. url
    end

    local getcustomasset = getGlobal("getcustomasset")
    local writefile = getGlobal("writefile")
    local isfile = getGlobal("isfile")
    local isfolder = getGlobal("isfolder")
    local makefolder = getGlobal("makefolder")
    local httpget = getGlobal("httpget")

    if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then
        return nil
    end

    local folder = "KepAroya"
    if type(makefolder) == "function" then
        local exists = false
        if type(isfolder) == "function" then
            local ok, result = pcall(isfolder, folder)
            exists = ok and result == true
        end
        if not exists then
            pcall(makefolder, folder)
        end
    end

    local hash = 5381
    for index = 1, #url do
        hash = (hash * 33 + string.byte(url, index)) % 2147483647
    end

    local path = folder .. "/logo_" .. tostring(hash) .. ".png"
    local exists = false
    if type(isfile) == "function" then
        local ok, result = pcall(isfile, path)
        exists = ok and result == true
    end

    if not exists then
        local body
        if type(game.HttpGet) == "function" then
            local ok, result = pcall(function()
                return game:HttpGet(url)
            end)
            if ok then
                body = result
            end
        end
        if type(body) ~= "string" and type(httpget) == "function" then
            local ok, result = pcall(httpget, url)
            if ok then
                body = result
            end
        end
        if type(body) ~= "string" or body == "" then
            return nil
        end
        local isPng = string.sub(body, 1, 8) == "\137PNG\r\n\26\n"
        local isJpeg = string.sub(body, 1, 3) == "\255\216\255"
        if not isPng and not isJpeg then
            return nil
        end
        local wrote = pcall(writefile, path, body)
        if not wrote then
            return nil
        end
    end

    local ok, asset = pcall(getcustomasset, path)
    if ok and type(asset) == "string" and asset ~= "" then
        return asset
    end
    return nil
end

local function loadLuna()
    local urls = {
        "https://raw.nebulasoftworks.xyz/luna",
        "https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua",
    }
    local lastError

    for _, url in ipairs(urls) do
        local ok, result = pcall(function()
            local compile = loadstring or load
            if type(compile) ~= "function" then
                error("loadstring is unavailable")
            end
            local source = game:HttpGet(url, true)
            local chunk = compile(source)
            if type(chunk) ~= "function" then
                error("Luna loader did not compile")
            end
            return chunk()
        end)
        if ok and type(result) == "table" and type(result.CreateWindow) == "function" then
            return result
        end
        lastError = result
    end

    error("Unable to load Luna UI: " .. tostring(lastError))
end

local toggleButton
local toggleMonogram

local function safeTween(object, duration, properties)
    if not object then
        return
    end
    pcall(function()
        TweenService:Create(
            object,
            TweenInfo.new(duration or 0.2, Enum.EasingStyle.Exponential),
            properties
        ):Play()
    end)
end

local function findLunaGui()
    for _, parent in ipairs(getGuiParents()) do
        local ok, children = pcall(function()
            return parent:GetChildren()
        end)
        if ok then
            for _, child in ipairs(children) do
                if child:IsA("ScreenGui") and child:FindFirstChild("SmartWindow") then
                    return child
                end
            end
        end
    end
    return nil
end

local function applyBranding(asset)
    local gui = findLunaGui()
    if not gui then
        return
    end

    local main = gui:FindFirstChild("SmartWindow")
    if not main then
        return
    end

    local logo = main:FindFirstChild("Logo")
    if logo then
        local monogram = logo:FindFirstChild("KepAroyaMonogram")
        if asset then
            local applied = pcall(function()
                logo.Image = asset
                logo.ImageTransparency = 0
            end)
            if applied then
                if monogram then
                    monogram.Visible = false
                    monogram:Destroy()
                end
            elseif monogram then
                monogram.Visible = true
            end
        else
            pcall(function()
                logo.ImageTransparency = 1
            end)
            if not monogram then
                monogram = Instance.new("TextLabel")
                monogram.Name = "KepAroyaMonogram"
                monogram.Size = UDim2.fromScale(1, 1)
                monogram.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
                monogram.BackgroundTransparency = 0
                monogram.BorderSizePixel = 0
                monogram.Text = "KA"
                monogram.Font = Enum.Font.GothamBlack
                monogram.TextScaled = true
                monogram.TextColor3 = Color3.fromRGB(62, 156, 255)
                monogram.ZIndex = 10
                monogram.Parent = logo
                local monogramCorner = Instance.new("UICorner")
                monogramCorner.CornerRadius = UDim.new(0, 8)
                monogramCorner.Parent = monogram
            end
            monogram.Visible = true
        end
    end

    local loading = main:FindFirstChild("LoadingFrame")
    local loadingFrame = loading and loading:FindFirstChild("Frame")
    local loadingImage = loadingFrame and loadingFrame:FindFirstChild("ImageLabel")
    if loadingImage then
        if asset then
            pcall(function()
                loadingImage.Image = asset
            end)
        else
            pcall(function()
                loadingImage.ImageTransparency = 1
            end)
        end
    end

    if toggleButton and asset then
        local applied = pcall(function()
            toggleButton.Image = asset
            toggleButton.ImageTransparency = 0
        end)
        if applied and toggleMonogram then
            toggleMonogram.Visible = false
        end
    end
end

pcall(cleanupOldInterfaces)

local Luna = loadLuna()

local Window = Luna:CreateWindow({
    Name = WINDOW_NAME,
    Subtitle = "",
    LogoID = "6031097225",
    LoadingEnabled = true,
    LoadingTitle = "KepAroya [ Main ]",
    LoadingSubtitle = "Beta Version",
    ConfigSettings = {
        RootFolder = nil,
        ConfigFolder = CONFIG_FOLDER,
    },
    KeySystem = false,
})

local MainTab = Window:CreateTab({
    Name = "Main",
    Icon = "home",
    ImageSource = "Material",
    ShowTitle = true,
})

local Welcome = MainTab:CreateSection("Welcome")

Welcome:CreateParagraph({
    Title = WINDOW_NAME,
    Text = "Beta Version\nA clean Luna UI build with the KepAroya identity.",
})

Welcome:CreateLabel({
    Text = "Interface loaded successfully.",
    Style = 2,
})

Welcome:CreateButton({
    Name = "Test notification",
    Description = "Send a Luna toast to verify the interface.",
    Callback = function()
        Luna:Notification({
            Title = "KepAroya",
            Content = "Luna UI is ready.",
            Icon = "notifications_active",
            ImageSource = "Material",
        })
    end,
})

local lunaGui = findLunaGui()
local lunaMain = lunaGui and lunaGui:FindFirstChild("SmartWindow")
local lunaSized = lunaMain and lunaMain.Size

local function showLuna()
    if not lunaMain or Window.State then
        return
    end
    if not lunaMain.Parent then
        return
    end

    Window.State = true
    lunaMain.Size = lunaSized or UDim2.fromOffset(675, 424)
    lunaMain.Visible = true

    if lunaMain.Elements then
        lunaMain.Elements.Visible = true
        if lunaMain.Elements.Parent then
            lunaMain.Elements.Parent.Visible = true
        end
    end

    if lunaMain.Navigation then
        lunaMain.Navigation.Visible = true
    end

    local shadow = lunaMain.Parent:FindFirstChild("ShadowHolder")
    if shadow then
        shadow.Visible = true
    end

    task.wait()

    safeTween(lunaMain, 0.3, { BackgroundTransparency = 0.2 })
    if lunaMain.Elements then
        safeTween(lunaMain.Elements, 0.3, { BackgroundTransparency = 0.08 })
    end
    if lunaMain.Line then
        safeTween(lunaMain.Line, 0.3, { BackgroundTransparency = 0 })
    end
    if lunaMain.Title then
        safeTween(lunaMain.Title.Title, 0.3, { TextTransparency = 0 })
        safeTween(lunaMain.Title.subtitle, 0.3, { TextTransparency = 0 })
    end
    if lunaMain.Logo then
        safeTween(lunaMain.Logo, 0.3, { ImageTransparency = 0 })
    end
    if lunaMain.Navigation and lunaMain.Navigation.Line then
        safeTween(lunaMain.Navigation.Line, 0.3, { BackgroundTransparency = 0 })
    end

    if lunaMain.Controls then
        for _, control in ipairs(lunaMain.Controls:GetChildren()) do
            if control:IsA("Frame") then
                control.Visible = true
                safeTween(control, 0.3, { BackgroundTransparency = 0.25 })
                if control.UIStroke then
                    safeTween(control.UIStroke, 0.3, { Transparency = 0.5 })
                end
                if control.ImageLabel then
                    safeTween(control.ImageLabel, 0.3, { ImageTransparency = 0.25 })
                end
            end
        end
    end

    if lunaMain.Navigation and lunaMain.Navigation.Tabs then
        for _, tabButton in ipairs(lunaMain.Navigation.Tabs:GetChildren()) do
            if tabButton:IsA("Frame") and tabButton.Name ~= "InActive Template" then
                local active = tabButton.Name == Window.CurrentTab
                safeTween(tabButton, 0.3, {
                    BackgroundTransparency = active and 0 or 1,
                })
                if tabButton.UIStroke then
                    safeTween(tabButton.UIStroke, 0.3, {
                        Transparency = active and 0.41 or 1,
                    })
                end
                if tabButton.ImageLabel then
                    safeTween(tabButton.ImageLabel, 0.3, { ImageTransparency = 0 })
                end
            end
        end
    end
end

local function toggleInterface()
    if not lunaGui then
        return
    end

    if lunaGui.Enabled and Window.State then
        lunaGui.Enabled = false
    else
        lunaGui.Enabled = true
        if not Window.State then
            pcall(showLuna)
        end
    end
end

local toggleParent = lunaGui and lunaGui.Parent
if not toggleParent then
    local parents = getGuiParents()
    toggleParent = parents[1]
end

if toggleParent then
    local toggleGui = Instance.new("ScreenGui")
    toggleGui.Name = "KepAroyaToggle"
    toggleGui.ResetOnSpawn = false
    toggleGui.IgnoreGuiInset = true
    toggleGui.DisplayOrder = (lunaGui and lunaGui.DisplayOrder or 1000000000) + 10
    toggleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    toggleGui.Parent = toggleParent

    local button = Instance.new("ImageButton")
    button.Name = "KepAroyaToggleButton"
    button.AnchorPoint = Vector2.new(1, 1)
    button.Position = UDim2.new(1, -24, 1, -24)
    button.Size = UDim2.fromOffset(64, 64)
    button.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.ClipsDescendants = true
    button.Image = ""
    button.ScaleType = Enum.ScaleType.Crop
    button.ZIndex = 5
    button.Parent = toggleGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(62, 156, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.15
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = button

    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = button

    toggleButton = button
    toggleMonogram = Instance.new("TextLabel")
    toggleMonogram.Name = "KepAroyaToggleMonogram"
    toggleMonogram.Size = UDim2.fromScale(1, 1)
    toggleMonogram.BackgroundTransparency = 1
    toggleMonogram.Text = "KA"
    toggleMonogram.Font = Enum.Font.GothamBlack
    toggleMonogram.TextScaled = true
    toggleMonogram.TextColor3 = Color3.fromRGB(62, 156, 255)
    toggleMonogram.ZIndex = 2
    toggleMonogram.Visible = true
    toggleMonogram.Parent = button

    button.MouseEnter:Connect(function()
        safeTween(scale, 0.16, { Scale = 1.08 })
        safeTween(stroke, 0.16, { Transparency = 0 })
    end)
    button.MouseLeave:Connect(function()
        safeTween(scale, 0.16, { Scale = 1 })
        safeTween(stroke, 0.16, { Transparency = 0.15 })
    end)
    button.MouseButton1Down:Connect(function()
        safeTween(scale, 0.1, { Scale = 0.94 })
    end)
    button.MouseButton1Up:Connect(function()
        safeTween(scale, 0.16, { Scale = 1.08 })
    end)
    button.MouseButton1Click:Connect(toggleInterface)
end

pcall(applyBranding, nil)

task.spawn(function()
    local ok, asset = pcall(resolveLogo, LOGO_URL)
    if ok and asset then
        pcall(applyBranding, asset)
    end
end)

pcall(function()
    Luna:LoadAutoloadConfig()
end)

environment.KepAroyaLuna = Luna
environment.KepAroyaWindow = Window
_G.KepAroyaLuna = Luna
_G.KepAroyaWindow = Window

return Window
