-- CataForge UI Library v1.0.0
-- Fork of Fluent. Skeuomorphic 3D depth, searchable dropdowns,
-- keybind capture, HSV color picker, bar/line charts,
-- rich notifications, built-in save & interface managers.
-- MIT License

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")
local LocalPlayer      = Players.LocalPlayer
local Mouse            = LocalPlayer:GetMouse()
local Camera           = workspace.CurrentCamera

local ProtectGui = (syn and syn.protect_gui) or (protectgui) or function() end
local GUI = Instance.new("ScreenGui")
GUI.Name           = "CataForge"
GUI.ResetOnSpawn   = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.DisplayOrder   = 999
GUI.Parent = RunService:IsStudio() and LocalPlayer.PlayerGui or game:GetService("CoreGui")
ProtectGui(GUI)

-- util

local function Tween(obj, t, style, dir, props)
    return TweenService:Create(obj,
        TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
        props)
end
local function TPlay(obj, t, props)
    Tween(obj, t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, props):Play()
end
local function SpringPlay(obj, props, spd)
    Tween(obj, spd or 0.35, Enum.EasingStyle.Spring, Enum.EasingDirection.Out, props):Play()
end
local function LerpN(a, b, t) return a + (b - a) * t end
local function Clamp(n, lo, hi) return math.clamp(n, lo, hi) end

local function ColorToHex(c)
    return string.format("%02X%02X%02X",
        math.round(c.R*255), math.round(c.G*255), math.round(c.B*255))
end
local function HexToColor(hex)
    hex = hex:gsub("[^%x]","")
    if #hex < 6 then return Color3.new(1,1,1) end
    return Color3.fromRGB(
        tonumber(hex:sub(1,2),16) or 255,
        tonumber(hex:sub(3,4),16) or 255,
        tonumber(hex:sub(5,6),16) or 255)
end

local Signals = {}
local function Conn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(Signals, c)
    return c
end
local function DisconnectAll()
    for _, c in ipairs(Signals) do pcall(function() c:Disconnect() end) end
    Signals = {}
end

-- themes

local ThemeList = {
    Dark = {
        Name           = "Dark",
        Accent         = Color3.fromRGB(130,80,255),
        WindowBG       = Color3.fromRGB(16,16,22),
        SidebarBG      = Color3.fromRGB(12,12,18),
        Surface        = Color3.fromRGB(24,24,34),
        SurfaceRaised  = Color3.fromRGB(34,34,46),
        SurfaceSunken  = Color3.fromRGB(14,14,20),
        Border         = Color3.fromRGB(50,50,68),
        BorderBright   = Color3.fromRGB(80,80,108),
        BevelHighlight = Color3.new(1,1,1),
        BevelShadow    = Color3.new(0,0,0),
        Tab            = Color3.fromRGB(100,100,130),
        TabSelected    = Color3.fromRGB(200,200,220),
        Element        = Color3.fromRGB(200,200,220),
        ElementBG      = Color3.fromRGB(28,28,38),
        ElementTrans   = 0.88,
        HoverChange    = 0.06,
        Text           = Color3.fromRGB(225,225,238),
        SubText        = Color3.fromRGB(140,140,160),
        DimText        = Color3.fromRGB(90,90,110),
        Toggle         = Color3.fromRGB(80,80,105),
        ToggleOn       = Color3.new(1,1,1),
        SliderRail     = Color3.fromRGB(40,40,56),
        Input          = Color3.fromRGB(200,200,220),
        InputBG        = Color3.fromRGB(18,18,26),
        InputFocus     = Color3.fromRGB(130,80,255),
        NotifBG        = Color3.fromRGB(26,26,36),
        NotifBorder    = Color3.fromRGB(55,55,75),
        DialogBG       = Color3.fromRGB(22,22,30),
        DialogBorder   = Color3.fromRGB(60,60,80),
    },
    Midnight = {
        Name = "Midnight",
        Accent=Color3.fromRGB(50,160,255), WindowBG=Color3.fromRGB(10,12,20),
        SidebarBG=Color3.fromRGB(8,10,17), Surface=Color3.fromRGB(16,19,32),
        SurfaceRaised=Color3.fromRGB(24,28,46), SurfaceSunken=Color3.fromRGB(8,10,18),
        Border=Color3.fromRGB(35,45,75), BorderBright=Color3.fromRGB(55,70,120),
        BevelHighlight=Color3.new(1,1,1), BevelShadow=Color3.new(0,0,0),
        Tab=Color3.fromRGB(80,100,150), TabSelected=Color3.fromRGB(180,200,240),
        Element=Color3.fromRGB(180,200,240), ElementBG=Color3.fromRGB(18,22,38),
        ElementTrans=0.88, HoverChange=0.06,
        Text=Color3.fromRGB(210,220,245), SubText=Color3.fromRGB(120,140,180),
        DimText=Color3.fromRGB(70,85,120), Toggle=Color3.fromRGB(60,80,130),
        ToggleOn=Color3.new(1,1,1), SliderRail=Color3.fromRGB(25,32,58),
        Input=Color3.fromRGB(180,200,240), InputBG=Color3.fromRGB(12,15,26),
        InputFocus=Color3.fromRGB(50,160,255), NotifBG=Color3.fromRGB(18,22,36),
        NotifBorder=Color3.fromRGB(40,55,95), DialogBG=Color3.fromRGB(15,18,30),
        DialogBorder=Color3.fromRGB(45,60,100),
    },
    Carbon = {
        Name = "Carbon",
        Accent=Color3.fromRGB(255,120,40), WindowBG=Color3.fromRGB(14,14,14),
        SidebarBG=Color3.fromRGB(10,10,10), Surface=Color3.fromRGB(20,20,20),
        SurfaceRaised=Color3.fromRGB(30,30,30), SurfaceSunken=Color3.fromRGB(10,10,10),
        Border=Color3.fromRGB(45,45,45), BorderBright=Color3.fromRGB(70,70,70),
        BevelHighlight=Color3.new(1,1,1), BevelShadow=Color3.new(0,0,0),
        Tab=Color3.fromRGB(110,110,110), TabSelected=Color3.fromRGB(210,210,210),
        Element=Color3.fromRGB(210,210,210), ElementBG=Color3.fromRGB(22,22,22),
        ElementTrans=0.88, HoverChange=0.06,
        Text=Color3.fromRGB(220,220,220), SubText=Color3.fromRGB(130,130,130),
        DimText=Color3.fromRGB(80,80,80), Toggle=Color3.fromRGB(80,80,80),
        ToggleOn=Color3.new(1,1,1), SliderRail=Color3.fromRGB(28,28,28),
        Input=Color3.fromRGB(210,210,210), InputBG=Color3.fromRGB(14,14,14),
        InputFocus=Color3.fromRGB(255,120,40), NotifBG=Color3.fromRGB(20,20,20),
        NotifBorder=Color3.fromRGB(50,50,50), DialogBG=Color3.fromRGB(18,18,18),
        DialogBorder=Color3.fromRGB(55,55,55),
    },
    Amethyst = {
        Name = "Amethyst",
        Accent=Color3.fromRGB(200,100,255), WindowBG=Color3.fromRGB(18,14,28),
        SidebarBG=Color3.fromRGB(14,10,22), Surface=Color3.fromRGB(26,20,40),
        SurfaceRaised=Color3.fromRGB(38,28,58), SurfaceSunken=Color3.fromRGB(14,10,22),
        Border=Color3.fromRGB(60,40,90), BorderBright=Color3.fromRGB(90,60,130),
        BevelHighlight=Color3.new(1,1,1), BevelShadow=Color3.new(0,0,0),
        Tab=Color3.fromRGB(120,90,155), TabSelected=Color3.fromRGB(220,190,255),
        Element=Color3.fromRGB(220,190,255), ElementBG=Color3.fromRGB(28,22,42),
        ElementTrans=0.88, HoverChange=0.06,
        Text=Color3.fromRGB(230,215,250), SubText=Color3.fromRGB(150,120,190),
        DimText=Color3.fromRGB(90,70,120), Toggle=Color3.fromRGB(90,60,130),
        ToggleOn=Color3.new(1,1,1), SliderRail=Color3.fromRGB(32,22,50),
        Input=Color3.fromRGB(220,190,255), InputBG=Color3.fromRGB(18,12,28),
        InputFocus=Color3.fromRGB(200,100,255), NotifBG=Color3.fromRGB(24,18,36),
        NotifBorder=Color3.fromRGB(65,45,95), DialogBG=Color3.fromRGB(20,14,32),
        DialogBorder=Color3.fromRGB(70,48,105),
    },
    Arctic = {
        Name = "Arctic",
        Accent=Color3.fromRGB(30,120,220), WindowBG=Color3.fromRGB(235,238,245),
        SidebarBG=Color3.fromRGB(220,224,232), Surface=Color3.fromRGB(248,249,252),
        SurfaceRaised=Color3.new(1,1,1), SurfaceSunken=Color3.fromRGB(215,218,228),
        Border=Color3.fromRGB(195,200,215), BorderBright=Color3.fromRGB(165,170,190),
        BevelHighlight=Color3.new(1,1,1), BevelShadow=Color3.fromRGB(180,185,200),
        Tab=Color3.fromRGB(100,110,140), TabSelected=Color3.fromRGB(20,30,70),
        Element=Color3.fromRGB(80,90,120), ElementBG=Color3.fromRGB(250,251,254),
        ElementTrans=0.0, HoverChange=0.05,
        Text=Color3.fromRGB(30,35,55), SubText=Color3.fromRGB(100,108,135),
        DimText=Color3.fromRGB(160,165,185), Toggle=Color3.fromRGB(180,185,205),
        ToggleOn=Color3.new(1,1,1), SliderRail=Color3.fromRGB(210,214,226),
        Input=Color3.fromRGB(80,90,120), InputBG=Color3.fromRGB(240,242,248),
        InputFocus=Color3.fromRGB(30,120,220), NotifBG=Color3.fromRGB(245,247,252),
        NotifBorder=Color3.fromRGB(190,196,215), DialogBG=Color3.fromRGB(240,242,250),
        DialogBorder=Color3.fromRGB(185,192,212),
    },
}
ThemeList.Names = {"Dark","Midnight","Carbon","Amethyst","Arctic"}

