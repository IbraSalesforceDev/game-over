--[[
	Muestra del kit: una isla flotante con casita, estanque, corral con mascotas e incubadora.
	Sirve para ver el estilo en Roblox Studio y como punto de partida; no es un juego.

	Dónde va: Script en ServerScriptService.
	Necesita en ReplicatedStorage: ModeloJugoso, Mascotas, Escenario (e InterfazJugosa para la UI).

	Si en workspace ya existe la carpeta "Muestra" (por ejemplo, porque el .rbxlx la trae
	construida para verla en modo edición), no la vuelve a construir: solo le da vida al pulsar Play
	(mascotas que flotan y reaccionan al clic, carteles con su nombre, huevo que gira).
]]

local RS = game:GetService("ReplicatedStorage")
local MJ = require(RS:WaitForChild("ModeloJugoso"))
local Escenario = require(RS:WaitForChild("Escenario"))
local Mascotas = require(RS:WaitForChild("Mascotas"))

local CONFIG = {
	texturaStuds = "", -- sube assets/texturas/studs.png con el Asset Manager y pega aquí "rbxassetid://..."
	sonidoPop = "rbxassetid://TU_ID",
}
MJ.configurar(CONFIG)
MJ.ambienteJugoso()

local function construir()
	for _, x in ipairs(workspace:GetChildren()) do
		if x.Name == "Baseplate" or x:IsA("SpawnLocation") then x:Destroy() end
	end
	local mapa = Instance.new("Folder")
	mapa.Name = "Muestra"
	mapa.Parent = workspace

	-- Isla principal y tres islotes alrededor, a distintas alturas.
	Escenario.isla(mapa, Vector3.new(0, 0, 0), 72, 60, 8)
	Escenario.isla(mapa, Vector3.new(-58, 10, 22), 22, 18, 5)
	Escenario.arbolCubos(mapa, Vector3.new(-58, 10, 22), 1.1)
	Escenario.isla(mapa, Vector3.new(56, 16, -4), 18, 18, 5)
	Escenario.palmera(mapa, Vector3.new(56, 16, -4), 9)
	Escenario.isla(mapa, Vector3.new(30, 6, 52), 24, 20, 6)
	Escenario.bambu(mapa, Vector3.new(25, 6, 52), 4)
	Escenario.flores(mapa, Vector3.new(35, 6, 50), Color3.fromRGB(140, 120, 255))

	-- Zona de llegada naranja y caminos de piedra.
	Escenario.camino(mapa, -6, -28, 6, -18, MJ.Paleta.Camino)
	local aparicion = Instance.new("SpawnLocation")
	aparicion.Anchored = true
	aparicion.Size = Vector3.new(6, 1, 6)
	aparicion.CFrame = CFrame.new(0, 0.5, -23) * CFrame.Angles(0, math.rad(180), 0)
	aparicion.Color = MJ.Paleta.Camino
	aparicion.TopSurface = Enum.SurfaceType.Smooth
	aparicion.Parent = mapa
	Escenario.caminoPiedras(mapa, Vector3.new(0, 0, -17), Vector3.new(0, 0, -9))
	Escenario.caminoPiedras(mapa, Vector3.new(3, 0, -13), Vector3.new(17, 0, -16))
	Escenario.caminoPiedras(mapa, Vector3.new(-3, 0, -12), Vector3.new(-22, 0, 9))

	-- Corral con entrada delante.
	local madera = MJ.Paleta.Madera
	Escenario.valla(mapa, Vector3.new(-13, 0, -7), Vector3.new(-3, 0, -7), madera)
	Escenario.valla(mapa, Vector3.new(3, 0, -7), Vector3.new(13, 0, -7), madera)
	Escenario.valla(mapa, Vector3.new(-13, 0, -7), Vector3.new(-13, 0, 15), madera)
	Escenario.valla(mapa, Vector3.new(13, 0, -7), Vector3.new(13, 0, 15), madera)
	Escenario.valla(mapa, Vector3.new(-13, 0, 15), Vector3.new(13, 0, 15), madera)
	Escenario.cartel(mapa, Vector3.new(-9, 0, -10), "Corral")

	-- Casita, estanque e incubadora.
	Escenario.casita(mapa, Vector3.new(-23, 0, 18))
	Escenario.flores(mapa, Vector3.new(-31, 0, 12))
	Escenario.flores(mapa, Vector3.new(-15, 0, 12), Color3.fromRGB(255, 140, 60))
	Escenario.estanque(mapa, Vector3.new(23, 0, 14), 12, 10)
	local _, sitioHuevo = Escenario.incubadora(mapa, Vector3.new(21, 0, -16))
	local huevo = Mascotas.huevo(Color3.fromRGB(120, 210, 90), Color3.fromRGB(255, 230, 90), sitioHuevo)
	huevo.Name = "HuevoIncubadora"
	huevo.Parent = mapa
	Escenario.cartel(mapa, Vector3.new(27, 0, -22), "Incubadora", math.rad(-20))

	-- Vegetación.
	Escenario.arbolCubos(mapa, Vector3.new(-29, 0, -22), 1.2)
	Escenario.arbolCubos(mapa, Vector3.new(31, 0, -6), 1)
	Escenario.arbolCubos(mapa, Vector3.new(-31, 0, -2), 0.9)
	Escenario.arbolSelva(mapa, Vector3.new(-5, 0, 24), 10)
	Escenario.arbolSelva(mapa, Vector3.new(10, 0, 25), 8)
	Escenario.palmera(mapa, Vector3.new(31, 0, 24), 10)
	Escenario.bambu(mapa, Vector3.new(31, 0, 5), 3)
	Escenario.helecho(mapa, Vector3.new(17, 0, 6), Color3.fromRGB(255, 90, 140))
	Escenario.helecho(mapa, Vector3.new(-17, 0, -2))
	Escenario.helecho(mapa, Vector3.new(-22, 0, -14), Color3.fromRGB(255, 220, 60))
	Escenario.roca(mapa, Vector3.new(16, 0, -6), 1.4)
	Escenario.roca(mapa, Vector3.new(-31, 0, 25), 2)
	Escenario.flores(mapa, Vector3.new(10, 0, -22))

	-- Mascotas dentro del corral, mirando hacia la entrada.
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Mascotas"
	carpeta.Parent = mapa
	local sitios = { Vector3.new(-7, 0, 0), Vector3.new(6, 0, 1), Vector3.new(-2, 0, 6), Vector3.new(1, 0, -2), Vector3.new(8, 0, 9), Vector3.new(-8, 0, 10) }
	for i, e in ipairs(Mascotas.ESPECIES) do
		Mascotas.construir(e.id, sitios[i], math.rad((i % 2 == 0) and -20 or 20)).Parent = carpeta
	end
	return mapa
