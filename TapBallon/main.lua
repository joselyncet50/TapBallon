display.setStatusBar(display.HiddenStatusBar)

local estadoJuego = "menu"
local puntuacion = 0
local highScore = 0
local velocidad = 2
local direccionX = 1
local direccionY = 1
local tiempoRestante = 30
local temporizador


local fondoImagen = display.newImageRect("fondo.jpeg",
    display.contentWidth, display.contentHeight)
fondoImagen.x = display.contentCenterX
fondoImagen.y = display.contentCenterY


local fondoTouch = display.newRect(
    display.contentCenterX,
    display.contentCenterY,
    display.contentWidth,
    display.contentHeight
)
fondoTouch.isVisible = false
fondoTouch.isHitTestable = true


local marcador = display.newText("", display.contentCenterX, 40,
    native.systemFont, 28)
marcador:setFillColor(0,0,0)


local textoTiempo = display.newText("", display.contentCenterX, 80,
    native.systemFont, 24)
textoTiempo:setFillColor(0,0,0)

-- Círculo
local circulo = display.newImageRect("circulo.jpeg", 80, 80)
circulo.x = display.contentCenterX
circulo.y = display.contentCenterY

-------------------------------------------------

local function cambiarEstado(nuevoEstado)

    estadoJuego = nuevoEstado

    if estadoJuego == "menu" then
        marcador.text = "Toca para comenzar"
        textoTiempo.text = ""

    elseif estadoJuego == "jugando" then
        
        puntuacion = 0
        velocidad = 2
        direccionX = 1
        direccionY = 1
        tiempoRestante = 30
        
        circulo.width = 80
        circulo.height = 80
        
        marcador.text = "Puntos: 0"
        textoTiempo.text = "Tiempo: " .. tiempoRestante

        circulo.x = math.random(80, display.contentWidth - 80)
        circulo.y = math.random(80, display.contentHeight - 80)

        -- Temporizador
        temporizador = timer.performWithDelay(1000, function()
            tiempoRestante = tiempoRestante - 1
            textoTiempo.text = "Tiempo: " .. tiempoRestante
            
            if tiempoRestante <= 0 then
                if temporizador then
                    timer.cancel(temporizador)
                    temporizador = nil
                end
                cambiarEstado("gameover")
            end
        end, 0)

    elseif estadoJuego == "gameover" then
        
        if puntuacion > highScore then
            highScore = puntuacion
        end

        marcador.text = "Game Over\nPuntos: " .. puntuacion ..
                        "\nRécord: " .. highScore
        textoTiempo.text = ""
    end
end

-------------------------------------------------

local function moverCirculo()

    if estadoJuego ~= "jugando" then return end

    circulo.x = circulo.x + velocidad * direccionX
    circulo.y = circulo.y + velocidad * direccionY

    if circulo.x >= display.contentWidth - circulo.width/2 
        or circulo.x <= circulo.width/2 then
        direccionX = -direccionX
    end

    if circulo.y >= display.contentHeight - circulo.height/2 
        or circulo.y <= circulo.height/2 then
        direccionY = -direccionY
    end
end

-------------------------------------------------

local function tocarCirculo(event)

    if estadoJuego ~= "jugando" then return true end

    if event.phase == "began" then
        
        puntuacion = puntuacion + 1
        marcador.text = "Puntos: " .. puntuacion

        circulo.x = math.random(80, display.contentWidth - 80)
        circulo.y = math.random(80, display.contentHeight - 80)

        -- Aumenta velocidad cada 5 puntos
        if puntuacion % 5 == 0 then
            velocidad = velocidad + 1
        end

        -- Reduce tamaño progresivamente
        if circulo.width > 30 then
            circulo.width = circulo.width - 5
            circulo.height = circulo.height - 5
        end
    end

    return true
end

-------------------------------------------------

local function tocarFondo(event)

    if event.phase ~= "began" then return end

    if estadoJuego == "menu" then
        cambiarEstado("jugando")
    end
end

-------------------------------------------------

Runtime:addEventListener("enterFrame", moverCirculo)
circulo:addEventListener("touch", tocarCirculo)
fondoTouch:addEventListener("touch", tocarFondo)

cambiarEstado("menu")