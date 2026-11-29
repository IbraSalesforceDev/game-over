--[[
	Interfaz estilo simulador para el mundo de ejemplo.

	Dónde va: LocalScript en StarterPlayer > StarterPlayerScripts.
	Necesita: ModeloJugoso y Mascotas en ReplicatedStorage, y el servidor (mundo-servidor.lua),
	que crea la carpeta ReplicatedStorage.RemotosJugosos.

	Qué pinta: dinero arriba con pop al subir, evento con cuenta atrás, botones gordos
	(Índice y Tienda a la izquierda, Animales a la derecha, ¡Lanzar! abajo a la derecha),
	colección "1/4" con la siguiente meta abajo a la izquierda, avisos grandes y paneles.
	Tecla F o botón X del mando: lanzar.
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")

local MJ = require(RS:WaitForChild("ModeloJugoso"))
local Mascotas = require(RS:WaitForChild("Mascotas"))
local remotos = RS:WaitForChild("RemotosJugosos")
local jugador = Players.LocalPlayer

MJ.iniciarGirosCliente()

local gui = Instance.new("ScreenGui")
gui.Name = "HUDJugoso"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = jugador:WaitForChild("PlayerGui")

local function marco(props)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	for k, v in pairs(props) do f[k] = v end
	return f
end
local function esquinas(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(0, 14)
	c.Parent = obj
end
local function bordeUI(obj, grosor)
	local s = Instance.new("UIStroke")
	s.Thickness = grosor or 3
	s.Color = MJ.Paleta.Contorno
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
end

------------------------------------------------------------------------------- dinero
local pastilla = marco({ Name = "Dinero", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14),
	Size = UDim2.fromOffset(240, 58), BackgroundTransparency = 0.45, BackgroundColor3 = MJ.Paleta.Contorno, Parent = gui })
esquinas(pastilla, UDim.new(1, 0)) bordeUI(pastilla, 3)
local moneda = marco({ Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 0, BackgroundColor3 = MJ.Paleta.Oro, Parent = pastilla })
esquinas(moneda, UDim.new(1, 0)) bordeUI(moneda, 3)
local brilloMoneda = Instance.new("UIGradient")
brilloMoneda.Rotation = 45
brilloMoneda.Color = ColorSequence.new(Color3.fromRGB(255, 246, 176), Color3.fromRGB(217, 144, 15))
brilloMoneda.Parent = moneda
local textoDinero = MJ.textoGordo(marco({ Position = UDim2.fromOffset(60, 6), Size = UDim2.new(1, -72, 1, -12), Parent = pastilla }), "$0", Enum.Font.FredokaOne, MJ.Paleta.Blanco, 4)
textoDinero.TextXAlignment = Enum.TextXAlignment.Left

local eventoMarco = marco({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 80), Size = UDim2.fromOffset(380, 30), Parent = gui })
local textoEvento = MJ.textoGordo(eventoMarco, "", Enum.Font.FredokaOne, Color3.fromRGB(111, 216, 255), 3)

------------------------------------------------------------------------------- botones
local colIzq = marco({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.45, 0), Size = UDim2.fromOffset(110, 270), Parent = gui })
local lista = Instance.new("UIListLayout") lista.Padding = UDim.new(0, 38) lista.Parent = colIzq
local botonIndice = MJ.botonGordo(colIzq, "Índice", "📘", 96)
local botonTienda = MJ.botonGordo(colIzq, "Tienda", "🧺", 96)
local aviso = Instance.new("TextLabel")
aviso.Size = UDim2.fromOffset(28, 28) aviso.Position = UDim2.new(1, -16, 0, -10) aviso.BackgroundColor3 = Color3.fromRGB(255, 59, 71)
aviso.Text = "!" aviso.Font = Enum.Font.FredokaOne aviso.TextSize = 20 aviso.TextColor3 = MJ.Paleta.Blanco aviso.Visible = false aviso.ZIndex = 3
esquinas(aviso, UDim.new(1, 0)) bordeUI(aviso, 3)
aviso.Parent = botonTienda

local colDer = marco({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.45, 0), Size = UDim2.fromOffset(110, 130), Parent = gui })
local botonAnimales = MJ.botonGordo(colDer, "Animales", "🐾", 96)

