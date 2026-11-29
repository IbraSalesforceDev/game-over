--[[
	Galería: todas las skins de Mascotas.ESPECIES en fila, cada una sobre su peana con su nombre.
	Sirve para revisar en Studio una skin nueva sin montar una escena entera.

	Dónde va: Script en ServerScriptService (con ModeloJugoso, Mascotas y Escenario en ReplicatedStorage).
	Para verla sin pulsar Play:  node scripts/exportar-rbxlx.cjs Galeria.rbxlx muestra-galeria-servidor.lua ""
]]

local RS = game:GetService("ReplicatedStorage")
local MJ = require(RS:WaitForChild("ModeloJugoso"))
local Escenario = require(RS:WaitForChild("Escenario"))
local Mascotas = require(RS:WaitForChild("Mascotas"))

MJ.configurar({ texturaStuds = "" }) -- pega aquí el ID de studs.png si lo tienes
MJ.ambienteJugoso()

local function construir()
	for _, x in ipairs(workspace:GetChildren()) do
		if x.Name == "Baseplate" then x:Destroy() end
	end
	local mapa = Instance.new("Folder")
	mapa.Name = "Galeria"
	mapa.Parent = workspace
	local n = #Mascotas.ESPECIES
	local separacion = 8
	Escenario.suelo(mapa, Vector3.new(0, 0, 0), Vector2.new(n * separacion + 24, 40), MJ.Paleta.Cesped)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Mascotas"
	carpeta.Parent = mapa
	for i, e in ipairs(Mascotas.ESPECIES) do
		local x = (i - (n + 1) / 2) * separacion
		local peana = MJ.parte({ Name = "Peana", Size = Vector3.new(5, 1, 5), Color = MJ.Paleta.Madera, CFrame = CFrame.new(x, 0.5, 0), Parent = mapa })
		MJ.studs(peana, MJ.CARAS_TODAS, 4)
		Mascotas.construir(e.id, Vector3.new(x, 1, 0)).Parent = carpeta
		Escenario.cartel(mapa, Vector3.new(x, 0, -4), e.nombre)
	end
	-- Desde dónde mira la cámara al abrir el .rbxlx exportado.
	MJ.parte({ Name = "CamaraMuestra", Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false,
		CFrame = CFrame.lookAt(Vector3.new(0, 10, -n * 5 - 6), Vector3.new(0, 2.5, 0)), Parent = mapa })
	return mapa
end

local mapa = workspace:FindFirstChild("Galeria") or construir()

-- Al pulsar Play: las skins flotan y rebotan al hacer clic.
for _, modelo in ipairs(mapa.Mascotas:GetChildren()) do
	local raiz = modelo.PrimaryPart or modelo:FindFirstChild("Cuerpo")
	if raiz then
		local soldado = false
		for _, d in ipairs(modelo:GetDescendants()) do
			if d:IsA("WeldConstraint") then soldado = true break end
		end
		if not soldado then MJ.soldar(modelo, raiz) end
		MJ.flotar(raiz, 0.25, 1)
		local clic = Instance.new("ClickDetector")
		clic.Parent = modelo
		clic.MouseClick:Connect(function() MJ.pop(modelo, 0.15) end)
	end
end
