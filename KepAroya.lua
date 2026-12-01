local Library = (function()
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")

local Library = {}
Library.__index = Library

local Theme = {
    Accent = Color3.fromRGB(62, 156, 255),
    AccentSoft = Color3.fromRGB(126, 216, 255),

    Window = Color3.fromRGB(10, 13, 18),
    WindowTop = Color3.fromRGB(17, 22, 30),
    Sidebar = Color3.fromRGB(8, 11, 15),
    SidebarTop = Color3.fromRGB(13, 18, 25),

    Panel = Color3.fromRGB(17, 22, 30),
    PanelTop = Color3.fromRGB(21, 27, 37),
    PanelHover = Color3.fromRGB(25, 32, 43),
    Field = Color3.fromRGB(12, 16, 22),

    Stroke = Color3.fromRGB(35, 44, 58),
    StrokeSoft = Color3.fromRGB(25, 32, 43),

    Text = Color3.fromRGB(242, 247, 252),
    SubText = Color3.fromRGB(154, 167, 187),
    Muted = Color3.fromRGB(121, 135, 155),

    Good = Color3.fromRGB(52, 211, 153),
    Warn = Color3.fromRGB(255, 184, 107),
    Bad = Color3.fromRGB(255, 94, 112),
}
Library.Theme = Theme

local FONT_ASSET_ID = 12188570269

local function makeCustomFont(weight)
    local ok, font = pcall(function()
        return Font.fromId(
            FONT_ASSET_ID,
            weight or Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        )
    end)
    if ok and font then
        return font
    end

    ok, font = pcall(function()
        return Font.new(
            "rbxassetid://" .. tostring(FONT_ASSET_ID),
            weight or Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        )
    end)
    if ok and font then
        return font
    end
    return nil
end

local CUSTOM_REGULAR = makeCustomFont(Enum.FontWeight.Regular)
local CUSTOM_MEDIUM = makeCustomFont(Enum.FontWeight.Medium) or CUSTOM_REGULAR
local CUSTOM_BOLD = makeCustomFont(Enum.FontWeight.Bold) or CUSTOM_MEDIUM or CUSTOM_REGULAR
local CUSTOM_BLACK = makeCustomFont(Enum.FontWeight.ExtraBold) or CUSTOM_BOLD
local CUSTOM_MONO = CUSTOM_MEDIUM or CUSTOM_REGULAR

local FONT_FACES = {
    regular = CUSTOM_REGULAR,
    medium = CUSTOM_MEDIUM,
    bold = CUSTOM_BOLD,
    black = CUSTOM_BLACK,
    mono = CUSTOM_MONO,
}

local FONT_FALLBACKS = {
    regular = Enum.Font.Gotham,
    medium = Enum.Font.GothamMedium,
    bold = Enum.Font.GothamBold,
    black = Enum.Font.GothamBlack,
    mono = Enum.Font.Code,
}

local SIDEBAR_WIDTH = 206
local WINDOW_WIDTH = 780
local WINDOW_HEIGHT = 540
local ROOT_WIDTH = 800
local ROOT_HEIGHT = 560

local function create(className, properties, parent)
    local instance = Instance.new(className)
    if properties then
        local fontKey = properties.FontKey
        if fontKey then
            properties.FontKey = nil
            local face = FONT_FACES[fontKey]
            if face then
                properties.FontFace = face
            else
                properties.Font = FONT_FALLBACKS[fontKey] or Enum.Font.Gotham
            end
        end
        for property, value in pairs(properties) do
            instance[property] = value
        end
    end
    if parent then
        instance.Parent = parent
    end
    return instance
end

local function playTween(instance, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(instance, info, properties)
    animation:Play()
    return animation
end

local function addCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

local function addStroke(parent, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Stroke
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent
    return stroke
end

local function addPadding(parent, left, right, top, bottom)
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, left or 0)
    padding.PaddingRight = UDim.new(0, right or 0)
    padding.PaddingTop = UDim.new(0, top or 0)
    padding.PaddingBottom = UDim.new(0, bottom or 0)
    padding.Parent = parent
    return padding
end

local function addGradient(parent, topColor, bottomColor, rotation, transparency)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new(topColor, bottomColor)
    gradient.Rotation = rotation or 90
    if transparency then
        gradient.Transparency = transparency
    end
    gradient.Parent = parent
    return gradient
end

local function clamp(value, minimum, maximum)
    if value < minimum then
        return minimum
    elseif value > maximum then
        return maximum
    end
    return value
end

local function roundTo(value, step)
    step = step or 1
    if step <= 0 then
        return value
    end
    return math.floor(value / step + 0.5) * step
end

local function prettyNumber(value)
    if value % 1 == 0 then
        return tostring(math.floor(value))
    end
    local text = string.format("%.2f", value)
    text = string.gsub(text, "0+$", "")
    text = string.gsub(text, "%.$", "")
    return text
end

local function toHex(color)
    return string.format(
        "#%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5)
    )
end

local function safeSpawn(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local packed = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(callback, table.unpack(packed, 1, packed.n))
        if not ok then
            warn("[KepAroyaUI] " .. tostring(err))
        end
    end)
end

local function getInitials(name)
    name = tostring(name or "K")
    local first = string.sub(name, 1, 1)
    local second = string.match(name, "%s(%a)") or ""
    return string.upper(first .. second)
end

local function getExecutorEnv()
    if type(getgenv) == "function" then
        local ok, environment = pcall(getgenv)
        if ok and type(environment) == "table" then
            return environment
        end
    end
    return _G
end

local function makeIcon(kind, parent, color, size)
    size = size or 16
    color = color or Theme.Muted

    local box = create("Frame", {
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
    }, parent)

    local scale = size / 16
    local parts = {}

    local function remember(instance)
        table.insert(parts, instance)
        return instance
    end

    local function bar(width, height, x, y, rotation)
        local frame = create("Frame", {
            Size = UDim2.fromOffset(width * scale, height * scale),
            Position = UDim2.fromOffset(x * scale, y * scale),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Rotation = rotation or 0,
        }, box)
        return remember(frame)
    end

    local function square(width, height, x, y, radius)
        local frame = bar(width, height, x, y, 0)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, (radius or 0) * scale)
        corner.Parent = frame
        return frame
    end

    local function ring(diameter, x, y, thickness)
        local frame = create("Frame", {
            Size = UDim2.fromOffset(diameter * scale, diameter * scale),
            Position = UDim2.fromOffset(x * scale, y * scale),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, box)

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Color = color
        stroke.Thickness = (thickness or 1.4) * scale
        stroke.Parent = frame
        remember(stroke)
        return frame
    end

    if kind == "combat" then
        bar(9, 1.5, 8, 7, 45)
        bar(9, 1.5, 8, 9, -45)
        square(2.8, 2.8, 8, 8, 1.4)
    elseif kind == "visuals" then
        ring(9.4, 8, 8, 1.35)
        square(3, 3, 8, 8, 1.5)
    elseif kind == "movement" then
        bar(5.5, 1.5, 8.6, 6.2, 45)
        bar(5.5, 1.5, 8.6, 9.8, -45)
        square(2, 2, 3.2, 8, 1)
    elseif kind == "utility" then
        square(4.2, 4.2, 4.6, 4.6, 1.2)
        square(4.2, 4.2, 11.4, 4.6, 1.2)
        square(4.2, 4.2, 4.6, 11.4, 1.2)
        square(4.2, 4.2, 11.4, 11.4, 1.2)
    elseif kind == "configs" then
        bar(9, 1.4, 8, 4, 0)
        bar(9, 1.4, 8, 8, 0)
        bar(9, 1.4, 8, 12, 0)
        square(3.2, 3.2, 5.5, 4, 0.8)
        square(3.2, 3.2, 10.5, 8, 0.8)
        square(3.2, 3.2, 7, 12, 0.8)
    elseif kind == "scripts" then
        local text = create("TextLabel", {
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            Text = "</>",
            FontKey = "mono",
            TextSize = math.max(8, math.floor(10 * scale)),
            TextColor3 = color,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, box)
        remember(text)
    elseif kind == "search" then
        ring(8.4, 7, 7, 1.4)
        bar(4.6, 1.4, 11.6, 11.6, 45)
    elseif kind == "close" then
        bar(7.6, 1.4, 8, 8, 45)
        bar(7.6, 1.4, 8, 8, -45)
    elseif kind == "min" then
        bar(8, 1.4, 8, 10, 0)
    elseif kind == "chevron" then
        bar(5.4, 1.4, 6.8, 6.1, 45)
        bar(5.4, 1.4, 6.8, 9.9, -45)
    elseif kind == "check" then
        bar(3.6, 1.4, 5.4, 8.6, 45)
        bar(6.2, 1.4, 9.5, 6.8, -45)
    elseif kind == "brush" then
        square(7, 7, 7.6, 8.4, 2)
        bar(2, 5.5, 12.5, 3.5, 45)
    elseif kind == "bolt" then
        bar(2.8, 7.5, 8.8, 6, 22)
        bar(2.8, 5.5, 7.1, 10.6, 22)
    elseif kind == "crown" then
        bar(10, 1.6, 8, 11, 0)
        bar(1.5, 5, 4, 7, 25)
        bar(1.5, 5, 12, 7, -25)
        bar(1.5, 5, 8, 6, 0)
    end

    local function setColor(nextColor)
        for _, part in ipairs(parts) do
            if part:IsA("UIStroke") then
                part.Color = nextColor
            elseif part:IsA("TextLabel") then
                part.TextColor3 = nextColor
            else
                part.BackgroundColor3 = nextColor
            end
        end
    end

    setColor(color)
    return box, setColor
end

local function makeSwitch(win, parent, value, onChange)
    local width = 34
    local height = 18

    local track = create("Frame", {
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
    }, parent)

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local trackStroke = addStroke(track, Theme.Stroke, 1, 0.2)

    local knobSize = height - 4
    local knob = create("Frame", {
        Size = UDim2.fromOffset(knobSize, knobSize),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, track)

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    addStroke(knob, Color3.new(0, 0, 0), 1, 0.82)

    local on = value == true
    local hovering = false

    local function targetColor()
        if on then
            return win.Accent
        elseif hovering then
            return Color3.fromRGB(46, 57, 73)
        end
        return Theme.Stroke
    end

    local function render(animate)
        if animate then
            playTween(track, 0.18, { BackgroundColor3 = targetColor() })
            playTween(trackStroke, 0.18, { Transparency = on and 1 or 0.2 })
            playTween(knob, 0.2, {
                Position = UDim2.fromOffset(on and (width - knobSize - 2) or 2, 2),
            }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            track.BackgroundColor3 = targetColor()
            trackStroke.Transparency = on and 1 or 0.2
            knob.Position = UDim2.fromOffset(on and (width - knobSize - 2) or 2, 2)
        end
    end

    local function set(nextValue, silent)
        on = nextValue == true
        render(true)
        if not silent then
            safeSpawn(onChange, on)
        end
    end

    local hit = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, track)

    hit.MouseButton1Click:Connect(function()
        set(not on)
    end)

    hit.MouseEnter:Connect(function()
        hovering = true
        if not on then
            render(true)
        end
    end)

    hit.MouseLeave:Connect(function()
        hovering = false
        if not on then
            render(true)
        end
    end)

    win:_onAccent(function(accent)
        if on then
            track.BackgroundColor3 = accent
        elseif hovering then
            track.BackgroundColor3 = Color3.fromRGB(46, 57, 73)
        else
            track.BackgroundColor3 = Theme.Stroke
        end
    end)

    render(false)

    return {
        Frame = track,
        Set = set,
        Get = function()
            return on
        end,
    }
end

local function makeIconButton(win, parent, kind, size, danger, onClick)
    local button = create("TextButton", {
        Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    win:_corner(8, button)

    local icon, setColor = makeIcon(kind, button, Theme.SubText, 14)
    icon.Position = UDim2.fromScale(0.5, 0.5)

    local active = false

    local function applyLook(hovering)
        if active then
            button.BackgroundColor3 = Theme.PanelHover
            playTween(button, 0.12, { BackgroundTransparency = 0.55 })
            setColor(win.Accent)
        elseif hovering then
            button.BackgroundColor3 = danger and Theme.Bad or Theme.PanelHover
            playTween(button, 0.12, { BackgroundTransparency = danger and 0.68 or 0.4 })
            setColor(danger and Color3.new(1, 1, 1) or Theme.Text)
        else
            button.BackgroundColor3 = Theme.Panel
            playTween(button, 0.12, { BackgroundTransparency = 1 })
            setColor(Theme.SubText)
        end
    end

    button.MouseEnter:Connect(function()
        applyLook(true)
    end)

    button.MouseLeave:Connect(function()
        applyLook(false)
    end)

    button.MouseButton1Click:Connect(function()
        if onClick then
            onClick()
        end
    end)

    local function setActive(value)
        active = value == true
        applyLook(false)
    end

    return button, setColor, setActive
end

local logoCache = {}

local function resolveLogo(url)
    if type(url) ~= "string" or url == "" then
        return ""
    end
    if string.match(url, "^rbxasset") or string.match(url, "^rbxthumb") then
        return url
    end
    if logoCache[url] then
        return logoCache[url]
    end

    local ok, result = pcall(function()
        local environment = getExecutorEnv()
        local getAsset = environment.getcustomasset or rawget(_G, "getcustomasset") or getcustomasset
        local writeFile = environment.writefile or rawget(_G, "writefile") or writefile
        local fileExists = environment.isfile or rawget(_G, "isfile") or isfile
        local folderExists = environment.isfolder or rawget(_G, "isfolder") or isfolder
        local makeFolder = environment.makefolder or rawget(_G, "makefolder") or makefolder
        local httpGet = environment.httpget or rawget(_G, "httpget") or httpget

        if type(getAsset) ~= "function" or type(writeFile) ~= "function" then
            return nil
        end

        local folder = "KepAroyaUI"
        if type(makeFolder) == "function" then
            local exists = type(folderExists) == "function" and folderExists(folder)
            if not exists then
                pcall(makeFolder, folder)
            end
        end

        local hash = 5381
        for index = 1, #url do
            hash = (hash * 33 + string.byte(url, index)) % 2147483647
        end
        local path = folder .. "/logo_" .. tostring(hash) .. ".png"
        if type(fileExists) ~= "function" or not fileExists(path) then
            local body
            if type(game.HttpGet) == "function" then
                body = game:HttpGet(url)
            elseif type(httpGet) == "function" then
                body = httpGet(url)
            else
                return nil
            end
            writeFile(path, body)
        end

        return getAsset(path)
    end)

    if ok and type(result) == "string" and result ~= "" then
        logoCache[url] = result
        return result
    end
    return ""
end

local Window = {}
Window.__index = Window

function Window:_corner(radius, parent)
    return addCorner(parent, radius)
end

function Window:_onAccent(callback)
    table.insert(self.AccentTargets, callback)
end

function Window:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function Window:_registerFlag(flag, getter, setter)
    if type(flag) ~= "string" or flag == "" then
        return
    end
    self.Flags[flag] = {
        get = getter,
        set = setter,
    }
end

function Window:_buildRoot(gui)
    local root = create("Frame", {
        Name = "Root",
        Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, gui)
    self.Root = root

    local scale = create("UIScale", { Scale = 1 }, root)
    self.UIScale = scale

    local main = create("Frame", {
        Name = "Window",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
        BackgroundColor3 = Theme.Window,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, root)
    self:_corner(18, main)
    addStroke(main, Theme.Stroke, 1, 0.2)
    addGradient(main, Theme.WindowTop, Theme.Window, 90)
    self.Main = main
end

function Window:_buildSidebar()
    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.fromOffset(SIDEBAR_WIDTH - 1, WINDOW_HEIGHT - 2),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 3,
    }, self.Main)
    self.Sidebar = sidebar

    self:_corner(17, sidebar)
    for _, anchorPoint in ipairs({ Vector2.new(1, 0), Vector2.new(1, 1) }) do
        create("Frame", {
            AnchorPoint = anchorPoint,
            Position = UDim2.new(1, 0, anchorPoint.Y, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = Theme.Sidebar,
            BorderSizePixel = 0,
            ZIndex = 1,
        }, sidebar)
    end

    local sidebarDivider = create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.StrokeSoft,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, sidebar)
    self.SidebarDivider = sidebarDivider

    local logoWrap = create("Frame", {
        Position = UDim2.fromOffset(16, 20),
        Size = UDim2.fromOffset(40, 40),
        BackgroundColor3 = Theme.PanelTop,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 5,
    }, sidebar)
    self:_corner(12, logoWrap)
    addStroke(logoWrap, Theme.Stroke, 1, 0.15)

    local logoGradient = addGradient(logoWrap, Theme.PanelTop, Theme.Panel, 45)

    local monogram = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "KA",
        FontKey = "black",
        TextSize = 15,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 1,
    }, logoWrap)
    self.Monogram = monogram

    local monogramGradient = create("UIGradient", {
        Color = ColorSequence.new(self.Accent, Theme.AccentSoft),
        Rotation = 45,
    }, monogram)
    self:_onAccent(function(accent, accentSoft)
        monogramGradient.Color = ColorSequence.new(accent, accentSoft)
        logoGradient.Color = ColorSequence.new(Theme.PanelTop, Theme.Panel)
    end)

    local logoImage = create("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 2,
    }, logoWrap)
    self.LogoImage = logoImage

    create("TextLabel", {
        Position = UDim2.fromOffset(66, 21),
        Size = UDim2.new(1, -78, 0, 22),
        BackgroundTransparency = 1,
        Text = self.TitleText,
        FontKey = "bold",
        TextSize = 16,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 2,
    }, sidebar)
    local subtitleRow = create("Frame", {
        Position = UDim2.fromOffset(66, 45),
        Size = UDim2.new(1, -78, 0, 18),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, sidebar)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, subtitleRow)

    local subtitle = create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = self.SubtitleText,
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
    }, subtitleRow)
    self.SubtitleLabel = subtitle

    create("Frame", {
        Position = UDim2.fromOffset(16, 84),
        Size = UDim2.new(1, -32, 0, 1),
        BackgroundColor3 = Theme.StrokeSoft,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, sidebar)

    local tabScroll = create("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(10, 102),
        Size = UDim2.new(1, -20, 1, -180),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, sidebar)
    self.TabScroll = tabScroll
    create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabScroll)

    self:_buildFooter(sidebar)
end

function Window:_buildFooter(sidebar)
    local footer = create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 78),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, sidebar)
    self.Footer = footer

    create("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.StrokeSoft,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, footer)

    local card = create("Frame", {
        Position = UDim2.fromOffset(10, 12),
        Size = UDim2.new(1, -20, 0, 54),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, footer)
    self:_corner(10, card)
    addStroke(card, Theme.Stroke, 1, 0.45)

    local avatar = create("Frame", {
        Position = UDim2.fromOffset(8, 11),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Theme.PanelHover,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, card)
    self:_corner(16, avatar)
    addStroke(avatar, Theme.Stroke, 1, 0.15)

    local initials = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = getInitials(self.UserName),
        FontKey = "bold",
        TextSize = 12,
        TextColor3 = Theme.SubText,
    }, avatar)
    self.AvatarInitials = initials

    local avatarImage = create("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
    }, avatar)
    self.AvatarImage = avatarImage

    create("TextLabel", {
        Position = UDim2.fromOffset(48, 8),
        Size = UDim2.new(1, -110, 0, 18),
        BackgroundTransparency = 1,
        Text = self.UserName,
        FontKey = "bold",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local fpsLabel = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -9, 0, 8),
        Size = UDim2.fromOffset(48, 18),
        BackgroundTransparency = 1,
        Text = "60 fps",
        FontKey = "mono",
        TextSize = 11,
        TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, card)
    self.FPSLabel = fpsLabel

    local dot = create("Frame", {
        Position = UDim2.fromOffset(48, 31),
        Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = Theme.Good,
        BorderSizePixel = 0,
    }, card)
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local statusLabel = create("TextLabel", {
        Position = UDim2.fromOffset(58, 25),
        Size = UDim2.new(1, -70, 0, 18),
        BackgroundTransparency = 1,
        Text = self.UserSubText,
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    self.StatusLabel = statusLabel

    local pulse = TweenService:Create(
        dot,
        TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { BackgroundTransparency = 0.6 }
    )
    pulse:Play()
    table.insert(self.Tweens, pulse)
    self.StatusDot = dot

    local frames = 0
    local elapsed = 0
    self:_connect(RunService.RenderStepped, function(delta)
        frames = frames + 1
        elapsed = elapsed + delta
        if elapsed >= 0.5 then
            local fps = math.floor(frames / elapsed + 0.5)
            if self.FPSLabel and self.FPSLabel.Parent then
                self.FPSLabel.Text = tostring(fps) .. " fps"
            end
            if self.LauncherFPS and self.LauncherFPS.Parent then
                self.LauncherFPS.Text = tostring(fps) .. " fps"
            end
            frames = 0
            elapsed = 0
        end
    end)

    task.spawn(function()
        local localPlayer = Players.LocalPlayer
        if not localPlayer then
            return
        end
        local ok, thumbnail = pcall(function()
            return Players:GetUserThumbnailAsync(
                localPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)
        if ok and type(thumbnail) == "string" and self.AvatarImage and self.AvatarImage.Parent then
            self.AvatarImage.Image = thumbnail
        end
    end)
end

function Window:_buildContent()
    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(SIDEBAR_WIDTH, 0),
        Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, self.Main)
    self.Content = content

    local topbar = create("Frame", {
        Size = UDim2.new(1, 0, 0, 61),
        BackgroundTransparency = 1,
    }, content)
    self.TopBar = topbar

    local accentBar = create("Frame", {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.fromOffset(3, 15),
        BackgroundColor3 = self.Accent,
        BorderSizePixel = 0,
    }, topbar)
    self:_corner(2, accentBar)
    self:_onAccent(function(accent)
        accentBar.BackgroundColor3 = accent
    end)

    local pageTitle = create("TextLabel", {
        Position = UDim2.fromOffset(27, 8),
        Size = UDim2.new(1, -330, 0, 22),
        BackgroundTransparency = 1,
        Text = "Overview",
        FontKey = "bold",
        TextSize = 15,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, topbar)
    self.PageTitle = pageTitle

    local pageSubtitle = create("TextLabel", {
        Position = UDim2.fromOffset(27, 31),
        Size = UDim2.new(1, -330, 0, 18),
        BackgroundTransparency = 1,
        Text = "",
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, topbar)
    self.PageSubtitle = pageSubtitle

    local controls = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0, 30),
        Size = UDim2.fromOffset(278, 28),
        BackgroundTransparency = 1,
    }, topbar)
    self.TopControls = controls
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, controls)

    local searchField = create("Frame", {
        Size = UDim2.fromOffset(0, 28),
        BackgroundColor3 = Theme.Field,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        LayoutOrder = 1,
    }, controls)
    self:_corner(9, searchField)
    local searchStroke = addStroke(searchField, Theme.Stroke, 1, 0.25)
    self.SearchField = searchField

    local searchInput = create("TextBox", {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search features...",
        PlaceholderColor3 = Theme.Muted,
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, searchField)
    self.SearchInput = searchInput

    local searchOpen = false
    local setSearch
    local searchButton
    local setSearchActive

    local minimizeButton = makeIconButton(self, controls, "min", 28, false, function()
        self:Minimize()
    end)
    minimizeButton.LayoutOrder = 3

    local closeButton = makeIconButton(self, controls, "close", 28, true, function()
        self:Minimize()
    end)
    closeButton.LayoutOrder = 4

    local searchButtonObject, _, setSearchActiveFunction = makeIconButton(self, controls, "search", 28, false, function()
        setSearch(not searchOpen)
    end)
    searchButton = searchButtonObject
    searchButton.LayoutOrder = 2
    setSearchActive = setSearchActiveFunction

    setSearch = function(open)
        searchOpen = open
        if searchButton and setSearchActive then
            setSearchActive(open)
        end

        if open then
            searchField.Visible = true
            playTween(searchField, 0.24, { Size = UDim2.fromOffset(176, 28) }, Enum.EasingStyle.Quint)
            playTween(searchStroke, 0.2, { Transparency = 0.05 })
            task.delay(0.08, function()
                pcall(function()
                    searchInput:CaptureFocus()
                end)
            end)
        else
            searchInput.Text = ""
            if self.Current then
                self.Current:Filter("")
            end
            pcall(function()
                searchInput:ReleaseFocus()
            end)
            playTween(searchField, 0.18, { Size = UDim2.fromOffset(0, 28) })
            playTween(searchStroke, 0.2, { Transparency = 0.25 })
            task.delay(0.18, function()
                if self.Destroyed then
                    return
                end
                if not searchOpen then
                    searchField.Visible = false
                end
            end)
        end
    end

    self:_connect(searchInput:GetPropertyChangedSignal("Text"), function()
        if self.Current then
            self.Current:Filter(searchInput.Text)
        end
    end)

    self:_connect(UserInputService.InputBegan, function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape and searchOpen then
            setSearch(false)
        end
    end)

    self:_onAccent(function()
        if searchOpen and setSearchActive then
            setSearchActive(true)
        end
    end)

    create("Frame", {
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.StrokeSoft,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, content)

    local accentLine = create("Frame", {
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(0.34, 0, 0, 1),
        BackgroundColor3 = self.Accent,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, content)
    create("UIGradient", {
        Rotation = 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, accentLine)
    self:_onAccent(function(accent)
        accentLine.BackgroundColor3 = accent
    end)

    local pages = create("Frame", {
        Position = UDim2.fromOffset(0, 61),
        Size = UDim2.new(1, 0, 1, -61),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, content)
    self.Pages = pages
end

function Window:_buildNotifications()
    local list = create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(300, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 60,
    }, self.Gui)
    self.NotificationList = list
    self.NotificationCount = 0

    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, list)
end

function Window:_buildLauncher()
    local launcherGui = create("ScreenGui", {
        Name = "KepAroyaUILauncher",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = (self.Options.DisplayOrder or 999) + 1,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, self.Gui.Parent)
    self.LauncherGui = launcherGui

    local launcher = create("Frame", {
        Name = "Launcher",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 16),
        Size = UDim2.fromOffset(176, 44),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
    }, launcherGui)
    self.Launcher = launcher

    local launcherScale = create("UIScale", { Scale = 1 }, launcher)
    self.LauncherScale = launcherScale

    local pill = create("TextButton", {
        Size = UDim2.fromOffset(176, 44),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
    }, launcher)
    self:_corner(22, pill)
    addStroke(pill, Theme.Stroke, 1, 0.15)
    addGradient(pill, Theme.PanelTop, Theme.Panel, 90)

    local logo = create("Frame", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Theme.PanelTop,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, pill)
    self:_corner(8, logo)
    addStroke(logo, Theme.Stroke, 1, 0.2)

    local monogram = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "KA",
        FontKey = "black",
        TextSize = 11,
        TextColor3 = Theme.Text,
    }, logo)
    self.LauncherMonogram = monogram
    local launcherMonogramGradient = create("UIGradient", {
        Color = ColorSequence.new(self.Accent, Theme.AccentSoft),
        Rotation = 45,
    }, monogram)
    self:_onAccent(function(accent, accentSoft)
        launcherMonogramGradient.Color = ColorSequence.new(accent, accentSoft)
    end)

    local logoImage = create("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
    }, logo)
    self.LauncherLogo = logoImage

    create("TextLabel", {
        Position = UDim2.fromOffset(44, 0),
        Size = UDim2.new(1, -112, 1, 0),
        BackgroundTransparency = 1,
        Text = self.TitleText,
        FontKey = "bold",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, pill)

    local fps = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(52, 18),
        BackgroundTransparency = 1,
        Text = "60 fps",
        FontKey = "mono",
        TextSize = 10,
        TextColor3 = Theme.Muted,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, pill)
    self.LauncherFPS = fps

    pill.MouseEnter:Connect(function()
        playTween(launcherScale, 0.18, { Scale = 1.03 }, Enum.EasingStyle.Quint)
    end)
    pill.MouseLeave:Connect(function()
        playTween(launcherScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Quint)
    end)
    pill.MouseButton1Click:Connect(function()
        self:Restore()
    end)