local botonLanzar = MJ.botonGordo(gui, "¡Lanzar!", "🍎", 104, Color3.fromRGB(255, 79, 126))
botonLanzar.AnchorPoint = Vector2.new(1, 1)
botonLanzar.Position = UDim2.new(1, -26, 1, -46)
botonLanzar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5, 0)

------------------------------------------------------------------------------- colección y meta
local progreso = marco({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(300, 110), Parent = gui })
local filaCol = marco({ Size = UDim2.new(1, 0, 0, 48), Parent = progreso })
local cubo = Instance.new("TextLabel")
cubo.BackgroundTransparency = 1 cubo.Size = UDim2.fromOffset(48, 48) cubo.Text = "🧊" cubo.TextScaled = true cubo.Parent = filaCol
local textoColeccion = MJ.textoGordo(marco({ Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -56, 1, 0), Parent = filaCol }), "1/4", Enum.Font.FredokaOne, MJ.Paleta.Blanco, 4)
textoColeccion.TextXAlignment = Enum.TextXAlignment.Left
local cajaMeta = marco({ Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 0.4, BackgroundColor3 = MJ.Paleta.Contorno, Parent = progreso })
esquinas(cajaMeta, UDim.new(0, 10))
local textoMeta = Instance.new("TextLabel")
textoMeta.BackgroundTransparency = 1 textoMeta.Position = UDim2.fromOffset(10, 4) textoMeta.Size = UDim2.new(1, -20, 0, 22)
textoMeta.Font = Enum.Font.FredokaOne textoMeta.TextSize = 16 textoMeta.TextColor3 = MJ.Paleta.Blanco textoMeta.TextXAlignment = Enum.TextXAlignment.Left
textoMeta.Parent = cajaMeta
local barra = marco({ Position = UDim2.fromOffset(10, 30), Size = UDim2.new(1, -20, 0, 12), BackgroundTransparency = 0.8, BackgroundColor3 = MJ.Paleta.Blanco, Parent = cajaMeta })
esquinas(barra, UDim.new(1, 0)) bordeUI(barra, 2)
local relleno = marco({ Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0, BackgroundColor3 = MJ.Paleta.Dinero, Parent = barra })
esquinas(relleno, UDim.new(1, 0))

------------------------------------------------------------------------------- avisos grandes
local avisoGrande = marco({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.new(0.8, 0, 0, 64), Visible = false, Parent = gui })
local textoAviso = MJ.textoGordo(avisoGrande, "", Enum.Font.LuckiestGuy, MJ.Paleta.Blanco, 5)
local gradAviso = Instance.new("UIGradient") gradAviso.Rotation = 90
gradAviso.Color = ColorSequence.new(Color3.fromRGB(255, 236, 120), Color3.fromRGB(255, 140, 30)) gradAviso.Parent = textoAviso
local escalaAviso = Instance.new("UIScale") escalaAviso.Parent = avisoGrande
local idAviso = 0
local function avisar(texto)
	idAviso = idAviso + 1
	local mio = idAviso
	textoAviso.Text = texto
	avisoGrande.Visible = true
	escalaAviso.Scale = 0.5
	TweenService:Create(escalaAviso, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(1.8, function() if idAviso == mio then avisoGrande.Visible = false end end)
end

------------------------------------------------------------------------------- estado
local function tuyos()
	local t = {}
	for id in string.gmatch(RS:GetAttribute("Tuyos") or "", "[^,]+") do t[id] = true end
	return t
end
local function dinero()
	local s = jugador:FindFirstChild("leaderstats")
	return s and s:FindFirstChild("Dinero") and s.Dinero.Value or 0
end
local function pintar()
	local d, t = dinero(), tuyos()
	textoDinero.Text = "$" .. d
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	textoColeccion.Text = n .. "/" .. #Mascotas.ESPECIES
	local siguiente
	for _, e in ipairs(Mascotas.ESPECIES) do
		if not t[e.id] then siguiente = e break end
	end
	if siguiente then
		local falta = math.max(0, siguiente.precio - d)
		textoMeta.Text = falta > 0 and ("Siguiente: " .. siguiente.nombre .. " · te faltan $" .. falta) or ("¡Ya puedes comprar el " .. siguiente.nombre .. "!")
		relleno.Size = UDim2.fromScale(math.clamp(d / siguiente.precio, 0, 1), 1)
	else
		textoMeta.Text = "¡Colección completa!"
		relleno.Size = UDim2.fromScale(1, 1)
	end
	local asequible = false
	for _, e in ipairs(Mascotas.ESPECIES) do if not t[e.id] and d >= e.precio then asequible = true end end
	for _, m in ipairs(Mascotas.MEJORAS) do if not jugador:GetAttribute("Mejora_" .. m.id) and d >= m.precio then asequible = true end end
	aviso.Visible = asequible
end

local anterior = 0
task.spawn(function()
	local dineroValor = jugador:WaitForChild("leaderstats"):WaitForChild("Dinero")
	dineroValor:GetPropertyChangedSignal("Value"):Connect(function()
		if dineroValor.Value > anterior then MJ.popGui(pastilla) end
		anterior = dineroValor.Value
		pintar()
	end)
	pintar()
end)
RS:GetAttributeChangedSignal("Tuyos"):Connect(pintar)
RS:GetAttributeChangedSignal("EventoTexto"):Connect(function()
	textoEvento.Text = RS:GetAttribute("EventoTexto") or ""
	textoEvento.TextColor3 = RS:GetAttribute("EventoActivo") and MJ.Paleta.Blanco or Color3.fromRGB(111, 216, 255)
end)

------------------------------------------------------------------------------- paneles
local velo = marco({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.5, BackgroundColor3 = Color3.fromRGB(10, 14, 30), Visible = false, ZIndex = 10, Parent = gui })
local panel = marco({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.8),
	BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(44, 48, 70), ZIndex = 11, Parent = velo })
