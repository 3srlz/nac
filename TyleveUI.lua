--[[
    ╔══════════════════════════════════════════════════════╗
    ║              TyleveUI - Roblox UI Library            ║
    ║         Dark theme, категории, модули, настройки     ║
    ╠══════════════════════════════════════════════════════╣
    ║  ЭЛЕМЕНТЫ:                                           ║
    ║   • AddCategory(name)                                ║
    ║   • Category:AddTab(name, icon)                      ║
    ║   • Tab:AddModule(name, icon)                        ║
    ║   • Module:AddToggle(name, default, cb)              ║
    ║   • Module:AddSlider(name, min, max, def, sfx, cb)   ║
    ║   • Module:AddCheckbox(name, default, cb)            ║
    ║   • Module:AddDropdown(name, opts, default, cb)      ║
    ║   • Module:AddButton(name, icon, cb)                 ║
    ║   • Module:AddTextBox(name, placeholder, def, cb)    ║
    ║   • Module:AddKeybind(name, default, cb)             ║
    ║   • Module:AddLabel(text, color)                     ║
    ║   • Module:AddSeparator()                            ║
    ╠══════════════════════════════════════════════════════╣
    ║  ГЛИФЫ ДЛЯ ИКОНОК (вставляй в AddTab / AddModule):  ║
    ║   ⚙ ⬡ ◈ ◉ ✦ ∞ ⟡ ⬢ ◇ ⊕ ⊗ ⊘ ⊙ ⊛ ⊜ ⊝               ║
    ║   ♦ ♣ ♠ ♥ ★ ☆ ● ○ ▲ ▶ ■ □ ▣ ▤ ▥ ▦ ▧ ▨ ▩           ║
    ╠══════════════════════════════════════════════════════╣
    ║  КЛАВИША СКРЫТЬ/ПОКАЗАТЬ: Insert                     ║
    ╚══════════════════════════════════════════════════════╝

    ПРИМЕР ИСПОЛЬЗОВАНИЯ:
    
    local Library = loadstring(game:HttpGet("RAW_URL"))()
    
    local Win = Library:CreateWindow({
        Title    = "MyScript",
        SubTitle = "v1.0",
        Username = game.Players.LocalPlayer.Name,
        UserRole = "User",
    })

    local General = Win:AddCategory("General")
    local AimbotTab = General:AddTab("AimBot", "⬡")
    local AimbotMod = AimbotTab:AddModule("Aimbot Settings", "⚙")

    AimbotMod:AddToggle("Enabled", false, function(v)
        print("Aimbot:", v)
    end)
    AimbotMod:AddSlider("FOV", 0, 360, 90, "°", function(v)
        print("FOV:", v)
    end)
]]

local Library = {}
Library.__index = Library

-- ═══════════════════════════════════════
--              SERVICES
-- ═══════════════════════════════════════
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- ═══════════════════════════════════════
--              ТЕМА
-- ═══════════════════════════════════════
local T = {
    Bg            = Color3.fromRGB(17, 17, 17),
    Sidebar       = Color3.fromRGB(22, 22, 22),
    TopBar        = Color3.fromRGB(19, 19, 19),
    ModuleBg      = Color3.fromRGB(27, 27, 27),
    ModuleHead    = Color3.fromRGB(32, 32, 32),
    ItemHover     = Color3.fromRGB(37, 37, 37),
    ItemActive    = Color3.fromRGB(42, 42, 42),
    Border        = Color3.fromRGB(40, 40, 40),
    Text          = Color3.fromRGB(210, 210, 210),
    TextDim       = Color3.fromRGB(120, 120, 120),
    TextCat       = Color3.fromRGB(80, 80, 80),
    Accent        = Color3.fromRGB(85, 165, 255),
    AccentDark    = Color3.fromRGB(45, 100, 190),
    ToggleOn      = Color3.fromRGB(85, 165, 255),
    ToggleOff     = Color3.fromRGB(50, 50, 50),
    SliderFill    = Color3.fromRGB(85, 165, 255),
    SliderBg      = Color3.fromRGB(45, 45, 45),
    CheckOn       = Color3.fromRGB(85, 165, 255),
    CheckOff      = Color3.fromRGB(48, 48, 48),
    SearchBg      = Color3.fromRGB(30, 30, 30),
    BtnBg         = Color3.fromRGB(36, 36, 36),
    White         = Color3.fromRGB(255, 255, 255),
    Red           = Color3.fromRGB(180, 55, 55),
    RedHover      = Color3.fromRGB(220, 70, 70),
}

-- ═══════════════════════════════════════
--              УТИЛИТЫ
-- ═══════════════════════════════════════
local function Tween(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    ):Play()
end

