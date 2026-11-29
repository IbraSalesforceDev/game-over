/*
  Base común de comprobar.cjs y exportar-rbxlx.cjs: arranca Lua (fengari) con la imitación de la
  API de Roblox, registra los ModuleScripts de la skill y ofrece "ejecutarServidor"/"ejecutarCliente".
*/
const fs = require("fs");
const path = require("path");
let fengari;
try { fengari = require("fengari"); } catch (e) { console.error("Falta fengari: ejecuta  npm i fengari"); process.exit(2); }
const { lua, lauxlib, lualib, to_luastring } = fengari;

const MODULOS = ["ModeloJugoso", "Mascotas", "Escenario", "InterfazJugosa"];

function preludio(carpeta) {
  const simulado = path.join(__dirname, "roblox-simulado.lua");
  return `
dofile(${JSON.stringify(simulado)})
CARPETA = ${JSON.stringify(carpeta + path.sep)}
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
for _, n in ipairs(${JSON.stringify(MODULOS).replace("[", "{").replace("]", "}")}) do
  if existe(CARPETA .. n .. ".lua") then
    local m = Instance.new("ModuleScript"); m.Name = n; m.__ruta = CARPETA .. n .. ".lua"; m.Parent = RS
  end
end
local Players = game:GetService("Players")
Players.LocalPlayer = Instance.new("Player")
PLAYERGUI = Instance.new("PlayerGui"); PLAYERGUI.Name = "PlayerGui"; PLAYERGUI.Parent = Players.LocalPlayer
function ejecutarScript(archivo, clase)
  local s = Instance.new(clase or "Script")
  local f = assert(load(leer(CARPETA .. archivo), "@" .. archivo, "t", setmetatable({ script = s }, { __index = _G })))
  f()
end
`;
}

// Ejecuta código Lua con el preludio. Devuelve true o termina el proceso con el error.
function ejecutar(carpeta, codigo, extras = {}) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  const fn = (nombre, f) => { lua.lua_pushcfunction(L, f); lua.lua_setglobal(L, to_luastring(nombre)); };
  fn("leer", L => { lua.lua_pushstring(L, to_luastring(fs.readFileSync(lua.lua_tojsstring(L, 1), "utf8"))); return 1; });
  fn("existe", L => { lua.lua_pushboolean(L, fs.existsSync(lua.lua_tojsstring(L, 1))); return 1; });
  fn("escribir", L => { fs.writeFileSync(lua.lua_tojsstring(L, 1), lua.lua_tojsstring(L, 2)); return 0; });
  for (const [k, f] of Object.entries(extras)) fn(k, f);
  lua.lua_getglobal(L, to_luastring("debug")); lua.lua_getfield(L, -1, to_luastring("traceback")); lua.lua_remove(L, -2);
  if (lauxlib.luaL_loadstring(L, to_luastring(preludio(carpeta) + codigo)) !== lua.LUA_OK) { console.error(lua.lua_tojsstring(L, -1)); process.exit(1); }
  if (lua.lua_pcall(L, 0, 0, -2) !== lua.LUA_OK) { console.error("ERROR:\n" + lua.lua_tojsstring(L, -1)); process.exit(1); }
  return true;
}

module.exports = { ejecutar, MODULOS };
