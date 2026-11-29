-- Imitación mínima de la API de Roblox para ejecutar los módulos de la skill fuera de Studio (la usa comprobar.cjs).
local unpack = table.unpack or unpack

-- Funciones que Luau añade a la biblioteca estándar.
math.clamp = math.clamp or function(x, a, b) return math.max(a, math.min(b, x)) end
math.sign = math.sign or function(x) return x > 0 and 1 or (x < 0 and -1 or 0) end
math.round = math.round or function(x) return math.floor(x + 0.5) end
table.find = table.find or function(t, v) for i, x in ipairs(t) do if x == v then return i end end return nil end
table.clear = table.clear or function(t) for k in pairs(t) do t[k] = nil end end
string.split = string.split or function(s, sep) local t = {} for p in string.gmatch(s, "([^" .. (sep or ",") .. "]+)") do t[#t + 1] = p end return t end

---------------------------------------------------------------- Vector3 / Vector2
local V3 = {}
V3.__index = function(v, k)
  if k == "X" then return v.x elseif k == "Y" then return v.y elseif k == "Z" then return v.z
  elseif k == "Magnitude" then return math.sqrt(v.x*v.x + v.y*v.y + v.z*v.z)
  elseif k == "Unit" then local m = math.sqrt(v.x*v.x + v.y*v.y + v.z*v.z); return Vector3.new(v.x/m, v.y/m, v.z/m)
  elseif k == "Cross" then return function(a, b) return Vector3.new(a.y*b.z - a.z*b.y, a.z*b.x - a.x*b.z, a.x*b.y - a.y*b.x) end
  elseif k == "Dot" then return function(a, b) return a.x*b.x + a.y*b.y + a.z*b.z end end
  error("Vector3 no tiene " .. tostring(k), 2)
end
local function isV3(v) return getmetatable(v) == V3 end
V3.__add = function(a, b) assert(isV3(a) and isV3(b), "suma de Vector3 inválida"); return Vector3.new(a.x+b.x, a.y+b.y, a.z+b.z) end
V3.__sub = function(a, b) assert(isV3(a) and isV3(b), "resta de Vector3 inválida"); return Vector3.new(a.x-b.x, a.y-b.y, a.z-b.z) end
V3.__mul = function(a, b)
  if type(a) == "number" then return Vector3.new(a*b.x, a*b.y, a*b.z) end
  if type(b) == "number" then return Vector3.new(a.x*b, a.y*b, a.z*b) end
  return Vector3.new(a.x*b.x, a.y*b.y, a.z*b.z)
end
V3.__div = function(a, b) if type(b) == "number" then return Vector3.new(a.x/b, a.y/b, a.z/b) end return Vector3.new(a.x/b.x, a.y/b.y, a.z/b.z) end
V3.__unm = function(a) return Vector3.new(-a.x, -a.y, -a.z) end
V3.__tostring = function(v) return string.format("(%g,%g,%g)", v.x, v.y, v.z) end
Vector3 = { new = function(x, y, z)
  x, y, z = x or 0, y or 0, z or 0
  assert(type(x) == "number" and type(y) == "number" and type(z) == "number", "Vector3.new con argumentos no numéricos")
  return setmetatable({ x = x, y = y, z = z }, V3) end }
Vector3.zero = Vector3.new(0, 0, 0)
Vector3.one = Vector3.new(1, 1, 1)

local V2 = { __index = function(v, k) if k == "X" then return v.x elseif k == "Y" then return v.y end end }
Vector2 = { new = function(x, y) return setmetatable({ x = x or 0, y = y or 0 }, V2) end }

---------------------------------------------------------------- CFrame
local CF = {}
local function matmul(A, B)
  local R = {}
  for i = 1, 3 do R[i] = {} for j = 1, 3 do R[i][j] = A[i][1]*B[1][j] + A[i][2]*B[2][j] + A[i][3]*B[3][j] end end
  return R
end
local function matvec(A, v) return Vector3.new(A[1][1]*v.x + A[1][2]*v.y + A[1][3]*v.z, A[2][1]*v.x + A[2][2]*v.y + A[2][3]*v.z, A[3][1]*v.x + A[3][2]*v.y + A[3][3]*v.z) end
local I3 = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
local function mkcf(p, R) return setmetatable({ p = p, R = R }, CF) end
CF.__index = function(c, k)
  if k == "Position" then return c.p
  elseif k == "LookVector" then return Vector3.new(-c.R[1][3], -c.R[2][3], -c.R[3][3])
  elseif k == "X" then return c.p.x elseif k == "Y" then return c.p.y elseif k == "Z" then return c.p.z end
  error("CFrame no tiene " .. tostring(k), 2)
end
CF.__mul = function(a, b)
  if getmetatable(b) == CF then return mkcf(a.p + matvec(a.R, b.p), matmul(a.R, b.R)) end
  if isV3(b) then return a.p + matvec(a.R, b) end
  error("CFrame * tipo inválido", 2)
end
CF.__add = function(a, b) assert(isV3(b), "CFrame + no-Vector3"); return mkcf(a.p + b, a.R) end
CF.__sub = function(a, b) assert(isV3(b), "CFrame - no-Vector3"); return mkcf(a.p - b, a.R) end
local function rx(t) local c, s = math.cos(t), math.sin(t) return { { 1, 0, 0 }, { 0, c, -s }, { 0, s, c } } end
local function ry(t) local c, s = math.cos(t), math.sin(t) return { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } } end
local function rz(t) local c, s = math.cos(t), math.sin(t) return { { c, -s, 0 }, { s, c, 0 }, { 0, 0, 1 } } end
CFrame = {
  new = function(a, b, c)
    if a == nil then return mkcf(Vector3.new(), I3) end
    if isV3(a) then return mkcf(a, I3) end
    return mkcf(Vector3.new(a, b, c), I3)
  end,
  Angles = function(x, y, z) return mkcf(Vector3.new(), matmul(matmul(rx(x), ry(y)), rz(z))) end,
  lookAt = function(at, target)
    local look = (target - at).Unit
    local zc = -look
    local up = Vector3.new(0, 1, 0)
    local xc = up:Cross(zc)
    if xc.Magnitude < 1e-6 then xc = Vector3.new(1, 0, 0) end
    xc = xc.Unit
    local yc = zc:Cross(xc)
    return mkcf(at, { { xc.x, yc.x, zc.x }, { xc.y, yc.y, zc.y }, { xc.z, yc.z, zc.z } })
  end,
}