end

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

function Window:CreateTab(config)
    if type(config) == "string" then
        config = { Name = config }
    end
    config = config or {}

    local tab = setmetatable({
        Window = self,
        Name = config.Name or "Tab",
        Subtitle = config.Subtitle or "KepAroya",
        Icon = config.Icon or "utility",
        Index = #self.Tabs + 1,
        Sections = {},
        Visible = false,
        _lastColumn = nil,
    }, Tab)

    table.insert(self.Tabs, tab)
    tab:Build(config)

    if not self.Current then
        self:SelectTab(tab, true)
    end

    return tab
end

function Tab:Build()
    local win = self.Window

    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.PanelHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = self.Index,
    }, win.TabScroll)
    win:_corner(9, button)
    self.Button = button

    local indicator = create("Frame", {
        Position = UDim2.fromOffset(0, 19),
        Size = UDim2.fromOffset(3, 16),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = win.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, button)
    addCorner(indicator, 2)
    self.Indicator = indicator
    win:_onAccent(function(accent)
        indicator.BackgroundColor3 = accent
    end)

    local icon, setIconColor = makeIcon(self.Icon, button, Theme.Muted, 16)
    icon.Position = UDim2.fromOffset(18, 19)
    self.IconSetColor = setIconColor

    local label = create("TextLabel", {
        Position = UDim2.fromOffset(34, 10),
        Size = UDim2.new(1, -42, 0, 18),
        BackgroundTransparency = 1,
        Text = self.Name,
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, button)
    self.Label = label

    button.MouseEnter:Connect(function()
        if not self.Active then
            playTween(button, 0.13, { BackgroundTransparency = 0.62 })
            playTween(label, 0.13, { TextColor3 = Theme.Text })
            setIconColor(Theme.SubText)
        end
    end)

    button.MouseLeave:Connect(function()
        if not self.Active then
            playTween(button, 0.16, { BackgroundTransparency = 1 })
            playTween(label, 0.16, { TextColor3 = Theme.SubText })
            setIconColor(Theme.Muted)
        end
    end)

    button.MouseButton1Click:Connect(function()
        win:SelectTab(self)
    end)

    local page = create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 1,
    }, win.Pages)
    self.Page = page

    local scroll = create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Stroke,
        ScrollBarImageTransparency = 0.25,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
    }, page)
    self.Scroll = scroll

    local content = create("Frame", {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.new(1, -32, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, scroll)
    self.Content = content

    local left = create("Frame", {
        Size = UDim2.new(0.5, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, content)
    create("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, left)

    local right = create("Frame", {
        Position = UDim2.new(0.5, 6, 0, 0),
        Size = UDim2.new(0.5, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, content)
    create("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, right)

    self.ColumnLeft = left
    self.ColumnRight = right

    local empty = create("Frame", {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 150),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)
    self.Empty = empty

    local emptyIcon = makeIcon("search", empty, Theme.Muted, 28)
    emptyIcon.Position = UDim2.new(0.5, 0, 0, 32)

    local emptyTitle = create("TextLabel", {
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = "Nothing here",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.SubText,
    }, empty)
    self.EmptyTitle = emptyTitle

    local emptyText = create("TextLabel", {
        Position = UDim2.fromOffset(0, 80),
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = "Try another keyword or switch tabs.",
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.Muted,
    }, empty)
    self.EmptyText = emptyText
end

function Tab:SetActive(active)
    self.Active = active
    if active then
        playTween(self.Button, 0.18, { BackgroundTransparency = 0.18 })
        playTween(self.Label, 0.18, { TextColor3 = Theme.Text })
        playTween(self.Indicator, 0.18, { BackgroundTransparency = 0 })
        self.IconSetColor(self.Window.Accent)
    else
        playTween(self.Button, 0.16, { BackgroundTransparency = 1 })
        playTween(self.Label, 0.16, { TextColor3 = Theme.SubText })
        playTween(self.Indicator, 0.16, { BackgroundTransparency = 1 })
        self.IconSetColor(Theme.Muted)
    end
end

function Tab:Show(instant)
    self.Page.Visible = true

    local function refreshSections()
        if self.Window.Destroyed then
            return
        end
        for _, section in ipairs(self.Sections) do
            section:RefreshHeight()
        end
    end

    if instant then
        self.Page.Position = UDim2.fromOffset(0, 0)
        task.defer(refreshSections)
        return
    end

    self.Page.Position = UDim2.fromOffset(12, 0)
    playTween(self.Page, 0.24, {
        Position = UDim2.fromOffset(0, 0),
    }, Enum.EasingStyle.Quint)
    task.defer(refreshSections)
end

function Tab:Hide()
    self.Page.Visible = false
end

function Tab:Filter(query)
    query = string.lower(tostring(query or ""))
    self.Query = query
    local visible = 0

    for _, section in ipairs(self.Sections) do
        local sectionMatches = query == ""
            or string.find(string.lower(section.Name), query, 1, true) ~= nil
        local any = false

        for _, entry in ipairs(section.Searchables) do
            local matches = query == ""
                or sectionMatches
                or string.find(string.lower(entry.Name), query, 1, true) ~= nil
            entry.Frame.Visible = matches
            for _, extra in ipairs(entry.Extras or {}) do
                extra.Visible = matches
            end
            if matches then
                any = true
            end
        end

        local show = query == "" or sectionMatches or any
        if #section.Searchables == 0 and not sectionMatches then
            show = false
        end

        section.Frame.Visible = show
        if show then
            visible = visible + 1
        end
        section:RefreshHeight()
    end

    self.Empty.Visible = query ~= "" and visible == 0
    if query ~= "" then
        self.EmptyTitle.Text = "No features found"
        self.EmptyText.Text = "Nothing matches \"" .. query .. "\" in this tab."
    end
end

function Tab:CreateSection(name, options)
    if type(name) == "table" then
        options = name
        name = options.Name
    end
    options = options or {}

    local section = setmetatable({
        Tab = self,
        Window = self.Window,
        Name = name or "Section",
        Searchables = {},
        Index = #self.Sections + 1,
        Collapsed = options.Collapsed == true,
        Animating = false,
        _rowCount = 0,
        _order = 0,
    }, Section)

    table.insert(self.Sections, section)
    section:Build(options)
    return section
end

function Section:Build(options)
    local win = self.Window
    local tab = self.Tab

    local column
    if options.Column == 2 then
        column = tab.ColumnRight
    elseif options.Column == 1 then
        column = tab.ColumnLeft
    else
        if tab._lastColumn == tab.ColumnLeft then
            column = tab.ColumnRight
        else
            column = tab.ColumnLeft
        end
    end
    tab._lastColumn = column

    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = self.Index,
    }, column)
    win:_corner(12, frame)
    addStroke(frame, Theme.Stroke, 1, 0.42)
    addGradient(frame, Theme.PanelTop, Theme.Panel, 90)
    self.Frame = frame

    local header = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, frame)
    self.Header = header

    local accent = create("Frame", {
        Position = UDim2.fromOffset(14, 21),
        Size = UDim2.fromOffset(3, 14),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = win.Accent,
        BorderSizePixel = 0,
    }, header)
    addCorner(accent, 2)
    self.AccentBar = accent
    win:_onAccent(function(color)
        accent.BackgroundColor3 = color
    end)

    local title = create("TextLabel", {
        Position = UDim2.fromOffset(25, 10),
        Size = UDim2.new(1, -50, 0, 20),
        BackgroundTransparency = 1,
        Text = self.Name,
        FontKey = "bold",
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, header)
    self.TitleLabel = title

    local chevron, setChevronColor = makeIcon("chevron", header, Theme.Muted, 10)
    chevron.Position = UDim2.new(1, -15, 0, 21)
    chevron.Rotation = self.Collapsed and 0 or 90
    self.Chevron = chevron

    header.MouseEnter:Connect(function()
        playTween(accent, 0.14, { Size = UDim2.fromOffset(4, 14) })
        setChevronColor(Theme.Text)
    end)
    header.MouseLeave:Connect(function()
        playTween(accent, 0.16, { Size = UDim2.fromOffset(3, 14) })
        setChevronColor(Theme.Muted)
    end)

    header.MouseButton1Click:Connect(function()
        self:SetCollapsed(not self.Collapsed)
    end)

    local wrap = create("Frame", {
        Position = UDim2.fromOffset(0, 42),
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, frame)
    self.Wrap = wrap

    local body = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, wrap)
    self.Body = body
    addPadding(body, 6, 6, 2, 6)
    create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    win:_connect(body:GetPropertyChangedSignal("AbsoluteSize"), function()
        if not self.Collapsed and not self.Animating then
            local height = body.AbsoluteSize.Y
            if height > 0 then
                wrap.Size = UDim2.new(1, 0, 0, height)
            end
        end
    end)

    task.defer(function()
        if self.Window.Destroyed then
            return
        end
        if not self.Collapsed then
            local height = body.AbsoluteSize.Y
            if height > 0 then
                wrap.Size = UDim2.new(1, 0, 0, height)
            end
        end
    end)
end

function Section:RefreshHeight()
    if self.Window.Destroyed or self.Collapsed or self.Animating then
        return
    end
    local height = self.Body.AbsoluteSize.Y
    if height > 0 then
        self.Wrap.Size = UDim2.new(1, 0, 0, height)
    end
end

function Section:SetCollapsed(state)
    state = state == true
    if state == self.Collapsed and not self.Animating then
        return
    end

    self.Collapsed = state
    self.Animating = true

    local target = 0
    if not state then
        target = self.Body.AbsoluteSize.Y
    end

    local animation = playTween(self.Wrap, 0.24, {
        Size = UDim2.new(1, 0, 0, target),
    }, Enum.EasingStyle.Quint)

    animation.Completed:Connect(function()
        if self.Window.Destroyed then
            return
        end
        self.Animating = false
        if not self.Collapsed then
            self:RefreshHeight()
        end
    end)

    playTween(self.Chevron, 0.22, {
        Rotation = state and 0 or 90,
    }, Enum.EasingStyle.Quint)
end

function Section:_nextOrder()
    self._order = self._order + 1
    return self._order
end

function Section:_newRow(height)
    self._rowCount = self._rowCount + 1

    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Theme.PanelHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)
    self.Window:_corner(8, row)

    if self._rowCount > 1 then
        create("Frame", {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 0, 1),
            BackgroundColor3 = Theme.StrokeSoft,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
        }, row)
    end

    row.MouseEnter:Connect(function()
        playTween(row, 0.12, { BackgroundTransparency = 0.6 })
    end)
    row.MouseLeave:Connect(function()
        playTween(row, 0.16, { BackgroundTransparency = 1 })
    end)

    return row
end

function Section:_searchable(name, frame, extras)
    if type(name) ~= "string" or name == "" then
        return
    end
    table.insert(self.Searchables, {
        Name = name,
        Frame = frame,
        Extras = extras or {},
    })
end

function Section:AddToggle(config)
    config = config or {}
    local hasDescription = type(config.Description) == "string" and config.Description ~= ""
    local row = self:_newRow(hasDescription and 56 or 42)

    create("TextLabel", {
        Position = UDim2.fromOffset(8, hasDescription and 7 or 12),
        Size = UDim2.new(1, -58, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Name or "Toggle",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    if hasDescription then
        create("TextLabel", {
            Position = UDim2.fromOffset(8, 24),
            Size = UDim2.new(1, -58, 0, 18),
            BackgroundTransparency = 1,
            Text = config.Description,
            FontKey = "medium",
            TextSize = 11,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
    end

    local toggle = makeSwitch(self.Window, row, config.Default == true, config.Callback)

    if config.Flag then
        self.Window:_registerFlag(config.Flag, toggle.Get, function(value, silent)
            toggle.Set(value, silent)
        end)
    end

    self:_searchable(config.Name, row)

    local api = {
        Frame = row,
        Switch = toggle,
    }
    api.Get = function()
        return toggle.Get()
    end
    api.Set = function(first, second, third)
        local nextValue, silent
        if first == api then
            nextValue, silent = second, third
        else
            nextValue, silent = first, second
        end
        toggle.Set(nextValue, silent)
    end
    return api
end

function Section:AddSlider(config)
    config = config or {}
    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100
    if maximum <= minimum then
        maximum = minimum + 1
    end
    local step = tonumber(config.Step) or 1
    if step <= 0 then
        step = 1
    end

    local row = self:_newRow(58)

    create("TextLabel", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.new(1, -70, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Name or "Slider",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local valueBox = create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 8),
        Size = UDim2.fromOffset(48, 20),
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
    }, row)
    self.Window:_corner(6, valueBox)
    addStroke(valueBox, Theme.Stroke, 1, 0.3)

    local valueLabel = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "0",
        FontKey = "mono",
        TextSize = 11,
        TextColor3 = self.Window.Accent,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, valueBox)
    self.Window:_onAccent(function(accent)
        valueLabel.TextColor3 = accent
    end)

    local track = create("Frame", {
        Position = UDim2.fromOffset(8, 38),
        Size = UDim2.new(1, -16, 0, 4),
        BackgroundColor3 = Theme.Stroke,
        BorderSizePixel = 0,
    }, row)
    addCorner(track, 2)

    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self.Window.Accent,
        BorderSizePixel = 0,
    }, track)
    addCorner(fill, 2)
    local fillGradient = addGradient(fill, self.Window.Accent, Theme.AccentSoft, 0)
    self.Window:_onAccent(function(accent, accentSoft)
        fill.BackgroundColor3 = accent
        fillGradient.Color = ColorSequence.new(accent, accentSoft)
    end)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, track)
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    local knobStroke = addStroke(knob, self.Window.Accent, 1.5, 0.1)
    self.Window:_onAccent(function(accent)
        knobStroke.Color = accent
    end)

    local hit = create("TextButton", {
        Position = UDim2.fromOffset(6, 28),
        Size = UDim2.new(1, -12, 0, 24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, row)

    local value = clamp(tonumber(config.Default) or minimum, minimum, maximum)
    value = roundTo(value, step)

    local function formatValue(nextValue)
        if type(config.Format) == "function" then
            local ok, result = pcall(config.Format, nextValue)
            if ok and result ~= nil then
                return tostring(result)
            end
        end
        return prettyNumber(nextValue) .. (config.Suffix or "")
    end

    local function apply(nextValue, silent, instant)
        nextValue = clamp(roundTo(tonumber(nextValue) or minimum, step), minimum, maximum)
        value = nextValue
        local alpha = (value - minimum) / (maximum - minimum)

        if instant then
            fill.Size = UDim2.new(alpha, 0, 1, 0)
            knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        else
            playTween(fill, 0.1, { Size = UDim2.new(alpha, 0, 1, 0) })
            playTween(knob, 0.1, { Position = UDim2.new(alpha, 0, 0.5, 0) })
        end

        valueLabel.Text = formatValue(value)
        if not silent then
            safeSpawn(config.Callback, value)
        end
    end

    local function fromX(x)
        local alpha = (x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
        apply(minimum + (maximum - minimum) * clamp(alpha, 0, 1), false, true)
    end

    local dragging = false
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
            playTween(knob, 0.12, { Size = UDim2.fromOffset(16, 16) }, Enum.EasingStyle.Quint)
        end
    end)

    self.Window:_connect(UserInputService.InputChanged, function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            fromX(input.Position.X)
        end
    end)

    self.Window:_connect(UserInputService.InputEnded, function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            playTween(knob, 0.16, { Size = UDim2.fromOffset(12, 12) }, Enum.EasingStyle.Back)
        end
    end)

    apply(value, true, true)

    if config.Flag then
        self.Window:_registerFlag(config.Flag, function()
            return value
        end, function(nextValue, silent)
            apply(nextValue, silent == true, true)
        end)
    end

    self:_searchable(config.Name, row)

    local api = { Frame = row }
    api.Get = function()
        return value
    end
    api.Set = function(first, second, third)
        local nextValue, silent
        if first == api then
            nextValue, silent = second, third
        else
            nextValue, silent = first, second
        end
        apply(nextValue, silent == true, true)
    end
    return api
end

function Section:AddDropdown(config)
    config = config or {}
    local multi = config.Multi == true
    local window = self.Window

    local field = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)
    addPadding(field, 8, 8, 7, 7)

    create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, field)

    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 15),
        BackgroundTransparency = 1,
        Text = config.Name or "Dropdown",
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 1,
    }, field)

    local trigger = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 2,
    }, field)
    window:_corner(9, trigger)
    local triggerStroke = addStroke(trigger, Theme.Stroke, 1, 0.28)

    local triggerLabel = create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -42, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Placeholder or "Select...",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, trigger)

    local chevron, setChevronColor = makeIcon("chevron", trigger, Theme.Muted, 10)
    chevron.Position = UDim2.new(1, -15, 0.5, 0)
    chevron.Rotation = 90

    local wrapper = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        LayoutOrder = 3,
    }, field)

    local panel = create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Stroke,
        ScrollBarImageTransparency = 0.25,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
    }, wrapper)
    window:_corner(10, panel)
    addStroke(panel, Theme.Stroke, 1, 0.2)

    local inner = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, panel)
    addPadding(inner, 5, 5, 5, 5)
    create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, inner)

    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, inner)
    create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, holder)

    local optionList = {}
    local optionButtons = {}
    local expanded = false
    local dropdown

    local selected
    if multi then
        selected = {}
        if type(config.Default) == "table" then
            for _, defaultOption in ipairs(config.Default) do
                selected[tostring(defaultOption)] = true
            end
        end
    elseif config.Default ~= nil then
        selected = tostring(config.Default)
    end

    local descriptionMap = config.Descriptions or {}

    local function normalizeOptions(options)
        local list = {}
        if type(options) ~= "table" then
            return list
        end

        local isArray = true
        for key in pairs(options) do
            if type(key) ~= "number" then
                isArray = false
                break
            end
        end

        if isArray then
            for _, option in ipairs(options) do
                if type(option) == "table" then
                    local value = option.Value
                    if value == nil then
                        value = option.value
                    end
                    if value == nil then
                        value = option.Label
                    end
                    if value == nil then
                        value = option.label
                    end
                    if value ~= nil then
                        table.insert(list, {
                            Value = tostring(value),
                            Label = tostring(option.Label or option.label or value),
                            Description = option.Description or option.description,
                        })
                    end
                else
                    table.insert(list, {
                        Value = tostring(option),
                        Label = tostring(option),
                    })
                end
            end
        else
            for value, label in pairs(options) do
                table.insert(list, {
                    Value = tostring(value),
                    Label = tostring(label),
                })
            end
            table.sort(list, function(a, b)
                return a.Label < b.Label
            end)
        end

        for _, option in ipairs(list) do
            if not option.Description then
                option.Description = descriptionMap[option.Value] or descriptionMap[option.Label]
            end
            if option.Description == "" then
                option.Description = nil
            end
        end

        return list
    end

    local function labelFor(value)
        for _, option in ipairs(optionList) do
            if option.Value == value then
                return option.Label
            end
        end
        return tostring(value)
    end

    local function isSelected(value)
        if multi then
            return selected[value] == true
        end
        return selected == value
    end

    local function selectedList()
        local list = {}
        if multi then
            for _, option in ipairs(optionList) do
                if selected[option.Value] then
                    table.insert(list, option.Value)
                end
            end
        elseif selected ~= nil then
            table.insert(list, selected)
        end
        return list
    end

    local function refreshTrigger()
        if multi then
            local chosen = selectedList()
            if #chosen == 0 then
                triggerLabel.Text = config.Placeholder or "Select..."
                triggerLabel.TextColor3 = Theme.SubText
            elseif #chosen == 1 then
                triggerLabel.Text = labelFor(chosen[1])
                triggerLabel.TextColor3 = Theme.Text
            else
                triggerLabel.Text = tostring(#chosen) .. " selected"
                triggerLabel.TextColor3 = Theme.Text
            end
        elseif selected ~= nil then
            triggerLabel.Text = labelFor(selected)
            triggerLabel.TextColor3 = Theme.Text
        else
            triggerLabel.Text = config.Placeholder or "Select..."
            triggerLabel.TextColor3 = Theme.SubText
        end
    end

    local function paintOption(optionButton)
        local active = isSelected(optionButton.Value)
        optionButton.Frame.BackgroundColor3 = active and Theme.Stroke or Theme.PanelHover
        optionButton.Frame.BackgroundTransparency = active and 0.12 or 1
        optionButton.Label.TextColor3 = Theme.Text
        optionButton.Check.Visible = active
    end

    local function paintAll()
        for _, optionButton in ipairs(optionButtons) do
            paintOption(optionButton)
        end
    end

    local function panelHeight()
        local height = inner.AbsoluteSize.Y
        if height <= 0 then
            if #optionList == 0 then
                height = 46
            else
                height = 10
                for _, option in ipairs(optionList) do
                    local hasDescription = type(option.Description) == "string" and option.Description ~= ""
                    height = height + (hasDescription and 48 or 34) + 2
                end
            end
        end
        return math.min(height + 4, 214)
    end

    local function collapse()
        if not expanded then
            return
        end
        expanded = false
        if window.OpenDropdown == dropdown then
            window.OpenDropdown = nil
        end
        trigger.BackgroundColor3 = Theme.Field
        triggerStroke.Color = Theme.Stroke
        triggerStroke.Transparency = 0.28
        setChevronColor(Theme.Muted)
        playTween(wrapper, 0.18, {
            Size = UDim2.new(1, 0, 0, 0),
        }, Enum.EasingStyle.Quint)
        playTween(chevron, 0.18, { Rotation = 90 }, Enum.EasingStyle.Quint)
    end

    local function expand()
        if expanded then
            return
        end
        expanded = true
        window:_setOpenDropdown(dropdown)
        trigger.BackgroundColor3 = Theme.Field
        triggerStroke.Color = window.Accent
        triggerStroke.Transparency = 0.05
        setChevronColor(Theme.Text)
        playTween(wrapper, 0.24, {
            Size = UDim2.new(1, 0, 0, panelHeight()),
        }, Enum.EasingStyle.Quint)
        playTween(chevron, 0.24, { Rotation = -90 }, Enum.EasingStyle.Quint)
    end

    local function refreshHeight()
        if window.Destroyed or not expanded then
            return
        end
        wrapper.Size = UDim2.new(1, 0, 0, panelHeight())
    end

    local function rebuildOptions()
        for _, child in ipairs(holder:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
        optionButtons = {}

        if #optionList == 0 then
            create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundTransparency = 1,
                Text = config.EmptyText or "No options available",
                FontKey = "medium",
                TextSize = 11,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                LayoutOrder = 1,
            }, holder)
        else
            for index, option in ipairs(optionList) do
                local hasDescription = type(option.Description) == "string" and option.Description ~= ""
                local optionHeight = hasDescription and 48 or 34
                local labelSize = hasDescription
                    and UDim2.new(1, -36, 0, 17)
                    or UDim2.new(1, -36, 1, 0)

                local button = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, optionHeight),
                    BackgroundColor3 = Theme.PanelHover,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = index,
                }, holder)
                addCorner(button, 7)

                local label = create("TextLabel", {
                    Position = UDim2.fromOffset(10, hasDescription and 6 or 0),
                    Size = labelSize,
                    BackgroundTransparency = 1,
                    Text = option.Label,
                    FontKey = "medium",
                    TextSize = 12,
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, button)

                if hasDescription then
                    create("TextLabel", {
                        Position = UDim2.fromOffset(10, 25),
                        Size = UDim2.new(1, -36, 0, 16),
                        BackgroundTransparency = 1,
                        Text = option.Description,
                        FontKey = "medium",
                        TextSize = 11,
                        TextColor3 = Theme.Muted,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    }, button)
                end

                local check = makeIcon("check", button, Theme.Text, 10)
                check.Position = UDim2.new(1, -13, 0.5, 0)
                check.Visible = false

                local optionButton = {
                    Frame = button,
                    Label = label,
                    Check = check,
                    Value = option.Value,
                }
                table.insert(optionButtons, optionButton)

                button.MouseEnter:Connect(function()
                    if not isSelected(option.Value) then
                        button.BackgroundColor3 = Theme.PanelHover
                        playTween(button, 0.12, { BackgroundTransparency = 0.45 })
                        label.TextColor3 = Theme.Text
                    end
                end)
                button.MouseLeave:Connect(function()
                    paintOption(optionButton)
                end)
                button.MouseButton1Click:Connect(function()
                    if multi then
                        if selected[option.Value] then
                            selected[option.Value] = nil
                        else
                            selected[option.Value] = true
                        end
                        paintAll()
                        refreshTrigger()
                        task.defer(refreshHeight)
                        if config.Callback then
                            safeSpawn(config.Callback, selectedList())
                        end
                    else
                        selected = option.Value
                        paintAll()
                        refreshTrigger()
                        collapse()
                        if config.Callback then
                            safeSpawn(config.Callback, selected)
                        end
                    end
                end)
            end
        end

        paintAll()
        refreshTrigger()
        task.defer(refreshHeight)
    end

    trigger.MouseEnter:Connect(function()
        playTween(trigger, 0.12, { BackgroundColor3 = Theme.PanelHover })
    end)
    trigger.MouseLeave:Connect(function()
        playTween(trigger, 0.12, { BackgroundColor3 = Theme.Field })
    end)
    trigger.MouseButton1Click:Connect(function()
        if expanded then
            collapse()
        else
            expand()
        end
    end)

    window:_connect(UserInputService.InputBegan, function(input)
        if not expanded then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local position = input.Position
        local function inside(gui)
            local absolute = gui.AbsolutePosition
            local size = gui.AbsoluteSize
            return position.X >= absolute.X
                and position.X <= absolute.X + size.X
                and position.Y >= absolute.Y
                and position.Y <= absolute.Y + size.Y
        end
        if not inside(trigger) and not inside(panel) then
            collapse()
        end
    end)

    window:_onAccent(function(accent)
        if expanded then
            triggerStroke.Color = accent
        end
        paintAll()
    end)

    dropdown = {
        Get = function()
            if multi then
                return selectedList()
            end
            return selected
        end,
        Set = function(first, second, third)
            local value, silent
            if first == dropdown then
                value, silent = second, third
            else
                value, silent = first, second
            end
            if multi then
                selected = {}
                if type(value) == "table" then
                    for _, entry in ipairs(value) do
                        selected[tostring(entry)] = true
                    end
                elseif value ~= nil then
                    selected[tostring(value)] = true
                end
            else
                selected = value ~= nil and tostring(value) or nil
            end
            paintAll()
            refreshTrigger()
            if not silent then
                safeSpawn(config.Callback, dropdown:Get())
            end
        end,
        SetOptions = function(first, second)
            local options
            if first == dropdown then
                options = second
            else
                options = first
            end
            optionList = normalizeOptions(options)
            if multi then
                local valid = {}
                for _, option in ipairs(optionList) do
                    if selected[option.Value] then
                        valid[option.Value] = true
                    end
                end
                selected = valid
            elseif selected ~= nil then
                local found = false
                for _, option in ipairs(optionList) do
                    if option.Value == selected then
                        found = true
                        break
                    end
                end
                if not found then
                    selected = nil
                end
            end
            rebuildOptions()
            refreshTrigger()
            refreshHeight()
            return dropdown
        end,
        Collapse = collapse,
        Expand = expand,
        Frame = field,
        Panel = wrapper,
        Trigger = trigger,
    }

    optionList = normalizeOptions(config.Options)
    rebuildOptions()
    refreshTrigger()

    if config.Flag then
        window:_registerFlag(config.Flag, dropdown.Get, function(value, silent)
            dropdown:Set(value, silent)
        end)
    end

    self:_searchable(config.Name, field)
    return dropdown
end

function Section:AddTextbox(config)
    config = config or {}

    local row = self:_newRow(44)
    create("TextLabel", {
        Position = UDim2.fromOffset(8, 13),
        Size = UDim2.new(1, -166, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Name or "Textbox",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local box = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(140, 26),
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
    }, row)
    self.Window:_corner(7, box)
    local boxStroke = addStroke(box, Theme.Stroke, 1, 0.3)

    local textbox = create("TextBox", {
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -16, 1, 0),
        BackgroundTransparency = 1,
        Text = tostring(config.Default or ""),
        PlaceholderText = config.Placeholder or "Type here...",
        PlaceholderColor3 = Theme.Muted,
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, box)

    textbox.Focused:Connect(function()
        boxStroke.Color = self.Window.Accent
        boxStroke.Transparency = 0.15
    end)

    textbox.FocusLost:Connect(function()
        boxStroke.Color = Theme.Stroke
        boxStroke.Transparency = 0.3
        if config.Callback then
            safeSpawn(config.Callback, textbox.Text)
        end
    end)

    if config.Flag then
        self.Window:_registerFlag(config.Flag, function()
            return textbox.Text
        end, function(value, silent)
            textbox.Text = tostring(value or "")
            if not silent and config.Callback then
                safeSpawn(config.Callback, textbox.Text)
            end
        end)
    end

    self:_searchable(config.Name, row)

    local api = {
        Frame = row,
        TextBox = textbox,
    }
    api.Get = function()
        return textbox.Text
    end
    api.Set = function(first, second)
        local nextValue
        if first == api then
            nextValue = second
        else
            nextValue = first
        end
        textbox.Text = tostring(nextValue or "")
    end
    return api
end

function Section:AddKeybind(config)
    config = config or {}

    local row = self:_newRow(44)
    create("TextLabel", {
        Position = UDim2.fromOffset(8, 13),
        Size = UDim2.new(1, -130, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Name or "Keybind",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local button = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(96, 26),
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    self.Window:_corner(7, button)
    local buttonStroke = addStroke(button, Theme.Stroke, 1, 0.3)

    local value = config.Default
    local listening = false
    local token = 0

    local label = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "None",
        FontKey = "mono",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, button)

    local function render()
        if listening then
            label.Text = "Press a key..."
            label.TextColor3 = self.Window.Accent
            buttonStroke.Color = self.Window.Accent
            buttonStroke.Transparency = 0.1
        else
            local name = "None"
            if value ~= nil then
                name = value.Name or tostring(value)
            end
            label.Text = name
            label.TextColor3 = value and Theme.Text or Theme.Muted
            buttonStroke.Color = Theme.Stroke
            buttonStroke.Transparency = 0.3
        end
    end

    local function stop()
        listening = false
        token = token + 1
        render()
    end

    button.MouseButton1Click:Connect(function()
        if listening then
            stop()
            return
        end
        listening = true
        token = token + 1
        local currentToken = token
        render()
        task.delay(4, function()
            if self.Window.Destroyed then
                return
            end
            if listening and token == currentToken then
                stop()
            end
        end)
    end)

    self.Window:_connect(UserInputService.InputBegan, function(input, gameProcessed)
        if not listening or gameProcessed then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape then
            stop()
            return
        end
        value = input.KeyCode
        listening = false
        token = token + 1
        render()
        if config.Callback then
            safeSpawn(config.Callback, value)
        end
    end)

    if config.Flag then
        self.Window:_registerFlag(config.Flag, function()
            return value
        end, function(nextValue, silent)
            value = nextValue
            listening = false
            render()
            if not silent and config.Callback then
                safeSpawn(config.Callback, value)
            end
        end)
    end

    render()
    self:_searchable(config.Name, row)

    local api = {
        Frame = row,
        Button = button,
    }
    api.Get = function()
        return value
    end
    api.Set = function(first, second)
        local nextValue
        if first == api then
            nextValue = second
        else
            nextValue = first
        end
        value = nextValue
        listening = false
        token = token + 1
        render()
    end
    return api
end

function Section:AddButton(config)
    config = config or {}
    local row = self:_newRow(48)

    local button = create("TextButton", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.new(1, -16, 0, 32),
        BackgroundColor3 = config.Accent and self.Window.Accent or Theme.Field,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    self.Window:_corner(8, button)
    local buttonStroke = addStroke(button, Theme.Stroke, 1, config.Accent and 1 or 0.3)

    local label = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = config.Name or "Button",
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, button)

    local scale = create("UIScale", { Scale = 1 }, button)

    button.MouseEnter:Connect(function()
        if config.Accent then
            playTween(button, 0.14, {
                BackgroundColor3 = self.Window.Accent:Lerp(Color3.new(1, 1, 1), 0.1),
            })
        else
            playTween(button, 0.14, { BackgroundColor3 = Theme.PanelHover })
        end
    end)

    button.MouseLeave:Connect(function()
        if config.Accent then
            playTween(button, 0.16, { BackgroundColor3 = self.Window.Accent })
        else
            playTween(button, 0.16, { BackgroundColor3 = Theme.Field })
        end
    end)

    button.MouseButton1Down:Connect(function()
        playTween(scale, 0.1, { Scale = 0.97 }, Enum.EasingStyle.Quint)
    end)

    button.MouseButton1Up:Connect(function()
        playTween(scale, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
    end)

    button.MouseButton1Click:Connect(function()
        if config.Callback then
            safeSpawn(config.Callback)
        end
    end)

    if config.Accent then
        self.Window:_onAccent(function(accent)
            button.BackgroundColor3 = accent
            buttonStroke.Transparency = 1
        end)
    end

    self:_searchable(config.Name, row)

    local api = {
        Frame = row,
        Button = button,
    }
    api.SetText = function(first, second)
        local nextText
        if first == api then
            nextText = second
        else
            nextText = first
        end
        label.Text = tostring(nextText or "")
    end
    return api
end

function Section:AddColorPicker(config)
    config = config or {}

    local row = self:_newRow(44)
    create("TextLabel", {
        Position = UDim2.fromOffset(8, 13),
        Size = UDim2.new(1, -76, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Name or "Color",
        FontKey = "medium",
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local swatch = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(48, 24),
        BackgroundColor3 = self.Window.Accent,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    self.Window:_corner(6, swatch)
    addStroke(swatch, Theme.Stroke, 1, 0.2)

    local wrapper = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)

    local inner = create("Frame", {
        Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Field,
        BorderSizePixel = 0,
    }, wrapper)
    self.Window:_corner(8, inner)
    addStroke(inner, Theme.Stroke, 1, 0.35)
    addPadding(inner, 10, 10, 10, 10)
    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, inner)

    local sv = create("Frame", {
        Size = UDim2.new(1, 0, 0, 100),
        BackgroundColor3 = self.Window.Accent,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 1,
    }, inner)
    self.Window:_corner(7, sv)

    local white = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, sv)
    create("UIGradient", {
        Rotation = 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, white)

    local black = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
    }, sv)
    create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, black)

    local svCursor = create("Frame", {
        Size = UDim2.fromOffset(10, 10),
        Position = UDim2.fromScale(1, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, sv)
    addCorner(svCursor, 5)
    addStroke(svCursor, Color3.new(0, 0, 0), 1, 0.45)

    local svHit = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, sv)

    local hueHolder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, inner)

    local hueBar = create("Frame", {
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = Color3.new(1, 0, 0),
        BorderSizePixel = 0,
    }, hueHolder)
    self.Window:_corner(6, hueBar)

    create("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
            ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
            ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
            ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
            ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
            ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
        }),
    }, hueBar)

    local hueCursor = create("Frame", {
        Size = UDim2.fromOffset(4, 16),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, hueHolder)
    addCorner(hueCursor, 2)
    addStroke(hueCursor, Color3.new(0, 0, 0), 1, 0.45)

    local hueHit = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, hueHolder)

    local bottom = create("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        LayoutOrder = 3,
    }, inner)

    local hexLabel = create("TextLabel", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -105, 1, 0),
        BackgroundTransparency = 1,
        Text = "HEX #FFFFFF",
        FontKey = "mono",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, bottom)

    local presetHolder = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
    }, bottom)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, presetHolder)

    local presetColors = {
        self.Window.Accent,
        Color3.fromRGB(34, 211, 238),
        Color3.fromRGB(52, 211, 153),
        Color3.fromRGB(255, 184, 107),
        Color3.fromRGB(244, 114, 182),
        Color3.fromRGB(255, 94, 112),
    }

    for index, color in ipairs(presetColors) do
        local preset = create("TextButton", {
            Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = index,
        }, presetHolder)
        addCorner(preset, 7)
        addStroke(preset, Theme.Window, 1, 0.4)
    end

    local webColors = Color3.fromRGB(255, 255, 255)
    local hue, saturation, brightness = webColors:ToHSV()
    local current = webColors
    local expanded = false
    local dragMode = nil
    local picker

    local function render()
        current = Color3.fromHSV(hue, saturation, brightness)
        swatch.BackgroundColor3 = current
        sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        svCursor.Position = UDim2.fromScale(saturation, 1 - brightness)
        hueCursor.Position = UDim2.new(hue, 0, 0.5, 0)
        hexLabel.Text = "HEX " .. toHex(current)
    end

    local function commit(silent)
        render()
        if not silent then
            safeSpawn(config.Callback, current)
        end
    end

    local function setFromSV(position)
        local absolute = sv.AbsolutePosition
        local size = sv.AbsoluteSize
        saturation = clamp((position.X - absolute.X) / math.max(1, size.X), 0, 1)
        brightness = 1 - clamp((position.Y - absolute.Y) / math.max(1, size.Y), 0, 1)
        commit(false)
    end

    local function setFromHue(position)
        local absolute = hueBar.AbsolutePosition
        local size = hueBar.AbsoluteSize
        hue = clamp((position.X - absolute.X) / math.max(1, size.X), 0, 1)
        commit(false)
    end

    local function panelHeight()
        local height = inner.AbsoluteSize.Y
        if height <= 0 then
            height = 174
        end
        return height + 4
    end

    local function collapse()
        if not expanded then
            return
        end
        expanded = false
        if self.Window.OpenDropdown == picker then
            self.Window.OpenDropdown = nil
        end
        playTween(wrapper, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
    end

    local function expand()
        if expanded then
            return
        end
        expanded = true
        self.Window:_setOpenDropdown(picker)
        playTween(wrapper, 0.24, {
            Size = UDim2.new(1, 0, 0, panelHeight()),
        }, Enum.EasingStyle.Quint)
    end

    swatch.MouseButton1Click:Connect(function()
        if expanded then
            collapse()
        else
            expand()
        end
    end)

    swatch.MouseEnter:Connect(function()
        playTween(swatch, 0.13, { Size = UDim2.fromOffset(52, 26) })
    end)
    swatch.MouseLeave:Connect(function()
        playTween(swatch, 0.16, { Size = UDim2.fromOffset(48, 24) })
    end)

    svHit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragMode = "sv"
            setFromSV(input.Position)
        end
    end)

    hueHit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragMode = "hue"
            setFromHue(input.Position)
        end
    end)

    self.Window:_connect(UserInputService.InputChanged, function(input)
        if not dragMode then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if dragMode == "sv" then
            setFromSV(input.Position)
        else
            setFromHue(input.Position)
        end
    end)

    self.Window:_connect(UserInputService.InputEnded, function(input)
        if dragMode and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            dragMode = nil
        end
    end)

    for _, preset in ipairs(presetHolder:GetChildren()) do
        if preset:IsA("TextButton") then
            preset.MouseButton1Click:Connect(function()
                hue, saturation, brightness = preset.BackgroundColor3:ToHSV()
                commit(false)
            end)
        end
    end

    self.Window:_connect(UserInputService.InputBegan, function(input)
        if not expanded then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local position = input.Position
        local function inside(gui)
            local absolute = gui.AbsolutePosition
            local size = gui.AbsoluteSize
            return position.X >= absolute.X
                and position.X <= absolute.X + size.X
                and position.Y >= absolute.Y
                and position.Y <= absolute.Y + size.Y
        end
        if not inside(swatch) and not inside(inner) then
            collapse()
        end
    end)

    picker = {
        Set = function(first, second, third)
            local color, silent
            if first == picker then
                color, silent = second, third
            else
                color, silent = first, second
            end
            if typeof(color) ~= "Color3" then
                return
            end
            hue, saturation, brightness = color:ToHSV()
            commit(silent)
        end,
        Get = function()
            return current
        end,
        Collapse = collapse,
        Frame = row,
        Panel = wrapper,
    }

    local startColor = config.Default
    if typeof(startColor) ~= "Color3" then
        startColor = self.Window.Accent
    end
    hue, saturation, brightness = startColor:ToHSV()
    render()

    if config.Flag then
        self.Window:_registerFlag(config.Flag, picker.Get, function(value, silent)
            picker:Set(value, silent)
        end)
    end

    self:_searchable(config.Name, row, { wrapper })
    return picker
