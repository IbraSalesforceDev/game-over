--[[
	Escenario: piezas de mapa en el estilo "simulador de bloques".
	No es un mapa: son las piezas con las que se monta cualquiera (suelo a cuadros con studs,
	mesetas con el borde de césped que gotea, agua, caminos, vegetación de bloques, rocas, vallas).

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "Escenario" (junto a "ModeloJugoso").
	Todas las funciones reciben el padre (Folder/Model) y posiciones en studs. Devuelven el Model.
]]

local MJ = require(script.Parent:WaitForChild("ModeloJugoso"))

local Escenario = {}
local P = MJ.parte
local azar = Random.new(1129)

local function modelo(nombre, padre)
	local m = Instance.new("Model")
	m.Name = nombre
	m.Parent = padre
	return m
end

------------------------------------------------------------------------------- suelo, caminos y agua

-- Suelo a cuadros con studs (la textura trae el tablero de dos tonos; aquí solo se elige el color).
function Escenario.suelo(padre, centro, tam, color)
	local s = P({ Name = "Suelo", Size = Vector3.new(tam.X, 2, tam.Y), Color = color or MJ.Paleta.Cesped,
		CFrame = CFrame.new(centro - Vector3.new(0, 1, 0)), Parent = padre })
	MJ.studs(s)
	return s
end

-- Franja de suelo de otro color (camino de arena, naranja...) entre dos esquinas, apenas elevada.
function Escenario.camino(padre, x0, z0, x1, z1, color, y)
	local c = P({ Name = "Camino", Size = Vector3.new(math.abs(x1 - x0), 0.2, math.abs(z1 - z0)), Color = color or MJ.Paleta.Arena,
		CFrame = CFrame.new((x0 + x1) / 2, (y or 0) + 0.1, (z0 + z1) / 2), Parent = padre })
	MJ.studs(c)
	return c
end

-- Agua plana de color (no Terrain): azul limpio, algo de transparencia. Su cara de arriba queda
-- 0,05 studs por encima de "y" para que tape el suelo que haya debajo.
function Escenario.agua(padre, x0, z0, x1, z1, y)
	return P({ Name = "Agua", Size = Vector3.new(math.abs(x1 - x0), 1, math.abs(z1 - z0)), Color = MJ.Paleta.Agua,
		Transparency = 0.1, Reflectance = 0.05, CanCollide = false,
		CFrame = CFrame.new((x0 + x1) / 2, (y or 0) - 0.45, (z0 + z1) / 2), Parent = padre })
end

------------------------------------------------------------------------------- mesetas y acantilados

-- Meseta de tierra con tapa de césped que sobresale y gotea por los bordes en escalones de píxel.
-- base = centro de la cara de abajo; tam = (ancho X, alto, fondo Z).
-- Es la pieza que da el aspecto de "cañón de bloques": úsala en filas para hacer paredes.
function Escenario.meseta(padre, base, tam, colorCesped, colorTierra, conGoteo)
	colorCesped = colorCesped or MJ.Paleta.Cesped
	colorTierra = colorTierra or MJ.Paleta.Tierra
	local m = modelo("Meseta", padre)
	local alto = tam.Y
	local tierra = P({ Name = "Tierra", Size = Vector3.new(tam.X, alto - 1, tam.Z), Color = colorTierra,
		CFrame = CFrame.new(base + Vector3.new(0, (alto - 1) / 2, 0)), Parent = m })
	MJ.studs(tierra, MJ.CARAS_LADOS)
	local tapa = P({ Name = "Cesped", Size = Vector3.new(tam.X + 0.4, 1.2, tam.Z + 0.4), Color = colorCesped,
		CFrame = CFrame.new(base + Vector3.new(0, alto - 0.6, 0)), Parent = m })
	MJ.studs(tapa, MJ.CARAS_TODAS)

	if conGoteo ~= false then
		-- Goteo: tiras de césped de 2 studs que cuelgan 1-3 studs por cada lado.
		local yTop = base.Y + alto - 1.2
		local function tira(pos, ancho, eje)
			local largo = ({ 0.6, 1.2, 1.2, 2, 2.8 })[azar:NextInteger(1, 5)]
			local tamTira = eje == "x" and Vector3.new(ancho, largo, 0.25) or Vector3.new(0.25, largo, ancho)
			local p = P({ Name = "Goteo", Size = tamTira, Color = colorCesped, CanCollide = false,
				CFrame = CFrame.new(pos - Vector3.new(0, largo / 2, 0)), Parent = m })
			MJ.studs(p, MJ.CARAS_LADOS, 8)
		end
		for x = -tam.X / 2 + 1, tam.X / 2 - 1, 2 do
			tira(Vector3.new(base.X + x, yTop, base.Z - tam.Z / 2 - 0.12), 2, "x")
			tira(Vector3.new(base.X + x, yTop, base.Z + tam.Z / 2 + 0.12), 2, "x")
		end
		for z = -tam.Z / 2 + 1, tam.Z / 2 - 1, 2 do
			tira(Vector3.new(base.X - tam.X / 2 - 0.12, yTop, base.Z + z), 2, "z")
			tira(Vector3.new(base.X + tam.X / 2 + 0.12, yTop, base.Z + z), 2, "z")
		end
	end
	return m
