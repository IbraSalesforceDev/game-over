--[[
	Escenario: el mundo de bloques estilo simulador.
	Terrazas con studs y tierra pixelada, biomas al fondo, árboles de cubos, caminos,
	vallas, santuario de cristal, máquina de hielo con cartel de evento, puesto de vender,
	pedestales con anillo de rareza y cesto de fruta.

	Dónde va: ModuleScript en ReplicatedStorage, con el nombre "Escenario" (junto a "ModeloJugoso").
	Todo se construye con Parts ancladas; las texturas de studs/tierra se aplican si están configuradas.
]]

local MJ = require(script.Parent:WaitForChild("ModeloJugoso"))

local Escenario = {}

Escenario.BIOMAS = {
	pasto = { arriba = Color3.fromRGB(99, 217, 58), tierra = Color3.fromRGB(142, 86, 49) },
	desierto = { arriba = Color3.fromRGB(246, 220, 146), tierra = Color3.fromRGB(220, 171, 96) },
	mesa = { arriba = Color3.fromRGB(127, 207, 69), tierra = Color3.fromRGB(216, 112, 60) },
	nieve = { arriba = Color3.fromRGB(255, 255, 255), tierra = Color3.fromRGB(138, 106, 84) },
}

local P = MJ.parte
local azar = Random.new(20261129)
local function ruido(a, b)
	local v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - math.floor(v)
end

local function modelo(nombre, padre)
	local m = Instance.new("Model")
	m.Name = nombre
	m.Parent = padre
	return m
end

------------------------------------------------------------------------------- suelo y caminos

-- Suelo grande de césped con studs a cuadros (la textura ya trae el tablero 2×2).
function Escenario.suelo(padre, tam)
	tam = tam or 1000
	local s = P({ Name = "Suelo", Size = Vector3.new(tam, 2, tam), Color = MJ.Paleta.Cesped,
		CFrame = CFrame.new(0, -1, 0), Parent = padre })
	MJ.studs(s)
	return s
end

-- Camino naranja a cuadros entre dos esquinas (x0,z0)-(x1,z1).
function Escenario.camino(padre, x0, z0, x1, z1)
	local c = P({ Name = "Camino", Size = Vector3.new(math.abs(x1 - x0), 0.2, math.abs(z1 - z0)), Color = MJ.Paleta.Camino,
		CanCollide = false, CFrame = CFrame.new((x0 + x1) / 2, 0.1, (z0 + z1) / 2), Parent = padre })
	MJ.studs(c)
	return c
end

function Escenario.valla(padre, desde, hasta, color)
	color = color or MJ.Paleta.MaderaOscura
	local m = modelo("Valla", padre)
	local dir = hasta - desde
	local n = math.max(1, math.floor(dir.Magnitude / 2.5))
	for i = 0, n do
		local p = desde + dir * (i / n)
		P({ Name = "Poste", Size = Vector3.new(0.5, 1.8, 0.5), Color = color, CFrame = CFrame.new(p + Vector3.new(0, 0.9, 0)), Parent = m })
	end
	local mitad = desde + dir / 2
	local orient = CFrame.lookAt(mitad, hasta)
	for _, y in ipairs({ 0.7, 1.35 }) do
		P({ Name = "Travesano", Size = Vector3.new(0.3, 0.35, dir.Magnitude), Color = MJ.aclarar(color, 0.2),
			CFrame = orient + Vector3.new(0, y, 0), Parent = m })
	end
	return m
end

------------------------------------------------------------------------------- vegetación

