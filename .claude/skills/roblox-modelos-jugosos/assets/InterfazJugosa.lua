--[[
	InterfazJugosa: kit de interfaz con el acabado gráfico de los simuladores de bloques
	(texto gordo con borde, degradados, bordes gruesos, rebotes), con piezas y disposición propias.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "InterfazJugosa". Se usa desde LocalScripts.
	Uso:      local UI = require(game.ReplicatedStorage.InterfazJugosa)
	          local gui = UI.pantalla("MiHUD")
	          local _, monedas = UI.contador(gui, "🪙", "1.250", "amarillo")

	Piezas: botones, contadores, cintas de título, etiquetas de rareza, barras, ventanas crema,
	ficha de mascota con peana giratoria, mochila en lista, incubadora con eclosión y avisos.
	Nada brilla: el movimiento está en los rebotes (UI.rebote, UI.pop) y en las transiciones.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local UI = {}

UI.FUENTE = Enum.Font.FredokaOne

UI.Colores = {
	Contorno = Color3.fromRGB(21, 21, 31),
	Blanco = Color3.new(1, 1, 1),
	Crema = Color3.fromRGB(255, 246, 226),
	CremaOscura = Color3.fromRGB(244, 222, 184),
	BordePanel = Color3.fromRGB(74, 48, 32),
	Fila = Color3.fromRGB(250, 235, 205),
}

-- Degradado (arriba, abajo) y borde de cada estilo de botón/cinta/contador.
UI.ESTILOS = {
	amarillo = { Color3.fromRGB(255, 226, 70), Color3.fromRGB(255, 160, 20), Color3.fromRGB(150, 80, 8) },
	verde = { Color3.fromRGB(130, 234, 86), Color3.fromRGB(52, 172, 52), Color3.fromRGB(24, 100, 26) },
	rojo = { Color3.fromRGB(255, 104, 104), Color3.fromRGB(222, 44, 56), Color3.fromRGB(128, 18, 30) },
	azul = { Color3.fromRGB(110, 196, 255), Color3.fromRGB(46, 120, 240), Color3.fromRGB(20, 54, 140) },
	morado = { Color3.fromRGB(196, 140, 255), Color3.fromRGB(128, 70, 236), Color3.fromRGB(64, 30, 140) },
	rosa = { Color3.fromRGB(255, 150, 200), Color3.fromRGB(236, 70, 150), Color3.fromRGB(130, 20, 80) },
	turquesa = { Color3.fromRGB(110, 236, 230), Color3.fromRGB(30, 180, 200), Color3.fromRGB(10, 90, 110) },
	madera = { Color3.fromRGB(214, 160, 104), Color3.fromRGB(160, 104, 60), Color3.fromRGB(80, 50, 28) },
}

-- Estilo de cada rareza (mismos ids que Mascotas.RAREZAS).
UI.ESTILO_RAREZA = { comun = "madera", raro = "turquesa", epico = "rosa", legendario = "amarillo", mitico = "morado" }

------------------------------------------------------------------------------- utilidades

local SUFIJOS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
-- 950 → "950"; 1250 → "1.25K"; 4.72e19 → "47.2Qi". Tres cifras significativas.
function UI.numero(n)
	n = tonumber(n) or 0
	if math.abs(n) < 1000 then return tostring(math.floor(n)) end
	local k = 1
	while math.abs(n) >= 1000 and k < #SUFIJOS do
		n = n / 1000
		k = k + 1
	end
	local txt
	if math.abs(n) >= 100 then txt = string.format("%d", math.floor(n))
	elseif math.abs(n) >= 10 then txt = string.format("%.1f", math.floor(n * 10) / 10)
	else txt = string.format("%.2f", math.floor(n * 100) / 100) end
	if string.find(txt, "%.") then
		txt = string.gsub(txt, "0+$", "")
		txt = string.gsub(txt, "%.$", "")
	end
	return txt .. SUFIJOS[k]
end

function UI.marco(props)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then f[k] = v end
	end
	f.Parent = props and props.Parent
	return f
end

function UI.esquinas(obj, radio)
	local c = Instance.new("UICorner")
	c.CornerRadius = radio or UDim.new(0, 16)
	c.Parent = obj
	return c
end

function UI.borde(obj, grosor, color, transparencia)
	local s = Instance.new("UIStroke")
	s.Thickness = grosor or 3
	s.Color = color or UI.Colores.Contorno
	s.Transparency = transparencia or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = obj
	return s
end

function UI.degradado(obj, arriba, abajo, rotacion)
	local g = Instance.new("UIGradient")
	g.Rotation = rotacion or 90
	g.Color = ColorSequence.new(arriba, abajo)
	g.Parent = obj
	return g
end

-- Fondo con degradado del estilo + borde grueso del tono oscuro.
function UI.relleno(obj, estilo, grosor)
	local e = UI.ESTILOS[estilo] or estilo
	obj.BackgroundTransparency = 0
	obj.BackgroundColor3 = UI.Colores.Blanco
	UI.degradado(obj, e[1], e[2])
	return UI.borde(obj, grosor or 4, e[3])
end

-- Texto gordo: blanco (o de color) con borde casi negro. Devuelve el TextLabel.
function UI.texto(parent, texto, props)
	props = props or {}
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = props.Size or UDim2.fromScale(1, 1)
	l.Position = props.Position or UDim2.new()
	l.AnchorPoint = props.AnchorPoint or Vector2.new()
	l.Text = texto
	l.Font = props.Font or UI.FUENTE
	l.TextColor3 = props.Color or UI.Colores.Blanco
	l.TextScaled = true
	l.TextXAlignment = props.Alineacion or Enum.TextXAlignment.Center
	l.ZIndex = props.ZIndex or 1
	local s = Instance.new("UIStroke")
	s.Thickness = props.Grosor or 3
	s.Color = props.ColorBorde or UI.Colores.Contorno
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = l
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = props.Max or 60
	limite.Parent = l
	l.Parent = parent
	return l
end

-- Rebote al pasar el ratón y al pulsar.
function UI.rebote(boton)
	local escala = boton:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Parent = boton
	local function a(v)
		TweenService:Create(escala, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = v }):Play()
	end
	boton.MouseEnter:Connect(function() a(1.06) end)
	boton.MouseLeave:Connect(function() a(1) end)
	boton.MouseButton1Down:Connect(function() a(0.93) end)
	boton.MouseButton1Up:Connect(function() a(1.06) end)
end

function UI.pop(gui, desde)
	local escala = gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Parent = gui
	escala.Scale = desde or 0.8
	TweenService:Create(escala, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

function UI.pantalla(nombre)
	local gui = Instance.new("ScreenGui")
	gui.Name = nombre or "InterfazJugosa"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

------------------------------------------------------------------------------- piezas pequeñas

-- Botón gordo. estilo: amarillo, verde, rojo, azul, morado, rosa, turquesa, madera.
function UI.boton(parent, texto, estilo, tam, emoji)
	local b = Instance.new("TextButton")
	b.Size = tam or UDim2.fromOffset(180, 56)
	b.Text = ""
	b.AutoButtonColor = false
	UI.relleno(b, estilo or "amarillo")
	UI.esquinas(b, UDim.new(0, 16))
	local brillo = UI.marco({ Size = UDim2.new(1, -12, 0.36, 0), Position = UDim2.fromOffset(6, 4), BackgroundTransparency = 0.75, BackgroundColor3 = UI.Colores.Blanco, Parent = b })
	UI.esquinas(brillo, UDim.new(0, 10))
	UI.texto(b, (emoji and (emoji .. " ") or "") .. texto, { Size = UDim2.new(1, -16, 0.68, 0), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 3 })
	UI.rebote(b)
	b.Parent = parent
	return b
end

-- Botón redondo de cerrar.
function UI.botonCerrar(parent)
	local b = UI.boton(parent, "✕", "rojo", UDim2.fromOffset(54, 54))
	b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	return b
end

-- Contador en pastilla: icono en un círculo blanco que sobresale a la izquierda y el valor dentro.
function UI.contador(parent, icono, valor, estilo, posicion)
	local c = UI.marco({ Name = "Contador", Size = UDim2.fromOffset(210, 50), Position = posicion or UDim2.new(), Parent = parent })
	local pastilla = UI.marco({ Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = c })
	UI.relleno(pastilla, estilo or "amarillo", 4)
	UI.esquinas(pastilla, UDim.new(1, 0))
	local circulo = UI.marco({ Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(0, -4), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, ZIndex = 2, Parent = c })
	UI.esquinas(circulo, UDim.new(1, 0))
	UI.borde(circulo, 4, (UI.ESTILOS[estilo or "amarillo"])[3])
	local ic = Instance.new("TextLabel")
	ic.BackgroundTransparency = 1 ic.Size = UDim2.fromScale(0.72, 0.72) ic.Position = UDim2.fromScale(0.14, 0.14)
	ic.Text = icono ic.TextScaled = true ic.ZIndex = 3 ic.Parent = circulo
	local t = UI.texto(pastilla, valor, { Size = UDim2.new(1, -52, 0.7, 0), Position = UDim2.new(0, 42, 0.15, 0), Alineacion = Enum.TextXAlignment.Left, Grosor = 3 })
	return c, t
end

-- Cinta de título: pastilla de color con borde, para coronar ventanas o anunciar algo.
function UI.cinta(parent, texto, estilo, tam)
	local c = UI.marco({ Name = "Cinta", Size = tam or UDim2.fromOffset(300, 64), Parent = parent })
	UI.relleno(c, estilo or "azul", 5)
	UI.esquinas(c, UDim.new(0, 20))
	UI.texto(c, texto, { Size = UDim2.new(1, -30, 0.72, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 4 })
	return c
end

-- Etiqueta pequeña con el nombre de la rareza en su color.
function UI.etiquetaRareza(parent, rareza, nombre, tam)
	local e = UI.marco({ Name = "Rareza", Size = tam or UDim2.fromOffset(130, 30), Parent = parent })
	UI.relleno(e, UI.ESTILO_RAREZA[rareza] or "madera", 3)
	UI.esquinas(e, UDim.new(1, 0))
	UI.texto(e, nombre or rareza, { Size = UDim2.new(1, -14, 0.78, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 2 })
	return e
end

-- Barra de estadística con nombre a la izquierda y valor dentro.
function UI.barra(parent, nombre, valor, maximo, estilo, posicion)
	local f = UI.marco({ Name = "Barra" .. nombre, Size = UDim2.new(1, 0, 0, 34), Position = posicion or UDim2.new(), Parent = parent })
	UI.texto(f, nombre, { Size = UDim2.new(0.34, 0, 0.8, 0), Position = UDim2.fromScale(0, 0.1), Alineacion = Enum.TextXAlignment.Left, Grosor = 3 })
	local pista = UI.marco({ Size = UDim2.new(0.64, 0, 0.8, 0), Position = UDim2.fromScale(0.36, 0.1), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.CremaOscura, Parent = f })
	UI.esquinas(pista, UDim.new(1, 0))
	UI.borde(pista, 3, UI.Colores.BordePanel)
	local relleno = UI.marco({ Size = UDim2.fromScale(math.clamp(valor / math.max(maximo, 1), 0.06, 1), 1), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, Parent = pista })
	local e = UI.ESTILOS[estilo or "verde"]
	UI.degradado(relleno, e[1], e[2])
	UI.esquinas(relleno, UDim.new(1, 0))
	UI.texto(pista, UI.numero(valor), { Size = UDim2.new(1, -16, 0.8, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 2, ZIndex = 2 })
	return f
end

-- Aviso grande que aparece en el centro y se va solo.
function UI.aviso(parent, texto, estilo)
	local c = UI.cinta(parent, texto, estilo or "verde", UDim2.fromOffset(420, 70))
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	c.Position = UDim2.fromScale(0.5, 0.22)
	c.ZIndex = 40
	UI.pop(c, 0.4)
	task.delay(1.8, function() if c.Parent then c:Destroy() end end)
	return c
end

------------------------------------------------------------------------------- modelos en la interfaz

-- ViewportFrame con el modelo encuadrado a 3/4. silueta = negro. girar = vueltas por segundo.
function UI.vistaModelo(parent, modelo, silueta, angulo, girar)
	local vf = Instance.new("ViewportFrame")
	vf.BackgroundTransparency = 1
	vf.Size = UDim2.fromScale(1, 1)
	vf.Ambient = Color3.fromRGB(190, 190, 200)
	vf.LightColor = Color3.fromRGB(255, 255, 255)
	vf.LightDirection = Vector3.new(-0.6, -1, -0.4)
	if silueta then vf.ImageColor3 = Color3.new(0, 0, 0) end
	if modelo then
		local copia = modelo:Clone()
		copia.Parent = vf
		local cf, tam = copia:GetBoundingBox()
		local centro = cf.Position
		local cam = Instance.new("Camera")
		cam.FieldOfView = 30
		local dist = (tam.Magnitude / 2) / math.tan(math.rad(cam.FieldOfView / 2)) * 1.05
		local a = math.rad(angulo or 30)
		local function colocar()
			local dir = (CFrame.Angles(0, a, 0) * Vector3.new(0, 0.3, -1)).Unit
			cam.CFrame = CFrame.lookAt(centro + dir * dist, centro)
		end
		colocar()
		cam.Parent = vf
		vf.CurrentCamera = cam
		if girar then
			local conexion
			conexion = RunService.RenderStepped:Connect(function(dt)
				if not vf.Parent then conexion:Disconnect() return end
				a = a + dt * girar * math.pi * 2
				colocar()
			end)
		end
	end
	vf.Parent = parent
	return vf
end

------------------------------------------------------------------------------- ventanas

-- Ventana crema con borde marrón, cinta de título que sobresale arriba y botón redondo de cerrar.
-- Devuelve ventana y cuerpo (el área útil).
function UI.ventana(parent, titulo, estilo, tam)
	local v = UI.marco({ Name = "Ventana" .. titulo, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53),
		Size = tam or UDim2.fromOffset(640, 440), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, Visible = false, ZIndex = 20, Parent = parent })
	UI.degradado(v, UI.Colores.Crema, UI.Colores.CremaOscura)
	UI.esquinas(v, UDim.new(0, 28))
	UI.borde(v, 6, UI.Colores.BordePanel)
	-- Filo interior claro.
	local filo = UI.marco({ Size = UDim2.new(1, -14, 1, -14), Position = UDim2.fromOffset(7, 7), ZIndex = 20, Parent = v })
	UI.esquinas(filo, UDim.new(0, 22))
	UI.borde(filo, 3, UI.Colores.Blanco, 0.2)

	local cinta = UI.cinta(v, titulo, estilo or "azul", UDim2.fromOffset(300, 66))
	cinta.AnchorPoint = Vector2.new(0.5, 0.5)
	cinta.Position = UDim2.new(0.5, 0, 0, 0)
	cinta.ZIndex = 22
	local cerrar = UI.botonCerrar(v)
	cerrar.AnchorPoint = Vector2.new(0.5, 0.5)
	cerrar.Position = UDim2.new(1, -6, 0, 6)
	cerrar.ZIndex = 22
	cerrar.MouseButton1Click:Connect(function() v.Visible = false end)

	local cuerpo = UI.marco({ Name = "Cuerpo", Position = UDim2.fromOffset(26, 52), Size = UDim2.new(1, -52, 1, -78), ZIndex = 21, Parent = v })
	return v, cuerpo
end

function UI.abrir(ventana)
	ventana.Visible = true
	UI.pop(ventana)
end

-- Ficha de mascota: peana redonda del color de la rareza con el modelo girando, nombre, rareza,
-- nivel, tres barras y botones. datos = { nombre, rareza, nombreRareza, modelo, nivel,
-- ingreso, velocidad, suerte, alEquipar, alSoltar }
function UI.fichaMascota(parent, datos)
	local v, cuerpo = UI.ventana(parent, "Mascota", UI.ESTILO_RAREZA[datos.rareza] or "azul", UDim2.fromOffset(660, 400))
	local peana = UI.marco({ Size = UDim2.fromOffset(250, 250), Position = UDim2.fromOffset(0, 18), BackgroundTransparency = 0, ZIndex = 21, Parent = cuerpo })
	UI.relleno(peana, UI.ESTILO_RAREZA[datos.rareza] or "madera", 5)
	UI.esquinas(peana, UDim.new(1, 0))
	local zona = UI.marco({ Size = UDim2.fromScale(0.86, 0.86), Position = UDim2.fromScale(0.07, 0.04), ZIndex = 22, Parent = peana })
	if datos.modelo then UI.vistaModelo(zona, datos.modelo, false, 25, 0.12) end
	local nivel = UI.marco({ Size = UDim2.fromOffset(86, 40), Position = UDim2.new(0.5, -43, 1, -24), ZIndex = 23, Parent = peana })
	UI.relleno(nivel, "morado", 4)
	UI.esquinas(nivel, UDim.new(1, 0))
	UI.texto(nivel, "Nv. " .. tostring(datos.nivel or 1), { Size = UDim2.new(1, -12, 0.72, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 24 })

	local derecha = UI.marco({ Position = UDim2.fromOffset(276, 10), Size = UDim2.new(1, -276, 1, -10), ZIndex = 21, Parent = cuerpo })
	UI.texto(derecha, datos.nombre or "Mascota", { Size = UDim2.new(1, 0, 0, 52), Alineacion = Enum.TextXAlignment.Left, Grosor = 4, ZIndex = 22 })
	local rz = UI.etiquetaRareza(derecha, datos.rareza, datos.nombreRareza, UDim2.fromOffset(150, 32))
	rz.Position = UDim2.fromOffset(0, 58)
	UI.barra(derecha, "Ingreso", datos.ingreso or 0, datos.maxIngreso or 200, "amarillo", UDim2.fromOffset(0, 110))
	UI.barra(derecha, "Velocidad", datos.velocidad or 0, 100, "azul", UDim2.fromOffset(0, 152))
	UI.barra(derecha, "Suerte", datos.suerte or 0, 100, "verde", UDim2.fromOffset(0, 194))
	local equipar = UI.boton(derecha, "Equipar", "verde", UDim2.fromOffset(160, 54))
	equipar.Position = UDim2.new(0, 0, 1, -62)
	local soltar = UI.boton(derecha, "Soltar", "rojo", UDim2.fromOffset(140, 54))
	soltar.Position = UDim2.new(0, 176, 1, -62)
	if datos.alEquipar then equipar.MouseButton1Click:Connect(datos.alEquipar) end
	if datos.alSoltar then soltar.MouseButton1Click:Connect(datos.alSoltar) end
	return v
end

-- Mochila: lista de mascotas en filas (franja del color de la rareza, miniatura, nombre, rareza, nivel).
-- lista = { {nombre, rareza, nombreRareza, modelo, nivel, equipada}, ... }; alElegir(i) al pulsar una fila.
function UI.mochila(parent, lista, alElegir)
	local v, cuerpo = UI.ventana(parent, "Mochila", "madera", UDim2.fromOffset(560, 470))
	local scroll = Instance.new("ScrollingFrame")
	scroll.BackgroundTransparency = 1
	scroll.Size = UDim2.new(1, 0, 1, -8)
	scroll.Position = UDim2.fromOffset(0, 8)
	scroll.ScrollBarThickness = 8
	scroll.ScrollBarImageColor3 = UI.Colores.BordePanel
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ZIndex = 21
	scroll.Parent = cuerpo
	local l = Instance.new("UIListLayout") l.Padding = UDim.new(0, 10) l.SortOrder = Enum.SortOrder.LayoutOrder l.Parent = scroll
	local pad = Instance.new("UIPadding") pad.PaddingRight = UDim.new(0, 12) pad.PaddingLeft = UDim.new(0, 4) pad.PaddingTop = UDim.new(0, 4) pad.Parent = scroll
	for i, d in ipairs(lista) do
		local fila = Instance.new("TextButton")
		fila.Text = "" fila.AutoButtonColor = false fila.Size = UDim2.new(1, 0, 0, 78) fila.LayoutOrder = i
		fila.BackgroundColor3 = UI.Colores.Fila fila.ZIndex = 21
		UI.esquinas(fila, UDim.new(0, 16))
		UI.borde(fila, 3, UI.Colores.BordePanel)
		local franja = UI.marco({ Size = UDim2.new(0, 14, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, ZIndex = 22, Parent = fila })
		local e = UI.ESTILOS[UI.ESTILO_RAREZA[d.rareza] or "madera"]
		UI.degradado(franja, e[1], e[2])
		UI.esquinas(franja, UDim.new(0, 12))
		local mini = UI.marco({ Size = UDim2.fromOffset(70, 70), Position = UDim2.fromOffset(22, 4), ZIndex = 22, Parent = fila })
		if d.modelo then UI.vistaModelo(mini, d.modelo, false, 35) end
		UI.texto(fila, d.nombre, { Size = UDim2.new(0.5, 0, 0, 34), Position = UDim2.fromOffset(102, 8), Alineacion = Enum.TextXAlignment.Left, Grosor = 3, ZIndex = 22 })
		local rz = UI.etiquetaRareza(fila, d.rareza, d.nombreRareza, UDim2.fromOffset(120, 26))
		rz.Position = UDim2.fromOffset(102, 44)
		UI.texto(fila, "Nv. " .. tostring(d.nivel or 1), { Size = UDim2.fromOffset(90, 34), Position = UDim2.new(1, -150, 0.5, -17), Grosor = 3, ZIndex = 22 })
		if d.equipada then
			local ok = UI.marco({ Size = UDim2.fromOffset(42, 42), Position = UDim2.new(1, -54, 0.5, -21), ZIndex = 22, Parent = fila })
			UI.relleno(ok, "verde", 3)
			UI.esquinas(ok, UDim.new(1, 0))
			UI.texto(ok, "✓", { Size = UDim2.fromScale(0.7, 0.7), Position = UDim2.fromScale(0.15, 0.15), ZIndex = 23 })
		end
		UI.rebote(fila)
		fila.Parent = scroll
		if alElegir then fila.MouseButton1Click:Connect(function() alElegir(i) end) end
	end
	return v
end

-- Incubadora: enseña el huevo y las probabilidades; al pulsar ¡Abrir! el huevo tiembla, hay un
-- destello y aparece la mascota. datos = { huevo = Model, probabilidades = { {nombre, rareza, pct}, ... },
-- abrir = function() return { nombre, rareza, nombreRareza, modelo } end }
-- "abrir" debe pedir el resultado al SERVIDOR (RemoteFunction) si hay algo en juego.
function UI.incubadora(parent, datos)
	local v, cuerpo = UI.ventana(parent, "Incubadora", "turquesa", UDim2.fromOffset(620, 470))
	local zonaHuevo = UI.marco({ Size = UDim2.fromOffset(240, 240), Position = UDim2.new(0.5, -120, 0, 12), ZIndex = 21, Parent = cuerpo })
	local vistaHuevo
	if datos.huevo then vistaHuevo = UI.vistaModelo(zonaHuevo, datos.huevo, false, 20, 0.08) end

	local fila = UI.marco({ Size = UDim2.new(1, 0, 0, 54), Position = UDim2.fromOffset(0, 262), ZIndex = 21, Parent = cuerpo })
	local l = Instance.new("UIListLayout") l.FillDirection = Enum.FillDirection.Horizontal l.Padding = UDim.new(0, 8)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center l.Parent = fila
	for i, p in ipairs(datos.probabilidades or {}) do
		local chip = UI.marco({ Size = UDim2.new(1 / math.max(#datos.probabilidades, 1), -8, 0, 54), LayoutOrder = i, ZIndex = 21, Parent = fila })
		UI.relleno(chip, UI.ESTILO_RAREZA[p[2]] or "madera", 3)
		UI.esquinas(chip, UDim.new(0, 12))
		UI.texto(chip, p[1], { Size = UDim2.new(1, -8, 0.48, 0), Position = UDim2.fromOffset(4, 3), Grosor = 2, ZIndex = 22 })
		UI.texto(chip, p[3] .. "%", { Size = UDim2.new(1, -8, 0.42, 0), Position = UDim2.new(0, 4, 0.52, 0), Grosor = 2, ZIndex = 22 })
	end

	local abrir = UI.boton(cuerpo, "¡Abrir!", "amarillo", UDim2.fromOffset(220, 62), "🥚")
	abrir.AnchorPoint = Vector2.new(0.5, 1)
	abrir.Position = UDim2.new(0.5, 0, 1, -4)
	abrir.ZIndex = 22

	local ocupado = false
	abrir.MouseButton1Click:Connect(function()
		if ocupado or not datos.abrir then return end
		ocupado = true
		-- Tiembla tres veces, cada vez más fuerte.
		for k = 1, 3 do
			for _, ang in ipairs({ 8 * k, -8 * k, 0 }) do
				local t = TweenService:Create(zonaHuevo, TweenInfo.new(0.07, Enum.EasingStyle.Sine), { Rotation = ang })
				t:Play() t.Completed:Wait()
			end
			task.wait(0.15)
		end
		local res = datos.abrir()
		local destello = UI.marco({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, ZIndex = 30, Parent = v })
		UI.esquinas(destello, UDim.new(0, 28))
		TweenService:Create(destello, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
		task.delay(0.5, function() destello:Destroy() end)
		if vistaHuevo then vistaHuevo:Destroy() end
		local vista = UI.vistaModelo(zonaHuevo, res.modelo, false, 25, 0.15)
		UI.pop(zonaHuevo, 0.3)
		fila.Visible = false
		abrir.Visible = false
		local titulo = UI.cinta(cuerpo, "¡" .. res.nombre .. "!", UI.ESTILO_RAREZA[res.rareza] or "verde", UDim2.fromOffset(320, 64))
		titulo.Position = UDim2.new(0.5, -160, 0, 262)
		titulo.ZIndex = 23
		UI.pop(titulo, 0.5)
		local rz = UI.etiquetaRareza(cuerpo, res.rareza, res.nombreRareza, UDim2.fromOffset(150, 32))
		rz.Position = UDim2.new(0.5, -75, 0, 334)
		rz.ZIndex = 23
		local otra = UI.boton(cuerpo, "Otra vez", "verde", UDim2.fromOffset(200, 54))
		otra.AnchorPoint = Vector2.new(0.5, 1) otra.Position = UDim2.new(0.5, 0, 1, -4) otra.ZIndex = 22
		otra.MouseButton1Click:Connect(function()
			vista:Destroy() titulo:Destroy() rz:Destroy() otra:Destroy()
			if datos.huevo then vistaHuevo = UI.vistaModelo(zonaHuevo, datos.huevo, false, 20, 0.08) end
			fila.Visible = true
			abrir.Visible = true
			ocupado = false
		end)
	end)
	return v
end

return UI