end

-- Pared de mesetas escalonadas a lo largo de X: varias mesetas de alturas distintas pegadas.
function Escenario.pared(padre, desdeX, hastaX, z, fondo, altoMin, altoMax, colorCesped, colorTierra)
	local m = modelo("Pared", padre)
	local x = desdeX
	while x < hastaX do
		local ancho = math.min(azar:NextInteger(2, 4) * 4, hastaX - x)
		local alto = azar:NextInteger(math.floor(altoMin / 2), math.floor(altoMax / 2)) * 2
		Escenario.meseta(m, Vector3.new(x + ancho / 2, 0, z), Vector3.new(ancho, alto, fondo), colorCesped, colorTierra)
		x = x + ancho
	end
	return m
end

------------------------------------------------------------------------------- vegetación

-- Árbol de selva: tronco escalonado, copas planas en capas y lianas colgando.
function Escenario.arbolSelva(padre, pos, alto)
	alto = alto or 9
	local m = modelo("ArbolSelva", padre)
	local tronco = MJ.Paleta.MaderaOscura
	P({ Name = "Tronco", Size = Vector3.new(1.4, alto * 0.55, 1.4), Color = tronco, CFrame = CFrame.new(pos + Vector3.new(0, alto * 0.275, 0)), Parent = m })
	P({ Name = "Tronco", Size = Vector3.new(1.1, alto * 0.5, 1.1), Color = tronco, CFrame = CFrame.new(pos + Vector3.new(0.4, alto * 0.75, 0.2)), Parent = m })
	for _, r in ipairs({ { -1.6, 0.5, 0 }, { 1.4, 0.45, 0.8 } }) do
		P({ Name = "Rama", Size = Vector3.new(2.6, 0.6, 0.6), Color = tronco,
			CFrame = CFrame.new(pos + Vector3.new(r[1] * 0.6, alto * 0.7, r[3])) * CFrame.Angles(0, 0, r[1] > 0 and -r[2] or r[2]), Parent = m })
	end
	local copas = {
		{ Vector3.new(0.4, alto, 0.2), Vector3.new(7, 1, 6), MJ.Paleta.Hoja },
		{ Vector3.new(-2.2, alto - 1.2, -0.5), Vector3.new(4, 0.9, 4), MJ.Paleta.HojaClara },
		{ Vector3.new(2.6, alto - 0.9, 1.4), Vector3.new(4, 0.9, 3.5), MJ.Paleta.HojaClara },
		{ Vector3.new(0.6, alto + 0.9, 0), Vector3.new(4, 0.9, 3.5), MJ.Paleta.HojaClara },
	}
	for _, c in ipairs(copas) do
		local hoja = P({ Name = "Copa", Size = c[2], Color = c[3], CFrame = CFrame.new(pos + c[1]), Parent = m })
		MJ.studs(hoja, MJ.CARAS_TODAS, 4)
		-- Lianas: tiras finas que cuelgan del borde de la copa.
		for _ = 1, 3 do
			local lx = (azar:NextNumber() - 0.5) * (c[2].X - 0.6)
			local lz = (azar:NextNumber() > 0.5 and 1 or -1) * (c[2].Z / 2 - 0.2)
			local largo = 1.5 + azar:NextNumber() * 3
			P({ Name = "Liana", Size = Vector3.new(0.2, largo, 0.2), Color = Color3.fromRGB(60, 150, 60), CanCollide = false,
				CFrame = CFrame.new(pos + c[1] + Vector3.new(lx, -c[2].Y / 2 - largo / 2, lz)), Parent = m })
		end
	end
	return m
