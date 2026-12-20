local baseUrl = "https://raw.githubusercontent.com/matrixxhub/duelos-matrixhub/feature/mika-interactive-mascot-2026-12-20/Mika/"
local cachedModules = {}

local function fetchModule(name)
    if cachedModules[name] then
        return cachedModules[name]
    end
    local okFetch, source = pcall(function()
        return game:HttpGet(baseUrl .. name .. ".lua")
    end)
    if not okFetch or type(source) ~= "string" or source == "" then
        error("No se pudo descargar el módulo Mika: " .. tostring(name))
    end
    if type(loadstring) ~= "function" then
        error("Este entorno no permite compilar módulos con loadstring.")
    end
    local compiled, compileError = loadstring(source)
    if type(compiled) ~= "function" then
        error("Error de compilación en Mika/" .. name .. ": " .. tostring(compileError))
    end
    local okRun, result = pcall(compiled)
    if not okRun then
        error("Error al cargar Mika/" .. name .. ": " .. tostring(result))
    end
    cachedModules[name] = result
    return result
end

local okInit, initSource = pcall(function()
    return game:HttpGet(baseUrl .. "Init.lua")
end)
if not okInit or type(initSource) ~= "string" or initSource == "" then
    error("No se pudo descargar el punto de entrada de Mika.")
end

local replacements = {
    ["local Config = require%(script%.Parent%.Config%)"] = "local Config = fetchModule('Config')",
    ["local CharacterRenderer = require%(script%.Parent%.CharacterRenderer%)"] = "local CharacterRenderer = fetchModule('CharacterRenderer')",
    ["local AnimationController = require%(script%.Parent%.AnimationController%)"] = "local AnimationController = fetchModule('AnimationController')",
    ["local MovementController = require%(script%.Parent%.MovementController%)"] = "local MovementController = fetchModule('MovementController')",
    ["local InteractionController = require%(script%.Parent%.InteractionController%)"] = "local InteractionController = fetchModule('InteractionController')",
    ["local PersonalityController = require%(script%.Parent%.PersonalityController%)"] = "local PersonalityController = fetchModule('PersonalityController')",
    ["local DialogueUI = require%(script%.Parent%.DialogueUI%)"] = "local DialogueUI = fetchModule('DialogueUI')",
    ["local LocalResponseSystem = require%(script%.Parent%.LocalResponseSystem%)"] = "local LocalResponseSystem = fetchModule('LocalResponseSystem')"
}

for pattern, replacement in pairs(replacements) do
    local updated, count = string.gsub(initSource, pattern, replacement, 1)
    if count ~= 1 then
        error("No se pudo preparar la dependencia de Mika: " .. pattern)
    end
    initSource = updated
end

local wrappedSource = "local function fetchModule(name)\n"
    .. "    if cachedModules[name] then return cachedModules[name] end\n"
    .. "    local okFetch, source = pcall(function() return game:HttpGet(baseUrl .. name .. '.lua') end)\n"
    .. "    if not okFetch or type(source) ~= 'string' or source == '' then error('No se pudo descargar Mika/' .. name) end\n"
    .. "    local compiled, compileError = loadstring(source)\n"
    .. "    if type(compiled) ~= 'function' then error('Error de compilación en Mika/' .. name .. ': ' .. tostring(compileError)) end\n"
    .. "    local okRun, result = pcall(compiled)\n"
    .. "    if not okRun then error('Error al cargar Mika/' .. name .. ': ' .. tostring(result)) end\n"
    .. "    cachedModules[name] = result\n"
    .. "    return result\n"
    .. "end\n"
    .. "local function createMikaModule()\n"
    .. initSource
    .. "\nend\n"
    .. "local MikaModule = createMikaModule()\n"
    .. "if type(MikaModule) ~= 'table' or type(MikaModule.new) ~= 'function' then error('El módulo principal de Mika no es válido.') end\n"
    .. "local mascot = MikaModule.new()\n"
    .. "mascot:Start()\n"
    .. "return mascot"

local compiled, compileError = loadstring(wrappedSource)
if type(compiled) ~= "function" then
    error("No se pudo compilar el cargador de Mika: " .. tostring(compileError))
end

local okRun, mascotOrError = pcall(compiled)
if not okRun then
    error("Mika no pudo iniciarse: " .. tostring(mascotOrError))
end

return mascotOrError