function Escenario.arbol(padre, pos, escala)
	local t = escala or 1
	local m = modelo("Arbol", padre)
	P({ Name = "Tronco", Size = Vector3.new(1.6, 5, 1.6) * t, Color = MJ.Paleta.MaderaOscura, CFrame = CFrame.new(pos + Vector3.new(0, 2.5 * t, 0)), Parent = m })
	local hojas = {
		{ Vector3.new(0, 6, 0), Vector3.new(6.5, 3.2, 6.5), Color3.fromRGB(82, 201, 47) },
		{ Vector3.new(0.6, 8.2, 0.4), Vector3.new(4.2, 2.2, 4.2), Color3.fromRGB(100, 217, 59) },
		{ Vector3.new(-2.2, 5, -2), Vector3.new(2.4, 2, 2.4), Color3.fromRGB(70, 184, 40) },
	}
	for _, h in ipairs(hojas) do
		local p = P({ Name = "Hojas", Size = h[2] * t, Color = h[3], CFrame = CFrame.new(pos + h[1] * t), Parent = m })
		MJ.studs(p, { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }, 4)
	end
	return m
end

function Escenario.cactus(padre, pos)
	local m = modelo("Cactus", padre)
	local verde = Color3.fromRGB(76, 175, 58)
	local piezas = {
		{ Vector3.new(0, 3, 0), Vector3.new(1.6, 6, 1.6) },
		{ Vector3.new(1.4, 3.2, 0), Vector3.new(1.4, 1, 1) }, { Vector3.new(2, 4.4, 0), Vector3.new(1, 2.6, 1) },
		{ Vector3.new(-1.3, 2.4, 0), Vector3.new(1.2, 1, 1) }, { Vector3.new(-1.8, 3.3, 0), Vector3.new(1, 2, 1) },
	}
	for _, x in ipairs(piezas) do
		local p = P({ Name = "Cactus", Size = x[2], Color = verde, CFrame = CFrame.new(pos + x[1]), Parent = m })
		MJ.studs(p)
	end
	return m
end

function Escenario.acacia(padre, pos)
	local m = modelo("Acacia", padre)
	P({ Name = "Tronco", Size = Vector3.new(1, 7, 1), Color = Color3.fromRGB(154, 106, 60), CFrame = CFrame.new(pos + Vector3.new(0, 3.5, 0)), Parent = m })
	local a = P({ Name = "Copa", Size = Vector3.new(8, 1.3, 7), Color = Color3.fromRGB(109, 193, 58), CFrame = CFrame.new(pos + Vector3.new(1.5, 7.4, 0)), Parent = m })
	local b = P({ Name = "Copa", Size = Vector3.new(5, 1, 4.5), Color = Color3.fromRGB(127, 212, 71), CFrame = CFrame.new(pos + Vector3.new(2, 8.4, -0.5)), Parent = m })
	MJ.studs(a) MJ.studs(b)
	return m
end

function Escenario.pino(padre, pos)
	local m = modelo("Pino", padre)
	P({ Name = "Tronco", Size = Vector3.new(1.2, 3, 1.2), Color = Color3.fromRGB(107, 74, 48), CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0)), Parent = m })
	for _, n in ipairs({ { 6, 3.5 }, { 4.6, 5.5 }, { 3.2, 7.5 }, { 1.8, 9.2 } }) do
		P({ Name = "Ramas", Size = Vector3.new(n[1], 2, n[1]), Color = Color3.fromRGB(47, 143, 74), CFrame = CFrame.new(pos + Vector3.new(0, n[2], 0)), Parent = m })
		local nieve = P({ Name = "Nieve", Size = Vector3.new(n[1] * 0.86, 0.4, n[1] * 0.86), Color = MJ.Paleta.Blanco, CFrame = CFrame.new(pos + Vector3.new(0, n[2] + 1.15, 0)), Parent = m })
		MJ.studs(nieve)
	end
	return m
end

------------------------------------------------------------------------------- terrazas

