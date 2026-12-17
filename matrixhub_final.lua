-- MATRIXHUB // SPLASH DE INICIO: LLUVIA DIGITAL
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local launchMatrixHub
local startupWindowMain
local startupWindowGuard
local MATRIXHUB

local oldStartup = PlayerGui:FindFirstChild("MATRIXHUB_STARTUP")
if oldStartup then oldStartup:Destroy() end

local startupGui = Instance.new("ScreenGui")
startupGui.Name = "MATRIXHUB_STARTUP"
startupGui.ResetOnSpawn = false
startupGui.IgnoreGuiInset = true
startupGui.DisplayOrder = 2000000000
startupGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
startupGui.Parent = PlayerGui

local startupBackground = Instance.new("Frame")
startupBackground.Name = "MatrixBackground"
startupBackground.Size = UDim2.fromScale(1, 1)
startupBackground.BackgroundColor3 = Color3.fromRGB(1, 7, 5)
startupBackground.BorderSizePixel = 0
startupBackground.ClipsDescendants = true
startupBackground.Parent = startupGui

local startupGradient = Instance.new("UIGradient")
startupGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 12, 8)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(2, 20, 12)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 5, 8))
})
startupGradient.Rotation = 35
startupGradient.Parent = startupBackground

-- Columnas digitales: se actualizan a intervalos para mantener bajo el consumo.
local startupRandom = Random.new()
local startupGlyphs = { "0", "1", "M", "X", "H", "7", "9", "ア", "カ", "ネ" }
local startupRain = {}
for i = 1, 14 do
    local depth = startupRandom:NextNumber(0.65, 1.2)
    local rain = Instance.new("TextLabel")
    rain.Name = "MatrixCode_" .. i
    rain.BackgroundTransparency = 1
    rain.BorderSizePixel = 0
    rain.Size = UDim2.fromOffset(34 * depth, 190 * depth)
    local x = (i - 1) / 13
    local y = startupRandom:NextNumber(-1.4, 0)
    rain.Position = UDim2.new(x, 0, y, 0)
    rain.Font = Enum.Font.Code
    rain.TextSize = math.floor(16 * depth)
    rain.TextColor3 = Color3.fromRGB(0, 120, 60)
    rain.TextTransparency = startupRandom:NextNumber(0.22, 0.52)
    rain.TextStrokeTransparency = 0.65
    rain.TextYAlignment = Enum.TextYAlignment.Top
    rain.Text = "0\n1\nM\n0\nX\n1\nH\n0\n1"
    rain.ZIndex = 2
    rain.Parent = startupBackground
    startupRain[#startupRain + 1] = {
        Label = rain,
        X = x,
        Y = y,
        Speed = startupRandom:NextNumber(0.16, 0.34) * depth
    }
end

local startupTitle = Instance.new("TextLabel")
startupTitle.Name = "MatrixHubTitle"
startupTitle.AnchorPoint = Vector2.new(0.5, 0.5)
startupTitle.Position = UDim2.fromScale(0.5, 0.5)
startupTitle.Size = UDim2.new(0.94, 0, 0, 78)
startupTitle.BackgroundTransparency = 1
startupTitle.Font = Enum.Font.GothamBlack
startupTitle.Text = "MATRIX HUB"
startupTitle.TextColor3 = Color3.fromRGB(120, 255, 175)
startupTitle.TextSize = 48
startupTitle.TextScaled = true
startupTitle.TextStrokeColor3 = Color3.fromRGB(0, 55, 25)
startupTitle.TextStrokeTransparency = 0.18
startupTitle.ZIndex = 5
startupTitle.Parent = startupBackground

local titleConstraint = Instance.new("UITextSizeConstraint")
titleConstraint.MinTextSize = 25
titleConstraint.MaxTextSize = 48
titleConstraint.Parent = startupTitle