---------------------------------------------------------------- Color3 y tipos simples
local C3 = {}
C3.__index = function(c, k)
  if k == "R" then return c.r elseif k == "G" then return c.g elseif k == "B" then return c.b
  elseif k == "Lerp" then return function(a, b2, t) return Color3.new(a.r + (b2.r - a.r)*t, a.g + (b2.g - a.g)*t, a.b + (b2.b - a.b)*t) end end
end
Color3 = {
  new = function(r, g, b) return setmetatable({ r = r or 0, g = g or 0, b = b or 0 }, C3) end,
  fromRGB = function(r, g, b) assert(r and g and b, "Color3.fromRGB incompleto"); return setmetatable({ r = r/255, g = g/255, b = b/255 }, C3) end,
}
local function stub(nombre) return { new = function(...) return { tipo = nombre, ... } end } end
TweenInfo = stub("TweenInfo"); NumberRange = stub("NumberRange"); NumberSequence = stub("NumberSequence")
NumberSequenceKeypoint = stub("NumberSequenceKeypoint"); ColorSequence = stub("ColorSequence"); ColorSequenceKeypoint = stub("ColorSequenceKeypoint")
UDim = stub("UDim")
UDim2 = {
  new = function(xs, xo, ys, yo) return { tipo = "UDim2", xs or 0, xo or 0, ys or 0, yo or 0 } end,
  fromScale = function(x, y) return { tipo = "UDim2", x or 0, 0, y or 0, 0 } end,
  fromOffset = function(x, y) return { tipo = "UDim2", 0, x or 0, 0, y or 0 } end,
}