-- Columnas escalonadas alrededor de una zona de juego plana. El borde de césped sobresale un poco
-- por arriba (la "pestaña"), que es lo que da el look de bloque de juguete.
-- opciones: zona = {xMin, xMax, zMax} (zona plana), alejarZ = hacia dónde suben (+1 = hacia +Z),
--           radio = hasta dónde construir, paso = ancho de columna.
function Escenario.terrazas(padre, opciones)
	opciones = opciones or {}
	local paso = opciones.paso or 8
	local xMin, xMax, zIni = opciones.xMin or -30, opciones.xMax or 66, opciones.zIni or 18
	local radio = opciones.radio or 200
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Terrazas"
	carpeta.Parent = padre
	local cuenta = 0

	local function nivel(x, z)
		local dx = math.max(xMin - x, x - xMax, 0)
		local dz = math.max(z - zIni, 0)
		if (dx == 0 and dz == 0) or z < -70 then return 0, 0 end
		local d = math.sqrt(dx * dx + dz * dz)
		return math.min(13, math.floor(d / 8.5) + 1 + (ruido(x, z) > 0.78 and 1 or 0)), d
	end
	local function bioma(x, z, d)
		local dd = d + ruido(x * 0.3, z * 0.3) * 10
		if dd < 36 then return "pasto" end
		local xx = x + (ruido(z, x) - 0.5) * 30
		if xx < -20 then return "desierto" end
		if xx > 55 then return "nieve" end
		return "mesa"
	end

	for x = -170, 200, paso do
		for z = -70, 200, paso do
			local h, d = nivel(x, z)
			if h > 0 and math.sqrt((x - 10) ^ 2 + (z - 30) ^ 2) < radio then
				local b = Escenario.BIOMAS[bioma(x, z, d)]
				local alto = h * 4
				local tono = 0.94 + ruido(x, z) * 0.06
				local tierra = Color3.new(b.tierra.R * tono, b.tierra.G * tono, b.tierra.B * tono)
				local col = P({ Name = "Columna", Size = Vector3.new(paso, alto - 1, paso), Color = tierra,
					CFrame = CFrame.new(x, (alto - 1) / 2, z), Parent = carpeta })
				MJ.lateralesTierra(col)
				local tapa = P({ Name = "Tapa", Size = Vector3.new(paso + 0.3, 1.4, paso + 0.3), Color = b.arriba,
					CFrame = CFrame.new(x, alto - 0.5, z), Parent = carpeta })
				MJ.studs(tapa)

				local r = ruido(x * 1.7, z * 2.3)
				if r < 0.22 then
					local pos = Vector3.new(x + (ruido(x, 9) - 0.5) * 3, alto + 0.2, z + (ruido(9, z) - 0.5) * 3)
					local nombre = bioma(x, z, d)
					if nombre == "pasto" then Escenario.arbol(carpeta, pos, 0.9 + ruido(z, x) * 0.5)
					elseif nombre == "desierto" then Escenario.cactus(carpeta, pos)
					elseif nombre == "mesa" then Escenario.acacia(carpeta, pos)
					else Escenario.pino(carpeta, pos) end
				end

				cuenta = cuenta + 1
				if cuenta % 120 == 0 then task.wait() end -- no bloquear el arranque del servidor
			end
		end
	end
	return carpeta
end

------------------------------------------------------------------------------- santuario de cristal

