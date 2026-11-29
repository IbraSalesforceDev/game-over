--[[
	Mascotas: skins de animales en estilo voxel (todo bloques) y catálogo de rarezas.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "Mascotas" (junto a "ModeloJugoso").
	Uso:      local Mascotas = require(game.ReplicatedStorage.Mascotas)
	          local modelo, cabeza = Mascotas.construir("rana", Vector3.new(0, 0, 0))

	Receta del estilo (ver references/estilo-visual.md):
	  - Solo bloques (Part de caja). Nada de esferas: lo redondo se insinúa con escalones.
	  - Proporciones del animal real, un poco simplificadas; cabeza algo más grande de lo normal.
	  - Ojos de píxel: bloque negro pequeño con un píxel blanco de brillo.
	  - Los dibujos (manchas, rayas, caparazón) son bloques finos pegados a la superficie.
	  - SmoothPlastic, sin neón. 15-45 piezas.
	Todas miran hacia -Z y se apoyan en el suelo: "origen" es el punto entre las patas.
]]

local MJ = require(script.Parent:WaitForChild("ModeloJugoso"))

local Mascotas = {}

-- Colores de las tarjetas y textos de cada rareza (los usa también InterfazJugosa).
Mascotas.RAREZAS = {
	comun = { orden = 1, nombre = "Común", color = Color3.fromRGB(170, 176, 190) },
	raro = { orden = 2, nombre = "Raro", color = Color3.fromRGB(40, 190, 220) },
	epico = { orden = 3, nombre = "Épico", color = Color3.fromRGB(230, 70, 160) },
	legendario = { orden = 4, nombre = "Legendario", color = Color3.fromRGB(255, 176, 30) },
	mitico = { orden = 5, nombre = "Mítico", color = Color3.fromRGB(120, 90, 255) },
}

-- Las probabilidades suman 100 para leerlas como %. Si añades una especie, reparte de nuevo
-- (la incubadora calcula el % real con Mascotas.probabilidadTotal, pero 100 es más claro).
Mascotas.ESPECIES = {
	{ id = "pollito", nombre = "Pollito", rareza = "comun", ingreso = 5, probabilidad = 40 },
	{ id = "cerdito", nombre = "Cerdito", rareza = "comun", ingreso = 8, probabilidad = 27 },
	{ id = "rana", nombre = "Rana", rareza = "raro", ingreso = 20, probabilidad = 13 },
	{ id = "pinguino", nombre = "Pingüino", rareza = "raro", ingreso = 25, probabilidad = 12 },
	{ id = "zorro", nombre = "Zorro", rareza = "epico", ingreso = 60, probabilidad = 6 },
	{ id = "buho", nombre = "Búho Rey", rareza = "legendario", ingreso = 180, probabilidad = 2 },
}

function Mascotas.especie(id)
	for _, e in ipairs(Mascotas.ESPECIES) do
		if e.id == id then return e end
	end
	return nil
end

-- Probabilidad total del catálogo (para mostrar % reales en la incubadora).
function Mascotas.probabilidadTotal()
	local t = 0
	for _, e in ipairs(Mascotas.ESPECIES) do t = t + (e.probabilidad or 0) end
	return t
end