local function New(cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(r, parent)
    New("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent })
end

local function Stroke(c, t, parent)
    New("UIStroke", { Color = c, Thickness = t, Parent = parent })
end

local function Pad(l, r, t, b, parent)
    New("UIPadding", {
        PaddingLeft   = UDim.new(0, l or 0),
        PaddingRight  = UDim.new(0, r or 0),
        PaddingTop    = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or 0),
        Parent        = parent,
    })
end

local function MakeDraggable(frame, handle)
    handle = handle or frame
    local drag, startMouse, startPos = false, nil, nil
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
            startMouse = inp.Position
            startPos = frame.Position
        end
    end)
    handle.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if drag and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - startMouse
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ═══════════════════════════════════════
--          СОЗДАНИЕ ОКНА
-- ═══════════════════════════════════════
function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local title    = cfg.Title    or "Script"
    local subtitle = cfg.SubTitle or "v1.0"
    local uname    = cfg.Username or (LocalPlayer and LocalPlayer.Name or "User")
    local urole    = cfg.UserRole or "User"
    local W        = cfg.Width    or 820
    local H        = cfg.Height   or 520

    -- ScreenGui
    local gui
    pcall(function()
        gui = New("ScreenGui", { Name = "TyleveUI", ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
        if syn and syn.protect_gui then syn.protect_gui(gui) end
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not gui then
        gui = New("ScreenGui", { Name = "TyleveUI", ResetOnSpawn = false })
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    -- Тень
    local ShadowHolder = New("Frame", {
        Size = UDim2.new(0, W + 40, 0, H + 40),
        Position = UDim2.new(0.5, -(W+40)/2, 0.5, -(H+40)/2),
        BackgroundColor3 = Color3.fromRGB(0,0,0),
        BackgroundTransparency = 0.65,
        BorderSizePixel = 0,
        ZIndex = 0,
        Parent = gui,
    })
    Corner(16, ShadowHolder)

    -- Главный фрейм
    local Main = New("Frame", {
        Name = "Main",
        Size = UDim2.new(0, W, 0, H),
        Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
        BackgroundColor3 = T.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = gui,
    })
    Corner(10, Main)
    Stroke(T.Border, 1, Main)

    -- ═══ САЙДБАР ═══
    local Sidebar = New("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 215, 1, 0),
        BackgroundColor3 = T.Sidebar,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = Main,
    })
    -- правый край (срезаем скруглённый угол)
    New("Frame", {
        Size = UDim2.new(0, 10, 1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        BackgroundColor3 = T.Sidebar,
        BorderSizePixel = 0,
        Parent = Sidebar,
    })
    Corner(10, Sidebar)

    -- Логотип
    local LogoArea = New("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })
    local LogoIcon = New("TextLabel", {
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(0, 14, 0.5, -15),
        BackgroundColor3 = T.Accent,
        Text = "✦",
        TextColor3 = T.White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        Parent = LogoArea,
    })
    Corner(6, LogoIcon)
    New("TextLabel", {
        Size = UDim2.new(1, -54, 0, 20),
        Position = UDim2.new(0, 52, 0.5, -18),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = T.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = LogoArea,
    })
    New("TextLabel", {
        Size = UDim2.new(1, -54, 0, 14),
        Position = UDim2.new(0, 52, 0.5, 4),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = T.TextDim,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = LogoArea,
    })

    -- Линия под логотипом
    New("Frame", {
        Size = UDim2.new(1, -20, 0, 1),
        Position = UDim2.new(0, 10, 0, 62),
        BackgroundColor3 = T.Border,
        BorderSizePixel = 0,
        Parent = Sidebar,
    })

    -- Скролл категорий
    local SideScroll = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -120),
        Position = UDim2.new(0, 0, 0, 65),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.TextCat,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar,
    })
    New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 1),
        Parent = SideScroll,
    })
    Pad(8, 8, 4, 0, SideScroll)

    -- Линия над профилем
    New("Frame", {
        Size = UDim2.new(1, -20, 0, 1),
        Position = UDim2.new(0, 10, 1, -56),
        BackgroundColor3 = T.Border,
        BorderSizePixel = 0,
        Parent = Sidebar,
    })

    -- Профиль
    local Profile = New("Frame", {
        Size = UDim2.new(1, 0, 0, 54),
        Position = UDim2.new(0, 0, 1, -55),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })
    local PfpBg = New("Frame", {
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(0, 14, 0.5, -15),
        BackgroundColor3 = T.AccentDark,
        BorderSizePixel = 0,
        Parent = Profile,
    })
    Corner(15, PfpBg)
    New("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = string.sub(uname, 1, 1):upper(),
        TextColor3 = T.White,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        Parent = PfpBg,
    })
    New("TextLabel", {
        Size = UDim2.new(1, -56, 0, 17),
        Position = UDim2.new(0, 52, 0.5, -17),
        BackgroundTransparency = 1,
        Text = uname,
        TextColor3 = T.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Profile,
    })
    New("TextLabel", {
        Size = UDim2.new(1, -56, 0, 13),
        Position = UDim2.new(0, 52, 0.5, 2),
        BackgroundTransparency = 1,
        Text = urole,
        TextColor3 = T.TextDim,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Profile,
    })

    -- ═══ КОНТЕНТНАЯ ОБЛАСТЬ ═══
    local Content = New("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -215, 1, 0),
        Position = UDim2.new(0, 215, 0, 0),
        BackgroundColor3 = T.Bg,
        BorderSizePixel = 0,
        Parent = Main,
    })

    -- Топбар
    local TopBar = New("Frame", {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = T.TopBar,
        BorderSizePixel = 0,
        Parent = Content,
    })
    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = T.Border,
        BorderSizePixel = 0,
        Parent = TopBar,
    })

    local TopTitle = New("TextLabel", {
        Size = UDim2.new(0, 220, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = "⚙  Выбери вкладку",
        TextColor3 = T.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar,
    })

    -- Поиск
    local SearchBg = New("Frame", {
        Size = UDim2.new(0, 210, 0, 30),
        Position = UDim2.new(1, -300, 0.5, -15),
        BackgroundColor3 = T.SearchBg,
        BorderSizePixel = 0,
        Parent = TopBar,
    })
    Corner(6, SearchBg)
    Stroke(T.Border, 1, SearchBg)
    New("TextLabel", {
        Size = UDim2.new(0, 28, 1, 0),
        BackgroundTransparency = 1,
        Text = "⌕",
        TextColor3 = T.TextDim,
        TextSize = 15,
        Font = Enum.Font.Gotham,
        Parent = SearchBg,
    })
    local SearchBox = New("TextBox", {
        Size = UDim2.new(1, -32, 1, 0),
        Position = UDim2.new(0, 28, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Search elements...",
        PlaceholderColor3 = T.TextDim,
        Text = "",
        TextColor3 = T.Text,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchBg,
    })

    -- Переключатель колонок
    local LayoutBtn = New("TextButton", {
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -78, 0.5, -15),
        BackgroundColor3 = T.SearchBg,
        Text = "⊞",
        TextColor3 = T.TextDim,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0,
        Parent = TopBar,
    })
    Corner(6, LayoutBtn)
    Stroke(T.Border, 1, LayoutBtn)

    -- Кнопки закрыть / минимизировать
    local function MakeWinBtn(icon, x, hoverColor, cb)
        local btn = New("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(1, x, 0.5, -12),
            BackgroundColor3 = T.BtnBg,
            Text = icon,
            TextColor3 = T.TextDim,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0,
            Parent = TopBar,
        })
        Corner(5, btn)
        btn.MouseEnter:Connect(function()
            Tween(btn, { BackgroundColor3 = hoverColor, TextColor3 = T.White }, 0.1)
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, { BackgroundColor3 = T.BtnBg, TextColor3 = T.TextDim }, 0.1)
        end)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    local minimized = false
    MakeWinBtn("−", -58, Color3.fromRGB(70,70,70), function()
        minimized = not minimized
        if minimized then
            Sidebar.Visible = false
            Content.Size = UDim2.new(1, -215, 0, 54)
            Main.Size = UDim2.new(0, W, 0, 54)
            ShadowHolder.Size = UDim2.new(0, W+40, 0, 94)
        else
            Sidebar.Visible = true
            Content.Size = UDim2.new(1, -215, 1, 0)
            Main.Size = UDim2.new(0, W, 0, H)
            ShadowHolder.Size = UDim2.new(0, W+40, 0, H+40)
        end
    end)
    MakeWinBtn("✕", -30, T.Red, function()
        Main.Visible = false
        ShadowHolder.Visible = false
    end)

    -- Скролл модулей
    local ModScroll = New("ScrollingFrame", {
        Size = UDim2.new(1, -14, 1, -60),
        Position = UDim2.new(0, 7, 0, 57),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.TextCat,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Content,
    })

    -- Две колонки
    local Grid = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = ModScroll,
    })
    local Col1 = New("Frame", {
        Name = "Col1",
        Size = UDim2.new(0.5, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Grid,
    })
    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = Col1 })
    New("UIPadding", { PaddingTop = UDim.new(0, 4), Parent = Col1 })

    local Col2 = New("Frame", {
        Name = "Col2",
        Size = UDim2.new(0.5, -4, 0, 0),
        Position = UDim2.new(0.5, 4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Grid,
    })
    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = Col2 })
    New("UIPadding", { PaddingTop = UDim.new(0, 4), Parent = Col2 })

    -- Перетаскивание
    MakeDraggable(Main, TopBar)
    MakeDraggable(Main, LogoArea)
    -- Синхронизация тени
    Main:GetPropertyChangedSignal("Position"):Connect(function()
        ShadowHolder.Position = UDim2.new(
            Main.Position.X.Scale, Main.Position.X.Offset - 20,
            Main.Position.Y.Scale, Main.Position.Y.Offset - 20
        )
    end)

    -- ═══════════════════════════════════════
    --          ОБЪЕКТ ОКНА
    -- ═══════════════════════════════════════
    local Win = {
        _gui        = gui,
        _main       = Main,
        _shadow     = ShadowHolder,
        _topTitle   = TopTitle,
        _searchBox  = SearchBox,
        _col1       = Col1,
        _col2       = Col2,
        _twoCol     = true,
        _categories = {},
        _allTabs    = {},
        _activeTab  = nil,
        _visible    = true,
    }

    -- Поиск
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = SearchBox.Text:lower()
        for _, tab in pairs(Win._allTabs) do
            for _, mod in ipairs(tab._modules) do
                mod._frame.Visible = q == "" or mod._name:lower():find(q, 1, true) ~= nil
            end
        end
    end)

    -- Смена колонок
    LayoutBtn.MouseButton1Click:Connect(function()
        Win._twoCol = not Win._twoCol
        if Win._twoCol then
            Col1.Size = UDim2.new(0.5, -4, 0, 0)
            Col2.Visible = true
            LayoutBtn.Text = "⊞"
        else
            Col1.Size = UDim2.new(1, 0, 0, 0)
            Col2.Visible = false
            LayoutBtn.Text = "▤"
        end
        if Win._activeTab then Win._activeTab:_redist() end
    end)

    -- Переключить видимость (Insert)
    UserInputService.InputBegan:Connect(function(inp, gpe)
        if not gpe and inp.KeyCode == Enum.KeyCode.Insert then
            Win._visible = not Win._visible
            Main.Visible = Win._visible
            ShadowHolder.Visible = Win._visible
        end
    end)

    -- ─── ВЫБРАТЬ ВКЛАДКУ ───
    function Win:_selectTab(tab)
        if self._activeTab then
            local p = self._activeTab
            Tween(p._btn, { BackgroundTransparency = 1 }, 0.15)
            Tween(p._ico, { TextColor3 = T.TextDim }, 0.15)
            Tween(p._lbl, { TextColor3 = T.TextDim }, 0.15)
            Tween(p._bar, { BackgroundTransparency = 1 }, 0.15)
            for _, m in ipairs(p._modules) do m._frame.Visible = false end
        end

        self._activeTab = tab

        Tween(tab._btn, { BackgroundTransparency = 0, BackgroundColor3 = T.ItemActive }, 0.15)
        Tween(tab._ico, { TextColor3 = T.Accent }, 0.15)
        Tween(tab._lbl, { TextColor3 = T.Text }, 0.15)
        Tween(tab._bar, { BackgroundTransparency = 0 }, 0.15)
        tab._lbl.Font = Enum.Font.GothamBold
        TopTitle.Text = tab._icon .. "  " .. tab._name

        for _, m in ipairs(tab._modules) do m._frame.Visible = true end
        tab:_redist()
    end

    function Win:SetVisible(v)
        self._visible = v
        Main.Visible = v
        ShadowHolder.Visible = v
    end
    function Win:Toggle()
        self:SetVisible(not self._visible)
    end
    function Win:Destroy()
        gui:Destroy()
    end

    -- ═══════════════════════════════════════
    --         ДОБАВИТЬ КАТЕГОРИЮ
    -- ═══════════════════════════════════════
    function Win:AddCategory(name)
        local Cat = { _name = name, _tabs = {}, _win = self, _order = #self._categories * 200 }

        New("TextLabel", {
            Name = "Cat_" .. name,
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = name:upper(),
            TextColor3 = T.TextCat,
            TextSize = 9,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = Cat._order,
            Parent = SideScroll,
        })
        Cat._order = Cat._order + 1
        table.insert(self._categories, Cat)

        -- ─── ДОБАВИТЬ ВКЛАДКУ ───
        function Cat:AddTab(tabName, icon)
            icon = icon or "⚙"
            local Tab = {
                _name    = tabName,
                _icon    = icon,
                _modules = {},
                _cat     = self,
                _win     = self._win,
            }

            local Btn = New("TextButton", {
                Name = "Tab_" .. tabName,
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = T.ItemActive,
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                LayoutOrder = Cat._order,
                Parent = SideScroll,
            })
            Corner(6, Btn)
            Cat._order = Cat._order + 1

            -- Индикатор активности
            local Bar = New("Frame", {
                Size = UDim2.new(0, 3, 0.55, 0),
                Position = UDim2.new(0, 0, 0.225, 0),
                BackgroundColor3 = T.Accent,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = Btn,
            })
            Corner(2, Bar)

            local Ico = New("TextLabel", {
                Size = UDim2.new(0, 22, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = icon,
                TextColor3 = T.TextDim,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                Parent = Btn,
            })
            local Lbl = New("TextLabel", {
                Size = UDim2.new(1, -38, 1, 0),
                Position = UDim2.new(0, 34, 0, 0),
                BackgroundTransparency = 1,
                Text = tabName,
                TextColor3 = T.TextDim,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Btn,
            })

            Tab._btn = Btn
            Tab._ico = Ico
            Tab._lbl = Lbl
            Tab._bar = Bar

            Btn.MouseEnter:Connect(function()
                if self._win._activeTab ~= Tab then
                    Tween(Btn, { BackgroundTransparency = 0.75, BackgroundColor3 = T.ItemHover }, 0.1)
                end
            end)
            Btn.MouseLeave:Connect(function()
                if self._win._activeTab ~= Tab then
                    Tween(Btn, { BackgroundTransparency = 1 }, 0.1)
                end
            end)
            Btn.MouseButton1Click:Connect(function()
                self._win:_selectTab(Tab)
            end)

            table.insert(self._win._allTabs, Tab)
            table.insert(self._tabs, Tab)

            -- Распределение по колонкам
            function Tab:_redist()
                local w = self._win
                for i, mod in ipairs(self._modules) do
                    if w._twoCol then
                        mod._frame.Parent  = i % 2 == 1 and Col1 or Col2
                    else
                        mod._frame.Parent = Col1
                    end
                    mod._frame.LayoutOrder = math.ceil(i / (w._twoCol and 2 or 1))
                end
            end

            -- ═══════════════════════════════════════
            --          ДОБАВИТЬ МОДУЛЬ
            -- ═══════════════════════════════════════
            function Tab:AddModule(modName, modIcon)
                modIcon = modIcon or "⚙"
                local Mod = {
                    _name     = modName,
                    _icon     = modIcon,
                    _settings = {},
                    _tab      = self,
                    _expanded = true,
                }

                local MFr = New("Frame", {
                    Name = "Mod_" .. modName,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = T.ModuleBg,
                    BorderSizePixel = 0,
                    Visible = false,
                    Parent = Col1,
                })
                Corner(8, MFr)
                Stroke(T.Border, 1, MFr)

                -- Шапка модуля
                local MHd = New("TextButton", {
                    Name = "Head",
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundColor3 = T.ModuleHead,
                    Text = "",
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    Parent = MFr,
                })
                Corner(8, MHd)

                -- Иконка
                New("TextLabel", {
                    Size = UDim2.new(0, 22, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = modIcon,
                    TextColor3 = T.Accent,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    Parent = MHd,
                })
                -- Название
                New("TextLabel", {
                    Size = UDim2.new(1, -70, 1, 0),
                    Position = UDim2.new(0, 34, 0, 0),
                    BackgroundTransparency = 1,
                    Text = modName,
                    TextColor3 = T.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = MHd,
                })

                -- Кнопка свернуть
                local ColBtn = New("TextButton", {
                    Size = UDim2.new(0, 22, 0, 22),
                    Position = UDim2.new(1, -26, 0.5, -11),
                    BackgroundTransparency = 1,
                    Text = "▾",
                    TextColor3 = T.TextDim,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    Parent = MHd,
                })

                -- Тело модуля
                local MBd = New("Frame", {
                    Name = "Body",
                    Size = UDim2.new(1, 0, 0, 0),
                    Position = UDim2.new(0, 0, 0, 34),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Parent = MFr,
                })
                New("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = MBd,
                })
                New("UIPadding", { PaddingBottom = UDim.new(0, 6), Parent = MBd })

                Mod._frame = MFr
                Mod._head  = MHd
                Mod._body  = MBd

                -- Свернуть/развернуть
                local function SetExpanded(v)
                    Mod._expanded = v
                    MBd.Visible = v
                    ColBtn.Text = v and "▾" or "▸"
                end

                ColBtn.MouseButton1Click:Connect(function()
                    SetExpanded(not Mod._expanded)
                end)
                MHd.MouseEnter:Connect(function()
                    Tween(MHd, { BackgroundColor3 = T.ItemHover }, 0.1)
                end)
                MHd.MouseLeave:Connect(function()
                    Tween(MHd, { BackgroundColor3 = T.ModuleHead }, 0.1)
                end)

                table.insert(self._modules, Mod)
                self:_redist()

                -- ───────────────────────────────────────
                --              ХЕЛПЕРЫ СТРОК
                -- ───────────────────────────────────────
                local rowOrder = 0
                local function Row(h)
                    rowOrder = rowOrder + 1
                    return New("Frame", {
                        Size = UDim2.new(1, 0, 0, h),
                        BackgroundTransparency = 1,
                        LayoutOrder = rowOrder,
                        Parent = MBd,
                    })
                end
                local function RowLabel(parent, txt, ox, oy, fs, col, xa)
                    return New("TextLabel", {
                        Size = UDim2.new(0.55, 0, 1, 0),
                        Position = UDim2.new(0, ox or 10, 0, oy or 0),
                        BackgroundTransparency = 1,
                        Text = txt,
                        TextColor3 = col or T.Text,
                        TextSize = fs or 11,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = xa or Enum.TextXAlignment.Left,
                        Parent = parent,
                    })
                end

                -- ═══════════════════════════════════════
                --              TOGGLE
                -- ═══════════════════════════════════════
                function Mod:AddToggle(name, default, callback)
                    local val = default == true
                    local row = Row(32)
                    RowLabel(row, name, 10, 6)

                    local TBg = New("Frame", {
                        Size = UDim2.new(0, 34, 0, 17),
                        Position = UDim2.new(1, -42, 0.5, -8.5),
                        BackgroundColor3 = val and T.ToggleOn or T.ToggleOff,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(9, TBg)
                    local TKn = New("Frame", {
                        Size = UDim2.new(0, 13, 0, 13),
                        Position = val and UDim2.new(1, -15, 0.5, -6.5) or UDim2.new(0, 2, 0.5, -6.5),
                        BackgroundColor3 = T.White,
                        BorderSizePixel = 0,
                        Parent = TBg,
                    })
                    Corner(7, TKn)
                    local TBtn = New("TextButton", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "",
                        Parent = TBg,
                    })

                    local ctrl = {}
                    function ctrl:Set(v)
                        val = v
                        Tween(TBg, { BackgroundColor3 = v and T.ToggleOn or T.ToggleOff }, 0.15)
                        Tween(TKn, { Position = v and UDim2.new(1, -15, 0.5, -6.5) or UDim2.new(0, 2, 0.5, -6.5) }, 0.15)
                        if callback then task.spawn(callback, val) end
                    end
                    function ctrl:Get() return val end
                    TBtn.MouseButton1Click:Connect(function() ctrl:Set(not val) end)
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              SLIDER
                -- ═══════════════════════════════════════
                function Mod:AddSlider(name, min, max, default, suffix, callback)
                    if type(suffix) == "function" then callback, suffix = suffix, "" end
                    suffix = suffix or ""
                    local val = math.clamp(default or min, min, max)
                    local row = Row(42)

                    RowLabel(row, name, 10, 4)
                    local ValLbl = New("TextLabel", {
                        Size = UDim2.new(0, 65, 0, 15),
                        Position = UDim2.new(1, -70, 0, 4),
                        BackgroundTransparency = 1,
                        Text = tostring(math.floor(val)) .. suffix,
                        TextColor3 = T.TextDim,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Parent = row,
                    })

                    local TrackBg = New("Frame", {
                        Size = UDim2.new(1, -20, 0, 4),
                        Position = UDim2.new(0, 10, 0, 28),
                        BackgroundColor3 = T.SliderBg,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(2, TrackBg)

                    local pct = (val - min) / math.max(max - min, 0.001)
                    local Fill = New("Frame", {
                        Size = UDim2.new(pct, 0, 1, 0),
                        BackgroundColor3 = T.SliderFill,
                        BorderSizePixel = 0,
                        Parent = TrackBg,
                    })
                    Corner(2, Fill)
                    local Knob = New("Frame", {
                        Size = UDim2.new(0, 10, 0, 10),
                        Position = UDim2.new(pct, -5, 0.5, -5),
                        BackgroundColor3 = T.White,
                        BorderSizePixel = 0,
                        Parent = TrackBg,
                    })
                    Corner(5, Knob)
                    local SBtn = New("TextButton", {
                        Size = UDim2.new(1, 0, 0, 20),
                        Position = UDim2.new(0, 0, 0.5, -10),
                        BackgroundTransparency = 1,
                        Text = "",
                        Parent = TrackBg,
                    })

                    local sliding = false
                    local function Update(mx)
                        local abs = TrackBg.AbsolutePosition.X
                        local w = TrackBg.AbsoluteSize.X
                        local p = math.clamp((mx - abs) / w, 0, 1)
                        val = math.floor(min + (max - min) * p)
                        ValLbl.Text = tostring(val) .. suffix
                        Fill.Size = UDim2.new(p, 0, 1, 0)
                        Knob.Position = UDim2.new(p, -5, 0.5, -5)
                        if callback then task.spawn(callback, val) end
                    end

                    SBtn.MouseButton1Down:Connect(function()
                        sliding = true
                        Update(UserInputService:GetMouseLocation().X)
                    end)
                    UserInputService.InputChanged:Connect(function(inp)
                        if sliding and inp.UserInputType == Enum.UserInputType.MouseMovement then
                            Update(inp.Position.X)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(inp)
                        if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
                    end)

                    local ctrl = {}
                    function ctrl:Set(v)
                        val = math.clamp(v, min, max)
                        local p = (val - min) / math.max(max - min, 0.001)
                        ValLbl.Text = tostring(val) .. suffix
                        Fill.Size = UDim2.new(p, 0, 1, 0)
                        Knob.Position = UDim2.new(p, -5, 0.5, -5)
                        if callback then task.spawn(callback, val) end
                    end
                    function ctrl:Get() return val end
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              CHECKBOX
                -- ═══════════════════════════════════════
                function Mod:AddCheckbox(name, default, callback)
                    local val = default == true
                    local row = Row(30)
                    RowLabel(row, name, 10, 5)

                    local CBg = New("Frame", {
                        Size = UDim2.new(0, 15, 0, 15),
                        Position = UDim2.new(1, -26, 0.5, -7.5),
                        BackgroundColor3 = val and T.CheckOn or T.CheckOff,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(3, CBg)
                    local CMark = New("TextLabel", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "✓",
                        TextColor3 = T.White,
                        TextSize = 10,
                        Font = Enum.Font.GothamBold,
                        Visible = val,
                        Parent = CBg,
                    })
                    New("TextButton", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "",
                        Parent = CBg,
                    }).MouseButton1Click:Connect(function()
                        val = not val
                        Tween(CBg, { BackgroundColor3 = val and T.CheckOn or T.CheckOff }, 0.15)
                        CMark.Visible = val
                        if callback then task.spawn(callback, val) end
                    end)

                    local ctrl = {}
                    function ctrl:Set(v)
                        val = v
                        Tween(CBg, { BackgroundColor3 = v and T.CheckOn or T.CheckOff }, 0.15)
                        CMark.Visible = v
                        if callback then task.spawn(callback, val) end
                    end
                    function ctrl:Get() return val end
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              DROPDOWN
                -- ═══════════════════════════════════════
                function Mod:AddDropdown(name, options, default, callback)
                    options = options or {}
                    local val = default or options[1] or ""
                    local open = false
                    local row = Row(34)
                    RowLabel(row, name, 10, 7)

                    local DBg = New("Frame", {
                        Size = UDim2.new(0, 118, 0, 23),
                        Position = UDim2.new(1, -124, 0.5, -11.5),
                        BackgroundColor3 = T.BtnBg,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(5, DBg)
                    Stroke(T.Border, 1, DBg)

                    local DLbl = New("TextLabel", {
                        Size = UDim2.new(1, -22, 1, 0),
                        Position = UDim2.new(0, 7, 0, 0),
                        BackgroundTransparency = 1,
                        Text = tostring(val),
                        TextColor3 = T.Text,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = DBg,
                    })
                    local DArr = New("TextLabel", {
                        Size = UDim2.new(0, 18, 1, 0),
                        Position = UDim2.new(1, -20, 0, 0),
                        BackgroundTransparency = 1,
                        Text = "▾",
                        TextColor3 = T.TextDim,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        Parent = DBg,
                    })

                    local DList = New("Frame", {
                        Size = UDim2.new(1, 0, 0, #options * 24),
                        Position = UDim2.new(0, 0, 1, 2),
                        BackgroundColor3 = Color3.fromRGB(33, 33, 33),
                        BorderSizePixel = 0,
                        Visible = false,
                        ZIndex = 20,
                        Parent = DBg,
                    })
                    Corner(5, DList)
                    Stroke(T.Border, 1, DList)
                    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = DList })

                    for i, opt in ipairs(options) do
                        local OBtn = New("TextButton", {
                            Size = UDim2.new(1, 0, 0, 24),
                            BackgroundColor3 = Color3.fromRGB(33, 33, 33),
                            BackgroundTransparency = 1,
                            Text = "  " .. tostring(opt),
                            TextColor3 = T.TextDim,
                            TextSize = 10,
                            Font = Enum.Font.Gotham,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            LayoutOrder = i,
                            ZIndex = 21,
                            Parent = DList,
                        })
                        OBtn.MouseEnter:Connect(function()
                            Tween(OBtn, { BackgroundTransparency = 0.7, BackgroundColor3 = T.ItemHover }, 0.08)
                        end)
                        OBtn.MouseLeave:Connect(function()
                            Tween(OBtn, { BackgroundTransparency = 1 }, 0.08)
                        end)
                        OBtn.MouseButton1Click:Connect(function()
                            val = opt
                            DLbl.Text = tostring(opt)
                            open = false
                            DList.Visible = false
                            DArr.Text = "▾"
                            if callback then task.spawn(callback, val) end
                        end)
                    end

                    New("TextButton", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "",
                        Parent = DBg,
                    }).MouseButton1Click:Connect(function()
                        open = not open
                        DList.Visible = open
                        DArr.Text = open and "▴" or "▾"
                    end)

                    local ctrl = {}
                    function ctrl:Set(v) val = v; DLbl.Text = tostring(v); if callback then task.spawn(callback, v) end end
                    function ctrl:Get() return val end
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              BUTTON
                -- ═══════════════════════════════════════
                function Mod:AddButton(name, icon, callback)
                    if type(icon) == "function" then callback, icon = icon, "▶" end
                    icon = icon or "▶"
                    local row = Row(34)

                    local Btn = New("TextButton", {
                        Size = UDim2.new(1, -20, 0, 25),
                        Position = UDim2.new(0, 10, 0.5, -12.5),
                        BackgroundColor3 = T.BtnBg,
                        Text = icon .. "  " .. name,
                        TextColor3 = T.Text,
                        TextSize = 11,
                        Font = Enum.Font.GothamBold,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(5, Btn)
                    Btn.MouseEnter:Connect(function()
                        Tween(Btn, { BackgroundColor3 = T.ItemHover }, 0.1)
                    end)
                    Btn.MouseLeave:Connect(function()
                        Tween(Btn, { BackgroundColor3 = T.BtnBg }, 0.1)
                    end)
                    Btn.MouseButton1Click:Connect(function()
                        Tween(Btn, { BackgroundColor3 = T.Accent }, 0.08)
                        task.delay(0.18, function()
                            Tween(Btn, { BackgroundColor3 = T.BtnBg }, 0.1)
                        end)
                        if callback then task.spawn(callback) end
                    end)
                    return Btn
                end

                -- ═══════════════════════════════════════
                --              TEXTBOX
                -- ═══════════════════════════════════════
                function Mod:AddTextBox(name, placeholder, default, callback)
                    local val = default or ""
                    local row = Row(34)
                    RowLabel(row, name, 10, 7)

                    local TBg = New("Frame", {
                        Size = UDim2.new(0, 118, 0, 23),
                        Position = UDim2.new(1, -124, 0.5, -11.5),
                        BackgroundColor3 = T.BtnBg,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(5, TBg)
                    Stroke(T.Border, 1, TBg)
                    local Tbox = New("TextBox", {
                        Size = UDim2.new(1, -10, 1, 0),
                        Position = UDim2.new(0, 6, 0, 0),
                        BackgroundTransparency = 1,
                        PlaceholderText = placeholder or "...",
                        PlaceholderColor3 = T.TextDim,
                        Text = val,
                        TextColor3 = T.Text,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ClearTextOnFocus = false,
                        Parent = TBg,
                    })
                    Tbox.FocusLost:Connect(function()
                        val = Tbox.Text
                        if callback then task.spawn(callback, val) end
                    end)

                    local ctrl = {}
                    function ctrl:Set(v) val = v; Tbox.Text = tostring(v) end
                    function ctrl:Get() return val end
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              KEYBIND
                -- ═══════════════════════════════════════
                function Mod:AddKeybind(name, default, callback)
                    local key = default or Enum.KeyCode.Unknown
                    local listening = false
                    local row = Row(32)
                    RowLabel(row, name, 10, 6)

                    local KBtn = New("TextButton", {
                        Size = UDim2.new(0, 65, 0, 20),
                        Position = UDim2.new(1, -72, 0.5, -10),
                        BackgroundColor3 = T.BtnBg,
                        Text = key == Enum.KeyCode.Unknown and "None" or key.Name,
                        TextColor3 = T.TextDim,
                        TextSize = 9,
                        Font = Enum.Font.GothamBold,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    Corner(4, KBtn)
                    KBtn.MouseButton1Click:Connect(function()
                        listening = true
                        KBtn.Text = "..."
                        Tween(KBtn, { TextColor3 = T.Accent }, 0.1)
                    end)
                    UserInputService.InputBegan:Connect(function(inp)
                        if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            key = inp.KeyCode
                            KBtn.Text = key.Name
                            Tween(KBtn, { TextColor3 = T.TextDim }, 0.1)
                            if callback then task.spawn(callback, key) end
                        end
                    end)

                    local ctrl = {}
                    function ctrl:Set(k) key = k; KBtn.Text = k.Name end
                    function ctrl:Get() return key end
                    table.insert(self._settings, ctrl)
                    return ctrl
                end

                -- ═══════════════════════════════════════
                --              LABEL / SEPARATOR
                -- ═══════════════════════════════════════
                function Mod:AddLabel(text, color)
                    local row = Row(22)
                    New("TextLabel", {
                        Size = UDim2.new(1, -20, 1, 0),
                        Position = UDim2.new(0, 10, 0, 0),
                        BackgroundTransparency = 1,
                        Text = text,
                        TextColor3 = color or T.TextDim,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = row,
                    })
                    return row
                end

                function Mod:AddSeparator()
                    local row = Row(10)
                    New("Frame", {
                        Size = UDim2.new(1, -20, 0, 1),
                        Position = UDim2.new(0, 10, 0.5, 0),
                        BackgroundColor3 = T.Border,
                        BorderSizePixel = 0,
                        Parent = row,
                    })
                    return row
                end

                return Mod
            end -- AddModule

            return Tab
        end -- AddTab

        return Cat
    end -- AddCategory

    return Win
end -- CreateWindow

return Library
