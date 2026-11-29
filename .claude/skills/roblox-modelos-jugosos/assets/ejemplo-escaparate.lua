--[[
	Escaparate de estilo: un trozo de mapa que enseña todas las piezas del kit juntas.
	No es un juego: sirve para ver el aspecto en Studio y como punto de partida.

	Dónde va: Script en ServerScriptService.
	Necesita en ReplicatedStorage: ModeloJugoso, Mascotas, Escenario (y InterfazJugosa para la UI).

	Qué monta: cañón con paredes de mesetas a los dos lados (césped que gotea, tierra a cuadros),
	camino de arena en el centro con canales de agua, zona naranja a cuadros junto al punto de
	aparición, vegetación de selva y las 5 skins expuestas. Al hacer clic en una skin rebota,
	suelta chispas y muestra su ingreso.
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

for _, x in ipairs(workspace:GetChildren()) do
	if x.Name == "Baseplate" or x:IsA("SpawnLocation") then x:Destroy() end
end

local mapa = Instance.new("Folder")
mapa.Name = "Escaparate"
mapa.Parent = workspace

-- Suelo de césped a cuadros y zona naranja junto a la aparición.
Escenario.suelo(mapa, Vector3.new(0, 0, 0), Vector2.new(400, 400), MJ.Paleta.Cesped)
Escenario.camino(mapa, -10, -70, 10, -50, MJ.Paleta.Camino)

-- Camino de arena con canales de agua a los lados.
Escenario.camino(mapa, -6, -50, 6, 120, MJ.Paleta.Arena)
Escenario.agua(mapa, -11, -50, -6, 120, 0)
Escenario.agua(mapa, 6, -50, 11, 120, 0)

-- Paredes del cañón: mesetas de alturas distintas a cada lado.
local azar = Random.new(3)
for _, lado in ipairs({ -1, 1 }) do
	local z = -40
	while z < 120 do
		local fondo = azar:NextInteger(2, 4) * 4
		local alto = azar:NextInteger(4, 7) * 2
		local ancho = 16
		Escenario.meseta(mapa, Vector3.new(lado * (16 + ancho / 2), 0, z + fondo / 2), Vector3.new(ancho, alto, fondo))
		-- Árbol o palmera encima de algunas mesetas.
		local r = azar:NextNumber()
		local cima = Vector3.new(lado * (14 + ancho / 2 + azar:NextNumber() * 4), alto, z + fondo / 2)
		if r < 0.35 then Escenario.arbolSelva(mapa, cima, 8 + azar:NextNumber() * 3)
		elseif r < 0.55 then Escenario.palmera(mapa, cima, 9 + azar:NextNumber() * 3) end
		z = z + fondo
	end
end

-- Vegetación en el suelo del cañón.
for i = 0, 9 do
	local z = -36 + i * 15
	local lado = (i % 2 == 0) and -1 or 1
	if i % 3 == 0 then Escenario.arbolSelva(mapa, Vector3.new(lado * 13.5, 0, z), 9)
	elseif i % 3 == 1 then Escenario.bambu(mapa, Vector3.new(lado * 13.5, 0, z), 3)
	else Escenario.palmera(mapa, Vector3.new(lado * 13.5, 0, z), 10) end
	Escenario.helecho(mapa, Vector3.new(-lado * 13, 0, z + 5), (i % 2 == 0) and Color3.fromRGB(240, 70, 90) or nil)
	if i % 4 == 2 then Escenario.roca(mapa, Vector3.new(lado * 4.5, 0, z + 7), 1.6) end
end
Escenario.valla(mapa, Vector3.new(-10, 0, -50), Vector3.new(-10, 0, -70))
Escenario.valla(mapa, Vector3.new(10, 0, -50), Vector3.new(10, 0, -70))

local aparicion = Instance.new("SpawnLocation")
aparicion.Anchored = true
aparicion.Size = Vector3.new(6, 1, 6)
aparicion.CFrame = CFrame.new(0, 0.5, -62) * CFrame.Angles(0, math.rad(180), 0)
aparicion.Color = MJ.Paleta.Camino
aparicion.Parent = mapa

-- Las 5 skins expuestas sobre el camino, mirando hacia la aparición.
for i, esp in ipairs(Mascotas.ESPECIES) do
	local pos = Vector3.new((i % 2 == 0) and 2.8 or -2.8, 0.2, -40 + i * 6)
	local modelo, cabeza = Mascotas.construir(esp.id, pos)
	modelo.Parent = mapa
	local rz = Mascotas.RAREZAS[esp.rareza]
	MJ.cartel(cabeza, { { esp.nombre, MJ.Paleta.Blanco }, { rz.nombre, rz.color } }, 6, 2.6)
	local chispas = MJ.chispas(cabeza, rz.color)
	local clic = Instance.new("ClickDetector")
	clic.MaxActivationDistance = 60
	clic.Parent = modelo
	clic.MouseClick:Connect(function()
		MJ.pop(modelo, 0.15)
		chispas:Emit(14)
		MJ.numeroFlotante(cabeza, "+$" .. esp.ingreso .. "/s")
		MJ.sonar(cabeza, CONFIG.sonidoPop, 0.5)
	end)
end