-- Montón de bloques de piedra, hielo y oro, cristales hacia fuera, corona de cuchillas doradas,
-- anillos de neón que giran y un vórtice morado encima. Es el "imán visual" del mapa.
function Escenario.santuario(padre, centro)
	local m = modelo("SantuarioCristal", padre)
	local piedras = { Color3.fromRGB(143, 151, 165), Color3.fromRGB(169, 177, 189), Color3.fromRGB(116, 124, 138) }

	for capa = 0, 7 do
		local n = math.floor(22 - capa * 2.4)
		local radio = 11 - capa * 1.25
		for k = 1, n do
			local a = azar:NextNumber() * math.pi * 2
			local r = math.sqrt(azar:NextNumber()) * radio
			local t = 2.2 + azar:NextNumber() * 2.4
			local tipo = azar:NextNumber()
			local color, material = piedras[k % 3 + 1], Enum.Material.SmoothPlastic
			if tipo > 0.85 then color = MJ.Paleta.Oro
			elseif tipo > 0.55 then color, material = Color3.fromRGB(159, 220, 255), Enum.Material.Ice end
			local p = P({ Name = "Bloque", Size = Vector3.new(t, t, t), Color = color, Material = material,
				CFrame = CFrame.new(centro + Vector3.new(math.cos(a) * r, capa * 2 + t / 2, math.sin(a) * r))
					* CFrame.Angles(azar:NextNumber() * 0.5, azar:NextNumber() * 3, azar:NextNumber() * 0.5), Parent = m })
			MJ.studs(p, nil, 4)
		end
	end

	-- Cristales: vidrio azul con núcleo de neón, apuntando hacia fuera.
	for k = 1, 40 do
		local a = azar:NextNumber() * math.pi * 2
		local alto = azar:NextNumber() * 14
		local r = math.max(1, 10 - alto * 0.6) * (0.6 + azar:NextNumber() * 0.5)
		local pos = centro + Vector3.new(math.cos(a) * r, alto + 1.5, math.sin(a) * r)
		local dir = Vector3.new(math.cos(a) * r, alto * 0.6 + 6, math.sin(a) * r).Unit
		local largo = 3 + azar:NextNumber() * 5
		local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, math.rad(45), 0)
		P({ Name = "Cristal", Size = Vector3.new(1.3, largo, 1.3), Color = Color3.fromRGB(127, 208, 255), Material = Enum.Material.Glass,
			Transparency = 0.25, CastShadow = false, CanCollide = false, CFrame = cf + dir * (largo / 2), Parent = m })
		P({ Name = "Nucleo", Size = Vector3.new(0.45, largo * 0.85, 0.45), Color = Color3.fromRGB(205, 242, 255), Material = Enum.Material.Neon,
			CastShadow = false, CanCollide = false, CFrame = cf + dir * (largo / 2), Parent = m })
	end

	-- Corona de cuchillas doradas.
	for k = 0, 15 do
		local a = k / 16 * math.pi * 2
		local inclina = 0.5 + azar:NextNumber() * 0.5
		local largo = 9 + azar:NextNumber() * 8
		local dir = Vector3.new(math.cos(a) * math.sin(inclina), math.cos(inclina), math.sin(a) * math.sin(inclina))
		local base = centro + Vector3.new(math.cos(a) * 5, 13, math.sin(a) * 5)
		local cf = CFrame.lookAt(base, base + dir) * CFrame.Angles(-math.pi / 2, 0, 0)
		P({ Name = "Cuchilla", Size = Vector3.new(2.2, largo, 0.5), Color = (k % 3 == 0) and Color3.fromRGB(159, 220, 255) or Color3.fromRGB(255, 211, 77),
			Material = (k % 2 == 0) and Enum.Material.Neon or Enum.Material.SmoothPlastic, CastShadow = false, CanCollide = false,
			CFrame = cf + dir * (largo / 2), Parent = m })
	end

	-- Anillos verdes de neón que giran (los gira el cliente).
	for i, datos in ipairs({ { 8.5, 3.5, 0.15 }, { 11.5, 7, -0.22 }, { 9.5, 11, 0.3 }, { 13.5, 2, -0.08 } }) do
		local anillo = MJ.anilloNeon(m, centro + Vector3.new(0, datos[2], 0), datos[1], 0.6,
			(i % 2 == 0) and Color3.fromRGB(198, 255, 74) or Color3.fromRGB(141, 255, 60), 32)
		anillo:PivotTo(anillo:GetPivot() * CFrame.Angles(datos[3], 0, datos[3] * 0.6))
		MJ.marcarGiro(anillo, (i % 2 == 0 and -1 or 1) * (0.06 + i * 0.02))
	end

	-- Vórtice: esfera de ForceField (brillo animado) + núcleo de neón + partículas que giran.
	local cv = centro + Vector3.new(-2, 24, 4)
	P({ Name = "Vortice", Shape = Enum.PartType.Ball, Size = Vector3.new(26, 26, 26), Color = Color3.fromRGB(160, 110, 255),
		Material = Enum.Material.ForceField, CanCollide = false, CastShadow = false, CFrame = CFrame.new(cv), Parent = m })
	local nucleo = P({ Name = "NucleoVortice", Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), Color = Color3.fromRGB(240, 225, 255),
		Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, CastShadow = false, CFrame = CFrame.new(cv), Parent = m })
	local remolino = Instance.new("ParticleEmitter")
	remolino.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	remolino.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(160, 110, 255))
	remolino.LightEmission = 1
	remolino.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 7), NumberSequenceKeypoint.new(1, 0) })
	remolino.Lifetime = NumberRange.new(1.2, 2)
	remolino.Rate = 40
	remolino.Speed = NumberRange.new(4, 9)
	remolino.SpreadAngle = Vector2.new(180, 180)
	remolino.RotSpeed = NumberRange.new(-240, 240)
	remolino.Parent = nucleo
	local luz1 = Instance.new("PointLight") luz1.Color = Color3.fromRGB(127, 216, 255) luz1.Range = 40 luz1.Brightness = 2 luz1.Parent = nucleo
	-- Chispas por todo el volumen del montón (el emisor va en la Part para usar su forma de caja).
	local emisor = P({ Name = "Emisor", Size = Vector3.new(20, 14, 20), Transparency = 1, CanCollide = false, CanQuery = false,
		CFrame = CFrame.new(centro + Vector3.new(0, 7, 0)), Parent = m })
	local chispasMonton = MJ.aura(emisor, Color3.fromRGB(200, 240, 255), 25)
	chispasMonton.Shape = Enum.ParticleEmitterShape.Box
	chispasMonton.Parent = emisor

	local letrero = P({ Name = "Letrero", Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false,
		CFrame = CFrame.new(centro + Vector3.new(0, 1, -14)), Parent = m })
	MJ.cartel(letrero, { { "Santuario", Color3.fromRGB(159, 232, 255) }, { "de cristal", MJ.Paleta.Blanco } }, 9, 3)
	return m