Enum = setmetatable({}, { __index = function(_, cat)
  return setmetatable({}, { __index = function(_, item) return { Name = item, EnumType = cat } end })
end })

---------------------------------------------------------------- Random
Random = { new = function(seed)
  local s = (seed or 1) % 2147483647
  if s <= 0 then s = s + 2147483646 end
  local r = {}
  local function sig() s = (s * 16807) % 2147483647 return s / 2147483647 end
  function r:NextNumber(a, b) local v = sig() if a then return a + (b - a) * v end return v end
  function r:NextInteger(a, b) assert(math.floor(a) == a and math.floor(b) == b, "NextInteger con no enteros: " .. a .. "," .. b) return a + math.floor(sig() * (b - a + 1)) end
  return r
end }

-- task.spawn ejecuta hasta el primer task.wait (los bucles infinitos de demostración no cuelgan la prueba).
task = {
  wait = function() if coroutine.isyieldable() then coroutine.yield() end end,
  spawn = function(f, ...) local co = coroutine.create(f) local ok, e = coroutine.resume(co, ...) if not ok then error(e, 0) end end,
  delay = function() end,
}

---------------------------------------------------------------- Instancias
local EVENTOS = { Changed = 1, MouseClick = 1, Completed = 1, Touched = 1, MouseEnter = 1, MouseLeave = 1, MouseButton1Down = 1, MouseButton1Up = 1,
  MouseButton1Click = 1, Activated = 1, RenderStepped = 1, Heartbeat = 1, Stepped = 1, ChildAdded = 1, DescendantAdded = 1, PlayerAdded = 1, PlayerRemoving = 1,
  OnServerEvent = 1, OnClientEvent = 1, Triggered = 1 }
local function senal() return { Connect = function() return { Disconnect = function() end } end, Wait = function() end, Once = function() end } end
local BASEPARTS = { Part = true, WedgePart = true, SpawnLocation = true }
local Inst = {}
local instancias = {}
local function nueva(clase)
  local o = { __clase = clase, __hijos = {}, __props = { Name = clase }, __attr = {} }
  if BASEPARTS[clase] then
    o.__props.Size = Vector3.new(4, 1, 2); o.__props.CFrame = CFrame.new(); o.__props.Color = Color3.new(0.6, 0.6, 0.6)
    o.__props.Transparency = 0; o.__props.Shape = { Name = "Block" }; o.__props.Material = { Name = "Plastic" }
  end
  return setmetatable(o, Inst)
end
Inst.__index = function(o, k)
  local m = rawget(Inst, "m_" .. k)
  if m then return m end
  if EVENTOS[k] then return senal() end
  if k == "Parent" then return rawget(o, "__padre") end
  if k == "ClassName" then return o.__clase end
  if k == "Position" and BASEPARTS[o.__clase] then return o.__props.CFrame.p end
  local v = o.__props[k]
  if v ~= nil then return v end
  for _, h in ipairs(o.__hijos) do if h.__props.Name == k then return h end end
  return nil
end
Inst.__newindex = function(o, k, v)
  if k == "Parent" then
    local viejo = rawget(o, "__padre")
    if viejo then for i, h in ipairs(viejo.__hijos) do if h == o then table.remove(viejo.__hijos, i) break end end end
    rawset(o, "__padre", v)
    if v then table.insert(v.__hijos, o) end
    return
  end
  if k == "Position" and BASEPARTS[o.__clase] then o.__props.CFrame = CFrame.new(v) return end
  if k == "Size" and o.__props.Shape and o.__props.Shape.Name == "Ball" then end
  o.__props[k] = v
end
function Inst.m_GetChildren(o) local t = {} for i, h in ipairs(o.__hijos) do t[i] = h end return t end
function Inst.m_GetDescendants(o)
  local t = {}
  local function rec(x) for _, h in ipairs(x.__hijos) do table.insert(t, h) rec(h) end end
  rec(o) return t
