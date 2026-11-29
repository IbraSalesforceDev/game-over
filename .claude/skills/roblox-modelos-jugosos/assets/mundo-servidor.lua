--[[
	Mundo de ejemplo: granja de animales en un mundo de bloques estilo simulador.

	Dónde va: Script en ServerScriptService.
	Necesita en ReplicatedStorage los ModuleScripts "ModeloJugoso", "Mascotas" y "Escenario".
	La interfaz va aparte: hud-cliente.lua como LocalScript en StarterPlayer > StarterPlayerScripts.

	Bucle de juego:
	  - Clic en un animal, en el cesto o en el botón ¡Lanzar! → fruta en arco → el animal come:
	    pop + chispas + "+$5" y dinero en leaderstats. 1 de cada 10 es crítico (×3).
	  - Con el dinero se desbloquean animales de más rareza (Tienda) y mejoras.
	  - Cada 45 s hay "Nevada mágica": 12 s con recompensas ×2 y nieve.
	  La granja es compartida por el servidor y el dinero es de cada jugador. Para un tycoon
	  de verdad, dale a cada jugador su propia parcela.
]]

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local MJ = require(RS:WaitForChild("ModeloJugoso"))
local Escenario = require(RS:WaitForChild("Escenario"))
local Mascotas = require(RS:WaitForChild("Mascotas"))

local CONFIG = {
	-- Sube assets/texturas/studs.png y tierra.png (Asset Manager > Importar) y pega aquí sus IDs.
	texturaStuds = "",                    -- "rbxassetid://123..."
	texturaTierra = "",                   -- "rbxassetid://456..."
	sonidoComer = "rbxassetid://TU_ID",   -- busca "munch" o "pop" en la Toolbox
	sonidoMoneda = "rbxassetid://TU_ID",  -- busca "coin"
	sonidoFanfarria = "rbxassetid://TU_ID",
	eventoCada = 45,
	eventoDura = 12,
	probCritico = 0.1,
	multCritico = 3,
}

MJ.configurar(CONFIG)
MJ.ambienteJugoso()

------------------------------------------------------------------------------- remotos (antes que nada, el cliente los espera)
local remotos = Instance.new("Folder")
remotos.Name = "RemotosJugosos"
local function remoto(clase, nombre)
	local r = Instance.new(clase)
	r.Name = nombre
	r.Parent = remotos
	return r
end
local evLanzar = remoto("RemoteEvent", "Lanzar")
local evAviso = remoto("RemoteEvent", "Aviso")
local evAbrirTienda = remoto("RemoteEvent", "AbrirTienda")
local fnComprar = remoto("RemoteFunction", "Comprar")
remotos.Parent = RS
RS:SetAttribute("EventoActivo", false)
RS:SetAttribute("Tuyos", "")

------------------------------------------------------------------------------- jugadores
local function preparar(jugador)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local dinero = Instance.new("IntValue")
	dinero.Name = "Dinero"
	dinero.Parent = stats
	stats.Parent = jugador
end
Players.PlayerAdded:Connect(preparar)
for _, j in ipairs(Players:GetPlayers()) do preparar(j) end

------------------------------------------------------------------------------- mundo
for _, nombre in ipairs({ "Baseplate" }) do
	local viejo = workspace:FindFirstChild(nombre)
	if viejo then viejo:Destroy() end
end
for _, x in ipairs(workspace:GetChildren()) do
	if x:IsA("SpawnLocation") then x:Destroy() end
end

local mundo = Instance.new("Folder")
mundo.Name = "MundoJugoso"
mundo.Parent = workspace

Escenario.suelo(mundo)
Escenario.camino(mundo, -20, -4, 36, 0)    -- delante de los pedestales hasta el santuario
Escenario.camino(mundo, -2, -18, 2, -4)    -- del punto de aparición a los pedestales
Escenario.camino(mundo, 16, 0, 24, 18)     -- hacia el puesto
Escenario.valla(mundo, Vector3.new(-20, 0, 10), Vector3.new(20, 0, 10))
Escenario.valla(mundo, Vector3.new(-8, 0, -26), Vector3.new(-8, 0, -6), Color3.fromRGB(159, 216, 255))
Escenario.valla(mundo, Vector3.new(8, 0, -22), Vector3.new(28, 0, -22))
for _, p in ipairs({ { -26, -6 }, { -25, -22 }, { -34, 6 }, { 44, -22 }, { 58, -10 }, { -14, -32 }, { 30, -32 } }) do
	Escenario.arbol(mundo, Vector3.new(p[1], 0, p[2]), 1)
end

local aparicion = Instance.new("SpawnLocation")
aparicion.Anchored = true
aparicion.Size = Vector3.new(8, 1, 8)
aparicion.CFrame = CFrame.new(2, 0.5, -24) * CFrame.Angles(0, math.rad(180), 0) -- mirando hacia los pedestales
aparicion.Color = MJ.Paleta.Camino
aparicion.Material = Enum.Material.SmoothPlastic
aparicion.Parent = mundo