-- Elige una especie según su probabilidad. Hazlo SIEMPRE en el servidor si hay algo en juego.
function Mascotas.sortear(azar)
	local r = (azar and azar:NextNumber() or math.random()) * Mascotas.probabilidadTotal()
	for _, e in ipairs(Mascotas.ESPECIES) do
		r = r - (e.probabilidad or 0)
		if r <= 0 then return e end
	end
	return Mascotas.ESPECIES[#Mascotas.ESPECIES]
end

-- Devuelve B(nombre, pos, tam, color, giro). giro (opcional) son grados como Vector3.new(x, y, z):
-- la pieza gira sobre su propio centro (aletas abiertas, orejas inclinadas, colas levantadas).
local function kit(m, cf)
	return function(nombre, pos, tam, color, giro)
		local p = MJ.bloque(m, cf, pos, tam, color, nombre)
		if giro then
			p.CFrame = cf * CFrame.new(pos) * CFrame.Angles(math.rad(giro.X), math.rad(giro.Y), math.rad(giro.Z))
		end
		return p
	end
end

-- Ojo de píxel en la cara delantera de una cabeza. x = separación, y = altura, z = cara delantera.
local function ojos(B, x, y, z, tam)
	local t = tam or 0.28
	local lista = {}
	for _, s in ipairs({ -1, 1 }) do
		table.insert(lista, B("Ojo", Vector3.new(s * x, y, z - 0.02), Vector3.new(t, t * 1.15, 0.08), MJ.Paleta.Negro))
		B("Brillo", Vector3.new(s * x + t * 0.22, y + t * 0.25, z - 0.06), Vector3.new(t * 0.35, t * 0.35, 0.04), MJ.Paleta.Blanco)
	end
	return lista
end

local constructores = {}

function constructores.pollito(m, cf)
	local B = kit(m, cf)
	local amarillo, naranja = Color3.fromRGB(255, 214, 60), Color3.fromRGB(255, 140, 30)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.35, 0), Vector3.new(2, 1.7, 2), amarillo)
	B("Tripa", Vector3.new(0, 1.15, -1.0), Vector3.new(1.4, 1.1, 0.1), Color3.fromRGB(255, 236, 140))
	local cabeza = B("Cabeza", Vector3.new(0, 2.75, -0.55), Vector3.new(1.5, 1.35, 1.4), amarillo)
	B("Pico", Vector3.new(0, 2.6, -1.45), Vector3.new(0.5, 0.3, 0.45), naranja)
	ojos(B, 0.38, 2.9, -1.25, 0.26)
	B("Cresta", Vector3.new(0, 3.55, -0.75), Vector3.new(0.3, 0.3, 0.3), Color3.fromRGB(240, 60, 60))
	B("Cresta", Vector3.new(0, 3.65, -0.45), Vector3.new(0.3, 0.5, 0.3), Color3.fromRGB(240, 60, 60))
	for _, s in ipairs({ -1, 1 }) do
		B("Ala", Vector3.new(s * 1.12, 1.45, 0.1), Vector3.new(0.25, 1, 1.3), Color3.fromRGB(245, 196, 40))
		B("Pata", Vector3.new(s * 0.45, 0.3, 0), Vector3.new(0.2, 0.6, 0.2), naranja)
		B("Pie", Vector3.new(s * 0.45, 0.05, -0.15), Vector3.new(0.5, 0.1, 0.6), naranja)
	end
	B("Cola", Vector3.new(0, 1.9, 1.1), Vector3.new(0.6, 0.5, 0.3), Color3.fromRGB(245, 196, 40))
	return cuerpo, cabeza
end

function constructores.cerdito(m, cf)
	local B = kit(m, cf)
	local rosa, hocico = Color3.fromRGB(250, 160, 180), Color3.fromRGB(240, 120, 150)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.5, 0), Vector3.new(2.4, 1.8, 3), rosa)
	local cabeza = B("Cabeza", Vector3.new(0, 1.95, -1.9), Vector3.new(1.8, 1.6, 1.3), rosa)
	B("Hocico", Vector3.new(0, 1.65, -2.7), Vector3.new(0.95, 0.6, 0.3), hocico)
	for _, s in ipairs({ -1, 1 }) do
		B("Nariz", Vector3.new(s * 0.2, 1.65, -2.87), Vector3.new(0.18, 0.22, 0.05), Color3.fromRGB(140, 50, 80))
		B("Oreja", Vector3.new(s * 0.6, 2.88, -1.75), Vector3.new(0.5, 0.35, 0.2), hocico)
		B("PuntaOreja", Vector3.new(s * 0.7, 2.75, -2.0), Vector3.new(0.3, 0.2, 0.3), hocico)
	end
	ojos(B, 0.45, 2.25, -2.56, 0.26)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			B("Pata", Vector3.new(sx * 0.75, 0.3, sz * 1.05), Vector3.new(0.6, 0.6, 0.6), rosa)
			B("Pezuna", Vector3.new(sx * 0.75, 0.05, sz * 1.05), Vector3.new(0.62, 0.1, 0.62), Color3.fromRGB(150, 80, 90))
		end
	end
	B("Cola", Vector3.new(0, 2.0, 1.6), Vector3.new(0.2, 0.2, 0.25), hocico)
	B("Cola", Vector3.new(0.12, 2.15, 1.72), Vector3.new(0.2, 0.2, 0.2), hocico)
	return cuerpo, cabeza
end

