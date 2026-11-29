--[[
	ModeloJugoso: utilidades para construir modelos coloridos y con "jugo" en Roblox.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "ModeloJugoso".
	Uso:      local MJ = require(game.ReplicatedStorage.ModeloJugoso)
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local MJ = {}

MJ.Paleta = {
	Cesped = Color3.fromRGB(98, 214, 60),
	CespedOscuro = Color3.fromRGB(76, 186, 44),
	Tierra = Color3.fromRGB(150, 92, 52),
	TierraOscura = Color3.fromRGB(120, 70, 38),
	Camino = Color3.fromRGB(255, 170, 60),
	Cielo = Color3.fromRGB(80, 190, 255),
	Hielo = Color3.fromRGB(140, 220, 255),
	Oro = Color3.fromRGB(255, 201, 60),
	Moflete = Color3.fromRGB(255, 140, 170),
	Contorno = Color3.fromRGB(20, 20, 28),
	Dinero = Color3.fromRGB(120, 255, 90),
	Blanco = Color3.new(1, 1, 1),
	Pupila = Color3.fromRGB(25, 25, 35),
}

MJ.Rareza = {
	Comun = Color3.fromRGB(184, 194, 204),
	Raro = Color3.fromRGB(63, 169, 255),
	Epico = Color3.fromRGB(180, 85, 255),
	Legendario = Color3.fromRGB(255, 201, 60),
	Mitico = Color3.fromRGB(255, 90, 200),
}

function MJ.aclarar(color, cuanto)
	return color:Lerp(Color3.new(1, 1, 1), cuanto or 0.45)
end

function MJ.oscurecer(color, cuanto)
	return color:Lerp(Color3.new(0, 0, 0), cuanto or 0.2)
end

-- Crea una Part con valores de "juguete". props acepta cualquier propiedad de Part.
function MJ.parte(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = true
	for clave, valor in pairs(props) do
		if clave ~= "Parent" then
			p[clave] = valor
		end
	end
	p.Parent = props.Parent
	return p
end

-- Ojo grande con pupila y brillo. cframe mira hacia donde mira el ojo (-Z es "delante").
function MJ.ojo(parent, cframe, tam)
	MJ.parte({ Name = "Ojo", Shape = Enum.PartType.Ball, Size = Vector3.new(tam, tam, tam),
		Color = MJ.Paleta.Blanco, CFrame = cframe, Parent = parent })
	local tp = tam * 0.62
	MJ.parte({ Name = "Pupila", Shape = Enum.PartType.Ball, Size = Vector3.new(tp, tp, tp),
		Color = MJ.Paleta.Pupila, CFrame = cframe * CFrame.new(0, -tam * 0.04, -tam * 0.24), Parent = parent })
	local tb = tam * 0.22
	MJ.parte({ Name = "Brillo", Shape = Enum.PartType.Ball, Size = Vector3.new(tb, tb, tb),
		Color = MJ.Paleta.Blanco, Material = Enum.Material.Neon,
		CFrame = cframe * CFrame.new(tam * 0.13, tam * 0.13, -tam * 0.47), Parent = parent })
end

-- Suelda todas las piezas del modelo a la raíz (que queda anclada).
-- Así basta con mover/animar la raíz y el resto la sigue.
function MJ.soldar(modelo, raiz)
	modelo.PrimaryPart = raiz
	raiz.Anchored = true
	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("BasePart") and d ~= raiz then
			local w = Instance.new("WeldConstraint")
			w.Part0 = raiz
			w.Part1 = d
			w.Parent = d
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
		end
	end
end

-- Flote suave e infinito (la raíz debe estar anclada). Devuelve el Tween.
function MJ.flotar(raiz, altura, segundos)
	local info = TweenInfo.new(segundos or 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local t = TweenService:Create(raiz, info, { CFrame = raiz.CFrame + Vector3.new(0, altura or 0.4, 0) })
	t:Play()
	return t
end

-- Giro continuo alrededor del eje Y del mundo (anillos, monedas). La parte debe
-- estar anclada y no soldada a nada. Devuelve la conexión (:Disconnect() para parar).
function MJ.girar(parte, segundosPorVuelta)
	local posicion = parte.Position
	local orientacion = parte.CFrame - posicion
	local angulo = 0
	local velocidad = (2 * math.pi) / (segundosPorVuelta or 5)
	return RunService.Heartbeat:Connect(function(dt)
		if not parte.Parent then return end
		angulo = angulo + velocidad * dt
		parte.CFrame = CFrame.new(posicion) * CFrame.Angles(0, angulo, 0) * orientacion
	end)
end

-- "Pop": crece un poco y vuelve con rebote elástico. Ideal al tocar, comer o comprar.
local enPop = setmetatable({}, { __mode = "k" })
function MJ.pop(modelo, fuerza)
	if enPop[modelo] then return end
	enPop[modelo] = true
	local base = modelo:GetScale()
	local escala = Instance.new("NumberValue")
	escala.Value = base
	escala.Changed:Connect(function(v) modelo:ScaleTo(v) end)
	local subir = TweenService:Create(escala, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Value = base * (1 + (fuerza or 0.2)) })
	local bajar = TweenService:Create(escala, TweenInfo.new(0.35, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
		{ Value = base })
	subir.Completed:Connect(function() bajar:Play() end)
	bajar.Completed:Connect(function()
		modelo:ScaleTo(base)
		escala:Destroy()
		enPop[modelo] = nil
	end)
	subir:Play()
end

-- Emisor de partículas en reposo (Rate 0). Úsalo con :Emit(n).
function MJ.chispas(parte, color, textura)
	local att = Instance.new("Attachment")
	att.Parent = parte
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = textura or "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(color or MJ.Paleta.Oro)
	pe.LightEmission = 0.6
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	pe.Lifetime = NumberRange.new(0.5, 0.9)
	pe.Speed = NumberRange.new(6, 11)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Acceleration = Vector3.new(0, -12, 0)
	pe.Rate = 0
	pe.Parent = att
	return pe
end

-- Número/texto que sube y se desvanece encima de una parte ("+$25", "¡CRÍTICO!").
function MJ.numeroFlotante(parte, texto, color)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(5, 1.6)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = parte
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = texto
	lbl.TextScaled = true
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextColor3 = color or MJ.Paleta.Dinero
	local borde = Instance.new("UIStroke")
	borde.Thickness = 3
	borde.Color = MJ.Paleta.Contorno
	borde.Parent = lbl
	lbl.Parent = bb
	bb.Parent = parte
	local info = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bb, info, { StudsOffset = Vector3.new((math.random() - 0.5) * 2, 6, 0) }):Play()
	TweenService:Create(lbl, info, { TextTransparency = 1 }):Play()
	TweenService:Create(borde, info, { Transparency = 1 }):Play()
	Debris:AddItem(bb, 1)
end

-- Lanza una parte en arco desde origen hasta destino en "segundos" (física real, ejecutar en servidor).
function MJ.lanzar(proyectil, origen, destino, segundos)
	local t = segundos or 0.8
	local g = Vector3.new(0, -workspace.Gravity, 0)
	local v = (destino - origen) / t - g * (0.5 * t)
	proyectil.Anchored = false
	proyectil.CFrame = CFrame.new(origen)
	proyectil.Parent = workspace
	if proyectil:CanSetNetworkOwnership() then
		proyectil:SetNetworkOwner(nil)
	end
	proyectil.AssemblyLinearVelocity = v
	proyectil.AssemblyAngularVelocity = Vector3.new(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8))
	Debris:AddItem(proyectil, t + 3)
end

-- Anillo de rareza que gira bajo un modelo. Devuelve la parte del anillo.
function MJ.anilloRareza(parent, posicion, radio, color)
	local anillo = MJ.parte({ Name = "AnilloRareza", Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, radio * 2, radio * 2), Color = color, Material = Enum.Material.Neon,
		Transparency = 0.35, CanCollide = false, CastShadow = false,
		CFrame = CFrame.new(posicion) * CFrame.Angles(0, 0, math.rad(90)), Parent = parent })
	local luz = Instance.new("PointLight")
	luz.Color = color
	luz.Range = radio * 3
	luz.Brightness = 1.5
	luz.Parent = anillo
	return anillo
end

-- Sonido con tono ligeramente aleatorio (para que repetirlo no canse).
function MJ.sonar(parte, id, volumen)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volumen or 0.5
	s.PlaybackSpeed = 0.9 + math.random() * 0.25
	s.Parent = parte
	s:Play()
	Debris:AddItem(s, 3)
	return s
end

-- Suelo a cuadros (para zonas pequeñas; en zonas grandes usa una Part con Texture).
function MJ.sueloAjedrez(parent, origen, casillas, tam, colorA, colorB)
	local carpeta = Instance.new("Model")
	carpeta.Name = "SueloAjedrez"
	for x = 0, casillas - 1 do
		for z = 0, casillas - 1 do
			MJ.parte({ Name = "Casilla", Size = Vector3.new(tam, 1, tam),
				Color = ((x + z) % 2 == 0) and (colorA or MJ.Paleta.Cesped) or (colorB or MJ.Paleta.CespedOscuro),
				CFrame = CFrame.new(origen + Vector3.new(x * tam, 0, z * tam)), Parent = carpeta })
		end
	end
	carpeta.Parent = parent
	return carpeta
end

-- Bloom + saturación: todo se ve más vivo. Ejecutar una vez (servidor o barra de comandos).
function MJ.ambienteJugoso()
	local L = game:GetService("Lighting")
	if not L:FindFirstChild("BloomJugoso") then
		local bloom = Instance.new("BloomEffect")
		bloom.Name = "BloomJugoso"
		bloom.Intensity = 0.6
		bloom.Size = 24
		bloom.Threshold = 0.9
		bloom.Parent = L
	end
	if not L:FindFirstChild("ColorJugoso") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "ColorJugoso"
		cc.Saturation = 0.25
		cc.Contrast = 0.1
		cc.Brightness = 0.03
		cc.Parent = L
	end
	L.ClockTime = 14
	L.Brightness = 2.5
	L.OutdoorAmbient = Color3.fromRGB(170, 170, 190)
end

-- Botón gordo estilo simulador (usar desde un LocalScript). icono: rbxassetid de imagen o nil.
function MJ.botonGordo(parent, texto, icono, colorFondo)
	local b = Instance.new("ImageButton")
	b.Name = "Boton" .. texto
	b.Size = UDim2.fromOffset(110, 110)
	b.BackgroundColor3 = colorFondo or Color3.fromRGB(45, 48, 60)
	b.AutoButtonColor = false
	b.Image = icono or ""
	b.ScaleType = Enum.ScaleType.Fit

	local esquinas = Instance.new("UICorner")
	esquinas.CornerRadius = UDim.new(0.18, 0)
	esquinas.Parent = b

	local borde = Instance.new("UIStroke")
	borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borde.Thickness = 4
	borde.Color = MJ.Paleta.Contorno
	borde.Parent = b

	local relleno = Instance.new("UIPadding")
	relleno.PaddingTop = UDim.new(0, 10)
	relleno.PaddingBottom = UDim.new(0, 26)
	relleno.PaddingLeft = UDim.new(0, 10)
	relleno.PaddingRight = UDim.new(0, 10)
	relleno.Parent = b

	local etiqueta = Instance.new("TextLabel")
	etiqueta.BackgroundTransparency = 1
	etiqueta.AnchorPoint = Vector2.new(0.5, 0)
	etiqueta.Position = UDim2.new(0.5, 0, 1, -6)
	etiqueta.Size = UDim2.new(1.4, 0, 0, 34)
	etiqueta.Text = texto
	etiqueta.TextScaled = true
	etiqueta.Font = Enum.Font.LuckiestGuy
	etiqueta.TextColor3 = MJ.Paleta.Blanco
	local degradado = Instance.new("UIGradient")
	degradado.Rotation = 90
	degradado.Color = ColorSequence.new(Color3.fromRGB(255, 236, 120), Color3.fromRGB(255, 140, 30))
	degradado.Parent = etiqueta
	local bordeTexto = Instance.new("UIStroke")
	bordeTexto.Thickness = 3
	bordeTexto.Color = MJ.Paleta.Contorno
	bordeTexto.Parent = etiqueta
	etiqueta.Parent = b

	local escala = Instance.new("UIScale")
	escala.Parent = b
	local function a(valor)
		TweenService:Create(escala, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = valor }):Play()
	end
	b.MouseEnter:Connect(function() a(1.08) end)
	b.MouseLeave:Connect(function() a(1) end)
	b.MouseButton1Down:Connect(function() a(0.92) end)
	b.MouseButton1Up:Connect(function() a(1.08) end)

	b.Parent = parent
	return b
end

return MJ