-- creator / theme registry

local Registry = {}
local Library  -- forward ref

local DefaultProps = {
    Frame          = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0},
    CanvasGroup    = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0},
    ScrollingFrame = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0, ScrollBarImageColor3=Color3.new(1,1,1)},
    TextLabel      = {BackgroundTransparency=1, BorderSizePixel=0, TextColor3=Color3.new(0,0,0), Text=""},
    TextButton     = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0, AutoButtonColor=false, TextColor3=Color3.new(0,0,0), Text=""},
    TextBox        = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0, ClearTextOnFocus=false, TextColor3=Color3.new(0,0,0), Text=""},
    ImageLabel     = {BackgroundTransparency=1, BorderSizePixel=0},
    ImageButton    = {BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0, AutoButtonColor=false},
}

local function GetTheme(key)
    local t = ThemeList[Library and Library.Theme or "Dark"]
    return (t and t[key]) or ThemeList.Dark[key]
end

local function New(class, props, children)
    local obj = Instance.new(class)
    for k, v in pairs(DefaultProps[class] or {}) do obj[k] = v end
    for k, v in pairs(props or {}) do
        if k ~= "ThemeTag" then pcall(function() obj[k] = v end) end
    end
    if props and props.ThemeTag then
        Registry[obj] = props.ThemeTag
        for prop, key in pairs(props.ThemeTag) do
            pcall(function() obj[prop] = GetTheme(key) end)
        end
    end
    for _, child in pairs(children or {}) do
        if child then child.Parent = obj end
    end
    return obj
end

local function TagObject(obj, tags)
    Registry[obj] = tags
    for prop, key in pairs(tags) do
        pcall(function() obj[prop] = GetTheme(key) end)
    end
end

local function UpdateTheme()
    for obj, tags in pairs(Registry) do
        if obj and obj.Parent then
            for prop, key in pairs(tags) do
                pcall(function() obj[prop] = GetTheme(key) end)
            end
        else
            Registry[obj] = nil
        end
    end
end

-- 3d depth helpers

local function AddBevel(frame, raised)
    local grad = Instance.new("UIGradient")
    grad.Rotation = raised ~= false and 135 or 315
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(1,1,1)),
        ColorSequenceKeypoint.new(1, Color3.new(0,0,0)),
    })
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   raised ~= false and 0.50 or 0.72),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1,   raised ~= false and 0.72 or 0.50),
    })
    grad.Parent = frame
    return grad
end

local function AddTopHighlight(frame)
    return New("Frame", {
        Size = UDim2.new(1,-4,0,1),
        Position = UDim2.new(0,2,0,1),
        BackgroundColor3 = Color3.new(1,1,1),
        BackgroundTransparency = 0.70,
        ZIndex = frame.ZIndex + 2,
        Parent = frame,
    })
end

local function AddShadow(frame, alpha)
    alpha = alpha or 0.60
    local sh = New("Frame", {
        Size = UDim2.new(1,6,1,6),
        Position = UDim2.new(0,-3,0,3),
        BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = alpha,
        ZIndex = frame.ZIndex - 1,
        Parent = frame.Parent,
    })
    local corner = frame:FindFirstChildOfClass("UICorner")
    if corner then
        Instance.new("UICorner", sh).CornerRadius = corner.CornerRadius
    end
    return sh
end

-- notifications

local NotifHolder = New("Frame", {
    Position = UDim2.new(1,-22,1,-22),
    Size = UDim2.new(0,320,1,-22),
    AnchorPoint = Vector2.new(1,1),
    BackgroundTransparency = 1,
    ZIndex = 100,
    Parent = GUI,
}, {
    New("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0,10),
    }),
})

local function Notify(Config)
    Config = Config or {}
    Config.Title      = Config.Title or "CataForge"
    Config.Content    = Config.Content or ""
    Config.SubContent = Config.SubContent or ""
    Config.Type       = Config.Type or "info"

    local typeColors = {
        info    = Color3.fromRGB(130,80,255),
        success = Color3.fromRGB(60,200,100),
        warning = Color3.fromRGB(255,180,40),
        error   = Color3.fromRGB(255,60,60),
    }
    local accent = typeColors[Config.Type] or typeColors.info
    local notif = {}
    local closed = false

    local Outer = New("Frame", {
        Size = UDim2.new(1,0,0,0),
        BackgroundTransparency = 1,
        Parent = NotifHolder,
    })

    New("Frame", {
        Size = UDim2.new(1,8,1,8),
        Position = UDim2.new(0,-4,0,4),
        BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = 0.55,
        ZIndex = 98,
        Parent = Outer,
    }, {New("UICorner", {CornerRadius=UDim.new(0,10)})})

    local Root = New("Frame", {
        Size = UDim2.new(1,0,1,0),
        Position = UDim2.new(1,12,0,0),
        ZIndex = 99,
        Parent = Outer,
        ThemeTag = {BackgroundColor3="NotifBG"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,9)}),
        New("UIStroke", {Color=accent, Transparency=0.55, Thickness=1.5}),
    })
    AddBevel(Root, true)

    New("Frame", {
        Size = UDim2.new(0,3,1,-16),
        Position = UDim2.new(0,0,0,8),
        BackgroundColor3 = accent,
        ZIndex = 100,
        Parent = Root,
    }, {New("UICorner", {CornerRadius=UDim.new(0,2)})})

    New("TextLabel", {
        Position = UDim2.new(0,14,0,12),
        Size = UDim2.new(1,-40,0,14),
        Text = Config.Title,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        ZIndex = 101,
        Parent = Root,
        ThemeTag = {TextColor3="Text"},
    })

    New("TextLabel", {
        Position = UDim2.new(0,14,0,32),
        Size = UDim2.new(1,-28,0,12),
        Text = Config.Content,
        TextSize = 12,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        ZIndex = 101,
        Parent = Root,
        ThemeTag = {TextColor3="SubText"},
    })

    if Config.SubContent ~= "" then
        New("TextLabel", {
            Position = UDim2.new(0,14,0,48),
            Size = UDim2.new(1,-28,0,12),
            Text = Config.SubContent,
            TextSize = 11,
            TextWrapped = true,
            AutomaticSize = Enum.AutomaticSize.Y,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
            ZIndex = 101,
            Parent = Root,
            ThemeTag = {TextColor3="DimText"},
        })
    end

    local CloseBtn = New("TextButton", {
        Position = UDim2.new(1,-24,0,8),
        Size = UDim2.new(0,18,0,18),
        Text = "×",
        TextSize = 18,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        BackgroundTransparency = 1,
        ZIndex = 102,
        Parent = Root,
        ThemeTag = {TextColor3="SubText"},
    })

    local totalH = Config.SubContent ~= "" and 74 or 60

    if Config.Duration then
        local ProgBG = New("Frame", {
            Size = UDim2.new(1,-14,0,2),
            Position = UDim2.new(0,7,1,-6),
            BackgroundTransparency = 0.7,
            ZIndex = 101,
            Parent = Root,
            ThemeTag = {BackgroundColor3="Border"},
        }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
        local Fill = New("Frame", {
            Size = UDim2.new(1,0,1,0),
            BackgroundColor3 = accent,
            ZIndex = 102,
            Parent = ProgBG,
        }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
        TPlay(Fill, Config.Duration, {Size=UDim2.new(0,0,1,0)})
        totalH = totalH + 8
    end

    if Config.Buttons then
        for _, btnCfg in ipairs(Config.Buttons) do
            local btn = New("TextButton", {
                Size = UDim2.new(0,80,0,22),
                BackgroundColor3 = accent,
                BackgroundTransparency = 0.4,
                Text = btnCfg.Title,
                TextSize = 11,
                FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
                TextColor3 = Color3.new(1,1,1),
                ZIndex = 102,
                Parent = Root,
            }, {New("UICorner", {CornerRadius=UDim.new(0,4)})})
            Conn(btn.MouseButton1Click, function()
                if btnCfg.Callback then btnCfg.Callback() end
                notif:Close()
            end)
        end
    end

    Outer.Size = UDim2.new(1,0,0,totalH)

    function notif:Close()
        if closed then return end
        closed = true
        SpringPlay(Root, {Position=UDim2.new(1,12,0,0)}, 0.3)
        task.delay(0.35, function() Outer:Destroy() end)
    end

    Conn(CloseBtn.MouseButton1Click, function() notif:Close() end)
    SpringPlay(Root, {Position=UDim2.new(0,0,0,0)}, 0.35)
    if Config.Duration then
        task.delay(Config.Duration, function() notif:Close() end)
    end

    return notif
end

-- dialog

local function CreateDialog(Window, Config)
    Library.DialogOpen = true
    local Overlay = New("Frame", {
        Size = UDim2.new(1,0,1,0),
        BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = 0.45,
        ZIndex = 200,
        Parent = Window.Root,
    })
    local DialogFrame = New("Frame", {
        Size = UDim2.new(0,380,0,10),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(0.5,0,0.5,0),
        AutomaticSize = Enum.AutomaticSize.None,
        ZIndex = 201,
        Parent = Overlay,
        ThemeTag = {BackgroundColor3="DialogBG"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,10)}),
        New("UIStroke", {Transparency=0.3, ThemeTag={Color="DialogBorder"}}),
    })
    AddBevel(DialogFrame, true)
    AddShadow(DialogFrame, 0.40)

    New("TextLabel", {
        Position = UDim2.new(0,18,0,16),
        Size = UDim2.new(1,-36,0,20),
        Text = Config.Title or "Dialog",
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        ZIndex = 202,
        Parent = DialogFrame,
        ThemeTag = {TextColor3="Text"},
    })

    New("Frame", {
        Position = UDim2.new(0,0,0,44),
        Size = UDim2.new(1,0,0,1),
        BackgroundTransparency = 0.7,
        ZIndex = 202,
        Parent = DialogFrame,
        ThemeTag = {BackgroundColor3="Border"},
    })

    local ContentLbl = New("TextLabel", {
        Position = UDim2.new(0,18,0,54),
        Size = UDim2.new(1,-36,0,0),
        Text = Config.Content or "",
        TextSize = 13,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        ZIndex = 202,
        Parent = DialogFrame,
        ThemeTag = {TextColor3="SubText"},
    })

    local BtnHolder = New("Frame", {
        Size = UDim2.new(1,-36,0,36),
        BackgroundTransparency = 1,
        ZIndex = 202,
        Parent = DialogFrame,
    }, {
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0,8),
        }),
    })
    BtnHolder.Position = UDim2.new(0,18,0, 58 + ContentLbl.TextBounds.Y + 8)

    local function close()
        Library.DialogOpen = false
        SpringPlay(DialogFrame, {Size=UDim2.new(0,380,0,0)}, 0.25)
        task.delay(0.3, function() Overlay:Destroy() end)
    end

    for _, btnCfg in ipairs(Config.Buttons or {}) do
        local primary = btnCfg.Type == "confirm"
        local btn = New("TextButton", {
            Size = UDim2.new(0,90,0,30),
            BackgroundTransparency = primary and 0 or 0.85,
            Text = btnCfg.Title or "OK",
            TextSize = 12,
            FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
            TextColor3 = Color3.new(1,1,1),
            ZIndex = 203,
            Parent = BtnHolder,
            ThemeTag = {BackgroundColor3 = primary and "Accent" or "SurfaceRaised"},
        }, {New("UICorner", {CornerRadius=UDim.new(0,6)})})
        AddBevel(btn, true)
        Conn(btn.MouseButton1Click, function()
            if btnCfg.Callback then btnCfg.Callback() end
            close()
        end)
    end

    Conn(Overlay.MouseButton1Click, close)
    SpringPlay(DialogFrame, {Size=UDim2.new(0,380,0, BtnHolder.Position.Y.Offset + 46)}, 0.35)
