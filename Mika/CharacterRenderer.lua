local CharacterRenderer = {}
CharacterRenderer.__index = CharacterRenderer

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

function CharacterRenderer.new(config)
    local self = setmetatable({}, CharacterRenderer)
    self.Config = config
    self.Connections = {}
    self.Destroyed = false

    local player = game:GetService("Players").LocalPlayer
    local parent
    local gethuiFunction = gethui

    if type(gethuiFunction) == "function" then
        local ok, result = pcall(gethuiFunction)
        if ok and result then
            parent = result
        end
    end

    if not parent then
        local coreGui = game:GetService("CoreGui")
        local ok = pcall(function()
            parent = coreGui
            local probe = Instance.new("ScreenGui")
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if not ok then
            parent = player:WaitForChild("PlayerGui")
        end
    end

    local old = parent:FindFirstChild("MatrixHubMika")
    if old then
        old:Destroy()
    end

    self.Gui = create("ScreenGui", {
        Name = "MatrixHubMika",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 950,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, parent)

    self.Root = create("Frame", {
        Name = "MikaRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = config.StartPosition,
        Size = config.Size,
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Active = true
    }, self.Gui)

    local camera = workspace.CurrentCamera
    if camera then
        self.Scale = create("UIScale", {
            Scale = math.clamp(camera.ViewportSize.X / 520, 0.72, 1)
        }, self.Root)

        local function clampRoot()
            if not self.Root or not self.Root.Parent then
                return
            end
            local viewport = camera.ViewportSize
            self.Scale.Scale = math.clamp(viewport.X / 520, 0.72, 1)
            local scale = self.Scale.Scale
            local halfWidth = config.Size.X.Offset * scale * 0.5
            local halfHeight = config.Size.Y.Offset * scale * 0.5
            local position = self.Root.Position
            local centerX = viewport.X * position.X.Scale + position.X.Offset
            local centerY = viewport.Y * position.Y.Scale + position.Y.Offset
            local minX = math.min(halfWidth + 6, viewport.X * 0.5)
            local minY = math.min(halfHeight + 6, viewport.Y * 0.5)
            local maxX = math.max(minX, viewport.X - halfWidth - 6)
            local maxY = math.max(minY, viewport.Y - halfHeight - 6)
            self.Root.Position = UDim2.fromOffset(
                math.clamp(centerX, minX, maxX),
                math.clamp(centerY, minY, maxY)
            )
        end

        table.insert(self.Connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(clampRoot))
        clampRoot()
    end

    self.Shadow = create("ImageLabel", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.53, 13),
        Size = UDim2.new(1, 30, 1, 24),
        Image = "rbxassetid://1316045217",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.48,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(10, 10, 118, 118),
        ZIndex = 1
    }, self.Root)

    self.Glow = create("Frame", {
        Name = "Glow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.54),
        Size = UDim2.new(0.88, 0, 0.84, 0),
        BackgroundColor3 = config.Accent,
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        ZIndex = 1
    }, self.Root)
    corner(self.Glow, 90)

    self.AvatarFallback = create("Frame", {
        Name = "AvatarFallback",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.44, 0),
        Size = UDim2.fromOffset(112, 112),
        BackgroundColor3 = config.PanelSoft,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = config.Image == "rbxassetid://0",
        ZIndex = 2
    }, self.Root)
    corner(self.AvatarFallback, 56)
    create("UIStroke", {
        Color = config.Accent,
        Thickness = 1.5,
        Transparency = 0.28
    }, self.AvatarFallback)
    create("UIGradient", {
        Rotation = 135,
        Color = ColorSequence.new(config.PanelSoft, config.AccentSoft)
    }, self.AvatarFallback)
    create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "M",
        TextColor3 = config.Accent,
        TextSize = 52,
        Font = Enum.Font.GothamBold,
        ZIndex = 3
    }, self.AvatarFallback)

    self.Character = create("ImageButton", {
        Name = "Character",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Image = config.Image,
        ImageTransparency = 0,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 3
    }, self.Root)

    if type(config.HairImage) == "string" and config.HairImage ~= "" then
        self.HairLayer = create("ImageLabel", {
            Name = "HairLayer",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = config.HairImage,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 4
        }, self.Root)
    end

    self.Ring = create("UIStroke", {
        Color = config.Accent,
        Transparency = 0.78,
        Thickness = 1.2
    }, self.Glow)

    self.Status = create("TextLabel", {
        Name = "Status",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -1),
        Size = UDim2.fromOffset(88, 21),
        BackgroundColor3 = config.Panel,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Text = "MIKA  •  IDLE",
        TextColor3 = config.Accent,
        TextSize = 9,
        Font = Enum.Font.GothamMedium,
        ZIndex = 5
    }, self.Root)
    corner(self.Status, 8)
    create("UIStroke", {
        Color = config.Accent,
        Transparency = 0.72,
        Thickness = 1
    }, self.Status)

    self.Hint = create("TextLabel", {
        Name = "Hint",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 5),
        Size = UDim2.new(1, 40, 0, 18),
        BackgroundTransparency = 1,
        Text = "toca para conversar",
        TextColor3 = config.Muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextTransparency = 0.15,
        ZIndex = 5
    }, self.Root)

    return self
end

function CharacterRenderer:SetExpression(state)
    if self.Destroyed then
        return
    end
    local image = self.Config.ExpressionImages[state] or self.Config.Image
    if type(image) == "string" and image ~= "" then
        self.Character.Image = image
        if self.AvatarFallback then
            self.AvatarFallback.Visible = image == "rbxassetid://0"
        end
    end
    self.Status.Text = string.upper(self.Config.Name .. "  •  " .. tostring(state))
end

function CharacterRenderer:SetHairTilt(angle)
    if self.HairLayer and self.HairLayer.Parent then
        self.HairLayer.Rotation = math.clamp(tonumber(angle) or 0, -12, 12)
    end
end

function CharacterRenderer:SetVisible(visible)
    if self.Gui and self.Gui.Parent then
        self.Root.Visible = visible
    end
end

function CharacterRenderer:IsVisible()
    return self.Root and self.Root.Visible and self.Gui.Enabled
end

function CharacterRenderer:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
    if self.Gui then
        self.Gui:Destroy()
    end
end

return CharacterRenderer