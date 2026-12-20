local LocalResponseSystem = {}
LocalResponseSystem.__index = LocalResponseSystem

local function normalize(text)
    local result = string.lower(tostring(text or ""))
    result = result:gsub("Á", "a"):gsub("É", "e"):gsub("Í", "i"):gsub("Ó", "o"):gsub("Ú", "u")
    result = result:gsub("á", "a"):gsub("é", "e"):gsub("í", "i"):gsub("ó", "o"):gsub("ú", "u")
    result = result:gsub("Ü", "u"):gsub("ü", "u"):gsub("Ñ", "n"):gsub("ñ", "n")
    result = result:gsub("¿", " "):gsub("¡", " ")
    result = result:gsub("[%p%c]", " ")
    result = result:gsub("%s+", " ")
    return result
end

function LocalResponseSystem.new()
    return setmetatable({
        Handler = nil,
        Knowledge = {
            ["hola"] = "Hola. Estoy aquí, tranquila y lista para ayudarte.",
            ["buenas"] = "Hola. ¿Qué estamos revisando hoy?",
            ["quien eres"] = "Soy Mika, la mascota virtual de MatrixHub.",
            ["que puedes hacer"] = "Puedo acompañarte en la interfaz, reaccionar a tus interacciones y responder preguntas con la información local que tenga disponible.",
            ["ayuda"] = "Puedes tocarme para abrir esta ventana, escribir una pregunta y arrastrarme para cambiarme de lugar.",
            ["que es matrixhub"] = "MatrixHub es el proyecto al que pertenezco. Mi panel y mis respuestas están separados de sus demás funciones."
        }
    }, LocalResponseSystem)
end

function LocalResponseSystem:SetHandler(handler)
    if handler ~= nil and type(handler) ~= "function" then
        return false
    end
    self.Handler = handler
    return true
end

function LocalResponseSystem:AddKnowledge(question, answer)
    if type(question) ~= "string" or question == "" or type(answer) ~= "string" or answer == "" then
        return false
    end
    self.Knowledge[normalize(question)] = answer
    return true
end

function LocalResponseSystem:Ask(question)
    if type(question) ~= "string" then
        return "No pude leer esa pregunta. Inténtalo otra vez."
    end
    local clean = normalize(question)
    if clean == "" then
        return "Escribe una pregunta y la revisamos."
    end

    if self.Handler then
        local ok, answer = pcall(self.Handler, question)
        if ok and type(answer) == "string" and answer ~= "" then
            return answer
        end
    end

    if self.Knowledge[clean] then
        return self.Knowledge[clean]
    end

    for key, answer in pairs(self.Knowledge) do
        if string.find(clean, key, 1, true) then
            return answer
        end
    end

    return "Todavía no tengo información local suficiente para responder eso. Mi sistema de preguntas puede conectarse después a la base de conocimiento de MatrixHub."
end

function LocalResponseSystem:Destroy()
    self.Handler = nil
    table.clear(self.Knowledge)
end

return LocalResponseSystem