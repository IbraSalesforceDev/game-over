--[[
	Mascotas: skins de animales cabezones y coloridos, más el catálogo de especies.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "Mascotas" (junto a "ModeloJugoso").
	Uso:      local Mascotas = require(game.ReplicatedStorage.Mascotas)
	          local modelo, cabeza, zona = Mascotas.construir("zorro", Vector3.new(0, 5, 0))

	Todas miran hacia -Z (el "delante" de Roblox). Cada skin sigue la misma receta:
	cuerpo + cabeza enorme + ojos con brillo + mofletes + 1-2 rasgos exagerados (cresta,
	orejas, cola, cuernos) que hacen reconocible la silueta.
]]

local MJ = require(script.Parent:WaitForChild("ModeloJugoso"))

local Mascotas = {}

Mascotas.RAREZAS = {
	comun = { nombre = "Común", color = MJ.Rareza.Comun, chispas = 0 },
	raro = { nombre = "Raro", color = MJ.Rareza.Raro, chispas = 0 },
	epico = { nombre = "Épico", color = MJ.Rareza.Epico, chispas = 4 },
	legendario = { nombre = "Legendario", color = MJ.Rareza.Legendario, chispas = 10 },
	mitico = { nombre = "Mítico", color = MJ.Rareza.Mitico, chispas = 16 },
}

-- Catálogo compartido por servidor y cliente (precios, recompensas, orden en el índice).
Mascotas.ESPECIES = {
	{ id = "pollito", nombre = "Pollito", rareza = "comun", precio = 0, recompensa = 5 },
	{ id = "cerdito", nombre = "Cerdito", rareza = "raro", precio = 60, recompensa = 15 },
	{ id = "zorro", nombre = "Zorro", rareza = "epico", precio = 300, recompensa = 40 },
	{ id = "dragoncito", nombre = "Dragoncito", rareza = "legendario", precio = 1200, recompensa = 120 },
}

Mascotas.MEJORAS = {
	{ id = "auto", nombre = "Lanzador automático", precio = 150, texto = "Lanza una fruta sola cada 1,5 s." },
	{ id = "dorada", nombre = "Fruta dorada", precio = 800, texto = "Todas las recompensas ×2." },
}

function Mascotas.especie(id)
	for _, e in ipairs(Mascotas.ESPECIES) do
		if e.id == id then return e end
	end
	return nil
end

local P, E, C, W = MJ.parte, MJ.elipsoide, MJ.cilindro, MJ.cuna
local function bola(m, nombre, diam, color, cf, extra)
	local props = { Name = nombre, Shape = Enum.PartType.Ball, Size = Vector3.new(diam, diam, diam), Color = color, CFrame = cf, Parent = m }
	if extra then for k, v in pairs(extra) do props[k] = v end end
	return P(props)
end

local constructores = {}

function constructores.pollito(m, cf)
	local b, a = Color3.fromRGB(255, 220, 70), Color3.fromRGB(255, 130, 40)
	local cuerpo = bola(m, "Cuerpo", 3, b, cf)
	bola(m, "Tripa", 2.2, MJ.aclarar(b, 0.55), cf * CFrame.new(0, -0.2, -0.6))
	local cc = cf * CFrame.new(0, 2.25, -0.3)
	local cabeza = bola(m, "Cabeza", 2.85, b, cc)
	local ojos = { MJ.ojo(m, cc * CFrame.new(-0.58, 0.12, -1.05), 0.84), MJ.ojo(m, cc * CFrame.new(0.58, 0.12, -1.05), 0.84) }
	MJ.mofletes(m, cc, 0.95, 0.6, -1.12)
	P({ Name = "Pico", Size = Vector3.new(0.7, 0.35, 0.6), Color = a, CFrame = cc * CFrame.new(0, -0.32, -1.45), Parent = m })
	for i, t in ipairs({ 0.5, 0.68, 0.5 }) do
		bola(m, "Cresta", t, Color3.fromRGB(255, 70, 80), cc * CFrame.new(0, 1.38, (i - 2) * 0.42))
	end
	for _, s in ipairs({ -1, 1 }) do
		E({ Name = "Ala", Size = Vector3.new(0.9, 1.5, 1.6), Color = MJ.oscurecer(b, 0.06), CFrame = cf * CFrame.new(s * 1.45, 0.1, 0.1) * CFrame.Angles(0, 0, s * 0.35), Parent = m })
		C({ Name = "Pata", Color = a }, 0.64, 0.45, (cf * CFrame.new(s * 0.6, -1.5, -0.25)).Position).Parent = m
	end
	return cuerpo, cabeza, ojos