end

function Section:AddLabel(text)
    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)
    addPadding(holder, 8, 8, 7, 7)

    local label = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, holder)

    return label
end

function Section:AddParagraph(config)
    config = config or {}
    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)
    addPadding(holder, 8, 8, 8, 8)
    create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, holder)

    if type(config.Title) == "string" and config.Title ~= "" then
        create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = config.Title,
            FontKey = "medium",
            TextSize = 11,
            TextColor3 = Theme.Text,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
        }, holder)
    end

    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = tostring(config.Content or ""),
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 2,
    }, holder)
end

function Section:AddDivider()
    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 13),
        BackgroundTransparency = 1,
        LayoutOrder = self:_nextOrder(),
    }, self.Body)

    create("Frame", {
        Position = UDim2.fromOffset(8, 6),
        Size = UDim2.new(1, -16, 0, 1),
        BackgroundColor3 = Theme.StrokeSoft,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
    }, holder)
end

function Window:_updateScale()
    if self.Destroyed then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local fit = math.min(
        1,
        math.max(0.45, (viewport.X - 40) / ROOT_WIDTH),
        math.max(0.45, (viewport.Y - 40) / ROOT_HEIGHT)
    )
    fit = math.max(fit, 0.45)
    self.BaseScale = fit
    self.UIScale.Scale = fit * self.ScaleMultiplier