function constructores.rana(m, cf)
	local B = kit(m, cf)
	local verde, claro, oscuro = Color3.fromRGB(110, 205, 70), Color3.fromRGB(235, 240, 150), Color3.fromRGB(60, 150, 50)
	local cuerpo = B("Cuerpo", Vector3.new(0, 0.85, 0.1), Vector3.new(2.2, 1.1, 2.2), verde)
	local cabeza = B("Cabeza", Vector3.new(0, 1.45, -0.75), Vector3.new(2, 0.8, 1.2), verde)
	B("Tripa", Vector3.new(0, 0.85, -1.02), Vector3.new(1.5, 0.7, 0.06), claro)
	B("Boca", Vector3.new(0, 1.2, -1.37), Vector3.new(1.3, 0.08, 0.04), oscuro)
	-- Ojos saltones encima de la cabeza: el rasgo que la hace reconocible.
	for _, s in ipairs({ -1, 1 }) do
		B("Saltón", Vector3.new(s * 0.6, 2.05, -0.75), Vector3.new(0.65, 0.55, 0.6), verde)
		B("Ojo", Vector3.new(s * 0.6, 2.08, -1.07), Vector3.new(0.34, 0.36, 0.06), MJ.Paleta.Negro)
		B("Brillo", Vector3.new(s * 0.6 + 0.08, 2.17, -1.11), Vector3.new(0.12, 0.12, 0.03), MJ.Paleta.Blanco)
		B("Muslo", Vector3.new(s * 1.2, 0.55, 0.55), Vector3.new(0.6, 0.9, 1.4), verde)
		B("PataTrasera", Vector3.new(s * 1.3, 0.08, -0.05), Vector3.new(0.9, 0.16, 0.8), oscuro)
		B("PataDelantera", Vector3.new(s * 0.75, 0.35, -0.85), Vector3.new(0.3, 0.7, 0.3), verde)
		B("Mano", Vector3.new(s * 0.75, 0.05, -1.0), Vector3.new(0.5, 0.1, 0.45), oscuro)
		B("Moflete", Vector3.new(s * 0.75, 1.3, -1.37), Vector3.new(0.3, 0.18, 0.03), Color3.fromRGB(255, 150, 160))
	end
	for _, p in ipairs({ { -0.5, 0.4 }, { 0.45, 0.7 }, { 0.1, -0.1 } }) do
		B("Mancha", Vector3.new(p[1], 1.42, p[2]), Vector3.new(0.45, 0.04, 0.45), oscuro)
	end
	return cuerpo, cabeza
end

function constructores.buho(m, cf)
	local B = kit(m, cf)
	local marron, crema, oscuro = Color3.fromRGB(150, 100, 62), Color3.fromRGB(245, 225, 185), Color3.fromRGB(100, 64, 40)
	local naranja, oro = Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 200, 40)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.55, 0), Vector3.new(1.8, 2.1, 1.6), marron)
	B("Pecho", Vector3.new(0, 1.4, -0.82), Vector3.new(1.2, 1.4, 0.06), crema)
	for i = 0, 2 do
		B("Pluma", Vector3.new(-0.3 + (i % 2) * 0.3, 1.0 + i * 0.4, -0.86), Vector3.new(0.25, 0.08, 0.03), oscuro)
		B("Pluma", Vector3.new(0.3 - (i % 2) * 0.3, 1.2 + i * 0.4, -0.86), Vector3.new(0.25, 0.08, 0.03), oscuro)
	end
	local cabeza = B("Cabeza", Vector3.new(0, 3.3, 0), Vector3.new(2, 1.5, 1.6), marron)
	B("Cara", Vector3.new(0, 3.25, -0.82), Vector3.new(1.7, 1.15, 0.06), crema)
	for _, s in ipairs({ -1, 1 }) do
		-- Ojos grandes amarillos con pupila de píxel.
		B("Iris", Vector3.new(s * 0.42, 3.35, -0.86), Vector3.new(0.6, 0.6, 0.04), Color3.fromRGB(255, 210, 60))
		B("Ojo", Vector3.new(s * 0.42, 3.33, -0.89), Vector3.new(0.3, 0.32, 0.04), MJ.Paleta.Negro)
		B("Brillo", Vector3.new(s * 0.42 + 0.07, 3.42, -0.92), Vector3.new(0.1, 0.1, 0.02), MJ.Paleta.Blanco)
		B("Penacho", Vector3.new(s * 0.75, 4.2, 0.1), Vector3.new(0.35, 0.5, 0.35), oscuro)
		B("Ala", Vector3.new(s * 1.0, 1.6, 0.1), Vector3.new(0.25, 1.6, 1.2), oscuro)
		B("Garra", Vector3.new(s * 0.4, 0.2, -0.3), Vector3.new(0.4, 0.4, 0.5), naranja)
	end
	B("Pico", Vector3.new(0, 3.0, -0.95), Vector3.new(0.25, 0.35, 0.22), naranja)
	-- Corona de bloques: la rareza se nota en un detalle, no en un brillo.
	B("Corona", Vector3.new(0, 4.15, 0), Vector3.new(1.1, 0.25, 0.9), oro)
	for _, x in ipairs({ -0.4, 0, 0.4 }) do
		B("Punta", Vector3.new(x, 4.42, 0), Vector3.new(0.22, 0.3, 0.22), oro)
	end
	B("Gema", Vector3.new(0, 4.15, -0.47), Vector3.new(0.22, 0.18, 0.05), Color3.fromRGB(230, 50, 80))
	return cuerpo, cabeza
