--[[
	ModeloJugoso: piezas, studs, efectos y luz para el estilo "simulador de bloques" de Roblox.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "ModeloJugoso".
	Uso:      local MJ = require(game.ReplicatedStorage.ModeloJugoso)
	          MJ.configurar({ texturaStuds = "rbxassetid://..." })

	La textura de studs (assets/texturas/studs.png de la skill) se sube con el Asset Manager.
	Es gris a propósito: se tiñe con el color de cada pieza, así que una sola textura sirve
	para césped, tierra, arena, madera... Sin ella, las piezas usan SurfaceType.Studs.
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local MJ = {}

MJ.Texturas = { Studs = nil }

function MJ.configurar(opciones)
	opciones = opciones or {}
	if opciones.texturaStuds and opciones.texturaStuds ~= "" then MJ.Texturas.Studs = opciones.texturaStuds end
end

-- Colores de juguete: saturados pero sin "brillar". Nada de neón para superficies grandes.
MJ.Paleta = {
	Cesped = Color3.fromRGB(96, 214, 62),
	CespedOscuro = Color3.fromRGB(70, 180, 50),
	Tierra = Color3.fromRGB(110, 72, 48),
	TierraOscura = Color3.fromRGB(88, 56, 38),
	Arena = Color3.fromRGB(236, 214, 160),
	Camino = Color3.fromRGB(255, 166, 40),
	Agua = Color3.fromRGB(40, 150, 235),
	Madera = Color3.fromRGB(150, 98, 60),
	MaderaOscura = Color3.fromRGB(96, 62, 40),
	Hoja = Color3.fromRGB(46, 170, 70),
	HojaClara = Color3.fromRGB(88, 200, 80),
	Roca = Color3.fromRGB(140, 146, 158),
	Blanco = Color3.new(1, 1, 1),
	Negro = Color3.fromRGB(22, 22, 28),
	Contorno = Color3.fromRGB(21, 21, 31),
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

-- Part con valores de juguete (anclada, SmoothPlastic, sin superficies raras).
function MJ.parte(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return aplicar(p, props)
end

-- Bloque en coordenadas locales: m = modelo padre, cf = CFrame de referencia, pos y tam en studs.
function MJ.bloque(m, cf, pos, tam, color, nombre)
	return MJ.parte({ Name = nombre or "Bloque", Size = tam, Color = color, CFrame = cf * CFrame.new(pos), Parent = m })
end

local TODAS = { Enum.NormalId.Top, Enum.NormalId.Bottom, Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
local LADOS = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
MJ.CARAS_TODAS, MJ.CARAS_LADOS = TODAS, LADOS

-- Studs teñidos con el color de la pieza. studsPorTesela = 8 → casillas de 4×4 studs con 2×2 studs dentro.
function MJ.studs(parte, caras, studsPorTesela)
	caras = caras or { Enum.NormalId.Top }
	if not MJ.Texturas.Studs then
		for _, cara in ipairs(caras) do
			if cara == Enum.NormalId.Top then parte.TopSurface = Enum.SurfaceType.Studs end
		end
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

------------------------------------------------------------------------------- animación y efectos

function MJ.flotar(raiz, altura, segundos)
	local info = TweenInfo.new(segundos or 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local t = TweenService:Create(raiz, info, { CFrame = raiz.CFrame + Vector3.new(0, altura or 0.3, 0) })
	t:Play()
	return t
end

function MJ.escalarA(modelo, destino, info)
	local escala = Instance.new("NumberValue")
	escala.Value = modelo:GetScale()
	escala.Changed:Connect(function(v) modelo:ScaleTo(math.max(v, 0.01)) end)
	local t = TweenService:Create(escala, info, { Value = destino })
	t.Completed:Connect(function() modelo:ScaleTo(destino) escala:Destroy() end)
	t:Play()
	return t
end

function MJ.aparecer(modelo)
	modelo:ScaleTo(0.05)
	return MJ.escalarA(modelo, 1, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end

local enPop = setmetatable({}, { __mode = "k" })
function MJ.pop(modelo, fuerza)
	if enPop[modelo] then return end
	enPop[modelo] = true
	local base = modelo:GetScale()
	local t = MJ.escalarA(modelo, base * (1 + (fuerza or 0.15)), TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	t.Completed:Connect(function()
		local t2 = MJ.escalarA(modelo, base, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		t2.Completed:Connect(function() enPop[modelo] = nil end)
	end)
end

-- Ráfaga de partículas (Rate 0, se usa con :Emit). LightEmission bajo: que no deslumbre.
function MJ.chispas(parte, color)
	local att = Instance.new("Attachment")
	att.Parent = parte
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(color or Color3.fromRGB(255, 220, 90))
	pe.LightEmission = 0.15
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	pe.Lifetime = NumberRange.new(0.4, 0.8)
	pe.Speed = NumberRange.new(5, 9)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Acceleration = Vector3.new(0, -14, 0)
	pe.Rate = 0
	pe.Parent = att
	return pe
end

-- Texto gordo: blanco (o de color) con borde oscuro grueso. Es la tipografía de todo el estilo.
function MJ.textoGordo(parent, texto, color, grosor, fuente)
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
	borde.LineJoinMode = Enum.LineJoinMode.Round
	borde.Parent = lbl
	lbl.Parent = parent
	return lbl
end

-- Cartel flotante sobre una parte (nombre, $/s...). lineas = { {texto, color}, ... }
function MJ.cartel(parte, lineas, ancho, alturaSobre)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Cartel"
	bb.Size = UDim2.fromScale(ancho or 6, 1 * #lineas)
	bb.StudsOffset = Vector3.new(0, alturaSobre or 3, 0)
	bb.MaxDistance = 120
	bb.Adornee = parte
	for i, l in ipairs(lineas) do
		local marco = Instance.new("Frame")
		marco.BackgroundTransparency = 1
		marco.Position = UDim2.fromScale(0, (i - 1) / #lineas)
		marco.Size = UDim2.fromScale(1, 1 / #lineas)
		marco.Parent = bb
		MJ.textoGordo(marco, l[1], l[2], 2.5)
	end
	bb.Parent = parte
	return bb
end

function MJ.numeroFlotante(parte, texto, color)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(5, 1.5)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = parte
	local lbl = MJ.textoGordo(bb, texto, color or Color3.fromRGB(120, 255, 70), 3)
	local borde = lbl:FindFirstChildOfClass("UIStroke")
	bb.Parent = parte
	local info = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bb, info, { StudsOffset = Vector3.new((math.random() - 0.5) * 2, 6, 0) }):Play()
	TweenService:Create(lbl, info, { TextTransparency = 1 }):Play()
	TweenService:Create(borde, info, { Transparency = 1 }):Play()
	Debris:AddItem(bb, 1)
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

-- Luz de día limpia y colores vivos SIN brillo: el bloom solo toca lo que es casi blanco
-- y la saturación se sube muy poco. Si algo "brilla", el problema es este ajuste o el neón.
function MJ.ambienteJugoso()
	local L = game:GetService("Lighting")
	local function asegurar(clase, nombre, props)
		local x = L:FindFirstChild(nombre) or Instance.new(clase)
		x.Name = nombre
		for k, v in pairs(props) do x[k] = v end
		x.Parent = L
		return x
	end
	asegurar("BloomEffect", "BloomJugoso", { Intensity = 0.15, Size = 18, Threshold = 1.6 })
	asegurar("ColorCorrectionEffect", "ColorJugoso", { Saturation = 0.12, Contrast = 0.05, Brightness = 0 })
	asegurar("Atmosphere", "NeblinaJugosa", { Density = 0.22, Offset = 0.1, Color = Color3.fromRGB(200, 228, 255),
		Decay = Color3.fromRGB(120, 180, 240), Glare = 0, Haze = 0.8 })
	L.ClockTime = 14
	L.Brightness = 2
	L.ExposureCompensation = 0
	L.OutdoorAmbient = Color3.fromRGB(140, 140, 150)
	L.EnvironmentDiffuseScale = 0.4
	L.EnvironmentSpecularScale = 0.2
end

return MJ
