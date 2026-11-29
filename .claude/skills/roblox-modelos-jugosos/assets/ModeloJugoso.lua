--[[
	ModeloJugoso: utilidades para construir modelos coloridos y con "jugo" en Roblox.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "ModeloJugoso".
	Uso:      local MJ = require(game.ReplicatedStorage.ModeloJugoso)
	          MJ.configurar({ texturaStuds = "rbxassetid://...", texturaTierra = "rbxassetid://..." })

	Las texturas son opcionales: sin ellas las piezas usan color plano y SurfaceType.Studs.
	Se suben desde Studio (Asset Manager > Importar) con los PNG de assets/texturas de la skill.
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local MJ = {}

MJ.ETIQUETA_GIRO = "GiroJugoso" -- el LocalScript del cliente hace girar lo que lleve esta etiqueta

MJ.Texturas = { Studs = nil, Tierra = nil }

function MJ.configurar(opciones)
	opciones = opciones or {}
	if opciones.texturaStuds and opciones.texturaStuds ~= "" then MJ.Texturas.Studs = opciones.texturaStuds end
	if opciones.texturaTierra and opciones.texturaTierra ~= "" then MJ.Texturas.Tierra = opciones.texturaTierra end
end

MJ.Paleta = {
	Cesped = Color3.fromRGB(99, 217, 58),
	CespedOscuro = Color3.fromRGB(82, 198, 45),
	Tierra = Color3.fromRGB(142, 86, 49),
	Camino = Color3.fromRGB(255, 173, 61),
	Cielo = Color3.fromRGB(80, 190, 255),
	Hielo = Color3.fromRGB(127, 208, 255),
	Oro = Color3.fromRGB(255, 201, 60),
	Moflete = Color3.fromRGB(255, 140, 170),
	Contorno = Color3.fromRGB(21, 21, 31),
	Dinero = Color3.fromRGB(125, 255, 92),
	Blanco = Color3.new(1, 1, 1),
	Pupila = Color3.fromRGB(25, 25, 42),
	Madera = Color3.fromRGB(201, 140, 82),
	MaderaOscura = Color3.fromRGB(138, 90, 50),
}

MJ.Rareza = {
	Comun = Color3.fromRGB(184, 194, 204),
	Raro = Color3.fromRGB(63, 169, 255),
	Epico = Color3.fromRGB(180, 85, 255),
	Legendario = Color3.fromRGB(255, 201, 60),
	Mitico = Color3.fromRGB(255, 90, 200),
}

function MJ.aclarar(color, cuanto) return color:Lerp(Color3.new(1, 1, 1), cuanto or 0.45) end
function MJ.oscurecer(color, cuanto) return color:Lerp(Color3.new(0, 0, 0), cuanto or 0.2) end

------------------------------------------------------------------------------- piezas

local function aplicar(p, props)
	for clave, valor in pairs(props) do
		if clave ~= "Parent" then p[clave] = valor end
	end
	p.Parent = props.Parent
	return p
end

local function base(p)
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

-- Part con valores de "juguete". props acepta cualquier propiedad de Part.
function MJ.parte(props)
	return aplicar(base(Instance.new("Part")), props)
end

-- Elipsoide: Part con SpecialMesh de esfera, que sí admite tamaños no uniformes.
function MJ.elipsoide(props)
	local p = MJ.parte(props)
	local malla = Instance.new("SpecialMesh")
	malla.MeshType = Enum.MeshType.Sphere
	malla.Parent = p
	return p
end

function MJ.cuna(props)
	return aplicar(base(Instance.new("WedgePart")), props)
end

-- Cilindro de pie: en Roblox el eje del cilindro es X, así que se gira 90° en Z.
function MJ.cilindro(props, diametro, alto, centro)
	props.Shape = Enum.PartType.Cylinder
	props.Size = Vector3.new(alto, diametro, diametro)
	props.CFrame = CFrame.new(centro) * CFrame.Angles(0, 0, math.rad(90))
	return MJ.parte(props)
end

-- Studs en las caras indicadas (por defecto, arriba), teñidos con el color de la pieza.
function MJ.studs(parte, caras, studsPorTesela)
	caras = caras or { Enum.NormalId.Top }
	if not MJ.Texturas.Studs then
		parte.TopSurface = Enum.SurfaceType.Studs
		return
	end
	for _, cara in ipairs(caras) do
		local t = Instance.new("Texture")
		t.Texture = MJ.Texturas.Studs
		t.Face = cara
		t.StudsPerTileU = studsPorTesela or 8
		t.StudsPerTileV = studsPorTesela or 8
		t.Color3 = parte.Color
		t.Parent = parte
	end
end

-- Tierra pixelada en los cuatro lados, teñida con el color de la pieza.
function MJ.lateralesTierra(parte)
	if not MJ.Texturas.Tierra then return end
	for _, cara in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
		local t = Instance.new("Texture")
		t.Texture = MJ.Texturas.Tierra
		t.Face = cara
		t.StudsPerTileU = 8
		t.StudsPerTileV = 8
		t.Color3 = parte.Color
		t.Parent = parte
	end
end

-- Ojo grande con pupila y brillo. cframe mira hacia donde mira el ojo (-Z es "delante").
function MJ.ojo(parent, cframe, tam)
	local carpeta = Instance.new("Model")
	carpeta.Name = "Ojo"
	MJ.parte({ Name = "Blanco", Shape = Enum.PartType.Ball, Size = Vector3.new(tam, tam, tam),
		Color = MJ.Paleta.Blanco, CFrame = cframe, Parent = carpeta })
	local tp = tam * 0.62
	MJ.parte({ Name = "Pupila", Shape = Enum.PartType.Ball, Size = Vector3.new(tp, tp, tp),
		Color = MJ.Paleta.Pupila, CFrame = cframe * CFrame.new(0, -tam * 0.04, -tam * 0.24), Parent = carpeta })
	local tb = tam * 0.22
	MJ.parte({ Name = "Brillo", Shape = Enum.PartType.Ball, Size = Vector3.new(tb, tb, tb),
		Color = MJ.Paleta.Blanco, Material = Enum.Material.Neon,
		CFrame = cframe * CFrame.new(tam * 0.13, tam * 0.13, -tam * 0.47), Parent = carpeta })
	carpeta.Parent = parent
	return carpeta
end

function MJ.mofletes(parent, cframeCabeza, separacion, tam, z)
	for _, s in ipairs({ -1, 1 }) do
		MJ.elipsoide({ Name = "Moflete", Size = Vector3.new(tam, tam * 0.7, tam * 0.5), Color = MJ.Paleta.Moflete,
			Transparency = 0.3, CFrame = cframeCabeza * CFrame.new(s * separacion, -tam * 0.75, z), Parent = parent })
	end
end

-- Suelda todas las piezas del modelo a la raíz (que queda anclada).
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

-- Marca algo para que el cliente lo haga girar (anillos, rombos, monedas). Más barato que girar en el servidor.
function MJ.marcarGiro(instancia, vueltasPorSegundo)
	instancia:SetAttribute("VelocidadGiro", vueltasPorSegundo or 0.15)
	CollectionService:AddTag(instancia, MJ.ETIQUETA_GIRO)
end

------------------------------------------------------------------------------- animación y efectos

function MJ.flotar(raiz, altura, segundos)
	local info = TweenInfo.new(segundos or 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local t = TweenService:Create(raiz, info, { CFrame = raiz.CFrame + Vector3.new(0, altura or 0.4, 0) })
	t:Play()
	return t
end

-- Escala animada de un modelo (Model:ScaleTo) con tween. Devuelve el tween.
function MJ.escalarA(modelo, destino, info)
	local escala = Instance.new("NumberValue")
	escala.Value = modelo:GetScale()
	escala.Changed:Connect(function(v) modelo:ScaleTo(math.max(v, 0.01)) end)
	local t = TweenService:Create(escala, info, { Value = destino })
	t.Completed:Connect(function() modelo:ScaleTo(destino) escala:Destroy() end)
	t:Play()
	return t
end

-- Aparición con rebote (de casi nada a tamaño normal).
function MJ.aparecer(modelo)
	modelo:ScaleTo(0.05)
	return MJ.escalarA(modelo, 1, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end

-- "Pop": crece un poco y vuelve con rebote elástico.
local enPop = setmetatable({}, { __mode = "k" })
function MJ.pop(modelo, fuerza)
	if enPop[modelo] then return end
	enPop[modelo] = true
	local base0 = modelo:GetScale()
	local t = MJ.escalarA(modelo, base0 * (1 + (fuerza or 0.2)), TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	t.Completed:Connect(function()
		local t2 = MJ.escalarA(modelo, base0, TweenInfo.new(0.4, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out))
		t2.Completed:Connect(function() enPop[modelo] = nil end)
	end)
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

-- Chispas suaves y continuas (rareza épica o mejor).
function MJ.aura(parte, color, ritmo)
	local pe = MJ.chispas(parte, color)
	pe.Speed = NumberRange.new(1, 2)
	pe.Acceleration = Vector3.new(0, 2, 0)
	pe.Lifetime = NumberRange.new(1, 1.6)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Rate = ritmo or 6
	return pe
end

-- Texto grande con borde grueso (estilo simulador) dentro de un GuiObject.
function MJ.textoGordo(parent, texto, fuente, color, grosor)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Text = texto
	lbl.TextScaled = true
	lbl.Font = fuente or Enum.Font.FredokaOne
	lbl.TextColor3 = color or MJ.Paleta.Blanco
	local borde = Instance.new("UIStroke")
	borde.Thickness = grosor or 3
	borde.Color = MJ.Paleta.Contorno
	borde.Parent = lbl
	lbl.Parent = parent
	return lbl
end

-- Cartel flotante sobre una parte: lineas = { {texto, color, fuente}, ... }.
function MJ.cartel(parte, lineas, ancho, alturaSobre)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Cartel"
	bb.Size = UDim2.fromScale(ancho or 7, 1.1 * #lineas)
	bb.StudsOffset = Vector3.new(0, alturaSobre or 4, 0)
	bb.Adornee = parte
	bb.MaxDistance = 220
	local lista = Instance.new("UIListLayout")
	lista.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lista.Parent = bb
	local etiquetas = {}
	for i, l in ipairs(lineas) do
		local marco = Instance.new("Frame")
		marco.BackgroundTransparency = 1
		marco.Size = UDim2.fromScale(1, 1 / #lineas)
		marco.LayoutOrder = i
		marco.Parent = bb
		etiquetas[i] = MJ.textoGordo(marco, l[1], l[3] or (i == 1 and Enum.Font.LuckiestGuy or Enum.Font.FredokaOne), l[2], 3)
	end
	bb.Parent = parte
	return bb, etiquetas
end

-- Número/texto que sube y se desvanece encima de una parte ("+$25", "¡CRÍTICO!").
function MJ.numeroFlotante(parte, texto, color, fuente)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(6, 1.8)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = parte
	local lbl = MJ.textoGordo(bb, texto, fuente, color or MJ.Paleta.Dinero, 3)
	local borde = lbl:FindFirstChildOfClass("UIStroke")
	bb.Parent = parte
	local info = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bb, info, { StudsOffset = Vector3.new((math.random() - 0.5) * 2, 6.5, 0) }):Play()
	TweenService:Create(lbl, info, { TextTransparency = 1 }):Play()
	TweenService:Create(borde, info, { Transparency = 1 }):Play()
	Debris:AddItem(bb, 1)
end

-- Lanza una parte en arco desde origen hasta destino en "segundos" (física real, en el servidor).
function MJ.lanzar(proyectil, origen, destino, segundos)
	local t = segundos or 0.7
	local g = Vector3.new(0, -workspace.Gravity, 0)
	local v = (destino - origen) / t - g * (0.5 * t)
	proyectil.Anchored = false
	proyectil.CFrame = CFrame.new(origen)
	proyectil.Parent = workspace
	if proyectil:CanSetNetworkOwnership() then proyectil:SetNetworkOwner(nil) end
	proyectil.AssemblyLinearVelocity = v
	proyectil.AssemblyAngularVelocity = Vector3.new(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8))
	Debris:AddItem(proyectil, t + 3)
end

-- Estela de color para proyectiles.
function MJ.estela(parte, color)
	local a0 = Instance.new("Attachment") a0.Position = Vector3.new(0, 0.3, 0) a0.Parent = parte
	local a1 = Instance.new("Attachment") a1.Position = Vector3.new(0, -0.3, 0) a1.Parent = parte
	local e = Instance.new("Trail")
	e.Attachment0 = a0
	e.Attachment1 = a1
	e.Color = ColorSequence.new(color)
	e.Lifetime = 0.25
	e.LightEmission = 0.5
	e.Transparency = NumberSequence.new(0.2, 1)
	e.Parent = parte
	return e
end

-- Anillo de neón hecho con segmentos (Roblox no tiene toro). Devuelve el Model con pivote en el centro.
function MJ.anilloNeon(parent, centro, radio, grosor, color, segmentos)
	segmentos = segmentos or 28
	local m = Instance.new("Model")
	m.Name = "AnilloNeon"
	local eje = MJ.parte({ Name = "Eje", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, CanCollide = false,
		CFrame = CFrame.new(centro), Parent = m })
	local largo = 2 * math.pi * radio / segmentos * 1.08
	for i = 0, segmentos - 1 do
		local a = i / segmentos * math.pi * 2
		MJ.parte({ Name = "Segmento", Size = Vector3.new(grosor, grosor, largo), Color = color, Material = Enum.Material.Neon,
			CanCollide = false, CastShadow = false,
			CFrame = CFrame.new(centro + Vector3.new(math.cos(a) * radio, 0, math.sin(a) * radio)) * CFrame.Angles(0, -a, 0), Parent = m })
	end
	m.PrimaryPart = eje
	m.Parent = parent
	return m
end

function MJ.sonar(parte, id, volumen)
	if not id or id == "" or string.find(id, "TU_ID") then return nil end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volumen or 0.5
	s.PlaybackSpeed = 0.9 + math.random() * 0.25
	s.Parent = parte
	s:Play()
	Debris:AddItem(s, 3)
	return s
end

-- Bloom + saturación + neblina: el look de simulador. Ejecutar una vez en el servidor.
function MJ.ambienteJugoso()
	local L = game:GetService("Lighting")
	local function asegurar(clase, nombre, props)
		local x = L:FindFirstChild(nombre) or Instance.new(clase)
		x.Name = nombre
		for k, v in pairs(props) do x[k] = v end
		x.Parent = L
		return x
	end
	asegurar("BloomEffect", "BloomJugoso", { Intensity = 0.7, Size = 28, Threshold = 0.92 })
	asegurar("ColorCorrectionEffect", "ColorJugoso", { Saturation = 0.3, Contrast = 0.08, Brightness = 0.02 })
	asegurar("SunRaysEffect", "RayosJugosos", { Intensity = 0.04, Spread = 0.6 })
	asegurar("Atmosphere", "NeblinaJugosa", { Density = 0.28, Offset = 0.2, Color = Color3.fromRGB(210, 238, 255),
		Decay = Color3.fromRGB(150, 205, 255), Glare = 0, Haze = 1.4 })
	L.ClockTime = 13.5
	L.Brightness = 2.6
	L.OutdoorAmbient = Color3.fromRGB(165, 175, 195)
	L.EnvironmentDiffuseScale = 0.6
	L.EnvironmentSpecularScale = 0.6
end

------------------------------------------------------------------------------- interfaz

-- Botón gordo estilo simulador (desde un LocalScript). icono: emoji ("📘") o "rbxassetid://...".
function MJ.botonGordo(parent, texto, icono, tam, colorFondo)
	tam = tam or 96
	local b = Instance.new("ImageButton")
	b.Name = "Boton" .. texto
	b.Size = UDim2.fromOffset(tam, tam)
	b.BackgroundColor3 = colorFondo or Color3.fromRGB(52, 55, 72)
	b.AutoButtonColor = false
	b.Image = ""

	local esquinas = Instance.new("UICorner")
	esquinas.CornerRadius = UDim.new(0.22, 0)
	esquinas.Parent = b
	local degradado = Instance.new("UIGradient")
	degradado.Rotation = 90
	degradado.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 185))
	degradado.Parent = b
	local borde = Instance.new("UIStroke")
	borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borde.Thickness = 4
	borde.Color = MJ.Paleta.Contorno
	borde.Parent = b

	if icono and string.sub(icono, 1, 3) == "rbx" then
		b.Image = icono
		b.ScaleType = Enum.ScaleType.Fit
	elseif icono then
		local emoji = Instance.new("TextLabel")
		emoji.BackgroundTransparency = 1
		emoji.AnchorPoint = Vector2.new(0.5, 0.5)
		emoji.Position = UDim2.fromScale(0.5, 0.45)
		emoji.Size = UDim2.fromScale(0.75, 0.75)
		emoji.Text = icono
		emoji.TextScaled = true
		emoji.Font = Enum.Font.GothamBold
		emoji.Parent = b
	end

	local marco = Instance.new("Frame")
	marco.BackgroundTransparency = 1
	marco.AnchorPoint = Vector2.new(0.5, 0)
	marco.Position = UDim2.new(0.5, 0, 1, -tam * 0.2)
	marco.Size = UDim2.new(1.5, 0, 0, tam * 0.36)
	marco.ZIndex = 2
	marco.Parent = b
	local etiqueta = MJ.textoGordo(marco, texto, Enum.Font.LuckiestGuy, MJ.Paleta.Blanco, 3)
	etiqueta.ZIndex = 2
	local gradTexto = Instance.new("UIGradient")
	gradTexto.Rotation = 90
	gradTexto.Color = ColorSequence.new(Color3.fromRGB(255, 236, 120), Color3.fromRGB(255, 140, 30))
	gradTexto.Parent = etiqueta

	local escala = Instance.new("UIScale")
	escala.Parent = b
	local function a(valor)
		TweenService:Create(escala, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = valor }):Play()
	end
	b.MouseEnter:Connect(function() a(1.08) end)
	b.MouseLeave:Connect(function() a(1) end)
	b.MouseButton1Down:Connect(function() a(0.92) end)
	b.MouseButton1Up:Connect(function() a(1.08) end)

	b.Parent = parent
	return b
end

-- Pop de un GuiObject (contador de dinero que cambia, etc.).
function MJ.popGui(gui)
	local escala = gui:FindFirstChildOfClass("UIScale")
	if not escala then
		escala = Instance.new("UIScale")
		escala.Parent = gui
	end
	escala.Scale = 1.25
	TweenService:Create(escala, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- Bucle del cliente que hace girar lo marcado con MJ.marcarGiro. Llamar una vez desde un LocalScript.
function MJ.iniciarGirosCliente()
	local bases = {}
	local angulos = {}
	RunService.RenderStepped:Connect(function(dt)
		for _, x in ipairs(CollectionService:GetTagged(MJ.ETIQUETA_GIRO)) do
			if x:IsDescendantOf(workspace) then
				if not bases[x] then
					bases[x] = x:IsA("Model") and x:GetPivot() or x.CFrame
					angulos[x] = 0
				end
				angulos[x] = angulos[x] + dt * (x:GetAttribute("VelocidadGiro") or 0.15) * math.pi * 2
				local cf = bases[x] * CFrame.Angles(0, angulos[x], 0)
				if x:IsA("Model") then x:PivotTo(cf) else x.CFrame = cf end
			end
		end
	end)
end

return MJ