end

-- Árbol de cubos sencillo (bosque, granja).
function Escenario.arbolCubos(padre, pos, escala)
	local t = escala or 1
	local m = modelo("Arbol", padre)
	P({ Name = "Tronco", Size = Vector3.new(1.4, 5, 1.4) * t, Color = MJ.Paleta.Madera, CFrame = CFrame.new(pos + Vector3.new(0, 2.5 * t, 0)), Parent = m })
	for _, h in ipairs({ { Vector3.new(0, 5.8, 0), Vector3.new(5.5, 3, 5.5), MJ.Paleta.Hoja }, { Vector3.new(0.4, 7.8, 0.3), Vector3.new(3.6, 2, 3.6), MJ.Paleta.HojaClara } }) do
		local p = P({ Name = "Hojas", Size = h[2] * t, Color = h[3], CFrame = CFrame.new(pos + h[1] * t), Parent = m })
		MJ.studs(p, MJ.CARAS_TODAS, 4)
	end
	return m
end

-- Palmera: tronco de segmentos alternos que se curva, hojas largas caídas y cocos.
function Escenario.palmera(padre, pos, alto)
	alto = alto or 10
	local m = modelo("Palmera", padre)
	local n = math.floor(alto / 1.2)
	local x = 0
	for i = 0, n - 1 do
		x = x + 0.12 * i / n * 2
		P({ Name = "Tronco", Size = Vector3.new(1.1, 1.15, 1.1), Color = (i % 2 == 0) and Color3.fromRGB(120, 96, 80) or Color3.fromRGB(150, 128, 108),
			CFrame = CFrame.new(pos + Vector3.new(x, 0.6 + i * 1.15, 0)), Parent = m })
	end
	local cima = pos + Vector3.new(x, n * 1.15 + 0.3, 0)
	for k = 0, 6 do
		local a = k / 7 * math.pi * 2
		local hoja = CFrame.new(cima) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(-20), 0, 0)
		local p = P({ Name = "Hoja", Size = Vector3.new(1.4, 0.3, 5), Color = (k % 2 == 0) and MJ.Paleta.Hoja or MJ.Paleta.HojaClara,
			CFrame = hoja * CFrame.new(0, -0.6, -2.4), Parent = m })
		MJ.studs(p, nil, 4)
		P({ Name = "PuntaHoja", Size = Vector3.new(1, 0.3, 1.6), Color = p.Color, CFrame = hoja * CFrame.new(0, -1.6, -5.2) * CFrame.Angles(math.rad(-35), 0, 0), Parent = m })
	end
	for k = 0, 2 do
		local a = k / 3 * math.pi * 2
		P({ Name = "Coco", Size = Vector3.new(0.6, 0.6, 0.6), Color = Color3.fromRGB(110, 70, 40),
			CFrame = CFrame.new(cima + Vector3.new(math.cos(a) * 0.6, -0.6, math.sin(a) * 0.6)), Parent = m })
	end
	return m