end

-- element base

local function MakeElementFrame(title, desc, parent, hoverable)
    local el = {}

    el.TitleLabel = New("TextLabel", {
        Text = title or "",
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
        Size = UDim2.new(1,0,0,14),
        ThemeTag = {TextColor3="Text"},
    })

    el.DescLabel = New("TextLabel", {
        Text = desc or "",
        TextSize = 12,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        Size = UDim2.new(1,0,0,14),
        Visible = desc ~= nil and desc ~= "",
        ThemeTag = {TextColor3="SubText"},
    })

    el.LabelHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10,0),
        Size = UDim2.new(1,-20,0,0),
    }, {
        New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0,2),
        }),
        New("UIPadding", {
            PaddingTop = UDim.new(0,10),
            PaddingBottom = UDim.new(0,10),
        }),
        el.TitleLabel,
        el.DescLabel,
    })

    el.Frame = New("TextButton", {
        Size = UDim2.new(1,0,0,0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = GetTheme("ElementTrans"),
        Text = "",
        Parent = parent,
        ThemeTag = {BackgroundColor3="ElementBG"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,6)}),
        New("UIStroke", {
            Transparency=0.55, Thickness=1,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
            ThemeTag={Color="Border"},
        }),
        el.LabelHolder,
    })
    AddBevel(el.Frame, true)

    if hoverable then
        local base = GetTheme("ElementTrans")
        Conn(el.Frame.MouseEnter,       function() TPlay(el.Frame,0.12,{BackgroundTransparency=base-0.06}) end)
        Conn(el.Frame.MouseLeave,       function() TPlay(el.Frame,0.15,{BackgroundTransparency=base}) end)
        Conn(el.Frame.MouseButton1Down, function() TPlay(el.Frame,0.08,{BackgroundTransparency=base+0.04}) end)
        Conn(el.Frame.MouseButton1Up,   function() TPlay(el.Frame,0.12,{BackgroundTransparency=base-0.06}) end)
    end

    function el:SetTitle(v) el.TitleLabel.Text = v end
    function el:SetDesc(v)
        el.DescLabel.Text = v or ""
        el.DescLabel.Visible = v ~= nil and v ~= ""
    end
    function el:Destroy() el.Frame:Destroy() end

    return el
end

-- button

local function NewButton(idx, config, container, lib)
    assert(config.Title, "Button needs a Title")
    config.Callback = config.Callback or function() end

    local ef = MakeElementFrame(config.Title, config.Description, container, false)

    New("TextLabel", {
        Text = "›", TextSize = 18,
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-12,0.5,0),
        Size = UDim2.new(0,16,0,16),
        Parent = ef.Frame,
        ThemeTag = {TextColor3="SubText"},
    })

    local base = GetTheme("ElementTrans")
    Conn(ef.Frame.MouseEnter,       function() TPlay(ef.Frame,0.12,{BackgroundTransparency=base-0.06}) end)
    Conn(ef.Frame.MouseLeave,       function() TPlay(ef.Frame,0.15,{BackgroundTransparency=base}) end)
    Conn(ef.Frame.MouseButton1Down, function() TPlay(ef.Frame,0.07,{BackgroundTransparency=base+0.05}) end)
    Conn(ef.Frame.MouseButton1Up,   function()
        TPlay(ef.Frame,0.12,{BackgroundTransparency=base-0.06})
        lib:SafeCallback(config.Callback)
    end)

    return ef
end

-- toggle