local _, actualizarCartel = Escenario.maquinaHielo(mundo, Vector3.new(-22, 0, -10))
local _, clicPuesto = Escenario.puestoVender(mundo, Vector3.new(20, 0, 22))
local _, clicCesto, cuerpoCesto = Escenario.cesto(mundo, Vector3.new(-4, 0, -12))
Escenario.santuario(mundo, Vector3.new(44, 0, 12))
task.spawn(function() Escenario.terrazas(mundo) end) -- tarda un poco: que el juego arranque mientras

------------------------------------------------------------------------------- pedestales y animales
local ROMBOS = { comun = 0, raro = 4, epico = 6, legendario = 8, mitico = 10 }
local COLORES_FRUTA = { Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 154, 40), Color3.fromRGB(142, 224, 74), Color3.fromRGB(180, 110, 255), Color3.fromRGB(255, 111, 174) }
local animales, orden, siluetas, posiciones = {}, {}, {}, {}

for i, esp in ipairs(Mascotas.ESPECIES) do
	local pos = Vector3.new(-13.5 + (i - 1) * 9, 0, 4)
	local rz = Mascotas.RAREZAS[esp.rareza]
	local _, silueta = Escenario.pedestal(mundo, pos, rz.color, ROMBOS[esp.rareza], esp.nombre, esp.precio)
	siluetas[esp.id] = silueta
	posiciones[esp.id] = pos
end

local function comer(a, otra)
	if otra.Name ~= "Comida" or otra:GetAttribute("Comida") then return end
	otra:SetAttribute("Comida", true)
	local uid = otra:GetAttribute("Lanzador")
	otra:Destroy()
	local jugador = uid and Players:GetPlayerByUserId(uid)
	local critico = math.random() < CONFIG.probCritico
	local mult = ((jugador and jugador:GetAttribute("Mejora_dorada")) and 2 or 1)
		* (RS:GetAttribute("EventoActivo") and 2 or 1)
		* (critico and CONFIG.multCritico or 1)
	local ganancia = a.esp.recompensa * mult

	MJ.pop(a.modelo, critico and 0.35 or 0.2)
	a.corazones:Emit(critico and 25 or 12)
	if critico then
		a.doradas:Emit(30)
		MJ.numeroFlotante(a.cabeza, "¡CRÍTICO! +$" .. ganancia, MJ.Paleta.Oro, Enum.Font.LuckiestGuy)
	else
		MJ.numeroFlotante(a.cabeza, "+$" .. ganancia)
	end
	MJ.sonar(a.cabeza, CONFIG.sonidoComer, 0.5)
	MJ.sonar(a.cabeza, CONFIG.sonidoMoneda, 0.4)

	local stats = jugador and jugador:FindFirstChild("leaderstats")
	if stats then stats.Dinero.Value = stats.Dinero.Value + ganancia end
end