end

function constructores.pinguino(m, cf)
	local B = kit(m, cf)
	-- Paleta: base azul noche (no negro puro, que se ve gris), secundario blanco, oscuro/acento naranja.
	local azul, blanco = Color3.fromRGB(38, 56, 110), Color3.fromRGB(250, 250, 245)
	local naranja, rojo = Color3.fromRGB(255, 150, 30), Color3.fromRGB(235, 60, 60)
	-- Cuerpo erguido y en escalones: base estrecha + bloque principal (lo redondo, insinuado).
	B("Base", Vector3.new(0, 0.45, 0), Vector3.new(1.5, 0.3, 1.3), azul)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.45, 0), Vector3.new(1.8, 1.7, 1.6), azul)
	-- Tripa blanca en dos bloques finos que se estrechan arriba (óvalo de píxel).
	B("Tripa", Vector3.new(0, 1.25, -0.82), Vector3.new(1.3, 1.3, 0.04), blanco)
	B("Tripa", Vector3.new(0, 2.0, -0.82), Vector3.new(0.9, 0.3, 0.04), blanco)
	B("Tripa", Vector3.new(0, 0.5, -0.67), Vector3.new(1.0, 0.2, 0.04), blanco)
	-- Cabeza un 25 % más grande de lo real, con coronilla en escalón.
	local cabeza = B("Cabeza", Vector3.new(0, 2.95, -0.1), Vector3.new(1.6, 1.3, 1.4), azul)
	B("Coronilla", Vector3.new(0, 3.7, -0.1), Vector3.new(1.2, 0.2, 1.0), azul)
	-- Antifaz blanco (bloque fino) con los ojos de píxel encima.
	B("Cara", Vector3.new(0, 2.85, -0.82), Vector3.new(1.2, 0.8, 0.04), blanco)
	ojos(B, 0.3, 3.0, -0.84, 0.24)
	B("Moflete", Vector3.new(-0.42, 2.66, -0.85), Vector3.new(0.24, 0.14, 0.03), Color3.fromRGB(255, 150, 160))
	B("Moflete", Vector3.new(0.42, 2.66, -0.85), Vector3.new(0.24, 0.14, 0.03), Color3.fromRGB(255, 150, 160))
	-- Pico en escalones.
	B("Pico", Vector3.new(0, 2.72, -0.97), Vector3.new(0.4, 0.24, 0.3), naranja)
	B("Pico", Vector3.new(0, 2.68, -1.17), Vector3.new(0.2, 0.14, 0.14), naranja)
	-- Bufanda: tapa la unión cuerpo-cabeza y es el detalle propio de esta skin.
	B("Bufanda", Vector3.new(0, 2.3, -0.05), Vector3.new(1.9, 0.3, 1.7), rojo)
	B("BufandaCola", Vector3.new(0.55, 1.95, -0.88), Vector3.new(0.35, 0.5, 0.08), rojo)
	B("BufandaRaya", Vector3.new(0.55, 1.8, -0.93), Vector3.new(0.35, 0.08, 0.03), blanco)
	for _, s in ipairs({ -1, 1 }) do
		-- Aletas un poco abiertas, colgando del hombro (girada como la cola del zorro).
		local hombro = cf * CFrame.new(s * 0.95, 2.1, 0.05) * CFrame.Angles(0, 0, math.rad(s * 18))
		MJ.parte({ Name = "Aleta", Size = Vector3.new(0.22, 1.3, 0.9), Color = azul, CFrame = hombro * CFrame.new(0, -0.6, 0), Parent = m })
		B("Pata", Vector3.new(s * 0.4, 0.225, -0.15), Vector3.new(0.3, 0.15, 0.3), naranja)
		B("Pie", Vector3.new(s * 0.42, 0.075, -0.45), Vector3.new(0.55, 0.15, 0.75), naranja)
	end
	B("Cola", Vector3.new(0, 0.45, 0.8), Vector3.new(0.6, 0.2, 0.4), azul)
	return cuerpo, cabeza
end