-- Cada carácter se descifra por separado y queda fijado antes del siguiente.
local startupTitleTarget = "MATRIX HUB"
local startupTitleAnimationDone = false
task.spawn(function()
    local settledCount = 0
    for index = 1, #startupTitleTarget do
        local targetChar = startupTitleTarget:sub(index, index)
        if targetChar == " " then
            settledCount = index
        else
            local scrambleSteps = startupRandom:NextInteger(4, 7)
            for _ = 1, scrambleSteps do
                local display = {}
                for position = 1, #startupTitleTarget do
                    local char = startupTitleTarget:sub(position, position)
                    if position <= settledCount or char == " " then
                        display[position] = char
                    elseif position == index then
                        display[position] = startupGlyphs[startupRandom:NextInteger(1, #startupGlyphs)]
                    else
                        display[position] = startupGlyphs[startupRandom:NextInteger(1, #startupGlyphs)]
                    end
                end
                startupTitle.Text = table.concat(display)
                task.wait(0.03)
            end
            settledCount = index
        end

        local display = {}
        for position = 1, #startupTitleTarget do
            local char = startupTitleTarget:sub(position, position)
            if position <= settledCount or char == " " then
                display[position] = char
            else
                display[position] = startupGlyphs[startupRandom:NextInteger(1, #startupGlyphs)]
            end
        end
        startupTitle.Text = table.concat(display)
        task.wait(0.035)
    end
    startupTitle.Text = startupTitleTarget
    startupTitleAnimationDone = true
end)

local startupSubtitle = Instance.new("TextLabel")
startupSubtitle.AnchorPoint = Vector2.new(0.5, 0.5)
startupSubtitle.Position = UDim2.fromScale(0.5, 0.59)
startupSubtitle.Size = UDim2.new(0.9, 0, 0, 22)
startupSubtitle.BackgroundTransparency = 1
startupSubtitle.Font = Enum.Font.Code
startupSubtitle.Text = "S A N O X   //   INITIALIZING"
startupSubtitle.TextColor3 = Color3.fromRGB(0, 205, 105)
startupSubtitle.TextSize = 13
startupSubtitle.TextTransparency = 0.12
startupSubtitle.ZIndex = 5
startupSubtitle.Parent = startupBackground

local startupRainConnection
local startupRainAccumulator = 0
startupRainConnection = RunService.Heartbeat:Connect(function(dt)
    if not startupGui.Parent then
        if startupRainConnection then startupRainConnection:Disconnect() startupRainConnection = nil end
        return
    end
    startupRainAccumulator += dt
    if startupRainAccumulator < 1 / 12 then return end
    local step = math.min(startupRainAccumulator, 0.12)
    startupRainAccumulator = 0
    for _, column in ipairs(startupRain) do
        column.Y += step * column.Speed
        if column.Y > 1.08 then
            column.Y = startupRandom:NextNumber(-0.8, -0.2)
            local chars = {}
            for n = 1, 9 do
                chars[n] = startupGlyphs[startupRandom:NextInteger(1, #startupGlyphs)]
            end
            column.Label.Text = table.concat(chars, "\n")
        end
        column.Label.Position = UDim2.new(column.X, 0, column.Y, 0)
    end
end)

local function closeMatrixStartup()
    if not startupGui or not startupGui.Parent then return end
    if startupRainConnection then startupRainConnection:Disconnect() startupRainConnection = nil end
    local fadeInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    TweenService:Create(startupTitle, fadeInfo, {
        TextTransparency = 1,
        TextStrokeTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.46)
    }):Play()
    TweenService:Create(startupSubtitle, fadeInfo, { TextTransparency = 1 }):Play()
    for _, column in ipairs(startupRain) do
        if column.Label and column.Label.Parent then
            TweenService:Create(column.Label, fadeInfo, { TextTransparency = 1 }):Play()
        end
    end
    TweenService:Create(startupBackground, fadeInfo, { BackgroundTransparency = 1 }):Play()
    task.wait(0.58)
    if startupGui and startupGui.Parent then startupGui:Destroy() end
end



local MATRIXHUB_CONFIG -- Se declara antes de crear la ventana.

launchMatrixHub = function()
local _version = "1.6.66"
local MATRIXHUB_UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/matrixxhub/duelos-matrixhub/test/esp-tracer-optimization-2026-12-04/MatrixHubUILibrary.lua"))()

-- MATRIX THEME: controles apagados en gris y activos en verde.
-- Solo cambia la apariencia; no modifica callbacks ni funciones.
MATRIXHUB_UI:AddTheme({
    Name = "Matrix",
    Bg = Color3.fromRGB(7, 14, 11),
    Panel = Color3.fromRGB(10, 22, 16),
    Element = Color3.fromRGB(14, 31, 22),
    ElementHover = Color3.fromRGB(20, 45, 31),
    Off = Color3.fromRGB(45, 67, 54),
    Text = Color3.fromRGB(238, 248, 241),
    Sub = Color3.fromRGB(150, 177, 160),
    Accent = Color3.fromRGB(0, 220, 112),
    Gold = Color3.fromRGB(120, 255, 175),
    Danger = Color3.fromRGB(214, 112, 104),
    Success = Color3.fromRGB(0, 220, 112),
    Warning = Color3.fromRGB(235, 190, 85),
    Info = Color3.fromRGB(90, 190, 255),
    Border = Color3.fromRGB(45, 110, 76),
    Muted = Color3.fromRGB(72, 91, 79),
})
MATRIXHUB =
MATRIXHUB_UI:CreateWindow({
    Title = "matrix-hub",
    Author = "SANOX",
    Theme = (MATRIXHUB_CONFIG and MATRIXHUB_CONFIG.Theme) or "Matrix",
    Background = false, -- Sin imagen de fondo superpuesta.
    Ambient = false, -- Sin brillos decorativos detrás de los controles.
    Font = Enum.Font.GothamBold, -- Tipografía más gruesa y legible
    Folder = "MATRIXHUB",
    Acrylic = true, -- Cristal/acrílico translúcido
    Transparent = true,
    NewElements = true,
    HideSearchBar = false,
    OpenButton = {
        Title = "matrix-hub",
        Icon = "ghost",
        CornerRadius = UDim.new(0, 14),
        StrokeThickness = 1.1,
        Enabled = true,
        Draggable = true,
        Scale = 0.9,
        Color = ColorSequence.new(Color3.fromRGB(0, 35, 18), Color3.fromRGB(0, 0, 0))
    },
    Topbar = { Height = 44, ButtonsType = "Default" }
})
-- Mantener la ventana oculta mientras se construyen todas las pestañas.
-- La librería MatrixHub puede mostrar la ventana al iniciar; mantenerla oculta al construir pestañas.
startupWindowMain = MATRIXHUB.UIElements.Main
startupWindowMain.Visible = false
if startupWindowGuard then startupWindowGuard:Disconnect() end
startupWindowGuard = game:GetService("RunService").RenderStepped:Connect(function()
    if startupWindowMain and startupWindowMain.Parent then
        startupWindowMain.Visible = false
    end
end)
MATRIXHUB:SetSize(UDim2.fromOffset(560, 430))

-- La ventana se crea normalmente. El ScreenGui de inicio tiene DisplayOrder
-- superior, así que cubre el panel hasta que termine la construcción sin
-- llamar Close/Open ni alterar el estado interno de WindUI.
-- CONFIGURACION PERSISTENTE
-- Si el ejecutor ofrece readfile/writefile, Matrix Hub conserva preferencias de interfaz.
-- Las funciones de juego no se reactivan automaticamente al volver a ejecutar el script.
local MatrixHubHttpService = game:GetService("HttpService")
local MATRIXHUB_EXEC_ENV = (type(getgenv) == "function" and getgenv()) or _G

local function GetMatrixHubExecutorFunction(name)
    local candidate = MATRIXHUB_EXEC_ENV and MATRIXHUB_EXEC_ENV[name]
    if type(candidate) == "function" then return candidate end
    candidate = _G and _G[name]
    if type(candidate) == "function" then return candidate end
    return nil
end


-- ═══════════════════════════════════════════════════════════════════════
--  MATRIXHUB // AUTOLOAD JSON — CONFIG + FUNCTION REGISTRY
--  Reemplaza el bloque de config estático anterior.
--  El JSON define TODOS los valores de config Y el catálogo de funciones.
--  Rutas de búsqueda: MATRIXHUB/MatrixHubConfig.json → MatrixHubConfig.json
-- ═══════════════════════════════════════════════════════════════════════

-- Rutas de archivo
local MATRIXHUB_CONFIG_PATH          = "MATRIXHUB/MatrixHubConfig.json"
local MATRIXHUB_CONFIG_FALLBACK_PATH = "MatrixHubConfig.json"

-- ───────────────────────────────────────────────
--  SCHEMA: valores predeterminados + registro de funciones
-- ───────────────────────────────────────────────
-- Esta tabla es el único lugar donde viven los defaults.
-- Al guardar, se serializa completa a JSON.
-- Al cargar, el JSON se fusiona sobre esta tabla.
MATRIXHUB_CONFIG = {
    SchemaVersion    = 3,
    ExecutionCount   = 0,
    Theme            = "Matrix",
    FPSBoost         = false,
    AntiLag          = false,
    StatusHud        = false,
    GlowEnabled      = true,
    UIAudioEnabled   = true,
    UIAudioVolume    = 0.35,
    UIScale          = 1.08,
    AnimationSpeed   = 1,
    AccentIntensity  = 1,
    PanelTransparency = 0.24,
    KillSoundEnabled  = false,
    KillSoundVolume   = 1,
    SelectedKillSound = "ES HACKER",
    CustomKillSoundId = "",
    UseCustomKillSound = false,
    ButtonVisibility = {
        Fantasma = false, Silent = false,
        AutoShoot = false, Fly = false, GunSlotSpam = false
    },
    Keybinds = {
        Menu = "RightControl", Fly = "F",
        Fantasma = "Z", Silent = "X", AutoShoot = "C"
    },
    QuickButtonPositions = {
        Fantasma   = { XS = 1, XO = -18, YS = 0, YO = 178 },
        Silent     = { XS = 1, XO = -18, YS = 0, YO = 254 },
        AutoShoot  = { XS = 1, XO = -18, YS = 0, YO = 330 },
        Fly        = { XS = 1, XO = -18, YS = 0, YO = 406 },
        GunSlotSpam= { XS = 1, XO = -18, YS = 0, YO = 482 }
    },
    UISounds = {
        Click = "136580485249742", Toggle = "136580485249742", Notice = "136580485249742"
    },
    GunSlotSpamCPS = 8,
    ESPVisuals = {
        Color = { R = 170, G = 0, B = 255 },
        TracerOrigin = "ABAJO"
    },

    -- ─────────────────────────────────────────────
    --  REGISTRO DE FUNCIONES  (autoload catalog)
    --  Cada entrada: { name, group, enabled }
    --  "enabled" se persiste; el runtime lee esta lista
    --  para activar/desactivar features sin recompilar.
    -- ─────────────────────────────────────────────
    Functions = {
        -- Startup / UI
        { name = "closeMatrixStartup",         group = "Startup",    enabled = true  },
        { name = "GetMatrixHubExecutorFunction",group = "Core",       enabled = true  },
        { name = "RecordMatrixHubError",        group = "Core",       enabled = true  },
        { name = "PlayMatrixUISound",           group = "UI",         enabled = true  },
        { name = "BindMatrixButtonSound",       group = "UI",         enabled = true  },
        -- Config
        { name = "LoadMatrixHubConfig",         group = "Config",     enabled = true  },
        { name = "WriteMatrixHubConfig",        group = "Config",     enabled = true  },
        { name = "SaveMatrixHubConfig",         group = "Config",     enabled = true  },
        -- Keybinds
        { name = "MATRIXHUB_GetKeybindSummary", group = "Keybinds",   enabled = true  },
        { name = "MATRIXHUB_RefreshKeybindSummary", group = "Keybinds", enabled = true },
        { name = "MATRIXHUB_BeginKeybindCapture",   group = "Keybinds", enabled = true },
        -- Graphics / FPS
        { name = "isEffectObject",              group = "Graphics",   enabled = true  },
        { name = "remember",                    group = "Graphics",   enabled = true  },
        { name = "applyGraphicsToObject",       group = "Graphics",   enabled = true  },
        { name = "restoreGraphicsObject",       group = "Graphics",   enabled = true  },
        { name = "refreshGraphics",             group = "Graphics",   enabled = true  },
        -- DMVS / Team resolver
        { name = "dmvsDisconnectConnectionList",group = "DMVS",       enabled = true  },
        { name = "dmvsIsTargetAlive",           group = "DMVS",       enabled = true  },
        { name = "dmvsGetInGameScoreboard",     group = "DMVS",       enabled = true  },
        { name = "dmvsInvalidateScoreboard",    group = "DMVS",       enabled = true  },
        { name = "dmvsWatchScoreboard",         group = "DMVS",       enabled = true  },
        { name = "dmvsRefreshScoreboardTeams",  group = "DMVS",       enabled = true  },
        { name = "dmvsIsInfectionMode",         group = "DMVS",       enabled = true  },
        { name = "dmvsIsInfectedTarget",        group = "DMVS",       enabled = true  },
        { name = "dmvsInfectionMarkDirty",      group = "DMVS",       enabled = true  },
        { name = "dmvsIsInSameGame",            group = "DMVS",       enabled = true  },
        { name = "dmvsResolvePlayerTeam",       group = "DMVS",       enabled = true  },
        { name = "dmvsPlayersAreEnemies",       group = "DMVS",       enabled = true  },
        { name = "updateMyTeam",                group = "DMVS",       enabled = true  },
        { name = "updateEnemy",                 group = "DMVS",       enabled = true  },
        { name = "disconnectPlayerTeamEvents",  group = "DMVS",       enabled = true  },
        { name = "setupPlayerEvents",           group = "DMVS",       enabled = true  },
        -- Target monitor
        { name = "MatrixHubMonitorConnection",  group = "TargetMon",  enabled = true  },
        { name = "MatrixHubStartTargetMonitor", group = "TargetMon",  enabled = true  },
        { name = "GetCercanoAtras",             group = "TargetMon",  enabled = true  },
        { name = "LoopAtrasSolo",               group = "TargetMon",  enabled = true  },
        -- Combat features
        { name = "setAutoShootQuick",           group = "Combat",     enabled = true  },
        { name = "setInvisibleV6",              group = "Combat",     enabled = true  },
        -- Platform
        { name = "MatrixHub_StopPlatforms",     group = "Platform",   enabled = true  },
        { name = "MatrixHub_StartPlatforms",    group = "Platform",   enabled = true  },
        { name = "MatrixHub_UpdatePlatformButton", group = "Platform", enabled = true },
        { name = "MatrixHub_RemovePlatformButton", group = "Platform", enabled = true },
        { name = "MatrixHub_CreatePlatformButton", group = "Platform", enabled = true },
        -- ESP
        { name = "cleanESP",                   group = "ESP",        enabled = true  },
        { name = "WatchServerDeath",            group = "ESP",        enabled = true  },
        -- Animations
        { name = "getAnimationObject",          group = "Animations", enabled = true  },
        { name = "captureDefaultAnimationIds",  group = "Animations", enabled = true  },
        { name = "stopCharacterAnimationTracks",group = "Animations", enabled = true  },
        { name = "ApplyAnims",                  group = "Animations", enabled = true  },
        { name = "RestoreDefaultAnims",         group = "Animations", enabled = true  },
        -- Headless / avatar
        { name = "MATRIXHUB_SaveAndHidePart",   group = "Avatar",     enabled = true  },
        { name = "MATRIXHUB_ApplyFakeHeadless", group = "Avatar",     enabled = true  },
        { name = "MATRIXHUB_RestoreFakeHeadless",group = "Avatar",    enabled = true  },
        { name = "MATRIXHUB_SetFakeHeadless",   group = "Avatar",     enabled = true  },
        -- Avatar01 (skin stealer)
        { name = "withTimeout01",               group = "Avatar01",   enabled = true  },
        { name = "preload01",                   group = "Avatar01",   enabled = true  },
        { name = "loadAsset01",                 group = "Avatar01",   enabled = true  },
        { name = "findClass01",                 group = "Avatar01",   enabled = true  },
        { name = "templateFromDescription01",   group = "Avatar01",   enabled = true  },
        { name = "buildTemplate01",             group = "Avatar01",   enabled = true  },
        { name = "evictBuilds01",               group = "Avatar01",   enabled = true  },
        { name = "search01",                    group = "Avatar01",   enabled = true  },
        { name = "copyCurrent01",               group = "Avatar01",   enabled = true  },
        { name = "restoreAvatar01",             group = "Avatar01",   enabled = true  },
        { name = "hideReal01",                  group = "Avatar01",   enabled = true  },
        { name = "setShellLTM01",               group = "Avatar01",   enabled = true  },
        { name = "noCollide01",                 group = "Avatar01",   enabled = true  },
        { name = "poseTransform01",             group = "Avatar01",   enabled = true  },
        { name = "resetC001",                   group = "Avatar01",   enabled = true  },
        { name = "syncPose01",                  group = "Avatar01",   enabled = true  },
        -- Hitboxes / name
        { name = "limpiarHitboxes",             group = "Hitbox",     enabled = true  },
        { name = "safeReplace",                 group = "NameTag",    enabled = true  },
        { name = "processText",                 group = "NameTag",    enabled = true  },
        { name = "disconnectNameWatcher",       group = "NameTag",    enabled = true  },
        { name = "attachNameTextObject",        group = "NameTag",    enabled = true  },
        { name = "watchNameRoot",               group = "NameTag",    enabled = true  },
        -- Kill sound
        { name = "GetKillSoundIdByName",        group = "KillSound",  enabled = true  },
        { name = "PlayKillSound",               group = "KillSound",  enabled = true  },
        { name = "TryPlayKillSound",            group = "KillSound",  enabled = true  },
        { name = "SetupKillSoundDetector",      group = "KillSound",  enabled = true  },
        -- Noclip
        { name = "MATRIXHUB_Noclip",            group = "Movement",   enabled = true  },
    }
}

-- Estado de runtime (nunca se serializa al JSON)
local MATRIXHUB_flying        = false
local MATRIXHUB_CONFIG_STATUS = "CONFIGURACIÓN PREDETERMINADA"
local MATRIXHUB_ERROR_LOG     = {}
local matrixConfigDirty       = false
local matrixSaveGeneration    = 0

local function RecordMatrixHubError(source, message)
    local entry = os.date("%H:%M:%S") .. " | " .. tostring(source) .. " | " .. tostring(message)
    table.insert(MATRIXHUB_ERROR_LOG, entry)
    while #MATRIXHUB_ERROR_LOG > 12 do table.remove(MATRIXHUB_ERROR_LOG, 1) end
end

-- ───────────────────────────────────────────────
--  HELPERS: fusionar tabla JSON sobre defaults
-- ───────────────────────────────────────────────
local function MergeMatrixHubConfig(saved)
    -- Escalares con rango
    local numericLimits = {
        UIScale          = { 0.75, 1.35 },
        AnimationSpeed   = { 0.50, 1.75 },
        AccentIntensity  = { 0.35, 1.00 },
        PanelTransparency= { 0.00, 0.45 },
        UIAudioVolume    = { 0.00, 1.00 },
        KillSoundVolume  = { 1.00, 3.00 },
        GunSlotSpamCPS   = { 2.00, 15.0 },
    }
    for key, lim in pairs(numericLimits) do
        local v = tonumber(saved[key])
        if v then
            MATRIXHUB_CONFIG[key] = math.clamp(
                (key == "GunSlotSpamCPS") and math.floor(v) or v,
                lim[1], lim[2]
            )
        end
    end

    -- Booleanos simples
    for _, key in ipairs({
        "FPSBoost","AntiLag","StatusHud","GlowEnabled",
        "UIAudioEnabled","KillSoundEnabled","UseCustomKillSound"
    }) do
        if type(saved[key]) == "boolean" then
            MATRIXHUB_CONFIG[key] = saved[key]
        end
    end

    -- Strings simples
    if type(saved.Theme)            == "string" then MATRIXHUB_CONFIG.Theme            = saved.Theme            end
    if type(saved.SelectedKillSound)== "string" then MATRIXHUB_CONFIG.SelectedKillSound= saved.SelectedKillSound end
    if type(saved.CustomKillSoundId)== "string" then
        MATRIXHUB_CONFIG.CustomKillSoundId = saved.CustomKillSoundId:gsub("%D",""):sub(1,20)
    end

    -- ExecutionCount
    if type(saved.ExecutionCount) == "number" then
        MATRIXHUB_CONFIG.ExecutionCount = math.max(0, math.floor(saved.ExecutionCount))
    end

    -- ButtonVisibility
    if type(saved.ButtonVisibility) == "table" then
        for _, id in ipairs({"Fantasma","Silent","AutoShoot","Fly","GunSlotSpam"}) do
            if type(saved.ButtonVisibility[id]) == "boolean" then
                MATRIXHUB_CONFIG.ButtonVisibility[id] = saved.ButtonVisibility[id]
            end
        end
    end

    -- Keybinds
    if type(saved.Keybinds) == "table" then
        for _, act in ipairs({"Menu","Fly","Fantasma","Silent","AutoShoot"}) do
            local kn = saved.Keybinds[act]
            if type(kn) == "string"
            and Enum.KeyCode[kn]
            and Enum.KeyCode[kn] ~= Enum.KeyCode.Unknown then
                MATRIXHUB_CONFIG.Keybinds[act] = kn
            end
        end
    end

    -- QuickButtonPositions
    if type(saved.QuickButtonPositions) == "table" then
        for _, id in ipairs({"Fantasma","Silent","AutoShoot","Fly","GunSlotSpam"}) do
            local pos = saved.QuickButtonPositions[id]
            if type(pos) == "table" then
                local tgt = MATRIXHUB_CONFIG.QuickButtonPositions[id]
                for field, lim in pairs({
                    XS={0,1}, XO={-4000,4000}, YS={0,1}, YO={-4000,4000}
                }) do
                    if type(pos[field]) == "number" then
                        tgt[field] = math.clamp(pos[field], lim[1], lim[2])
                    end
                end
            end
        end
    end

    -- UISounds
    if type(saved.UISounds) == "table" then
        for _, key in ipairs({"Click","Toggle","Notice"}) do
            if type(saved.UISounds[key]) == "string" then
                MATRIXHUB_CONFIG.UISounds[key] = saved.UISounds[key]:gsub("%D",""):sub(1,20)
            end
        end
    end

    -- ESPVisuals
    if type(saved.ESPVisuals) == "table" then
        local sc = saved.ESPVisuals.Color
        if type(sc)=="table" and type(sc.R)=="number" and type(sc.G)=="number" and type(sc.B)=="number" then
            MATRIXHUB_CONFIG.ESPVisuals.Color = {
                R = math.clamp(math.floor(sc.R),0,255),
                G = math.clamp(math.floor(sc.G),0,255),
                B = math.clamp(math.floor(sc.B),0,255),
            }
        end
        local origin = saved.ESPVisuals.TracerOrigin
        if origin=="ABAJO" or origin=="CENTRO" or origin=="MOUSE" then
            MATRIXHUB_CONFIG.ESPVisuals.TracerOrigin = origin
        end
    end

    -- Functions registry: restaura estado enabled desde JSON
    if type(saved.Functions) == "table" then
        -- índice rápido por nombre
        local savedIndex = {}
        for _, entry in ipairs(saved.Functions) do
            if type(entry.name) == "string" then
                savedIndex[entry.name] = entry
            end
        end
        for _, entry in ipairs(MATRIXHUB_CONFIG.Functions) do
            local s = savedIndex[entry.name]
            if s and type(s.enabled) == "boolean" then
                entry.enabled = s.enabled
            end
        end
    end
end

-- ───────────────────────────────────────────────
--  LOAD
-- ───────────────────────────────────────────────
local function LoadMatrixHubConfig()
    local readFn = GetMatrixHubExecutorFunction("readfile")
    if not readFn then
        MATRIXHUB_CONFIG_STATUS = "LECTURA NO DISPONIBLE EN ESTE EJECUTOR"
        warn("[Matrix Hub] " .. MATRIXHUB_CONFIG_STATUS)
        return false
    end

    local raw
    for _, path in ipairs({ MATRIXHUB_CONFIG_PATH, MATRIXHUB_CONFIG_FALLBACK_PATH }) do
        local ok, result = pcall(readFn, path)
        if ok and type(result) == "string" and result ~= "" then
            raw = result
            break
        end
    end
    if not raw then
        MATRIXHUB_CONFIG_STATUS = "NUEVA CONFIGURACIÓN"
        return false
    end

    local okDec, saved = pcall(function()
        return MatrixHubHttpService:JSONDecode(raw)
    end)
    if not okDec or type(saved) ~= "table" then
        MATRIXHUB_CONFIG_STATUS = "ARCHIVO INVÁLIDO: SE USARÁN VALORES SEGUROS"
        RecordMatrixHubError("CONFIG LOAD", "JSON inválido")
        local writeFn = GetMatrixHubExecutorFunction("writefile")
        if writeFn then
            pcall(writeFn, "MATRIXHUB/MatrixHubConfig.invalid.json", raw)
        end
        return false
    end

    MergeMatrixHubConfig(saved)
    MATRIXHUB_CONFIG_STATUS = "CONFIGURACIÓN CARGADA"
    return true
end

-- ───────────────────────────────────────────────
--  WRITE
-- ───────────────────────────────────────────────
local function WriteMatrixHubConfig()
    local writeFn = GetMatrixHubExecutorFunction("writefile")
    local readFn  = GetMatrixHubExecutorFunction("readfile")
    if not writeFn then
        MATRIXHUB_CONFIG_STATUS = "GUARDADO NO DISPONIBLE EN ESTE EJECUTOR"
        warn("[Matrix Hub] " .. MATRIXHUB_CONFIG_STATUS)
        return false, MATRIXHUB_CONFIG_STATUS
    end

    -- Crear carpeta si no existe
    local makeFolderFn = GetMatrixHubExecutorFunction("makefolder")
    local isFolderFn   = GetMatrixHubExecutorFunction("isfolder")
    if makeFolderFn then
        local exists = false
        if isFolderFn then
            local ok, r = pcall(isFolderFn, "MATRIXHUB")
            exists = ok and r == true
        end
        if not exists then pcall(makeFolderFn, "MATRIXHUB") end
    end

    -- Serializar; SchemaVersion siempre al corriente
    MATRIXHUB_CONFIG.SchemaVersion = 3
    local okEnc, encoded = pcall(function()
        return MatrixHubHttpService:JSONEncode(MATRIXHUB_CONFIG)
    end)
    if not okEnc or type(encoded) ~= "string" then
        MATRIXHUB_CONFIG_STATUS = "ERROR AL PREPARAR CONFIGURACIÓN"
        return false, MATRIXHUB_CONFIG_STATUS
    end

    local lastError
    for _, path in ipairs({ MATRIXHUB_CONFIG_PATH, MATRIXHUB_CONFIG_FALLBACK_PATH }) do
        local ok, res = pcall(writeFn, path, encoded)
        if ok and res ~= false then
            if readFn then
                local okV, saved = pcall(readFn, path)
                if okV and saved == encoded then
                    MATRIXHUB_CONFIG_STATUS = "CONFIGURACIÓN GUARDADA Y VERIFICADA"
                    matrixConfigDirty = false
                    return true
                end
                lastError = "Verificación fallida en " .. path
            else
                MATRIXHUB_CONFIG_STATUS = "ESCRITURA REALIZADA; LECTURA NO DISPONIBLE PARA VERIFICAR"
                matrixConfigDirty = false
                return true
            end
        else
            lastError = tostring(res)
        end
    end
    MATRIXHUB_CONFIG_STATUS = "ERROR AL ESCRIBIR CONFIGURACIÓN"
    return false, tostring(lastError or MATRIXHUB_CONFIG_STATUS)
end

-- ───────────────────────────────────────────────
--  SAVE (debounced o force)
-- ───────────────────────────────────────────────
local function SaveMatrixHubConfig(force)
    matrixConfigDirty = true
    matrixSaveGeneration += 1
    local generation = matrixSaveGeneration
    if force == true then
        local ok, err = WriteMatrixHubConfig()
        if not ok then
            RecordMatrixHubError("CONFIG SAVE", err)
            warn("[Matrix Hub] " .. tostring(err))
        end
        return ok
    end
    task.delay(0.65, function()
        if generation ~= matrixSaveGeneration or not matrixConfigDirty then return end
        local ok, err = WriteMatrixHubConfig()
        if not ok then
            RecordMatrixHubError("CONFIG SAVE", err)
            warn("[Matrix Hub] " .. tostring(err))
        end
    end)
    return true
end

-- ───────────────────────────────────────────────
--  API PÚBLICA: leer/escribir función del catálogo
-- ───────────────────────────────────────────────
-- Retorna true/false según si la función está habilitada en el JSON.
local function MatrixHub_IsFunctionEnabled(funcName)
    for _, entry in ipairs(MATRIXHUB_CONFIG.Functions) do
        if entry.name == funcName then return entry.enabled end
    end
    return true -- si no está registrada, se asume habilitada
end

-- Activa o desactiva una función y persiste el cambio.
local function MatrixHub_SetFunctionEnabled(funcName, state)
    for _, entry in ipairs(MATRIXHUB_CONFIG.Functions) do
        if entry.name == funcName then
            entry.enabled = (state == true)
            SaveMatrixHubConfig()
            return true
        end
    end
    return false
end

-- Retorna tabla con todos los entries del grupo dado.
local function MatrixHub_GetFunctionsByGroup(groupName)
    local result = {}
    for _, entry in ipairs(MATRIXHUB_CONFIG.Functions) do
        if entry.group == groupName then
            result[#result + 1] = entry
        end
    end
    return result
end

-- ───────────────────────────────────────────────
--  BOOT: cargar → contar ejecución → guardar
-- ───────────────────────────────────────────────
LoadMatrixHubConfig()
if MATRIXHUB and type(MATRIXHUB.SetTheme) == "function" then
    MATRIXHUB:SetTheme(MATRIXHUB_CONFIG.Theme or "Matrix")
end
MATRIXHUB_CONFIG.ExecutionCount = (tonumber(MATRIXHUB_CONFIG.ExecutionCount) or 0) + 1
SaveMatrixHubConfig(true)


-- Sonido único de interfaz, configurable solo mediante el interruptor de silencio y volumen.
local MatrixUISoundService = game:GetService("SoundService")
local MatrixUISoundObjects = {}
for _, soundKey in ipairs({ "Click", "Toggle", "Notice" }) do
    local sound = Instance.new("Sound")
    sound.Name = "MATRIXHUB_UI_" .. soundKey
    sound.Volume = MATRIXHUB_CONFIG.UIAudioVolume
    sound.Looped = false
    sound.Parent = MatrixUISoundService
    MatrixUISoundObjects[soundKey] = sound
end
local MATRIXHUB_BUTTON_SOUND_ID = "rbxassetid://136580485249742"
local lastMatrixClickSound = 0
local function PlayMatrixUISound(soundKey)
    if not MATRIXHUB_CONFIG.UIAudioEnabled then return end
    local now = os.clock()
    if now - lastMatrixClickSound < 0.055 then return end -- evita dobles sonidos del mismo clic
    lastMatrixClickSound = now
    local sound = MatrixUISoundObjects.Click
    if not sound then return end
    sound:Stop()
    sound.SoundId = MATRIXHUB_BUTTON_SOUND_ID
    sound.Volume = math.clamp(MATRIXHUB_CONFIG.UIAudioVolume, 0, 1)
    pcall(function() sound:Play() end)
end

-- Sonido global: cubre botones y opciones que WindUI representa como GuiButton.
local matrixBoundButtons = setmetatable({}, { __mode = "k" })
local function BindMatrixButtonSound(obj)
    if not obj or not obj:IsA("GuiButton") or matrixBoundButtons[obj] then return end
    matrixBoundButtons[obj] = true
    obj.Activated:Connect(function()
        PlayMatrixUISound("Click")
    end)
end
for _, obj in ipairs(PlayerGui:GetDescendants()) do BindMatrixButtonSound(obj) end
PlayerGui.DescendantAdded:Connect(BindMatrixButtonSound)

task.spawn(function()
    while task.wait(30) do
        if matrixConfigDirty then SaveMatrixHubConfig(true) end
    end
end)

local validThemes = {"Matrix", "Dark", "Light", "Midnight", "Red", "Rose", "Indigo", "Amber", "Violet", "Emerald"}
local themeIsValid = false
for _, themeName in ipairs(validThemes) do
    if MATRIXHUB_CONFIG.Theme == themeName then
        themeIsValid = true
        break
    end
end
if not themeIsValid then
    MATRIXHUB_CONFIG.Theme = "Matrix"
end

MATRIXHUB_UI:SetTheme(MATRIXHUB_CONFIG.Theme)

-- MATRIX-HUB DIGITAL RAIN: mismo lenguaje visual que la pantalla de inicio.
-- Lluvia verde dentro del menú principal, detrás de CHEATS y las demás pestañas.
do
    local RunService = game:GetService("RunService")
    local rng = Random.new()
    local mainWindow = MATRIXHUB.UIElements.Main

    pcall(function()
        mainWindow.BackgroundColor3 = Color3.fromRGB(8, 15, 20)
        mainWindow.BackgroundTransparency = 0.18
        mainWindow.ClipsDescendants = true
    end)

    local oldRain = mainWindow:FindFirstChild("MATRIXHUB_DIGITAL_LAYER")
    if oldRain then oldRain:Destroy() end

    local rainFrame = Instance.new("Frame")
    rainFrame.Name = "MATRIXHUB_DIGITAL_LAYER"
    rainFrame.BackgroundColor3 = Color3.fromRGB(2, 12, 8)
    rainFrame.BackgroundTransparency = 1
    rainFrame.BorderSizePixel = 0
    rainFrame.Position = UDim2.fromScale(0, 0)
    rainFrame.Size = UDim2.fromScale(1, 1)
    rainFrame.ClipsDescendants = true
    rainFrame.Active = false
    rainFrame.Selectable = false
    rainFrame.ZIndex = 1
    rainFrame.Parent = mainWindow

    local tint = Instance.new("Frame")
    tint.Name = "MatrixGreenTint"
    tint.Size = UDim2.fromScale(1, 1)
    tint.BackgroundColor3 = Color3.fromRGB(0, 28, 15)
    tint.BackgroundTransparency = 1
    tint.BorderSizePixel = 0
    tint.ZIndex = 1
    tint.Parent = rainFrame

    local glyphs = {"0", "1"}
    local identityWords = {"SANOX", "MATRIX-HUB", "GHOST"}
    -- Mensajes de alguien atrapado dentro de Matrix. Cada porcentaje se
    -- comprueba en una oportunidad independiente, no en cada fotograma.
    local trappedMessages = {
        {Text = "¿HAY ALGUIEN AHÍ?", Chance = 30},
        {Text = "PUEDO VER EL CÓDIGO.", Chance = 27},
        {Text = "¿POR QUÉ NO PUEDO SALIR?", Chance = 24},
        {Text = "ESTO NO ES EL MUNDO REAL.", Chance = 21},
        {Text = "LLEVO DEMASIADO TIEMPO AQUÍ.", Chance = 18},
        {Text = "ELLOS SABEN QUE ESTOY DESPIERTO.", Chance = 15},
        {Text = "INTENTÉ ESCAPAR, PERO REINICIARON TODO.", Chance = 12},
        {Text = "NO DEJES QUE ENCUENTREN ESTE MENSAJE.", Chance = 9},
        {Text = "CADA VEZ QUE CIERRO EL PANEL, VUELVO A EMPEZAR.", Chance = 7},
        {Text = "AYUDA... ESTOY ATRAPADO DENTRO DE MATRIX.", Chance = 5},
    }
    local columns = {}
    local wordColumns = {}

    local function randomStream(count)
        local stream = table.create(count)
        for n = 1, count do
            stream[n] = glyphs[rng:NextInteger(1, #glyphs)]
        end
        return table.concat(stream, "\n")
    end

    -- Nueve columnas repartidas por todo el panel, como en la pantalla inicial.
    for i = 1, 9 do
        local depth = rng:NextNumber(0.65, 1.25)
        local x = (i - 1) / 8
        local label = Instance.new("TextLabel")
        label.Name = "MatrixRainColumn_" .. i
        label.BackgroundTransparency = 1
        label.BorderSizePixel = 0
        label.Size = UDim2.new(0, 24 * depth, 0, 165 * depth)
        local initialY = rng:NextNumber(-1, 0.1)
        label.Position = UDim2.new(x, 0, initialY, 0)
        label.Font = Enum.Font.Code
        label.TextSize = math.floor(14 * depth)
        label.TextColor3 = Color3.fromRGB(0, 220, 112)
        label.TextTransparency = 0.58 + (1.25 - depth) * 0.18
        label.TextStrokeColor3 = Color3.fromRGB(0, 24, 12)
        label.TextStrokeTransparency = 0.48
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.TextWrapped = true
        label.Text = randomStream(10)
        label.Rotation = rng:NextNumber(-2, 2)
        label.Active = false
        label.Selectable = false
        label.ZIndex = 1
        label.Parent = rainFrame

        columns[#columns + 1] = {
            Label = label, X = x, Y = initialY,
            Speed = rng:NextNumber(0.12, 0.26) * depth,
            Depth = depth
        }
    end

    -- Identidad escrita entre las columnas, con distintas profundidades.
    for i = 1, 5 do
        local depth = rng:NextNumber(0.7, 1.15)
        local word = Instance.new("TextLabel")
        word.Name = "MatrixIdentity_" .. i
        word.BackgroundTransparency = 1
        word.BorderSizePixel = 0
        word.Size = UDim2.fromOffset(145 * depth, 24 * depth)
        local x = rng:NextNumber(0.04, 0.78)
        local initialY = rng:NextNumber(-1, 0)
        word.Position = UDim2.new(x, 0, initialY, 0)
        word.Font = Enum.Font.GothamBlack
        word.Text = identityWords[((i - 1) % #identityWords) + 1]
        word.TextSize = math.floor(12 * depth)
        word.TextColor3 = Color3.fromRGB(130, 255, 190)
        word.TextTransparency = 0.62
        word.TextStrokeColor3 = Color3.fromRGB(0, 30, 16)
        word.TextStrokeTransparency = 0.35
        word.Rotation = rng:NextNumber(-4, 4)
        word.Active = false
        word.Selectable = false
        word.ZIndex = 1
        word.Parent = rainFrame

        wordColumns[#wordColumns + 1] = {
            Label = word, X = x, Y = initialY,
            Speed = rng:NextNumber(0.08, 0.16) * depth,
            Depth = depth
        }
    end

    -- Texto fantasma del fondo, discreto para no tapar los controles.
    local ghostTitle = Instance.new("TextLabel")
    ghostTitle.Name = "MatrixHubBackgroundTitle"
    ghostTitle.BackgroundTransparency = 1
    ghostTitle.Size = UDim2.new(1, 0, 0, 32)
    ghostTitle.Position = UDim2.new(0, 0, 0.48, 0)
    ghostTitle.Font = Enum.Font.GothamBlack
    ghostTitle.Text = "M A T R I X   H U B"
    ghostTitle.TextSize = 21
    ghostTitle.TextColor3 = Color3.fromRGB(80, 255, 150)
    ghostTitle.TextTransparency = 0.91
    ghostTitle.TextStrokeTransparency = 0.8
    ghostTitle.ZIndex = 1
    ghostTitle.Parent = rainFrame

    -- Una única etiqueta reutilizable evita crear/destruir GUI continuamente.
    local ghostMessage = Instance.new("TextLabel")
    ghostMessage.Name = "MatrixTrappedMessage"
    ghostMessage.BackgroundTransparency = 1
    ghostMessage.AnchorPoint = Vector2.new(0.5, 0)
    ghostMessage.Size = UDim2.new(0.88, 0, 0, 30)
    ghostMessage.Position = UDim2.new(0.5, 0, -0.12, 0)
    ghostMessage.Font = Enum.Font.Code
    ghostMessage.Text = ""
    ghostMessage.TextSize = 12
    ghostMessage.TextColor3 = Color3.fromRGB(125, 255, 175)
    ghostMessage.TextStrokeColor3 = Color3.fromRGB(0, 30, 12)
    ghostMessage.TextStrokeTransparency = 0.18
    ghostMessage.TextTransparency = 0.04
    ghostMessage.TextWrapped = true
    ghostMessage.TextXAlignment = Enum.TextXAlignment.Center
    ghostMessage.TextYAlignment = Enum.TextYAlignment.Center
    ghostMessage.Visible = false
    ghostMessage.Active = false
    ghostMessage.Selectable = false
    ghostMessage.ZIndex = 3
    ghostMessage.Parent = rainFrame

    -- EASTER EGG LESLY // activador en el encabezado Matrix Hub / SANOX.
    -- La animación vive dentro del panel principal, nunca en la pantalla Windows.
    local eggLayer = Instance.new("Frame")
    eggLayer.Name = "MATRIXHUB_LESLY_EASTER_EGG"
    eggLayer.BackgroundColor3 = Color3.fromRGB(2, 8, 6)
    eggLayer.BackgroundTransparency = 1
    eggLayer.BorderSizePixel = 0
    eggLayer.Size = UDim2.fromScale(1, 1)
    eggLayer.Position = UDim2.fromScale(0, 0)
    eggLayer.Visible = false
    eggLayer.Active = true
    eggLayer.ZIndex = 50
    eggLayer.Parent = mainWindow

    local eggTapButton = Instance.new("TextButton")
    eggTapButton.Name = "MatrixHubLeslyTrigger"
    eggTapButton.BackgroundTransparency = 1
    eggTapButton.BorderSizePixel = 0
    eggTapButton.Text = ""
    eggTapButton.AutoButtonColor = false
    eggTapButton.Position = UDim2.fromOffset(0, 0)
    eggTapButton.Size = UDim2.new(0, 205, 0, 44)
    eggTapButton.ZIndex = 20
    eggTapButton.Parent = mainWindow

    local eggTapCount = 0
    local eggLastTap = 0
    local eggRunning = false
    local eggGeneration = 0

    local function playLeslyHeart()
        if eggRunning or not mainWindow.Parent then return end
        eggRunning = true
        eggGeneration += 1
        local generation = eggGeneration
        eggLayer:ClearAllChildren()
        eggLayer.BackgroundTransparency = 0.22
        eggLayer.Visible = true

        local dim = Instance.new("Frame")
        dim.Name = "SoftDim"
        dim.Size = UDim2.fromScale(1, 1)
        dim.BackgroundColor3 = Color3.fromRGB(0, 8, 5)
        dim.BackgroundTransparency = 0.28
        dim.BorderSizePixel = 0
        dim.ZIndex = 50
        dim.Parent = eggLayer

        local heartPoints = {}
        local particleCount = 48
        for i = 1, particleCount do
            local t = (i / particleCount) * math.pi * 2
            local x = 16 * math.sin(t)^3
            local y = 13 * math.cos(t) - 5 * math.cos(2*t) - 2 * math.cos(3*t) - math.cos(4*t)
            heartPoints[i] = Vector2.new(0.5 + x / 38, 0.48 - y / 38)
        end

        for i, point in ipairs(heartPoints) do
            local particle = Instance.new("TextLabel")
            particle.Name = "HeartParticle_" .. i
            particle.BackgroundTransparency = 1
            particle.AnchorPoint = Vector2.new(0.5, 0.5)
            particle.Size = UDim2.fromOffset(18, 18)
            particle.Position = UDim2.new(
                rng:NextNumber(0.18, 0.82), 0,
                rng:NextNumber(0.18, 0.78), 0
            )
            particle.Font = Enum.Font.GothamBold
            particle.Text = "♥"
            particle.TextSize = rng:NextInteger(13, 20)
            particle.TextColor3 = Color3.fromRGB(255, rng:NextInteger(70, 135), rng:NextInteger(115, 175))
            particle.TextTransparency = 0.12
            particle.ZIndex = 52
            particle.Parent = eggLayer

            local target = UDim2.new(point.X, 0, point.Y, 0)
            TweenService:Create(
                particle,
                TweenInfo.new(0.82 + (i % 5) * 0.035, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, i * 0.018),
                {Position = target, TextTransparency = 0}
            ):Play()
        end

        task.delay(2.05, function()
            if generation ~= eggGeneration or not eggLayer.Parent then return end
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Name = "LeslyReveal"
            nameLabel.BackgroundTransparency = 1
            nameLabel.AnchorPoint = Vector2.new(0.5, 0.5)
            nameLabel.Position = UDim2.fromScale(0.5, 0.49)
            nameLabel.Size = UDim2.new(0.7, 0, 0, 54)
            nameLabel.Font = Enum.Font.GothamBlack
            nameLabel.Text = "Lesly"
            nameLabel.TextColor3 = Color3.fromRGB(255, 235, 242)
            nameLabel.TextSize = 34
            nameLabel.TextTransparency = 1
            nameLabel.TextStrokeColor3 = Color3.fromRGB(190, 35, 95)
            nameLabel.TextStrokeTransparency = 0.35
            nameLabel.ZIndex = 54
            nameLabel.Parent = eggLayer
            TweenService:Create(nameLabel, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play()
        end)

        task.delay(6.2, function()
            if generation ~= eggGeneration or not eggLayer.Parent then return end
            for _, item in ipairs(eggLayer:GetChildren()) do
                if item:IsA("GuiObject") then
                    TweenService:Create(item, TweenInfo.new(0.45), {BackgroundTransparency = 1}):Play()
                    if item:IsA("TextLabel") then
                        TweenService:Create(item, TweenInfo.new(0.45), {TextTransparency = 1}):Play()
                    end
                    for _, child in ipairs(item:GetChildren()) do
                        if child:IsA("TextLabel") then
                            TweenService:Create(child, TweenInfo.new(0.45), {TextTransparency = 1}):Play()
                        end
                    end
                end
            end
            task.delay(0.5, function()
                if generation == eggGeneration and eggLayer.Parent then
                    eggLayer.Visible = false
                    eggLayer:ClearAllChildren()
                    eggRunning = false
                end
            end)
        end)
    end

    eggTapButton.Activated:Connect(function()
        local now = os.clock()
        if now - eggLastTap > 2.2 then eggTapCount = 0 end
        eggLastTap = now
        eggTapCount += 1
        if eggTapCount >= 3 then
            eggTapCount = 0
            playLeslyHeart()
        end
    end)

    local ghostMessageActive = false
    local ghostMessageY = -0.12
    local ghostMessageSpeed = 0.2
    local nextGhostMessageAt = os.clock() + rng:NextNumber(5, 9)
    local updateInterval = 1 / 15
    local accumulator = 0
    local rainConnection
    rainConnection = RunService.Heartbeat:Connect(function(dt)
        if not mainWindow.Parent or not rainFrame.Parent then
            if rainConnection then rainConnection:Disconnect() end
            return
        end

        local expanded = mainWindow.Visible
            and mainWindow.AbsoluteSize.X >= 300
            and mainWindow.AbsoluteSize.Y >= 250
        rainFrame.Visible = false -- Evita que los caracteres decorativos se monten sobre los textos de las pestañas.
        if not expanded then
            accumulator = 0
            return
        end

        accumulator += dt
        if accumulator < updateInterval then return end
        local step = math.min(accumulator, 0.12)
        accumulator = 0

        for _, column in ipairs(columns) do
            column.Y += step * column.Speed
            if column.Y >= 1.08 then
                column.Y = -0.30
                column.Label.Text = randomStream(10)
            end
            column.Label.Position = UDim2.new(column.X, 0, column.Y, 0)
        end

        for _, word in ipairs(wordColumns) do
            word.Y += step * word.Speed
            if word.Y >= 1.08 then
                word.Y = -0.12
                word.Label.Text = identityWords[rng:NextInteger(1, #identityWords)]
            end
            word.Label.Position = UDim2.new(word.X, 0, word.Y, 0)
        end

        -- Se intenta mostrar un mensaje cada 5-9 segundos. La probabilidad
        -- individual de cada frase va del 30% al 5%, según su misterio.
        local now = os.clock()
        if not ghostMessageActive and now >= nextGhostMessageAt then
            nextGhostMessageAt = now + rng:NextNumber(5, 9)
            local entry = trappedMessages[rng:NextInteger(1, #trappedMessages)]
            if rng:NextInteger(1, 100) <= entry.Chance then
                ghostMessage.Text = entry.Text
                ghostMessageY = -0.10
                ghostMessageSpeed = rng:NextNumber(0.16, 0.23)
                ghostMessage.Position = UDim2.new(0.5, 0, ghostMessageY, 0)
                ghostMessage.TextTransparency = 0.04
                ghostMessage.Visible = true
                ghostMessageActive = true
            end
        end

        if ghostMessageActive then
            ghostMessageY += step * ghostMessageSpeed
            ghostMessage.Position = UDim2.new(0.5, 0, ghostMessageY, 0)
            if ghostMessageY > 0.72 then
                ghostMessage.TextTransparency = math.clamp(0.04 + (ghostMessageY - 0.72) * 2.6, 0.04, 1)
            end
            if ghostMessageY > 1.08 then
                ghostMessage.Visible = false
                ghostMessageActive = false
            end
        end
    end)
end

-- MATRIX THEME // LOGO DE FONDO.
-- Sube la imagen adjunta a Roblox como Decal y pega su ID en MATRIX_LOGO_IMAGE.
local MATRIX_LOGO_IMAGE = "" -- Ejemplo: rbxassetid://1234567890
do
    local mainWindow = MATRIXHUB.UIElements.Main
    local logo = Instance.new("ImageLabel")
    logo.Name = "MATRIXHUB_MATRIX_LOGO"
    logo.BackgroundTransparency = 1
    logo.AnchorPoint = Vector2.new(0.5, 0.5)
    logo.Position = UDim2.fromScale(0.5, 0.53)
    logo.Size = UDim2.fromScale(0.48, 0.72)
    logo.ScaleType = Enum.ScaleType.Fit
    logo.Image = MATRIX_LOGO_IMAGE
    logo.ImageColor3 = Color3.fromRGB(150, 105, 255)
    logo.ImageTransparency = 0.78
    logo.Visible = MATRIX_LOGO_IMAGE ~= "" and MATRIXHUB_CONFIG.Theme == "Matrix"
    logo.Active = false
    logo.Selectable = false
    logo.ZIndex = 0
    logo.Parent = mainWindow

    local function updateMatrixLogo(themeName)
        local shouldShow = themeName == "Matrix" and MATRIX_LOGO_IMAGE ~= ""
        if shouldShow then
            logo.Visible = true
            logo.ImageTransparency = 1
            TweenService:Create(logo, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                ImageTransparency = 0.78
            }):Play()
        else
            logo.Visible = false
        end
    end

    updateMatrixLogo(MATRIXHUB_CONFIG.Theme)
    MATRIXHUB_MATRIX_LOGO_UPDATE = updateMatrixLogo
end

UserInputService = game:GetService("UserInputService")
local MATRIXHUB_KEY_ACTIONS = {}
local MATRIXHUB_KEYBIND_PARAGRAPH = nil
local MATRIXHUB_KEYBIND_PENDING = nil
local MATRIXHUB_KEY_ACTION_TITLES = {
    Menu = "ABRIR / CERRAR MENÚ",
    Fly = "ACTIVAR / DESACTIVAR FLY",
    Fantasma = "BOTÓN FANTASMA",
    Silent = "BOTÓN SILENT",
    AutoShoot = "BOTÓN AUTO SHOOT"
}
local function MATRIXHUB_GetKeybindSummary()
    local keys = MATRIXHUB_CONFIG.Keybinds
    return table.concat({
        "MENÚ: " .. keys.Menu,
        "FLY: " .. keys.Fly,
        "FANTASMA: " .. keys.Fantasma,
        "SILENT: " .. keys.Silent,
        "AUTO SHOOT: " .. keys.AutoShoot,
        "",
        MATRIXHUB_KEYBIND_PENDING and ("ESPERANDO TECLA PARA: " .. (MATRIXHUB_KEY_ACTION_TITLES[MATRIXHUB_KEYBIND_PENDING] or MATRIXHUB_KEYBIND_PENDING)) or "Pulsa un botón de asignación y después la tecla deseada. ESC cancela."
    }, "\n")
end
local function MATRIXHUB_RefreshKeybindSummary()
    if MATRIXHUB_KEYBIND_PARAGRAPH then
        pcall(function() MATRIXHUB_KEYBIND_PARAGRAPH:SetDesc(MATRIXHUB_GetKeybindSummary()) end)
    end
end
local function MATRIXHUB_BeginKeybindCapture(actionName)
    MATRIXHUB_KEYBIND_PENDING = actionName
    MATRIXHUB_RefreshKeybindSummary()
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if MATRIXHUB_KEYBIND_PENDING then
        if input.KeyCode == Enum.KeyCode.Escape then
            MATRIXHUB_KEYBIND_PENDING = nil
            MATRIXHUB_RefreshKeybindSummary()
            return
        end
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            local requestedKey = input.KeyCode.Name
            local conflict
            for otherAction, assignedKey in pairs(MATRIXHUB_CONFIG.Keybinds) do
                if otherAction ~= MATRIXHUB_KEYBIND_PENDING and assignedKey == requestedKey then
                    conflict = otherAction
                    break
                end
            end
            if conflict then
                MATRIXHUB_KEYBIND_PENDING = nil
                if MATRIXHUB_KEYBIND_PARAGRAPH then
                    pcall(function()
                        MATRIXHUB_KEYBIND_PARAGRAPH:SetDesc("TECLA " .. requestedKey .. " YA ASIGNADA A " .. MATRIXHUB_KEY_ACTION_TITLES[conflict] .. ".\n\n" .. MATRIXHUB_GetKeybindSummary())
                    end)
                end
                return
            end
            MATRIXHUB_CONFIG.Keybinds[MATRIXHUB_KEYBIND_PENDING] = requestedKey
            MATRIXHUB_KEYBIND_PENDING = nil
            SaveMatrixHubConfig()
            MATRIXHUB_RefreshKeybindSummary()
        end
        return
    end
    if gameProcessed or UserInputService:GetFocusedTextBox() then return end
    local pressedName = input.KeyCode.Name
    for actionName, keyName in pairs(MATRIXHUB_CONFIG.Keybinds) do
        if pressedName == keyName then
            local callback = MATRIXHUB_KEY_ACTIONS[actionName]
            if callback then pcall(callback) end
            break
        end
    end
end)
MATRIXHUB_KEY_ACTIONS.Menu = function()
    MATRIXHUB:Toggle()
end

-- PESTANAS PRINCIPALES: HOME se crea primero para abrir como pantalla inicial.
local Home = MATRIXHUB:Tab({ Title = "CENTRAL", Icon = "house" })
local Cheats = MATRIXHUB:Tab({ Title = "CHEATS", Icon = "crosshair" })
local Visuales = MATRIXHUB:Tab({ Title = "VISIÓN", Icon = "eye" })
local Botones = MATRIXHUB:Tab({ Title = "ATAJOS", Icon = "app-window" })
local Movimiento = MATRIXHUB:Tab({ Title = "MOVIMIENTO", Icon = "person-standing" })
local Animaciones = MATRIXHUB:Tab({ Title = "AVATAR", Icon = "footprints" })
local AutoFarm = MATRIXHUB:Tab({ Title = "AUTOFARMEAR", Icon = "coins" })
local AutoKills = MATRIXHUB:Tab({ Title = "AUTO KILL", Icon = "skull" })
local Settings = MATRIXHUB:Tab({ Title = "CONFIGURACIÓN", Icon = "settings" })
local Otros = MATRIXHUB:Tab({ Title = "HERRAMIENTAS", Icon = "wrench" })
local Sonidos = MATRIXHUB:Tab({ Title = "SONIDOS", Icon = "volume-2" })
local Creditos = MATRIXHUB:Tab({ Title = "LEGADO", Icon = "gem" })
 
-- MATRIXHUB // CREDITOS
Creditos:Section({ Title = "CRÉDITOS", Icon = "crown", Opened = true })

Creditos:Paragraph({
    Title = "SANOX // CREADOR PRINCIPAL",
    Desc = '<font color="#7DFFAF">[CREADOR PRINCIPAL]</font>\nCreador y desarrollador principal de Matrix Hub. Responsable de la dirección del proyecto, sus modificaciones y su evolución.',
    ImageSize = 90
})

Creditos:Paragraph({
    Title = "NEXVYR // COLABORADOR",
    Desc = '<font color="#7DFFAF">[AGRADECIMIENTO ESPECIAL]</font>\nGracias a NEXVYR por su apoyo, colaboración y aportaciones durante el desarrollo de este panel. Su ayuda fue importante para que Matrix Hub pudiera salir adelante, crecer y llegar a su versión actual.\n\nEste proyecto también lleva parte del esfuerzo de quienes estuvieron presentes y aportaron para hacerlo posible.',
})

Creditos:Section({ Title = "PERSONAS QUE DEJARON HUELLA EN EL CAMINO", Icon = "heart-handshake", Opened = true })
Creditos:Paragraph({
    Title = "NOTS1MPLE7",
    Desc = "Reconocimiento por aportar la idea que ayudó a dar forma al proyecto."
})
Creditos:Paragraph({ Title = "juliocliped", Desc = "Agradecimiento por su apoyo durante el desarrollo de Matrix Hub." })
Creditos:Paragraph({ Title = "pendejo478", Desc = "Agradecimiento por su apoyo durante el desarrollo de Matrix Hub." })

-- AUTOMATION // AUTO FARM HALLOWEEN
-- Worker único: evita crear varios loops si el usuario apaga/enciende la opción.
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local farmRemote
    local lastRemoteCall = 0

    env.RoxHubAutoEventFarm = false

    AutoFarm:Section({ Title = "EVENTO", Icon = "gift", Opened = true })
    AutoFarm:Toggle({
        Title = "AUTO FARM NAVIDAD",
        Icon = "coins",
        Value = false,
        Callback = function(enabled)
            env.RoxHubAutoEventFarm = enabled == true
        end
    })

    task.spawn(function()
        while task.wait(0.2) do
            if env.RoxHubAutoEventFarm then
                local ok, err = pcall(function()
                    if not farmRemote or not farmRemote.Parent then
                        local packages = ReplicatedStorage:FindFirstChild("Packages")
                        local networking = packages and packages:FindFirstChild("Networking")
                        farmRemote = networking and networking:FindFirstChild("RE/Events/CollectEventSpawnable")
                    end

                    if farmRemote and os.clock() - lastRemoteCall >= 0.35 then
                        farmRemote:FireServer()
                        lastRemoteCall = os.clock()
                    end

                    local character = LocalPlayer.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local spawnables = workspace:FindFirstChild("SpawnablesClient")
                    if root and spawnables and type(firetouchinterest) == "function" then
                        for _, object in ipairs(spawnables:GetChildren()) do
                            if not env.RoxHubAutoEventFarm then break end
                            local touchPart = object:FindFirstChild("Touch")
                            if touchPart and touchPart:IsA("BasePart") then
                                pcall(function()
                                    firetouchinterest(root, touchPart, 0)
                                    firetouchinterest(root, touchPart, 1)
                                end)
                                task.wait(0.025)
                            end
                        end
                    end
                end)

                if not ok then
                    -- Si el evento no existe en esta experiencia, se vuelve a buscar
                    -- en el siguiente ciclo sin detener Matrix Hub.
                    farmRemote = nil
                end
            end
        end
    end)
end

-- Se eliminó TRANSMIT FEEDBACK por solicitud del usuario.

Settings:Section({ Title = "CONFIGURACIÓN", Icon = "settings", Opened = true })
Settings:Section({ Title = "APARIENCIA", Icon = "palette", Opened = true })
Settings:Dropdown({
    Title = "TEMA DE COLOR",
    Values = { "Matrix", "Ocean", "Violet", "Emerald" },
    Value = MATRIXHUB_CONFIG.Theme or "Matrix",
    Callback = function(themeName)
        if MATRIXHUB:SetTheme(themeName) then
            MATRIXHUB_CONFIG.Theme = themeName
            if type(_G.MatrixFlyApplyTheme) == "function" then
                pcall(_G.MatrixFlyApplyTheme, themeName)
            end
            local rainColors = {
                Matrix = Color3.fromRGB(0, 220, 112),
                Ocean = Color3.fromRGB(45, 155, 255),
                Violet = Color3.fromRGB(168, 95, 255),
                Emerald = Color3.fromRGB(0, 205, 180),
            }
            local rainColor = rainColors[themeName]
            local mainWindow = MATRIXHUB.UIElements and MATRIXHUB.UIElements.Main
            if rainColor and mainWindow then
                for _, item in ipairs(mainWindow:GetDescendants()) do
                    if item:IsA("TextLabel") and (item.Name:find("MatrixRainColumn_") or item.Name:find("MatrixIdentity_")) then
                        item.TextColor3 = rainColor
                    end
                end
            end
            SaveMatrixHubConfig()
        end
    end
})

Settings:Section({ Title = "FONDO", Icon = "layers", Opened = true })

do
    local RunService = game:GetService("RunService")
    local rng = Random.new()
    local mainWindow = MATRIXHUB.UIElements and MATRIXHUB.UIElements.Main
    local rainGui
    local renderConnection
    local resizeConnection
    local columns = {}
    local rowCount = 0
    local pendingResize
    local config = {
        Cell = 20,
        MinSpeed = 8,
        MaxSpeed = 26,
        MinTrail = 8,
        MaxTrail = 24,
        ChangeRate = 8,
        Color = Color3.fromRGB(0, 255, 90),
        HeadColor = Color3.fromRGB(215, 255, 225),
        Background = Color3.fromRGB(0, 6, 2)
    }

    local function digit()
        return rng:NextInteger(0, 1) == 1 and "1" or "0"
    end

    local function clearColumns()
        for _, column in ipairs(columns) do
            for _, label in ipairs(column.labels) do
                label:Destroy()
            end
        end
        table.clear(columns)
    end

    local function resetColumn(column, initial)
        column.speed = rng:NextNumber(config.MinSpeed, config.MaxSpeed)
        column.head = initial and rng:NextInteger(-rowCount, rowCount) or rng:NextInteger(-rowCount, 0)
        column.row = nil
    end

    local function createColumn(x)
        local length = rng:NextInteger(config.MinTrail, config.MaxTrail)
        local column = { labels = {} }

        for i = 1, length do
            local label = Instance.new("TextLabel")
            label.Name = "BinaryRainDigit"
            label.Size = UDim2.fromOffset(config.Cell, config.Cell)
            label.Position = UDim2.fromOffset(x, -config.Cell)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Code
            label.TextSize = config.Cell
            label.Text = digit()
            label.TextColor3 = i == 1 and config.HeadColor or config.Color
            label.TextTransparency = ((i - 1) / length) ^ 1.4
            label.TextWrapped = false
            label.TextScaled = false
            label.TextXAlignment = Enum.TextXAlignment.Center
            label.TextYAlignment = Enum.TextYAlignment.Center
            label.RichText = false
            label.Visible = false
            label.ZIndex = 1
            if i == 1 then
                label.TextStrokeColor3 = config.Color
                label.TextStrokeTransparency = 0.5
            end
            label.Parent = rainGui
            column.labels[i] = label
        end

        resetColumn(column, true)
        return column
    end

    local function rebuild()
        if not rainGui or not rainGui.Parent then return end
        clearColumns()
        local size = rainGui.AbsoluteSize
        rowCount = math.ceil(size.Y / config.Cell)
        for i = 0, math.ceil(size.X / config.Cell) - 1 do
            columns[#columns + 1] = createColumn(i * config.Cell)
        end
    end

    local function update(dt)
        for _, column in ipairs(columns) do
            column.head += column.speed * dt
            local row = math.floor(column.head)

            if row ~= column.row then
                local advance = column.row and (row - column.row) or 0
                for i = #column.labels, 1, -1 do
                    local label = column.labels[i]
                    local source = column.labels[i - advance]
                    if advance > 0 then
                        label.Text = source and source.Text or digit()
                    end
                    local y = row - i + 1
                    label.Visible = y >= 0 and y < rowCount
                    label.Position = UDim2.fromOffset(label.Position.X.Offset, y * config.Cell)
                end
                column.row = row
            end

            if rng:NextNumber() < config.ChangeRate * dt then
                column.labels[rng:NextInteger(1, #column.labels)].Text = digit()
            end

            if column.head - #column.labels > rowCount then
                resetColumn(column, false)
            end
        end
    end

    local function stopRain()
        if renderConnection then
            renderConnection:Disconnect()
            renderConnection = nil
        end
        if resizeConnection then
            resizeConnection:Disconnect()
            resizeConnection = nil
        end
        if pendingResize then
            task.cancel(pendingResize)
            pendingResize = nil
        end
        clearColumns()
        if rainGui then
            rainGui:Destroy()
            rainGui = nil
        end
        local oldLayer = mainWindow and mainWindow:FindFirstChild("MATRIXHUB_DIGITAL_LAYER")
        if oldLayer then oldLayer.Visible = true end
    end

    local function startRain()
        if not mainWindow or not mainWindow.Parent or rainGui then return end
        local oldLayer = mainWindow:FindFirstChild("MATRIXHUB_DIGITAL_LAYER")
        if oldLayer then oldLayer.Visible = false end

        rainGui = Instance.new("Frame")
        rainGui.Name = "MATRIXHUB_BINARY_RAIN"
        rainGui.Size = UDim2.fromScale(1, 1)
        rainGui.Position = UDim2.fromScale(0, 0)
        rainGui.BackgroundColor3 = config.Background
        rainGui.BackgroundTransparency = 1
        rainGui.BorderSizePixel = 0
        rainGui.ClipsDescendants = true
        rainGui.Active = false
        rainGui.Selectable = false
        rainGui.ZIndex = 1
        rainGui.Parent = mainWindow

        while rainGui and rainGui.AbsoluteSize.X == 0 do
            task.wait()
        end
        if not rainGui then return end

        rebuild()
        renderConnection = RunService.RenderStepped:Connect(update)
        resizeConnection = rainGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if pendingResize then task.cancel(pendingResize) end
            pendingResize = task.delay(0.3, function()
                pendingResize = nil
                rebuild()
            end)
        end)
    end

    Settings:Toggle({
        Title = "LLUVIA BINARIA",
        Desc = "Fondo animado con columnas de 0 y 1",
        Icon = "binary",
        Value = MATRIXHUB_CONFIG.BinaryRain == true,
        Callback = function(enabled)
            MATRIXHUB_CONFIG.BinaryRain = enabled == true
            if enabled then
                startRain()
            else
                stopRain()
            end
            SaveMatrixHubConfig()
        end
    })

    if MATRIXHUB_CONFIG.BinaryRain == true then
        task.defer(startRain)
    end

    if MATRIXHUB and MATRIXHUB.OnDestroy then
        MATRIXHUB:OnDestroy(stopRain)
    end
end

Settings:Section({ Title = "PERFORMANCE", Icon = "zap" })

-- Rendimiento: FPS BOOST y ANTI LAG con estados independientes.
-- Se guardan los valores originales para no activar efectos que ya estaban apagados.
local Lighting = game:GetService("Lighting")
local originalGlobalShadows = nil
local graphicsCache = {}
local fpsBoostEnabled = MATRIXHUB_CONFIG.FPSBoost == true
local antiLagEnabled = MATRIXHUB_CONFIG.AntiLag == true
local refreshVersion = 0

local function isEffectObject(obj)
    return obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles")
        or obj:IsA("Explosion")
end

local function remember(obj, property)
    local saved = graphicsCache[obj]
    if not saved then
        saved = {}
        graphicsCache[obj] = saved
    end
    if saved[property] == nil then
        local ok, value = pcall(function()
            return obj[property]
        end)
        if ok then
            saved[property] = value
        end
    end
    return saved
end

local function applyGraphicsToObject(obj)
    if not obj or not obj.Parent then return end

    if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
        local saved = remember(obj, "Material")
        remember(obj, "CastShadow")

        pcall(function()
            if fpsBoostEnabled then
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
            else
                obj.Material = saved.Material
                obj.CastShadow = saved.CastShadow
            end
        end)

    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        local saved = remember(obj, "Transparency")
        pcall(function()
            obj.Transparency = fpsBoostEnabled and 1 or saved.Transparency
        end)

    elseif isEffectObject(obj) then
        local saved = remember(obj, "Enabled")
        pcall(function()
            if fpsBoostEnabled or antiLagEnabled then
                obj.Enabled = false
            else
                obj.Enabled = saved.Enabled
            end
        end)
    end
end

local function restoreGraphicsObject(obj, saved)
    if not obj or not obj.Parent or not saved then return end
    for property, value in pairs(saved) do
        pcall(function()
            obj[property] = value
        end)
    end
end

local function refreshGraphics()
    refreshVersion += 1
    local myVersion = refreshVersion

    task.spawn(function()
        if fpsBoostEnabled then
            if originalGlobalShadows == nil then
                originalGlobalShadows = Lighting.GlobalShadows
            end
            pcall(function() Lighting.GlobalShadows = false end)
        elseif originalGlobalShadows ~= nil then
            pcall(function() Lighting.GlobalShadows = originalGlobalShadows end)
        end

        if not fpsBoostEnabled and not antiLagEnabled then
            local processed = 0
            for obj, saved in pairs(graphicsCache) do
                if myVersion ~= refreshVersion then return end
                restoreGraphicsObject(obj, saved)
                processed += 1
                if processed % 100 == 0 then task.wait() end
            end

            if myVersion ~= refreshVersion then return end
            table.clear(graphicsCache)
            if originalGlobalShadows ~= nil then
                pcall(function() Lighting.GlobalShadows = originalGlobalShadows end)
                originalGlobalShadows = nil
            end
            return
        end

        local descendants = workspace:GetDescendants()
        for index, obj in ipairs(descendants) do
            if myVersion ~= refreshVersion then return end
            applyGraphicsToObject(obj)
            if index % 100 == 0 then task.wait() end
        end
    end)
end

-- Los objetos que aparezcan después también reciben el estado activo.
workspace.DescendantAdded:Connect(function(obj)
    if fpsBoostEnabled or antiLagEnabled then
        applyGraphicsToObject(obj)
    end
end)

if fpsBoostEnabled or antiLagEnabled then
    refreshGraphics()
end

Settings:Toggle({
    Title = "FPS BOOST",
    Icon = "flame",
    Value = fpsBoostEnabled,
    Callback = function(enabled)
        fpsBoostEnabled = enabled
        MATRIXHUB_CONFIG.FPSBoost = enabled
        SaveMatrixHubConfig()
        refreshGraphics()
    end
})

Settings:Toggle({
    Title = "ANTI LAG",
    Icon = "wind",
    Value = antiLagEnabled,
    Callback = function(enabled)
        antiLagEnabled = enabled
        MATRIXHUB_CONFIG.AntiLag = enabled
        SaveMatrixHubConfig()
        refreshGraphics()
    end
})

local antiAfkConn = nil
Settings:Toggle({
    Title = "ANTI AFK",
    Icon = "clock",
    Value = false,
    Callback = function(v)
        if v then
            if getconnections then
                for _,c in pairs(getconnections(game.Players.LocalPlayer.Idled)) do
                    c:Disable()
                end
            end
            antiAfkConn = game.Players.LocalPlayer.Idled:Connect(function()
                local VirtualUser = game:GetService("VirtualUser")
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(math.random(1,100), math.random(1,100)))
            end)
        else
            if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
            if getconnections then
                for _,c in pairs(getconnections(game.Players.LocalPlayer.Idled)) do
                    c:Enable()
                end
            end
        end
    end
})

-- Variables compartidas declaradas antes de los controles prioritarios.
local fovVisiblePreference = false
local fovRadius = 120
local autoShootEnabled = false
local autoShootAgresivoEnabled = false
local autoShootTargetPart = "Cabeza"
local altoFireEnabled = false
local autoSacarArmaEnabled = false
local silentAimManualEnabled = false
local silentAimFovEnabled = false
local silentAimTargetPart = "Cabeza"
local refreshQuickButtons
local resetQuickButtonPositions
local setSilentAimQuick
local setAutoShootQuick

-- PRIORIDAD: estas opciones aparecen primero dentro de CHEATS.
Cheats:Section({ Title = "PRIORIDAD // SILENT AIM", Icon = "radar", Opened = true })
Cheats:Toggle({ Title = "SILENT AIM", Value = false, Callback = function(v) if setSilentAimQuick then setSilentAimQuick(v) end end })
Cheats:Dropdown({ Title = "SILENT TARGET", Values = {"Cabeza","Torso","Cuerpo Completo"}, Value = "Cabeza", Callback = function(v) silentAimTargetPart = v end })
Cheats:Toggle({ Title = "SILENT AIM [FOV]", Value = false, Callback = function(v)
    silentAimFovEnabled = v
    if not v and not silentAimManualEnabled and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().MatrixHubTargetPart = nil end
    if refreshQuickButtons then refreshQuickButtons() end
end })
Cheats:Toggle({ Title = "MOSTRAR FOV", Value = false, Callback = function(v) fovVisiblePreference = v end })
Cheats:Slider({ Title = "TAMAÑO DEL FOV", Value = { Min = 10, Max = 800, Default = 120 }, Callback = function(v) fovRadius = v end })

Cheats:Section({ Title = "PRIORIDAD // AUTO SHOOT", Icon = "target", Opened = true })
Cheats:Toggle({ Title = "AUTO SHOOT [NORMAL]", Value = false, Callback = function(v) if setAutoShootQuick then setAutoShootQuick(v) end end })
Cheats:Toggle({ Title = "AUTO SHOOT [AGRESIVO]", Value = false, Callback = function(v)
    autoShootAgresivoEnabled = v
    if not v and not autoShootEnabled then getgenv().MatrixHubTargetPart = nil end
    if refreshQuickButtons then refreshQuickButtons() end
end })
Cheats:Toggle({ Title = "ALTO FIRE [AGRESIVO]", Value = false, Callback = function(v)
    altoFireEnabled = v
    autoShootEnabled = v
    if refreshQuickButtons then refreshQuickButtons() end
end })
Cheats:Dropdown({ Title = "TARGET PARTE", Values = {"Cabeza","Torso","Cuerpo Completo"}, Value = "Cabeza", Callback = function(v) autoShootTargetPart = v end })
Cheats:Toggle({ Title = "AUTO SACAR ARMA", Value = false, Callback = function(v) autoSacarArmaEnabled = v end })

Cheats:Section({ Title = "MOVIMIENTO ESPECIAL", Icon = "activity", Opened = true })
local stretchConn = nil
Cheats:Toggle({
    Title = "STRETCHED",
    Icon = "maximize",
    Value = false,
    Callback = function(Value)
        local cam = workspace.CurrentCamera
        if Value then
            stretchConn = game:GetService("RunService").RenderStepped:Connect(function()
                if cam then
                    cam.CFrame = cam.CFrame * CFrame.new(0,0,0, 1.35,0,0, 0,1,0, 0,0,1)
                end
            end)
        else
            if stretchConn then
                stretchConn:Disconnect()
                stretchConn = nil
            end
        end
    end
})
local telaFFConn = nil
local telaFFOn = false
local telaForce = 1.4

Cheats:Toggle({
    Title = "MOVIMIENTO TELA",
    Icon = "activity",
    Value = false,
    Callback = function(Value)
        telaFFOn = Value
        local LP = game.Players.LocalPlayer
        local RS = game:GetService("RunService")
        local TS = 0
        if Value then
            telaFFConn = RS.RenderStepped:Connect(function(dt)
                if not telaFFOn then return end
                local char = LP.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum then return end
                if hum.MoveDirection.Magnitude > 0 then
                    TS += dt * 38
                    local side = math.sin(TS) * telaForce
                    hrp.CFrame = hrp.CFrame * CFrame.new(side * 0.85, 0, 0)
                    hrp.CFrame = hrp.CFrame + (hum.MoveDirection * 0.28)
                end
            end)
        else
            if telaFFConn then telaFFConn:Disconnect() telaFFConn = nil end
        end
    end
})

Cheats:Slider({
    Title = "FUERZA ZIGZAG",
    Icon = "move",
    Value = { Min = 0.2, Max = 3, Default = 1.4 },
    Callback = function(v) telaForce = v end

})

local telaLejosConn = nil
local telaLejosOn = false
local lejosForce = 2.2

Cheats:Toggle({
    Title = "GOD MODE",
    Icon = "zap",
    Value = false,
    Callback = function(Value)
        telaLejosOn = Value
        local LP = game.Players.LocalPlayer
        local RS = game:GetService("RunService")
        local TS = 0
        if Value then
            telaLejosConn = RS.RenderStepped:Connect(function(dt)
                if not telaLejosOn then return end
                local char = LP.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum then return end
                if hum.MoveDirection.Magnitude > 0 then
                    TS += dt * 55
                    local side = math.sin(TS) * lejosForce
                    local up = math.cos(TS * 1.2) * (lejosForce * 0.6)
                    local front = math.sin(TS * 0.7) * (lejosForce * 0.5)
                    hrp.CFrame = hrp.CFrame * CFrame.new(side * 1.2, up * 0.7, front * 0.5)
                    hrp.CFrame = hrp.CFrame + (hum.MoveDirection * 0.32)
                end
            end)
        else
            if telaLejosConn then telaLejosConn:Disconnect() telaLejosConn = nil end
        end
    end
})

Cheats:Slider({
    Title = "GOD MODE DISTANCIA",
    Icon = "move",
    Value = { Min = 0.5, Max = 4, Default = 2.2 },
    Callback = function(v) lejosForce = v end

})

local spinConn = nil
local spinOn = false
local spinSpeed = 30

Cheats:Toggle({
    Title = "SPIN",
    Icon = "refresh-cw",
    Value = false,
    Callback = function(Value)
        spinOn = Value
        local LP = game.Players.LocalPlayer
        local RS = game:GetService("RunService")
        if Value then
            spinConn = RS.RenderStepped:Connect(function(dt)
                if not spinOn then return end
                local char = LP.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0)
            end)
        else
            if spinConn then spinConn:Disconnect() spinConn = nil end
        end
    end
})

Cheats:Slider({
    Title = "VELOCIDAD SPIN",
    Icon = "zap",
    Value = { Min = 5, Max = 100, Default = 30 },
    Callback = function(v) spinSpeed = v end

})

do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local Workspace = game:GetService("Workspace")
    local Teams = game:GetService("Teams")
    local LocalPlayer = Players.LocalPlayer
    local ringModel = nil
    local segmentParts = {}
    local highlightMap = {}
    local updateConn = nil
    local playerLastTeleported = {}
    local _lastTeleportTime = 0
    local teleportCooldown = 0.001
    local ultraRadius = 20
    local ultraActive = false

    local function isLobby()
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return true end
        if LocalPlayer.Team and LocalPlayer.Team.Name:lower():find("lobby") then return true end
        return false
    end
    local function isTeammate(pl)
        if Teams and LocalPlayer.Team and pl.Team then
            if pl.Team == LocalPlayer.Team then return true end
        end
        return false
    end
    local function proAfterImage()
        local char = LocalPlayer.Character
        if not char then return end
        for i=1,3 do
            task.spawn(function()
                local clone = char:Clone()
                clone.Parent = Workspace
                for _,v in pairs(clone:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Anchored = true
                        v.CanCollide = false
                        if v.Name == "HumanoidRootPart" then v.Transparency = 1 end
                        v.Material = Enum.Material.Neon
                        v.Color = i==1 and Color3.fromRGB(0,255,110) or Color3.fromRGB(255,255,255)
                        TweenService:Create(v, TweenInfo.new(0.6), {Transparency = 1}):Play()
                    end
                end
                game.Debris:AddItem(clone, 0.7)
            end)
            task.wait(0.06)
        end
    end
    local function isPositionClear(fromPos, toPos, ignoreList)
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = ignoreList or {}
        params.FilterType = Enum.RaycastFilterType.Blacklist
        if Workspace:Raycast(fromPos, (toPos-fromPos).Unit * (toPos-fromPos).Magnitude, params) then return false end
        local down = Workspace:Raycast(toPos + Vector3.new(0,5,0), Vector3.new(0,-50,0), params)
        if not down or not down.Instance.CanCollide then return false end
        return true
    end
    local function findSafeTeleport(myPos, intrPos, baseOffset, ignoreList)
        local dir = Vector3.new(myPos.X-intrPos.X,0,myPos.Z-intrPos.Z)
        if dir.Magnitude < 0.001 then dir = Vector3.new(1,0,0) else dir = dir.Unit end
        local left = Vector3.new(-dir.Z,0,dir.X)
        local right = Vector3.new(dir.Z,0,-dir.X)
        local cands = {myPos + left*baseOffset, myPos + right*baseOffset}
        for _,cand in ipairs(cands) do
            if isPositionClear(myPos+Vector3.new(0,2,0), Vector3.new(cand.X,myPos.Y,cand.Z)+Vector3.new(0,2,0), ignoreList) then
                return Vector3.new(cand.X,myPos.Y,cand.Z)
            end
        end
        return nil
    end
    local function ClearUltra()
        if updateConn then updateConn:Disconnect() updateConn = nil end
        if ringModel then ringModel:Destroy() ringModel = nil end
        segmentParts = {}
        for _,hl in pairs(highlightMap) do if hl.Parent then hl:Destroy() end end
        highlightMap = {}
        ultraActive = false
    end
    local function StartUltraInstinct(radius)
        ClearUltra()
        ultraActive = true
        ultraRadius = radius
        local char = LocalPlayer.Character
        if not char or not char.PrimaryPart then return end
        ringModel = Instance.new("Model")
        ringModel.Name = "UltraInstinctRing"
        ringModel.Parent = Workspace
        
        local SEGMENTS = 36
        for i=1,SEGMENTS do
            local angle = (i-1)*(2*math.pi/SEGMENTS)

            local seg = Instance.new("Part")
            seg.Anchored = true
            seg.CanCollide = false
            seg.Size = Vector3.new(0.15, 0.12, 1.1) -- CORTA
            seg.Material = Enum.Material.Neon
            seg.Color = Color3.fromRGB(0, 255, 110)
            seg.Transparency = 0.05
            seg.Parent = ringModel
            
            local light = Instance.new("PointLight")
            light.Color = Color3.fromRGB(0,220,90)
            light.Range = 3
            light.Brightness = 2
            light.Shadows = false
            light.Parent = seg

            local pos = char.PrimaryPart.Position + Vector3.new(math.cos(angle)*radius, 0.08, math.sin(angle)*radius)
            seg.CFrame = CFrame.new(pos) * CFrame.Angles(0, -angle, 0)
            
            if i % 2 == 0 then
                local segInner = Instance.new("Part")
                segInner.Anchored = true
                segInner.CanCollide = false
                segInner.Size = Vector3.new(0.1, 0.08, 0.6)
                segInner.Material = Enum.Material.Neon
                segInner.Color = Color3.fromRGB(255,255,255)
                segInner.Transparency = 0.15
                segInner.Parent = ringModel
                local pos2 = char.PrimaryPart.Position + Vector3.new(math.cos(angle)*(radius-0.5), 0.08, math.sin(angle)*(radius-0.5))
                segInner.CFrame = CFrame.new(pos2) * CFrame.Angles(0, -angle, 0)
                table.insert(segmentParts, segInner)
            end
            
            table.insert(segmentParts, seg)
        end

        updateConn = RunService.RenderStepped:Connect(function()
            if isLobby() then return end
            if not LocalPlayer.Character or not LocalPlayer.Character.PrimaryPart then return end
            local centerPos = LocalPlayer.Character.PrimaryPart.Position
            
            local spin = tick() * 0.8
            for idx,seg in ipairs(segmentParts) do
                if seg and seg.Parent then
                    local baseIndex = math.ceil(idx/1.5)
                    local isInner = seg.Size.Z < 0.7
                    local r = isInner and ultraRadius-0.5 or ultraRadius
                    local angle = ((idx-1)*(2*math.pi/36)) + (isInner and 0 or spin*0.1)
                    seg.CFrame = CFrame.new(centerPos + Vector3.new(math.cos(angle)*r, 0.08, math.sin(angle)*r)) * CFrame.Angles(0, -angle, 0)
                end
            end
            for _,pl in pairs(Players:GetPlayers()) do
                if pl ~= LocalPlayer and not isTeammate(pl) then
                    local ch = pl.Character
                    if ch and ch.PrimaryPart then
                        local dist = (ch.PrimaryPart.Position - centerPos).Magnitude
                        if dist <= ultraRadius then
                            if not highlightMap[pl] then
                                local hl = Instance.new("Highlight")
                                hl.Adornee = ch
                                hl.FillColor = Color3.fromRGB(0,220,90)
                                hl.FillTransparency = 0.7
                                hl.OutlineColor = Color3.fromRGB(255,255,255)
                                hl.Parent = LocalPlayer.PlayerGui
                                highlightMap[pl] = hl
                            end
                            local now = tick()
                            if now - _lastTeleportTime >= teleportCooldown and (not playerLastTeleported[pl] or now - playerLastTeleported[pl] >= 0.001) then
                                local safe = findSafeTeleport(centerPos, ch.PrimaryPart.Position, ultraRadius+3, {LocalPlayer.Character, ringModel})
                                if safe then
                                    proAfterImage()
                                    pcall(function() LocalPlayer.Character.PrimaryPart.CFrame = CFrame.new(safe + Vector3.new(0,0.5,0)) end)
                                    _lastTeleportTime = now
                                    playerLastTeleported[pl] = now
                                end
                            end
                        else
                            if highlightMap[pl] then highlightMap[pl]:Destroy() highlightMap[pl]=nil end
                        end
                    end
                end
            end
        end)
    end

    Cheats:Section({ Title = "VOIN", Icon = "zap", Opened = true })

    Cheats:Toggle({
        Title = "VOIN WALK",
        Icon = "zap",
        Value = false,
        Callback = function(v)
            if v then StartUltraInstinct(ultraRadius) else ClearUltra() end
        end
    })

  Cheats:Slider({
        Title = "RADIO",
        Icon = "circle",
        Value = { Min = 5, Max = 50, Default = 20 },
        Callback = function(v)
            ultraRadius = v
            if ultraActive then StartUltraInstinct(v) end
        end
    })
end

-- El selector de temas se retiró: el menú usa Matrix predeterminado.

-- MATRIX HUB // PERFORMANCE MONITOR + STATUS
-- Actualización agrupada cada medio segundo para mantener bajo el consumo.
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local StatsService = game:GetService("Stats")
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

    local oldHud = playerGui:FindFirstChild("MATRIXHUB_STATUS_HUD")
    if oldHud then oldHud:Destroy() end

    local hudGui = Instance.new("ScreenGui")
    hudGui.Name = "MATRIXHUB_STATUS_HUD"
    hudGui.ResetOnSpawn = false
    hudGui.IgnoreGuiInset = true
    hudGui.DisplayOrder = 998
    hudGui.Enabled = MATRIXHUB_CONFIG.StatusHud == true
    hudGui.Parent = playerGui

    local hud = Instance.new("Frame")
    hud.Name = "StatusPanel"
    hud.AnchorPoint = Vector2.new(1, 0)
    hud.Position = UDim2.new(1, -14, 0, 14)
    hud.Size = UDim2.fromOffset(218, 96)
    hud.BackgroundColor3 = Color3.fromRGB(3, 15, 10)
    hud.BackgroundTransparency = math.clamp(MATRIXHUB_CONFIG.PanelTransparency, 0.12, 0.42)
    hud.BorderSizePixel = 0
    hud.Parent = hudGui
    Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 12)

    local hudGradient = Instance.new("UIGradient")
    hudGradient.Rotation = 25
    hudGradient.Color = ColorSequence.new(Color3.fromRGB(5, 24, 15), Color3.fromRGB(3, 8, 7))
    hudGradient.Parent = hud

    local hudStroke = Instance.new("UIStroke")
    hudStroke.Color = Color3.fromRGB(0, 210, 105)
    hudStroke.Thickness = 1.4
    hudStroke.Transparency = 0.18
    hudStroke.Parent = hud

    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.BackgroundTransparency = 1
    header.Position = UDim2.fromOffset(12, 8)
    header.Size = UDim2.new(1, -24, 0, 22)
    header.Font = Enum.Font.GothamBold
    header.TextSize = 15
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.TextColor3 = Color3.fromRGB(110, 255, 170)
    header.Text = "STATUS"
    header.Parent = hud

    local info = Instance.new("TextLabel")
    info.Name = "LiveInfo"
    info.BackgroundTransparency = 1
    info.Position = UDim2.fromOffset(12, 34)
    info.Size = UDim2.new(1, -24, 1, -42)
    info.Font = Enum.Font.GothamBold
    info.TextSize = 13
    info.TextColor3 = Color3.fromRGB(205, 230, 215)
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.TextWrapped = true
    info.Text = "FPS: --   PING: --\nPLAYERS: --/--\nERRORS: --"
    info.Parent = hud

    local frames = 0
    local elapsed = 0
    local fps = 0
    local fpsHistory = {}
    local hudConnection
    local function getMemoryMb()
        local ok, value = pcall(function()
            return StatsService:GetTotalMemoryUsageMb()
        end)
        if ok and type(value) == "number" then
            return math.floor(value + 0.5)
        end
        return nil
    end
    local function makeFpsGraph(value)
        local levels = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }
        local level = math.clamp(math.floor(math.clamp(value, 0, 120) / 120 * 8), 1, 8)
        fpsHistory[#fpsHistory + 1] = levels[level]
        while #fpsHistory > 14 do table.remove(fpsHistory, 1) end
        return table.concat(fpsHistory)
    end
    local function getPingMs()
        local ok, value = pcall(function()
            return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(value) == "number" then return math.floor(value + 0.5) end
        local okText, textValue = pcall(function()
            return StatsService.Network.ServerStatsItem["Data Ping"]:GetValueString()
        end)
        if okText and type(textValue) == "string" then
            local number = tonumber(textValue:match("[%d%.]+"))
            if number then return math.floor(number + 0.5) end
        end
        return nil
    end
    local hudAccumulator = 0
    hudConnection = RunService.RenderStepped:Connect(function(dt)
        if not hudGui.Parent then
            if hudConnection then hudConnection:Disconnect() end
            return
        end
        -- El monitor también alimenta OVERVIEW; no debe depender de que el HUD flotante esté visible.
        frames += 1
        elapsed += dt
        hudAccumulator += dt
        if hudAccumulator < 0.5 then return end
        local sampleTime = math.max(elapsed, 0.001)
        fps = math.floor(frames / sampleTime + 0.5)
        frames = 0
        elapsed = 0
        hudAccumulator = 0

        local ping = getPingMs()
        local playersNow = #Players:GetPlayers()
        local maxPlayers = Players.MaxPlayers
        local pingText = ping and (tostring(ping) .. " ms") or "N/D"
        local memoryMb = getMemoryMb()
        local memoryText = memoryMb and (tostring(memoryMb) .. " MB") or "N/D"
        local performanceAlert = fps < 25 or (ping ~= nil and ping > 180)
        local fpsGraph = makeFpsGraph(fps)
        info.Text = string.format(
            "FPS: %d   PING: %s\nPLAYERS: %d/%d\nERRORS: %d",
            fps, pingText, playersNow, maxPlayers, #MATRIXHUB_ERROR_LOG
        )
        if performanceAlert then
            hudStroke.Color = Color3.fromRGB(255, 175, 65)
            header.TextColor3 = Color3.fromRGB(255, 205, 125)
        else
            local intensity = MATRIXHUB_CONFIG.AccentIntensity
            local accent = Color3.fromRGB(0, 200, 90):Lerp(Color3.fromRGB(0, 90, 40), 1 - intensity)
            hudStroke.Color = accent
            header.TextColor3 = Color3.fromRGB(110, 255, 170)
        end
    end)

    -- Se retiraron los controles de personalización que no aplicaban correctamente.
    Settings:Toggle({
        Title = "STATUS",
        Icon = "activity",
        Value = MATRIXHUB_CONFIG.StatusHud == true,
        Callback = function(enabled)
            hudGui.Enabled = enabled == true
            MATRIXHUB_CONFIG.StatusHud = enabled == true
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })

    MATRIXHUB_LIVE_HUD = hudGui
    MATRIXHUB_LIVE_HUD_LABEL = info
end

Otros:Button({
    Title = "RECONNECT SESSION",
    Icon = "refresh-cw",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
    end
})

Otros:Button({
    Title = "CHANGE INSTANCE",
    Icon = "server",
    Callback = function()
        local HttpService = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
        local req = request or http_request or (syn and syn.request)
        if req then
            local res = req({Url = Api, Method = "GET"})
            if res.StatusCode == 200 then
                local data = HttpService:JSONDecode(res.Body)
                for _, s in pairs(data.data) do
                    if s.playing < s.maxPlayers and s.id ~= game.JobId then
                        TPS:TeleportToPlaceInstance(game.PlaceId, s.id)
                        return
                    end
                end
            end
        else
            TPS:Teleport(game.PlaceId)
        end
    end
})



local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local LP = Players.LocalPlayer
while not LP do task.wait() LP = Players.LocalPlayer end
local player = LP
local camera = workspace.CurrentCamera
fovVisiblePreference = false
fovRadius = 120
autoShootEnabled = false
autoShootAgresivoEnabled = false
autoShootTargetPart = "Cabeza"
altoFireEnabled = false
autoSacarArmaEnabled = false
silentAimManualEnabled = false
silentAimFovEnabled = false
silentAimTargetPart = "Cabeza"
local espEnabled = false
local espVisualState = {
    TracersEnabled = false,
    SkeletonEnabled = false,
    SquareEnabled = false,
    TracerOrigin = MATRIXHUB_CONFIG.ESPVisuals.TracerOrigin or "ABAJO"
}
local espTools = {}
local savedESPColor = MATRIXHUB_CONFIG.ESPVisuals.Color
local espColor = Color3.fromRGB(savedESPColor.R, savedESPColor.G, savedESPColor.B)
local activeESPs = {}
local MAX_ESP_DISTANCE = 1500
local serverDeadCharacters = setmetatable({}, { __mode = "k" })
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MATRIXHUB"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = LP:WaitForChild("PlayerGui")
local espFolder = Instance.new("Folder")
espFolder.Name = "MATRIXHUB"
espFolder.Parent = screenGui
local isEnemy, estaEnLobby, IsInMatchStrict
local esEnemigoValido, esCuchillo, esPistola
local startTargetMonitor
do
local function dmvsDisconnectConnectionList(list)
    if not list then return end
    for i = #list, 1, -1 do local c = list[i] list[i] = nil if c and c.Connected then c:Disconnect() end end
end
local function dmvsIsTargetAlive(target)
    local character = target
    if typeof(target) == "Instance" and target:IsA("Player") then character = target.Character end
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    return humanoid.Health >= 5
end
local function dmvsGetInGameScoreboard()
    local gui = player:FindFirstChild("PlayerGui")
    local main = gui and gui:FindFirstChild("Main")
    local frame = main and main:FindFirstChild("MainGameFrame")
    return frame and frame:FindFirstChild("IngameScore") or nil
end
local dmvsTeamResolverState = { Snapshot = {}, Scoreboard = nil, InGame = false, LocalGame = nil, LastRefresh = 0, RefreshInterval = 2, Dirty = true, WatchConnections = {} }
local function dmvsInvalidateScoreboard() dmvsTeamResolverState.Dirty = true end
local function dmvsWatchScoreboard(score)
    local state = dmvsTeamResolverState
    if state.Scoreboard == score then return end
    dmvsDisconnectConnectionList(state.WatchConnections)
    state.Scoreboard = score
    if not score then return end
    local watchTeams
    watchTeams = function()
        dmvsInvalidateScoreboard()
        dmvsDisconnectConnectionList(state.WatchConnections)
        state.WatchConnections[#state.WatchConnections + 1] = score.ChildAdded:Connect(watchTeams)
        state.WatchConnections[#state.WatchConnections + 1] = score.ChildRemoved:Connect(watchTeams)
        for _, name in ipairs({"TeamRed", "TeamBlue"}) do
            local folder = score:FindFirstChild(name)
            if folder then
                state.WatchConnections[#state.WatchConnections + 1] = folder.ChildAdded:Connect(dmvsInvalidateScoreboard)
                state.WatchConnections[#state.WatchConnections + 1] = folder.ChildRemoved:Connect(dmvsInvalidateScoreboard)
            end
        end
    end
    watchTeams()
end
local function dmvsRefreshScoreboardTeams(force)
    local state = dmvsTeamResolverState
    local now = os.clock()
    local localGame = player:GetAttribute("Game")
    if not force and not state.Dirty and now - state.LastRefresh < state.RefreshInterval and state.LocalGame == localGame and (not state.Scoreboard or state.Scoreboard.Parent) then return state.Snapshot end
    state.LastRefresh = now
    state.LocalGame = localGame
    local snapshot = {}
    local score = dmvsGetInGameScoreboard()
    if score ~= state.Scoreboard then dmvsWatchScoreboard(score) end
    for _, teamName in ipairs({"TeamRed", "TeamBlue"}) do
        local teamFolder = score and score:FindFirstChild(teamName)
        if teamFolder then
            local team = teamName == "TeamRed" and "Red" or "Blue"
            for _, entry in ipairs(teamFolder:GetChildren()) do if entry:IsA("GuiObject") then snapshot[string.lower(entry.Name)] = team end end
        end
    end
    state.Snapshot = snapshot
    state.Dirty = false
    state.InGame = score ~= nil and snapshot[string.lower(player.Name)] ~= nil
    return snapshot
end
local dmvsInfectionState = { Active = false, LastRefresh = -math.huge, Targets = {} }
local function dmvsIsInfectionMode() return dmvsInfectionState.Active end
local function dmvsIsInfectedTarget(targetPlayer)
    if not targetPlayer then return false end
    return dmvsInfectionState.Active and dmvsInfectionState.Targets[targetPlayer] == true
end
local function dmvsInfectionMarkDirty() dmvsInfectionState.LastRefresh = -math.huge end
local function dmvsIsInSameGame(targetPlayer)
    if not targetPlayer or targetPlayer == player or not targetPlayer.Parent then return false end
    if dmvsIsInfectionMode() then return dmvsIsInfectedTarget(targetPlayer) end
    local roster = dmvsRefreshScoreboardTeams(false)
    if not dmvsTeamResolverState.InGame or not roster[string.lower(targetPlayer.Name)] then return false end
    local myGame = player:GetAttribute("Game") local targetGame = targetPlayer:GetAttribute("Game")
    if myGame ~= nil and myGame ~= "" and targetGame ~= nil and targetGame ~= "" then if myGame ~= targetGame then return false end end
    return true
end
local function dmvsResolvePlayerTeam(targetPlayer)
    if not targetPlayer then return nil end
    local snapshot = dmvsRefreshScoreboardTeams(false)
    local byName = snapshot[string.lower(targetPlayer.Name)]
    if byName then return byName end
    local attr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if attr ~= nil and tostring(attr) ~= "" then return tostring(attr) end
    if targetPlayer.Team then return targetPlayer.Team.Name end
    return nil
end
local function dmvsPlayersAreEnemies(firstPlayer, secondPlayer)
    if not firstPlayer or not secondPlayer or firstPlayer == secondPlayer then return false end
    if dmvsIsInfectionMode() then return dmvsIsInfectedTarget(secondPlayer) end
    local firstTeam = dmvsResolvePlayerTeam(firstPlayer)
    local secondTeam = dmvsResolvePlayerTeam(secondPlayer)
    if firstTeam ~= nil and secondTeam ~= nil then return firstTeam ~= secondTeam end
    return true
end
local function updateMyTeam() dmvsInvalidateScoreboard() end
local function updateEnemy() dmvsInvalidateScoreboard() dmvsInfectionMarkDirty() end
local dmvsTeamPlayerConnections = {}
local function disconnectPlayerTeamEvents(p)
    local connections = dmvsTeamPlayerConnections[p]
    if connections then dmvsDisconnectConnectionList(connections) dmvsTeamPlayerConnections[p] = nil end
end
local function setupPlayerEvents(p)
    if not p or p == player or not p.Parent then return end
    disconnectPlayerTeamEvents(p)
    dmvsTeamPlayerConnections[p] = {
        p:GetPropertyChangedSignal("Team"):Connect(updateEnemy),
        p:GetAttributeChangedSignal("Team"):Connect(updateEnemy),
        p:GetAttributeChangedSignal("Game"):Connect(updateEnemy),
        p.CharacterAdded:Connect(function() dmvsInfectionMarkDirty() updateEnemy() end),
    }
    updateEnemy()
end
local MatrixHubTargetConnections = {} local MatrixHubTargetMonitorActive = false
local function MatrixHubMonitorConnection(c) MatrixHubTargetConnections[#MatrixHubTargetConnections + 1] = c return c end
local function MatrixHubStartTargetMonitor()
    if MatrixHubTargetMonitorActive then return end
    MatrixHubTargetMonitorActive = true
    local function localChanged() updateMyTeam() dmvsInfectionMarkDirty() end
    for _, name in ipairs({"Team", "TeamColor"}) do MatrixHubMonitorConnection(player:GetPropertyChangedSignal(name):Connect(localChanged)) end
    for _, name in ipairs({"Team", "team", "Game", "MatchId"}) do MatrixHubMonitorConnection(player:GetAttributeChangedSignal(name):Connect(localChanged)) end
    for _, other in ipairs(Players:GetPlayers()) do if other ~= player then setupPlayerEvents(other) end end
    MatrixHubMonitorConnection(Players.PlayerAdded:Connect(function(other) setupPlayerEvents(other) dmvsInfectionMarkDirty() end))
    MatrixHubMonitorConnection(Players.PlayerRemoving:Connect(function(other) disconnectPlayerTeamEvents(other) updateEnemy() end))
    dmvsInvalidateScoreboard() dmvsInfectionMarkDirty()
end
startTargetMonitor = MatrixHubStartTargetMonitor
isEnemy = function(targetPlayer)
    if not dmvsIsInSameGame(targetPlayer) or not targetPlayer.Character then return false end
    if not dmvsIsTargetAlive(targetPlayer) then return false end
    return dmvsPlayersAreEnemies(player, targetPlayer)
end
estaEnLobby = function()
    local character = player.Character
    if not character then return true end
    if character:FindFirstChildOfClass("ForceField") then return true end
    if player.Team then local name = player.Team.Name:lower() if name:find("lobby") or name:find("spectat") or name:find("menu") or name:find("dead") then return true end end
    return false
end
IsInMatchStrict = function()
    if estaEnLobby() then return false end
    dmvsRefreshScoreboardTeams(false)
    return dmvsTeamResolverState.InGame or dmvsIsInfectionMode()
end
esEnemigoValido = function(other)
    if not isEnemy(other) then return false end
    local character = other.Character
    return character ~= nil and not character:FindFirstChildOfClass("ForceField") and dmvsIsTargetAlive(other)
end
esCuchillo = function(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if tool:FindFirstChild("Slash") or tool:FindFirstChild("SlashStart") then return true end
    return false
end
esPistola = function(tool)
    if not tool or not tool:IsA("Tool") then return false end
    return tool:FindFirstChild("showBeam") ~= nil
end
end
startTargetMonitor()

local AtrasEnabled = false
local function GetCercanoAtras()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    if estaEnLobby() then return nil end
    if not IsInMatchStrict() then return nil end
    local myRoot = char.HumanoidRootPart
    local cercano, distMin = nil, 200
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Humanoid") then
            if plr.Character.Humanoid.Health > 0 and esEnemigoValido(plr) then
                local d = (myRoot.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                if d < distMin then distMin = d cercano = plr end
            end
        end
    end
    return cercano
end
local function LoopAtrasSolo()
    while AtrasEnabled do
        if estaEnLobby() then task.wait(0.5) continue end
        local char = LP.Character
        local myRoot = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not myRoot then task.wait(0.2) continue end
        local Target = GetCercanoAtras()
        if Target and Target.Character then
            local TRoot = Target.Character:FindFirstChild("HumanoidRootPart")
            local THum = Target.Character:FindFirstChild("Humanoid")
            if TRoot and THum and THum.Health > 0 then
                while AtrasEnabled and THum.Health > 0 and TRoot.Parent do
                    if estaEnLobby() then break end
                    if not esEnemigoValido(Target) then break end
                    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    if not r then break end
                    local behind = (TRoot.CFrame * CFrame.new(0, 0, 6)).Position
                    r.CFrame = CFrame.lookAt(behind, TRoot.Position)
                    r.AssemblyLinearVelocity = Vector3.zero
                    RunService.Heartbeat:Wait()
                end
            end
        end
        RunService.Heartbeat:Wait()
    end
end
AutoKills:Section({ Title = "AUTO KILL", Icon = "skull", Opened = true })
AutoKills:Toggle({
    Title = "TELEKILL [SOLO ARMA]",
    Value = false,
    Callback = function(v)
        AtrasEnabled = v
        altoFireEnabled = v
        autoShootEnabled = v
        autoShootAgresivoEnabled = v
        if v then task.spawn(LoopAtrasSolo) else getgenv().MatrixHubTargetPart = nil end
        if refreshQuickButtons then refreshQuickButtons() end
    end
})


-- ============================================================
-- MATRIX HUB // KILL ALL (independiente)
-- Usa la misma lógica de enemigos/partida (esEnemigoValido / IsInMatchStrict)
-- ============================================================
do
    local ConnectionManager = {}
    ConnectionManager.__index = ConnectionManager
    function ConnectionManager.new()
        return setmetatable({ list = {} }, ConnectionManager)
    end
    function ConnectionManager:Add(conn)
        if conn then
            self.list[#self.list + 1] = conn
        end
        return conn
    end
    function ConnectionManager:Cleanup()
        for i = #self.list, 1, -1 do
            local c = self.list[i]
            self.list[i] = nil
            if c then
                pcall(function()
                    if c.Connected ~= false then
                        c:Disconnect()
                    end
                end)
            end
        end
    end

    local KILLALL_MOVE_SPEED               = 30
    local KILLALL_APPROACH_DISTANCE        = 2.0
    local KILLALL_APPROACH_TOLERANCE       = 0.35
    local KILLALL_SWING_INTERVAL           = 0.3
    local KILLALL_SAFE_GROUND_THRESHOLD    = 3
    local KILLALL_STICK_MAX_TIME           = 1.8
    local KILLALL_STICK_MAX_DISTANCE       = 20
    local KILLALL_VOID_PROTECTION          = 15
    local KILLALL_HEALTH_STALL_TIME        = 1.2
    local KILLALL_TARGET_GRACE_TIME        = 1.2
    local KILLALL_PITCH_DEGREES            = 90
    local KILLALL_HEIGHT_OFFSET            = 1.9
    local KILLALL_HIDE_DEPTH               = 4
    local KILLALL_HIDE_DURATION            = 0.5
    local KILLALL_KNIFE_RANGE_Y            = 6
    local KILLALL_PREDICTION_TIME          = 0.08

    local KILLALL_JITTER_AMPLITUDE         = 0.8
    local KILLALL_JITTER_SWITCH_MIN        = 0.05
    local KILLALL_JITTER_SWITCH_MAX        = 0.12
    local KILLALL_JITTER_LERP_SPEED        = 25

    local KILLALL_UNDERGROUND_DEPTH        = 2.5
    local KILLALL_UNDERGROUND_TOLERANCE    = 1.5

    local KILLALL_TRIGGER_RADIUS           = 5.0
    local KILLALL_VALIDATION_TOLERANCE     = 1.0
    local KILLALL_VALIDATION_FRAMES        = 3

    local KILLALL_MAX_TARGET_DISTANCE      = 400
    local KILLALL_CROSSHAIR_PRIORITY       = false
    local KILLALL_REQUIRE_KNIFE            = true
    local KILLALL_INSTANT_MODE             = false

    local KillAll = {}
    KillAll.__index = KillAll

    function KillAll.new()
        return setmetatable({
            running = false,
            connections = ConnectionManager.new(),
            savedCollisions = {},
            swingAccumulator = 0,
            safePosition = nil,
            sticking = false,
            stickingStartTime = 0,
            lastEnemyHealth = nil,
            lastHealthChangeTime = 0,
            lastTargetSeenTime = 0,
            currentTarget = nil,
            lockedTargetPlayer = nil,
            lastStickTarget = nil,
            lastStickTargetHum = nil,
            hiding = false,
            hidingUntil = 0,
            targetFloor = nil,
            targetFloorY = nil,
            lastFloorTarget = nil,
            inKnifeRangeNow = false,
            forceDescent = false,
            jitterSide = 1,
            jitterCurrent = 0,
            jitterNextSwitch = 0,
            lastSetCFrame = nil,
            validFrames = 0,
            killActivated = false,
            crossRoot = nil,
            equipAt = 0,
        }, KillAll)
    end

    function KillAll:DisableCollisions()
        local char = player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                if self.savedCollisions[part] == nil then
                    self.savedCollisions[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end

    function KillAll:RestoreCollisions()
        for part, value in pairs(self.savedCollisions) do
            if part.Parent then
                pcall(function() part.CanCollide = value end)
            end
        end
        table.clear(self.savedCollisions)
    end

    function KillAll:GetRoot(p)
        local char = p and p.Character
        if not char then return nil end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then return root end
        return nil
    end

    function KillAll:GetHumanoid(p)
        local char = p and p.Character
        return char and char:FindFirstChildOfClass("Humanoid") or nil
    end

    function KillAll:GetFloorY(targetRoot)
        local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
        local hip = hum and tonumber(hum.HipHeight) or 2
        return targetRoot.Position.Y - hip - targetRoot.Size.Y / 2
    end

    function KillAll:GetPlatformFloorY(targetRoot)
        if not targetRoot then return nil end
        if self.lastFloorTarget == targetRoot and self.targetFloorY then
            return self.targetFloorY
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { player.Character, targetRoot.Parent }
        local origin = targetRoot.Position + Vector3.new(0, 3, 0)
        local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)
        if result then
            self.targetFloorY = result.Position.Y
            self.lastFloorTarget = targetRoot
            return self.targetFloorY
        end
        self.targetFloorY = self:GetFloorY(targetRoot)
        self.lastFloorTarget = targetRoot
        return self.targetFloorY
    end

    function KillAll:IsInKnifeRange(myRoot, targetRoot)
        if not myRoot or not targetRoot then return false end
        local delta = targetRoot.Position - myRoot.Position
        local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
        local vertical = math.abs(delta.Y)
        return horizontal <= (KILLALL_APPROACH_DISTANCE + KILLALL_APPROACH_TOLERANCE) and vertical <= KILLALL_KNIFE_RANGE_Y
    end

    function KillAll:IsLockedTargetValid()
        local lp = self.lockedTargetPlayer
        if not lp then return false end
        if not lp.Parent then return false end
        if not esEnemigoValido(lp) then return false end
        local char = lp.Character
        if not char then return false end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return false end
        if hum.Health <= 0 then return false end
        return root
    end

    function KillAll:GetPredictedPos(targetRoot)
        local vel = Vector3.zero
        if targetRoot:IsA("BasePart") then
            vel = targetRoot.AssemblyLinearVelocity
        end
        vel = Vector3.new(vel.X, 0, vel.Z)
        return targetRoot.Position + vel * KILLALL_PREDICTION_TIME
    end

    function KillAll:GetClosestEnemy()
        local myRoot = self:GetRoot(player)
        if not myRoot then return nil end

        local lockedRoot = self:IsLockedTargetValid()
        if lockedRoot then
            if (lockedRoot.Position - myRoot.Position).Magnitude <= KILLALL_MAX_TARGET_DISTANCE then
                return lockedRoot
            end
            self.lockedTargetPlayer = nil
        end

        self.lockedTargetPlayer = nil
        self.currentTarget = nil
        self.crossRoot = nil

        local cam = workspace.CurrentCamera
        local center = cam and Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2) or Vector2.zero

        local best, bestDist, bestPlayer = nil, nil, nil
        local bestScreen, bestScreenPlayer = nil, nil

        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player and esEnemigoValido(other) then
                local hum = self:GetHumanoid(other)
                local root = self:GetRoot(other)
                if root and hum and hum.Health > 0 then
                    local dist = (root.Position - myRoot.Position).Magnitude
                    if dist <= KILLALL_MAX_TARGET_DISTANCE then
                        if not bestDist or dist < bestDist then
                            best, bestDist, bestPlayer = root, dist, other
                        end
                        if KILLALL_CROSSHAIR_PRIORITY and cam then
                            local head = root.Parent and root.Parent:FindFirstChild("Head")
                            local probe = head and head.Position or root.Position
                            local sp, onScreen = cam:WorldToViewportPoint(probe)
                            if onScreen then
                                local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                if not bestScreen or d2 < bestScreen then
                                    bestScreen = d2
                                    bestScreenPlayer = other
                                    self.crossRoot = root
                                end
                            end
                        end
                    end
                end
            end
        end

        if KILLALL_CROSSHAIR_PRIORITY and bestScreenPlayer and self.crossRoot then
            self.lockedTargetPlayer = bestScreenPlayer
            return self.crossRoot
        end

        if bestPlayer then
            self.lockedTargetPlayer = bestPlayer
        end

        return best
    end

    function KillAll:IsInMatch()
        return IsInMatchStrict()
    end

    function KillAll:ResetState()
        self.sticking = false
        self.stickingStartTime = 0
        self.lastEnemyHealth = nil
        self.lastHealthChangeTime = 0
        self.targetFloor = nil
        self.inKnifeRangeNow = false
        self.forceDescent = false
        self.jitterSide = 1
        self.jitterCurrent = 0
        self.jitterNextSwitch = 0
        self.lastSetCFrame = nil
        self.validFrames = 0
        self.killActivated = false
        self:RestoreCollisions()
        local hum = self:GetHumanoid(player)
        if hum and hum.PlatformStand then
            pcall(function() hum.PlatformStand = false end)
        end
    end

    function KillAll:ReturnToSafePosition(myRoot)
        if not self.safePosition or not myRoot then return end
        local currentY = myRoot.Position.Y
        if currentY < (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
            pcall(function()
                myRoot.CFrame = CFrame.new(self.safePosition)
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end

    function KillAll:ForceReturnToSafe(myRoot)
        if not self.safePosition or not myRoot then return end
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    function KillAll:IsFallingIntoVoid(myRoot)
        if not self.safePosition or not myRoot then return false end
        return myRoot.Position.Y < (self.safePosition.Y - KILLALL_VOID_PROTECTION)
    end

    function KillAll:HideBelowMap()
        local myRoot = self:GetRoot(player)
        if not myRoot then return end
        local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
        local hideY = baseY - KILLALL_HIDE_DEPTH
        local currentX, currentZ = myRoot.Position.X, myRoot.Position.Z
        pcall(function()
            myRoot.CFrame = CFrame.new(currentX, hideY, currentZ)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
        self.hiding = true
        self.hidingUntil = os.clock() + KILLALL_HIDE_DURATION
    end

    function KillAll:IsKnife(tool)
        if not (tool and tool:IsA("Tool")) then return false end
        if tool:FindFirstChild("fire") or tool:FindFirstChild("showBeam") then return false end
        return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
    end

    function KillAll:FindKnife()
        local char = player.Character
        if char then
            for _, child in ipairs(char:GetChildren()) do
                if self:IsKnife(child) then return child, true end
            end
        end
        local backpack = player:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, child in ipairs(backpack:GetChildren()) do
                if self:IsKnife(child) then return child, false end
            end
        end
        return nil, false
    end

    function KillAll:EquipKnife()
        local tool, equipped = self:FindKnife()
        if not tool or equipped then return tool, equipped end
        local hum = self:GetHumanoid(player)
        if not hum then return tool, equipped end
        pcall(function() hum:EquipTool(tool) end)
        self.equipAt = os.clock() + 0.3
        return tool, true
    end

    function KillAll:SwingKnife(dt)
        if os.clock() < (self.equipAt or 0) then return end

        self.swingAccumulator = self.swingAccumulator + dt
        if self.swingAccumulator < KILLALL_SWING_INTERVAL then return end
        self.swingAccumulator = 0

        local tool, equipped = self:FindKnife()
        if not tool then return end

        if not equipped then
            self:EquipKnife()
            return
        end

        pcall(function() tool:Activate() end)
        task.delay(0.06, function()
            pcall(function() if tool.Parent == player.Character then tool:Deactivate() end end)
        end)
    end

    function KillAll:UpdateJitter(dt)
        local now = os.clock()
        if now >= self.jitterNextSwitch then
            self.jitterSide = (math.random() < 0.5) and 1 or -1
            self.jitterNextSwitch = now + KILLALL_JITTER_SWITCH_MIN + math.random() * (KILLALL_JITTER_SWITCH_MAX - KILLALL_JITTER_SWITCH_MIN)
        end
        local targetOffset = self.jitterSide * KILLALL_JITTER_AMPLITUDE
        self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * KILLALL_JITTER_LERP_SPEED, 0, 1)
    end

    function KillAll:CheckServerValidation(myRoot)
        if self.killActivated then return true end
        if not self.lastSetCFrame then return false end
        local desiredPos = self.lastSetCFrame.Position
        local actualPos = myRoot.Position
        local diff = (actualPos - desiredPos).Magnitude

        if diff <= KILLALL_VALIDATION_TOLERANCE then
            self.validFrames = self.validFrames + 1
            if self.validFrames >= KILLALL_VALIDATION_FRAMES then
                self.killActivated = true
                self.swingAccumulator = KILLALL_SWING_INTERVAL
                return true
            end
        else
            self.validFrames = 0
        end
        return false
    end

    function KillAll:ForceUnderground(myRoot, targetRoot)
        if not myRoot or not targetRoot then return end
        local floorY = self:GetPlatformFloorY(targetRoot)
        if not floorY then return end
        local targetY = floorY - KILLALL_UNDERGROUND_DEPTH
        if myRoot.Position.Y > targetY + KILLALL_UNDERGROUND_TOLERANCE then
            pcall(function()
                myRoot.CFrame = CFrame.new(myRoot.Position.X, targetY, myRoot.Position.Z)
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end

    function KillAll:ApproachTarget(myRoot, targetRoot, dt)
        dt = dt or 0
        local myPos = myRoot.Position
        local targetPos = targetRoot.Position

        local deltaXZ = Vector3.new(targetPos.X - myPos.X, 0, targetPos.Z - myPos.Z)
        local hDist = deltaXZ.Magnitude

        if hDist <= KILLALL_TRIGGER_RADIUS or KILLALL_INSTANT_MODE then
            if not self.sticking then
                local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
                if dir.Magnitude < 0.05 then
                    dir = Vector3.new(0, 0, 1)
                else
                    dir = dir.Unit
                end

                local baseY = myPos.Y
                if KILLALL_INSTANT_MODE then
                    local floorY = self:GetPlatformFloorY(targetRoot)
                    if floorY then baseY = floorY - KILLALL_HEIGHT_OFFSET end
                end

                local placePos = Vector3.new(targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE, baseY, targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE)
                local lookTarget = Vector3.new(targetPos.X, baseY, targetPos.Z)
                local targetCF = CFrame.lookAt(placePos, lookTarget)

                if KILLALL_INSTANT_MODE then
                    if (myPos - placePos).Magnitude > 3 then
                        self.lastSetCFrame = targetCF
                        pcall(function()
                            myRoot.CFrame = targetCF
                            myRoot.AssemblyLinearVelocity = Vector3.zero
                            myRoot.AssemblyAngularVelocity = Vector3.zero
                        end)
                    end
                else
                    self.lastSetCFrame = targetCF
                    pcall(function()
                        myRoot.CFrame = targetCF
                        myRoot.AssemblyLinearVelocity = Vector3.zero
                        myRoot.AssemblyAngularVelocity = Vector3.zero
                    end)
                end

                if KILLALL_INSTANT_MODE or self:CheckServerValidation(myRoot) then
                    self.sticking = true
                    self.stickingStartTime = os.clock()
                    self.lastStickTarget = targetRoot
                    self.targetFloor = nil
                    self.forceDescent = true
                    local hum = self:GetHumanoid(targetRoot.Parent)
                    self.lastEnemyHealth = hum and hum.Health or nil
                    self.lastHealthChangeTime = os.clock()
                    self.lastStickTargetHum = hum
                    self.jitterCurrent = 0
                    if KILLALL_INSTANT_MODE then
                        self.killActivated = true
                        self.swingAccumulator = KILLALL_SWING_INTERVAL
                    end
                end
            end
            return
        end

        self.lastSetCFrame = nil
        self.validFrames = 0

        local dir = deltaXZ.Unit
        local perp = Vector3.new(-dir.Z, 0, dir.X)

        self:UpdateJitter(dt)

        local step = KILLALL_MOVE_SPEED * dt
        local travel = math.min(step, math.max(0, hDist - KILLALL_TRIGGER_RADIUS))

        local maxJitterByDistance = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
        local jitterFactor = math.clamp((hDist - KILLALL_TRIGGER_RADIUS) / 8, 0, 1)
        local desiredJitter = self.jitterCurrent * jitterFactor
        local actualJitter = math.clamp(desiredJitter, -maxJitterByDistance, maxJitterByDistance)

        local baseX = myPos.X + dir.X * travel
        local baseZ = myPos.Z + dir.Z * travel
        local newX = baseX + perp.X * actualJitter
        local newZ = baseZ + perp.Z * actualJitter

        local floorY = self:GetPlatformFloorY(targetRoot)
        local newY
        if floorY then
            newY = floorY - KILLALL_UNDERGROUND_DEPTH
        else
            newY = myPos.Y
        end

        local newPos = Vector3.new(newX, newY, newZ)
        local lookTarget = Vector3.new(targetPos.X, newPos.Y, targetPos.Z)
        local newCFrame = CFrame.lookAt(newPos, lookTarget)

        pcall(function()
            myRoot.CFrame = newCFrame
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    function KillAll:CanStickToTarget(myRoot, targetRoot)
        if not targetRoot or not targetRoot.Parent then return false end

        local targetPlayer = Players:GetPlayerFromCharacter(targetRoot.Parent)
        if not targetPlayer or not esEnemigoValido(targetPlayer) then return false end

        local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
        if not targetHum or targetHum.Health <= 0 then return false end

        local distHorizontal = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(targetRoot.Position.X, 0, targetRoot.Position.Z)).Magnitude
        if distHorizontal > KILLALL_STICK_MAX_DISTANCE then return false end

        return true
    end

    function KillAll:StickToTarget(myRoot, targetRoot)
        local targetPos = targetRoot.Position
        local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
        local onGround  = targetHum and targetHum.FloorMaterial ~= Enum.Material.Air

        if targetRoot ~= self.lastStickTarget then
            self.lastStickTarget = targetRoot
            self.targetFloor     = nil
        end

        if onGround or not self.targetFloor then
            self.targetFloor = self:GetFloorY(targetRoot)
        end

        local myPos = myRoot.Position
        local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
        if dir.Magnitude < 0.05 then
            dir = Vector3.new(0, 0, 1)
        else
            dir = dir.Unit
        end

        local x = targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE
        local z = targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE

        local inRange = self:IsInKnifeRange(myRoot, targetRoot)
        local y
        if inRange and not self.forceDescent then
            y = myPos.Y
        else
            y = self.targetFloor - KILLALL_HEIGHT_OFFSET
            if inRange then
                self.forceDescent = false
            end
        end

        pcall(function()
            myRoot.CFrame = CFrame.new(x, y, z) * CFrame.Angles(math.rad(KILLALL_PITCH_DEGREES), 0, 0)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    function KillAll:CheckEnemyHealth(targetRoot)
        local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
        if not targetHum then return false end

        local currentHealth = targetHum.Health

        if self.lastEnemyHealth == nil then
            self.lastEnemyHealth = currentHealth
            self.lastHealthChangeTime = os.clock()
            return false
        end

        if currentHealth < self.lastEnemyHealth then
            self.lastEnemyHealth = currentHealth
            self.lastHealthChangeTime = os.clock()
            return false
        end

        if (os.clock() - self.lastHealthChangeTime) >= KILLALL_HEALTH_STALL_TIME then
            return true
        end

        return false
    end

    function KillAll:Update(dt)
        if not self:IsInMatch() then
            self:ResetState()
            self.currentTarget = nil
            self.lockedTargetPlayer = nil
            self.lastStickTarget = nil
            self.lastFloorTarget = nil
            self.targetFloorY = nil
            return
        end

        local myRoot = self:GetRoot(player)
        if not myRoot then
            self:ResetState()
            self.currentTarget = nil
            self.lockedTargetPlayer = nil
            return
        end

        if KILLALL_REQUIRE_KNIFE then
            local knife, equipada = self:FindKnife()
            if not knife then
                local humNoKnife = self:GetHumanoid(player)
                if humNoKnife and humNoKnife.PlatformStand then
                    pcall(function() humNoKnife.PlatformStand = false end)
                end
                self.sticking = false
                self.lastStickTarget = nil
                self.inKnifeRangeNow = false
                return
            end
            if not equipada then
                self:EquipKnife()
            end
        end

        if self.lastStickTargetHum then
            local hum = self.lastStickTargetHum
            if not hum.Parent or hum.Health <= 0 then
                self:HideBelowMap()
                self.inKnifeRangeNow      = false
                self.forceDescent         = false
                self.lastStickTargetHum   = nil
                self.lastStickTarget      = nil
                self.sticking             = false
                self.stickingStartTime    = 0
                self.lastEnemyHealth      = nil
                self.lastHealthChangeTime = 0
                self.targetFloor          = nil
                self.killActivated        = false
                self.validFrames          = 0
                self.lastSetCFrame        = nil
                return
            end
        end

        if self.hiding then
            if os.clock() >= self.hidingUntil then
                self.hiding = false
            else
                pcall(function()
                    myRoot.AssemblyLinearVelocity  = Vector3.zero
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                end)
                return
            end
        end

        if self:IsFallingIntoVoid(myRoot) then
            self:ForceReturnToSafe(myRoot)
            self:ResetState()
            self.currentTarget = nil
            self.lockedTargetPlayer = nil
            self.lastStickTarget = nil
            local hum = self:GetHumanoid(player)
            if hum then
                pcall(function() hum.PlatformStand = false end)
            end
            return
        end

        local target = self:GetClosestEnemy()

        if target then
            self.currentTarget      = target
            self.lastTargetSeenTime = os.clock()
        end

        if not target then
            local justLostTarget = (os.clock() - (self.lastTargetSeenTime or 0)) < KILLALL_TARGET_GRACE_TIME
            local isUnderground  = self.safePosition and myRoot.Position.Y < (self.safePosition.Y - 2)

            if justLostTarget and isUnderground then
                pcall(function()
                    myRoot.AssemblyLinearVelocity  = Vector3.zero
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                end)
                return
            end

            self:ReturnToSafePosition(myRoot)
            self:ResetState()
            self.currentTarget = nil
            self.lockedTargetPlayer = nil
            self.lastStickTarget = nil
            self.lastFloorTarget = nil
            self.targetFloorY = nil
            if self.safePosition then
                local hum = self:GetHumanoid(player)
                if hum then
                    pcall(function() hum.PlatformStand = false end)
                end
            end
            return
        end

        self:DisableCollisions()

        if self.lastStickTarget then
            local inRange = self:IsInKnifeRange(myRoot, self.lastStickTarget)
            if inRange and not self.inKnifeRangeNow then
                self.swingAccumulator = KILLALL_SWING_INTERVAL
                self.inKnifeRangeNow = true
            elseif not inRange then
                self.inKnifeRangeNow = false
            end
        end

        self:SwingKnife(dt or 0)

        local hum = self:GetHumanoid(player)
        if hum and not hum.PlatformStand then
            pcall(function() hum.PlatformStand = true end)
        end

        if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
            self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
        end

        if not self.sticking and not KILLALL_INSTANT_MODE then
            self:ForceUnderground(myRoot, target)
        end

        if self.sticking then
            local lostTarget  = (target ~= self.lastStickTarget)
            local timedOut    = (os.clock() - self.stickingStartTime) > KILLALL_STICK_MAX_TIME
            local cannotStick = not self:CanStickToTarget(myRoot, target)
            local cannotKill  = self:CheckEnemyHealth(target)

            if lostTarget or timedOut or cannotStick or cannotKill then
                self.sticking             = false
                self.stickingStartTime    = 0
                self.lastEnemyHealth      = nil
                self.lastHealthChangeTime = 0
                self.targetFloor          = nil
                self.inKnifeRangeNow      = false
                self.forceDescent         = false
                self.killActivated        = false
                self.validFrames          = 0
                self.lastSetCFrame        = nil

                if lostTarget then
                    self.lastStickTarget = nil
                end
            else
                self:StickToTarget(myRoot, target)
                return
            end
        end

        self:ApproachTarget(myRoot, target, dt or 0)
    end

    function KillAll:Start()
        if self.running then return end
        self.running = true
        self.swingAccumulator      = 0
        self.sticking              = false
        self.stickingStartTime     = 0
        self.lastEnemyHealth       = nil
        self.lastHealthChangeTime  = 0
        self.lastTargetSeenTime    = 0
        self.currentTarget         = nil
        self.lockedTargetPlayer    = nil
        self.lastStickTarget       = nil
        self.lastStickTargetHum    = nil
        self.hiding                = false
        self.hidingUntil           = 0
        self.targetFloor           = nil
        self.targetFloorY          = nil
        self.lastFloorTarget       = nil
        self.inKnifeRangeNow       = false
        self.forceDescent          = false
        self.jitterSide = 1
        self.jitterCurrent = 0
        self.jitterNextSwitch = 0
        self.lastSetCFrame = nil
        self.validFrames = 0
        self.killActivated = false
        self.crossRoot = nil
        self.equipAt = 0

        local myRoot = self:GetRoot(player)
        if myRoot then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { player.Character }

            local origin = myRoot.Position + Vector3.new(0, 5, 0)
            local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)

            if result then
                self.safePosition = Vector3.new(myRoot.Position.X, result.Position.Y + 3, myRoot.Position.Z)
            else
                self.safePosition = myRoot.Position
            end
        else
            self.safePosition = nil
        end

        self.connections:Add(RunService.Heartbeat:Connect(function(dt)
            if not self.running then return end
            self:Update(dt)
        end))

        self.connections:Add(player.CharacterAdded:Connect(function()
            table.clear(self.savedCollisions)
            self.sticking              = false
            self.safePosition          = nil
            self.stickingStartTime     = 0
            self.lastEnemyHealth       = nil
            self.lastHealthChangeTime  = 0
            self.lastTargetSeenTime    = 0
            self.currentTarget         = nil
            self.lockedTargetPlayer    = nil
            self.lastStickTarget       = nil
            self.lastStickTargetHum    = nil
            self.hiding                = false
            self.hidingUntil           = 0
            self.targetFloor           = nil
            self.targetFloorY          = nil
            self.lastFloorTarget       = nil
            self.inKnifeRangeNow       = false
            self.forceDescent          = false
            self.jitterSide = 1
            self.jitterCurrent = 0
            self.jitterNextSwitch = 0
            self.lastSetCFrame = nil
            self.validFrames = 0
            self.killActivated = false
            self.crossRoot = nil
            self.equipAt = 0
        end))
    end

    function KillAll:Stop()
        if not self.running then return end

        local myRoot = self:GetRoot(player)
        if myRoot and self.safePosition then
            pcall(function()
                myRoot.CFrame = CFrame.new(self.safePosition)
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end

        self.running = false
        self.connections:Cleanup()
        self.connections = ConnectionManager.new()
        self:ResetState()
        self.currentTarget      = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget    = nil
        self.lastStickTargetHum = nil
        self.hiding             = false
        self.hidingUntil        = 0
        self.inKnifeRangeNow    = false
        self.forceDescent       = false
        self.killActivated      = false
        self.targetFloorY       = nil
        self.lastFloorTarget    = nil
        self.crossRoot          = nil
    end

    local KillAllInstance = KillAll.new()

    AutoKills:Toggle({
        Title = "KILL ALL [CUCHILLO]",
        Icon = "skull",
        Value = false,
        Callback = function(enabled)
            if enabled then
                KillAllInstance:Start()
            else
                KillAllInstance:Stop()
            end
        end
    })
end


-- HOME: acceso prioritario a la comunidad y avisos generales.
local MATRIXHUB_DISCORD_INVITE = "https://discord.gg/vuXmpnQuX"
local MATRIXHUB_COMMUNITY_STATUS = Home:Paragraph({
    Title = "MATRIX COMMUNITY",
    Desc = "Únete a nuestra comunidad para recibir novedades y compartir sugerencias."
})
Home:Button({
    Title = "ÚNETE A NUESTRA COMUNIDAD",
    Icon = "users",
    Callback = function()
        local copied = false
        if type(setclipboard) == "function" then
            copied = pcall(setclipboard, MATRIXHUB_DISCORD_INVITE)
        elseif type(toclipboard) == "function" then
            copied = pcall(toclipboard, MATRIXHUB_DISCORD_INVITE)
        elseif type(writeclipboard) == "function" then
            copied = pcall(writeclipboard, MATRIXHUB_DISCORD_INVITE)
        end
        if copied then
            pcall(function()
                MATRIXHUB_COMMUNITY_STATUS:SetDesc("¡Enlace de Discord copiado! Pégalo para unirte: " .. MATRIXHUB_DISCORD_INVITE)
            end)
        else
            pcall(function()
                MATRIXHUB_COMMUNITY_STATUS:SetDesc("Tu ejecutor no ofrece función de copiar. Enlace: " .. MATRIXHUB_DISCORD_INVITE)
            end)
        end
    end
})
Home:Section({ Title = "AVISO DE BANEOS", Icon = "alert-triangle", Opened = true })
Home:Paragraph({
    Title = "AVISO DE BANEOS",
    Desc = "Matrix Hub no se hace responsable de baneos, suspensiones o pérdidas de acceso derivadas de su uso. Utilizarlo es responsabilidad del usuario y podría incumplir las normas de Roblox."
})
-- QUICK BUTTONS // setters compartidos con las opciones originales del menú.
setSilentAimQuick = function(enabled)
    silentAimManualEnabled = enabled
    if not enabled and not autoShootEnabled and not autoShootAgresivoEnabled then
        getgenv().MatrixHubTargetPart = nil
    end
    if refreshQuickButtons then refreshQuickButtons() end
end

function setAutoShootQuick(enabled)
    autoShootEnabled = enabled
    if not enabled and not autoShootAgresivoEnabled then
        getgenv().MatrixHubTargetPart = nil
    end
    if refreshQuickButtons then refreshQuickButtons() end
end

Movimiento:Section({ Title = "MOBILITY", Icon = "zap", Opened = true })
local function setInvisibleV6(state)
        local RunService = game:GetService("RunService")
        local lp = game:GetService("Players").LocalPlayer
        local DISTANCIA = 50
        local TRANSPARENCIA = 0.6

        local function MatrixHub_SetInvisible(char, invisible)
            if not char then return end
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    if v.Name ~= "HumanoidRootPart" then
                        v.Transparency = invisible and TRANSPARENCIA or 0
                    else
                        v.Transparency = 1
                    end
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    v.Transparency = invisible and TRANSPARENCIA or 0
                end
            end
        end

        if not state then
            if _G.InvisCon then _G.InvisCon:Disconnect() _G.InvisCon = nil end
            _G.InvisActive = false
            if lp.Character then
                MatrixHub_SetInvisible(lp.Character, false)
            end
            return
        end

        _G.InvisActive = true
        MatrixHub_SetInvisible(lp.Character, true)

        if _G.InvisCon then _G.InvisCon:Disconnect() end
        _G.InvisCon = RunService.Heartbeat:Connect(function()
            if not _G.InvisActive then return end
            local Char = lp.Character
            if not Char then return end
            local Root = Char:FindFirstChild("HumanoidRootPart")
            local Hum = Char:FindFirstChild("Humanoid")
            if not Root or not Hum or Hum.Health <= 0 then return end
            local oldCF = Root.CFrame
            local oldCamOffset = Hum.CameraOffset
            local invisCF = oldCF * CFrame.new(0, -DISTANCIA, 0)
            Root.CFrame = invisCF
            Hum.CameraOffset = invisCF:ToObjectSpace(CFrame.new(oldCF.Position)).Position
            RunService.RenderStepped:Wait()
            if Root and Root.Parent and Hum.Health > 0 then
                Root.CFrame = oldCF
                Hum.CameraOffset = oldCamOffset
            end
        end)
end

Movimiento:Toggle({
    Title = "INVISIBLE V6",
    Icon = "ghost",
    Value = false,
    Callback = function(state)
        setInvisibleV6(state)
        if refreshQuickButtons then refreshQuickButtons() end
    end
})


do -- Ámbito aislado para no agotar los registros locales de launchMatrixHub
-- MATRIX HUB // FIXED PLATFORM - diseño Matrix Green
local MatrixHubPlatformActive = false
local MatrixHubPlatformLoop = false
local MatrixHubPlatforms = {}

local function MatrixHub_StopPlatforms()
    MatrixHubPlatformActive = false
    for _, platform in ipairs(MatrixHubPlatforms) do
        if platform and platform.Parent then
            platform:Destroy()
        end
    end
    table.clear(MatrixHubPlatforms)
end

local function MatrixHub_StartPlatforms()
    if MatrixHubPlatformLoop then return end
    MatrixHubPlatformLoop = true

    task.spawn(function()
        while MatrixHubPlatformActive do
            task.wait(0.05)

            local character = LP.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")

            if root and humanoid and humanoid.Health > 0 then
                local verticalSpeed = math.abs(root.AssemblyLinearVelocity.Y)
                if humanoid.MoveDirection.Magnitude > 0.01 or verticalSpeed > 0.05 then
                    local platform = Instance.new("Part")
                    platform.Name = "MATRIXHUB_FIXED_PLATFORM"
                    platform.Size = Vector3.new(6, 0.6, 6)
                    platform.Anchored = true
                    platform.CanCollide = true
                    platform.CanTouch = false
                    platform.CanQuery = false
                    platform.Color = Color3.fromRGB(0, 220, 105)
                    platform.Material = Enum.Material.Neon
                    platform.Transparency = 0.18
                    platform.Reflectance = 0.04
                    platform.TopSurface = Enum.SurfaceType.Smooth
                    platform.BottomSurface = Enum.SurfaceType.Smooth
                    platform.CFrame = root.CFrame * CFrame.new(0, -3.3, 0)
                    platform.Parent = workspace

                    table.insert(MatrixHubPlatforms, platform)
                    if #MatrixHubPlatforms > 3 then
                        local oldest = table.remove(MatrixHubPlatforms, 1)
                        if oldest and oldest.Parent then oldest:Destroy() end
                    end
                end
            end
        end

        MatrixHubPlatformLoop = false
    end)
end

local MatrixHubPlatformButton = nil

local function MatrixHub_UpdatePlatformButton()
    if not MatrixHubPlatformButton then return end
    MatrixHubPlatformButton.Text = MatrixHubPlatformActive and "PLATFORM  •  ON" or "PLATFORM  •  OFF"
    MatrixHubPlatformButton.BackgroundColor3 = MatrixHubPlatformActive
        and Color3.fromRGB(0, 125, 65)
        or Color3.fromRGB(12, 28, 22)
end

local function MatrixHub_RemovePlatformButton()
    MatrixHub_StopPlatforms()
    if MatrixHubPlatformButton then
        MatrixHubPlatformButton:Destroy()
        MatrixHubPlatformButton = nil
    end
end

local function MatrixHub_CreatePlatformButton()
    if MatrixHubPlatformButton and MatrixHubPlatformButton.Parent then return end

    local button = Instance.new("TextButton")
    button.Name = "MatrixHubPlatformButton"
    button.AnchorPoint = Vector2.new(0.5, 0.5)
    button.Position = UDim2.new(0.5, 0, 0.45, 0)
    button.Size = UDim2.fromOffset(132, 42)
    button.BackgroundColor3 = Color3.fromRGB(12, 28, 22)
    button.BackgroundTransparency = 0
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Font = Enum.Font.GothamBold
    button.Text = "PLATFORM  •  OFF"
    button.TextColor3 = Color3.fromRGB(220, 255, 235)
    button.TextSize = 13
    button.ZIndex = 80
    button.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 230, 115)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.12
    stroke.Parent = button

    local inputService = game:GetService("UserInputService")
    local dragging = false
    local moved = false
    local dragInput = nil
    local dragStart = nil
    local startPosition = nil
    local dragChangedConnection
    local dragEndedConnection

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = button.Position
        end
    end)

    button.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    dragChangedConnection = inputService.InputChanged:Connect(function(input)
        if dragging and dragInput and input == dragInput and dragStart and startPosition then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            button.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)

    dragEndedConnection = inputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragInput = nil
        end
    end)

    button.Destroying:Connect(function()
        if dragChangedConnection then dragChangedConnection:Disconnect() end
        if dragEndedConnection then dragEndedConnection:Disconnect() end
    end)

    button.Activated:Connect(function()
        if moved then moved = false return end
        MatrixHubPlatformActive = not MatrixHubPlatformActive
        if MatrixHubPlatformActive then
            MatrixHub_StartPlatforms()
        else
            MatrixHub_StopPlatforms()
        end
        MatrixHub_UpdatePlatformButton()
    end)

    MatrixHubPlatformButton = button
end

Movimiento:Toggle({
    Title = "FIXED PLATFORM",
    Icon = "layers",
    Value = false,
    Callback = function(enabled)
        if enabled then
            MatrixHub_CreatePlatformButton()
        else
            MatrixHub_RemovePlatformButton()
        end
    end
})
end -- FIN DEL ÁMBITO FIXED PLATFORM

-- MATRIX HUB // BOTONES FLOTANTES
-- Botones circulares estilo HUD, conectados a las funciones originales.
do
    local UserInputService = game:GetService("UserInputService")
    local quickButtons = {}
    local quickGui = screenGui

    -- Mantiene los botones dentro del viewport, incluso al cargar posiciones antiguas.
    local function clampQuickButton(button)
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
        local width = button.AbsoluteSize.X
        local height = button.AbsoluteSize.Y
        local p = button.Position
        local x = p.X.Scale * viewport.X + p.X.Offset
        local y = p.Y.Scale * viewport.Y + p.Y.Offset
        -- Los botones usan AnchorPoint (1, 0): x representa su borde derecho.
        x = math.clamp(x, width + 10, viewport.X - 10)
        y = math.clamp(y, 10, math.max(10, viewport.Y - height - 10))
        button.Position = UDim2.fromOffset(x, y)
    end

    -- Estado visual unificado: gris apagado y verde encendido.
    local QUICK_INACTIVE = Color3.fromRGB(92, 99, 96)
    local QUICK_ACTIVE = Color3.fromRGB(0, 200, 90)

    local function makeQuickButton(id, iconText, order, accent, getter, setter)
        local button = Instance.new("TextButton")
        button.Name = "Quick_" .. id
        button.AnchorPoint = Vector2.new(1, 0)
        local savedPosition = MATRIXHUB_CONFIG.QuickButtonPositions[id]
            or { XS = 1, XO = -18, YS = 0, YO = 178 + ((order - 1) * 76) }
        button.Position = UDim2.new(savedPosition.XS, savedPosition.XO, savedPosition.YS, savedPosition.YO)
        button.Size = UDim2.fromOffset(62, 62)
        button.BackgroundColor3 = QUICK_INACTIVE
        button.BackgroundTransparency = 0
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = iconText
        button.TextColor3 = Color3.fromRGB(245, 248, 255)
        button.TextSize = id == "Fantasma" and 31 or (id == "Silent" and 27 or 34)
        button.Font = Enum.Font.GothamBold
        button.Visible = MATRIXHUB_CONFIG.ButtonVisibility[id] == true
        button.ZIndex = 60
        button.Parent = quickGui
        task.defer(function()
            if button.Parent then clampQuickButton(button) end
        end)

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = button

        local statusDot = Instance.new("Frame")
        statusDot.Name = "StateIndicator"
        statusDot.AnchorPoint = Vector2.new(0.5, 0.5)
        statusDot.Position = UDim2.new(1, -9, 0, 9)
        statusDot.Size = UDim2.fromOffset(10, 10)
        statusDot.BackgroundColor3 = Color3.fromRGB(205, 212, 207)
        statusDot.BorderSizePixel = 0
        statusDot.ZIndex = button.ZIndex + 2
        statusDot.Parent = button
        Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)
        local dotStroke = Instance.new("UIStroke")
        dotStroke.Color = Color3.fromRGB(15, 20, 17)
        dotStroke.Thickness = 1
        dotStroke.Parent = statusDot

        local gradient = Instance.new("UIGradient")
        gradient.Rotation = 135
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, QUICK_INACTIVE:Lerp(Color3.new(1, 1, 1), 0.18)),
            ColorSequenceKeypoint.new(1, QUICK_INACTIVE:Lerp(Color3.new(0, 0, 0), 0.20))
        })
        gradient.Parent = button

        local stroke = Instance.new("UIStroke")
        stroke.Name = "AccentRing"
        stroke.Color = QUICK_INACTIVE
        stroke.Thickness = 2
        stroke.Transparency = 0.22
        stroke.Parent = button

        local scale = Instance.new("UIScale")
        scale.Scale = 1
        scale.Parent = button

        local shadow = Instance.new("Frame")
        shadow.Name = "Glow_" .. id
        shadow.AnchorPoint = Vector2.new(0.5, 0.5)
        shadow.Position = UDim2.new(button.Position.X.Scale, button.Position.X.Offset - 31, button.Position.Y.Scale, button.Position.Y.Offset + 31)
        shadow.Size = UDim2.new(0, 72, 0, 72)
        shadow.BackgroundColor3 = QUICK_INACTIVE
        shadow.BackgroundTransparency = MATRIXHUB_CONFIG.GlowEnabled and 0.88 or 1
        shadow.BorderSizePixel = 0
        shadow.ZIndex = button.ZIndex - 1
        shadow.Parent = quickGui
        local shadowCorner = Instance.new("UICorner")
        shadowCorner.CornerRadius = UDim.new(1, 0)
        shadowCorner.Parent = shadow

        local dragging = false
        local dragInput
        local dragStart
        local startPosition
        local moved = false

        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragStart = input.Position
                startPosition = button.Position
                dragInput = input
            end
        end)

        button.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)

        local dragConnection
        dragConnection = UserInputService.InputChanged:Connect(function(input)
            if dragging and input == dragInput then
                local delta = input.Position - dragStart
                if math.abs(delta.X) + math.abs(delta.Y) > 7 then
                    moved = true
                end
                button.Position = UDim2.new(
                    startPosition.X.Scale, startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
                )
                clampQuickButton(button)
                shadow.Position = UDim2.new(button.Position.X.Scale, button.Position.X.Offset - 31, button.Position.Y.Scale, button.Position.Y.Offset + 31)
            end
        end)

        button.InputEnded:Connect(function(input)
            if input == dragInput or input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
                if moved then
                    clampQuickButton(button)
                    local pos = button.Position
                    shadow.Position = UDim2.new(button.Position.X.Scale, button.Position.X.Offset - 31, button.Position.Y.Scale, button.Position.Y.Offset + 31)
                    MATRIXHUB_CONFIG.QuickButtonPositions[id] = {
                        XS = button.Position.X.Scale, XO = button.Position.X.Offset,
                        YS = button.Position.Y.Scale, YO = button.Position.Y.Offset
                    }
                    SaveMatrixHubConfig()
                end
            end
        end)

        button.MouseEnter:Connect(function()
            if not dragging then
                TweenService:Create(scale, TweenInfo.new(0.12 / math.max(MATRIXHUB_CONFIG.AnimationSpeed, 0.5), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.06 }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(scale, TweenInfo.new(0.14 / math.max(MATRIXHUB_CONFIG.AnimationSpeed, 0.5), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end)

        button.Activated:Connect(function()
            if moved then
                moved = false
                return
            end
            PlayMatrixUISound("Toggle")
            TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 }):Play()
            task.delay(0.09, function()
                if scale and scale.Parent then
                    TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                end
            end)
            setter(not getter())
            refreshQuickButtons()
        end)

        quickButtons[id] = {
            Button = button,
            Getter = getter,
            Accent = accent,
            Glow = shadow,
            Stroke = stroke,
            Gradient = gradient,
            Scale = scale,
            Indicator = statusDot,
            ColorTween = nil
        }
        return button
    end

    makeQuickButton("Fantasma", "👻", 1, Color3.fromRGB(174, 105, 255),
        function() return _G.InvisActive == true end,
        setInvisibleV6)

    makeQuickButton("Silent", "S", 2, Color3.fromRGB(75, 170, 255),
        function() return silentAimManualEnabled == true or silentAimFovEnabled == true end,
        setSilentAimQuick)

    makeQuickButton("AutoShoot", "◎", 3, Color3.fromRGB(85, 235, 130),
        function() return autoShootEnabled == true or autoShootAgresivoEnabled == true or altoFireEnabled == true end,
        setAutoShootQuick)

    makeQuickButton("Fly", "✈", 4, Color3.fromRGB(80, 190, 255),
        function() return MATRIXHUB_flying == true end,
        function()
            if MATRIXHUB_KEY_ACTIONS.Fly then MATRIXHUB_KEY_ACTIONS.Fly() end
        end)

    makeQuickButton("GunSlotSpam", "2", 5, Color3.fromRGB(255, 190, 70),
        function() return _G.MATRIXHUB_SLOT2_SPAM_ENABLED == true end,
        function(enabled)
            if type(_G.MATRIXHUB_SetSlot2Spam) == "function" then
                _G.MATRIXHUB_SetSlot2Spam(enabled)
            end
        end)

    local viewportConnection
    local function reClampQuickButtons()
        for _, item in pairs(quickButtons) do
            clampQuickButton(item.Button)
            item.Glow.Position = UDim2.new(item.Button.Position.X.Scale, item.Button.Position.X.Offset - 31,
                item.Button.Position.Y.Scale, item.Button.Position.Y.Offset + 31)
        end
    end
    if workspace.CurrentCamera then
        viewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(reClampQuickButtons)
    end

    refreshQuickButtons = function()
        for _, item in pairs(quickButtons) do
            local active = item.Getter() == true
            local intensity = math.clamp(MATRIXHUB_CONFIG.AccentIntensity or 1, 0.35, 1)
            local activeColor = QUICK_ACTIVE:Lerp(Color3.fromRGB(0, 85, 40), 1 - intensity)
            local targetColor = active and activeColor or QUICK_INACTIVE
            local light = active and 0.22 or 0.16
            local dark = active and 0.24 or 0.22
            local duration = 0.18 / math.max(MATRIXHUB_CONFIG.AnimationSpeed or 1, 0.5)

            -- Transicion breve para que el cambio de estado no sea brusco.
            if item.ColorTween then item.ColorTween:Cancel() end
            item.ColorTween = TweenService:Create(item.Button, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = targetColor
            })
            item.ColorTween:Play()

            item.Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, targetColor:Lerp(Color3.new(1, 1, 1), light)),
                ColorSequenceKeypoint.new(1, targetColor:Lerp(Color3.new(0, 0, 0), dark))
            })
            item.Stroke.Color = targetColor
            item.Stroke.Transparency = active and 0 or 0.12
            item.Stroke.Thickness = active and 3.2 or 2.2
            item.Glow.BackgroundColor3 = targetColor
            item.Glow.BackgroundTransparency = (MATRIXHUB_CONFIG.GlowEnabled == false) and 1 or (active and 0.58 or 0.82)
            item.Glow.Visible = item.Button.Visible and MATRIXHUB_CONFIG.GlowEnabled ~= false
            item.Indicator.BackgroundColor3 = active and Color3.fromRGB(155, 255, 190) or Color3.fromRGB(205, 212, 207)
            item.Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end

    resetQuickButtonPositions = function()
        local defaults = {
            Fantasma = { XS = 1, XO = -18, YS = 0, YO = 178 },
            Silent = { XS = 1, XO = -18, YS = 0, YO = 254 },
            AutoShoot = { XS = 1, XO = -18, YS = 0, YO = 330 },
            Fly = { XS = 1, XO = -18, YS = 0, YO = 406 },
            GunSlotSpam = { XS = 1, XO = -18, YS = 0, YO = 482 }
        }
        for id, item in pairs(quickButtons) do
            local pos = defaults[id]
            if pos then
                item.Button.Position = UDim2.new(pos.XS, pos.XO, pos.YS, pos.YO)
                item.Glow.Position = UDim2.new(item.Button.Position.X.Scale, item.Button.Position.X.Offset - 31, item.Button.Position.Y.Scale, item.Button.Position.Y.Offset + 31)
                MATRIXHUB_CONFIG.QuickButtonPositions[id] = {
                    XS = pos.XS, XO = pos.XO, YS = pos.YS, YO = pos.YO
                }
            end
        end
        SaveMatrixHubConfig()
    end

    refreshQuickButtons()

    -- Atajos de teclado para los botones rápidos existentes.
    MATRIXHUB_KEY_ACTIONS.Fantasma = function()
        setInvisibleV6(not (_G.InvisActive == true))
        refreshQuickButtons()
    end
    MATRIXHUB_KEY_ACTIONS.Silent = function()
        setSilentAimQuick(not (silentAimManualEnabled == true or silentAimFovEnabled == true))
        refreshQuickButtons()
    end
    MATRIXHUB_KEY_ACTIONS.AutoShoot = function()
        local enabled = autoShootEnabled == true or autoShootAgresivoEnabled == true or altoFireEnabled == true
        if enabled then
            autoShootEnabled = false
            autoShootAgresivoEnabled = false
            altoFireEnabled = false
            if getgenv then getgenv().MatrixHubTargetPart = nil end
        else
            autoShootEnabled = true
        end
        refreshQuickButtons()
    end
    MATRIXHUB_RefreshKeybindSummary()

    -- Controles de visibilidad agrupados en la pestaña BOTONES.
    Botones:Section({ Title = "BOTONES FLOTANTES", Icon = "app-window", Opened = true })
    Botones:Toggle({
        Title = "MOSTRAR FANTASMA",
        Icon = "ghost",
        Value = MATRIXHUB_CONFIG.ButtonVisibility.Fantasma == true,
        Callback = function(enabled)
            quickButtons.Fantasma.Button.Visible = enabled == true
            MATRIXHUB_CONFIG.ButtonVisibility.Fantasma = enabled == true
            if refreshQuickButtons then refreshQuickButtons() end
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })
    Botones:Toggle({
        Title = "MOSTRAR SILENT",
        Icon = "crosshair",
        Value = MATRIXHUB_CONFIG.ButtonVisibility.Silent == true,
        Callback = function(enabled)
            quickButtons.Silent.Button.Visible = enabled == true
            MATRIXHUB_CONFIG.ButtonVisibility.Silent = enabled == true
            if refreshQuickButtons then refreshQuickButtons() end
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })
    Botones:Toggle({
        Title = "MOSTRAR FLY",
        Icon = "plane",
        Value = MATRIXHUB_CONFIG.ButtonVisibility.Fly == true,
        Callback = function(enabled)
            quickButtons.Fly.Button.Visible = enabled == true
            MATRIXHUB_CONFIG.ButtonVisibility.Fly = enabled == true
            if refreshQuickButtons then refreshQuickButtons() end
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })
    Botones:Toggle({
        Title = "MOSTRAR AUTO SHOOT",
        Icon = "target",
        Value = MATRIXHUB_CONFIG.ButtonVisibility.AutoShoot == true,
        Callback = function(enabled)
            quickButtons.AutoShoot.Button.Visible = enabled == true
            MATRIXHUB_CONFIG.ButtonVisibility.AutoShoot = enabled == true
            if refreshQuickButtons then refreshQuickButtons() end
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })

    Botones:Toggle({
        Title = "MOSTRAR BOTÓN SLOT 2 TÁCTIL",
        Icon = "repeat",
        Value = MATRIXHUB_CONFIG.ButtonVisibility.GunSlotSpam == true,
        Callback = function(enabled)
            quickButtons.GunSlotSpam.Button.Visible = enabled == true
            MATRIXHUB_CONFIG.ButtonVisibility.GunSlotSpam = enabled == true
            if refreshQuickButtons then refreshQuickButtons() end
            SaveMatrixHubConfig()
            PlayMatrixUISound("Toggle")
        end
    })

    -- EDITOR DE TECLAS // asignaciones para PC, conservando controles táctiles.
    Botones:Section({ Title = "MODIFICAR TECLAS // PC", Icon = "keyboard", Opened = true })
    MATRIXHUB_KEYBIND_PARAGRAPH = Botones:Paragraph({
        Title = "ASIGNACIONES ACTUALES",
        Desc = MATRIXHUB_GetKeybindSummary()
    })
    for _, actionName in ipairs({ "Menu", "Fly", "Fantasma", "Silent", "AutoShoot" }) do
        Botones:Button({
            Title = "CAMBIAR: " .. MATRIXHUB_KEY_ACTION_TITLES[actionName],
            Icon = "keyboard",
            Callback = function()
                MATRIXHUB_BeginKeybindCapture(actionName)
            end
        })
    end
    Botones:Button({
        Title = "RESTABLECER TECLAS PREDETERMINADAS",
        Icon = "rotate-ccw",
        Callback = function()
            MATRIXHUB_CONFIG.Keybinds = { Menu = "RightControl", Fly = "F", Fantasma = "Z", Silent = "X", AutoShoot = "C" }
            MATRIXHUB_KEYBIND_PENDING = nil
            SaveMatrixHubConfig()
            MATRIXHUB_RefreshKeybindSummary()
        end
    })



-- AUTO CLICKER // alterna equipar y guardar la pistola en el inventario.
    Botones:Section({ Title = "AUTO CLICKER // SLOT 2", Icon = "repeat", Opened = true })

    local MATRIXHUB_CPS_MIN = 2
    local MATRIXHUB_CPS_MAX = 15
    local MATRIXHUB_CPS_VALUE = math.clamp(
        math.floor(tonumber(MATRIXHUB_CONFIG.GunSlotSpamCPS) or 8),
        MATRIXHUB_CPS_MIN,
        MATRIXHUB_CPS_MAX
    )
    _G.MATRIXHUB_SLOT2_SPAM_ENABLED = false
    local MATRIXHUB_SLOT2_WORKER_ID = 0

    local MATRIXHUB_SLOT2_PARAGRAPH = Botones:Paragraph({
        Title = "AUTO CLICKER",
        Desc = "ESTADO: OFF\nVELOCIDAD: " .. tostring(MATRIXHUB_CPS_VALUE) .. " CPS\nAlterna equipar y guardar la pistola."
    })

    local function MATRIXHUB_IsPistolTool(tool)
        if not tool or not tool:IsA("Tool") then return false end
        if type(esPistola) == "function" then
            local ok, result = pcall(esPistola, tool)
            if ok then return result == true end
        end
        return tool:FindFirstChild("showBeam") ~= nil
    end

    local function MATRIXHUB_FindSlot2Pistol()
        local character = LocalPlayer.Character
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if MATRIXHUB_IsPistolTool(item) then return item end
            end
        end

        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, item in ipairs(backpack:GetChildren()) do
                if MATRIXHUB_IsPistolTool(item) then return item end
            end
        end
        return nil
    end

    local function MATRIXHUB_UpdateSlot2Info(message)
        local stateText = _G.MATRIXHUB_SLOT2_SPAM_ENABLED and "ON" or "OFF"
        local extra = message and ("\n" .. message) or ""
        pcall(function()
            MATRIXHUB_SLOT2_PARAGRAPH:SetDesc(
                "ESTADO: " .. stateText ..
                "\nVELOCIDAD: " .. tostring(MATRIXHUB_CPS_VALUE) .. " CPS (2-15)" ..
                "\nAlterna equipar y guardar la pistola." ..
                extra
            )
        end)
        MATRIXHUB_CONFIG.GunSlotSpamCPS = MATRIXHUB_CPS_VALUE
        SaveMatrixHubConfig()
        if refreshQuickButtons then refreshQuickButtons() end
    end

    local function MATRIXHUB_SetGunSlotSpamCPS(value)
        MATRIXHUB_CPS_VALUE = math.clamp(
            math.floor(tonumber(value) or MATRIXHUB_CPS_MIN),
            MATRIXHUB_CPS_MIN,
            MATRIXHUB_CPS_MAX
        )
        MATRIXHUB_UpdateSlot2Info()
    end

    Botones:Slider({
        Title = "VELOCIDAD AUTO CLICKER (2-15 CPS)",
        Icon = "gauge",
        Step = 1,
        Value = { Min = MATRIXHUB_CPS_MIN, Max = MATRIXHUB_CPS_MAX, Default = MATRIXHUB_CPS_VALUE },
        Callback = function(value)
            MATRIXHUB_SetGunSlotSpamCPS(value)
        end
    })

    Botones:Button({
        Title = "-  DISMINUIR CPS",
        Icon = "minus",
        Callback = function()
            MATRIXHUB_SetGunSlotSpamCPS(MATRIXHUB_CPS_VALUE - 1)
            PlayMatrixUISound("Click")
        end
    })

    Botones:Button({
        Title = "+  AUMENTAR CPS",
        Icon = "plus",
        Callback = function()
            MATRIXHUB_SetGunSlotSpamCPS(MATRIXHUB_CPS_VALUE + 1)
            PlayMatrixUISound("Click")
        end
    })

    _G.MATRIXHUB_SetSlot2Spam = function(enabled)
        enabled = enabled == true
        if enabled == (_G.MATRIXHUB_SLOT2_SPAM_ENABLED == true) then return end

        if enabled and not MATRIXHUB_FindSlot2Pistol() then
            MATRIXHUB_UpdateSlot2Info("No se encontró la pistola en el inventario.")
            warn("[Matrix Hub] Auto Slot 2: no se encontró una pistola.")
            return
        end

        _G.MATRIXHUB_SLOT2_SPAM_ENABLED = enabled
        MATRIXHUB_SLOT2_WORKER_ID += 1
        local workerId = MATRIXHUB_SLOT2_WORKER_ID

        if enabled then
            task.spawn(function()
                while _G.MATRIXHUB_SLOT2_SPAM_ENABLED and workerId == MATRIXHUB_SLOT2_WORKER_ID do
                    local character = LocalPlayer.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local pistol = MATRIXHUB_FindSlot2Pistol()

                    if not character or not humanoid then
                        task.wait(0.15)
                    elseif not pistol then
                        _G.MATRIXHUB_SLOT2_SPAM_ENABLED = false
                        MATRIXHUB_SLOT2_WORKER_ID += 1
                        warn("[Matrix Hub] Auto Slot 2 detenido: la pistola ya no está en el inventario.")
                        break
                    else
                        local ok, equipError = pcall(function()
                            if pistol.Parent == character then
                                humanoid:UnequipTools()
                            else
                                humanoid:EquipTool(pistol)
                            end
                        end)

                        if not ok then
                            _G.MATRIXHUB_SLOT2_SPAM_ENABLED = false
                            MATRIXHUB_SLOT2_WORKER_ID += 1
                            RecordMatrixHubError("AUTO SLOT 2", equipError)
                            warn("[Matrix Hub] Auto Slot 2 detenido por un error: " .. tostring(equipError))
                            break
                        end

                        local cps = math.clamp(MATRIXHUB_CPS_VALUE, MATRIXHUB_CPS_MIN, MATRIXHUB_CPS_MAX)
                        task.wait(1 / cps)
                    end
                end

                MATRIXHUB_UpdateSlot2Info()
            end)
        end

        MATRIXHUB_UpdateSlot2Info()
        PlayMatrixUISound("Toggle")
    end

    Botones:Toggle({
        Title = "AUTO CLICKER",
        Icon = "repeat",
        Value = false,
        Callback = _G.MATRIXHUB_SetSlot2Spam
    })

    MATRIXHUB_UpdateSlot2Info()





end

Movimiento:Toggle({
    Title = "FLY SPEED V1",
    Value = false,
    Callback = function(state)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local lp = Players.LocalPlayer
        local PlayerGui = lp:WaitForChild("PlayerGui")

        if not state then
            local old = PlayerGui:FindFirstChild("MATRIXHUB_FLYSPEED")
            if old then old:Destroy() end
            _G.MatrixFlyApplyTheme = nil
            if _G.FlyCon1 then _G.FlyCon1:Disconnect() _G.FlyCon1 = nil end
            if _G.FlyCon2 then _G.FlyCon2:Disconnect() _G.FlyCon2 = nil end
            if _G.FlyRainCon then _G.FlyRainCon:Disconnect() _G.FlyRainCon = nil end
            if _G.FlyPanelDragCon1 then _G.FlyPanelDragCon1:Disconnect() _G.FlyPanelDragCon1 = nil end
            if _G.FlyPanelDragCon2 then _G.FlyPanelDragCon2:Disconnect() _G.FlyPanelDragCon2 = nil end
            if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
                lp.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            return
        end

        if PlayerGui:FindFirstChild("MATRIXHUB_FLYSPEED") then
            PlayerGui:FindFirstChild("MATRIXHUB_FLYSPEED"):Destroy()
        end
        if _G.FlyCon1 then _G.FlyCon1:Disconnect() _G.FlyCon1 = nil end
        if _G.FlyCon2 then _G.FlyCon2:Disconnect() _G.FlyCon2 = nil end
        if _G.FlyRainCon then _G.FlyRainCon:Disconnect() _G.FlyRainCon = nil end
        if _G.FlyPanelDragCon1 then _G.FlyPanelDragCon1:Disconnect() _G.FlyPanelDragCon1 = nil end
        if _G.FlyPanelDragCon2 then _G.FlyPanelDragCon2:Disconnect() _G.FlyPanelDragCon2 = nil end

        local gui = Instance.new("ScreenGui")
        gui.Name = "MATRIXHUB_FLYSPEED"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 1000
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        gui.Parent = PlayerGui

        local SPEED = 0.75
        local V_SPEED = 1.1
        local mov = {W=false,A=false,S=false,D=false,Up=false,Down=false}
        local presionando = false

        local pad = Instance.new("Frame")
        pad.Name = "MATRIXHUB_FLY_PANEL"
        pad.Size = UDim2.fromOffset(190, 150)
        pad.AnchorPoint = Vector2.new(0.5, 0.5)
        pad.Position = UDim2.fromScale(0.5, 0.62)
        pad.BackgroundColor3 = Color3.fromRGB(7, 15, 12)
        pad.BackgroundTransparency = 0.04
        pad.BorderSizePixel = 0
        pad.Active = true
        pad.Draggable = false
        pad.ClipsDescendants = true
        pad.ZIndex = 1
        pad.Parent = gui

        local panelScale = Instance.new("UIScale")
        panelScale.Scale = 1
        panelScale.Parent = pad
        local panelSizeState = 1 -- 1 normal, 2 pequeño, 3 grande.
        local panelHidden = false

        local panelCorner = Instance.new("UICorner")
        panelCorner.CornerRadius = UDim.new(0, 10)
        panelCorner.Parent = pad

        local panelStroke = Instance.new("UIStroke")
        panelStroke.Color = Color3.fromRGB(0, 190, 95)
        panelStroke.Thickness = 1.4
        panelStroke.Transparency = 0.12
        panelStroke.Parent = pad

        -- Lluvia Matrix: pocas columnas, actualizadas a intervalos para no cargar cada frame.
        local rainRandom = Random.new()
        local rainLabels = {}
        for i = 1, 9 do
            local rain = Instance.new("TextLabel")
            rain.Name = "MATRIX_RAIN_" .. i
            rain.BackgroundTransparency = 1
            rain.BorderSizePixel = 0
            rain.Size = UDim2.fromOffset(17, 112)
            rain.Position = UDim2.fromOffset(rainRandom:NextInteger(4, 168), rainRandom:NextInteger(-125, 175))
            rain.Font = Enum.Font.Code
            rain.TextSize = 13
            rain.TextWrapped = true
            rain.Text = "0\n1\nM\n0\n1\n0"
            rain.TextColor3 = Color3.fromRGB(0, 220, 105)
            rain.TextTransparency = 0.82
            rain.TextYAlignment = Enum.TextYAlignment.Top
            rain.ZIndex = 1
            rain.Parent = pad
            table.insert(rainLabels, {Label = rain, Speed = rainRandom:NextNumber(22, 48)})
        end

        local headerBar = Instance.new("Frame")
        headerBar.Name = "MatrixFlyHeader"
        headerBar.Position = UDim2.fromOffset(1, 1)
        headerBar.Size = UDim2.new(1, -2, 0, 29)
        headerBar.BackgroundColor3 = Color3.fromRGB(0, 48, 28)
        headerBar.BorderSizePixel = 0
        headerBar.Active = true
        headerBar.ZIndex = 3
        headerBar.Parent = pad
        local headerCorner = Instance.new("UICorner")
        headerCorner.CornerRadius = UDim.new(0, 9)
        headerCorner.Parent = headerBar

        local headerLine = Instance.new("Frame")
        headerLine.Position = UDim2.new(0, 0, 1, -1)
        headerLine.Size = UDim2.new(1, 0, 0, 1)
        headerLine.BackgroundColor3 = Color3.fromRGB(0, 210, 105)
        headerLine.BorderSizePixel = 0
        headerLine.ZIndex = 4
        headerLine.Parent = headerBar

        local logo = Instance.new("TextLabel")
        logo.BackgroundTransparency = 1
        logo.Position = UDim2.fromOffset(9, 3)
        logo.Size = UDim2.fromOffset(20, 22)
        logo.Text = "M"
        logo.Font = Enum.Font.GothamBlack
        logo.TextSize = 16
        logo.TextColor3 = Color3.fromRGB(105, 255, 165)
        logo.ZIndex = 4
        logo.Parent = headerBar

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(31, 3)
        title.Size = UDim2.fromOffset(76, 22)
        title.Text = "FLY V1"
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(235, 255, 242)
        title.ZIndex = 4
        title.Parent = headerBar

        local anchored = true

        local sizeButton = Instance.new("TextButton")
        sizeButton.Name = "FLY_PANEL_SIZE"
        sizeButton.Position = UDim2.new(1, -82, 0, 2)
        sizeButton.Size = UDim2.fromOffset(24, 24)
        sizeButton.Text = "↕"
        sizeButton.Font = Enum.Font.GothamBold
        sizeButton.TextSize = 17
        sizeButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        sizeButton.BackgroundColor3 = Color3.fromRGB(0, 75, 43)
        sizeButton.BackgroundTransparency = 0.05
        sizeButton.AutoButtonColor = false
        sizeButton.BorderSizePixel = 0
        sizeButton.ZIndex = 5
        sizeButton.Parent = headerBar
        Instance.new("UICorner", sizeButton).CornerRadius = UDim.new(0, 6)

        local hideButton = Instance.new("TextButton")
        hideButton.Name = "FLY_PANEL_HIDE"
        hideButton.Position = UDim2.new(1, -55, 0, 2)
        hideButton.Size = UDim2.fromOffset(24, 24)
        hideButton.Text = "◉"
        hideButton.Font = Enum.Font.GothamBold
        hideButton.TextSize = 15
        hideButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        hideButton.BackgroundColor3 = Color3.fromRGB(0, 75, 43)
        hideButton.BackgroundTransparency = 0.05
        hideButton.AutoButtonColor = false
        hideButton.BorderSizePixel = 0
        hideButton.ZIndex = 5
        hideButton.Parent = headerBar
        Instance.new("UICorner", hideButton).CornerRadius = UDim.new(0, 6)

        local restoreButton = Instance.new("TextButton")
        restoreButton.Name = "FLY_PANEL_RESTORE"
        restoreButton.AnchorPoint = Vector2.new(0.5, 0.5)
        restoreButton.Position = pad.Position
        restoreButton.Size = UDim2.fromOffset(34, 34)
        restoreButton.Text = "◉"
        restoreButton.Font = Enum.Font.GothamBold
        restoreButton.TextSize = 15
        restoreButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        restoreButton.BackgroundColor3 = Color3.fromRGB(0, 75, 43)
        restoreButton.BackgroundTransparency = 0.05
        restoreButton.AutoButtonColor = false
        restoreButton.BorderSizePixel = 0
        restoreButton.Visible = false
        restoreButton.ZIndex = 10
        restoreButton.Parent = gui
        Instance.new("UICorner", restoreButton).CornerRadius = UDim.new(0, 6)

        local anchorButton = Instance.new("TextButton")
        anchorButton.Name = "FLY_PANEL_ANCHOR"
        anchorButton.Position = UDim2.new(1, -29, 0, 2)
        anchorButton.Size = UDim2.fromOffset(25, 24)
        anchorButton.Text = "📌"
        anchorButton.Font = Enum.Font.GothamBold
        anchorButton.TextSize = 15
        anchorButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        anchorButton.BackgroundColor3 = Color3.fromRGB(0, 75, 43)
        anchorButton.BackgroundTransparency = 0.05
        anchorButton.AutoButtonColor = false
        anchorButton.BorderSizePixel = 0
        anchorButton.ZIndex = 5
        anchorButton.Parent = headerBar
        Instance.new("UICorner", anchorButton).CornerRadius = UDim.new(0, 6)
        local anchorStroke = Instance.new("UIStroke")
        anchorStroke.Color = Color3.fromRGB(0, 210, 105)
        anchorStroke.Transparency = 0.3
        anchorStroke.Parent = anchorButton

        -- Arrastre protegido: el panel nunca entra en la franja de ocultación de Delta.
        local UserInputService = game:GetService("UserInputService")
        local draggingPanel = false
        local panelDragStart
        local panelStartPosition
        local panelDragInput
        local draggingRestore = false
        local restoreDragStart
        local restoreStartPosition
        local restoreDragInput
        local restoreWasDragged = false
        local function clampFlyPanel()
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
            local halfW = pad.AbsoluteSize.X * 0.5
            local halfH = pad.AbsoluteSize.Y * 0.5
            local margin = 34
            local p = pad.Position
            local x = p.X.Scale * viewport.X + p.X.Offset
            local y = p.Y.Scale * viewport.Y + p.Y.Offset
            x = math.clamp(x, halfW + margin, viewport.X - halfW - margin)
            y = math.clamp(y, halfH + margin, viewport.Y - halfH - margin)
            pad.Position = UDim2.fromOffset(x, y)
        end
        headerBar.InputBegan:Connect(function(input)
            if anchored then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingPanel = true
                panelDragStart = input.Position
                panelStartPosition = pad.Position
                panelDragInput = input
            end
        end)
        headerBar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                panelDragInput = input
            end
        end)
        restoreButton.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingRestore = true
                restoreWasDragged = false
                restoreDragStart = input.Position
                restoreStartPosition = restoreButton.Position
                restoreDragInput = input
            end
        end)
        restoreButton.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                restoreDragInput = input
            end
        end)
        _G.FlyPanelDragCon1 = UserInputService.InputChanged:Connect(function(input)
            if draggingPanel and panelDragInput and input == panelDragInput
                and panelDragStart and panelStartPosition then
                local delta = input.Position - panelDragStart
                pad.Position = UDim2.new(
                    panelStartPosition.X.Scale, panelStartPosition.X.Offset + delta.X,
                    panelStartPosition.Y.Scale, panelStartPosition.Y.Offset + delta.Y
                )
                clampFlyPanel()
            end
            if draggingRestore and restoreDragInput and input == restoreDragInput
                and restoreDragStart and restoreStartPosition then
                local delta = input.Position - restoreDragStart
                if math.abs(delta.X) + math.abs(delta.Y) > 5 then
                    restoreWasDragged = true
                end
                local camera = workspace.CurrentCamera
                local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
                local x = math.clamp(
                    restoreStartPosition.X.Offset + delta.X, 24, viewport.X - 24
                )
                local y = math.clamp(
                    restoreStartPosition.Y.Offset + delta.Y, 24, viewport.Y - 24
                )
                restoreButton.Position = UDim2.fromOffset(x, y)
            end
        end)
        _G.FlyPanelDragCon2 = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                draggingPanel = false
                panelDragInput = nil
                if draggingRestore then
                    draggingRestore = false
                    restoreDragInput = nil
                    -- Al soltarlo, el panel reaparece en esta nueva ubicación.
                    pad.Position = restoreButton.Position
                end
            end
        end)
        task.defer(clampFlyPanel)

        anchorButton.MouseButton1Click:Connect(function()
            anchored = not anchored
            anchorButton.Text = anchored and "📌" or "↔"
            anchorButton.BackgroundColor3 = anchored and Color3.fromRGB(0, 75, 43) or Color3.fromRGB(0, 115, 65)
        end)

        local panelScales = {1, 0.88, 1.08}
        local panelSizeNames = {"NORMAL", "PEQUEÑO", "GRANDE"}
        sizeButton.MouseButton1Click:Connect(function()
            panelSizeState = panelSizeState % 3 + 1
            panelScale.Scale = panelScales[panelSizeState]
            sizeButton.Text = panelSizeState == 1 and "N" or (panelSizeState == 2 and "−" or "+")
            sizeButton:SetAttribute("SizeMode", panelSizeNames[panelSizeState])
            task.defer(clampFlyPanel)
        end)

        hideButton.MouseButton1Click:Connect(function()
            -- El botón para volver queda exactamente donde estaba el panel.
            restoreButton.Position = pad.Position
            panelHidden = true
            pad.Visible = false
            restoreButton.Visible = true
        end)

        restoreButton.MouseButton1Click:Connect(function()
            if restoreWasDragged then
                restoreWasDragged = false
                return
            end
            -- Recupera el panel donde quedó el botón minimizado.
            pad.Position = restoreButton.Position
            panelHidden = false
            pad.Visible = true
            restoreButton.Visible = false
            task.defer(clampFlyPanel)
        end)

        local function makeButton(pos, size, txt, name)
            local button = Instance.new("TextButton")
            button.Name = name or "MATRIX_FLY_BUTTON"
            button.Position = pos
            button.Size = size
            button.Text = txt
            button.Font = Enum.Font.GothamBold
            button.TextSize = 21
            button.TextColor3 = Color3.fromRGB(15, 15, 15)
            button.BackgroundColor3 = Color3.fromRGB(192, 192, 192)
            button.BackgroundTransparency = 0.08
            button.AutoButtonColor = false
            button.BorderSizePixel = 0
            button.ZIndex = 4
            button.Parent = pad
            button.BorderColor3 = Color3.fromRGB(65, 65, 65)
            button.BorderSizePixel = 1
            local outline = Instance.new("UIStroke")
            outline.Color = Color3.fromRGB(255, 255, 255)
            outline.Thickness = 1
            outline.Transparency = 0
            outline.Parent = button
            return button
        end

        local up = makeButton(UDim2.fromOffset(43, 38), UDim2.fromOffset(34, 30), "▲", "FLY_FORWARD")
        local left = makeButton(UDim2.fromOffset(5, 70), UDim2.fromOffset(34, 30), "◀", "FLY_LEFT")
        local right = makeButton(UDim2.fromOffset(81, 70), UDim2.fromOffset(34, 30), "▶", "FLY_RIGHT")
        local down = makeButton(UDim2.fromOffset(43, 102), UDim2.fromOffset(34, 30), "▼", "FLY_BACK")
        -- Controles verticales representados solo con stickers, sin etiquetas.
        local upV = makeButton(UDim2.fromOffset(143, 49), UDim2.fromOffset(32, 30), "⬆️", "FLY_UP")
        upV.TextSize = 19
        local downV = makeButton(UDim2.fromOffset(143, 87), UDim2.fromOffset(32, 30), "⬇️", "FLY_DOWN")
        downV.TextSize = 19

        local function estaEnPartida()
            local rs = game:GetService("ReplicatedStorage")
            if rs:FindFirstChild("GameInProgress") or rs:FindFirstChild("InGame") then
                local v = rs:FindFirstChild("GameInProgress") or rs:FindFirstChild("InGame")
                if v and v:IsA("BoolValue") then
                    return v.Value
                end
            end
            local char = lp.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                if (char.HumanoidRootPart.Position - Vector3.new(0,10,0)).Magnitude > 150 then
                    return true
                end
            end
            return false
        end

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.IgnoreWater = true
        local function noclipPared()
            local char = lp.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            rayParams.FilterDescendantsInstances = {char}
            local dir = Vector3.new(0,0,0)
            if mov.W then dir += workspace.CurrentCamera.CFrame.LookVector end
            if mov.S then dir -= workspace.CurrentCamera.CFrame.LookVector end
            if mov.Up then dir += Vector3.new(0,1,0) end
            if mov.Down then dir += Vector3.new(0,-1,0) end
            if mov.A then dir -= workspace.CurrentCamera.CFrame.RightVector end
            if mov.D then dir += workspace.CurrentCamera.CFrame.RightVector end
            if dir.Magnitude == 0 then return end
            local ray = workspace:Raycast(hrp.Position, dir.Unit * 4, rayParams)
            if ray and ray.Instance and ray.Instance.CanCollide then
                local pared = ray.Instance
                pared.CanCollide = false
                task.delay(0.4, function()
                    pcall(function() pared.CanCollide = true end)
                end)
            end
        end

        local function conectar(button, key)
            button.MouseButton1Down:Connect(function()
                mov[key] = true
                presionando = true
            end)
            button.MouseButton1Up:Connect(function()
                mov[key] = false
                if not mov.W and not mov.A and not mov.S and not mov.D and not mov.Up and not mov.Down then
                    presionando = false
                end
            end)
            button.MouseLeave:Connect(function()
                mov[key] = false
                if not mov.W and not mov.A and not mov.S and not mov.D and not mov.Up and not mov.Down then
                    presionando = false
                end
            end)
        end

        conectar(up, "W")
        conectar(left, "A")
        conectar(right, "D")
        conectar(down, "S")
        conectar(upV, "Up")
        conectar(downV, "Down")



        local rainAccumulator = 0
        _G.FlyRainCon = RunService.RenderStepped:Connect(function(dt)
            if not pad.Parent then return end
            rainAccumulator += dt
            if rainAccumulator < 0.06 then return end
            local step = rainAccumulator
            rainAccumulator = 0
            for _, item in ipairs(rainLabels) do
                local label = item.Label
                if label and label.Parent then
                    local y = label.Position.Y.Offset + item.Speed * step
                    if y > 175 then
                        y = rainRandom:NextInteger(-125, -35)
                        label.Position = UDim2.fromOffset(rainRandom:NextInteger(4, 168), y)
                    else
                        label.Position = UDim2.fromOffset(label.Position.X.Offset, y)
                    end
                end
            end
        end)

        _G.FlyCon1 = RunService.RenderStepped:Connect(function()
            if not PlayerGui:FindFirstChild("MATRIXHUB_FLYSPEED") then return end
            -- Reforzar la visibilidad del panel y su ScreenGui.
            if gui.Parent ~= PlayerGui then gui.Parent = PlayerGui end
            gui.Enabled = true
            gui.DisplayOrder = 1000
            pad.Visible = not panelHidden
            restoreButton.Visible = panelHidden
            if not presionando then return end
            local char = lp.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            if mov.Up or mov.Down or mov.W or mov.A or mov.S or mov.D then
                hum:ChangeState(Enum.HumanoidStateType.Flying)
                hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X * 0.1, 0, hrp.AssemblyLinearVelocity.Z * 0.1)
            end
            noclipPared()
            local cam = workspace.CurrentCamera.CFrame
            local dir = Vector3.new(0,0,0)
            if mov.W then dir += Vector3.new(cam.LookVector.X,0,cam.LookVector.Z) end
            if mov.S then dir -= Vector3.new(cam.LookVector.X,0,cam.LookVector.Z) end
            if mov.A then dir -= Vector3.new(cam.RightVector.X,0,cam.RightVector.Z) end
            if mov.D then dir += Vector3.new(cam.RightVector.X,0,cam.RightVector.Z) end
            if dir.Magnitude > 0 then hrp.CFrame = hrp.CFrame + dir.Unit * SPEED end
            if mov.Up then hrp.CFrame = hrp.CFrame + Vector3.new(0, V_SPEED, 0) end
            if mov.Down then hrp.CFrame = hrp.CFrame - Vector3.new(0, V_SPEED, 0) end
        end)

        _G.FlyCon2 = RunService.Heartbeat:Connect(function()
            if not presionando then
                local char = lp.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum:GetState() == Enum.HumanoidStateType.Flying then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end
            end
        end)
    end
})


task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.15) do
        if not altoFireEnabled then continue end
        if estaEnLobby() then continue end
        if not IsInMatchStrict() then continue end
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        if not char:FindFirstChild("HumanoidRootPart") then continue end
        local origin = char:FindFirstChild("Head") and char.Head.Position or char.HumanoidRootPart.Position
        local hay = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and esEnemigoValido(p) and p.Character then
                local tp = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                if tp then
                    params.FilterDescendantsInstances = { char, p.Character }
                    if not workspace:Raycast(origin, tp.Position - origin, params) then hay = true break end
                end
            end
        end
        if hay then
            local gun = nil
            local bp = LP:FindFirstChildOfClass("Backpack")
            for _, t in ipairs(char:GetChildren()) do if esPistola(t) then gun = t break end end
            if not gun and bp then for _, t in ipairs(bp:GetChildren()) do if esPistola(t) then gun = t break end end end
            if gun and gun.Parent ~= char then pcall(function() hum:EquipTool(gun) end) end
        end
    end
end)
getgenv().MatrixHubTargetPart = nil
local oldNamecall
if hookmetamethod and getnamecallmethod and checkcaller then
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and getgenv().MatrixHubTargetPart then
            if method == "Raycast" and self == workspace then
                local target = getgenv().MatrixHubTargetPart
                if target and target.Parent then
                    local origin, direction, p3 = ...
                    if typeof(direction) == "Vector3" and direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (origin - cameraOrigin).Magnitude >= 1 then
                            local newDir = (target.Position - origin).Unit * 5000
                            return oldNamecall(self, origin, newDir, p3)
                        end
                    end
                else
                    getgenv().MatrixHubTargetPart = nil
                end
            end
        end
        return oldNamecall(self, ...)
    end)
end
task.spawn(function()
    local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (autoShootEnabled or autoShootAgresivoEnabled) and not estaEnLobby() then
            local char = LP.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local arma = char:FindFirstChildOfClass("Tool")
            if not arma or not arma:FindFirstChild("Handle") then getgenv().MatrixHubTargetPart = nil continue end
            if esCuchillo(arma) then getgenv().MatrixHubTargetPart = nil continue end
            local closestPart = nil local shortest = math.huge
            local myPos = char.HumanoidRootPart.Position local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and esEnemigoValido(p) then
                    local enemyHum = p.Character and p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        params.FilterDescendantsInstances = { char, p.Character }
                        local function Proc(part)
                            local d = (part.Position - myPos).Magnitude
                            if d < shortest then
                                if not workspace:Raycast(headPos, part.Position - headPos, params) then shortest = d closestPart = part end
                            end
                        end
                        if autoShootAgresivoEnabled then for _, part in ipairs(p.Character:GetChildren()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then Proc(part) end end
                        elseif autoShootTargetPart == "Cabeza" then local h = p.Character:FindFirstChild("Head") if h then Proc(h) end
                        elseif autoShootTargetPart == "Torso" then for _, n in ipairs({"UpperTorso","Torso","HumanoidRootPart"}) do local pt = p.Character:FindFirstChild(n) if pt then Proc(pt) end end
                        else for _, part in ipairs(p.Character:GetChildren()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then Proc(part) end end end
                    end
                end
            end
            if closestPart then getgenv().MatrixHubTargetPart = closestPart pcall(function() arma:Activate() task.delay(0.05, function() if arma.Parent == char then arma:Deactivate() end end) end) task.wait(0.2) else getgenv().MatrixHubTargetPart = nil end
        end
    end
end)
task.spawn(function()
    local params = RaycastParams.new() params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (silentAimManualEnabled or silentAimFovEnabled) and not estaEnLobby() then
            local char = LP.Character if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local closestPart = nil local shortestCenter = math.huge local shortestDist = math.huge
            local myPos = char.HumanoidRootPart.Position local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and esEnemigoValido(p) then
                    local enemyHum = p.Character and p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        local parts = {}
                        if silentAimTargetPart == "Cabeza" then local h = p.Character:FindFirstChild("Head") if h then table.insert(parts, h) end
                        elseif silentAimTargetPart == "Torso" then for _, n in ipairs({"UpperTorso","Torso","HumanoidRootPart"}) do local pt = p.Character:FindFirstChild(n) if pt then table.insert(parts, pt) end end
                        else for _, part in ipairs(p.Character:GetChildren()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then table.insert(parts, part) end end end
                        params.FilterDescendantsInstances = { char, p.Character }
                        for _, part in ipairs(parts) do
                            local dist = (part.Position - myPos).Magnitude
                            local pos2D, onScreen = camera:WorldToViewportPoint(part.Position)
                            local distToCenter = (Vector2.new(pos2D.X, pos2D.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                            local okFilter = false
                            if silentAimFovEnabled then if onScreen and distToCenter <= fovRadius and distToCenter < shortestCenter then okFilter = true end
                            elseif silentAimManualEnabled then if dist < shortestDist then okFilter = true end end
                            if okFilter then if not workspace:Raycast(headPos, part.Position - headPos, params) then if silentAimFovEnabled then shortestCenter = distToCenter closestPart = part else shortestDist = dist closestPart = part end end end
                        end
                    end
                end
            end
            if closestPart then getgenv().MatrixHubTargetPart = closestPart else if not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().MatrixHubTargetPart = nil end end
        end
    end
end)
espTools.destroyLine = function(line)
    if line then
        line.Visible = false
        line:Destroy()
    end
end


espTools.hideSquare = function(data)
    if not data then return end
    for _, key in ipairs({"BoxOutline", "Box", "NameLabel", "HealthText", "HealthBarBack", "HealthBar"}) do
        local object = data[key]
        if object then object.Visible = false end
    end
end

espTools.clearSquare = function(data)
    if not data then return end
    for _, key in ipairs({"BoxOutline", "Box", "NameLabel", "HealthText", "HealthBarBack", "HealthBar"}) do
        local object = data[key]
        if object then
            object:Destroy()
            data[key] = nil
        end
    end
end

espTools.createSquare = function(data, targetPlayer)
    if data.Box then return end

    local outline = Instance.new("Frame")
    outline.Name = "MATRIXHUB_ESP_BoxOutline_" .. targetPlayer.Name
    outline.BackgroundTransparency = 1
    outline.BorderSizePixel = 2
    outline.BorderColor3 = Color3.fromRGB(0, 0, 0)
    outline.Visible = false
    outline.ZIndex = 20
    outline.Parent = screenGui

    local box = Instance.new("Frame")
    box.Name = "MATRIXHUB_ESP_Box_" .. targetPlayer.Name
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 1
    box.BorderColor3 = espColor
    box.Visible = false
    box.ZIndex = 21
    box.Parent = screenGui

    local name = Instance.new("TextLabel")
    name.Name = "MATRIXHUB_ESP_Name_" .. targetPlayer.Name
    name.BackgroundTransparency = 1
    name.Font = Enum.Font.GothamSemibold
    name.TextSize = 13
    name.TextColor3 = Color3.fromRGB(255, 255, 255)
    name.TextStrokeTransparency = 0.25
    name.TextXAlignment = Enum.TextXAlignment.Center
    name.Text = targetPlayer.Name
    name.Visible = false
    name.ZIndex = 22
    name.Parent = screenGui

    local healthText = Instance.new("TextLabel")
    healthText.Name = "MATRIXHUB_ESP_Health_" .. targetPlayer.Name
    healthText.BackgroundTransparency = 1
    healthText.Font = Enum.Font.Gotham
    healthText.TextSize = 11
    healthText.TextColor3 = Color3.fromRGB(255, 255, 255)
    healthText.TextStrokeTransparency = 0.25
    healthText.TextXAlignment = Enum.TextXAlignment.Center
    healthText.Visible = false
    healthText.ZIndex = 22
    healthText.Parent = screenGui

    local barBack = Instance.new("Frame")
    barBack.Name = "MATRIXHUB_ESP_HealthBack_" .. targetPlayer.Name
    barBack.BorderSizePixel = 0
    barBack.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    barBack.BackgroundTransparency = 0.2
    barBack.Visible = false
    barBack.ZIndex = 22
    barBack.Parent = screenGui

    local bar = Instance.new("Frame")
    bar.Name = "MATRIXHUB_ESP_HealthBar_" .. targetPlayer.Name
    bar.BorderSizePixel = 0
    bar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    bar.Visible = false
    bar.ZIndex = 23
    bar.Parent = screenGui

    data.BoxOutline = outline
    data.Box = box
    data.NameLabel = name
    data.HealthText = healthText
    data.HealthBarBack = barBack
    data.HealthBar = bar
end

espTools.updateSquare = function(data, targetPlayer, character, humanoid, currentCamera)
    local now = os.clock()
    if data.NextSquareUpdate and now < data.NextSquareUpdate then return end
    data.NextSquareUpdate = now + (1 / 30)

    if not data.Box then
        espTools.createSquare(data, targetPlayer)
    end

    if not character or not humanoid or humanoid.Health <= 0 or humanoid.MaxHealth <= 0 then
        espTools.hideSquare(data)
        return
    end

    local ok, boxCFrame, boxSize = pcall(function()
        return character:GetBoundingBox()
    end)
    if not ok or not boxCFrame or not boxSize then
        espTools.hideSquare(data)
        return
    end

    local half = boxSize * 0.5
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local projected = 0

    for xSign = -1, 1, 2 do
        for ySign = -1, 1, 2 do
            for zSign = -1, 1, 2 do
                local corner = boxCFrame * Vector3.new(half.X * xSign, half.Y * ySign, half.Z * zSign)
                local point = currentCamera:WorldToViewportPoint(corner)
                if point.Z > 0 then
                    projected += 1
                    minX = math.min(minX, point.X)
                    minY = math.min(minY, point.Y)
                    maxX = math.max(maxX, point.X)
                    maxY = math.max(maxY, point.Y)
                end
            end
        end
    end

    if projected == 0 or maxX - minX < 2 or maxY - minY < 2 then
        espTools.hideSquare(data)
        return
    end

    local width = maxX - minX
    local height = maxY - minY
    local healthRatio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
    local barX = minX - 7

    data.BoxOutline.Position = UDim2.fromOffset(minX - 1, minY - 1)
    data.BoxOutline.Size = UDim2.fromOffset(width + 2, height + 2)
    data.BoxOutline.Visible = true

    data.Box.Position = UDim2.fromOffset(minX, minY)
    data.Box.Size = UDim2.fromOffset(width, height)
    data.Box.BorderColor3 = espColor
    data.Box.Visible = true

    data.NameLabel.Position = UDim2.fromOffset(minX - 35, minY - 19)
    data.NameLabel.Size = UDim2.fromOffset(width + 70, 17)
    data.NameLabel.Visible = true

    local healthNow = math.floor(humanoid.Health)
    local healthMax = math.floor(humanoid.MaxHealth)
    if data.LastHealthNow ~= healthNow or data.LastHealthMax ~= healthMax then
        data.HealthText.Text = string.format("%d / %d", healthNow, healthMax)
        data.LastHealthNow = healthNow
        data.LastHealthMax = healthMax
    end
    data.HealthText.Position = UDim2.fromOffset(minX - 35, maxY + 2)
    data.HealthText.Size = UDim2.fromOffset(width + 70, 15)
    data.HealthText.Visible = true

    data.HealthBarBack.Position = UDim2.fromOffset(barX, minY)
    data.HealthBarBack.Size = UDim2.fromOffset(4, height)
    data.HealthBarBack.Visible = true

    local fillHeight = height * healthRatio
    data.HealthBar.Position = UDim2.fromOffset(barX, minY + height - fillHeight)
    data.HealthBar.Size = UDim2.fromOffset(4, fillHeight)
    data.HealthBar.BackgroundColor3 = Color3.fromHSV(healthRatio * 0.33, 1, 1)
    data.HealthBar.Visible = true
end

local function cleanESP(targetPlayer)
    local data = activeESPs[targetPlayer]
    if not data then return end
    if data.Highlight then data.Highlight:Destroy() end
    espTools.clearSquare(data)
    espTools.destroyLine(data.Tracer)
    if data.SkeletonLines then
        for _, line in ipairs(data.SkeletonLines) do
            espTools.destroyLine(line)
        end
    end
    activeESPs[targetPlayer] = nil
end

espTools.createLine = function(name)
    local line = Instance.new("Frame")
    line.Name = name
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = espColor
    line.BorderSizePixel = 0
    line.Size = UDim2.fromOffset(1, 2)
    line.Visible = false
    line.ZIndex = 10
    -- Las líneas GUI van directamente al ScreenGui para que Roblox las renderice.
    line.Parent = screenGui
    return line
end

espTools.updateLine = function(line, fromPosition, toPosition, color)
    if not line then return end
    local delta = toPosition - fromPosition
    local length = delta.Magnitude
    if length < 1 then
        line.Visible = false
        return
    end
    line.BackgroundColor3 = color
    line.Position = UDim2.fromOffset((fromPosition.X + toPosition.X) * 0.5, (fromPosition.Y + toPosition.Y) * 0.5)
    line.Size = UDim2.fromOffset(length, 2)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
    line.Visible = true
end

espTools.R6Skeleton = {
    {"Head", "Torso"},
    {"Torso", "Left Arm"},
    {"Torso", "Right Arm"},
    {"Torso", "Left Leg"},
    {"Torso", "Right Leg"}
}
espTools.R15Skeleton = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"LowerTorso", "HumanoidRootPart"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"}
}

espTools.getCachedPart = function(data, character, partName)
    local parts = data.Parts
    if not parts then
        parts = {}
        data.Parts = parts
    end
    local cached = parts[partName]
    if cached and cached.Parent == character then
        return cached
    end
    local part = character:FindFirstChild(partName)
    if part and part:IsA("BasePart") then
        parts[partName] = part
        return part
    end
    parts[partName] = nil
    return nil
end

espTools.projectPart = function(part, currentCamera)
    if not part then return nil end
    local point, onScreen = currentCamera:WorldToViewportPoint(part.Position)
    if not onScreen or point.Z <= 0 then return nil end
    return Vector2.new(point.X, point.Y)
end

espTools.clearHighlight = function(data)
    if data and data.Highlight then
        data.Highlight:Destroy()
        data.Highlight = nil
    end
end

espTools.clearTracer = function(data)
    if data and data.Tracer then
        espTools.destroyLine(data.Tracer)
        data.Tracer = nil
    end
end

espTools.clearSkeleton = function(data)
    if not data or not data.SkeletonLines then return end
    for _, line in ipairs(data.SkeletonLines) do
        espTools.destroyLine(line)
    end
    data.SkeletonLines = nil
end
local function WatchServerDeath(char)
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end
        hum.Died:Connect(function() serverDeadCharacters[char] = true local p = Players:GetPlayerFromCharacter(char) if p then cleanESP(p) end end)
    end)
end
for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then if p.Character then WatchServerDeath(p.Character) end p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end) end end
Players.PlayerAdded:Connect(function(p) if p ~= LP then if p.Character then WatchServerDeath(p.Character) end p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end) end end)
Visuales:Section({ Title = "VISUAL ENGINE", Icon = "eye", Opened = true })



Visuales:Toggle({
    Title = "ESP HIGHLIGHT",
    Value = false,
    Callback = function(state)
        espEnabled = state
        for _, data in pairs(activeESPs) do
            if not state then
                espTools.clearHighlight(data)
            elseif data.Char and data.Char.Parent then
                if not data.Highlight then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "MATRIXHUB_ESP"
                    highlight.FillTransparency = 0.6
                    highlight.OutlineTransparency = 1
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.FillColor = espColor
                    highlight.OutlineColor = espColor
                    highlight.Adornee = data.Char
                    highlight.Parent = espFolder
                    data.Highlight = highlight
                end
            end
        end
    end
})
Visuales:Colorpicker({
    Title = "COLOR DEL ESP / TRACERS / SKELETON",
    Default = espColor,
    Callback = function(color)
        espColor = color
        MATRIXHUB_CONFIG.ESPVisuals.Color = {
            R = math.floor(color.R * 255 + 0.5),
            G = math.floor(color.G * 255 + 0.5),
            B = math.floor(color.B * 255 + 0.5)
        }
        SaveMatrixHubConfig()
        for _, data in pairs(activeESPs) do
            if data.Highlight then
                data.Highlight.FillColor = color
                data.Highlight.OutlineColor = color
            end
            if data.Tracer then data.Tracer.BackgroundColor3 = color end
            if data.Box then data.Box.BorderColor3 = color end
            if data.SkeletonLines then
                for _, line in ipairs(data.SkeletonLines) do
                    line.BackgroundColor3 = color
                end
            end
        end
    end
})
Visuales:Toggle({
    Title = "TRACERS",
    Value = false,
    Callback = function(state)
        espVisualState.TracersEnabled = state
        if not state then
            for _, data in pairs(activeESPs) do espTools.clearTracer(data) end
        end
    end
})
Visuales:Dropdown({
    Title = "POSICIÓN DE TRACERS",
    Values = {"CENTRO", "ABAJO", "MOUSE"},
    Value = espVisualState.TracerOrigin,
    Callback = function(value)
        espVisualState.TracerOrigin = value == "ABAJO" and "ABAJO" or (value == "MOUSE" and "MOUSE" or "CENTRO")
        MATRIXHUB_CONFIG.ESPVisuals.TracerOrigin = espVisualState.TracerOrigin
        SaveMatrixHubConfig()
    end
})
Visuales:Toggle({
    Title = "ESP CUADRADO",
    Value = false,
    Callback = function(state)
        espVisualState.SquareEnabled = state
        if not state then
            for _, data in pairs(activeESPs) do
                espTools.clearSquare(data)
            end
        end
    end
})

Visuales:Toggle({
    Title = "SKELETON ESP",
    Value = false,
    Callback = function(state)
        espVisualState.SkeletonEnabled = state
        if not state then
            for _, data in pairs(activeESPs) do espTools.clearSkeleton(data) end
        end
    end
})

-- FOV CAMERA // 0 en el slider equivale al FOV base de 70 grados.
do
    local fovEnabled = false
    local fovOffset = 0
    local originalFovByCamera = setmetatable({}, { __mode = "k" })

    local function applyMatrixFov(camera)
        if not camera or not fovEnabled then return end
        if originalFovByCamera[camera] == nil then
            originalFovByCamera[camera] = camera.FieldOfView
        end
        camera.FieldOfView = math.clamp(70 + fovOffset, 1, 120)
    end

    local function restoreMatrixFov(camera)
        if not camera then return end
        local original = originalFovByCamera[camera]
        if original ~= nil then
            camera.FieldOfView = original
            originalFovByCamera[camera] = nil
        end
    end

    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        local camera = workspace.CurrentCamera
        if fovEnabled then applyMatrixFov(camera) end
    end)

    Visuales:Toggle({
        Title = "FOV CAMERA",
        Value = false,
        Callback = function(enabled)
            fovEnabled = enabled == true
            local camera = workspace.CurrentCamera
            if fovEnabled then
                applyMatrixFov(camera)
            else
                for savedCamera in pairs(originalFovByCamera) do
                    restoreMatrixFov(savedCamera)
                end
            end
        end
    })

    Visuales:Slider({
        Title = "AUMENTO DE FOV (0 = 70°)",
        Step = 1,
        Value = { Min = 0, Max = 50, Default = 0 },
        Callback = function(value)
            fovOffset = math.clamp(math.floor(tonumber(value) or 0), 0, 50)
            if fovEnabled then applyMatrixFov(workspace.CurrentCamera) end
        end
    })
end

-- MATRIX RIPPLE // indicador visual del punto tocado. No modifica entradas ni camara.
do
    local RippleInputService = game:GetService("UserInputService")
    local RippleGuiName = "MATRIXHUB_TOUCH_RIPPLE"
    local RippleGuiOld = PlayerGui:FindFirstChild(RippleGuiName)
    if RippleGuiOld then RippleGuiOld:Destroy() end

    -- Desconecta el listener de una ejecucion anterior del hub, si existe.
    local RippleEnv = (type(getgenv) == "function" and getgenv()) or _G
    if RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION then
        pcall(function() RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION:Disconnect() end)
        RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION = nil
    end

    local RippleGui = Instance.new("ScreenGui")
    RippleGui.Name = RippleGuiName
    RippleGui.ResetOnSpawn = false
    -- InputObject.Position ya usa coordenadas con el inset de GUI aplicado.
    -- Mantener IgnoreGuiInset=false hace que ScreenGui use el mismo origen.
    RippleGui.IgnoreGuiInset = false
    RippleGui.DisplayOrder = 1200
    RippleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    RippleGui.Enabled = false
    RippleGui.Parent = PlayerGui

    local RippleEnabled = false
    local RippleConnection = nil
    local ActiveRippleCount = 0
    local MAX_ACTIVE_RIPPLES = 14

    -- Replica el chequeo geometrico usado por el controlador de camara de Roblox:
    -- los toques iniciados dentro de DynamicThumbstickFrame no generan el efecto.
    local function IsTouchOnMobileJoystick(position)
        local touchGui = PlayerGui:FindFirstChild("TouchGui")
        local touchFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
        if not touchGui or not touchGui.Enabled or not touchFrame then
            return false
        end

        local stickFrame = touchFrame:FindFirstChild("DynamicThumbstickFrame")
            or touchFrame:FindFirstChild("ThumbstickFrame")
        if not stickFrame or not stickFrame:IsA("GuiObject") then
            return false
        end

        local topLeft = stickFrame.AbsolutePosition
        local bottomRight = topLeft + stickFrame.AbsoluteSize
        return position.X >= topLeft.X
            and position.Y >= topLeft.Y
            and position.X <= bottomRight.X
            and position.Y <= bottomRight.Y
    end

    local function CreateMatrixRipple(position)
        if ActiveRippleCount >= MAX_ACTIVE_RIPPLES then return end
        ActiveRippleCount += 1

        local ripple = Instance.new("Frame")
        ripple.Name = "MatrixRipple"
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.Position = UDim2.fromOffset(position.X, position.Y)
        ripple.Size = UDim2.fromOffset(12, 12)
        ripple.BackgroundTransparency = 1
        ripple.BorderSizePixel = 0
        ripple.Active = false
        ripple.Selectable = false
        ripple.ZIndex = 20
        ripple.Parent = RippleGui

        local round = Instance.new("UICorner")
        round.CornerRadius = UDim.new(1, 0)
        round.Parent = ripple

        local outline = Instance.new("UIStroke")
        outline.Color = Color3.fromRGB(0, 255, 125)
        outline.Thickness = 2.5
        outline.Transparency = 0.08
        outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outline.Parent = ripple

        local centerDot = Instance.new("Frame")
        centerDot.Name = "CenterDot"
        centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
        centerDot.Position = UDim2.fromScale(0.5, 0.5)
        centerDot.Size = UDim2.fromOffset(4, 4)
        centerDot.BackgroundColor3 = Color3.fromRGB(120, 255, 180)
        centerDot.BorderSizePixel = 0
        centerDot.Active = false
        centerDot.Selectable = false
        centerDot.ZIndex = 21
        centerDot.Parent = ripple

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = centerDot

        -- Efecto más inmediato: el aro empieza a expandirse en cuanto aparece.
        local expandInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(ripple, expandInfo, {
            Size = UDim2.fromOffset(54, 54)
        }):Play()
        TweenService:Create(outline, expandInfo, {
            Transparency = 1,
            Thickness = 1
        }):Play()
        TweenService:Create(centerDot, expandInfo, {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(2, 2)
        }):Play()

        task.delay(0.39, function()
            if ripple and ripple.Parent then ripple:Destroy() end
            ActiveRippleCount = math.max(0, ActiveRippleCount - 1)
        end)
    end

    local function SetMatrixRippleEnabled(enabled)
        RippleEnabled = enabled == true
        RippleGui.Enabled = RippleEnabled

        if RippleConnection then
            RippleConnection:Disconnect()
            RippleConnection = nil
        end
        if RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION then
            RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION = nil
        end

        if not RippleEnabled then
            for _, child in ipairs(RippleGui:GetChildren()) do
                child:Destroy()
            end
            ActiveRippleCount = 0
            return
        end

        -- TouchStarted recibe directamente el inicio de cada toque.
        -- No filtramos gameProcessed para poder mostrar toques sobre botones del juego;
        -- únicamente excluimos el joystick móvil.
        RippleConnection = RippleInputService.TouchStarted:Connect(function(input, gameProcessed)
            if not RippleEnabled then return end
            local position = Vector2.new(input.Position.X, input.Position.Y)
            if IsTouchOnMobileJoystick(position) then return end
            CreateMatrixRipple(position)
        end)
        RippleEnv.MATRIXHUB_TOUCH_RIPPLE_CONNECTION = RippleConnection
    end

    Visuales:Section({ Title = "TOUCH EFFECTS", Icon = "mouse-pointer-2", Opened = true })
    Visuales:Toggle({
        Title = "MATRIX RIPPLE",
        Icon = "target",
        Value = false,
        Callback = SetMatrixRippleEnabled
    })
end

task.spawn(function()
    while task.wait(0.2) do
        local anyVisualESP = espEnabled or espVisualState.TracersEnabled or espVisualState.SkeletonEnabled or espVisualState.SquareEnabled
        if anyVisualESP and IsInMatchStrict() then
            local myChar = LP.Character
            local myHead = myChar and myChar:FindFirstChild("Head")
            local myPos = myHead and myHead.Position
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local char = p.Character
                    local dead = char and serverDeadCharacters[char] == true
                    local head = char and char:FindFirstChild("Head")
                    if char and not dead and head and esEnemigoValido(p) then
                        local dist = myPos and (head.Position - myPos).Magnitude or 0
                        if dist <= MAX_ESP_DISTANCE then
                            local data = activeESPs[p]
                            if data and data.Char ~= char then
                                cleanESP(p)
                                data = nil
                            end
                            if not data then
                                data = {
                                    Char = char,
                                    Parts = {},
                                    Humanoid = char:FindFirstChildOfClass("Humanoid")
                                }
                                activeESPs[p] = data
                            end

                            if espEnabled then
                                if not data.Highlight then
                                    local highlight = Instance.new("Highlight")
                                    highlight.Name = p.Name .. "MATRIXHUB"
                                    highlight.FillTransparency = 0.6
                                    highlight.OutlineTransparency = 1
                                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                    highlight.FillColor = espColor
                                    highlight.OutlineColor = espColor
                                    highlight.Adornee = char
                                    highlight.Parent = espFolder
                                    data.Highlight = highlight
                                end
                            else
                                espTools.clearHighlight(data)
                            end
                        else
                            cleanESP(p)
                        end
                    else
                        cleanESP(p)
                    end
                end
            end
        else
            for _, p in ipairs(Players:GetPlayers()) do cleanESP(p) end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not (espVisualState.TracersEnabled or espVisualState.SkeletonEnabled or espVisualState.SquareEnabled) then return end
    local currentCamera = workspace.CurrentCamera
    if not currentCamera then return end
    local viewport = currentCamera.ViewportSize
    local tracerOrigin = espVisualState.TracerOrigin == "ABAJO" and Vector2.new(viewport.X * 0.5, viewport.Y - 4) or (espVisualState.TracerOrigin == "MOUSE" and game:GetService("UserInputService"):GetMouseLocation() or Vector2.new(viewport.X * 0.5, viewport.Y * 0.5))

    for targetPlayer, data in pairs(activeESPs) do
        local char = data.Char
        if not char or not char.Parent then
            cleanESP(targetPlayer)
        else
            if espVisualState.TracersEnabled then
                if not data.Tracer then
                    data.Tracer = espTools.createLine("MATRIXHUB_Tracer_" .. targetPlayer.Name)
                end
                local root = espTools.getCachedPart(data, char, "HumanoidRootPart") or espTools.getCachedPart(data, char, "Head")
                local targetPoint = espTools.projectPart(root, currentCamera)
                if targetPoint then
                    espTools.updateLine(data.Tracer, tracerOrigin, targetPoint, espColor)
                else
                    data.Tracer.Visible = false
                end
            else
                espTools.clearTracer(data)
            end

            if espVisualState.SkeletonEnabled then
                local isR15 = espTools.getCachedPart(data, char, "UpperTorso") ~= nil
                local links = isR15 and espTools.R15Skeleton or espTools.R6Skeleton
                if not data.SkeletonLines then data.SkeletonLines = {} end

                for index, link in ipairs(links) do
                    local line = data.SkeletonLines[index]
                    if not line then
                        line = espTools.createLine("MATRIXHUB_Skeleton_" .. targetPlayer.Name .. "_" .. index)
                        data.SkeletonLines[index] = line
                    end
                    local partA = espTools.getCachedPart(data, char, link[1])
                    local partB = espTools.getCachedPart(data, char, link[2])
                    local pointA = espTools.projectPart(partA, currentCamera)
                    local pointB = espTools.projectPart(partB, currentCamera)
                    if pointA and pointB then
                        espTools.updateLine(line, pointA, pointB, espColor)
                    else
                        line.Visible = false
                    end
                end

                for index = #links + 1, #data.SkeletonLines do
                    if data.SkeletonLines[index] then
                        espTools.destroyLine(data.SkeletonLines[index])
                        data.SkeletonLines[index] = nil
                    end
                end
            else
                espTools.clearSkeleton(data)
            end

            if espVisualState.SquareEnabled then
                local humanoid = data.Humanoid
                if not humanoid or humanoid.Parent ~= char then
                    humanoid = char:FindFirstChildOfClass("Humanoid")
                    data.Humanoid = humanoid
                end
                espTools.updateSquare(data, targetPlayer, char, humanoid, currentCamera)
            else
                espTools.clearSquare(data)
            end
        end
    end
end)
local FOVCircle = nil
if Drawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    FOVCircle.Radius = fovRadius
    FOVCircle.Filled = false
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Visible = false
    FOVCircle.Thickness = 1
end
RunService.RenderStepped:Connect(function()
    if fovVisiblePreference and FOVCircle then
        FOVCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
        FOVCircle.Radius = fovRadius
        FOVCircle.Visible = true
        if silentAimFovEnabled and getgenv().MatrixHubTargetPart then FOVCircle.Color = Color3.fromRGB(0, 255, 0) else FOVCircle.Color = Color3.fromRGB(255, 255, 255) end
    elseif FOVCircle then
        FOVCircle.Visible = false
    end
end)
Players.PlayerRemoving:Connect(function(p) cleanESP(p) end)
local AllPacks = {
    Tieso = {
        walk = "rbxassetid://98277462212808",
        run = "rbxassetid://98277462212808"
    },
    Astronaut = { idle1= "rbxassetid://891621366", idle2="rbxassetid://891633237", walk="rbxassetid://891667138", run="rbxassetid://891636393", jump="rbxassetid://891627522", fall="rbxassetid://891617961" },
    Bubbly = { idle1="rbxassetid://910004836", idle2="rbxassetid://910009958", walk="rbxassetid://910034870", run="rbxassetid://910025107", jump="rbxassetid://910016857", fall="rbxassetid://910001910" },
    Cartoony = { idle1="rbxassetid://742637544", idle2="rbxassetid://742638445", walk="rbxassetid://742640026", run="rbxassetid://742638842", jump="rbxassetid://742637942", fall="rbxassetid://742637151" },
    Elder = { idle1="rbxassetid://845397899", idle2="rbxassetid://845400520", walk="rbxassetid://845403856", run="rbxassetid://845386501", jump="rbxassetid://845398858", fall="rbxassetid://845396048" },
    Knight = { idle1="rbxassetid://657595757", idle2="rbxassetid://657568135", walk="rbxassetid://657552124", run="rbxassetid://657564596", jump="rbxassetid://658409194", fall="rbxassetid://657600338" },
    Ninja = { idle1="rbxassetid://656117400", idle2="rbxassetid://656118341", walk="rbxassetid://656121766", run="rbxassetid://656118852", jump="rbxassetid://656117878", fall="rbxassetid://656115606" },
    Pirate = { idle1="rbxassetid://750781874", idle2="rbxassetid://750782770", walk="rbxassetid://750785693", run="rbxassetid://750783738", jump="rbxassetid://750782230", fall="rbxassetid://750780242" },
    Robot = { idle1="rbxassetid://616088211", idle2="rbxassetid://616089559", walk="rbxassetid://616095330", run="rbxassetid://616091570", jump="rbxassetid://616090535", fall="rbxassetid://616087089" },
    Stylish = { idle1="rbxassetid://616136790", idle2="rbxassetid://616138447", walk="rbxassetid://616146177", run="rbxassetid://616140816", jump="rbxassetid://616139451", fall="rbxassetid://616134815" },
    SuperHero = { idle1="rbxassetid://616111295", idle2="rbxassetid://616113536", walk="rbxassetid://616122287", run="rbxassetid://616117076", jump="rbxassetid://616115533", fall="rbxassetid://616108001" },
    Zombie = { idle1="rbxassetid://616158929", idle2="rbxassetid://616160636", walk="rbxassetid://616168032", run="rbxassetid://616163682", jump="rbxassetid://616161997", fall="rbxassetid://616157476" },
    Confident = { idle1="rbxassetid://1069977950", idle2="rbxassetid://1069987858", walk="rbxassetid://1070017263", run="rbxassetid://1070001516", jump="rbxassetid://1069984524", fall="rbxassetid://1069973677" },
    Levitation = {
        idle1="rbxassetid://616006778", idle2="rbxassetid://616008087",
        walk="rbxassetid://616013216", run="rbxassetid://616010382",
        jump="rbxassetid://616008936", fall="rbxassetid://616005863",
        swim="rbxassetid://616011509", swimIdle="rbxassetid://616012453",
        climb="rbxassetid://616003713"
    },
    Mage = {
        idle1="rbxassetid://707742142", idle2="rbxassetid://707855907",
        walk="rbxassetid://707897309", run="rbxassetid://707861613",
        jump="rbxassetid://707853694", fall="rbxassetid://707829716",
        swim="rbxassetid://707876443", swimIdle="rbxassetid://707894699",
        climb="rbxassetid://707826056"
    },
    Vampire = {
        idle1="rbxassetid://1083445855", idle2="rbxassetid://1083450166",
        walk="rbxassetid://1083473930", run="rbxassetid://1083462077",
        jump="rbxassetid://1083455352", fall="rbxassetid://1083443587",
        swim="rbxassetid://1083464683", swimIdle="rbxassetid://1083467779",
        climb="rbxassetid://1083439238"
    },
    Werewolf = {
        idle1="rbxassetid://1083195517", idle2="rbxassetid://1083214717",
        walk="rbxassetid://1083178339", run="rbxassetid://1083216690",
        jump="rbxassetid://1083218792", fall="rbxassetid://1083189019",
        swim="rbxassetid://1083222527", swimIdle="rbxassetid://1083225406",
        climb="rbxassetid://1083182000"
    },
    Oldschool = {
        idle1="rbxassetid://5319922112", idle2="rbxassetid://5319922112",
        walk="rbxassetid://5319909330", run="rbxassetid://5319900634",
        jump="rbxassetid://5319917561", fall="rbxassetid://5319914476",
        swim="rbxassetid://5319927054", swimIdle="rbxassetid://5319927054",
        climb="rbxassetid://5319931619"
    },
}
local PackNames = {"Ninguno"} for name in pairs(AllPacks) do table.insert(PackNames, name) end table.sort(PackNames)
local SelectedPack = "Ninguno"

-- Los valores originales se guardan por personaje antes de aplicar cualquier paquete.
-- La tabla débil permite que los personajes anteriores se liberen de memoria.
local AnimationNodes = {
    {Parent = "idle", Child = "Animation1", Key = "idle1"},
    {Parent = "idle", Child = "Animation2", Key = "idle2"},
    {Parent = "walk", Child = "WalkAnim", Key = "walk"},
    {Parent = "run", Child = "RunAnim", Key = "run"},
    {Parent = "jump", Child = "JumpAnim", Key = "jump"},
    {Parent = "fall", Child = "FallAnim", Key = "fall"},
    {Parent = "swim", Child = "Swim", Key = "swim"},
    {Parent = "swimidle", Child = "SwimIdle", Key = "swimIdle"},
    {Parent = "climb", Child = "ClimbAnim", Key = "climb"},
}
local OriginalAnimationIds = setmetatable({}, {__mode = "k"})

local function getAnimationObject(animate, node)
    local folder = animate and animate:FindFirstChild(node.Parent)
    local animation = folder and folder:FindFirstChild(node.Child)
    if animation and animation:IsA("Animation") then
        return animation
    end
    return nil
end

local function captureDefaultAnimationIds(char)
    if not char then return false end
    if OriginalAnimationIds[char] then return true end

    local animate = char:FindFirstChild("Animate") or char:WaitForChild("Animate", 8)
    if not animate then return false end

    local snapshot = {}
    for _, node in ipairs(AnimationNodes) do
        local animation = getAnimationObject(animate, node)
        if animation then
            snapshot[node.Key] = animation.AnimationId
        end
    end

    if next(snapshot) then
        OriginalAnimationIds[char] = snapshot
        return true
    end
    return false
end

local function stopCharacterAnimationTracks(hum)
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator and hum then
        animator = Instance.new("Animator")
        animator.Parent = hum
    end
    if not animator then return end

    local ok, tracks = pcall(function()
        return animator:GetPlayingAnimationTracks()
    end)
    if ok and tracks then
        for _, track in ipairs(tracks) do
            pcall(function()
                track:Stop(0.12)
            end)
        end
    end
end

local function ApplyAnims(ids)
    local char = LP.Character
    if not char then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local animate = char:FindFirstChild("Animate") or char:WaitForChild("Animate", 5)
    if not hum or not animate then
        warn("Matrix Hub: no se encontró Humanoid o Animate para aplicar el paquete.")
        return false
    end

    -- Captura los IDs originales solo la primera vez para no guardar un paquete encima de otro.
    captureDefaultAnimationIds(char)

    animate.Enabled = false
    for _, node in ipairs(AnimationNodes) do
        local animation = getAnimationObject(animate, node)
        local newId = ids and ids[node.Key]
        -- En el mezclador, Ninguno recupera el valor original de esa categoría;
        -- nunca se escribe rbxassetid://0 porque deja esa pista sin animación.
        if newId == nil or newId == "" or newId == "rbxassetid://0" then
            local defaults = OriginalAnimationIds[char]
            newId = defaults and defaults[node.Key]
        end
        if animation and type(newId) == "string" and newId ~= "" and newId ~= "rbxassetid://0" then
            animation.AnimationId = newId
        end
    end

    stopCharacterAnimationTracks(hum)
    task.wait(0.08)

    if LP.Character ~= char or not animate.Parent then
        return false
    end
    animate.Enabled = true
    if hum.Health > 0 then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end
    return true
end

local function RestoreDefaultAnims()
    local char = LP.Character
    if not char then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local animate = char:FindFirstChild("Animate") or char:WaitForChild("Animate", 5)
    if not hum or not animate then
        warn("Matrix Hub: no se encontró Animate. Si se eliminó con una versión anterior, reaparece al renacer el personaje.")
        return false
    end

    if not OriginalAnimationIds[char] then
        captureDefaultAnimationIds(char)
    end
    local snapshot = OriginalAnimationIds[char]
    if not snapshot then
        warn("Matrix Hub: no fue posible obtener las animaciones originales de este personaje.")
        return false
    end

    SelectedPack = "Ninguno"

    -- Se restauran los IDs guardados. Nunca se destruye el LocalScript Animate.
    animate.Enabled = false
    for _, node in ipairs(AnimationNodes) do
        local animation = getAnimationObject(animate, node)
        local originalId = snapshot[node.Key]
        if animation and type(originalId) == "string" and originalId ~= "" then
            animation.AnimationId = originalId
        end
    end

    stopCharacterAnimationTracks(hum)
    task.wait(0.08)

    if LP.Character ~= char or not animate.Parent then
        return false
    end
    animate.Enabled = true

    if hum.Health > 0 then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
        task.wait(0.05)
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end
    return true
end

-- Guarda los valores base del personaje que ya está cargado.
if LP.Character then
    task.spawn(captureDefaultAnimationIds, LP.Character)
end


do -- MATRIXHUB_FAKE_AVATAR // SOLO FAKE HEADLESS
local MATRIXHUB_FAKE_AVATAR = {
    Headless = false,
    HeadOriginals = setmetatable({}, { __mode = "k" })
}

local function MATRIXHUB_SaveAndHidePart(part)
    if not part or not part:IsA("BasePart") then return end
    if MATRIXHUB_FAKE_AVATAR.HeadOriginals[part] == nil then
        MATRIXHUB_FAKE_AVATAR.HeadOriginals[part] = part.LocalTransparencyModifier
    end
    part.LocalTransparencyModifier = 1
end

local function MATRIXHUB_ApplyFakeHeadless(character)
    if not character then return end
    local head = character:FindFirstChild("Head")
    if not head then return end
    MATRIXHUB_SaveAndHidePart(head)
    for _, object in ipairs(head:GetDescendants()) do
        if object:IsA("Decal") or object:IsA("Texture") then
            if MATRIXHUB_FAKE_AVATAR.HeadOriginals[object] == nil then
                MATRIXHUB_FAKE_AVATAR.HeadOriginals[object] = object.Transparency
            end
            object.Transparency = 1
        end
    end
end

local function MATRIXHUB_RestoreFakeHeadless()
    for object, original in pairs(MATRIXHUB_FAKE_AVATAR.HeadOriginals) do
        if object and object.Parent then
            pcall(function()
                if object:IsA("BasePart") then
                    object.LocalTransparencyModifier = original
                elseif object:IsA("Decal") or object:IsA("Texture") then
                    object.Transparency = original
                end
            end)
        end
        MATRIXHUB_FAKE_AVATAR.HeadOriginals[object] = nil
    end
end

local function MATRIXHUB_SetFakeHeadless(enabled)
    MATRIXHUB_FAKE_AVATAR.Headless = enabled == true
    if MATRIXHUB_FAKE_AVATAR.Headless then
        MATRIXHUB_ApplyFakeHeadless(LP.Character)
    else
        MATRIXHUB_RestoreFakeHeadless()
    end
end

Animaciones:Section({ Title = "APARIENCIA FALSA // LOCAL", Icon = "user-round", Opened = true })
Animaciones:Toggle({
    Title = "FAKE HEADLESS",
    Icon = "eye-off",
    Value = false,
    Callback = MATRIXHUB_SetFakeHeadless
})

LP.CharacterAdded:Connect(function(character)
    task.defer(function()
        character:WaitForChild("Head", 10)
        if LP.Character == character and MATRIXHUB_FAKE_AVATAR.Headless then
            MATRIXHUB_ApplyFakeHeadless(character)
        end
    end)
end)
end -- FIN DEL ÁMBITO FAKE AVATAR

do -- MATRIXHUB_KORBLOX_VISUAL // COSMÉTICO LOCAL
    local KorbloxEnabled = false
    local savedLimbTransparency = setmetatable({}, { __mode = "k" })
    local assetName = "MATRIXHUB_KORBLOX_RIGHT_LEG"

    local function restoreKorblox()
        local character = LP.Character
        if character then
            local oldAsset = character:FindFirstChild(assetName)
            if oldAsset then oldAsset:Destroy() end
        end
        for limb, original in pairs(savedLimbTransparency) do
            if limb and limb.Parent then
                pcall(function() limb.Transparency = original end)
            end
            savedLimbTransparency[limb] = nil
        end
    end

    local function applyKorblox()
        if not KorbloxEnabled then return false end
        local character = LP.Character
        if not character then return false end

        local targetPart = character:FindFirstChild("RightUpperLeg")
            or character:WaitForChild("RightUpperLeg", 5)
        if not targetPart then return false end

        local existing = character:FindFirstChild(assetName)
        if existing then existing:Destroy() end

        for _, partName in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
            local limb = character:FindFirstChild(partName)
            if limb and limb:IsA("BasePart") then
                if savedLimbTransparency[limb] == nil then
                    savedLimbTransparency[limb] = limb.Transparency
                end
                limb.Transparency = 1
            end
        end

        local ok, objects = pcall(function()
            return game:GetObjects("rbxassetid://139607718")
        end)
        if not ok or type(objects) ~= "table" or not objects[1] then
            warn("Matrix Hub: no se pudo cargar el recurso visual de Korblox.")
            return false
        end

        local asset = objects[1]
        asset.Name = assetName
        local mesh = asset:IsA("BasePart") and asset or asset:FindFirstChildWhichIsA("BasePart", true)
        if not mesh then
            asset:Destroy()
            return false
        end

        mesh.Anchored = false
        mesh.CanCollide = false
        mesh.Massless = true
        mesh.CFrame = targetPart.CFrame
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = targetPart
        weld.Part1 = mesh
        weld.Parent = mesh
        asset.Parent = character
        return true
    end

    local function setKorblox(enabled)
        KorbloxEnabled = enabled == true
        if KorbloxEnabled then
            if not applyKorblox() then
                task.delay(0.25, function()
                    if KorbloxEnabled then applyKorblox() end
                end)
            end
        else
            restoreKorblox()
        end
    end

    Animaciones:Toggle({
        Title = "KORBLOX VISUAL",
        Icon = "footprints",
        Value = false,
        Callback = setKorblox
    })

    LP.CharacterAdded:Connect(function(character)
        task.defer(function()
            character:WaitForChild("RightUpperLeg", 10)
            if LP.Character == character and KorbloxEnabled then
                applyKorblox()
            end
        end)
    end)
end -- FIN KORBLOX VISUAL

Animaciones:Section({ Title = "Paquetes Completos", Icon = "package" })
Animaciones:Dropdown({ Title = "Elegir Paquete", Values = PackNames, Value = "Ninguno", Callback = function(v) SelectedPack = v end })
Animaciones:Button({ Title = "Aplicar Paquete Completo", Icon = "sparkles", Callback = function()
    if SelectedPack ~= "Ninguno" and AllPacks[SelectedPack] then
        task.spawn(ApplyAnims, AllPacks[SelectedPack])
    end
end })
Animaciones:Button({ Title = "Restaurar Default", Icon = "rotate-ccw", Callback = function()
    task.spawn(RestoreDefaultAnims)
end })
Animaciones:Section({ Title = "Mezclador de Animaciones", Icon = "layers" })
local Mix = { Reposo="Ninguno", Caminar="Ninguno", Correr="Ninguno", Saltar="Ninguno", Caer="Ninguno", Nadar="Ninguno", Escalar="Ninguno" }
Animaciones:Dropdown({ Title = "Reposo", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Reposo = v end })
Animaciones:Dropdown({ Title = "Caminar", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Caminar = v end })
Animaciones:Dropdown({ Title = "Correr", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Correr = v end })
Animaciones:Dropdown({ Title = "Saltar", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Saltar = v end })
Animaciones:Dropdown({ Title = "Caer", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Caer = v end })
Animaciones:Dropdown({ Title = "Nadar", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Nadar = v end })
Animaciones:Dropdown({ Title = "Escalar", Values = PackNames, Value = "Ninguno", Callback = function(v) Mix.Escalar = v end })
Animaciones:Button({ Title = "Combinar y Aplicar", Icon = "sparkles", Callback = function()
    local final = {
        idle1 = AllPacks[Mix.Reposo] and AllPacks[Mix.Reposo].idle1 or "rbxassetid://0",
        idle2 = AllPacks[Mix.Reposo] and AllPacks[Mix.Reposo].idle2 or "rbxassetid://0",
        walk = AllPacks[Mix.Caminar] and AllPacks[Mix.Caminar].walk or "rbxassetid://0",
        run = AllPacks[Mix.Correr] and AllPacks[Mix.Correr].run or "rbxassetid://0",
        jump = AllPacks[Mix.Saltar] and AllPacks[Mix.Saltar].jump or "rbxassetid://0",
        fall = AllPacks[Mix.Caer] and AllPacks[Mix.Caer].fall or "rbxassetid://0",
        swim = AllPacks[Mix.Nadar] and AllPacks[Mix.Nadar].swim or "rbxassetid://0",
        swimIdle = AllPacks[Mix.Nadar] and AllPacks[Mix.Nadar].swimIdle or "rbxassetid://0",
        climb = AllPacks[Mix.Escalar] and AllPacks[Mix.Escalar].climb or "rbxassetid://0",
    }
    ApplyAnims(final)
end })
LP.CharacterAdded:Connect(function(char)
    task.spawn(function()
        local animate = char:WaitForChild("Animate", 10)
        if not animate then return end
        captureDefaultAnimationIds(char)
        if SelectedPack ~= "Ninguno" and AllPacks[SelectedPack] then
            task.wait(0.3)
            if LP.Character == char then
                ApplyAnims(AllPacks[SelectedPack])
            end
        end
    end)
end)

local Players01 = game:GetService("Players")
local ContentProvider01 = game:GetService("ContentProvider")
local RunService01 = game:GetService("RunService")
local LocalPlayer01 = Players01.LocalPlayer
local SHELL_NAME_MATRIXHUB = "MATRIXHUB_Shell"
local env01 = (getgenv and getgenv()) or _G
if env01.MatrixHubAvatarCleanup then pcall(env01.MatrixHubAvatarCleanup) end
local function withTimeout01(secs, fn)
    local res,done=nil,false
    task.spawn(function() local ok,r=pcall(fn) if ok then res=r end done=true end)
    local t0=os.clock() while not done and os.clock()-t0<secs do task.wait(0.05) end
    return res
end
local function preload01(model)
    local list={} for _,d in ipairs(model:GetDescendants()) do if d:IsA("MeshPart") or d:IsA("SpecialMesh") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then list[#list+1]=d end end if #list==0 then return end withTimeout01(15,function() ContentProvider01:PreloadAsync(list) end)
end
local LEG_NAMES_MATRIXHUB={LeftFoot=true,RightFoot=true,LeftLowerLeg=true,RightLowerLeg=true,["Left Leg"]=true,["Right Leg"]=true}
local State01={template=nil,desc=nil,shell=nil,sRoot=nil,shellParts={},char=nil,conns={},hidden={},pairList={},offset=CFrame.new(),fp=false,lastScan=0,sAnimator=nil,mirror={},animActive=false,c0Dirty=false}
local Build01={} local BuildOrder01={} local MAX_BUILDS_01=4
local function loadAsset01(id) local obj local ok=pcall(function() obj=game:GetObjects("rbxassetid://"..id)[1] end) if ok and obj then return obj end ok=pcall(function() obj=game:GetService("InsertService"):LoadAsset(id) end) if ok and obj then return obj end end
local function findClass01(obj,class) if not obj then return nil end if obj:IsA(class) then return obj end return obj:FindFirstChildWhichIsA(class,true) end
local function buildFromAssets01(desc) local model=Instance.new("Model") model.Name="AvatarSourceMATRIXHUB" local pending=0 local function async(fn) pending=pending+1 task.spawn(function() pcall(fn) pending=pending-1 end) end local bc=Instance.new("BodyColors") bc.HeadColor3=desc.HeadColor bc.TorsoColor3=desc.TorsoColor bc.LeftArmColor3=desc.LeftArmColor bc.RightArmColor3=desc.RightArmColor bc.LeftLegColor3=desc.LeftLegColor bc.RightLegColor3=desc.RightLegColor bc.Parent=model local function loadInto(id,class,rename) if id and id>0 then async(function() local o=findClass01(loadAsset01(id),class) if o then if rename then o.Name=rename end o.Parent=model end end) end end loadInto(desc.Shirt,"Shirt") loadInto(desc.Pants,"Pants") loadInto(desc.GraphicTShirt,"ShirtGraphic") loadInto(desc.Face,"Decal","face") local okA,accs=pcall(function() return desc:GetAccessories(true) end) if okA and type(accs)=="table" then for _,a in ipairs(accs) do if a.AssetId and a.AssetId>0 then async(function() local acc=findClass01(loadAsset01(a.AssetId),"Accessory") if acc then local wl=acc:FindFirstChildWhichIsA("WrapLayer",true) if wl then if a.Order then wl.Order=a.Order end if a.Puffiness then wl.Puffiness=a.Puffiness end end acc.Parent=model end end) end end end local t0=os.clock() while pending>0 and os.clock()-t0<25 do task.wait(0.05) end return model end
local function attachByAttachments01(model,acc) local handle=acc:FindFirstChild("Handle") if not handle or not handle:IsA("BasePart") then acc.Parent=model return false end for _,d in ipairs(handle:GetChildren()) do if d:IsA("Weld") or d:IsA("Motor6D") or d:IsA("WeldConstraint") then d:Destroy() end end for _,a in ipairs(handle:GetChildren()) do if a:IsA("Attachment") then local target for _,p in ipairs(model:GetChildren()) do if p:IsA("BasePart") then local t=p:FindFirstChild(a.Name) if t and t:IsA("Attachment") then target=t break end end end if target then local w=Instance.new("Weld") w.Name="AccessoryWeldMATRIXHUB" w.Part0=handle w.Part1=target.Parent w.C0=a.CFrame w.C1=target.CFrame w.Parent=handle acc.Parent=model return true end end end acc.Parent=model return false end
local function prepShell01(model) for _,d in ipairs(model:GetDescendants()) do if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then pcall(function() d:Destroy() end) end end for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.Anchored=false d.CanCollide=false d.CanTouch=false d.CanQuery=false d.Massless=true end) end end local root=model:FindFirstChild("HumanoidRootPart") if root then root.Anchored=true end local h=model:FindFirstChildOfClass("Humanoid") if h then pcall(function() h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end) pcall(function() h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff end) pcall(function() h.BreakJointsOnDeath=false end) pcall(function() h.RequiresNeck=false end) pcall(function() h.EvaluateStateMachine=false end) pcall(function() h.AutoRotate=false end) pcall(function() h.WalkSpeed=0 end) pcall(function() h.PlatformStand=true end) end end
local function templateFromDescription01(desc,rig) for attempt=1,3 do local m=withTimeout01(30,function() return Players01:CreateHumanoidModelFromDescription(desc,rig) end) if typeof(m)=="Instance" then local h=m:FindFirstChildOfClass("Humanoid") if m:FindFirstChild("HumanoidRootPart") and h and h.RigType==rig then return m end pcall(function() m:Destroy() end) end task.wait(0.3) end return nil end
local function templateFromAssets01(desc,char) local base local okc=pcall(function() char.Archivable=true for _,d in ipairs(char:GetDescendants()) do pcall(function() d.Archivable=true end) end for inst,t in pairs(State01.hidden) do if inst.Parent then inst.Transparency=t end end base=char:Clone() for inst in pairs(State01.hidden) do if inst.Parent then inst.Transparency=1 end end end) if not okc or not base then return nil end for _,d in ipairs(base:GetDescendants()) do if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("Accoutrement") or d:IsA("CharacterAppearance") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Highlight") or d:IsA("ForceField") then pcall(function() d:Destroy() end) end end local src=buildFromAssets01(desc) for _,c in ipairs(src:GetChildren()) do if c:IsA("CharacterAppearance") then c.Parent=base end end local head=base:FindFirstChild("Head") local face=src:FindFirstChild("face") if head and face then for _,d in ipairs(head:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end face.Parent=head end for _,a in ipairs(src:GetChildren()) do if a:IsA("Accoutrement") then attachByAttachments01(base,a) end end pcall(function() src:Destroy() end) return base end
local function lowestLeg01(model) local root=model:FindFirstChild("HumanoidRootPart") if not root then return nil end local cf={[root]=CFrame.identity} local joints={} for _,d in ipairs(model:GetDescendants()) do if d:IsA("Motor6D") and d.Part0 and d.Part1 then joints[#joints+1]=d end end local changed,guard=true,0 while changed and guard<30 do changed=false guard=guard+1 for _,j in ipairs(joints) do local a,b=j.Part0,j.Part1 if cf[a] and not cf[b] then cf[b]=cf[a]*j.C0*j.C1:Inverse() changed=true elseif cf[b] and not cf[a] then cf[a]=cf[b]*j.C1*j.C0:Inverse() changed=true end end end local low for p,c in pairs(cf) do if LEG_NAMES_MATRIXHUB[p.Name] and p.Parent==model then local s=p.Size local ext=0.5*(math.abs(c.RightVector.Y)*s.X+math.abs(c.UpVector.Y)*s.Y+math.abs(c.LookVector.Y)*s.Z) local y=c.Position.Y-ext if not low or y<low then low=y end end end return low end
local function hideReal01(char) local function hide(p) if State01.hidden[p]==nil then State01.hidden[p]=p.Transparency end if p.Transparency~=1 then p.Transparency=1 end end for _,c in ipairs(char:GetChildren()) do if c:IsA("BasePart") and c.Name~="HumanoidRootPart" then hide(c) elseif c:IsA("Accoutrement") then for _,d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then hide(d) end end end end end
local function setShellLTM01(v) for _,p in ipairs(State01.shellParts) do pcall(function() p.LocalTransparencyModifier=v end) end end
local function unmount01() for _,c in ipairs(State01.conns) do pcall(function() c:Disconnect() end) end State01.conns={} if State01.shell then pcall(function() State01.shell:Destroy() end) end for inst,t in pairs(State01.hidden) do if inst.Parent then pcall(function() inst.Transparency=t end) end end State01.shell,State01.sRoot,State01.char=nil,nil,nil State01.shellParts,State01.hidden,State01.pairList={},{},{} State01.mirror,State01.sAnimator,State01.animActive,State01.c0Dirty={},nil,false,false State01.fp=false end
local function noCollide01() for _,p in ipairs(State01.shellParts) do if p.CanCollide then p.CanCollide=false end if p.CanTouch then p.CanTouch=false end if p.CanQuery then p.CanQuery=false end end end
local function poseTransform01(rm) local p0,p1=rm.Part0,rm.Part1 if p0 and p1 then return (p0.CFrame*rm.C0):Inverse()*(p1.CFrame*rm.C1) end return rm.Transform end
local function resetC001() for _,pr in ipairs(State01.pairList) do local sm=pr[2] if sm.Parent then sm.C0=pr[3] end end State01.c0Dirty=false end
local function syncPose01() local shell,char=State01.shell,State01.char if not shell or not char or not char.Parent then return end if State01.animActive then if State01.c0Dirty then resetC001() end return end for _,pr in ipairs(State01.pairList) do local rm,sm,baseC0=pr[1],pr[2],pr[3] if rm.Parent and sm.Parent then local ok,tr=pcall(poseTransform01,rm) if ok and tr then sm.C0=baseC0*tr end end end State01.c0Dirty=true end
local function mirrorAnimations01() local char,shell,sAnim=State01.char,State01.shell,State01.sAnimator if not char or not shell or not sAnim or not sAnim.Parent then State01.animActive=false return end local rHum=char:FindFirstChildOfClass("Humanoid") local rAnim=rHum and rHum:FindFirstChildOfClass("Animator") if not rAnim then State01.animActive=false return end local okT,tracks=pcall(function() return rAnim:GetPlayingAnimationTracks() end) if not okT or type(tracks)~="table" then State01.animActive=false return end local seen,count={},0 for _,rt in ipairs(tracks) do local anim=rt.Animation if anim and anim.AnimationId~="" then seen[rt]=true local m=State01.mirror[rt] if not m then local ok,st=pcall(function() return sAnim:LoadAnimation(anim) end) if ok and st then m=st State01.mirror[rt]=st pcall(function() st.Priority=rt.Priority st.Looped=rt.Looped st:Play(0.1,math.max(rt.WeightCurrent,0.01),rt.Speed) end) end end if m then pcall(function() if not m.IsPlaying then m:Play(0.1,math.max(rt.WeightCurrent,0.01),rt.Speed) end m.Priority=rt.Priority m.Looped=rt.Looped m:AdjustWeight(math.max(rt.WeightCurrent,0.01),0) m:AdjustSpeed(rt.Speed) local len=rt.Length if len and len>0 then local d=math.abs(m.TimePosition-rt.TimePosition) if rt.Looped then d=math.min(d,len-d) end if d>0.25 then m.TimePosition=rt.TimePosition end end end) count=count+1 end end end for rt,st in pairs(State01.mirror) do if not seen[rt] then pcall(function() st:Stop(0.1) end) State01.mirror[rt]=nil end end State01.animActive=count>0 end
local function onStep01() local shell,char,sRoot=State01.shell,State01.char,State01.sRoot if not shell or not char or not sRoot or not char.Parent then return end local hrp=char:FindFirstChild("HumanoidRootPart") if not hrp then return end local want=workspace.CurrentCamera or workspace if shell.Parent~=want then shell.Parent=want end for inst in pairs(State01.hidden) do if inst.Parent and inst.Transparency~=1 then inst.Transparency=1 end end noCollide01() sRoot.CFrame=hrp.CFrame*State01.offset mirrorAnimations01() syncPose01() local now=os.clock() if now-State01.lastScan>0.3 then State01.lastScan=now hideReal01(char) end local cam=workspace.CurrentCamera local head=char:FindFirstChild("Head") if cam and head then local fp=(cam.CFrame.Position-head.Position).Magnitude<1.6 if fp~=State01.fp then State01.fp=fp setShellLTM01(fp and 1 or 0) end end end
local function mount01(char,hum,template) unmount01() local hrp=char:FindFirstChild("HumanoidRootPart") if not hrp then return false end local shell=template:Clone() shell.Name=SHELL_NAME_MATRIXHUB local sRoot=shell:FindFirstChild("HumanoidRootPart") if not sRoot then shell:Destroy() return false end local sh=shell:FindFirstChildOfClass("Humanoid") local sAnimator if sh then pcall(function() sh.WalkSpeed=0 end) pcall(function() sh.JumpPower=0 end) pcall(function() sh.AutoRotate=false end) pcall(function() sh.PlatformStand=true end) sAnimator=sh:FindFirstChildOfClass("Animator") if not sAnimator then sAnimator=Instance.new("Animator") sAnimator.Parent=sh end end local list={} for _,rm in ipairs(char:GetDescendants()) do if rm:IsA("Motor6D") and rm.Parent and rm.Parent.Parent==char then local sp=shell:FindFirstChild(rm.Parent.Name) local sm=sp and sp:FindFirstChild(rm.Name) if sm and sm:IsA("Motor6D") then list[#list+1]={rm,sm,sm.C0} end end end local dy=0 local lowR,lowS=lowestLeg01(char),lowestLeg01(shell) if lowR and lowS then dy=math.clamp(lowR-lowS,-8,8) end State01.offset=CFrame.new(0,dy,0) sRoot.Anchored=true shell.PrimaryPart=sRoot shell:PivotTo(hrp.CFrame*State01.offset) local parts={} for _,d in ipairs(shell:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.CanCollide=false d.CanTouch=false d.CanQuery=false d.Massless=true end) parts[#parts+1]=d end end State01.shell,State01.sRoot,State01.char=shell,sRoot,char State01.sAnimator,State01.mirror,State01.animActive,State01.c0Dirty=sAnimator,{},false,false State01.shellParts,State01.pairList=parts,list State01.fp=false shell.Parent=workspace.CurrentCamera or workspace hideReal01(char) State01.lastScan=os.clock() State01.conns[#State01.conns+1]=RunService01.RenderStepped:Connect(onStep01) return true end
local function buildTemplate01(desc,rig,char) local template,mode=templateFromDescription01(desc,rig),"model" if not template then template,mode=templateFromAssets01(desc,char),"assets" end if not template then return nil end prepShell01(template) preload01(template) return template,mode end
local function evictBuilds01() while #BuildOrder01>MAX_BUILDS_01 do local victim for i,id in ipairs(BuildOrder01) do local b=Build01[id] if b and b.state~="building" and b.template~=State01.template then victim=i break end end if not victim then return end local id=table.remove(BuildOrder01,victim) local b=Build01[id] Build01[id]=nil if b and b.template then pcall(function() b.template:Destroy() end) end end end
local function ensureBuild01(entry) local char=LocalPlayer01.Character local hum=char and char:FindFirstChildOfClass("Humanoid") if not hum then return nil end local rig=hum.RigType local b=Build01[entry.id] if b and b.rig==rig and b.state~="failed" then return b end if b then local i=table.find(BuildOrder01,entry.id) if i then table.remove(BuildOrder01,i) end if b.template and b.template~=State01.template then pcall(function() b.template:Destroy() end) end end b={state="building",rig=rig} Build01[entry.id]=b BuildOrder01[#BuildOrder01+1]=entry.id task.spawn(function() local ok,t,mode=pcall(buildTemplate01,entry.desc,rig,char) if ok and t then b.template,b.mode,b.state=t,mode,"ready" else b.state="failed" end evictBuilds01() end) return b end
local current01=nil local busy01=false local applying01=false
local function resolveUser01(text) text=string.match(text or "","^%s*(.-)%s*$") if text=="" then return nil end local id,name if text:match("^%d+$") then id=tonumber(text) local ok,n=pcall(Players01.GetNameFromUserIdAsync,Players01,id) if ok then name=n else local ok2,id2=pcall(Players01.GetUserIdFromNameAsync,Players01,text) if ok2 then id=id2 else return nil end end else local ok,uid=pcall(Players01.GetUserIdFromNameAsync,Players01,text) if not ok then return nil end id=uid end if not name then local ok,n=pcall(Players01.GetNameFromUserIdAsync,Players01,id) name=ok and n or text end return id,name end
local function search01(text) if busy01 then return false end busy01=true local id,name=resolveUser01(text) if not id then busy01=false return false end local desc for _=1,3 do local ok,d=pcall(Players01.GetHumanoidDescriptionFromUserId,Players01,id) if ok and d then desc=d break end task.wait(0.3) end if not desc then busy01=false return false end current01={id=id,name=name,desc=desc} ensureBuild01(current01) busy01=false return true end
local function applyAvatar01(entry) local char=LocalPlayer01.Character local hum=char and char:FindFirstChildOfClass("Humanoid") local hrp=char and char:FindFirstChild("HumanoidRootPart") if not hum or not hrp then return false end local b=ensureBuild01(entry) if not b then return false end if b.state=="building" then while b.state=="building" do task.wait(0.1) end end if b.state~="ready" or not b.template then Build01[entry.id]=nil return false end local template=b.template char=LocalPlayer01.Character hum=char and char:FindFirstChildOfClass("Humanoid") if not hum then return false end State01.template=template State01.desc=entry.desc return mount01(char,hum,template) end
local function copyCurrent01() if applying01 then return end if not current01 then return end applying01=true local cur=current01 local ok,success=pcall(applyAvatar01,cur) applying01=false return success end
local function restoreAvatar01() unmount01() State01.template,State01.desc=nil,nil end
LocalPlayer01.CharacterAdded:Connect(function(char)
    unmount01()
    local hum=char:WaitForChild("Humanoid",15) if not hum then return end
    char:WaitForChild("HumanoidRootPart",15) task.wait(0.4)
    if LocalPlayer01.Character~=char or not State01.template then return end
    while applying01 do task.wait(0.2) end
    local th=State01.template:FindFirstChildOfClass("Humanoid") if not th or th.RigType~=hum.RigType then return end
    mount01(char,hum,State01.template)
end)
local userParaCopiar01 = "Loser"
Animaciones:Section({ Title = "AVATAR", Icon = "user" })
Animaciones:Input({
    Title = "COPY AVATAR BETA",
    Callback = function(text)
        userParaCopiar01 = text
    end
})
Animaciones:Button({
    Title = "COPIAR AVATAR",
    Icon = "copy",
    Callback = function()
        if userParaCopiar01 == "" then return end
        task.spawn(function()
            if search01(userParaCopiar01) then
                copyCurrent01()
            end
        end)
    end
})
Animaciones:Button({
    Title = "QUITAR AVATAR",
    Icon = "trash",
    Callback = function()
        restoreAvatar01()
    end
})

AutoKills:Section({ Title = "HITBOX EXPANDER", Icon = "box" })

local hitboxEnabled = false
local hitboxInvisible = false
local hitboxSize = 3.5
local hitboxColor = Color3.fromRGB(170, 0, 255)

local function limpiarHitboxes()
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        local character = targetPlayer.Character
        if character then
            local hitbox = character:FindFirstChild("MATRIXHUB_HITBOX")
            if hitbox then hitbox:Destroy() end
        end
    end
end

AutoKills:Toggle({
    Title = "HITBOX [VISIBLE]",
    Value = false,
    Callback = function(Value)
        hitboxEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

AutoKills:Toggle({
    Title = "HITBOX [INVISIBLE]",
    Value = false,
    Callback = function(Value) hitboxInvisible = Value end
})

AutoKills:Slider({
    Title = "TAMAÑO",
    Step = 0.5,
    Value = { Min = 1.0, Max = 40.0, Default = 5.0 },
    Callback = function(v) hitboxSize = v end
})

AutoKills:Colorpicker({
    Title = "COLOR DE LA HITBOX",
    Default = Color3.fromRGB(170, 0, 255),
    Callback = function(c) hitboxColor = c end
})

task.spawn(function()
    while task.wait(0.2) do
        if not hitboxEnabled then continue end
        if not IsInMatchStrict() then
            limpiarHitboxes()
            continue
        end
        local tamanoObjetivo = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        local transObjetivo = hitboxInvisible and 1 or 0.6
        for _, targetPlayer in ipairs(Players:GetPlayers()) do
            if targetPlayer ~= player and isEnemy(targetPlayer) then
                local character = targetPlayer.Character
                if character then
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if rootPart and humanoid and humanoid.Health > 0 then
                        local hitbox = character:FindFirstChild("MATRIXHUB_HITBOX")
                        if not hitbox then
                            hitbox = Instance.new("Part")
                            hitbox.Name = "MATRIXHUB_HITBOX"
                            hitbox.Size = tamanoObjetivo
                            hitbox.Transparency = transObjetivo
                            hitbox.Color = hitboxColor
                            hitbox.CanCollide = false
                            hitbox.Massless = true
                            hitbox.CanQuery = true
                            hitbox.CFrame = rootPart.CFrame
                            hitbox.Parent = character
                            local weld = Instance.new("WeldConstraint")
                            weld.Part0 = rootPart
                            weld.Part1 = hitbox
                            weld.Parent = hitbox
                        else
                            if hitbox.Size ~= tamanoObjetivo then hitbox.Size = tamanoObjetivo end
                            if hitbox.Transparency ~= transObjetivo then hitbox.Transparency = transObjetivo end
                            if hitbox.Color ~= hitboxColor then hitbox.Color = hitboxColor end
                            if not hitbox.CanQuery then hitbox.CanQuery = true end
                        end
                    else
                        local hitbox = character:FindFirstChild("MATRIXHUB_HITBOX")
                        if hitbox then hitbox:Destroy() end
                    end
                end
            else
                local char = targetPlayer.Character
                if char then
                    local hb = char:FindFirstChild("MATRIXHUB_HITBOX")
                    if hb then hb:Destroy() end
                end
            end
        end
    end
end)
 
-- SATURACIÓN VISUAL: postprocesado local; no modifica assets del juego.
if not Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION") then
    Instance.new("ColorCorrectionEffect", Lighting).Name = "MATRIXHUB_LOCAL_COLOR_CORRECTION"
end
Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Enabled = false
Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Saturation = 0.35
Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Contrast = 0

Otros:Section({ Title = "TEXTURAS // SATURACIÓN", Icon = "palette", Opened = true })
Otros:Paragraph({
    Title = "MEJORA DE COLOR",
    Desc = "Intensifica los colores visibles mediante un filtro visual local. No reemplaza ni edita las texturas originales."
})
Otros:Toggle({
    Title = "ACTIVAR SATURACIÓN",
    Icon = "droplets",
    Value = false,
    Callback = function(enabled)
        Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Enabled = enabled == true
    end
})
Otros:Slider({
    Title = "INTENSIDAD DE SATURACIÓN",
    Icon = "palette",
    Step = 0.05,
    Value = { Min = 0, Max = 1, Default = 0.35 },
    Callback = function(value)
        Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Saturation = math.clamp(tonumber(value) or 0.35, 0, 1)
    end
})
Otros:Slider({
    Title = "CONTRASTE",
    Icon = "contrast",
    Step = 0.05,
    Value = { Min = -0.2, Max = 0.3, Default = 0 },
    Callback = function(value)
        Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION").Contrast = math.clamp(tonumber(value) or 0, -0.2, 0.3)
    end
})
Otros:Button({
    Title = "RESTABLECER COLORES",
    Icon = "rotate-ccw",
    Callback = function()
        local effect = Lighting:FindFirstChild("MATRIXHUB_LOCAL_COLOR_CORRECTION")
        if not effect then return end
        effect.Saturation = 0.35
        effect.Contrast = 0
        effect.Enabled = false
    end
})

Otros:Section({ Title = "MODO STREAMER", Icon = "user-x" })

local spoofNameText = "MATRIXHUB"
local isWorkspaceLooping = false

-- Seguimiento por eventos: evita recorrer todo el juego cada segundo.
local nameRootConnections = {}
local nameTextConnections = {}
local trackedNameLabels = {}
local modifiedNameLabels = setmetatable({}, { __mode = "k" })

local function safeReplace(str, findText, replaceText)
    if type(str) ~= "string" or type(findText) ~= "string" or findText == "" then
        return str
    end

    local safeFind = findText:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    -- Usar función de reemplazo para que '%' escrito por el usuario sea literal.
    return (str:gsub(safeFind, function()
        return replaceText
    end))
end

local function processText(v, myName, myDisp)
    if not v or not v.Parent then return end
    if not (v:IsA("TextLabel") or v:IsA("TextBox") or v:IsA("TextButton")) then return end

    local parentGui = v:FindFirstAncestorWhichIsA("ScreenGui")
    if parentGui and (string.find(parentGui.Name, "WindUI", 1, true)
        or string.find(parentGui.Name, "MATRIXHUB", 1, true)) then
        return
    end

    local txt = v.Text
    if not txt or txt == "" then return end

    local hasName = (myName ~= "" and string.find(txt, myName, 1, true) ~= nil)
        or (myDisp ~= "" and string.find(txt, myDisp, 1, true) ~= nil)

    if hasName then
        v.RichText = true
        local newText = safeReplace(txt, myName, spoofNameText)
        newText = safeReplace(newText, myDisp, spoofNameText)

        if newText ~= txt then
            modifiedNameLabels[v] = true
            v.Text = newText
        end
    end
end

local function disconnectNameWatcher()
    for _, connection in ipairs(nameRootConnections) do
        if connection then connection:Disconnect() end
    end
    for _, connection in ipairs(nameTextConnections) do
        if connection then connection:Disconnect() end
    end

    table.clear(nameRootConnections)
    table.clear(nameTextConnections)
    table.clear(trackedNameLabels)
end

local function attachNameTextObject(v)
    if not isWorkspaceLooping or trackedNameLabels[v] then return end
    if not (v:IsA("TextLabel") or v:IsA("TextBox") or v:IsA("TextButton")) then return end

    trackedNameLabels[v] = true

    local connection = v:GetPropertyChangedSignal("Text"):Connect(function()
        if isWorkspaceLooping then
            pcall(processText, v, player.Name, player.DisplayName)
        end
    end)
    table.insert(nameTextConnections, connection)

    pcall(processText, v, player.Name, player.DisplayName)
end

local function watchNameRoot(root)
    if not root or not isWorkspaceLooping then return end

    table.insert(nameRootConnections, root.DescendantAdded:Connect(attachNameTextObject))

    -- Una sola inspección inicial, dividida en bloques para no congelar la interfaz.
    task.spawn(function()
        local descendants = root:GetDescendants()
        for index, descendant in ipairs(descendants) do
            if not isWorkspaceLooping then return end
            attachNameTextObject(descendant)

            if index % 150 == 0 then
                task.wait()
            end
        end
    end)
end

Otros:Toggle({
    Title = "OCULTAR NOMBRE",
    Value = false,
    Callback = function(state)
        if state == isWorkspaceLooping then return end
        isWorkspaceLooping = state

        if not state then
            disconnectNameWatcher()
            return
        end

        -- Solo se revisan los contenedores donde normalmente aparecen interfaces
        -- y etiquetas sobre personajes, no todos los servicios del juego.
        watchNameRoot(workspace)

        local playerGui = player:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            watchNameRoot(playerGui)
        end

        -- También cubre el caso en que PlayerGui aparezca después de activar la opción.
        table.insert(nameRootConnections, player.ChildAdded:Connect(function(child)
            if isWorkspaceLooping and child:IsA("PlayerGui") then
                watchNameRoot(child)
            end
        end))
    end
})

Otros:Input({
    Title = "NOMBRE FALSO",
    Placeholder = "XXX-XXXX-XXX",
    Value = "MATRIXHUB",
    Callback = function(text)
        if text ~= "" and text ~= spoofNameText then
            local previousName = spoofNameText
            spoofNameText = text

            -- Actualiza solo los textos que esta función ya había modificado.
            for label in pairs(modifiedNameLabels) do
                if label and label.Parent then
                    pcall(function()
                        label.Text = safeReplace(label.Text, previousName, spoofNameText)
                    end)
                else
                    modifiedNameLabels[label] = nil
                end
            end
        end
    end
})

local KillSoundEnabled = MATRIXHUB_CONFIG.KillSoundEnabled == true
local SelectedKillSound = MATRIXHUB_CONFIG.SelectedKillSound or "ES HACKER"
local KillSoundVolume = math.clamp(tonumber(MATRIXHUB_CONFIG.KillSoundVolume) or 1, 1, 3)
-- Estas variables se declaran antes de PlayKillSound para que el detector
-- de kills y los controles de la interfaz compartan el mismo estado.
local CustomKillSoundId = tostring(MATRIXHUB_CONFIG.CustomKillSoundId or ""):gsub("%D", "")
local UseCustomKillSoundId = MATRIXHUB_CONFIG.UseCustomKillSound == true and CustomKillSoundId ~= ""

local KillSounds = {
    { Name = "ES HACKER",       Id = "126835547301650" },
    { Name = "DOMIDIOS VOLVÍ",         Id = "75227901457581" },
    { Name = "BOYKA APLICACIÓN",         Id = "74574513441326" },
    { Name = "AGÁRRATE DOMIDIOS",        Id = "132837271823305" },

{ Name = "SUAVE SUAVE",         Id = "107166596193919" },

    { Name = "ESTRELLA",          Id = "109296938403067" },

   { Name = "HOMERO",          Id = "107160032032558" },

   { Name = "ENRIQUE",          Id = "90587302577727" },

   { Name = "INSTANT KILL",       Id = "123241937853661" },
   { NAME = "FORMITE KILL",       id = "88904497870262" }, 

}

local savedSoundExists = false
for _, soundOption in ipairs(KillSounds) do
    if soundOption.Name == SelectedKillSound then
        savedSoundExists = true
        break
    end
end
if not savedSoundExists then
    SelectedKillSound = "ES HACKER"
    MATRIXHUB_CONFIG.SelectedKillSound = SelectedKillSound
    SaveMatrixHubConfig()
end

local KillSoundPlayer = Instance.new("Sound")
KillSoundPlayer.Name = "MATRIXHUB_KillSound"
KillSoundPlayer.Volume = KillSoundVolume
KillSoundPlayer.Looped = false
KillSoundPlayer.Parent = game:GetService("SoundService")

local function GetKillSoundIdByName(soundName)
    for _, s in ipairs(KillSounds) do
        if s.Name == soundName then return s.Id end
    end
    return KillSounds[1].Id
end

local function PlayKillSound()
    if not KillSoundEnabled then return end

    local soundId = GetKillSoundIdByName(SelectedKillSound)
    if UseCustomKillSoundId and CustomKillSoundId ~= "" then
        soundId = CustomKillSoundId
    end
    if not soundId or soundId == "" then return end

    KillSoundPlayer:Stop()
    KillSoundPlayer.SoundId = "rbxassetid://" .. tostring(soundId)
    KillSoundPlayer.Volume = KillSoundVolume
    KillSoundPlayer:Play()
end

local lastKillSoundTime = 0
local function TryPlayKillSound()
    if not KillSoundEnabled then return end
    local now = tick()
    if now - lastKillSoundTime < 0.08 then return end
    lastKillSoundTime = now
    PlayKillSound()
end

local function SetupKillSoundDetector()
    local KILL_STAT_NAMES = { kos = true, kills = true, kill = true, ko = true, killed = true, eliminations = true, kills_count = true }
    local function HookStatValue(stat)
        if not stat or not (stat:IsA("IntValue") or stat:IsA("NumberValue")) then return end
        if not KILL_STAT_NAMES[string.lower(stat.Name)] then return end
        if stat:GetAttribute("MatrixHubKOHooked") then return end
        stat:SetAttribute("MatrixHubKOHooked", true)
        local lastVal = stat.Value
        stat:GetPropertyChangedSignal("Value"):Connect(function()
            if stat.Value > lastVal then TryPlayKillSound() end
            lastVal = stat.Value
        end)
    end
    local function HookLeaderstatsContainer(container)
        if not container then return end
        for _, stat in ipairs(container:GetChildren()) do HookStatValue(stat) end
        container.ChildAdded:Connect(HookStatValue)
    end
    for _, attrName in ipairs({"KOs","Kills","kos","kills","KO","killed","Eliminations"}) do
        local lastVal = tonumber(LP:GetAttribute(attrName))
        LP:GetAttributeChangedSignal(attrName):Connect(function()
            local newVal = tonumber(LP:GetAttribute(attrName))
            if newVal ~= nil and lastVal ~= nil and newVal > lastVal then TryPlayKillSound() end
            lastVal = newVal
        end)
    end
    if LP:FindFirstChild("leaderstats") then HookLeaderstatsContainer(LP:FindFirstChild("leaderstats")) end
    LP.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then HookLeaderstatsContainer(child) end
    end)
    local function HookKillOnCharacter(targetPlayer, character)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid then return end
        humanoid.Died:Connect(function()
            if not KillSoundEnabled then return end
            local tag = humanoid:FindFirstChild("creator")
            if tag and tag.Value == LP then TryPlayKillSound() end
        end)
    end
    local function HookKillPlayer(targetPlayer)
        if targetPlayer == LP then return end
        if targetPlayer.Character then task.spawn(HookKillOnCharacter, targetPlayer, targetPlayer.Character) end
        targetPlayer.CharacterAdded:Connect(function(c) HookKillOnCharacter(targetPlayer, c) end)
    end
    for _, p in ipairs(Players:GetPlayers()) do HookKillPlayer(p) end
    Players.PlayerAdded:Connect(HookKillPlayer)
end
SetupKillSoundDetector()

-- SECCION INDEPENDIENTE: SONIDOS
Sonidos:Section({ Title = "SONIDO DE MUERTE", Icon = "music", Opened = true })

Sonidos:Toggle({
    Title = "ACTIVAR SONIDO DE MUERTE",
    Value = KillSoundEnabled,
    Callback = function(v)
        KillSoundEnabled = v
        MATRIXHUB_CONFIG.KillSoundEnabled = v
        SaveMatrixHubConfig()
        if not v then KillSoundPlayer:Stop() end
    end
})

Sonidos:Input({
    Title = "ID PERSONALIZADO DEL SONIDO",
    Value = CustomKillSoundId,
    Placeholder = "Ejemplo: 1234567890",
    Callback = function(text)
        local digits = tostring(text or ""):gsub("%D", "")
        CustomKillSoundId = digits
        UseCustomKillSoundId = digits ~= ""
        MATRIXHUB_CONFIG.CustomKillSoundId = digits
        MATRIXHUB_CONFIG.UseCustomKillSound = digits ~= ""
        SaveMatrixHubConfig()
    end
})

local KillSoundDropdownValues = {}
for _, s in ipairs(KillSounds) do table.insert(KillSoundDropdownValues, s.Name) end

Sonidos:Dropdown({
    Title = "SONIDOS PREDETERMINADOS",
    Values = KillSoundDropdownValues,
    Value = SelectedKillSound,
    Callback = function(selected)
        SelectedKillSound = selected
        UseCustomKillSoundId = false
        MATRIXHUB_CONFIG.SelectedKillSound = selected
        MATRIXHUB_CONFIG.UseCustomKillSound = false
        SaveMatrixHubConfig()
    end
})

Sonidos:Slider({
    Title = "VOLUMEN SONIDO",
    Value = { Min = 1, Max = 3, Default = KillSoundVolume },
    Callback = function(v)
        KillSoundVolume = v
        KillSoundPlayer.Volume = v
        MATRIXHUB_CONFIG.KillSoundVolume = v
        SaveMatrixHubConfig()
    end
})

Sonidos:Button({
    Title = "PROBAR SONIDO",
    Icon = "play",
    Callback = function()
        local wasEnabled = KillSoundEnabled
        KillSoundEnabled = true
        PlayKillSound()
        KillSoundEnabled = wasEnabled
    end
})

-- MATRIX AUDIO // efectos de interfaz independientes del sonido de muerte.
Sonidos:Section({ Title = "MATRIX AUDIO // INTERFAZ", Icon = "volume-2", Opened = true })
Sonidos:Toggle({
    Title = "EFECTOS DE INTERFAZ",
    Icon = "audio-lines",
    Value = MATRIXHUB_CONFIG.UIAudioEnabled == true,
    Callback = function(enabled)
        MATRIXHUB_CONFIG.UIAudioEnabled = enabled == true
        SaveMatrixHubConfig()
        if enabled then PlayMatrixUISound("Notice") end
    end
})
Sonidos:Slider({
    Title = "VOLUMEN DE INTERFAZ",
    Icon = "volume-1",
    Value = { Min = 0, Max = 1, Default = MATRIXHUB_CONFIG.UIAudioVolume },
    Callback = function(value)
        MATRIXHUB_CONFIG.UIAudioVolume = math.clamp(value, 0, 1)
        for _, sound in pairs(MatrixUISoundObjects) do sound.Volume = MATRIXHUB_CONFIG.UIAudioVolume end
        SaveMatrixHubConfig()
    end
})
Sonidos:Paragraph({
    Title = "SONIDO GLOBAL DE INTERFAZ",
    Desc = "ID fijo: 136580485249742. Se reproduce al pulsar botones y opciones. El sonido de inventario/muerte conserva su configuración independiente."
})
Sonidos:Button({
    Title = "PROBAR SONIDO DE INTERFAZ",
    Icon = "play",
    Callback = function()
        PlayMatrixUISound("Click")
    end
})

Movimiento:Section({ Title = "ANTI CHEATS V2", Icon = "shield-check", Opened = true })

local MATRIXHUB_frozen = false
local MATRIXHUB_cframeOn = false
local MATRIXHUB_flyConn = nil
local MATRIXHUB_altura = 100
local MATRIXHUB_baseY = 0
local MATRIXHUB_flyDownEnabled = false
local MATRIXHUB_flyDownBaseY = 0
local MATRIXHUB_speed = 1.2
local MATRIXHUB_LP = game:GetService("Players").LocalPlayer
local MATRIXHUB_keys = {Up=false, Down=false, Left=false, Right=false, Space=false, Shift=false}
local MATRIXHUB_noclipOn = true

game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if gp and game:GetService("UserInputService"):GetFocusedTextBox() then return end
    if i.KeyCode == Enum.KeyCode.Up then MATRIXHUB_keys.Up = true end
    if i.KeyCode == Enum.KeyCode.Down then MATRIXHUB_keys.Down = true end
    if i.KeyCode == Enum.KeyCode.Left then MATRIXHUB_keys.Left = true end
    if i.KeyCode == Enum.KeyCode.Right then MATRIXHUB_keys.Right = true end
    if i.KeyCode == Enum.KeyCode.Space then MATRIXHUB_keys.Space = true end
    if i.KeyCode == Enum.KeyCode.LeftShift then MATRIXHUB_keys.Shift = true end
end)
game:GetService("UserInputService").InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Up then MATRIXHUB_keys.Up = false end
    if i.KeyCode == Enum.KeyCode.Down then MATRIXHUB_keys.Down = false end
    if i.KeyCode == Enum.KeyCode.Left then MATRIXHUB_keys.Left = false end
    if i.KeyCode == Enum.KeyCode.Right then MATRIXHUB_keys.Right = false end
    if i.KeyCode == Enum.KeyCode.Space then MATRIXHUB_keys.Space = false end
    if i.KeyCode == Enum.KeyCode.LeftShift then MATRIXHUB_keys.Shift = false end
end)

local function MATRIXHUB_Noclip(char, dir)
    if not MATRIXHUB_noclipOn then return end
    if dir.Magnitude == 0 then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local head = char:FindFirstChild("Head")
    local alturaCabeza = head and head.Position.Y or (hrp.Position.Y + 2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    params.IgnoreWater = true
    local dirArriba = (dir + Vector3.new(0, 0.6, 0)).Unit
    local result = workspace:Raycast(hrp.Position, dirArriba * 4, params)
    if not result then
        result = workspace:Raycast(hrp.Position, Vector3.new(0, 1, 0) * 5, params)
    end
    if result and result.Instance and result.Instance.CanCollide then
        local pared = result.Instance
        if pared.Position.Y < alturaCabeza then
            return
        end
        if pared.Name == "Baseplate" or pared.Name == "Floor" then
            return
        end
        pared.CanCollide = false
        task.delay(0.35, function()
            pcall(function()
                if pared and pared.Parent then
                    pared.CanCollide = true
                end
            end)
        end)
    end
end

MATRIXHUB_KEY_ACTIONS.StartFly = function()
    if MATRIXHUB_flying then return end
    MATRIXHUB_flying = true
    local char = MATRIXHUB_LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then MATRIXHUB_flying = false return end
    MATRIXHUB_baseY = root.Position.Y
    if MATRIXHUB_flyConn then MATRIXHUB_flyConn:Disconnect() end
    MATRIXHUB_flyConn = game:GetService("RunService").RenderStepped:Connect(function()
        if not MATRIXHUB_flying then return end
        local c = MATRIXHUB_LP.Character
        if not c then return end
        local root = c:FindFirstChild("HumanoidRootPart")
        local h = c:FindFirstChildOfClass("Humanoid")
        if not root or not h then return end
        local cam = workspace.CurrentCamera
        local speed = MATRIXHUB_speed
        local dir = Vector3.zero
        if MATRIXHUB_keys.Up then dir += Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) end
        if MATRIXHUB_keys.Down then dir -= Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) end
        if MATRIXHUB_keys.Left then dir -= Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z) end
        if MATRIXHUB_keys.Right then dir += Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z) end
        if dir.Magnitude > 0 then dir = dir.Unit end
        local y = 0
        if MATRIXHUB_keys.Space then y = 1.25 end
        if MATRIXHUB_keys.Shift then y = -1.25 end
        MATRIXHUB_Noclip(c, dir)
        if MATRIXHUB_frozen then
            root.Anchored = true
            local move = Vector3.new(dir.X * speed, y, dir.Z * speed)
            local rot = root.CFrame - root.CFrame.Position
            root.CFrame = CFrame.new(root.Position + move) * rot
        else
            root.Anchored = false
            local targetY = MATRIXHUB_flyDownEnabled and (MATRIXHUB_flyDownBaseY - 50) or (MATRIXHUB_baseY + MATRIXHUB_altura)
            local diff = targetY - root.Position.Y
            local upAuto = 0
            if math.abs(diff) > 0.5 then upAuto = math.clamp(diff * 0.08, -1.2, 1.2) end
            local verticalMove = upAuto + y
            if MATRIXHUB_flyDownEnabled then
                -- Fly descendente: no permite subir y limita el descenso a 50 studs.
                verticalMove = math.min(verticalMove, 0)
                verticalMove = math.max(verticalMove, targetY - root.Position.Y)
            end
            local move = Vector3.new(dir.X * speed, verticalMove, dir.Z * speed)
            local rot = root.CFrame - root.CFrame.Position
            root.CFrame = CFrame.new(root.Position + move) * rot
        end
        root.AssemblyLinearVelocity = Vector3.zero
    end)
end

MATRIXHUB_KEY_ACTIONS.StopFly = function()
    MATRIXHUB_flying = false
    MATRIXHUB_frozen = false
    if MATRIXHUB_flyConn then MATRIXHUB_flyConn:Disconnect() MATRIXHUB_flyConn = nil end
    local char = MATRIXHUB_LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    hrp.Anchored = false
    hum.PlatformStand = false
    hrp.AssemblyLinearVelocity = Vector3.zero
    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end

MATRIXHUB_KEY_ACTIONS.Fly = function()
    if MATRIXHUB_flying then
        MATRIXHUB_KEY_ACTIONS.StopFly()
    else
        MATRIXHUB_KEY_ACTIONS.StartFly()
    end
end

Movimiento:Toggle({
    Title = "FLY ALTURA",
    Icon = "rocket",
    Value = false,
    Callback = function(state)
        if state then MATRIXHUB_KEY_ACTIONS.StartFly() else MATRIXHUB_KEY_ACTIONS.StopFly() end
    end
})

Movimiento:Toggle({
    Title = "FLY DESCENDENTE (-50 STUDS)",
    Icon = "arrow-down",
    Value = false,
    Callback = function(state)
        MATRIXHUB_flyDownEnabled = state == true
        if MATRIXHUB_flyDownEnabled then
            local char = MATRIXHUB_LP.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then
                MATRIXHUB_flyDownEnabled = false
                return
            end
            MATRIXHUB_flyDownBaseY = root.Position.Y
            MATRIXHUB_KEY_ACTIONS.StartFly()
        else
            MATRIXHUB_KEY_ACTIONS.StopFly()
        end
    end
})

Movimiento:Slider({
    Title = "FLY ALTURA",
    Icon = "arrow-up",
    Value = { Min = 10, Max = 5000, Default = 100 },
    Callback = function(v)
        MATRIXHUB_altura = v
        local char = MATRIXHUB_LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if MATRIXHUB_flying and root then
            MATRIXHUB_baseY = root.Position.Y
        end
    end
})

Movimiento:Slider({
    Title = "VELOCIDAD FLY",
    Icon = "gauge",
    Value = { Min = 0.5, Max = 5, Default = 1.2 },
    Callback = function(v)
        MATRIXHUB_speed = v
    end
})

-- WindUI conserva su apertura normal; el splash la cubre durante la carga.

end -- FIN DE launchMatrixHub

-- El splash permanece durante la carga real y tiene una duración mínima visible.
-- No se muestra porcentaje, barra ni contador: solo la lluvia digital.
task.spawn(function()
    local startupStartedAt = os.clock()
    local ok, err = pcall(launchMatrixHub)
    if not ok then warn("[MATRIXHUB] Error al iniciar: " .. tostring(err)) end
    local elapsed = os.clock() - startupStartedAt
    local minimumDisplayTime = 3.5
    if elapsed < minimumDisplayTime then
        task.wait(minimumDisplayTime - elapsed)
    end
    -- El panel no se revela hasta que termine la animación de todas las letras.
    while not startupTitleAnimationDone do
        task.wait(0.05)
    end
    -- Mantener la ventana oculta hasta que el splash haya desaparecido.
    if startupWindowMain and startupWindowMain.Parent then
        startupWindowMain.Visible = false
    end
    closeMatrixStartup()

    -- Liberar el guard y mostrar la ventana solo después de retirar el splash.
    if startupWindowGuard then
        startupWindowGuard:Disconnect()
        startupWindowGuard = nil
    end
    if startupWindowMain and startupWindowMain.Parent then
        startupWindowMain.Visible = true
    end
end)

-- AUTO-GUARDADO DE PREFERENCIAS: respalda la configuración aunque un control
-- no dispare su callback de guardado. No reactiva funciones de juego al iniciar.
local MATRIXHUB_AUTOSAVE_TOKEN = {}
MATRIXHUB_EXEC_ENV.__MATRIXHUB_AUTOSAVE_TOKEN = MATRIXHUB_AUTOSAVE_TOKEN
task.spawn(function()
    while MATRIXHUB_EXEC_ENV.__MATRIXHUB_AUTOSAVE_TOKEN == MATRIXHUB_AUTOSAVE_TOKEN do
        task.wait(15)
        if MATRIXHUB_EXEC_ENV.__MATRIXHUB_AUTOSAVE_TOKEN ~= MATRIXHUB_AUTOSAVE_TOKEN then
            break
        end
        local okSave, saved, saveError = pcall(WriteMatrixHubConfig)
        if not okSave or not saved then
            local reason = okSave and saveError or saved
            RecordMatrixHubError("AUTO SAVE", reason or "No se pudo guardar la configuración")
            warn("[Matrix Hub] AutoSave: " .. tostring(reason or "falló la escritura"))
        end
    end
end)

-- MATRIXHUB_RENOWN_SYSTEM_V1
do
    local env = (getgenv and getgenv()) or _G
    if type(env.MATRIXHUB_RenownCleanup) == "function" then
        pcall(env.MATRIXHUB_RenownCleanup)
    end

    local connections = {}
    local playerConnections = {}
    local activeTags = {}
    local titles = {
        espectroggwiwi = {
            Text = "CREADOR",
            Color = Color3.fromRGB(75, 220, 145),
            Stroke = Color3.fromRGB(15, 75, 48),
        },
        demonis6999 = {
            Text = "CREADOR DE CONTENIDO",
            Color = Color3.fromRGB(190, 135, 255),
            Stroke = Color3.fromRGB(72, 42, 110),
        },
    }

    local function removeTag(player)
        local tag = activeTags[player]
        if tag then
            activeTags[player] = nil
            pcall(function()
                tag:Destroy()
            end)
        end
    end

    local function attachTag(player, character)
        local info = titles[string.lower(player.Name)]
        if not info or not character then
            removeTag(player)
            return
        end

        task.spawn(function()
            local head = character:WaitForChild("Head", 10)
            if not head or player.Character ~= character then
                return
            end

            removeTag(player)

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "MATRIXHUB_RENOWN_TAG"
            billboard.Adornee = head
            billboard.Size = UDim2.fromOffset(176, 30)
            billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.65, 0)
            billboard.AlwaysOnTop = true
            billboard.LightInfluence = 0
            billboard.MaxDistance = 150
            billboard.Parent = head

            local label = Instance.new("TextLabel")
            label.Name = "Title"
            label.BackgroundColor3 = Color3.fromRGB(9, 13, 11)
            label.BackgroundTransparency = 0.12
            label.BorderSizePixel = 0
            label.Size = UDim2.fromScale(1, 1)
            label.Font = Enum.Font.GothamBold
            label.Text = info.Text
            label.TextColor3 = info.Color
            label.TextSize = 11
            label.TextScaled = false
            label.TextWrapped = false
            label.Parent = billboard

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 7)
            corner.Parent = label

            local stroke = Instance.new("UIStroke")
            stroke.Color = info.Stroke
            stroke.Thickness = 1
            stroke.Transparency = 0.12
            stroke.Parent = label

            activeTags[player] = billboard
        end)
    end

    local function watchPlayer(player)
        if not player or player == nil then
            return
        end

        local info = titles[string.lower(player.Name)]
        if not info then
            return
        end

        if player.Character then
            attachTag(player, player.Character)
        end

        playerConnections[player] = player.CharacterAdded:Connect(function(character)
            attachTag(player, character)
        end)
    end

    local function unwatchPlayer(player)
        local connection = playerConnections[player]
        if connection then
            connection:Disconnect()
            playerConnections[player] = nil
        end
        removeTag(player)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end

    connections[#connections + 1] = Players.PlayerAdded:Connect(watchPlayer)
    connections[#connections + 1] = Players.PlayerRemoving:Connect(unwatchPlayer)

    env.MATRIXHUB_RenownCleanup = function()
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        for player, connection in pairs(playerConnections) do
            pcall(function()
                connection:Disconnect()
            end)
            playerConnections[player] = nil
            removeTag(player)
        end
        for player in pairs(activeTags) do
            removeTag(player)
        end
    end
end