end

function Window:SetScale(multiplier)
    self.ScaleMultiplier = clamp(tonumber(multiplier) or 1, 0.65, 1.2)
    self:_updateScale()
end

function Window:ResetPosition()
    self.Root.Position = UDim2.fromScale(0.5, 0.5)
end

function Window:_setOpenDropdown(item)
    local previous = self.OpenDropdown
    if previous and previous ~= item and type(previous.Collapse) == "function" then
        previous:Collapse()
    end
    self.OpenDropdown = item
end

function Window:SelectTab(tab, instant)
    if type(tab) == "string" then
        tab = self:GetTab(tab)
    end
    if not tab or tab.Window ~= self then
        return
    end
    if self.Current == tab then
        if instant then
            tab:Show(true)
        end
        return
    end

    if self.OpenDropdown and type(self.OpenDropdown.Collapse) == "function" then
        self.OpenDropdown:Collapse()
    end

    local previous = self.Current
    self.Current = tab

    for _, other in ipairs(self.Tabs) do
        other:SetActive(other == tab)
    end

    if previous then
        previous:Hide(instant)
    end
    tab:Show(instant)

    self.PageTitle.Text = tab.Name
    self.PageSubtitle.Text = tab.Subtitle or "KepAroya"

    if self.SearchInput.Text ~= "" then
        tab:Filter(self.SearchInput.Text)
    end