end

------------------------------------------------------------------------------- máquina de hielo y cartel del evento

-- Devuelve el modelo y una función para actualizar el cartel: actualizar("EVENTO", "PRÓXIMA NEVADA EN 0:20").
function Escenario.maquinaHielo(padre, pos)
	local m = modelo("MaquinaHielo", padre)
	local blanco, azul = Color3.fromRGB(234, 246, 255), Color3.fromRGB(63, 169, 255)
	MJ.cilindro({ Name = "Base", Color = blanco, Parent = m }, 7.2, 1.4, pos + Vector3.new(0, 0.7, 0)).Parent = m
	MJ.cilindro({ Name = "Aro", Color = azul, Parent = m }, 7.4, 0.35, pos + Vector3.new(0, 1.55, 0)).Parent = m
	local nucleo = MJ.cilindro({ Name = "Nucleo", Color = Color3.fromRGB(159, 230, 255), Material = Enum.Material.Neon }, 2.6, 4.4, pos + Vector3.new(0, 4, 0))
	nucleo.Parent = m
	local vidrio = MJ.cilindro({ Name = "Vidrio", Color = Color3.fromRGB(191, 234, 255), Material = Enum.Material.Glass, Transparency = 0.5, CastShadow = false }, 6, 4.6, pos + Vector3.new(0, 4, 0))
	vidrio.Parent = m
	MJ.cilindro({ Name = "Tapa", Color = blanco }, 6.8, 0.9, pos + Vector3.new(0, 6.6, 0)).Parent = m
	MJ.cilindro({ Name = "AroTapa", Color = azul }, 7, 0.3, pos + Vector3.new(0, 7.1, 0)).Parent = m
	MJ.elipsoide({ Name = "Cupula", Size = Vector3.new(6, 2.8, 6), Color = blanco, CFrame = CFrame.new(pos + Vector3.new(0, 7.2, 0)), Parent = m })
	local luz = Instance.new("PointLight") luz.Color = Color3.fromRGB(127, 216, 255) luz.Range = 16 luz.Brightness = 1.5 luz.Parent = nucleo

	-- Copo en el frontal (mirando a -Z).
	local placa = P({ Name = "Placa", Size = Vector3.new(2.4, 2.4, 0.2), Color = azul, CFrame = CFrame.new(pos + Vector3.new(0, 1, -3.75)), Parent = m })
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.Parent = placa
	local copo = Instance.new("TextLabel")
	copo.BackgroundTransparency = 1 copo.Size = UDim2.fromScale(1, 1) copo.Text = "❄" copo.TextScaled = true copo.TextColor3 = MJ.Paleta.Blanco
	copo.Parent = sg

	-- Consola con pantalla y botones.
	P({ Name = "Consola", Size = Vector3.new(3.4, 2.2, 2.4), Color = Color3.fromRGB(107, 119, 144), CFrame = CFrame.new(pos + Vector3.new(5.2, 1.1, -0.5)), Parent = m })
	P({ Name = "Pantalla", Size = Vector3.new(2.6, 1.2, 0.1), Color = Color3.fromRGB(95, 240, 200), Material = Enum.Material.Neon, CFrame = CFrame.new(pos + Vector3.new(5.2, 1.6, -1.72)), Parent = m })
	P({ Name = "BotonRojo", Size = Vector3.new(0.5, 0.3, 0.5), Color = Color3.fromRGB(255, 79, 94), CFrame = CFrame.new(pos + Vector3.new(4.3, 2.35, -0.6)), Parent = m })
	P({ Name = "BotonAmarillo", Size = Vector3.new(0.5, 0.3, 0.5), Color = MJ.Paleta.Oro, CFrame = CFrame.new(pos + Vector3.new(5.3, 2.35, -0.6)), Parent = m })

	-- Poste con cartel flotante.
	local poste = P({ Name = "Poste", Size = Vector3.new(0.5, 5, 0.5), Color = MJ.Paleta.MaderaOscura, CFrame = CFrame.new(pos + Vector3.new(9, 2.5, 0)), Parent = m })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(11, 3.2)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.MaxDistance = 250
	bb.Adornee = poste
	local tituloMarco = Instance.new("Frame") tituloMarco.BackgroundTransparency = 1 tituloMarco.Size = UDim2.fromScale(1, 0.58) tituloMarco.Parent = bb
	local titulo = MJ.textoGordo(tituloMarco, "EVENTO", Enum.Font.LuckiestGuy, Color3.fromRGB(111, 216, 255), 4)
	local grad = Instance.new("UIGradient") grad.Rotation = 90
	grad.Color = ColorSequence.new(Color3.fromRGB(200, 244, 255), Color3.fromRGB(47, 180, 255)) grad.Parent = titulo
	local lineaMarco = Instance.new("Frame")
	lineaMarco.BackgroundColor3 = MJ.Paleta.Contorno lineaMarco.BackgroundTransparency = 0.25
	lineaMarco.Position = UDim2.fromScale(0.05, 0.62) lineaMarco.Size = UDim2.fromScale(0.9, 0.36) lineaMarco.Parent = bb
	local esq = Instance.new("UICorner") esq.CornerRadius = UDim.new(0.3, 0) esq.Parent = lineaMarco
	local linea = MJ.textoGordo(lineaMarco, "", Enum.Font.FredokaOne, MJ.Paleta.Blanco, 0)
	bb.Parent = poste

	local function actualizar(t, l, activo)
		titulo.Text = t
		linea.Text = l
		grad.Color = activo and ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 220, 255))
			or ColorSequence.new(Color3.fromRGB(200, 244, 255), Color3.fromRGB(47, 180, 255))
	end
	return m, actualizar