local function NewToggle(idx, config, container, lib)
    assert(config.Title, "Toggle needs a Title")
    local toggle = {
        Value    = config.Default or false,
        Callback = config.Callback or function() end,
        Type     = "Toggle",
    }

    local ef = MakeElementFrame(config.Title, config.Description, container, true)
    ef.LabelHolder.Size = UDim2.new(1,-58,0,0)

    local Track = New("Frame", {
        Size = UDim2.fromOffset(38,20),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-12,0.5,0),
        Parent = ef.Frame,
        ThemeTag = {BackgroundColor3="SliderRail"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(1,0)}),
        New("UIStroke", {Transparency=0.5, Thickness=1.2, ThemeTag={Color="Border"}}),
    })
    AddBevel(Track, false)

    local Thumb = New("Frame", {
        Size = UDim2.fromOffset(14,14),
        AnchorPoint = Vector2.new(0,0.5),
        Position = UDim2.new(0,3,0.5,0),
        BackgroundTransparency = 0.3,
        Parent = Track,
        ThemeTag = {BackgroundColor3="Toggle"},
    }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
    AddBevel(Thumb, true)

    function toggle:SetValue(val)
        val = not not val
        toggle.Value = val
        SpringPlay(Thumb, {
            Position = val and UDim2.new(0,21,0.5,0) or UDim2.new(0,3,0.5,0),
            BackgroundTransparency = 0,
        }, 0.3)
        TPlay(Track, 0.25, {
            BackgroundColor3 = val and GetTheme("Accent") or GetTheme("SliderRail"),
        })
        TagObject(Thumb, {BackgroundColor3 = val and "ToggleOn" or "Toggle"})
        lib:SafeCallback(toggle.Callback, val)
        if toggle.Changed then lib:SafeCallback(toggle.Changed, val) end
    end

    function toggle:OnChanged(fn) toggle.Changed = fn fn(toggle.Value) end
    Conn(ef.Frame.MouseButton1Click, function() toggle:SetValue(not toggle.Value) end)
    toggle:SetValue(toggle.Value)
    lib.Options[idx] = toggle
    toggle.SetTitle = ef.SetTitle
    toggle.SetDesc  = ef.SetDesc
    return toggle
end

-- slider

local function NewSlider(idx, config, container, lib)
    assert(config.Title, "Slider needs a Title")
    assert(config.Min ~= nil, "Slider needs Min")
    assert(config.Max ~= nil, "Slider needs Max")

    local slider = {
        Value    = config.Default or config.Min,
        Min      = config.Min,
        Max      = config.Max,
        Rounding = config.Rounding or 0,
        Callback = config.Callback or function() end,
        Type     = "Slider",
    }

    local ef = MakeElementFrame(config.Title, config.Description, container, false)
    ef.LabelHolder.Size = UDim2.new(1,-175,0,0)

    local Rail = New("Frame", {
        Size = UDim2.new(0,150,0,5),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-12,0.5,0),
        Parent = ef.Frame,
        ThemeTag = {BackgroundColor3="SliderRail"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(1,0)}),
        New("UIStroke", {Transparency=0.6, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(Rail, false)

    local Fill = New("Frame", {
        Size = UDim2.new(0,0,1,0),
        Parent = Rail,
        ThemeTag = {BackgroundColor3="Accent"},
    }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
    AddBevel(Fill, true)

    local Knob = New("Frame", {
        Size = UDim2.fromOffset(14,14),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(0,0,0.5,0),
        ZIndex = ef.Frame.ZIndex + 2,
        Parent = Rail,
        ThemeTag = {BackgroundColor3="Accent"},
    }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
    AddBevel(Knob, true)

    local ValueLbl = New("TextLabel", {
        Text = tostring(slider.Value),
        TextSize = 11,
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(0,-6,0.5,0),
        Size = UDim2.new(0,55,0,14),
        TextXAlignment = Enum.TextXAlignment.Right,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        Parent = Rail,
        ThemeTag = {TextColor3="SubText"},
    })

    local dragging = false

    local function setRaw(raw)
        local pct     = Clamp((raw - slider.Min)/(slider.Max - slider.Min), 0, 1)
        local rounded = slider.Rounding == 0
            and math.floor(raw + 0.5)
            or math.floor(raw/slider.Rounding + 0.5) * slider.Rounding
        rounded = Clamp(rounded, slider.Min, slider.Max)
        slider.Value = rounded
        TPlay(Fill, 0.08, {Size=UDim2.new(pct,0,1,0)})
        TPlay(Knob, 0.08, {Position=UDim2.new(pct,0,0.5,0)})
        ValueLbl.Text = tostring(rounded)
        lib:SafeCallback(slider.Callback, rounded)
        if slider.Changed then lib:SafeCallback(slider.Changed, rounded) end
    end

    function slider:SetValue(v) setRaw(v) end
    function slider:OnChanged(fn) slider.Changed = fn fn(slider.Value) end

    Conn(Knob.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    Conn(Knob.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    Conn(Rail.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setRaw(LerpN(slider.Min, slider.Max,
                Clamp((i.Position.X - Rail.AbsolutePosition.X)/Rail.AbsoluteSize.X, 0, 1)))
        end
    end)
    Conn(UserInputService.InputChanged, function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            setRaw(LerpN(slider.Min, slider.Max,
                Clamp((i.Position.X - Rail.AbsolutePosition.X)/Rail.AbsoluteSize.X, 0, 1)))
        end
    end)
    Conn(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    slider:SetValue(slider.Value)
    lib.Options[idx] = slider
    slider.SetTitle = ef.SetTitle
    slider.SetDesc  = ef.SetDesc
    return slider
end

-- dropdown (searchable)

local function NewDropdown(idx, config, container, lib)
    assert(config.Title, "Dropdown needs a Title")
    local dropdown = {
        Values   = config.Values or {},
        Value    = config.Multi and {} or nil,
        Multi    = config.Multi or false,
        Opened   = false,
        Callback = config.Callback or function() end,
        Type     = "Dropdown",
    }

    local ef = MakeElementFrame(config.Title, config.Description, container, false)
    ef.LabelHolder.Size = UDim2.new(1,-175,0,0)

    local InnerBtn = New("TextButton", {
        Size = UDim2.new(0,160,0,30),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-10,0.5,0),
        BackgroundTransparency = 0.85,
        Text = "",
        Parent = ef.Frame,
        ThemeTag = {BackgroundColor3="SurfaceRaised"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,6)}),
        New("UIStroke", {Transparency=0.55, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(InnerBtn, true)

    local DisplayLbl = New("TextLabel", {
        Text = "Select...",
        TextSize = 12,
        AnchorPoint = Vector2.new(0,0.5),
        Position = UDim2.new(0,8,0.5,0),
        Size = UDim2.new(1,-28,1,0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        Parent = InnerBtn,
        ThemeTag = {TextColor3="Text"},
    })

    local Arrow = New("TextLabel", {
        Text = "▾", TextSize = 12,
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-6,0.5,0),
        Size = UDim2.new(0,14,0,14),
        Parent = InnerBtn,
        ThemeTag = {TextColor3="SubText"},
    })

    local List = New("Frame", {
        Size = UDim2.new(1,0,0,0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = ef.Frame,
    })

    local ListInner = New("Frame", {
        Size = UDim2.new(1,-4,0,0),
        Position = UDim2.new(0,2,0,2),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = List,
        ThemeTag = {BackgroundColor3="Surface"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,6)}),
        New("UIStroke", {Transparency=0.5, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(ListInner, false)

    local SearchBox = New("TextBox", {
        Size = UDim2.new(1,-12,0,26),
        Position = UDim2.new(0,6,0,4),
        PlaceholderText = "Search...",
        PlaceholderColor3 = GetTheme("DimText"),
        Text = "",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        BackgroundTransparency = 0.7,
        Parent = ListInner,
        ThemeTag = {BackgroundColor3="SurfaceSunken", TextColor3="Text"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,5)})})

    local OptionHolder = New("ScrollingFrame", {
        Size = UDim2.new(1,-4,0,0),
        Position = UDim2.new(0,2,0,34),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0,0,0,0),
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.5,
        ScrollBarImageColor3 = GetTheme("Accent"),
        Parent = ListInner,
    }, {
        New("UIListLayout", {Padding=UDim.new(0,2), SortOrder=Enum.SortOrder.LayoutOrder}),
        New("UIPadding", {
            PaddingLeft=UDim.new(0,2), PaddingRight=UDim.new(0,2),
            PaddingTop=UDim.new(0,2), PaddingBottom=UDim.new(0,4),
        }),
    })

    local optionBtns = {}

    local function updateDisplay()
        if dropdown.Multi then
            local sel = {}
            for v, b in pairs(dropdown.Value) do if b then table.insert(sel, v) end end
            DisplayLbl.Text = #sel > 0 and table.concat(sel, ", ") or "Select..."
        else
            DisplayLbl.Text = dropdown.Value or "Select..."
        end
    end

    local function buildOptions(filter)
        for _, b in pairs(optionBtns) do b:Destroy() end
        optionBtns = {}
        local count = 0
        for _, val in ipairs(dropdown.Values) do
            if filter == "" or val:lower():find(filter:lower(), 1, true) then
                count += 1
                local selected = dropdown.Multi and (dropdown.Value[val] == true)
                    or (dropdown.Value == val)

                local optBtn = New("TextButton", {
                    Size = UDim2.new(1,0,0,26),
                    BackgroundTransparency = selected and 0.65 or 0.95,
                    Text = "",
                    Parent = OptionHolder,
                    ThemeTag = {BackgroundColor3 = selected and "Accent" or "SurfaceRaised"},
                }, {New("UICorner", {CornerRadius=UDim.new(0,4)})})

                New("TextLabel", {
                    Text = val, TextSize = 12,
                    Position = UDim2.new(0,8,0,0),
                    Size = UDim2.new(1,-16,1,0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
                    Parent = optBtn,
                    ThemeTag = {TextColor3 = selected and "Text" or "SubText"},
                })
                table.insert(optionBtns, optBtn)

                Conn(optBtn.MouseButton1Click, function()
                    if dropdown.Multi then
                        dropdown.Value[val] = not dropdown.Value[val]
                    else
                        dropdown.Value = val
                    end
                    updateDisplay()
                    lib:SafeCallback(dropdown.Callback, dropdown.Value)
                    if dropdown.Changed then lib:SafeCallback(dropdown.Changed, dropdown.Value) end
                    buildOptions(SearchBox.Text)
                    if not dropdown.Multi then dropdown:Toggle(false) end
                end)
            end
        end
        local optH = math.min(count * 28, 140)
        OptionHolder.Size = UDim2.new(1,-4,0,optH)
        OptionHolder.CanvasSize = UDim2.new(0,0,0,count*28)
        ListInner.Size = UDim2.new(1,-4,0,optH+44)
    end

    function dropdown:Toggle(force)
        dropdown.Opened = force ~= nil and force or not dropdown.Opened
        SearchBox.Text  = ""
        buildOptions("")
        local h = dropdown.Opened and (ListInner.Size.Y.Offset + 4) or 0
        TPlay(Arrow, 0.2, {Rotation = dropdown.Opened and 180 or 0})
        TPlay(List, 0.25, {Size = UDim2.new(1,0,0,h)})
    end

    function dropdown:SetValues(vals)
        dropdown.Values = vals
        buildOptions(SearchBox.Text)
    end

    function dropdown:SetValue(val)
        if dropdown.Multi then
            dropdown.Value = type(val) == "table" and val or {}
        else
            dropdown.Value = val
        end
        updateDisplay()
        lib:SafeCallback(dropdown.Callback, dropdown.Value)
    end

    function dropdown:OnChanged(fn) dropdown.Changed = fn fn(dropdown.Value) end

    Conn(InnerBtn.MouseButton1Click, function() dropdown:Toggle() end)
    Conn(SearchBox:GetPropertyChangedSignal("Text"), function() buildOptions(SearchBox.Text) end)
    Conn(UserInputService.InputBegan, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if not dropdown.Opened then return end
        local mp = UserInputService:GetMouseLocation()
        local function outside(obj)
            return mp.X < obj.AbsolutePosition.X or mp.X > obj.AbsolutePosition.X + obj.AbsoluteSize.X
                or mp.Y < obj.AbsolutePosition.Y or mp.Y > obj.AbsolutePosition.Y + obj.AbsoluteSize.Y
        end
        if outside(List) and outside(InnerBtn) then dropdown:Toggle(false) end
    end)

    if config.Default then dropdown:SetValue(config.Default) end
    updateDisplay()
    buildOptions("")
    lib.Options[idx] = dropdown
    dropdown.SetTitle = ef.SetTitle
    dropdown.SetDesc  = ef.SetDesc
    return dropdown
end

-- keybind

local function NewKeybind(idx, config, container, lib)
    assert(config.Title, "Keybind needs a Title")
    local keybind = {
        Value           = config.Default or Enum.KeyCode.Unknown,
        Picking         = false,
        Mode            = config.Mode or "Toggle",
        Toggled         = false,
        Callback        = config.Callback or function() end,
        ChangedCallback = config.ChangedCallback or function() end,
        Type            = "Keybind",
    }

    local ef = MakeElementFrame(config.Title, config.Description, container, true)
    ef.LabelHolder.Size = UDim2.new(1,-110,0,0)

    local KeyBtn = New("TextButton", {
        Size = UDim2.new(0,90,0,26),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-10,0.5,0),
        BackgroundTransparency = 0.80,
        Text = "",
        Parent = ef.Frame,
        ThemeTag = {BackgroundColor3="SurfaceRaised"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,5)}),
        New("UIStroke", {Transparency=0.5, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(KeyBtn, true)

    local KeyLbl = New("TextLabel", {
        Text = type(config.Default) == "string" and config.Default
            or (config.Default and config.Default.Name or "None"),
        TextSize = 12,
        Size = UDim2.new(1,-8,1,0),
        Position = UDim2.new(0,4,0,0),
        TextXAlignment = Enum.TextXAlignment.Center,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
        Parent = KeyBtn,
        ThemeTag = {TextColor3="Text"},
    })

    function keybind:SetValue(kc)
        keybind.Value = kc
        KeyLbl.Text = type(kc) == "string" and kc or (kc and kc.Name or "None")
        lib:SafeCallback(keybind.ChangedCallback, kc)
    end

    function keybind:OnChanged(fn) keybind.Changed = fn fn(keybind.Value) end

    Conn(KeyBtn.MouseButton1Click, function()
        keybind.Picking = not keybind.Picking
        if keybind.Picking then
            KeyLbl.Text = "..."
            TagObject(KeyBtn, {BackgroundColor3="Accent"})
        else
            keybind:SetValue(keybind.Value)
            TagObject(KeyBtn, {BackgroundColor3="SurfaceRaised"})
        end
    end)

    Conn(UserInputService.InputBegan, function(i, gp)
        if gp then return end
        if keybind.Picking and i.KeyCode ~= Enum.KeyCode.Unknown then
            keybind.Picking = false
            TagObject(KeyBtn, {BackgroundColor3="SurfaceRaised"})
            keybind:SetValue(i.KeyCode)
            if keybind.Changed then lib:SafeCallback(keybind.Changed, i.KeyCode) end
        elseif not UserInputService:GetFocusedTextBox() then
            local match = (type(keybind.Value) == "string" and i.KeyCode.Name == keybind.Value)
                or (i.KeyCode == keybind.Value)
            if match then
                if keybind.Mode == "Toggle" then
                    keybind.Toggled = not keybind.Toggled
                    lib:SafeCallback(keybind.Callback, keybind.Toggled)
                else
                    lib:SafeCallback(keybind.Callback, true)
                end
            end
        end
    end)

    lib.Options[idx] = keybind
    keybind.SetTitle = ef.SetTitle
    keybind.SetDesc  = ef.SetDesc
    return keybind
end

-- color picker (HSV)

local function NewColorpicker(idx, config, container, lib)
    assert(config.Title, "Colorpicker needs a Title")
    local cp = {
        Value    = config.Default or Color3.new(1,1,1),
        Callback = config.Callback or function() end,
        Type     = "Colorpicker",
    }
    local h, s, v = cp.Value:ToHSV()

    local ef = MakeElementFrame(config.Title, config.Description, container, false)
    ef.LabelHolder.Size = UDim2.new(1,-54,0,0)

    local Swatch = New("TextButton", {
        Size = UDim2.fromOffset(34,20),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-10,0.5,0),
        BackgroundColor3 = cp.Value,
        Text = "",
        Parent = ef.Frame,
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,4)}),
        New("UIStroke", {Transparency=0.45, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(Swatch, true)

    local Picker = New("Frame", {
        Size = UDim2.new(1,0,0,0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = ef.Frame,
    })

    local PickerInner = New("Frame", {
        Size = UDim2.new(1,-8,0,174),
        Position = UDim2.new(0,4,0,4),
        Parent = Picker,
        ThemeTag = {BackgroundColor3="Surface"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,7)}),
        New("UIStroke", {Transparency=0.5, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(PickerInner, false)

    local SVBox = New("Frame", {
        Size = UDim2.new(1,-12,0,120),
        Position = UDim2.new(0,6,0,6),
        BackgroundColor3 = Color3.fromHSV(h,1,1),
        Parent = PickerInner,
    }, {New("UICorner", {CornerRadius=UDim.new(0,5)})})

    -- white saturation gradient
    local SVWhite = New("Frame", {
        Size = UDim2.new(1,0,1,0),
        BackgroundColor3 = Color3.new(1,1,1),
        Parent = SVBox,
    }, {New("UICorner", {CornerRadius=UDim.new(0,5)})})
    do
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,0),
            NumberSequenceKeypoint.new(1,1),
        })
        g.Parent = SVWhite
    end

    -- black value gradient
    local SVBlack = New("Frame", {
        Size = UDim2.new(1,0,1,0),
        BackgroundColor3 = Color3.new(0,0,0),
        Parent = SVBox,
    }, {New("UICorner", {CornerRadius=UDim.new(0,5)})})
    do
        local g = Instance.new("UIGradient")
        g.Rotation = 90
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),
            NumberSequenceKeypoint.new(1,0),
        })
        g.Parent = SVBlack
    end

    local SVCursor = New("Frame", {
        Size = UDim2.fromOffset(10,10),
        AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundColor3 = Color3.new(1,1,1),
        ZIndex = SVBox.ZIndex + 3,
        Parent = SVBox,
    }, {
        New("UICorner", {CornerRadius=UDim.new(1,0)}),
        New("UIStroke", {Color=Color3.new(0,0,0), Transparency=0.4, Thickness=1.5}),
    })

    local HueBar = New("Frame", {
        Size = UDim2.new(1,-12,0,12),
        Position = UDim2.new(0,6,0,132),
        Parent = PickerInner,
    }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
    do
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0/6, Color3.fromRGB(255,0,0)),
            ColorSequenceKeypoint.new(1/6, Color3.fromRGB(255,255,0)),
            ColorSequenceKeypoint.new(2/6, Color3.fromRGB(0,255,0)),
            ColorSequenceKeypoint.new(3/6, Color3.fromRGB(0,255,255)),
            ColorSequenceKeypoint.new(4/6, Color3.fromRGB(0,0,255)),
            ColorSequenceKeypoint.new(5/6, Color3.fromRGB(255,0,255)),
            ColorSequenceKeypoint.new(1,   Color3.fromRGB(255,0,0)),
        })
        g.Parent = HueBar
    end

    local HueCursor = New("Frame", {
        Size = UDim2.fromOffset(4,20),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(h,0,0.5,0),
        BackgroundColor3 = Color3.new(1,1,1),
        ZIndex = HueBar.ZIndex + 1,
        Parent = HueBar,
    }, {
        New("UICorner", {CornerRadius=UDim.new(1,0)}),
        New("UIStroke", {Color=Color3.new(0,0,0), Transparency=0.3, Thickness=1.5}),
    })

    local HexInput = New("TextBox", {
        Size = UDim2.new(1,-12,0,22),
        Position = UDim2.new(0,6,0,148),
        Text = "#"..ColorToHex(cp.Value),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        BackgroundTransparency = 0.7,
        Parent = PickerInner,
        ThemeTag = {BackgroundColor3="SurfaceSunken", TextColor3="Text"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,5)})})

    local opened = false

    local function updateColor()
        local col = Color3.fromHSV(h, s, v)
        cp.Value = col
        Swatch.BackgroundColor3 = col
        SVBox.BackgroundColor3  = Color3.fromHSV(h, 1, 1)
        HexInput.Text           = "#"..ColorToHex(col)
        SVCursor.Position       = UDim2.new(s, 0, 1-v, 0)
        HueCursor.Position      = UDim2.new(h, 0, 0.5, 0)
        lib:SafeCallback(cp.Callback, col)
        if cp.Changed then lib:SafeCallback(cp.Changed, col) end
    end

    function cp:SetValue(col)
        h, s, v = col:ToHSV()
        cp.Value = col
        updateColor()
    end
    function cp:OnChanged(fn) cp.Changed = fn fn(cp.Value) end

    local draggingSV, draggingH = false, false
    Conn(SVBlack.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingSV = true end
    end)
    Conn(HueBar.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingH = true end
    end)
    Conn(UserInputService.InputChanged, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if draggingSV then
            s = Clamp((i.Position.X - SVBox.AbsolutePosition.X)/SVBox.AbsoluteSize.X, 0, 1)
            v = 1 - Clamp((i.Position.Y - SVBox.AbsolutePosition.Y)/SVBox.AbsoluteSize.Y, 0, 1)
            updateColor()
        end
        if draggingH then
            h = Clamp((i.Position.X - HueBar.AbsolutePosition.X)/HueBar.AbsoluteSize.X, 0, 1)
            updateColor()
        end
    end)
    Conn(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSV = false; draggingH = false
        end
    end)
    Conn(HexInput.FocusLost, function(enter)
        if enter then
            local ok, col = pcall(HexToColor, HexInput.Text)
            if ok and col then h, s, v = col:ToHSV(); updateColor() end
        end
    end)
    Conn(Swatch.MouseButton1Click, function()
        opened = not opened
        TPlay(Picker, 0.25, {Size=UDim2.new(1,0,0, opened and 182 or 0)})
    end)

    updateColor()
    lib.Options[idx] = cp
    cp.SetTitle = ef.SetTitle
    cp.SetDesc  = ef.SetDesc
    return cp
end

-- input

local function NewInput(idx, config, container, lib)
    assert(config.Title, "Input needs a Title")
    local input = {
        Value    = config.Default or "",
        Callback = config.Callback or function() end,
        Type     = "Input",
    }

    local ef = MakeElementFrame(config.Title, config.Description, container, false)
    ef.LabelHolder.Size = UDim2.new(1,-175,0,0)

    local InputFrame = New("Frame", {
        Size = UDim2.new(0,160,0,28),
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-10,0.5,0),
        BackgroundTransparency = 0.75,
        Parent = ef.Frame,
        ThemeTag = {BackgroundColor3="InputBG"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,6)}),
        New("UIStroke", {Transparency=0.55, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(InputFrame, false)

    local TextBox = New("TextBox", {
        Size = UDim2.new(1,-16,1,0),
        Position = UDim2.new(0,8,0,0),
        PlaceholderText = config.Placeholder or "Enter value...",
        PlaceholderColor3 = GetTheme("DimText"),
        Text = input.Value,
        TextSize = 12,
        ClearTextOnFocus = config.ClearOnFocus or false,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
        BackgroundTransparency = 1,
        Parent = InputFrame,
        ThemeTag = {TextColor3="Text"},
    })

    local FocusLine = New("Frame", {
        Size = UDim2.new(0,0,0,1.5),
        AnchorPoint = Vector2.new(0.5,1),
        Position = UDim2.new(0.5,0,1,0),
        Parent = InputFrame,
        ThemeTag = {BackgroundColor3="InputFocus"},
    })

    function input:SetValue(val) input.Value = val; TextBox.Text = val end

    Conn(TextBox.Focused,   function() TPlay(FocusLine,0.2,{Size=UDim2.new(1,0,0,1.5)}) end)
    Conn(TextBox.FocusLost, function(enter)
        TPlay(FocusLine,0.2,{Size=UDim2.new(0,0,0,1.5)})
        input.Value = TextBox.Text
        lib:SafeCallback(input.Callback, TextBox.Text, enter)
        if input.Changed then lib:SafeCallback(input.Changed, TextBox.Text) end
    end)

    lib.Options[idx] = input
    input.SetTitle = ef.SetTitle
    input.SetDesc  = ef.SetDesc
    return input
end

-- paragraph

local function NewParagraph(config, container)
    local el = {}
    el.Frame = New("Frame", {
        Size = UDim2.new(1,0,0,0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = container,
    }, {
        New("UIListLayout", {Padding=UDim.new(0,3), SortOrder=Enum.SortOrder.LayoutOrder}),
        New("UIPadding", {
            PaddingLeft=UDim.new(0,4), PaddingTop=UDim.new(0,2), PaddingBottom=UDim.new(0,4),
        }),
    })
    if config.Title and config.Title ~= "" then
        New("TextLabel", {
            Text=config.Title, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left,
            FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
            Size=UDim2.new(1,0,0,14), AutomaticSize=Enum.AutomaticSize.Y,
            TextWrapped=true, LayoutOrder=1, Parent=el.Frame,
            ThemeTag={TextColor3="Text"},
        })
    end
    if config.Content and config.Content ~= "" then
        New("TextLabel", {
            Text=config.Content, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left,
            FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json"),
            Size=UDim2.new(1,0,0,14), AutomaticSize=Enum.AutomaticSize.Y,
            TextWrapped=true, LayoutOrder=2, Parent=el.Frame,
            ThemeTag={TextColor3="SubText"},
        })
    end
    return el
end

-- chart (bar + line)

local function NewChart(config, container, lib)
    config.Type   = config.Type   or "Bar"
    config.Height = config.Height or 100
    config.Data   = config.Data   or {}
    config.Title  = config.Title  or ""

    local outer = New("Frame", {
        Size = UDim2.new(1,0,0,config.Height+40),
        BackgroundTransparency = 0.88,
        Parent = container,
        ThemeTag = {BackgroundColor3="ElementBG"},
    }, {
        New("UICorner", {CornerRadius=UDim.new(0,6)}),
        New("UIStroke", {Transparency=0.55, Thickness=1, ThemeTag={Color="Border"}}),
    })
    AddBevel(outer, true)

    New("TextLabel", {
        Text=config.Title, TextSize=11,
        Position=UDim2.new(0,10,0,6), Size=UDim2.new(1,-20,0,14),
        TextXAlignment=Enum.TextXAlignment.Left,
        FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
        Parent=outer, ThemeTag={TextColor3="SubText"},
    })

    local Canvas = New("Frame", {
        Position=UDim2.new(0,8,0,24), Size=UDim2.new(1,-16,0,config.Height),
        BackgroundTransparency=0.95, Parent=outer,
        ThemeTag={BackgroundColor3="SurfaceSunken"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,4)})})

    local chart = {}

    function chart:Update(data)
        for _, c in pairs(Canvas:GetChildren()) do
            if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
        end
        if #data == 0 then return end
        local maxVal = 0
        for _, d in pairs(data) do
            local val = type(d) == "table" and d.Value or d
            if val > maxVal then maxVal = val end
        end
        if maxVal == 0 then maxVal = 1 end

        local accent = GetTheme("Accent")
        local n = #data

        if config.Type == "Bar" then
            local bw, gap = 1/n, 0.02
            for i, d in ipairs(data) do
                local val   = type(d) == "table" and d.Value or d
                local label = type(d) == "table" and d.Label or tostring(i)
                local pct   = val/maxVal
                local x, w  = (i-1)*bw + gap/2, bw - gap
                local bar = New("Frame", {
                    Position=UDim2.new(x,0,1-pct,0), Size=UDim2.new(w,0,pct,0),
                    BackgroundColor3=accent, BackgroundTransparency=0.3, Parent=Canvas,
                }, {New("UICorner", {CornerRadius=UDim.new(0,3)})})
                AddBevel(bar, true)
                New("TextLabel", {
                    Text=label, TextSize=9,
                    Position=UDim2.new(x,0,1,2), Size=UDim2.new(w,0,0,12),
                    TextXAlignment=Enum.TextXAlignment.Center,
                    FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json"),
                    Parent=Canvas, ThemeTag={TextColor3="DimText"},
                })
            end

        elseif config.Type == "Line" then
            local pts = {}
            for i, d in ipairs(data) do
                local val = type(d) == "table" and d.Value or d
                local x   = (i-1) / math.max(n-1, 1)
                table.insert(pts, {x=x, y=1-val/maxVal,
                    label=type(d)=="table" and d.Label or tostring(i)})
            end
            for _, pt in ipairs(pts) do
                New("TextLabel", {
                    Text=pt.label, TextSize=9,
                    Position=UDim2.new(pt.x,-20,1,2), Size=UDim2.new(0,40,0,12),
                    TextXAlignment=Enum.TextXAlignment.Center,
                    FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json"),
                    Parent=Canvas, ThemeTag={TextColor3="DimText"},
                })
            end
            for i = 1, #pts - 1 do
                local p1, p2 = pts[i], pts[i+1]
                local cx = math.max(Canvas.AbsoluteSize.X, 200)
                local cy = math.max(Canvas.AbsoluteSize.Y, 80)
                local dx, dy = (p2.x-p1.x)*cx, (p2.y-p1.y)*cy
                local len = math.sqrt(dx*dx + dy*dy)
                New("Frame", {
                    Position=UDim2.new(p1.x,0,p1.y,0), Size=UDim2.new(0,len,0,2),
                    AnchorPoint=Vector2.new(0,0.5), Rotation=math.deg(math.atan2(dy,dx)),
                    BackgroundColor3=accent, BackgroundTransparency=0.2, Parent=Canvas,
                }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
            end
            for _, pt in ipairs(pts) do
                New("Frame", {
                    Position=UDim2.new(pt.x,0,pt.y,0), Size=UDim2.fromOffset(8,8),
                    AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=accent, Parent=Canvas,
                }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})
            end
        end
    end

    chart:Update(config.Data)
    return chart
end

-- tab system

local TabModule = {
    Tabs={}, Containers={}, Selected=0, Count=0,
}

function TabModule:Init(Window)
    TabModule.Window = Window
    return TabModule
end

function TabModule:Select(idx)
    TabModule.Selected = idx
    for i, tab in ipairs(TabModule.Tabs) do
        local sel = i == idx
        TPlay(tab.Frame, 0.18, {BackgroundTransparency = sel and 0.78 or 1})
        TPlay(tab.Label, 0.18, {TextTransparency = sel and 0 or 0.35})
        if tab.IconLbl then TPlay(tab.IconLbl, 0.18, {TextTransparency = sel and 0 or 0.35}) end
        if TabModule.Containers[i] then TabModule.Containers[i].Visible = sel end
    end
    if TabModule.Window and TabModule.Window.TabDisplay then
        local tab = TabModule.Tabs[idx]
        if tab then TabModule.Window.TabDisplay.Text = tab.Name end
    end
    local sel = TabModule.Tabs[idx]
    if sel and TabModule.Window.Selector then
        local pos = sel.Frame.AbsolutePosition.Y - TabModule.Window.TabHolder.AbsolutePosition.Y
        SpringPlay(TabModule.Window.Selector, {Position=UDim2.new(0,0,0,pos+9)}, 0.4)
    end
end

function TabModule:New(title, icon, parent)
    local lib = Library
    TabModule.Count += 1
    local i = TabModule.Count
    local tab = {Name=title, Type="Tab"}

    tab.Frame = New("TextButton", {
        Size=UDim2.new(1,0,0,32), BackgroundTransparency=1, Text="", Parent=parent,
        ThemeTag={BackgroundColor3="SurfaceRaised"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,6)})})

    local xOff = 10
    if icon and icon ~= "" then
        tab.IconLbl = New("TextLabel", {
            Text=icon, TextSize=13,
            Position=UDim2.new(0,8,0.5,0), AnchorPoint=Vector2.new(0,0.5),
            Size=UDim2.new(0,16,0,16), TextTransparency=0.35,
            Parent=tab.Frame, ThemeTag={TextColor3="Tab"},
        })
        xOff = 28
    end

    tab.Label = New("TextLabel", {
        Text=title, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,xOff,0.5,0), AnchorPoint=Vector2.new(0,0.5),
        Size=UDim2.new(1,-xOff-4,1,0), TextTransparency=0.35,
        FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
        Parent=tab.Frame, ThemeTag={TextColor3="Tab"},
    })

    local Container = New("ScrollingFrame", {
        Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
        ScrollBarThickness=3, ScrollBarImageTransparency=0.5,
        ScrollBarImageColor3=GetTheme("Accent"),
        CanvasSize=UDim2.new(0,0,0,0), Visible=false,
        Parent=TabModule.Window.ContainerHolder,
    }, {
        New("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}),
        New("UIPadding", {
            PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,8),
            PaddingLeft=UDim.new(0,2), PaddingRight=UDim.new(0,6),
        }),
    })

    Conn(Container.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        Container.CanvasSize = UDim2.new(0,0,0, Container.UIListLayout.AbsoluteContentSize.Y + 12)
    end)

    function tab:AddButton(cfg)      return NewButton(nil, cfg, Container, lib)       end
    function tab:AddToggle(idx, cfg) return NewToggle(idx, cfg, Container, lib)       end
    function tab:AddSlider(idx, cfg) return NewSlider(idx, cfg, Container, lib)       end
    function tab:AddDropdown(idx, cfg) return NewDropdown(idx, cfg, Container, lib)   end
    function tab:AddKeybind(idx, cfg) return NewKeybind(idx, cfg, Container, lib)     end
    function tab:AddColorpicker(idx, cfg) return NewColorpicker(idx, cfg, Container, lib) end
    function tab:AddInput(idx, cfg)  return NewInput(idx, cfg, Container, lib)        end
    function tab:AddParagraph(cfg)   return NewParagraph(cfg, Container)              end
    function tab:AddChart(cfg)       return NewChart(cfg, Container, lib)             end

    TabModule.Tabs[i]       = tab
    TabModule.Containers[i] = Container

    Conn(tab.Frame.MouseButton1Click, function() TabModule:Select(i) end)
    return tab
end

-- window

local function CreateWindow(Config)
    assert(Config.Title, "Window needs a Title")
    local lib = Library

    local camVP    = Camera.ViewportSize
    local winSize  = Config.Size or UDim2.fromOffset(580, 460)
    local winPos   = UDim2.fromOffset(
        camVP.X/2 - winSize.X.Offset/2,
        camVP.Y/2 - winSize.Y.Offset/2)
    local tabW     = Config.TabWidth or 140

    local Window = {
        Minimized = false,
        Maximized = false,
        Size      = winSize,
        Position  = winPos,
        TabWidth  = tabW,
    }

    local Shadow1 = New("Frame", {
        Size=UDim2.new(1,20,1,20), Position=UDim2.new(0,-10,0,8),
        BackgroundColor3=Color3.new(0,0,0), BackgroundTransparency=0.60,
        ZIndex=0, Parent=GUI,
    }, {New("UICorner", {CornerRadius=UDim.new(0,14)})})

    local Shadow2 = New("Frame", {
        Size=UDim2.new(1,10,1,10), Position=UDim2.new(0,-5,0,4),
        BackgroundColor3=Color3.new(0,0,0), BackgroundTransparency=0.72,
        ZIndex=0, Parent=GUI,
    }, {New("UICorner", {CornerRadius=UDim.new(0,12)})})

    Window.Root = New("Frame", {
        Size=winSize, Position=winPos, ClipsDescendants=true, ZIndex=2, Parent=GUI,
        ThemeTag={BackgroundColor3="WindowBG"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,10)})})
    AddBevel(Window.Root, true)

    local function syncShadows()
        local sz = Window.Root.AbsoluteSize
        local ps = Window.Root.Position
        Shadow1.Size     = UDim2.fromOffset(sz.X + 20, sz.Y + 20)
        Shadow1.Position = UDim2.fromOffset(ps.X.Offset - 10, ps.Y.Offset + 8)
        Shadow2.Size     = UDim2.fromOffset(sz.X + 10, sz.Y + 10)
        Shadow2.Position = UDim2.fromOffset(ps.X.Offset - 5, ps.Y.Offset + 4)
    end

    New("Frame", {
        Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,0,0),
        BackgroundColor3=Color3.new(1,1,1), BackgroundTransparency=0.65,
        ZIndex=5, Parent=Window.Root,
    }, {New("UICorner", {CornerRadius=UDim.new(0,10)})})

    local Sidebar = New("Frame", {
        Size=UDim2.new(0,tabW,1,0), ZIndex=3, Parent=Window.Root,
        ThemeTag={BackgroundColor3="SidebarBG"},
    })
    AddBevel(Sidebar, false)

    New("Frame", {
        Size=UDim2.new(0,1,1,0), Position=UDim2.new(1,0,0,0),
        BackgroundTransparency=0.6, ZIndex=4, Parent=Sidebar,
        ThemeTag={BackgroundColor3="Border"},
    })

    local TitleBar = New("Frame", {
        Size=UDim2.new(1,0,0,46), BackgroundTransparency=0.85, ZIndex=5, Parent=Window.Root,
        ThemeTag={BackgroundColor3="SurfaceRaised"},
    })
    AddBevel(TitleBar, true)
    AddTopHighlight(TitleBar)

    New("Frame", {
        Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,0),
        BackgroundTransparency=0.6, ZIndex=5, Parent=TitleBar,
        ThemeTag={BackgroundColor3="Border"},
    })

    New("TextLabel", {
        Text=Config.Title, TextSize=14,
        FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        Position=UDim2.fromOffset(14,0), Size=UDim2.new(1,-100,1,0),
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=6, Parent=TitleBar,
        ThemeTag={TextColor3="Text"},
    })

    if Config.SubTitle and Config.SubTitle ~= "" then
        New("TextLabel", {
            Text=Config.SubTitle, TextSize=11,
            FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json"),
            Position=UDim2.new(1,-180,0.5,0), Size=UDim2.new(0,170,1,0),
            TextXAlignment=Enum.TextXAlignment.Right, ZIndex=6, Parent=TitleBar,
            ThemeTag={TextColor3="DimText"},
        })
    end

    local function makeTitleBtn(text, xOffset)
        local btn = New("TextButton", {
            Text=text, TextSize=14,
            Size=UDim2.fromOffset(28,28), AnchorPoint=Vector2.new(1,0.5),
            Position=UDim2.new(1,xOffset,0.5,0), BackgroundTransparency=0.85,
            ZIndex=7, Parent=TitleBar,
            ThemeTag={TextColor3="SubText", BackgroundColor3="SurfaceRaised"},
        }, {New("UICorner", {CornerRadius=UDim.new(0,6)})})
        Conn(btn.MouseEnter, function() TPlay(btn,0.12,{BackgroundTransparency=0.60}) end)
        Conn(btn.MouseLeave, function() TPlay(btn,0.15,{BackgroundTransparency=0.85}) end)
        return btn
    end

    local CloseBtn = makeTitleBtn("✕", -8)
    local MinBtn   = makeTitleBtn("─", -40)
    TPlay(CloseBtn, 0, {TextColor3=Color3.fromRGB(255,80,80)})

    Conn(CloseBtn.MouseButton1Click, function() lib:Destroy() end)
    Conn(MinBtn.MouseButton1Click,   function() Window:Minimize() end)

    Window.Selector = New("Frame", {
        Size=UDim2.fromOffset(3,16), Position=UDim2.fromOffset(0,18),
        ZIndex=6, Parent=Sidebar,
        ThemeTag={BackgroundColor3="Accent"},
    }, {New("UICorner", {CornerRadius=UDim.new(1,0)})})

    Window.TabHolder = New("ScrollingFrame", {
        Position=UDim2.fromOffset(0,50), Size=UDim2.new(1,0,1,-50),
        BackgroundTransparency=1, ScrollBarThickness=0,
        CanvasSize=UDim2.new(0,0,0,0), ScrollingDirection=Enum.ScrollingDirection.Y,
        ZIndex=5, Parent=Sidebar,
    }, {
        New("UIListLayout", {Padding=UDim.new(0,3)}),
        New("UIPadding", {
            PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), PaddingTop=UDim.new(0,6),
        }),
    })

    Conn(Window.TabHolder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        Window.TabHolder.CanvasSize = UDim2.new(0,0,0,
            Window.TabHolder.UIListLayout.AbsoluteContentSize.Y + 12)
    end)

    New("TextLabel", {
        Text=Config.Title:upper(), TextSize=9, LetterSpacing=3,
        Position=UDim2.fromOffset(8,14), Size=UDim2.new(1,-16,0,12),
        TextXAlignment=Enum.TextXAlignment.Left,
        FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        ZIndex=6, Parent=Sidebar, ThemeTag={TextColor3="DimText"},
    })

    Window.TabDisplay = New("TextLabel", {
        Text="", TextSize=20,
        FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        Position=UDim2.fromOffset(tabW+14,52), Size=UDim2.new(1,-(tabW+28),0,22),
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=4, Parent=Window.Root,
        ThemeTag={TextColor3="Text"},
    })

    Window.ContainerHolder = New("Frame", {
        Position=UDim2.fromOffset(tabW+14,82), Size=UDim2.new(1,-(tabW+28),1,-90),
        BackgroundTransparency=1, ZIndex=3, Parent=Window.Root,
    })

    local ResizeHandle = New("Frame", {
        Size=UDim2.fromOffset(16,16), Position=UDim2.new(1,-16,1,-16),
        BackgroundTransparency=0.8, ZIndex=8, Parent=Window.Root,
        ThemeTag={BackgroundColor3="Border"},
    }, {New("UICorner", {CornerRadius=UDim.new(0,3)})})

    local dragging, dragInput, mousePos, startPos = false
    local resizing, resizeStart, resizeStartSize  = false

    Conn(TitleBar.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; mousePos = i.Position; startPos = Window.Root.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Conn(TitleBar.InputChanged, function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement then dragInput = i end
    end)
    Conn(ResizeHandle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true; resizeStart = i.Position
            resizeStartSize = Window.Root.AbsoluteSize
        end
    end)
    Conn(UserInputService.InputChanged, function(i)
        if i == dragInput and dragging then
            local delta = i.Position - mousePos
            Window.Position = UDim2.fromOffset(startPos.X.Offset+delta.X, startPos.Y.Offset+delta.Y)
            Window.Root.Position = Window.Position
            syncShadows()
        end
        if resizing and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - resizeStart
            local nx = math.clamp(resizeStartSize.X + d.X, 480, 1200)
            local ny = math.clamp(resizeStartSize.Y + d.Y, 360, 900)
            Window.Root.Size = UDim2.fromOffset(nx, ny)
            Window.Size      = Window.Root.Size
            syncShadows()
        end
    end)
    Conn(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
    end)

    local minimizeNotified = false
    function Window:Minimize()
        Window.Minimized = not Window.Minimized
        Window.Root.Visible = not Window.Minimized
        Shadow1.Visible = not Window.Minimized
        Shadow2.Visible = not Window.Minimized
        if not minimizeNotified then
            minimizeNotified = true
            local key = (lib.MinimizeKey and lib.MinimizeKey.Name) or "RightControl"
            Notify({Title="CataForge", Content="Press "..key.." to toggle.", Duration=5})
        end
    end

    function Window:Dialog(cfg) CreateDialog(Window, cfg) end

    local TabMod = TabModule:Init(Window)
    function Window:AddTab(cfg)      return TabMod:New(cfg.Title, cfg.Icon, Window.TabHolder) end
    function Window:SelectTab(n)     TabMod:Select(n) end

    Conn(UserInputService.InputBegan, function(i, gp)
        if gp or UserInputService:GetFocusedTextBox() then return end
        if i.KeyCode == lib.MinimizeKey then Window:Minimize() end
    end)

    lib.Window = Window
    syncShadows()
    return Window
end

-- save manager

local SaveManager = {}
SaveManager.__index = SaveManager
SaveManager.Folder  = "CataForge"
SaveManager.File    = nil
SaveManager.Ignore  = {}
SaveManager.Library = nil

function SaveManager:SetLibrary(lib) self.Library = lib end
function SaveManager:SetFolder(f)   self.Folder  = f   end
function SaveManager:IgnoreThemeSettings() table.insert(self.Ignore, "__theme") end
function SaveManager:SetFile(f) self.File = f end

function SaveManager:Save(name)
    name = name or self.File or "default"
    if not isfolder then return end
    if not isfolder(self.Folder) then makefolder(self.Folder) end
    local data = {}
    if self.Library then
        for idx, opt in pairs(self.Library.Options) do
            if not table.find(self.Ignore, idx) then
                if     opt.Type == "Toggle"      then data[idx] = opt.Value
                elseif opt.Type == "Slider"      then data[idx] = opt.Value
                elseif opt.Type == "Dropdown"    then data[idx] = opt.Value
                elseif opt.Type == "Input"       then data[idx] = opt.Value
                elseif opt.Type == "Colorpicker" then data[idx] = {opt.Value.R, opt.Value.G, opt.Value.B}
                elseif opt.Type == "Keybind"     then data[idx] = opt.Value and opt.Value.Name
                end
            end
        end
    end
    local ok, enc = pcall(game:GetService("HttpService").JSONEncode, game:GetService("HttpService"), data)
    if ok then writefile(self.Folder.."/"..name..".json", enc) end
end

function SaveManager:Load(name)
    name = name or self.File or "default"
    local path = self.Folder.."/"..name..".json"
    if not isfile or not isfile(path) then return end
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile(path))
    end)
    if not ok or not data then return end
    if self.Library then
        for idx, val in pairs(data) do
            local opt = self.Library.Options[idx]
            if opt and opt.SetValue then
                if opt.Type == "Colorpicker" and type(val) == "table" then
                    pcall(function() opt:SetValue(Color3.new(val[1], val[2], val[3])) end)
                elseif opt.Type == "Keybind" and type(val) == "string" then
                    pcall(function() opt:SetValue(Enum.KeyCode[val]) end)
                else
                    pcall(function() opt:SetValue(val) end)
                end
            end
        end
    end