end

function Window:GetTab(name)
    for _, tab in ipairs(self.Tabs) do
        if tab.Name == name then
            return tab
        end
    end
    return nil
end

function Window:BindNotifications(switch)
    for _, existing in ipairs(self.NotificationSwitches) do
        if existing == switch then
            switch.Set(self.NotificationsEnabled, true)
            return
        end
    end
    table.insert(self.NotificationSwitches, switch)
    switch.Set(self.NotificationsEnabled, true)
end

function Window:SetNotifications(state)
    self.NotificationsEnabled = state ~= false
    for _, switch in ipairs(self.NotificationSwitches) do
        switch.Set(self.NotificationsEnabled, true)
    end
end

function Window:SetAccent(color)
    if typeof(color) ~= "Color3" then
        return
    end

    self.Accent = color
    local soft = color:Lerp(Color3.new(1, 1, 1), 0.34)

    for _, callback in ipairs(self.AccentTargets) do
        local ok, err = pcall(callback, color, soft)
        if not ok then
            warn("[KepAroyaUI] accent update failed: " .. tostring(err))
        end
    end

    for _, tab in ipairs(self.Tabs) do
        if tab.Active then
            tab.IconSetColor(color)
        end
    end
end

function Window:SetToggleKey(key)
    if type(key) == "string" then
        local ok, result = pcall(function()
            return Enum.KeyCode[key]
        end)
        key = ok and result or nil
    end
    self.ToggleKey = key