end

function constructores.cerdito(m, cf)
	local b, o = Color3.fromRGB(255, 170, 192), Color3.fromRGB(245, 125, 159)
	local cuerpo = E({ Name = "Cuerpo", Size = Vector3.new(3.5, 3, 3.8), Color = b, CFrame = cf, Parent = m })
	local cc = cf * CFrame.new(0, 1.55, -1.25)
	local cabeza = bola(m, "Cabeza", 2.9, b, cc)
	P({ Name = "Hocico", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 1.24, 1.24), Color = MJ.aclarar(o, 0.25),
		CFrame = cc * CFrame.new(0, -0.3, -1.38) * CFrame.Angles(0, math.rad(90), 0), Parent = m })
	for _, s in ipairs({ -1, 1 }) do
		bola(m, "Nariz", 0.22, Color3.fromRGB(138, 45, 76), cc * CFrame.new(s * 0.2, -0.3, -1.64))
		W({ Name = "Oreja", Size = Vector3.new(0.3, 0.9, 0.8), Color = o, CFrame = cc * CFrame.new(s * 0.85, 1.2, 0.1) * CFrame.Angles(0, math.rad(90), s * -0.45), Parent = m })
	end
	local ojos = { MJ.ojo(m, cc * CFrame.new(-0.55, 0.28, -1.08), 0.76), MJ.ojo(m, cc * CFrame.new(0.55, 0.28, -1.08), 0.76) }
	MJ.mofletes(m, cc, 1.0, 0.6, -1.08)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			C({ Name = "Pata", Color = o }, 0.84, 0.6, (cf * CFrame.new(sx * 0.85, -1.35, sz * 0.9)).Position).Parent = m
		end
	end
	bola(m, "Cola", 0.55, o, cf * CFrame.new(0, 0.4, 1.95))
	return cuerpo, cabeza, ojos
end

function constructores.zorro(m, cf)
	local b, bl, os = Color3.fromRGB(255, 138, 50), Color3.fromRGB(255, 244, 230), Color3.fromRGB(90, 42, 20)
	local cuerpo = E({ Name = "Cuerpo", Size = Vector3.new(2.8, 2.7, 3.4), Color = b, CFrame = cf, Parent = m })
	E({ Name = "Pecho", Size = Vector3.new(2, 2.1, 1.6), Color = bl, CFrame = cf * CFrame.new(0, 0.05, -0.95), Parent = m })
	local cc = cf * CFrame.new(0, 1.95, -0.85)
	local cabeza = bola(m, "Cabeza", 2.76, b, cc)
	E({ Name = "Hocico", Size = Vector3.new(1.5, 1.1, 1.5), Color = bl, CFrame = cc * CFrame.new(0, -0.45, -0.95), Parent = m })
	bola(m, "Nariz", 0.4, MJ.Paleta.Pupila, cc * CFrame.new(0, -0.25, -1.68))
	for _, s in ipairs({ -1, 1 }) do
		local oreja = cc * CFrame.new(s * 0.78, 1.25, 0.05) * CFrame.Angles(0, math.rad(90), s * -0.28)
		W({ Name = "Oreja", Size = Vector3.new(0.4, 1.4, 1.1), Color = b, CFrame = oreja, Parent = m })
		W({ Name = "PuntaOreja", Size = Vector3.new(0.42, 0.55, 0.45), Color = os, CFrame = oreja * CFrame.new(0, 0.45, 0.32), Parent = m })
	end
	local ojos = { MJ.ojo(m, cc * CFrame.new(-0.55, 0.22, -1.05), 0.76), MJ.ojo(m, cc * CFrame.new(0.55, 0.22, -1.05), 0.76) }
	MJ.mofletes(m, cc, 0.95, 0.52, -1.1)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			C({ Name = "Pata", Color = os }, 0.68, 0.55, (cf * CFrame.new(sx * 0.7, -1.3, sz * 0.85)).Position).Parent = m
		end
	end
	-- La cola enorme y esponjosa es el rasgo que lo hace reconocible.
	local cola = cf * CFrame.new(0, 0.9, 1.9) * CFrame.Angles(math.rad(-40), 0, 0)
	E({ Name = "Cola", Size = Vector3.new(1.5, 1.5, 3), Color = b, CFrame = cola * CFrame.new(0, 0, 0.6), Parent = m })
	bola(m, "PuntaCola", 1.15, bl, cola * CFrame.new(0, 0, 2.05))
	return cuerpo, cabeza, ojos
end