local limite = Instance.new("UISizeConstraint") limite.MaxSize = Vector2.new(580, 470) limite.Parent = panel
esquinas(panel, UDim.new(0, 24)) bordeUI(panel, 5)
local tituloPanel = MJ.textoGordo(marco({ Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -90, 0, 44), ZIndex = 12, Parent = panel }), "", Enum.Font.LuckiestGuy, MJ.Paleta.Blanco, 4)
tituloPanel.TextXAlignment = Enum.TextXAlignment.Left tituloPanel.ZIndex = 12
local cerrar = Instance.new("TextButton")
cerrar.AnchorPoint = Vector2.new(1, 0) cerrar.Position = UDim2.new(1, -14, 0, 14) cerrar.Size = UDim2.fromOffset(46, 46)
cerrar.BackgroundColor3 = Color3.fromRGB(255, 79, 94) cerrar.Text = "X" cerrar.Font = Enum.Font.FredokaOne cerrar.TextSize = 24 cerrar.TextColor3 = MJ.Paleta.Blanco cerrar.ZIndex = 12
esquinas(cerrar) bordeUI(cerrar, 4)
cerrar.Parent = panel
local contenido = Instance.new("ScrollingFrame")
contenido.Position = UDim2.fromOffset(16, 70) contenido.Size = UDim2.new(1, -32, 1, -86) contenido.BackgroundTransparency = 1
contenido.ScrollBarThickness = 6 contenido.AutomaticCanvasSize = Enum.AutomaticSize.Y contenido.CanvasSize = UDim2.new() contenido.ZIndex = 12
contenido.Parent = panel
local rejilla = Instance.new("UIGridLayout")
rejilla.CellSize = UDim2.fromOffset(162, 150) rejilla.CellPadding = UDim2.fromOffset(12, 12) rejilla.SortOrder = Enum.SortOrder.LayoutOrder
rejilla.Parent = contenido