end

------------------------------------------------------------------------------- puesto de vender

function Escenario.puestoVender(padre, pos)
	local m = modelo("PuestoVender", padre)
	local mostrador = P({ Name = "Mostrador", Size = Vector3.new(8, 2.4, 2.6), Color = MJ.Paleta.Madera, CFrame = CFrame.new(pos + Vector3.new(0, 1.2, -1.4)), Parent = m })
	MJ.studs(mostrador, { Enum.NormalId.Front, Enum.NormalId.Top }, 4)
	P({ Name = "Encimera", Size = Vector3.new(8.4, 0.3, 3), Color = Color3.fromRGB(227, 168, 101), CFrame = CFrame.new(pos + Vector3.new(0, 2.5, -1.4)), Parent = m })
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			P({ Name = "Poste", Size = Vector3.new(0.4, 5.6, 0.4), Color = MJ.Paleta.MaderaOscura, CFrame = CFrame.new(pos + Vector3.new(sx * 3.8, 2.8, sz * 1.4)), Parent = m })
		end
	end
	-- Toldo a rayas rojas y blancas, inclinado hacia delante, con flecos.
	for i = 0, 8 do
		local color = (i % 2 == 0) and Color3.fromRGB(255, 61, 79) or MJ.Paleta.Blanco
		P({ Name = "Toldo", Size = Vector3.new(1.05, 0.4, 4.6), Color = color,
			CFrame = CFrame.new(pos + Vector3.new(-4.2 + i * 1.05, 5.9, -0.2)) * CFrame.Angles(math.rad(-16), 0, 0), Parent = m })
		P({ Name = "Fleco", Size = Vector3.new(1.05, 0.6, 0.2), Color = color,
			CFrame = CFrame.new(pos + Vector3.new(-4.2 + i * 1.05, 5.05, -2.55)), Parent = m })
	end
	local frutas = { Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 154, 40), Color3.fromRGB(142, 224, 74), Color3.fromRGB(180, 110, 255) }
	for i, c in ipairs(frutas) do
		local caja = P({ Name = "Caja", Size = Vector3.new(1, 1, 1), Color = c, CFrame = CFrame.new(pos + Vector3.new(-2.2 + i * 1.3, 3.15, -1.6)), Parent = m })
		MJ.studs(caja, nil, 2)
	end
	local letrero = P({ Name = "Letrero", Size = Vector3.new(6.4, 1.6, 0.3), Color = MJ.Paleta.Blanco, CFrame = CFrame.new(pos + Vector3.new(0, 7.5, 0)), Parent = m })
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.Parent = letrero
	local txt = MJ.textoGordo(sg, "VENDER", Enum.Font.LuckiestGuy, Color3.fromRGB(255, 61, 79), 0)
	txt.Parent = sg
	local clic = Instance.new("ClickDetector") clic.MaxActivationDistance = 80 clic.Parent = mostrador
	return m, clic
