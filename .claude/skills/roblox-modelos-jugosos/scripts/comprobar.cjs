#!/usr/bin/env node
/*
  Ejecuta los módulos Luau de la skill fuera de Roblox Studio para cazar errores antes de entregar.

  Uso:   npm i fengari          (una vez, en cualquier carpeta desde la que lo ejecutes)
         node scripts/comprobar.cjs [carpeta-de-modulos] [script-de-servidor.lua]

  Por defecto usa assets/ de la skill y ejemplo-escaparate.lua. Hace esto:
    1. Carga ModeloJugoso, Mascotas, Escenario e InterfazJugosa como ModuleScripts.
    2. Ejecuta el script de servidor (monta el mapa) y construye cada skin y el huevo.
    3. Prueba UI.numero y ejecuta ejemplo-interfaz.lua (si existe) como si fuera el cliente.
  Imita solo la parte de la API que usan los módulos (Instance, CFrame, Vector3, Color3...):
  si algo pasa aquí puede fallar igual en Studio, pero si falla aquí casi seguro falla allí.
  No comprueba el aspecto: para eso, pruébalo en Studio.
*/
const fs = require("fs");
const path = require("path");
let fengari;
try { fengari = require("fengari"); } catch (e) { console.error("Falta fengari: ejecuta  npm i fengari"); process.exit(2); }
const { lua, lauxlib, lualib, to_luastring } = fengari;

const carpeta = path.resolve(process.argv[2] || path.join(__dirname, "..", "assets"));
const servidor = process.argv[3] || "ejemplo-escaparate.lua";
const simulado = path.join(__dirname, "roblox-simulado.lua");

const driver = `
dofile(${JSON.stringify(simulado)})
local CARPETA = ${JSON.stringify(carpeta + path.sep)}
local RS = game:GetService("ReplicatedStorage")
local cache = {}
local requireOriginal = require
require = function(obj)
  if type(obj) ~= "table" then return requireOriginal(obj) end
  if cache[obj] then return cache[obj] end
  local f = assert(load(leer(obj.__ruta), "@" .. obj.Name, "t", setmetatable({ script = obj }, { __index = _G })))
  cache[obj] = f()
  return cache[obj]
end
for _, n in ipairs({ "ModeloJugoso", "Mascotas", "Escenario", "InterfazJugosa" }) do
  if existe(CARPETA .. n .. ".lua") then
    local m = Instance.new("ModuleScript"); m.Name = n; m.__ruta = CARPETA .. n .. ".lua"; m.Parent = RS
  end
end
local Players = game:GetService("Players")
Players.LocalPlayer = Instance.new("Player")
local pg = Instance.new("PlayerGui"); pg.Name = "PlayerGui"; pg.Parent = Players.LocalPlayer
require(RS.ModeloJugoso).configurar({ texturaStuds = "rbxassetid://1" })

local s = Instance.new("Script"); s.Parent = game:GetService("ServerScriptService")
local ok, err = pcall(function()
  assert(load(leer(CARPETA .. ${JSON.stringify(servidor)}), "@${servidor}", "t", setmetatable({ script = s }, { __index = _G })))()
end)
if not ok then error("En ${servidor}: " .. tostring(err), 0) end
local piezasMapa = 0
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then piezasMapa = piezasMapa + 1 end end
print("OK  ${servidor}: " .. piezasMapa .. " piezas en el mapa")

local Mascotas = require(RS.Mascotas)
for _, e in ipairs(Mascotas.ESPECIES) do
  local modelo = Mascotas.construir(e.id, Vector3.new())
  local n = 0
  for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
  local aviso = (n > 46) and "  (muchas piezas: intenta quedarte en 15-45)" or ""
  assert(Mascotas.RAREZAS[e.rareza], "rareza desconocida en " .. e.id .. ": " .. tostring(e.rareza))
  print(string.format("OK  skin %-12s %3d piezas%s", e.id, n, aviso))
end
Mascotas.huevo(Color3.new(0, 0, 1), Color3.new(0, 1, 1))
print("OK  huevo")

if RS:FindFirstChild("InterfazJugosa") then
  local UI = require(RS.InterfazJugosa)
  local casos = { { 2033, "2033" }, { 47200, "47.2K" }, { 4.72e19, "47.2Qi" }, { 1.1e14, "110T" }, { 9999, "9999" } }
  for _, c in ipairs(casos) do
    local r = UI.numero(c[1])
    assert(r == c[2], "UI.numero(" .. tostring(c[1]) .. ") = " .. r .. ", se esperaba " .. c[2])
  end
  print("OK  InterfazJugosa (UI.numero)")
  if existe(CARPETA .. "ejemplo-interfaz.lua") then
    local ls = Instance.new("LocalScript")
    assert(load(leer(CARPETA .. "ejemplo-interfaz.lua"), "@ejemplo-interfaz.lua", "t", setmetatable({ script = ls }, { __index = _G })))()
    local n = #pg:GetDescendants()
    print("OK  ejemplo-interfaz.lua: " .. n .. " objetos de interfaz")
  end
end
`;

const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
const fn = (nombre, f) => { lua.lua_pushcfunction(L, f); lua.lua_setglobal(L, to_luastring(nombre)); };
fn("leer", L => { lua.lua_pushstring(L, to_luastring(fs.readFileSync(lua.lua_tojsstring(L, 1), "utf8"))); return 1; });
fn("existe", L => { lua.lua_pushboolean(L, fs.existsSync(lua.lua_tojsstring(L, 1))); return 1; });
lua.lua_getglobal(L, to_luastring("debug")); lua.lua_getfield(L, -1, to_luastring("traceback")); lua.lua_remove(L, -2);
if (lauxlib.luaL_loadstring(L, to_luastring(driver)) !== lua.LUA_OK) { console.error(lua.lua_tojsstring(L, -1)); process.exit(1); }
if (lua.lua_pcall(L, 0, 0, -2) !== lua.LUA_OK) {
  console.error("ERROR:\n" + lua.lua_tojsstring(L, -1));
  process.exit(1);
}
console.log("Todo se ejecuta sin errores.");
