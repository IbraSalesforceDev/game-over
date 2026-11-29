--[[
	InterfazJugosa: kit de interfaz estilo simulador de Roblox (para LocalScripts).

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "InterfazJugosa".
	Uso:      local UI = require(game.ReplicatedStorage.InterfazJugosa)
	          local gui = UI.pantalla("MiHUD")
	          UI.filaStat(gui, "💵", "$47.2Qi", UI.Colores.Dinero)

	Rasgos del estilo (ver references/interfaz.md):
	  - Fuente FredokaOne, texto blanco (o de color) con borde casi negro grueso y redondeado.
	  - Tarjetas y botones con degradado vertical claro→oscuro del mismo tono y borde grueso
	    de ese tono oscurecido. Esquinas muy redondeadas.
	  - Paneles oscuros azul marino con estrellitas; cabeceras de color (naranja en la tienda).
	  - Cada rareza tiene su color de tarjeta. Lo no descubierto es una silueta negra con "???".
	  - Los modelos se muestran en ViewportFrame (silueta = ImageColor3 negro).
	Nada brilla: sin neón, sin destellos permanentes. El "jugo" está en los rebotes al tocar.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local UI = {}

-- Icono de Robux como glifo de texto. Si en tu Studio se ve un cuadrado, cámbialo por "R$".
UI.ICONO_ROBUX = utf8.char(0xE002)
UI.FUENTE = Enum.Font.FredokaOne

UI.Colores = {
	Contorno = Color3.fromRGB(21, 21, 31),
	Blanco = Color3.new(1, 1, 1),
	FondoPanel = Color3.fromRGB(30, 33, 62),
	FondoPanelClaro = Color3.fromRGB(44, 48, 84),
	Dinero = Color3.fromRGB(125, 255, 70),
	Fuerza = Color3.fromRGB(60, 190, 255),
	Contador = Color3.fromRGB(200, 230, 255),
	Probabilidad = Color3.fromRGB(255, 220, 60),
	Oro = Color3.fromRGB(255, 200, 40),
	Diamante = Color3.fromRGB(150, 220, 255),
}

-- Degradado (arriba, abajo) y borde de cada rareza. Mismos ids que Mascotas.RAREZAS.
UI.ESTILO_RAREZA = {
	comun = { Color3.fromRGB(238, 239, 243), Color3.fromRGB(176, 180, 192), Color3.fromRGB(104, 108, 122) },
	no_comun = { Color3.fromRGB(150, 240, 100), Color3.fromRGB(58, 188, 50), Color3.fromRGB(28, 118, 30) },
	raro = { Color3.fromRGB(120, 192, 255), Color3.fromRGB(42, 112, 236), Color3.fromRGB(22, 60, 160) },
	epico = { Color3.fromRGB(216, 142, 255), Color3.fromRGB(150, 62, 236), Color3.fromRGB(88, 30, 160) },
	legendario = { Color3.fromRGB(255, 216, 92), Color3.fromRGB(255, 142, 22), Color3.fromRGB(176, 80, 10) },
	mitico = { Color3.fromRGB(255, 132, 152), Color3.fromRGB(230, 42, 82), Color3.fromRGB(148, 20, 50) },
}

UI.ESTILO_BOTON = {
	amarillo = { Color3.fromRGB(255, 226, 70), Color3.fromRGB(255, 150, 20), Color3.fromRGB(150, 76, 8) },
	rojo = { Color3.fromRGB(255, 96, 96), Color3.fromRGB(220, 40, 52), Color3.fromRGB(128, 18, 30) },
	azul = { Color3.fromRGB(100, 186, 255), Color3.fromRGB(40, 110, 240), Color3.fromRGB(20, 50, 140) },
	verde = { Color3.fromRGB(130, 234, 86), Color3.fromRGB(52, 172, 52), Color3.fromRGB(24, 100, 26) },
	naranja = { Color3.fromRGB(255, 190, 70), Color3.fromRGB(255, 128, 20), Color3.fromRGB(160, 70, 10) },
	oscuro = { Color3.fromRGB(60, 66, 100), Color3.fromRGB(36, 40, 66), Color3.fromRGB(16, 18, 34) },
}

------------------------------------------------------------------------------- utilidades

local SUFIJOS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
-- 2033 → "2033"; 47200 → "47.2K"; 4.72e19 → "47.2Qi". Tres cifras significativas.
function UI.numero(n)
	n = tonumber(n) or 0
	if math.abs(n) < 10000 then return tostring(math.floor(n)) end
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

-- Fondo con degradado + borde: la base de tarjetas y botones.
function UI.relleno(obj, estilo)
	obj.BackgroundTransparency = 0
	obj.BackgroundColor3 = UI.Colores.Blanco
	UI.degradado(obj, estilo[1], estilo[2])
	return UI.borde(obj, 4, estilo[3])
end

-- Texto gordo. Devuelve el TextLabel.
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
	l.TextScaled = props.TextSize == nil
	if props.TextSize then l.TextSize = props.TextSize end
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

-- Rebote al pasar el ratón y al pulsar. Sirve para cualquier GuiButton.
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

function UI.pop(gui)
	local escala = gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Parent = gui
	escala.Scale = 0.85
	TweenService:Create(escala, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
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

-- Estrellitas tenues sobre un panel oscuro.
function UI.estrellas(panel, cantidad)
	local azar = Random.new(7)
	for _ = 1, cantidad or 18 do
		local e = Instance.new("TextLabel")
		e.BackgroundTransparency = 1
		e.Text = azar:NextNumber() < 0.8 and "✦" or "☾"
		e.TextColor3 = UI.Colores.Blanco
		e.TextTransparency = 0.82
		e.TextScaled = true
		local t = azar:NextInteger(10, 22)
		e.Size = UDim2.fromOffset(t, t)
		e.Position = UDim2.fromScale(azar:NextNumber(), azar:NextNumber())
		e.ZIndex = panel.ZIndex
		e.Parent = panel
	end
end

------------------------------------------------------------------------------- botones

-- Botón con degradado y borde. estilo: "amarillo", "rojo", "azul", "verde", "naranja", "oscuro".
function UI.boton(parent, texto, estilo, tam, icono)
	local b = Instance.new("TextButton")
	b.Size = tam or UDim2.fromOffset(180, 56)
	b.Text = ""
	b.AutoButtonColor = false
	UI.relleno(b, UI.ESTILO_BOTON[estilo or "amarillo"])
	UI.esquinas(b, UDim.new(0, 14))
	-- Brillo superior suave (franja clara), típico de estos botones.
	local brillo = UI.marco({ Size = UDim2.new(1, -10, 0.38, 0), Position = UDim2.fromOffset(5, 4), BackgroundTransparency = 0.78, BackgroundColor3 = UI.Colores.Blanco, Parent = b })
	UI.esquinas(brillo, UDim.new(0, 10))
	UI.texto(b, (icono and (icono .. " ") or "") .. texto, { Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 3 })
	UI.rebote(b)
	b.Parent = parent
	return b
end

function UI.botonCerrar(parent)
	local b = UI.boton(parent, "X", "rojo", UDim2.fromOffset(58, 58))
	return b
end

------------------------------------------------------------------------------- modelos en la interfaz

-- Muestra un modelo en un ViewportFrame encuadrado a 3/4. silueta = true lo pinta negro.
function UI.vistaModelo(parent, modelo, silueta, angulo)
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
		local cam = Instance.new("Camera")
		cam.FieldOfView = 30
		local dist = (tam.Magnitude / 2) / math.tan(math.rad(cam.FieldOfView / 2)) * 1.05
		local dir = (CFrame.Angles(0, math.rad(angulo or 30), 0) * Vector3.new(0, 0.3, -1)).Unit
		cam.CFrame = CFrame.lookAt(cf.Position + dir * dist, cf.Position)
		cam.Parent = vf
		vf.CurrentCamera = cam
	end
	vf.Parent = parent
	return vf
end

------------------------------------------------------------------------------- tarjetas

-- Tarjeta del índice: nombre arriba, modelo en medio, rareza abajo. Sin descubrir: silueta y "???".
function UI.tarjetaRareza(parent, datos, tam)
	local estilo = UI.ESTILO_RAREZA[datos.rareza] or UI.ESTILO_RAREZA.comun
	local t = UI.marco({ Name = "Tarjeta", Size = tam or UDim2.fromOffset(150, 150), Parent = parent })
	UI.relleno(t, estilo)
	UI.esquinas(t, UDim.new(0.13, 0))
	-- Filo interior claro: da el aspecto de pieza con relieve.
	local filo = UI.marco({ Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), Parent = t })
	UI.esquinas(filo, UDim.new(0.12, 0))
	UI.borde(filo, 2, UI.Colores.Blanco, 0.55)
	UI.texto(t, datos.descubierto and datos.nombre or "???", { Size = UDim2.new(1, -12, 0.2, 0), Position = UDim2.new(0, 6, 0.04, 0), Grosor = 3, ZIndex = 3 })
	local zona = UI.marco({ Size = UDim2.fromScale(0.86, 0.56), Position = UDim2.fromScale(0.07, 0.24), ZIndex = 2, Parent = t })
	if datos.modelo then UI.vistaModelo(zona, datos.modelo, not datos.descubierto) end
	UI.texto(t, datos.textoRareza or "", { Size = UDim2.new(1, -12, 0.16, 0), Position = UDim2.new(0, 6, 0.8, 0), Grosor = 3, ZIndex = 3 })
	return t
end

-- Tarjeta grande de categoría (zona, mundo): borde blanco, diorama y porcentaje completado.
function UI.tarjetaCategoria(parent, datos, tam)
	local c = datos.color or Color3.fromRGB(255, 110, 20)
	local t = UI.marco({ Name = "Categoria", Size = tam or UDim2.fromOffset(170, 330), BackgroundTransparency = 0, BackgroundColor3 = c, Parent = parent })
	UI.degradado(t, c:Lerp(Color3.new(1, 1, 1), 0.15), c:Lerp(Color3.new(0, 0, 0), 0.1))
	UI.esquinas(t, UDim.new(0, 18))
	UI.borde(t, 5, UI.Colores.Blanco)
	UI.texto(t, datos.nombre, { Size = UDim2.new(1, -16, 0, 44), Position = UDim2.fromOffset(8, 12), Grosor = 4 })
	local zona = UI.marco({ Size = UDim2.new(1, -20, 0.55, 0), Position = UDim2.new(0, 10, 0.2, 0), Parent = t })
	if datos.modelo then UI.vistaModelo(zona, datos.modelo, false, 35) end
	local pct = UI.texto(t, "(" .. tostring(datos.porcentaje or 0) .. "%)", { Size = UDim2.new(1, -16, 0, 46), Position = UDim2.new(0, 8, 1, -60), Grosor = 4 })
	return t, pct
end

-- Barra de progreso: pista oscura, relleno lima→amarillo, "3/8" en el centro e icono al final.
function UI.barraProgreso(parent, actual, total, icono, tam)
	local b = UI.marco({ Name = "Progreso", Size = tam or UDim2.fromOffset(600, 46), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(26, 28, 44), Parent = parent })
	UI.esquinas(b, UDim.new(1, 0))
	UI.borde(b, 4, Color3.fromRGB(14, 15, 26))
	local fill = UI.marco({ Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, Parent = b })
	UI.esquinas(fill, UDim.new(1, 0))
	UI.degradado(fill, Color3.fromRGB(150, 255, 20), Color3.fromRGB(255, 240, 30), 0)
	local etiqueta = UI.texto(b, "", { Size = UDim2.new(0.5, 0, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 3, ZIndex = 2 })
	if icono then
		local ic = Instance.new("TextLabel")
		ic.BackgroundTransparency = 1 ic.Text = icono ic.TextScaled = true
		ic.AnchorPoint = Vector2.new(0.5, 0.5) ic.Position = UDim2.new(1, -10, 0.5, 0) ic.Size = UDim2.new(0, 56, 1.4, 0) ic.ZIndex = 3
		ic.Parent = b
	end
	local function actualizar(a, tot)
		etiqueta.Text = a .. "/" .. tot
		TweenService:Create(fill, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.clamp(a / math.max(tot, 1), 0, 1), 1) }):Play()
	end
	actualizar(actual or 0, total or 1)
	return b, actualizar
end

------------------------------------------------------------------------------- HUD

-- Fila de estadística: icono grande + valor con borde (contador, fuerza, dinero...).
function UI.filaStat(parent, icono, valor, color, posicion)
	local f = UI.marco({ Name = "Stat", Size = UDim2.fromOffset(300, 54), Position = posicion or UDim2.new(), Parent = parent })
	local ic = Instance.new("TextLabel")
	ic.BackgroundTransparency = 1 ic.Text = icono ic.TextScaled = true ic.Size = UDim2.fromOffset(54, 54)
	ic.Parent = f
	local t = UI.texto(f, valor, { Size = UDim2.new(1, -64, 0.9, 0), Position = UDim2.new(0, 64, 0.05, 0), Color = color, Alineacion = Enum.TextXAlignment.Left, Grosor = 4 })
	return f, t
end

-- Ranura de la hotbar: ingreso arriba, modelo, número abajo a la izquierda y etiqueta opcional (ORO, DIAMANTE).
function UI.ranura(parent, datos, tam)
	local r = UI.marco({ Name = "Ranura", Size = tam or UDim2.fromOffset(84, 84), BackgroundTransparency = 0.45, BackgroundColor3 = Color3.fromRGB(26, 30, 44), Parent = parent })
	UI.esquinas(r, UDim.new(0, 10))
	UI.borde(r, 2, Color3.fromRGB(10, 12, 20), 0.35)
	if datos.ingreso then
		UI.texto(r, datos.ingreso, { Size = UDim2.new(1, -6, 0.22, 0), Position = UDim2.fromOffset(3, 3), Color = UI.Colores.Dinero, Grosor = 2, ZIndex = 3 })
	end
	local zona = UI.marco({ Size = UDim2.fromScale(0.8, 0.58), Position = UDim2.fromScale(0.1, 0.24), ZIndex = 2, Parent = r })
	if datos.modelo then UI.vistaModelo(zona, datos.modelo, false, 40) end
	UI.texto(r, tostring(datos.numero or ""), { Size = UDim2.fromOffset(18, 20), Position = UDim2.new(0, 5, 1, -23), Grosor = 2, ZIndex = 3 })
	if datos.etiqueta then
		local color = datos.etiqueta == "ORO" and UI.Colores.Oro or UI.Colores.Diamante
		UI.texto(r, datos.etiqueta, { Size = UDim2.new(0.62, 0, 0, 14), Position = UDim2.new(0.36, 0, 1, -19), Color = color, Grosor = 2, ZIndex = 3 })
	end
	return r
end

-- Hotbar centrada abajo con las ranuras 1-0.
function UI.hotbar(parent, lista)
	local h = UI.marco({ Name = "Hotbar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(#lista * 92, 84), Parent = parent })
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 8)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = h
	for i, d in ipairs(lista) do
		d.numero = d.numero or (i % 10)
		UI.ranura(h, d).LayoutOrder = i
	end
	return h
end

-- Cartel de zona: banda oscura que se difumina a los lados con el nombre en color.
function UI.bannerZona(parent, texto, color, emoji)
	local b = UI.marco({ Name = "BannerZona", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 170), Size = UDim2.new(0.85, 0, 0, 78),
		BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(16, 30, 56), Parent = parent })
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = b
	UI.texto(b, texto .. (emoji and (" " .. emoji) or ""), { Size = UDim2.new(0.6, 0, 0.8, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Color = color or Color3.fromRGB(60, 200, 70), Grosor = 4 })
	return b
end

-- Muestra el cartel de zona unos segundos con una entrada suave.
function UI.anunciarZona(parent, texto, color, emoji, segundos)
	local b = UI.bannerZona(parent, texto, color, emoji)
	UI.pop(b)
	task.delay(segundos or 2.5, function() b:Destroy() end)
	return b
end

-- Pastilla grande arriba: "10.65X" / "SUERTE".
function UI.pastillaMultiplicador(parent, valor, etiqueta)
	local p = UI.marco({ Name = "Multiplicador", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(500, 120),
		BackgroundTransparency = 0.35, BackgroundColor3 = Color3.fromRGB(150, 200, 255), Parent = parent })
	UI.esquinas(p, UDim.new(0, 40))
	UI.borde(p, 2, UI.Colores.Blanco, 0.5)
	local v = UI.texto(p, valor, { Size = UDim2.new(0.8, 0, 0.55, 0), Position = UDim2.new(0.1, 0, 0.08, 0), Grosor = 5, Max = 80 })
	UI.texto(p, etiqueta or "SUERTE", { Size = UDim2.new(0.5, 0, 0.26, 0), Position = UDim2.new(0.25, 0, 0.64, 0), Grosor = 3 })
	return p, v
end

------------------------------------------------------------------------------- ventanas y tienda

-- Ventana con cabecera de color, título, botón de cerrar y cuerpo con scroll sobre fondo estrellado.
-- Devuelve ventana, cuerpo (ScrollingFrame con UIListLayout) y cabecera.
function UI.ventana(parent, titulo, opciones)
	opciones = opciones or {}
	local v = UI.marco({ Name = "Ventana" .. titulo, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = opciones.tam or UDim2.fromScale(0.82, 0.86), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.FondoPanel, Visible = false, ZIndex = 20, Parent = parent })
	local limite = Instance.new("UISizeConstraint") limite.MaxSize = opciones.max or Vector2.new(1000, 760) limite.Parent = v
	UI.esquinas(v, UDim.new(0, 22))
	UI.borde(v, 5)
	UI.estrellas(v, 22)

	local cab = UI.marco({ Name = "Cabecera", Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, ZIndex = 21, Parent = v })
	local estiloCab = UI.ESTILO_BOTON[opciones.color or "naranja"]
	UI.degradado(cab, estiloCab[1], estiloCab[2])
	UI.esquinas(cab, UDim.new(0, 20))
	UI.texto(cab, titulo, { Size = UDim2.new(0.5, 0, 0.7, 0), Position = UDim2.new(0, 28, 0.15, 0), Alineacion = Enum.TextXAlignment.Left, Grosor = 4, ZIndex = 22, Max = 56 })
	local cerrar = UI.botonCerrar(cab)
	cerrar.AnchorPoint = Vector2.new(1, 0.5) cerrar.Position = UDim2.new(1, -14, 0.5, 0) cerrar.ZIndex = 22
	cerrar.MouseButton1Click:Connect(function() v.Visible = false end)

	local cuerpo = Instance.new("ScrollingFrame")
	cuerpo.Name = "Cuerpo"
	cuerpo.BackgroundTransparency = 1
	cuerpo.Position = UDim2.fromOffset(18, 100)
	cuerpo.Size = UDim2.new(1, -36, 1, -116)
	cuerpo.ScrollBarThickness = 8
	cuerpo.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cuerpo.CanvasSize = UDim2.new()
	cuerpo.ZIndex = 21
	cuerpo.Parent = v
	local lista = Instance.new("UIListLayout")
	lista.Padding = UDim.new(0, 16)
	lista.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lista.SortOrder = Enum.SortOrder.LayoutOrder
	lista.Parent = cuerpo

	return v, cuerpo, cab
end

function UI.abrir(ventana)
	ventana.Visible = true
	UI.pop(ventana)
end

-- Separador de sección: pastilla oscura con texto y líneas a los lados ("Destacado").
function UI.seccion(parent, texto, orden)
	local s = UI.marco({ Name = "Seccion", Size = UDim2.new(1, 0, 0, 52), LayoutOrder = orden or 0, Parent = parent })
	for _, x in ipairs({ 0, 0.68 }) do
		UI.marco({ Size = UDim2.new(0.3, 0, 0, 3), Position = UDim2.new(x + 0.01, 0, 0.5, -1), BackgroundTransparency = 0.6, BackgroundColor3 = UI.Colores.Blanco, Parent = s })
	end
	local p = UI.marco({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(240, 48), BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.FondoPanelClaro, Parent = s })
	UI.esquinas(p, UDim.new(1, 0))
	UI.borde(p, 3)
	UI.texto(p, texto, { Size = UDim2.new(1, -24, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 3 })
	return s
end

-- Insignia pequeña ("¡Nuevo!", "LIMITADO"). arcoiris = true pone el borde con degradado de colores.
function UI.insignia(parent, texto, arcoiris, posicion)
	local i = UI.marco({ Name = "Insignia", Size = UDim2.fromOffset(140, 40), Position = posicion or UDim2.new(), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(40, 50, 120), Parent = parent })
	UI.esquinas(i, UDim.new(0, 10))
	local s = UI.borde(i, 4, UI.Colores.Blanco)
	if arcoiris then
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 60)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 230, 90)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(80, 170, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 90, 255)) })
		g.Parent = s
	end
	UI.texto(i, texto, { Size = UDim2.new(1, -14, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Grosor = 3 })
	return i
end

-- Tarjeta destacada de huevo/caja: fondo de color, título grande, botón de probabilidades,
-- fila de premios con su % encima y su multiplicador debajo, y botones de compra ×1 ×3 ×10.
-- datos = { titulo, nuevo, colores = {arriba, abajo}, modeloHuevo, premios = { {prob, modelo, texto}, ... },
--           compras = { {texto = "Comprar x1", precio = 99}, ... }, alComprar = function(i), alProbabilidades = function() }
-- Si se vende por Robux, mostrar las probabilidades es obligatorio en Roblox: no quites ese botón.
function UI.tarjetaHuevo(parent, datos, orden)
	local t = UI.marco({ Name = "TarjetaHuevo", Size = UDim2.new(1, -8, 0, 420), LayoutOrder = orden or 1, BackgroundTransparency = 0, BackgroundColor3 = UI.Colores.Blanco, Parent = parent })
	local c = datos.colores or { Color3.fromRGB(90, 170, 255), Color3.fromRGB(30, 60, 170) }
	UI.degradado(t, c[1], c[2], 75)
	UI.esquinas(t, UDim.new(0, 20))
	UI.borde(t, 5, UI.Colores.Contorno)
	UI.estrellas(t, 10)

	local titulo = UI.texto(t, datos.titulo or "HUEVO", { Size = UDim2.new(0.5, 0, 0, 58), Position = UDim2.fromOffset(24, 18), Alineacion = Enum.TextXAlignment.Left, Grosor = 5, ColorBorde = Color3.fromRGB(16, 22, 60), Max = 54 })
	UI.degradado(titulo, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 210, 255))
	if datos.nuevo then UI.insignia(t, "¡Nuevo!", true, UDim2.new(0.52, 10, 0, 26)) end
	local prob = UI.boton(t, "PROBABILIDADES", "oscuro", UDim2.fromOffset(210, 50))
	prob.AnchorPoint = Vector2.new(1, 0) prob.Position = UDim2.new(1, -20, 0, 20)
	if datos.alProbabilidades then prob.MouseButton1Click:Connect(datos.alProbabilidades) end

	local zonaHuevo = UI.marco({ Size = UDim2.new(0.24, 0, 0, 260), Position = UDim2.new(0, 10, 0, 110), Parent = t })
	if datos.modeloHuevo then UI.vistaModelo(zonaHuevo, datos.modeloHuevo, false, 20) end

	local fila = UI.marco({ Size = UDim2.new(0.72, 0, 0, 160), Position = UDim2.new(0.26, 0, 0, 96), Parent = t })
	local l = Instance.new("UIListLayout") l.FillDirection = Enum.FillDirection.Horizontal l.Padding = UDim.new(0, 10) l.Parent = fila
	local premios = datos.premios or {}
	for i, p in ipairs(premios) do
		local col = UI.marco({ Size = UDim2.new(1 / #premios, -10, 1, 0), LayoutOrder = i, Parent = fila })
		UI.texto(col, p[1], { Size = UDim2.new(1, 0, 0, 30), Color = UI.Colores.Probabilidad, Grosor = 3 })
		local caja = UI.marco({ Size = UDim2.new(1, 0, 1, -36), Position = UDim2.fromOffset(0, 36), BackgroundTransparency = 0.15, BackgroundColor3 = Color3.fromRGB(20, 26, 52), Parent = col })
		UI.esquinas(caja, UDim.new(0, 8))
		local b = UI.borde(caja, 3, Color3.fromRGB(10, 12, 28))
		if i == #premios then
			-- El premio más raro lleva marco de colores.
			b.Color = UI.Colores.Blanco
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 120, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 80, 120)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 60)) })
			g.Parent = b
		end
		local vista = UI.marco({ Size = UDim2.new(1, -8, 0.7, 0), Position = UDim2.fromOffset(4, 4), Parent = caja })
		if p[2] then UI.vistaModelo(vista, p[2], false, 35) end
		UI.texto(caja, p[3] or "", { Size = UDim2.new(1, -8, 0.22, 0), Position = UDim2.new(0, 4, 0.76, 0), Grosor = 2 })
	end

	local filaCompra = UI.marco({ Size = UDim2.new(0.72, 0, 0, 120), Position = UDim2.new(0.26, 0, 0, 280), Parent = t })
	local l2 = Instance.new("UIListLayout") l2.FillDirection = Enum.FillDirection.Horizontal l2.Padding = UDim.new(0, 14) l2.Parent = filaCompra
	local compras = datos.compras or {}
	for i, c2 in ipairs(compras) do
		local col = UI.marco({ Size = UDim2.new(1 / #compras, -14, 1, 0), LayoutOrder = i, Parent = filaCompra })
		UI.texto(col, c2.texto, { Size = UDim2.new(1, 0, 0, 30), Grosor = 3 })
		local b = UI.boton(col, UI.ICONO_ROBUX .. " " .. tostring(c2.precio), "amarillo", UDim2.new(1, 0, 0, 76))
		b.Position = UDim2.fromOffset(0, 36)
		if datos.alComprar then b.MouseButton1Click:Connect(function() datos.alComprar(i) end) end
	end
	return t
end

return UI