end

function Window:SetStatus(text, color)
    if self.StatusLabel then
        self.StatusLabel.Text = tostring(text or "")
    end
    if self.StatusDot and typeof(color) == "Color3" then
        self.StatusDot.BackgroundColor3 = color
    end
end

function Window:Toggle()
    if self.IsOpen then
        self:Minimize()
    else
        self:Restore()
    end
end

function Window:Minimize()
    if not self.IsOpen or self.Destroyed then
        return
    end
    self.IsOpen = false

    if self.OpenDropdown and type(self.OpenDropdown.Collapse) == "function" then
        self.OpenDropdown:Collapse()
    end

    playTween(self.UIScale, 0.16, {
        Scale = self.BaseScale * self.ScaleMultiplier * 0.94,
    }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    task.delay(0.16, function()
        if self.Destroyed or self.IsOpen then
            return
        end
        self.Root.Visible = false
        self.Launcher.Visible = true
        self.LauncherScale.Scale = 0.9
        playTween(self.LauncherScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
end

function Window:Restore()
    if self.IsOpen or self.Destroyed then
        return
    end
    self.IsOpen = true

    if self.Launcher.Visible then
        playTween(self.LauncherScale, 0.14, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.14, function()
            if self.IsOpen and not self.Destroyed then
                self.Launcher.Visible = false
            end
        end)
    end

    self:_updateScale()
    local targetScale = self.BaseScale * self.ScaleMultiplier
    self.Root.Visible = true
    self.UIScale.Scale = targetScale * 0.96
    playTween(self.UIScale, 0.28, { Scale = targetScale }, Enum.EasingStyle.Quint)
end

function Window:_bindInput()
    self:_connect(UserInputService.InputBegan, function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:Toggle()
        end
    end)
end

function Window:_bindDrag()
    local dragAreas = {}

    local topArea = create("Frame", {
        Size = UDim2.new(0, 232, 0, 60),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, self.TopBar)
    table.insert(dragAreas, topArea)

    local sideArea = create("Frame", {
        Size = UDim2.new(1, 0, 0, 92),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, self.Sidebar)
    table.insert(dragAreas, sideArea)

    local dragging = false
    local dragStart = nil
    local startPosition = nil

    for _, area in ipairs(dragAreas) do
        self:_connect(area.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPosition = self.Root.AbsolutePosition
            end
        end)
    end

    self:_connect(UserInputService.InputChanged, function(input)
        if not dragging or not dragStart then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local delta = input.Position - dragStart
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local size = self.Root.AbsoluteSize

        local inset = Vector2.new(0, 0)
        local insetOk, insetValue = pcall(function()
            return GuiService:GetGuiInset()
        end)
        if insetOk and insetValue and insetValue.X and insetValue.Y then
            inset = insetValue
        end

        local minX = inset.X
        local minY = inset.Y
        local maxX = math.max(minX, viewport.X - size.X)
        local maxY = math.max(minY, viewport.Y - size.Y)
        local x = clamp(startPosition.X + delta.X, minX, maxX)
        local y = clamp(startPosition.Y + delta.Y, minY, maxY)

        self.Root.Position = UDim2.fromOffset(
            x + size.X / 2 - inset.X,
            y + size.Y / 2 - inset.Y
        )
    end)

    self:_connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragStart = nil
        end
    end)
end

function Window:GetFlag(name)
    local entry = self.Flags[name]
    if not entry then
        return nil
    end
    local ok, value = pcall(entry.get)
    if ok then
        return value
    end
    return nil
end

function Window:SetFlag(name, value)
    local entry = self.Flags[name]
    if entry then
        pcall(entry.set, value, true)
    end
end

function Window:GetFlags()
    local data = {}
    for name, entry in pairs(self.Flags) do
        local ok, value = pcall(entry.get)
        if ok then
            data[name] = value
        end
    end
    return data
end

function Window:LoadFlags(data)
    if type(data) ~= "table" then
        return
    end
    for name, value in pairs(data) do
        local entry = self.Flags[name]
        if entry then
            pcall(entry.set, value, true)
        end
    end
end

function Window:Notify(config)
    if not self.NotificationsEnabled or self.Destroyed then
        return nil
    end
    if type(config) == "string" then
        config = { Text = config }
    end
    config = config or {}

    local kind = config.Type or "info"
    local color = self.Accent
    if kind == "success" then
        color = Theme.Good
    elseif kind == "warning" or kind == "warn" then
        kind = "warning"
        color = Theme.Warn
    elseif kind == "error" then
        color = Theme.Bad
    end
    if typeof(config.Color) == "Color3" then
        color = config.Color
    end

    self.NotificationSerial = self.NotificationSerial + 1

    local card = create("Frame", {
        Size = UDim2.fromOffset(300, 74),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = self.NotificationSerial,
        ZIndex = 60,
    }, self.NotificationList)
    addCorner(card, 12)
    addStroke(card, Theme.Stroke, 1, 0.32)

    local cardScale = create("UIScale", { Scale = 0.94 }, card)

    create("Frame", {
        Size = UDim2.fromOffset(3, 74),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
    }, card)

    local dot = create("Frame", {
        Position = UDim2.fromOffset(14, 14),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
    }, card)
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    create("TextLabel", {
        Position = UDim2.fromOffset(26, 8),
        Size = UDim2.new(1, -50, 0, 18),
        BackgroundTransparency = 1,
        Text = tostring(config.Title or "KepAroya"),
        FontKey = "bold",
        TextSize = 11,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    create("TextLabel", {
        Position = UDim2.fromOffset(14, 29),
        Size = UDim2.new(1, -28, 0, 32),
        BackgroundTransparency = 1,
        Text = tostring(config.Text or ""),
        FontKey = "medium",
        TextSize = 11,
        TextColor3 = Theme.SubText,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
    }, card)

    local close = create("TextButton", {
        Position = UDim2.fromOffset(276, 7),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 2,
    }, card)
    addCorner(close, 5)
    local closeIcon, setCloseColor = makeIcon("close", close, Theme.Muted, 8)
    closeIcon.Position = UDim2.fromScale(0.5, 0.5)
    close.MouseEnter:Connect(function()
        setCloseColor(Theme.Text)
    end)
    close.MouseLeave:Connect(function()
        setCloseColor(Theme.Muted)
    end)

    local progress = create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, card)

    local record = { Card = card }
    local dismissed = false

    local function removeRecord()
        for index, entry in ipairs(self.NotificationRecords) do
            if entry == record then
                table.remove(self.NotificationRecords, index)
                break
            end
        end
    end

    local function dismiss()
        if dismissed then
            return
        end
        dismissed = true
        removeRecord()

        if self.Destroyed or not card.Parent then
            if card.Parent then
                card:Destroy()
            end
            return
        end

        local shrink = playTween(cardScale, 0.16, { Scale = 0.95 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        shrink.Completed:Connect(function()
            if self.Destroyed then
                return
            end
            if card.Parent then
                card:Destroy()
            end
        end)
    end

    record.Dismiss = dismiss
    close.MouseButton1Click:Connect(dismiss)

    table.insert(self.NotificationRecords, record)
    while #self.NotificationRecords > 4 do
        local oldest = self.NotificationRecords[1]
        if oldest and oldest.Dismiss then
            oldest.Dismiss()
        else
            break
        end
    end

    playTween(cardScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)

    local duration = tonumber(config.Duration) or 4.5
    if duration > 0 then
        playTween(progress, duration, {
            Size = UDim2.new(0, 0, 0, 2),
        }, Enum.EasingStyle.Linear)
        task.delay(duration, function()
            if not self.Destroyed then
                dismiss()
            end
        end)
    else
        progress.Visible = false
    end

    return record
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self.IsOpen = false

    for _, connection in ipairs(self.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    self.Connections = {}

    for _, animation in ipairs(self.Tweens) do
        pcall(function()
            animation:Cancel()
        end)
    end
    self.Tweens = {}

    if self.Gui then
        self.Gui:Destroy()
    end
    if self.LauncherGui then
        self.LauncherGui:Destroy()
    end

    self.Tabs = {}
    self.Flags = {}
    self.NotificationRecords = {}
end

function Library.new(options)
    options = options or {}

    local self = setmetatable({}, Window)
    self.Options = options
    self.TitleText = options.Title or "KepAroya"
    self.SubtitleText = options.Subtitle or "Beta Script"
    self.Accent = options.Accent or Theme.Accent
    self.NotificationsEnabled = options.Notifications ~= false
    self.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
    self.ScaleMultiplier = 1
    self.BaseScale = 1

    self.AccentTargets = {}
    self.Connections = {}
    self.Tweens = {}
    self.Flags = {}
    self.Tabs = {}
    self.Current = nil
    self.OpenDropdown = nil
    self.NotificationSwitches = {}
    self.NotificationRecords = {}
    self.NotificationSerial = 0

    self.Destroyed = false
    self.IsOpen = true

    local localPlayer = Players.LocalPlayer
    if options.User and options.User.Name then
        self.UserName = tostring(options.User.Name)
    elseif localPlayer then
        self.UserName = localPlayer.DisplayName
    else
        self.UserName = "Player"
    end
    if options.User and options.User.Sub then
        self.UserSubText = tostring(options.User.Sub)
    else
        self.UserSubText = "Ready"
    end

    local parent = options.Parent
    if not parent then
        local ok, customParent = pcall(function()
            local environment = getExecutorEnv()
            local gethuiFunc = environment.gethui or gethui
            if type(gethuiFunc) == "function" then
                return gethuiFunc()
            end
            return nil
        end)
        if ok and customParent then
            parent = customParent
        end
    end
    if not parent then
        if not localPlayer then
            error("KepAroyaUI must be created on the client, or pass a Parent.")
        end
        parent = localPlayer:WaitForChild("PlayerGui")
    end

    local gui = create("ScreenGui", {
        Name = "KepAroyaUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = options.DisplayOrder or 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)
    self.Gui = gui

    self:_buildRoot(gui)
    self:_buildSidebar()
    self:_buildContent()
    self:_buildNotifications()
    self:_buildLauncher()

    task.spawn(function()
        local resolved = resolveLogo(options.Logo)
        if resolved == "" or self.Destroyed then
            return
        end
        if self.LogoImage and self.LogoImage.Parent then
            self.LogoImage.Image = resolved
        end
        if self.LauncherLogo and self.LauncherLogo.Parent then
            self.LauncherLogo.Image = resolved
        end

        local preloadOk = pcall(function()
            ContentProvider:PreloadAsync({ self.LogoImage, self.LauncherLogo })
        end)
        if preloadOk and not self.Destroyed then
            if self.Monogram then
                self.Monogram.Visible = false
            end
            if self.LauncherMonogram then
                self.LauncherMonogram.Visible = false
            end
        end
    end)

    self:SetAccent(self.Accent)
    self:_bindInput()
    self:_bindDrag()
    self:_updateScale()

    local function watchCamera()
        local camera = workspace.CurrentCamera
        if camera then
            self:_connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                self:_updateScale()
            end)
        end
    end
    watchCamera()
    self:_connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
        watchCamera()
        self:_updateScale()
    end)

    local targetScale = self.BaseScale * self.ScaleMultiplier
    self.UIScale.Scale = targetScale * 0.94

    task.defer(function()
        if self.Destroyed then
            return
        end
        playTween(self.UIScale, 0.5, { Scale = targetScale }, Enum.EasingStyle.Quint)
    end)

    return self
end

return Library

end)()

local UIMainTab = (function()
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

end)()

local environment = _G
if type(getgenv) == "function" then
    local envOk, envValue = pcall(getgenv)
    if envOk and type(envValue) == "table" then
        environment = envValue
    end
end

local previous = environment.KepAroyaWindow or _G.KepAroyaWindow

if previous and type(previous.Destroy) == "function" then
    pcall(function()
        previous:Destroy()
    end)
end

local guiParent = nil
local gethuiFunc = environment.gethui or gethui
if type(gethuiFunc) == "function" then
    local ok, parent = pcall(gethuiFunc)
    if ok and parent then
        guiParent = parent
    end
end
if not guiParent then
    local localPlayer = game:GetService("Players").LocalPlayer
    if localPlayer then
        local ok, parent = pcall(function()
            return localPlayer:WaitForChild("PlayerGui")
        end)
        if ok then
            guiParent = parent
        end
    end
end
if guiParent then
    for _, guiName in ipairs({ "KepAroyaUI", "KepAroyaUILauncher" }) do
        local oldGui = guiParent:FindFirstChild(guiName)
        if oldGui then
            pcall(function()
                oldGui:Destroy()
            end)
        end
    end
end

local buildOptions = environment.KepAroyaOptions
if type(buildOptions) ~= "table" then
    buildOptions = {}
end
buildOptions.Library = Library

local Window = UIMainTab.Build(buildOptions)

environment.KepAroyaWindow = Window
environment.KepAroyaUI = {
    Library = Library,
    UIMainTab = UIMainTab,
    Window = Window,
}

_G.KepAroyaWindow = Window
_G.KepAroyaUI = environment.KepAroyaUI

return Window
