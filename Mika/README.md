# Mika — mascota interactiva de MatrixHub

Mika está separada de `MatrixHubUILibrary.lua`. No modifica pestañas, temas, flags, guardado ni funciones existentes.

## Estructura

- `Config.lua`: identidad visual, tamaños, límites y ajustes.
- `CharacterRenderer.lua`: interfaz del personaje y capa visual.
- `AnimationController.lua`: estados, gestos y animaciones ligeras.
- `MovementController.lua`: movimiento autónomo con límites de pantalla y zonas protegidas.
- `InteractionController.lua`: selección, toque y arrastre.
- `PersonalityController.lua`: reacciones y cambios de humor.
- `DialogueUI.lua`: panel de conversación y escritura gradual.
- `LocalResponseSystem.lua`: respuestas locales y base de conocimiento editable.
- `Init.lua`: punto de entrada y ciclo de vida.

## Instalación en Roblox Studio

Crea un Folder llamado `Mika` y coloca cada archivo Lua dentro como ModuleScript, excepto `README.md`. El ModuleScript `Init` será el punto de entrada.

Desde un LocalScript:

```lua
local Mika = require(path.to.Mika.Init)

local mascot = Mika.new({
    Image = "rbxassetid://TU_IMAGEN_SUBIDA",
    RoamRect = {
        MinX = 0.68,
        MaxX = 0.92,
        MinY = 0.48,
        MaxY = 0.82
    }
})

mascot:AddKnowledge("como abro la configuracion", "Abre el menú principal de MatrixHub y entra en Configuración.")
mascot:Start()
```

Reemplaza `path.to.Mika.Init` por la ruta real del Folder dentro de tu proyecto. La mascota se ejecuta localmente; no necesita RemoteEvents ni permisos del servidor para dibujar su interfaz.

## Inicio desde el executor de MatrixHub

El cargador descarga los módulos de esta rama y los ejecuta sin requerir que existan ModuleScripts dentro del juego:

```lua
local MikaMascot = loadstring(game:HttpGet("https://raw.githubusercontent.com/matrixxhub/duelos-matrixhub/feature/mika-interactive-mascot-2026-12-20/Mika/ExecutorLoader.lua"))()
```

Los archivos principales `matrixhub` y `matrixhub_final.lua` de esta rama ya llaman al cargador automáticamente cuando termina la pantalla de inicio. También puedes ejecutar el cargador por separado para probar Mika.

La instancia queda disponible en `MATRIXHUB_MIKA` dentro del entorno del executor. Puedes ocultarla, mostrarla o destruirla:

```lua
MATRIXHUB_MIKA:SetVisible(false)
MATRIXHUB_MIKA:SetVisible(true)
MATRIXHUB_MIKA:Destroy()
```

El cargador utiliza `loadstring` y `game:HttpGet`, por lo que esta ruta es para el executor de MatrixHub. En Roblox Studio utiliza la instalación mediante ModuleScripts.

## Integración con el sistema local de preguntas

El módulo no realiza peticiones HTTP ni utiliza Gemini, Groq o servicios externos. Puedes conectar una función local:

```lua
mascot:SetResponseHandler(function(question)
    return MiSistemaLocal:Ask(question)
end)
```

La función debe devolver una cadena. Si devuelve otra cosa o falla, Mika utiliza su respuesta local de respaldo.

## Recursos visuales

El campo `Image`, el campo opcional `HairImage` y las entradas de `ExpressionImages` requieren IDs de imágenes publicados en Roblox. `HairImage` debe ser una capa PNG transparente que contenga solo cabello y accesorios; Mika la inclina suavemente durante el arrastre. La ilustración conceptual no se convierte automáticamente en un asset de Roblox. Sube la ilustración desde Creator Dashboard y coloca el ID resultante en `Config.lua` o en la configuración de `Mika.new`.

Para expresiones faciales reales, prepara una imagen por estado y configúrala en `ExpressionImages`. También puedes cambiar imágenes después de iniciar con `mascot:SetImage(id)` y `mascot:SetExpressionImage("happy", id)`. Estados recomendados:

- `idle`
- `blink`
- `happy`
- `thinking`
- `surprised`
- `sleepy`
- `annoyed`
- `dragging`

Si una expresión no tiene imagen configurada, Mika conserva la imagen base y usa movimiento, inclinación y escala como respuesta visual.

## Ajustes

- `Movement.Enabled`: activa o desactiva el desplazamiento.
- `RoamRect`: rectángulo normalizado donde Mika puede moverse.
- `SafeZones`: rectángulos normalizados que debe evitar, cada uno con `MinX`, `MaxX`, `MinY` y `MaxY`.
- `Performance.PauseWhenHidden`: pausa decisiones de animación y movimiento cuando está oculta.
- `Performance.ReducedMotion`: desactiva el ciclo de animaciones y el desplazamiento autónomo.
- `Dialogue.MaxMessages`: limita el historial.
- `OnQuestion`: función local opcional que devuelve una respuesta de texto.

## Cierre y limpieza

Llama `mascot:Destroy()` al cerrar o reemplazar la interfaz. Esto desconecta los eventos y destruye los elementos creados por Mika.

## Limitaciones de esta primera integración

La base incluye movimiento, arrastre, panel, estados y respuestas locales. Los parpadeos y gestos faciales auténticos dependen de disponer de imágenes faciales separadas; una única ilustración no contiene los fotogramas necesarios para animar ojos y boca de forma real.

## Estado actual de la interfaz

- Mika permanece fija en una posición de pantalla y no se desplaza automáticamente.
- El tamaño inicial del personaje se redujo a 76 × 92 píxeles de interfaz.
- El arrastre está desactivado para mantener la posición estable.
- El panel incluye el control `TOQUE ON / TOQUE OFF`.
- Al desactivar la interacción, tocar a Mika deja de abrir el chat.
- `RightShift` abre o minimiza el panel incluso cuando la interacción está desactivada.
- La preferencia se guarda en `MATRIXHUB/MikaSettings.json` si el executor ofrece `readfile` y `writefile`.
- Se eliminó la letra provisional usada como sustituto del retrato. Si no hay una imagen configurada, no se muestra una M falsa.

La validación realizada hasta ahora es estática. Falta probar el panel, el atajo y el guardado en Roblox con el executor objetivo.