end

------------------------------------------------------------------------------- pedestal y cesto

-- Pedestal con aro de neón del color de la rareza, rombos que giran y silueta misteriosa
-- (con precio) mientras el animal no está desbloqueado. Devuelve modelo y la silueta.
function Escenario.pedestal(padre, pos, colorRareza, numRombos, nombre, precio)
	local m = modelo("Pedestal", padre)
	MJ.cilindro({ Name = "Base", Color = Color3.fromRGB(242, 242, 251) }, 6.2, 1.1, pos + Vector3.new(0, 0.55, 0)).Parent = m
	MJ.cilindro({ Name = "Aro", Color = colorRareza, Material = Enum.Material.Neon }, 6.5, 0.15, pos + Vector3.new(0, 1.15, 0)).Parent = m
	MJ.cilindro({ Name = "Halo", Color = colorRareza, Material = Enum.Material.Neon, Transparency = 0.75, CanCollide = false, CastShadow = false }, 9, 0.05, pos + Vector3.new(0, 0.05, 0)).Parent = m
	if numRombos and numRombos > 0 then
		local rombos = Instance.new("Model") rombos.Name = "Rombos"
		local eje = P({ Name = "Eje", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, CanCollide = false, CFrame = CFrame.new(pos + Vector3.new(0, 1.6, 0)), Parent = rombos })
		for k = 0, numRombos - 1 do
			local a = k / numRombos * math.pi * 2
			P({ Name = "Rombo", Size = Vector3.new(0.5, 0.5, 0.5), Color = MJ.aclarar(colorRareza, 0.35), Material = Enum.Material.Neon, CanCollide = false, CastShadow = false,
				CFrame = CFrame.new(pos + Vector3.new(math.cos(a) * 3.4, 1.6, math.sin(a) * 3.4)) * CFrame.Angles(math.rad(45), 0, math.rad(45)), Parent = rombos })
		end
		rombos.PrimaryPart = eje
		rombos.Parent = m
		MJ.marcarGiro(rombos, 0.12)
	end
	local silueta = Instance.new("Model") silueta.Name = "Silueta"
	local sombra = Color3.fromRGB(27, 29, 46)
	local cuerpo = P({ Name = "Sombra", Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), Color = sombra, Transparency = 0.45, CanCollide = false, CFrame = CFrame.new(pos + Vector3.new(0, 3.6, 0)), Parent = silueta })
	P({ Name = "Sombra", Shape = Enum.PartType.Ball, Size = Vector3.new(2.8, 2.8, 2.8), Color = sombra, Transparency = 0.45, CanCollide = false, CFrame = CFrame.new(pos + Vector3.new(0, 5.8, -0.4)), Parent = silueta })
	MJ.cartel(cuerpo, { { "?", MJ.Paleta.Blanco } }, 3, 2.2)
	local ancla = P({ Name = "AnclaCartel", Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1, CanCollide = false, CFrame = CFrame.new(pos + Vector3.new(0, 7, 0)), Parent = silueta })
	MJ.cartel(ancla, { { nombre or "???", Color3.fromRGB(195, 200, 220) }, { "$" .. tostring(precio or 0), MJ.Paleta.Oro } }, 7, 2)
	silueta.Parent = m
	return m, silueta
