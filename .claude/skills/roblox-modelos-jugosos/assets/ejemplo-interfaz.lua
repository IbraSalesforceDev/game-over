--[[
	Interfaz de muestra: enseña todas las piezas de InterfazJugosa con datos de ejemplo.

	Dónde va: LocalScript en StarterPlayer > StarterPlayerScripts.
	Necesita en ReplicatedStorage: InterfazJugosa y Mascotas (y ModeloJugoso, que Mascotas usa).

	Qué pinta: estadísticas a la izquierda, multiplicador de suerte arriba, cartel de zona al
	entrar, hotbar abajo, botones Índice y Tienda, ventana de Índice (categoría + tarjetas por
	rareza con siluetas + barra de progreso) y ventana de Tienda (sección Destacado + huevo con
	probabilidades y botones de compra). Los números son de ejemplo: conéctalos a tus datos.
]]

local RS = game:GetService("ReplicatedStorage")
local UI = require(RS:WaitForChild("InterfazJugosa"))
local Mascotas = require(RS:WaitForChild("Mascotas"))

local gui = UI.pantalla("InterfazMuestra")

-- Modelos para la interfaz: se construyen en el cliente, sin meterlos en el mundo.
local modelos = {}
for _, e in ipairs(Mascotas.ESPECIES) do
	modelos[e.id] = (Mascotas.construir(e.id, Vector3.new()))
end

------------------------------------------------------------------------------- HUD
local stats = UI.marco({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -120), Size = UDim2.fromOffset(300, 180), Parent = gui })
UI.filaStat(stats, "🧊", "0/16", UI.Colores.Contador, UDim2.fromOffset(0, 0))
UI.filaStat(stats, "💪", UI.numero(2033), UI.Colores.Fuerza, UDim2.fromOffset(0, 60))
local _, textoDinero = UI.filaStat(stats, "💵", "$" .. UI.numero(4.72e19), UI.Colores.Dinero, UDim2.fromOffset(0, 120))

UI.pastillaMultiplicador(gui, "10.65X", "SUERTE")
UI.anunciarZona(gui, "Selva", Color3.fromRGB(70, 200, 60), "🌴", 3)

local ranuras = {}
local orden = { "zorro", "jirafa", "tortuga", "jirafa", "cerdito", "cerdito", "tortuga", "pollito", "cerdito", "pollito" }
for i, id in ipairs(orden) do
	local e = Mascotas.especie(id)
	ranuras[i] = { modelo = modelos[id], ingreso = "$" .. UI.numero(e.ingreso * 1e12 / (1 + i * 0.1)) .. "/s",
		etiqueta = (i == 3 and "DIAMANTE") or (i == 7 and "ORO") or nil }
end
UI.hotbar(gui, ranuras)

local columna = UI.marco({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.38, 0), Size = UDim2.fromOffset(170, 140), Parent = gui })
local lista = Instance.new("UIListLayout") lista.Padding = UDim.new(0, 12) lista.Parent = columna
local botonIndice = UI.boton(columna, "Índice", "azul", UDim2.fromOffset(170, 60), "📘")
local botonTienda = UI.boton(columna, "Tienda", "naranja", UDim2.fromOffset(170, 60), "🛒")

------------------------------------------------------------------------------- índice
local ventanaIndice, cuerpoIndice = UI.ventana(gui, "Índice", { color = "azul" })
local descubiertos = { pollito = true, cerdito = true, tortuga = true }
local nDesc = 0
for _ in pairs(descubiertos) do nDesc = nDesc + 1 end
local barra = UI.barraProgreso(cuerpoIndice, nDesc, #Mascotas.ESPECIES, "🌴", UDim2.new(1, -20, 0, 46))
barra.LayoutOrder = 1

local fila = UI.marco({ Size = UDim2.new(1, -10, 0, 340), LayoutOrder = 2, Parent = cuerpoIndice })
UI.tarjetaCategoria(fila, { nombre = "Selva", color = Color3.fromRGB(255, 120, 20), modelo = modelos.jirafa,
	porcentaje = math.floor(nDesc / #Mascotas.ESPECIES * 100) }, UDim2.fromOffset(170, 330))
local rejilla = UI.marco({ Position = UDim2.fromOffset(186, 0), Size = UDim2.new(1, -186, 1, 0), Parent = fila })
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(150, 150)
grid.CellPadding = UDim2.fromOffset(12, 12)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = rejilla
for i, e in ipairs(Mascotas.ESPECIES) do
	local rz = Mascotas.RAREZAS[e.rareza]
	UI.tarjetaRareza(rejilla, { nombre = e.nombre, rareza = e.rareza, textoRareza = rz.nombre, modelo = modelos[e.id], descubierto = descubiertos[e.id] }).LayoutOrder = i
end

------------------------------------------------------------------------------- tienda
local ventanaTienda, cuerpoTienda, cabecera = UI.ventana(gui, "Tienda", { color = "naranja" })
local regalo = UI.boton(cabecera, "¡REGALO!", "azul", UDim2.fromOffset(200, 58), "🎁")
regalo.AnchorPoint = Vector2.new(1, 0.5)
regalo.Position = UDim2.new(1, -86, 0.5, 0)
regalo.ZIndex = 22

UI.seccion(cuerpoTienda, "Destacado", 1)
UI.tarjetaHuevo(cuerpoTienda, {
	titulo = "HUEVO HELADO",
	nuevo = true,
	colores = { Color3.fromRGB(110, 190, 255), Color3.fromRGB(30, 60, 170) },
	modeloHuevo = Mascotas.huevo(Color3.fromRGB(40, 60, 170), Color3.fromRGB(80, 220, 255)),
	premios = {
		{ "40%", modelos.pollito, "💵 120%" },
		{ "27%", modelos.cerdito, "💵 190%" },
		{ "18%", modelos.tortuga, "💵 275%" },
		{ "10%", modelos.jirafa, "💵 385%" },
		{ "5%", modelos.zorro, "💵 625%" },
	},
	compras = { { texto = "Comprar x1", precio = 99 }, { texto = "Comprar x3", precio = 249 }, { texto = "Comprar x10", precio = 799 } },
	alComprar = function(i)
		-- Conecta aquí MarketplaceService:PromptProductPurchase(jugador, ID_DE_TU_PRODUCTO) y entrega
		-- el premio en el servidor con ProcessReceipt. Nunca decidas el premio en el cliente.
		print("Compra pulsada:", i)
	end,
	alProbabilidades = function() print("Muestra aquí la tabla completa de probabilidades") end,
}, 2)

botonIndice.MouseButton1Click:Connect(function() ventanaTienda.Visible = false UI.abrir(ventanaIndice) end)
botonTienda.MouseButton1Click:Connect(function() ventanaIndice.Visible = false UI.abrir(ventanaTienda) end)

-- Demostración del contador de dinero que sube.
task.spawn(function()
	local dinero = 4.72e19
	while true do
		task.wait(1)
		dinero = dinero * 1.03
		textoDinero.Text = "$" .. UI.numero(dinero)
		UI.pop(textoDinero.Parent)
	end
end)