local ultimo, ronda = {}, 0
local function lanzar(jugador, id)
	local ahora = os.clock()
	if ultimo[jugador] and ahora - ultimo[jugador] < 0.25 then return end
	ultimo[jugador] = ahora
	if not id or not animales[id] then
		if #orden == 0 then return end
		ronda = ronda % #orden + 1
		id = orden[ronda]
	end
	local a = animales[id]
	local destino = a.cabeza.Position
	local personaje = jugador.Character
	local mano = personaje and (personaje:FindFirstChild("RightHand") or personaje:FindFirstChild("Right Arm"))
	local origen
	if mano and (mano.Position - destino).Magnitude < 90 then
		origen = mano.Position + Vector3.new(0, 1.5, 0)
	else
		origen = cuerpoCesto.Position + Vector3.new(0, 3, 0)
	end
	local dorada = jugador:GetAttribute("Mejora_dorada")
	local color = dorada and MJ.Paleta.Oro or COLORES_FRUTA[math.random(#COLORES_FRUTA)]
	local fruta = MJ.parte({ Name = "Comida", Shape = Enum.PartType.Ball, Size = Vector3.new(1.2, 1.2, 1.2), Color = color,
		CanCollide = false, Material = dorada and Enum.Material.Neon or Enum.Material.SmoothPlastic })
	fruta:SetAttribute("Lanzador", jugador.UserId)
	MJ.estela(fruta, color)
	MJ.lanzar(fruta, origen, destino, 0.65)
end

local function aparecerAnimal(esp, conEntrada)
	if siluetas[esp.id] then siluetas[esp.id]:Destroy() siluetas[esp.id] = nil end
	local rz = Mascotas.RAREZAS[esp.rareza]
	local modelo, cabeza, zona, ojos = Mascotas.construir(esp.id, posiciones[esp.id] + Vector3.new(0, 3.8, 0))
	modelo.Parent = mundo
	MJ.cartel(cabeza, { { esp.nombre, rz.color }, { "$" .. esp.recompensa .. " / bocado", MJ.Paleta.Dinero } }, 7, 3.4)
	local a = { esp = esp, modelo = modelo, cabeza = cabeza,
		corazones = MJ.chispas(cabeza, Color3.fromRGB(255, 120, 170)), doradas = MJ.chispas(cabeza, MJ.Paleta.Oro) }
	if rz.chispas > 0 then MJ.aura(modelo.PrimaryPart, rz.color, rz.chispas) end
	if esp.rareza == "legendario" or esp.rareza == "mitico" then
		local luz = Instance.new("PointLight")
		luz.Color = rz.color luz.Range = 14 luz.Brightness = 1.5
		luz.Parent = modelo.PrimaryPart
	end
	Mascotas.parpadear(ojos, cabeza.Color)

	local clic = Instance.new("ClickDetector")
	clic.MaxActivationDistance = 120
	clic.Parent = modelo
	clic.MouseClick:Connect(function(j) lanzar(j, esp.id) end)
	zona.Touched:Connect(function(otra) comer(a, otra) end)

	if conEntrada then
		MJ.aparecer(modelo)
		a.doradas:Emit(40)
		MJ.sonar(cabeza, CONFIG.sonidoFanfarria, 0.6)
		task.delay(0.65, function() MJ.flotar(modelo.PrimaryPart, 0.4, 1.3) end)
	else
		MJ.flotar(modelo.PrimaryPart, 0.4, 1.3)
	end
	animales[esp.id] = a
	table.insert(orden, esp.id)
	RS:SetAttribute("Tuyos", table.concat(orden, ","))
end

aparecerAnimal(Mascotas.ESPECIES[1], false)

------------------------------------------------------------------------------- remotos y clics
evLanzar.OnServerEvent:Connect(function(j) lanzar(j) end)
clicCesto.MouseClick:Connect(function(j) lanzar(j) end)
clicPuesto.MouseClick:Connect(function(j) evAbrirTienda:FireClient(j) end)

fnComprar.OnServerInvoke = function(jugador, id)
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or type(id) ~= "string" then return false, "Espera un momento" end
	local dinero = stats.Dinero
	local esp = Mascotas.especie(id)
	if esp then
		if animales[id] then return false, "Ya está en la granja" end
		if dinero.Value < esp.precio then return false, "Te faltan $" .. (esp.precio - dinero.Value) end
		dinero.Value = dinero.Value - esp.precio
		aparecerAnimal(esp, true)
		evAviso:FireAllClients("¡Nuevo: " .. esp.nombre .. " " .. Mascotas.RAREZAS[esp.rareza].nombre .. "!")
		return true
	end
	for _, m in ipairs(Mascotas.MEJORAS) do
		if m.id == id then
			if jugador:GetAttribute("Mejora_" .. id) then return false, "Ya la tienes" end
			if dinero.Value < m.precio then return false, "Te faltan $" .. (m.precio - dinero.Value) end
			dinero.Value = dinero.Value - m.precio
			jugador:SetAttribute("Mejora_" .. id, true)
			evAviso:FireClient(jugador, "¡" .. m.nombre .. "!")
			return true
		end
	end
	return false, "Eso no existe"
end

-- Lanzador automático.
task.spawn(function()
	while true do
		task.wait(1.5)
		for _, j in ipairs(Players:GetPlayers()) do
			if j:GetAttribute("Mejora_auto") then
				ultimo[j] = nil
				lanzar(j)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(j) ultimo[j] = nil end)

------------------------------------------------------------------------------- evento con hora: nevada mágica
local cielo = MJ.parte({ Name = "NubeNieve", Size = Vector3.new(160, 1, 120), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
	CFrame = CFrame.new(10, 45, 0), Parent = mundo })
local copos = Instance.new("ParticleEmitter")
copos.Texture = "rbxasset://textures/particles/sparkles_main.dds"
copos.Color = ColorSequence.new(Color3.new(1, 1, 1))
copos.Shape = Enum.ParticleEmitterShape.Box
copos.EmissionDirection = Enum.NormalId.Bottom
copos.Size = NumberSequence.new(0.6)
copos.Lifetime = NumberRange.new(5, 6)
copos.Speed = NumberRange.new(7, 11)
copos.SpreadAngle = Vector2.new(15, 15)
copos.RotSpeed = NumberRange.new(-90, 90)
copos.Rate = 250
copos.Enabled = false
copos.Parent = cielo

task.spawn(function()
	local inicio = os.clock()
	while true do
		local ciclo = CONFIG.eventoCada + CONFIG.eventoDura
		local t = (os.clock() - inicio) % ciclo
		local activo = t >= CONFIG.eventoCada
		local restante = math.ceil(activo and (ciclo - t) or (CONFIG.eventoCada - t))
		local mmss = string.format("%d:%02d", math.floor(restante / 60), restante % 60)
		local titulo = activo and "¡NEVADA! ×2" or "EVENTO"
		local linea = activo and ("TERMINA EN " .. mmss) or ("PRÓXIMA NEVADA EN " .. mmss)
		actualizarCartel(titulo, linea, activo)
		RS:SetAttribute("EventoTexto", titulo .. " · " .. linea)
		if activo ~= RS:GetAttribute("EventoActivo") then
			RS:SetAttribute("EventoActivo", activo)
			copos.Enabled = activo
			if activo then evAviso:FireAllClients("¡Nevada mágica! Todo ×2") end
		end
		task.wait(0.25)
	end
end)