function constructores.dragoncito(m, cf)
	local b, v, oro, ala = Color3.fromRGB(185, 140, 255), Color3.fromRGB(255, 231, 163), MJ.Paleta.Oro, Color3.fromRGB(255, 122, 217)
	local cuerpo = E({ Name = "Cuerpo", Size = Vector3.new(3, 3, 3.4), Color = b, CFrame = cf, Parent = m })
	E({ Name = "Tripa", Size = Vector3.new(2.1, 2.3, 1.8), Color = v, CFrame = cf * CFrame.new(0, -0.1, -0.75), Parent = m })
	local cc = cf * CFrame.new(0, 2.15, -0.7)
	local cabeza = bola(m, "Cabeza", 2.9, b, cc)
	E({ Name = "Hocico", Size = Vector3.new(1.7, 1.2, 1.5), Color = MJ.aclarar(b, 0.3), CFrame = cc * CFrame.new(0, -0.4, -1.0), Parent = m })
	for _, s in ipairs({ -1, 1 }) do
		bola(m, "Nariz", 0.2, Color3.fromRGB(74, 42, 122), cc * CFrame.new(s * 0.25, -0.25, -1.68))
		W({ Name = "Cuerno", Size = Vector3.new(0.35, 1, 0.6), Color = oro, Material = Enum.Material.Neon,
			CFrame = cc * CFrame.new(s * 0.6, 1.4, 0.3) * CFrame.Angles(0, math.rad(180), s * -0.3), Parent = m })
		E({ Name = "Ala", Size = Vector3.new(2.6, 1.9, 0.3), Color = ala, Transparency = 0.1,
			CFrame = cf * CFrame.new(s * 2.2, 1.3, 0.6) * CFrame.Angles(0, s * -0.4, s * 0.45), Parent = m })
		C({ Name = "Pata", Color = MJ.oscurecer(b, 0.15) }, 0.76, 0.5, (cf * CFrame.new(s * 0.7, -1.45, -0.3)).Position).Parent = m
	end
	local ojos = { MJ.ojo(m, cc * CFrame.new(-0.56, 0.18, -1.08), 0.84), MJ.ojo(m, cc * CFrame.new(0.56, 0.18, -1.08), 0.84) }
	MJ.mofletes(m, cc, 1.0, 0.6, -1.1)
	for i = 0, 2 do
		W({ Name = "Pua", Size = Vector3.new(0.3, 0.7, 0.8), Color = oro,
			CFrame = cf * CFrame.new(0, 1.7 - i * 0.55, 1.2 + i * 0.35) * CFrame.Angles(math.rad(-25 - i * 15), 0, 0), Parent = m })
	end
	W({ Name = "Cola", Size = Vector3.new(0.9, 1, 2.6), Color = b, CFrame = cf * CFrame.new(0, -0.8, 2.4) * CFrame.Angles(0, math.rad(180), 0), Parent = m })
	return cuerpo, cabeza, ojos
end

-- Construye la skin en "origen" (centro del cuerpo). Devuelve modelo, cabeza y zona para detectar comida.
function Mascotas.construir(id, origen, giroY)
	local constructor = constructores[id]
	assert(constructor, "No hay skin para " .. tostring(id))
	local m = Instance.new("Model")
	m.Name = id
	local cf = CFrame.new(origen) * CFrame.Angles(0, giroY or 0, 0)
	local cuerpo, cabeza, ojos = constructor(m, cf)
	-- Zona invisible y generosa: acertar debe ser fácil.
	local zona = P({ Name = "ZonaComer", Size = Vector3.new(6, 7, 6), Transparency = 1, CFrame = cf * CFrame.new(0, 1, 0), Parent = m })
	MJ.soldar(m, cuerpo)
	m:SetAttribute("Especie", id)
	return m, cabeza, zona, ojos
end

-- Parpadeo: cada pocos segundos el ojo se "cierra" (el blanco toma el color de la piel). Corre en su propio hilo.
function Mascotas.parpadear(ojos, colorPiel)
	task.spawn(function()
		while ojos[1] and ojos[1].Parent do
			task.wait(2 + math.random() * 3.5)
			for _, o in ipairs(ojos) do
				o.Blanco.Color = colorPiel
				o.Pupila.Transparency = 1
				o.Brillo.Transparency = 1
			end
			task.wait(0.12)
			for _, o in ipairs(ojos) do
				if o.Parent then
					o.Blanco.Color = MJ.Paleta.Blanco
					o.Pupila.Transparency = 0
					o.Brillo.Transparency = 0
				end
			end
		end
	end)
end

return Mascotas
