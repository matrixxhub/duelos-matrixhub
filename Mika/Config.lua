local Config = {
    Name = "Mika",
    Image = "rbxassetid://0",
    HairImage = "",
    ExpressionImages = {},
    Accent = Color3.fromRGB(42, 196, 119),
    AccentSoft = Color3.fromRGB(24, 92, 64),
    Gold = Color3.fromRGB(193, 160, 91),
    Panel = Color3.fromRGB(10, 16, 14),
    PanelSoft = Color3.fromRGB(17, 27, 23),
    Text = Color3.fromRGB(232, 242, 235),
    Muted = Color3.fromRGB(139, 158, 145),
    Size = UDim2.fromOffset(154, 214),
    StartPosition = UDim2.new(0.82, 0, 0.72, 0),
    RoamRect = {
        MinX = 0.68,
        MaxX = 0.91,
        MinY = 0.48,
        MaxY = 0.82
    },
    SafeZones = {},
    Movement = {
        Enabled = true,
        MinWait = 8,
        MaxWait = 17,
        MinDuration = 2.8,
        MaxDuration = 5.5,
        Padding = 12
    },
    Animation = {
        Enabled = true,
        MinIdleWait = 4,
        MaxIdleWait = 9,
        BlinkMin = 2.4,
        BlinkMax = 5.8
    },
    Interaction = {
        Enabled = true,
        DragEnabled = true,
        DragThreshold = 8,
        ReturnAfterDrag = false
    },
    Dialogue = {
        Enabled = true,
        MaxMessages = 12,
        TypeSpeed = 0.012,
        Width = 286,
        Height = 310
    },
    Performance = {
        PauseWhenHidden = true,
        ReducedMotion = false
    },
    OnQuestion = nil,
    OnMoodChanged = nil,
    OnInteraction = nil
}

return Config