function constructores.zorro(m, cf)
	local B = kit(m, cf)
	local naranja, blanco, oscuro = Color3.fromRGB(245, 120, 40), Color3.fromRGB(250, 245, 235), Color3.fromRGB(70, 40, 30)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.55, 0.1), Vector3.new(1.5, 1.3, 2.4), naranja)
	B("Pecho", Vector3.new(0, 1.4, -1.12), Vector3.new(1.0, 0.9, 0.1), blanco)
	local cabeza = B("Cabeza", Vector3.new(0, 2.45, -1.35), Vector3.new(1.4, 1.15, 1.1), naranja)
	B("Morro", Vector3.new(0, 2.2, -2.1), Vector3.new(0.7, 0.5, 0.5), blanco)
	B("Nariz", Vector3.new(0, 2.33, -2.38), Vector3.new(0.22, 0.18, 0.06), MJ.Paleta.Negro)
	B("Mejillas", Vector3.new(0, 2.15, -1.6), Vector3.new(1.5, 0.45, 0.6), blanco)
	ojos(B, 0.36, 2.62, -1.92, 0.24)
	for _, s in ipairs({ -1, 1 }) do
		-- Oreja en escalones: el triángulo de píxel.
		B("Oreja", Vector3.new(s * 0.45, 3.2, -1.25), Vector3.new(0.5, 0.35, 0.25), naranja)
		B("Oreja", Vector3.new(s * 0.45, 3.5, -1.25), Vector3.new(0.3, 0.3, 0.25), oscuro)
		B("Oreja", Vector3.new(s * 0.45, 3.72, -1.25), Vector3.new(0.12, 0.15, 0.25), oscuro)
	end
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			B("Pata", Vector3.new(sx * 0.45, 0.45, 0.1 + sz * 0.8), Vector3.new(0.35, 0.9, 0.35), oscuro)
		end
	end
	local cola = cf * CFrame.new(0, 2.0, 1.5) * CFrame.Angles(math.rad(35), 0, 0)
	MJ.parte({ Name = "Cola", Size = Vector3.new(0.85, 0.85, 1.6), Color = naranja, CFrame = cola * CFrame.new(0, 0, 0.6), Parent = m })
	MJ.parte({ Name = "PuntaCola", Size = Vector3.new(0.75, 0.75, 0.6), Color = blanco, CFrame = cola * CFrame.new(0, 0, 1.65), Parent = m })
	return cuerpo, cabeza
end

-- Construye la skin apoyada en "origen". Devuelve modelo, cabeza y una zona invisible para clics o contactos.
function Mascotas.construir(id, origen, giroY)
	local constructor = constructores[id]
	assert(constructor, "No hay skin para " .. tostring(id))
	local m = Instance.new("Model")
	m.Name = id
	local cf = CFrame.new(origen) * CFrame.Angles(0, giroY or 0, 0)
	local cuerpo, cabeza = constructor(m, cf)
	local ext = m:GetExtentsSize()
	local zona = MJ.parte({ Name = "Zona", Size = ext + Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false,
		CFrame = CFrame.new(m:GetBoundingBox().Position), Parent = m })
	MJ.soldar(m, cuerpo)
	m:SetAttribute("Especie", id)
	return m, cabeza, zona
end

-- Huevo voxel para tiendas: capas cuadradas que se ensanchan y estrechan, dos franjas y una gema.
function Mascotas.huevo(colorBase, colorFranja, origen)
	local m = Instance.new("Model")
	m.Name = "Huevo"
	local cf = CFrame.new(origen or Vector3.new()) * CFrame.Angles(0, math.rad(45), 0)
	local B = kit(m, cf)
	local anchos = { 1.6, 2.3, 2.7, 2.9, 2.9, 2.7, 2.4, 2.0, 1.4, 0.8 }
	local raiz
	for i, w in ipairs(anchos) do
		local franja = (i == 4 or i == 7)
		local p = B("Capa", Vector3.new(0, 0.25 + (i - 1) * 0.5, 0), Vector3.new(w, 0.5, w), franja and colorFranja or colorBase)
		if i == 1 then raiz = p end
	end
	B("Gema", Vector3.new(0, 2.75, -1.48), Vector3.new(0.7, 0.7, 0.12), MJ.Paleta.Blanco)
	B("GemaCentro", Vector3.new(0, 2.75, -1.55), Vector3.new(0.4, 0.4, 0.06), colorFranja)
	MJ.soldar(m, raiz)
	return m
end

-- Lista de ids de skins disponibles (para añadir una nueva, crea constructores.<id> y su entrada en ESPECIES).
function Mascotas.disponibles()
	local t = {}
	for id in pairs(constructores) do table.insert(t, id) end
	table.sort(t)
	return t
end

return Mascotas