end

-- Bambú: cañas verde claro con nudos más oscuros y alguna hoja.
function Escenario.bambu(padre, pos, cantidad)
	local m = modelo("Bambu", padre)
	for k = 1, cantidad or 3 do
		local base = pos + Vector3.new((azar:NextNumber() - 0.5) * 2, 0, (azar:NextNumber() - 0.5) * 2)
		local tramos = azar:NextInteger(4, 7)
		for i = 0, tramos - 1 do
			P({ Name = "Cana", Size = Vector3.new(0.6, 1.3, 0.6), Color = Color3.fromRGB(170, 215, 90), CFrame = CFrame.new(base + Vector3.new(0, 0.65 + i * 1.4, 0)), Parent = m })
			P({ Name = "Nudo", Size = Vector3.new(0.7, 0.12, 0.7), Color = Color3.fromRGB(120, 170, 60), CFrame = CFrame.new(base + Vector3.new(0, 1.37 + i * 1.4, 0)), Parent = m })
		end
		P({ Name = "Hoja", Size = Vector3.new(1.6, 0.12, 0.5), Color = MJ.Paleta.HojaClara,
			CFrame = CFrame.new(base + Vector3.new(0.7, tramos * 1.4 - 0.3, 0)) * CFrame.Angles(0, 0, math.rad(-25)), Parent = m })
	end
	return m
end

-- Helecho o planta baja: láminas que se abren desde el centro, con alguna flor.
function Escenario.helecho(padre, pos, colorFlor)
	local m = modelo("Helecho", padre)
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2 + azar:NextNumber() * 0.3
		P({ Name = "Hoja", Size = Vector3.new(0.7, 0.15, 2.2), Color = (k % 2 == 0) and MJ.Paleta.Hoja or MJ.Paleta.HojaClara, CanCollide = false,
			CFrame = CFrame.new(pos + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(30), 0, 0) * CFrame.new(0, 0, -1), Parent = m })
	end
	if colorFlor then
		P({ Name = "Flor", Size = Vector3.new(0.5, 0.5, 0.5), Color = colorFlor, CFrame = CFrame.new(pos + Vector3.new(0.3, 1.1, 0.2)), Parent = m })
	end
	return m
end

function Escenario.roca(padre, pos, tam)
	local t = tam or 2
	local m = modelo("Roca", padre)
	local a = P({ Name = "Roca", Size = Vector3.new(t * 1.4, t * 0.8, t * 1.1), Color = MJ.Paleta.Roca, CFrame = CFrame.new(pos + Vector3.new(0, t * 0.4, 0)), Parent = m })
	local b = P({ Name = "Roca", Size = Vector3.new(t * 0.8, t * 0.6, t * 0.8), Color = MJ.aclarar(MJ.Paleta.Roca, 0.12), CFrame = CFrame.new(pos + Vector3.new(t * 0.2, t * 1.05, -t * 0.1)), Parent = m })
	MJ.studs(a) MJ.studs(b)
	return m
end

function Escenario.valla(padre, desde, hasta, color)
	color = color or MJ.Paleta.Madera
	local m = modelo("Valla", padre)
	local dir = hasta - desde
	local n = math.max(1, math.floor(dir.Magnitude / 2.5))
	for i = 0, n do
		P({ Name = "Poste", Size = Vector3.new(0.5, 1.8, 0.5), Color = MJ.oscurecer(color, 0.15), CFrame = CFrame.new(desde + dir * (i / n) + Vector3.new(0, 0.9, 0)), Parent = m })
	end
	local orient = CFrame.lookAt(desde + dir / 2, hasta)
	for _, y in ipairs({ 0.7, 1.35 }) do
		P({ Name = "Travesano", Size = Vector3.new(0.3, 0.35, dir.Magnitude), Color = color, CFrame = orient + Vector3.new(0, y, 0), Parent = m })
	end
	return m
end