end
function Inst.m_FindFirstChild(o, n) for _, h in ipairs(o.__hijos) do if h.__props.Name == n then return h end end return nil end
function Inst.m_WaitForChild(o, n, espera) local h = Inst.m_FindFirstChild(o, n) assert(h or espera, "WaitForChild sin hijo " .. n) return h end
function Inst.m_FindFirstChildOfClass(o, c) for _, h in ipairs(o.__hijos) do if h.__clase == c then return h end end return nil end
function Inst.m_IsA(o, c) if c == "BasePart" then return BASEPARTS[o.__clase] == true end return o.__clase == c end
function Inst.m_Destroy(o) o.Parent = nil end
function Inst.m_SetAttribute(o, k, v) o.__attr[k] = v end
function Inst.m_GetAttribute(o, k) return o.__attr[k] end
function Inst.m_GetScale() return 1 end
function Inst.m_ScaleTo() end
function Inst.m_Clone(o)
  local c = nueva(o.__clase)
  for k, v in pairs(o.__props) do c.__props[k] = v end
  for _, h in ipairs(o.__hijos) do Inst.m_Clone(h).Parent = c end
  return c
end
local function esquinas(p)
  local s, cf = p.__props.Size, p.__props.CFrame
  local t = {}
  for _, a in ipairs({ -1, 1 }) do for _, b in ipairs({ -1, 1 }) do for _, c in ipairs({ -1, 1 }) do
    table.insert(t, cf * Vector3.new(a * s.x / 2, b * s.y / 2, c * s.z / 2))
  end end end
  return t
end
function Inst.m_GetBoundingBox(o)
  local mn, mx = { 1e9, 1e9, 1e9 }, { -1e9, -1e9, -1e9 }
  local n = 0
  for _, d in ipairs(Inst.m_GetDescendants(o)) do
    if BASEPARTS[d.__clase] then
      n = n + 1
      for _, e in ipairs(esquinas(d)) do
        mn[1] = math.min(mn[1], e.x) mn[2] = math.min(mn[2], e.y) mn[3] = math.min(mn[3], e.z)
        mx[1] = math.max(mx[1], e.x) mx[2] = math.max(mx[2], e.y) mx[3] = math.max(mx[3], e.z)
      end
    end
  end
  assert(n > 0, "GetBoundingBox de un modelo sin piezas")
  return CFrame.new((mn[1] + mx[1]) / 2, (mn[2] + mx[2]) / 2, (mn[3] + mx[3]) / 2), Vector3.new(mx[1] - mn[1], mx[2] - mn[2], mx[3] - mn[3])
end
function Inst.m_GetExtentsSize(o) local _, s = Inst.m_GetBoundingBox(o) return s end
function Inst.m_GetPivot(o) return o.__props.PrimaryPart and o.__props.PrimaryPart.__props.CFrame or (Inst.m_GetBoundingBox(o)) end
function Inst.m_PivotTo() end
function Inst.m_Emit() end
function Inst.m_GetPropertyChangedSignal() return senal() end
function Inst.m_GetAttributeChangedSignal() return senal() end
function Inst.m_Play() end
function Inst.m_CanSetNetworkOwnership() return false end

Instance = { new = function(clase, padre) local o = nueva(clase) if padre then o.Parent = padre end return o end }

workspace = nueva("Workspace")
local servicios = {}
game = { GetService = function(_, n)
  if not servicios[n] then
    local s = nueva(n)
    s.__props.Name = n
    if n == "TweenService" then
      rawset(Inst, "m_Create", function() return { Play = function() end, Completed = senal() } end)
    end
    servicios[n] = s
  end
  return servicios[n]
end }
-- TweenService:Create y Debris:AddItem como métodos genéricos.
function Inst.m_Create() return { Play = function() end, Completed = senal(), Cancel = function() end } end
function Inst.m_AddItem() end
