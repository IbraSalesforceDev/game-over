--[[
	Ejemplo completo: "lanza comida al pollito".

	Dónde va: Script en ServerScriptService.
	Necesita: el ModuleScript "ModeloJugoso" en ReplicatedStorage.

	Qué hace:
	  - Ambiente con bloom y saturación, suelo a cuadros.
	  - Un pollito cabezón que flota sobre un pedestal con anillo de rareza.
	  - Un cesto de fruta: al hacer clic, la fruta sale en arco hacia el pollito.
	  - Al comer: pop, corazones, "+$25" (o crítico dorado 1 de cada 10) y dinero en leaderstats.
]]

local MJ = require(game:GetService("ReplicatedStorage"):WaitForChild("ModeloJugoso"))
local Players = game:GetService("Players")

local CONFIG = {
	posicion = Vector3.new(0, 4, 0),          -- dónde está el pollito
	colorBase = Color3.fromRGB(255, 220, 70),  -- amarillo pollito
	colorAcento = Color3.fromRGB(255, 130, 40), -- pico y patas
	rareza = "Epico",                          -- Comun, Raro, Epico, Legendario, Mitico
	recompensa = 25,
	probCritico = 0.1,
	multCritico = 3,
	sonidoComer = "rbxassetid://TU_ID",        -- busca "munch" o "pop" en la Toolbox
	sonidoMoneda = "rbxassetid://TU_ID",       -- busca "coin"
}

MJ.ambienteJugoso()
MJ.sueloAjedrez(workspace, Vector3.new(-30, 0, -30), 15, 4)

-- Punto de aparición delante del pollito, mirando hacia él.
if not workspace:FindFirstChildOfClass("SpawnLocation") then
	local aparicion = Instance.new("SpawnLocation")
	aparicion.Anchored = true
	aparicion.Size = Vector3.new(6, 1, 6)
	aparicion.CFrame = CFrame.new(CONFIG.posicion.X, 1, CONFIG.posicion.Z - 18) * CFrame.Angles(0, math.rad(180), 0)
	aparicion.Color = MJ.Paleta.Camino
	aparicion.Material = Enum.Material.SmoothPlastic
	aparicion.Parent = workspace
end

-- Dinero por jugador ----------------------------------------------------------
Players.PlayerAdded:Connect(function(jugador)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local dinero = Instance.new("IntValue")
	dinero.Name = "Dinero"
	dinero.Parent = stats
	stats.Parent = jugador
end)

-- Pollito ---------------------------------------------------------------------
local function construirPollito(origen)
	local m = Instance.new("Model")
	m.Name = "Pollito"
	local base = CONFIG.colorBase
	local P = MJ.parte

	local cuerpo = P({ Name = "Cuerpo", Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3),
		Color = base, CFrame = CFrame.new(origen), Parent = m })
	-- Cabeza enorme: es lo que lo hace adorable.
	local cabezaCF = CFrame.new(origen + Vector3.new(0, 2.3, -0.3))
	local cabeza = P({ Name = "Cabeza", Shape = Enum.PartType.Ball, Size = Vector3.new(2.8, 2.8, 2.8),
		Color = base, CFrame = cabezaCF, Parent = m })
	-- Tripa más clara.
	P({ Name = "Tripa", Shape = Enum.PartType.Ball, Size = Vector3.new(2.2, 2.2, 2.2),
		Color = MJ.aclarar(base, 0.5), CFrame = CFrame.new(origen + Vector3.new(0, -0.2, -0.55)), Parent = m })
	-- Ojos grandes, algo bajos y separados.
	MJ.ojo(m, cabezaCF * CFrame.new(-0.6, 0.1, -1.1), 0.8)
	MJ.ojo(m, cabezaCF * CFrame.new(0.6, 0.1, -1.1), 0.8)
	-- Mofletes.
	for _, x in ipairs({ -0.95, 0.95 }) do
		P({ Name = "Moflete", Shape = Enum.PartType.Ball, Size = Vector3.new(0.55, 0.55, 0.55),
			Color = MJ.Paleta.Moflete, Transparency = 0.35, CFrame = cabezaCF * CFrame.new(x, -0.45, -1.05), Parent = m })
	end
	-- Pico.
	P({ Name = "Pico", Size = Vector3.new(0.7, 0.35, 0.6), Color = CONFIG.colorAcento,
		CFrame = cabezaCF * CFrame.new(0, -0.35, -1.4), Parent = m })
	-- Cresta: tres bolitas rojas de tamaño creciente.
	for i, t in ipairs({ 0.5, 0.65, 0.5 }) do
		P({ Name = "Cresta", Shape = Enum.PartType.Ball, Size = Vector3.new(t, t, t),
			Color = Color3.fromRGB(255, 70, 80), CFrame = cabezaCF * CFrame.new(0, 1.35, (i - 2) * 0.4), Parent = m })
	end
	-- Alitas.
	for _, x in ipairs({ -1.5, 1.5 }) do
		P({ Name = "Ala", Shape = Enum.PartType.Ball, Size = Vector3.new(1.2, 1.2, 1.2),
			Color = MJ.oscurecer(base, 0.08), CFrame = CFrame.new(origen + Vector3.new(x, 0.1, 0)), Parent = m })
	end
	-- Patitas.
	for _, x in ipairs({ -0.6, 0.6 }) do
		P({ Name = "Pata", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 0.7, 0.7),
			Color = CONFIG.colorAcento, CFrame = CFrame.new(origen + Vector3.new(x, -1.55, -0.2)) * CFrame.Angles(0, 0, math.rad(90)), Parent = m })
	end
	-- Zona invisible y generosa para detectar la comida (acertar debe ser fácil).
	local zona = P({ Name = "ZonaComer", Size = Vector3.new(5, 6, 5), Transparency = 1,
		CFrame = CFrame.new(origen + Vector3.new(0, 1, 0)), Parent = m })

	MJ.soldar(m, cuerpo)
	m.Parent = workspace
	return m, cabeza, zona