------------------------------------------------------------------------------- isla flotante y construcciones

-- Isla flotante: meseta de césped con goteo y, debajo, capas de tierra y roca que se estrechan
-- en escalones hasta acabar en punta. "centro" es el centro de la superficie de césped.
function Escenario.isla(padre, centro, ancho, fondo, grosor)
	local m = modelo("Isla", padre)
	grosor = grosor or 8
	Escenario.meseta(m, centro - Vector3.new(0, grosor, 0), Vector3.new(ancho, grosor, fondo))
	local y = centro.Y - grosor
	local w, d = ancho - 4, fondo - 4
	local capa = 0
	while w > 4 and d > 4 do
		local alto = 3
		local color = capa < 2 and MJ.Paleta.Tierra or MJ.Paleta.Roca
		local p = P({ Name = "Raiz", Size = Vector3.new(w, alto, d), Color = color, CFrame = CFrame.new(centro.X, y - alto / 2, centro.Z), Parent = m })
		MJ.studs(p, MJ.CARAS_LADOS)
		y = y - alto
		w = w - azar:NextInteger(3, 5) * 2
		d = d - azar:NextInteger(3, 5) * 2
		capa = capa + 1
	end
	return m
end

-- Casita de madera con tejado escalonado, puerta, ventanas y chimenea. Mira hacia -Z.
function Escenario.casita(padre, pos, colorTejado)
	local m = modelo("Casita", padre)
	local madera, oscura = Color3.fromRGB(196, 140, 90), MJ.Paleta.MaderaOscura
	colorTejado = colorTejado or Color3.fromRGB(220, 70, 60)
	local paredes = P({ Name = "Paredes", Size = Vector3.new(10, 6, 8), Color = madera, CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)), Parent = m })
	MJ.studs(paredes, MJ.CARAS_LADOS, 4)
	for _, x in ipairs({ -5, 5 }) do
		for _, z in ipairs({ -4, 4 }) do
			P({ Name = "Esquina", Size = Vector3.new(0.8, 6.2, 0.8), Color = oscura, CFrame = CFrame.new(pos + Vector3.new(x, 3.1, z)), Parent = m })
		end
	end
	for i = 0, 3 do
		local t = P({ Name = "Tejado", Size = Vector3.new(11.6 - i * 2.6, 1.2, 9.6 - i * 2.2), Color = (i % 2 == 0) and colorTejado or MJ.oscurecer(colorTejado, 0.12),
			CFrame = CFrame.new(pos + Vector3.new(0, 6.6 + i * 1.2, 0)), Parent = m })
		MJ.studs(t, MJ.CARAS_TODAS, 4)
	end
	P({ Name = "Chimenea", Size = Vector3.new(1.4, 3, 1.4), Color = MJ.Paleta.Roca, CFrame = CFrame.new(pos + Vector3.new(3, 8.8, 1.5)), Parent = m })
	P({ Name = "Puerta", Size = Vector3.new(2.2, 3.6, 0.3), Color = oscura, CFrame = CFrame.new(pos + Vector3.new(0, 1.8, -4.1)), Parent = m })
	P({ Name = "Pomo", Size = Vector3.new(0.3, 0.3, 0.2), Color = Color3.fromRGB(255, 200, 40), CFrame = CFrame.new(pos + Vector3.new(0.7, 1.8, -4.3)), Parent = m })
	for _, x in ipairs({ -3.2, 3.2 }) do
		P({ Name = "Ventana", Size = Vector3.new(1.8, 1.6, 0.2), Color = Color3.fromRGB(150, 215, 255), CFrame = CFrame.new(pos + Vector3.new(x, 3.6, -4.05)), Parent = m })
		P({ Name = "Marco", Size = Vector3.new(2.2, 0.25, 0.3), Color = oscura, CFrame = CFrame.new(pos + Vector3.new(x, 2.7, -4.1)), Parent = m })
		local f = P({ Name = "Jardinera", Size = Vector3.new(2, 0.5, 0.6), Color = oscura, CFrame = CFrame.new(pos + Vector3.new(x, 2.4, -4.4)), Parent = m })
		for k = 0, 2 do
			P({ Name = "Flor", Size = Vector3.new(0.4, 0.4, 0.4), Color = (k == 1) and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(255, 90, 140),
				CFrame = CFrame.new(f.Position + Vector3.new(-0.6 + k * 0.6, 0.4, 0)), Parent = m })
		end
	end
	P({ Name = "Escalon", Size = Vector3.new(3.4, 0.4, 1.4), Color = MJ.Paleta.Roca, CFrame = CFrame.new(pos + Vector3.new(0, 0.2, -4.8)), Parent = m })
	return m