local function tarjeta(orden, nombre, colorChip, textoChip, dato, textoBoton, activo, alPulsar)
	local t = marco({ BackgroundTransparency = 0.88, BackgroundColor3 = MJ.Paleta.Blanco, LayoutOrder = orden, ZIndex = 12, Parent = contenido })
	esquinas(t, UDim.new(0, 16)) bordeUI(t, 3)
	local function linea(y, alto, texto, fuente, tamTexto, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1 l.Position = UDim2.fromOffset(10, y) l.Size = UDim2.new(1, -20, 0, alto)
		l.Text = texto l.Font = fuente l.TextSize = tamTexto l.TextColor3 = color or MJ.Paleta.Blanco
		l.TextXAlignment = Enum.TextXAlignment.Left l.TextWrapped = true l.ZIndex = 13 l.Parent = t
		return l
	end
	linea(8, 24, nombre, Enum.Font.FredokaOne, 20)
	if textoChip then
		local chip = linea(34, 18, " " .. string.upper(textoChip) .. " ", Enum.Font.FredokaOne, 12, MJ.Paleta.Contorno)
		chip.BackgroundTransparency = 0 chip.BackgroundColor3 = colorChip chip.AutomaticSize = Enum.AutomaticSize.X chip.Size = UDim2.fromOffset(0, 18)
		esquinas(chip, UDim.new(1, 0))
	end
	linea(56, 40, dato, Enum.Font.Gotham, 13, Color3.fromRGB(215, 218, 235))
	if textoBoton then
		local b = Instance.new("TextButton")
		b.Position = UDim2.new(0, 10, 1, -42) b.Size = UDim2.new(1, -20, 0, 34)
		b.BackgroundColor3 = activo and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(85, 90, 112)
		b.Text = textoBoton b.Font = Enum.Font.FredokaOne b.TextSize = 16 b.TextColor3 = MJ.Paleta.Blanco b.AutoButtonColor = activo b.ZIndex = 13
		esquinas(b, UDim.new(0, 12)) bordeUI(b, 3)
		b.Parent = t
		if activo then b.MouseButton1Click:Connect(alPulsar) end
	end
end

local abrirPanel
local function comprar(id)
	local ok, msg = remotos.Comprar:InvokeServer(id)
	if ok then velo.Visible = false else avisar(msg or "No se pudo") end
end

abrirPanel = function(tipo)
	for _, x in ipairs(contenido:GetChildren()) do
		if not x:IsA("UIGridLayout") then x:Destroy() end
	end
	local t, d = tuyos(), dinero()
	if tipo == "tienda" then
		tituloPanel.Text = "Tienda"
		for i, e in ipairs(Mascotas.ESPECIES) do
			local rz = Mascotas.RAREZAS[e.rareza]
			local boton, activo
			if t[e.id] then boton, activo = "Ya es tuyo", false
			elseif d >= e.precio then boton, activo = "Comprar $" .. e.precio, true
			else boton, activo = "Te faltan $" .. (e.precio - d), false end
			tarjeta(i, e.nombre, rz.color, rz.nombre, "$" .. e.recompensa .. " por bocado", boton, activo, function() comprar(e.id) end)
		end
		for i, m in ipairs(Mascotas.MEJORAS) do
			local tiene = jugador:GetAttribute("Mejora_" .. m.id)
			local boton, activo
			if tiene then boton, activo = "Ya la tienes", false
			elseif d >= m.precio then boton, activo = "Comprar $" .. m.precio, true
			else boton, activo = "Te faltan $" .. (m.precio - d), false end
			tarjeta(100 + i, m.nombre, nil, nil, m.texto, boton, activo, function() comprar(m.id) end)
		end
	else
		local soloTuyos = tipo == "animales"
		tituloPanel.Text = soloTuyos and "Tus animales" or "Índice"
		for i, e in ipairs(Mascotas.ESPECIES) do
			if not soloTuyos or t[e.id] then
				local rz = Mascotas.RAREZAS[e.rareza]
				tarjeta(i, t[e.id] and e.nombre or "???", rz.color, rz.nombre,
					t[e.id] and ("$" .. e.recompensa .. " por bocado") or ("Se desbloquea por $" .. e.precio))
			end
		end
	end
	velo.Visible = true
end

cerrar.MouseButton1Click:Connect(function() velo.Visible = false end)
botonTienda.MouseButton1Click:Connect(function() abrirPanel("tienda") end)
botonIndice.MouseButton1Click:Connect(function() abrirPanel("indice") end)
botonAnimales.MouseButton1Click:Connect(function() abrirPanel("animales") end)
botonLanzar.MouseButton1Click:Connect(function() remotos.Lanzar:FireServer() end)
remotos.Aviso.OnClientEvent:Connect(avisar)
remotos.AbrirTienda.OnClientEvent:Connect(function() abrirPanel("tienda") end)

ContextActionService:BindAction("LanzarFruta", function(_, estadoEntrada)
	if estadoEntrada == Enum.UserInputState.Begin then remotos.Lanzar:FireServer() end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.F, Enum.KeyCode.ButtonX)

pintar()