end

local mapa = workspace:FindFirstChild("Muestra") or construir()

------------------------------------------------------------------------------- vida al pulsar Play
-- Las piezas que vienen ya construidas en el .rbxlx están ancladas y sueltas: se sueldan a su raíz
-- para que flotar y rebotar las muevan juntas.
local function soldarSiHaceFalta(modelo, raiz)
	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("WeldConstraint") then return end
	end
	MJ.soldar(modelo, raiz)
end

for _, modelo in ipairs(mapa.Mascotas:GetChildren()) do
	local esp = Mascotas.especie(modelo.Name)
	local raiz = modelo.PrimaryPart or modelo:FindFirstChild("Cuerpo")
	if esp and raiz then
		soldarSiHaceFalta(modelo, raiz)
		local cabeza = modelo:FindFirstChild("Cabeza") or raiz
		local rz = Mascotas.RAREZAS[esp.rareza]
		if not cabeza:FindFirstChild("Cartel") then
			MJ.cartel(cabeza, { { esp.nombre, MJ.Paleta.Blanco }, { rz.nombre, rz.color } }, 6, 2.6)
		end
		MJ.flotar(raiz, 0.25, 0.8 + math.random() * 0.4)
		local chispas = MJ.chispas(cabeza, rz.color)
		local clic = modelo:FindFirstChildOfClass("ClickDetector") or Instance.new("ClickDetector")
		clic.MaxActivationDistance = 80
		clic.Parent = modelo -- el LocalScript abre la ficha; aquí, el rebote que ven todos
		clic.MouseClick:Connect(function()
			MJ.pop(modelo, 0.15)
			chispas:Emit(14)
			MJ.numeroFlotante(cabeza, "+" .. esp.ingreso .. " 🪙", Color3.fromRGB(255, 220, 60))
			MJ.sonar(cabeza, CONFIG.sonidoPop, 0.5)
		end)
	end
end

local huevo = mapa:FindFirstChild("HuevoIncubadora")
if huevo then
	local raiz = huevo.PrimaryPart or huevo:FindFirstChild("Capa")
	if raiz then
		soldarSiHaceFalta(huevo, raiz)
		MJ.flotar(raiz, 0.3, 1.2)
	end
	local clic = huevo:FindFirstChildOfClass("ClickDetector") or Instance.new("ClickDetector")
	clic.MaxActivationDistance = 80
	clic.Parent = huevo -- el LocalScript abre la incubadora al hacer clic
end