end

-- Pedestal con anillo de rareza y cartel de ganancia.
local colorRareza = MJ.Rareza[CONFIG.rareza]
local pedestal = MJ.parte({ Name = "Pedestal", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 6, 6),
	Color = Color3.fromRGB(240, 240, 250), CFrame = CFrame.new(CONFIG.posicion - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	Parent = workspace })
local anillo = MJ.anilloRareza(workspace, CONFIG.posicion - Vector3.new(0, 2.05, 0), 3.4, colorRareza)
MJ.girar(anillo, 5)

local pollito, cabeza, zona = construirPollito(CONFIG.posicion)
MJ.flotar(pollito.PrimaryPart, 0.4, 1.2)

local cartel = Instance.new("BillboardGui")
cartel.Size = UDim2.fromScale(6, 1.4)
cartel.StudsOffset = Vector3.new(0, 4.2, 0)
cartel.Adornee = cabeza
local textoCartel = Instance.new("TextLabel")
textoCartel.Size = UDim2.fromScale(1, 1)
textoCartel.BackgroundTransparency = 1
textoCartel.Font = Enum.Font.FredokaOne
textoCartel.TextScaled = true
textoCartel.Text = "Pollito  $" .. CONFIG.recompensa .. "/bocado"
textoCartel.TextColor3 = colorRareza
local bordeCartel = Instance.new("UIStroke")
bordeCartel.Thickness = 3
bordeCartel.Color = MJ.Paleta.Contorno
bordeCartel.Parent = textoCartel
textoCartel.Parent = cartel
cartel.Parent = cabeza

local corazones = MJ.chispas(cabeza, Color3.fromRGB(255, 120, 170))
local doradas = MJ.chispas(cabeza, MJ.Paleta.Oro)

-- Comer -------------------------------------------------------------------------
zona.Touched:Connect(function(otra)
	if otra.Name ~= "Comida" or otra:GetAttribute("Comida") then return end
	otra:SetAttribute("Comida", true)
	local idLanzador = otra:GetAttribute("Lanzador")
	otra:Destroy()

	local critico = math.random() < CONFIG.probCritico
	local ganancia = critico and CONFIG.recompensa * CONFIG.multCritico or CONFIG.recompensa

	MJ.pop(pollito, critico and 0.35 or 0.2)
	corazones:Emit(critico and 25 or 12)
	if critico then
		doradas:Emit(30)
		MJ.numeroFlotante(cabeza, "¡CRÍTICO! +$" .. ganancia, MJ.Paleta.Oro)
	else
		MJ.numeroFlotante(cabeza, "+$" .. ganancia)
	end
	if CONFIG.sonidoComer ~= "rbxassetid://TU_ID" then MJ.sonar(cabeza, CONFIG.sonidoComer, 0.5) end
	if CONFIG.sonidoMoneda ~= "rbxassetid://TU_ID" then MJ.sonar(cabeza, CONFIG.sonidoMoneda, 0.4) end

	local jugador = idLanzador and Players:GetPlayerByUserId(idLanzador)
	local stats = jugador and jugador:FindFirstChild("leaderstats")
	if stats then
		stats.Dinero.Value = stats.Dinero.Value + ganancia
	end
end)