end

function SaveManager:GetConfigs()
    local t = {}
    if not isfolder or not isfolder(self.Folder) then return t end
    for _, f in ipairs(listfiles(self.Folder)) do
        local name = f:match("([^/\\]+)%.json$")
        if name then table.insert(t, name) end
    end
    return t
end

function SaveManager:BuildConfigSection(tab)
    local nameVal = {v = "default"}
    tab:AddParagraph({Title="Config Manager", Content="Save and load your settings."})
    tab:AddInput("__cfgName", {
        Title="Config Name", Default="default", Placeholder="Enter name...",
        Callback=function(v) nameVal.v = v end,
    })
    tab:AddButton({
        Title="Save Config",
        Callback=function()
            self:Save(nameVal.v)
            Notify({Title="SaveManager", Content="Saved '"..nameVal.v.."'", Duration=3, Type="success"})
        end,
    })
    tab:AddButton({
        Title="Load Config",
        Callback=function()
            self:Load(nameVal.v)
            Notify({Title="SaveManager", Content="Loaded '"..nameVal.v.."'", Duration=3, Type="success"})
        end,
    })
end

-- interface manager

local InterfaceManager = {}
InterfaceManager.__index = InterfaceManager
InterfaceManager.Library = nil

function InterfaceManager:SetLibrary(lib) self.Library = lib end

