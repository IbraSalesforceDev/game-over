--[[
	Interfaz de la muestra: contadores, botones, mochila, ficha de mascota e incubadora.

	Dónde va: LocalScript en StarterPlayer > StarterPlayerScripts.
	Necesita en ReplicatedStorage: InterfazJugosa, Mascotas (y ModeloJugoso).

	Todo es de demostración y gratis: la incubadora sortea en el cliente. En un juego de verdad,
	el sorteo y la entrega van en el servidor (RemoteFunction) y, si cuesta Robux, se muestran
	las probabilidades antes de comprar (la incubadora ya las enseña).
]]

local RS = game:GetService("ReplicatedStorage")
local UI = require(RS:WaitForChild("InterfazJugosa"))
local Mascotas = require(RS:WaitForChild("Mascotas"))

local gui = UI.pantalla("InterfazMuestra")

-- Modelos para la interfaz, construidos en el cliente sin meterlos en el mundo.
local modelos = {}
for _, e in ipairs(Mascotas.ESPECIES) do
	modelos[e.id] = (Mascotas.construir(e.id, Vector3.new()))
end
local huevoUI = Mascotas.huevo(Color3.fromRGB(120, 210, 90), Color3.fromRGB(255, 230, 90))

------------------------------------------------------------------------------- contadores y botones
local columnaContadores = UI.marco({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.fromOffset(210, 130), Parent = gui })
local _, textoMonedas = UI.contador(columnaContadores, "🪙", "1.25K", "amarillo", UDim2.fromOffset(0, 0))
UI.contador(columnaContadores, "💎", "36", "turquesa", UDim2.fromOffset(0, 66))

local botones = UI.marco({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(200, 132), Parent = gui })
local lista = Instance.new("UIListLayout") lista.Padding = UDim.new(0, 12) lista.HorizontalAlignment = Enum.HorizontalAlignment.Right lista.Parent = botones
local botonMochila = UI.boton(botones, "Mochila", "madera", UDim2.fromOffset(200, 60), "🎒")
local botonIncubadora = UI.boton(botones, "Incubadora", "turquesa", UDim2.fromOffset(200, 60), "🥚")

------------------------------------------------------------------------------- ventanas
local abierta
local function mostrar(v)
	if abierta and abierta ~= v then abierta.Visible = false end
	abierta = v
	UI.abrir(v)
end

local niveles = { pollito = 7, cerdito = 4, rana = 3, pinguino = 3, zorro = 2, buho = 1 }
local fichas = {}
local function ficha(id)
	if fichas[id] then fichas[id]:Destroy() end
	local e = Mascotas.especie(id)
	local rz = Mascotas.RAREZAS[e.rareza]
	fichas[id] = UI.fichaMascota(gui, {
		nombre = e.nombre, rareza = e.rareza, nombreRareza = rz.nombre, modelo = modelos[id], nivel = niveles[id],
		ingreso = e.ingreso, maxIngreso = 200, velocidad = 30 + rz.orden * 14, suerte = rz.orden * 18,
		alEquipar = function() UI.aviso(gui, e.nombre .. " equipado", "verde") end,
		alSoltar = function() UI.aviso(gui, "Lo pensaré mejor", "rojo") end,
	})
	mostrar(fichas[id])
end

local filas = {}
for i, e in ipairs(Mascotas.ESPECIES) do
	filas[i] = { nombre = e.nombre, rareza = e.rareza, nombreRareza = Mascotas.RAREZAS[e.rareza].nombre, modelo = modelos[e.id], nivel = niveles[e.id], equipada = i <= 2 }
end
local mochila = UI.mochila(gui, filas, function(i) ficha(Mascotas.ESPECIES[i].id) end)

local total = Mascotas.probabilidadTotal()
local probabilidades = {}
for i, e in ipairs(Mascotas.ESPECIES) do
	probabilidades[i] = { e.nombre, e.rareza, tostring(math.floor(e.probabilidad / total * 1000 + 0.5) / 10) }
end
local incubadora = UI.incubadora(gui, {
	huevo = huevoUI,
	probabilidades = probabilidades,
	abrir = function()
		local e = Mascotas.sortear()
		return { nombre = e.nombre, rareza = e.rareza, nombreRareza = Mascotas.RAREZAS[e.rareza].nombre, modelo = modelos[e.id] }
	end,
})

botonMochila.MouseButton1Click:Connect(function() mostrar(mochila) end)
botonIncubadora.MouseButton1Click:Connect(function() mostrar(incubadora) end)

------------------------------------------------------------------------------- clics en el mundo
local function conectar(modelo, alPulsar)
	local clic = modelo:FindFirstChildOfClass("ClickDetector") or modelo:WaitForChild("ClickDetector", 10)
	if clic then clic.MouseClick:Connect(alPulsar) end
end
task.spawn(function()
	local mapa = workspace:WaitForChild("Muestra", 30)
	if not mapa then return end
	for _, m in ipairs(mapa:WaitForChild("Mascotas"):GetChildren()) do
		task.spawn(conectar, m, function() ficha(m.Name) end)
	end
	local huevo = mapa:WaitForChild("HuevoIncubadora", 10)
	if huevo then task.spawn(conectar, huevo, function() mostrar(incubadora) end) end
end)

UI.aviso(gui, "¡Bienvenido a la isla!", "azul")

-- Demostración: las monedas suben solas.
task.spawn(function()
	local monedas = 1250
	while true do
		task.wait(1)
		monedas = monedas + 35
		textoMonedas.Text = UI.numero(monedas)
		UI.pop(textoMonedas.Parent.Parent, 0.9)
	end
end)