end

function Escenario.cesto(padre, pos)
	local m = modelo("Cesto", padre)
	local cuerpo = MJ.cilindro({ Name = "Cesto", Color = Color3.fromRGB(179, 115, 63), Material = Enum.Material.WoodPlanks }, 4, 1.8, pos + Vector3.new(0, 0.9, 0))
	cuerpo.Parent = m
	MJ.cilindro({ Name = "Borde", Color = Color3.fromRGB(138, 85, 48) }, 4.3, 0.25, pos + Vector3.new(0, 1.85, 0)).Parent = m
	local colores = { Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 154, 40), Color3.fromRGB(142, 224, 74), Color3.fromRGB(180, 110, 255), Color3.fromRGB(255, 111, 174) }
	for k = 0, 6 do
		local a = k / 7 * math.pi * 2
		P({ Name = "Fruta", Shape = Enum.PartType.Ball, Size = Vector3.new(1.1, 1.1, 1.1), Color = colores[k % #colores + 1], CanCollide = false,
			CFrame = CFrame.new(pos + Vector3.new(math.cos(a) * 1.05, 2.15 + (k % 2) * 0.25, math.sin(a) * 1.05)), Parent = m })
	end
	local clic = Instance.new("ClickDetector") clic.MaxActivationDistance = 80 clic.Parent = cuerpo
	return m, clic, cuerpo
end

return Escenario