end

-- Estanque cuadrado con borde de piedras, nenúfares y alguna piedra suelta.
function Escenario.estanque(padre, centro, ancho, fondo)
	local m = modelo("Estanque", padre)
	Escenario.agua(m, centro.X - ancho / 2, centro.Z - fondo / 2, centro.X + ancho / 2, centro.Z + fondo / 2, centro.Y + 0.15)
	local function piedra(x, z, w, d)
		local p = P({ Name = "Borde", Size = Vector3.new(w, 0.8, d), Color = MJ.aclarar(MJ.Paleta.Roca, azar:NextNumber() * 0.15),
			CFrame = CFrame.new(centro + Vector3.new(x, 0.4, z)), Parent = m })
		MJ.studs(p, nil, 4)
	end
	for x = -ancho / 2, ancho / 2 - 2, 2 do
		piedra(x + 1, -fondo / 2 - 0.75, 2, 1.5)
		piedra(x + 1, fondo / 2 + 0.75, 2, 1.5)
	end
	for z = -fondo / 2 - 1.5, fondo / 2 - 0.5, 2 do
		piedra(-ancho / 2 - 0.75, z + 1, 1.5, 2)
		piedra(ancho / 2 + 0.75, z + 1, 1.5, 2)
	end
	for k = 1, 4 do
		local x, z = (azar:NextNumber() - 0.5) * (ancho - 3), (azar:NextNumber() - 0.5) * (fondo - 3)
		P({ Name = "Nenufar", Size = Vector3.new(1.4, 0.1, 1.4), Color = MJ.Paleta.HojaClara, CFrame = CFrame.new(centro + Vector3.new(x, 0.3, z)) * CFrame.Angles(0, azar:NextNumber() * 3, 0), Parent = m })
		if k % 2 == 0 then
			P({ Name = "Flor", Size = Vector3.new(0.4, 0.3, 0.4), Color = Color3.fromRGB(255, 150, 200), CFrame = CFrame.new(centro + Vector3.new(x, 0.5, z)), Parent = m })
		end
	end
	return m
end

-- Macizo de flores: caja de madera con flores de bloque.
function Escenario.flores(padre, pos, color)
	local m = modelo("Flores", padre)
	local caja = P({ Name = "Macetero", Size = Vector3.new(3, 0.8, 1.6), Color = MJ.Paleta.Madera, CFrame = CFrame.new(pos + Vector3.new(0, 0.4, 0)), Parent = m })
	MJ.studs(caja, MJ.CARAS_LADOS, 4)
	P({ Name = "Tierra", Size = Vector3.new(2.7, 0.1, 1.3), Color = MJ.Paleta.TierraOscura, CFrame = CFrame.new(pos + Vector3.new(0, 0.82, 0)), Parent = m })
	for k = 0, 3 do
		local x = -1 + k * 0.66
		P({ Name = "Tallo", Size = Vector3.new(0.15, 0.6, 0.15), Color = MJ.Paleta.Hoja, CFrame = CFrame.new(pos + Vector3.new(x, 1.15, 0)), Parent = m })
		P({ Name = "Flor", Size = Vector3.new(0.5, 0.5, 0.5), Color = (k % 2 == 0) and (color or Color3.fromRGB(255, 90, 140)) or Color3.fromRGB(255, 220, 60),
			CFrame = CFrame.new(pos + Vector3.new(x, 1.6, 0)), Parent = m })
	end
	return m