function InterfaceManager:BuildInterfaceSection(tab)
    local lib = self.Library
    tab:AddParagraph({Title="Interface", Content="Customize the look and feel."})
    tab:AddDropdown("__theme", {
        Title="Theme", Values=ThemeList.Names, Default=lib.Theme or "Dark",
        Callback=function(v) lib.Theme = v; UpdateTheme() end,
    })
    tab:AddKeybind("__minimizeKey", {
        Title="Minimize Key", Default=lib.MinimizeKey or Enum.KeyCode.RightControl,
        ChangedCallback=function(kc) lib.MinimizeKey = kc end,
    })
    tab:AddToggle("__acrylic", {
        Title="Blur Background", Default=false,
        Callback=function(v)
            local blur = game:GetService("Lighting"):FindFirstChild("__cfBlur")
                or Instance.new("BlurEffect")
            blur.Name = "__cfBlur"
            blur.Size = v and 12 or 0
            blur.Parent = game:GetService("Lighting")
        end,
    })
end

-- library

Library = {
    Version          = "1.0.0",
    Options          = {},
    Themes           = ThemeList.Names,
    Window           = nil,
    Theme            = "Dark",
    MinimizeKey      = Enum.KeyCode.RightControl,
    MinimizeKeybind  = nil,
    DialogOpen       = false,
    Unloaded         = false,
    GUI              = GUI,
    SaveManager      = SaveManager,
    InterfaceManager = InterfaceManager,
}

function Library:SafeCallback(fn, ...)
    if not fn then return end
    local ok, err = pcall(fn, ...)
    if not ok then
        self:Notify({
            Title = "CataForge",
            Content = "Callback error",
            SubContent = tostring(err):match(": (.+)$") or err,
            Duration = 5, Type = "error",
        })
    end
end

function Library:CreateWindow(Config)
    if self.Window then return self.Window end
    self.Theme       = Config.Theme or "Dark"
    self.MinimizeKey = Config.MinimizeKey or Enum.KeyCode.RightControl
    return CreateWindow(Config)
end

function Library:SetTheme(name)
    if not ThemeList[name] then return end
    self.Theme = name; UpdateTheme()
end

function Library:SetAccent(color)
    ThemeList[self.Theme].Accent = color; UpdateTheme()
end

function Library:Notify(Config) return Notify(Config) end

function Library:Destroy()
    self.Unloaded = true
    DisconnectAll()
    GUI:Destroy()
end

if getgenv then
    getgenv().CataForge = Library
    getgenv().Fluent    = Library
end

return Library