-- Cesto de fruta ------------------------------------------------------------------
local posCesto = CONFIG.posicion + Vector3.new(10, -2.5, 0)
local cesto = MJ.parte({ Name = "Cesto", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 4, 4),
	Color = Color3.fromRGB(170, 105, 55), Material = Enum.Material.WoodPlanks,
	CFrame = CFrame.new(posCesto) * CFrame.Angles(0, 0, math.rad(90)), Parent = workspace })
local coloresFruta = { Color3.fromRGB(255, 70, 90), Color3.fromRGB(255, 160, 40), Color3.fromRGB(150, 230, 60), Color3.fromRGB(190, 110, 255) }
for i = 1, 6 do
	local ang = i * math.pi / 3
	MJ.parte({ Name = "FrutaDecor", Shape = Enum.PartType.Ball, Size = Vector3.new(1.1, 1.1, 1.1),
		Color = coloresFruta[(i % #coloresFruta) + 1], CanCollide = false,
		CFrame = CFrame.new(posCesto + Vector3.new(math.cos(ang) * 0.9, 1.3, math.sin(ang) * 0.9)), Parent = workspace })
end

local avisoCesto = Instance.new("BillboardGui")
avisoCesto.Size = UDim2.fromScale(7, 1.5)
avisoCesto.StudsOffset = Vector3.new(0, 3.5, 0)
avisoCesto.Adornee = cesto
local textoAviso = Instance.new("TextLabel")
textoAviso.Size = UDim2.fromScale(1, 1)
textoAviso.BackgroundTransparency = 1
textoAviso.Font = Enum.Font.LuckiestGuy
textoAviso.TextScaled = true
textoAviso.Text = "¡CLIC PARA LANZAR!"
textoAviso.TextColor3 = Color3.fromRGB(255, 236, 120)
local bordeAviso = Instance.new("UIStroke")
bordeAviso.Thickness = 3
bordeAviso.Color = MJ.Paleta.Contorno
bordeAviso.Parent = textoAviso
textoAviso.Parent = avisoCesto
avisoCesto.Parent = cesto

local chispasCesto = MJ.chispas(cesto, Color3.fromRGB(255, 236, 120))

local clic = Instance.new("ClickDetector")
clic.MaxActivationDistance = 60
clic.Parent = cesto

local ultimoLanzamiento = {}
clic.MouseClick:Connect(function(jugador)
	-- Pequeño enfriamiento por jugador para que no se pueda spamear sin límite.
	local ahora = os.clock()
	if ultimoLanzamiento[jugador] and ahora - ultimoLanzamiento[jugador] < 0.25 then return end
	ultimoLanzamiento[jugador] = ahora

	local fruta = MJ.parte({ Name = "Comida", Shape = Enum.PartType.Ball, Size = Vector3.new(1, 1, 1),
		Color = coloresFruta[math.random(#coloresFruta)], CanCollide = true })
	fruta:SetAttribute("Lanzador", jugador.UserId)
	local estela = Instance.new("Trail")
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.3, 0)
	a0.Parent = fruta
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.3, 0)
	a1.Parent = fruta
	estela.Attachment0 = a0
	estela.Attachment1 = a1
	estela.Color = ColorSequence.new(fruta.Color)
	estela.Lifetime = 0.25
	estela.LightEmission = 0.5
	estela.Transparency = NumberSequence.new(0.2, 1)
	estela.Parent = fruta

	chispasCesto:Emit(6) -- respuesta inmediata al clic, antes de que la fruta llegue
	MJ.lanzar(fruta, posCesto + Vector3.new(0, 2.5, 0), cabeza.Position, 0.7)
end)

Players.PlayerRemoving:Connect(function(jugador)
	ultimoLanzamiento[jugador] = nil
end)