end

-- Camino de losas de piedra entre dos puntos (con un poco de desorden).
function Escenario.caminoPiedras(padre, desde, hasta)
	local m = modelo("CaminoPiedras", padre)
	local dir = hasta - desde
	local n = math.max(1, math.floor(dir.Magnitude / 2.6))
	for i = 0, n do
		local p = desde + dir * (i / n) + Vector3.new((azar:NextNumber() - 0.5) * 0.8, 0, (azar:NextNumber() - 0.5) * 0.8)
		local losa = P({ Name = "Losa", Size = Vector3.new(2, 0.3, 2), Color = MJ.aclarar(MJ.Paleta.Roca, 0.1 + azar:NextNumber() * 0.15),
			CFrame = CFrame.new(p + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, azar:NextNumber() * 0.5, 0), Parent = m })
		MJ.studs(losa, nil, 4)
	end
	return m
end

-- Incubadora: nido de paja sobre una base de piedra con ribete dorado. Devuelve el modelo
-- y la posición donde va el huevo.
function Escenario.incubadora(padre, pos)
	local m = modelo("Incubadora", padre)
	local base = P({ Name = "Base", Size = Vector3.new(6, 1.2, 6), Color = MJ.Paleta.Roca, CFrame = CFrame.new(pos + Vector3.new(0, 0.6, 0)), Parent = m })
	MJ.studs(base, MJ.CARAS_TODAS, 4)
	P({ Name = "Ribete", Size = Vector3.new(6.2, 0.3, 6.2), Color = Color3.fromRGB(255, 200, 40), CFrame = CFrame.new(pos + Vector3.new(0, 1.25, 0)), Parent = m })
	local paja = Color3.fromRGB(235, 200, 90)
	for _, x in ipairs({ -1.6, 1.6 }) do
		P({ Name = "Paja", Size = Vector3.new(0.8, 0.8, 4), Color = paja, CFrame = CFrame.new(pos + Vector3.new(x, 1.8, 0)), Parent = m })
		P({ Name = "Paja", Size = Vector3.new(4, 0.8, 0.8), Color = MJ.oscurecer(paja, 0.06), CFrame = CFrame.new(pos + Vector3.new(0, 1.8, x)), Parent = m })
	end
	P({ Name = "Fondo", Size = Vector3.new(3, 0.3, 3), Color = MJ.oscurecer(paja, 0.12), CFrame = CFrame.new(pos + Vector3.new(0, 1.55, 0)), Parent = m })
	return m, pos + Vector3.new(0, 1.7, 0)
end

-- Cartel de madera con texto gordo (SurfaceGui en la cara delantera, que mira a -Z).
function Escenario.cartel(padre, pos, texto, giroY)
	local m = modelo("Cartel", padre)
	local cf = CFrame.new(pos) * CFrame.Angles(0, giroY or 0, 0)
	P({ Name = "Poste", Size = Vector3.new(0.5, 3.5, 0.5), Color = MJ.Paleta.MaderaOscura, CFrame = cf * CFrame.new(0, 1.75, 0.1), Parent = m })
	local tabla = P({ Name = "Tabla", Size = Vector3.new(6, 1.8, 0.4), Color = MJ.Paleta.Madera, CFrame = cf * CFrame.new(0, 3.6, 0), Parent = m })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.PixelsPerStud = 40
	sg.Parent = tabla
	local marco = Instance.new("Frame")
	marco.BackgroundTransparency = 1
	marco.Size = UDim2.fromScale(0.9, 0.8)
	marco.Position = UDim2.fromScale(0.05, 0.1)
	marco.Parent = sg
	MJ.textoGordo(marco, texto, MJ.Paleta.Blanco, 4)
	return m
end

return Escenario
