--[[
	Mascotas: skins de animales en estilo voxel (todo bloques) y catálogo de rarezas.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "Mascotas" (junto a "ModeloJugoso").
	Uso:      local Mascotas = require(game.ReplicatedStorage.Mascotas)
	          local modelo, cabeza = Mascotas.construir("jirafa", Vector3.new(0, 0, 0))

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
	comun = { orden = 1, nombre = "Común", color = Color3.fromRGB(190, 194, 204) },
	no_comun = { orden = 2, nombre = "No común", color = Color3.fromRGB(80, 200, 70) },
	raro = { orden = 3, nombre = "Raro", color = Color3.fromRGB(50, 130, 240) },
	epico = { orden = 4, nombre = "Épico", color = Color3.fromRGB(160, 70, 240) },
	legendario = { orden = 5, nombre = "Legendario", color = Color3.fromRGB(255, 160, 30) },
	mitico = { orden = 6, nombre = "Mítico", color = Color3.fromRGB(240, 60, 90) },
}

Mascotas.ESPECIES = {
	{ id = "pollito", nombre = "Pollito", rareza = "comun", ingreso = 5 },
	{ id = "cerdito", nombre = "Cerdito", rareza = "no_comun", ingreso = 12 },
	{ id = "tortuga", nombre = "Tortuga", rareza = "raro", ingreso = 30 },
	{ id = "jirafa", nombre = "Jirafa", rareza = "epico", ingreso = 75 },
	{ id = "zorro", nombre = "Zorro", rareza = "legendario", ingreso = 200 },
}

function Mascotas.especie(id)
	for _, e in ipairs(Mascotas.ESPECIES) do
		if e.id == id then return e end
	end
	return nil
end

-- Devuelve una función B(nombre, pos, tam, color) que coloca bloques relativos a cf dentro de m.
local function kit(m, cf)
	return function(nombre, pos, tam, color)
		return MJ.bloque(m, cf, pos, tam, color, nombre)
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

function constructores.tortuga(m, cf)
	local B = kit(m, cf)
	local piel, caparazon, claro = Color3.fromRGB(120, 210, 110), Color3.fromRGB(40, 150, 70), Color3.fromRGB(90, 200, 100)
	local cuerpo = B("Caparazon", Vector3.new(0, 0.95, 0), Vector3.new(2.8, 0.8, 3), caparazon)
	B("Caparazon", Vector3.new(0, 1.6, 0), Vector3.new(2.2, 0.55, 2.4), caparazon)
	B("Caparazon", Vector3.new(0, 2.05, 0), Vector3.new(1.4, 0.35, 1.6), caparazon)
	B("Borde", Vector3.new(0, 0.6, 0), Vector3.new(2.9, 0.15, 3.1), Color3.fromRGB(230, 220, 150))
	-- Placas del caparazón: bloques finos más claros.
	for _, p in ipairs({ { -0.45, -0.5 }, { 0.45, -0.5 }, { -0.45, 0.5 }, { 0.45, 0.5 } }) do
		B("Placa", Vector3.new(p[1], 1.9, p[2]), Vector3.new(0.6, 0.05, 0.7), claro)
	end
	B("Placa", Vector3.new(0, 2.24, 0), Vector3.new(0.7, 0.05, 0.8), claro)
	local cabeza = B("Cabeza", Vector3.new(0, 1.15, -2.0), Vector3.new(0.95, 0.85, 1.05), piel)
	ojos(B, 0.28, 1.3, -2.53, 0.22)
	B("Boca", Vector3.new(0, 0.92, -2.54), Vector3.new(0.4, 0.06, 0.04), Color3.fromRGB(60, 120, 60))
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			B("Pata", Vector3.new(sx * 1.25, 0.3, sz * 1.1), Vector3.new(0.75, 0.6, 0.75), piel)
		end
	end
	B("Cola", Vector3.new(0, 0.8, 1.7), Vector3.new(0.35, 0.3, 0.5), piel)
	return cuerpo, cabeza
end

function constructores.jirafa(m, cf)
	local B = kit(m, cf)
	local piel, mancha, pezuna = Color3.fromRGB(245, 190, 80), Color3.fromRGB(170, 100, 40), Color3.fromRGB(80, 55, 40)
	local cuerpo = B("Cuerpo", Vector3.new(0, 3.1, 0.2), Vector3.new(1.6, 1.5, 2.6), piel)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			B("Pata", Vector3.new(sx * 0.5, 1.2, 0.2 + sz * 0.9), Vector3.new(0.4, 2.4, 0.4), piel)
			B("Pezuna", Vector3.new(sx * 0.5, 0.12, 0.2 + sz * 0.9), Vector3.new(0.44, 0.24, 0.44), pezuna)
		end
	end
	local cuello = cf * CFrame.new(0, 4.9, -0.85) * CFrame.Angles(math.rad(-12), 0, 0)
	MJ.parte({ Name = "Cuello", Size = Vector3.new(0.7, 3.2, 0.7), Color = piel, CFrame = cuello, Parent = m })
	local cabeza = B("Cabeza", Vector3.new(0, 6.6, -1.55), Vector3.new(0.8, 0.8, 1.3), piel)
	B("Morro", Vector3.new(0, 6.45, -2.25), Vector3.new(0.7, 0.55, 0.3), Color3.fromRGB(230, 170, 90))
	for _, s in ipairs({ -1, 1 }) do
		-- Ojos a los lados de la cabeza, como en la jirafa real.
		B("Ojo", Vector3.new(s * 0.42, 6.75, -1.8), Vector3.new(0.06, 0.24, 0.22), MJ.Paleta.Negro)
		B("Brillo", Vector3.new(s * 0.45, 6.82, -1.86), Vector3.new(0.03, 0.08, 0.08), MJ.Paleta.Blanco)
	end
	for _, s in ipairs({ -1, 1 }) do
		B("Cuerno", Vector3.new(s * 0.22, 7.2, -1.35), Vector3.new(0.16, 0.4, 0.16), piel)
		B("PuntaCuerno", Vector3.new(s * 0.22, 7.45, -1.35), Vector3.new(0.22, 0.14, 0.22), pezuna)
		B("Oreja", Vector3.new(s * 0.55, 6.95, -1.2), Vector3.new(0.35, 0.18, 0.2), piel)
	end
	-- Manchas: bloques finos que sobresalen 0,03 de cada lado del cuerpo y del cuello.
	for _, s in ipairs({ -1, 1 }) do
		for _, p in ipairs({ { 3.4, -0.6, 0.5 }, { 2.8, 0.3, 0.6 }, { 3.5, 0.9, 0.45 }, { 2.75, -0.3, 0.4 } }) do
			B("Mancha", Vector3.new(s * 0.81, p[1], 0.2 + p[2]), Vector3.new(0.04, p[3], p[3]), mancha)
		end
	end
	for _, y in ipairs({ 4.2, 5.0, 5.8 }) do
		MJ.parte({ Name = "Mancha", Size = Vector3.new(0.74, 0.35, 0.3), Color = mancha,
			CFrame = cuello * CFrame.new(0, y - 4.9, 0.25), Parent = m })
	end
	B("Crin", Vector3.new(0, 5.2, -0.5), Vector3.new(0.2, 2.2, 0.2), mancha)
	B("Cola", Vector3.new(0, 3.1, 1.6), Vector3.new(0.12, 1, 0.12), piel)
	B("Borla", Vector3.new(0, 2.5, 1.6), Vector3.new(0.25, 0.35, 0.25), pezuna)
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
