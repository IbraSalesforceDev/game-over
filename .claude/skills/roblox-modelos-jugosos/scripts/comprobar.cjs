#!/usr/bin/env node
/*
  Ejecuta los módulos Luau de la skill fuera de Roblox Studio para cazar errores antes de entregar.

  Uso:   npm i fengari          (una vez)
         node scripts/comprobar.cjs [carpeta-de-modulos] [script-servidor.lua] [script-cliente.lua]

  Por defecto usa assets/ y la muestra de la isla. Hace esto:
    1. Carga ModeloJugoso, Mascotas, Escenario e InterfazJugosa como ModuleScripts.
    2. Ejecuta el script de servidor (construye el mapa) y cuenta las piezas.
    3. Construye cada skin y el huevo, y avisa si alguna tiene demasiadas piezas.
    4. Prueba UI.numero y ejecuta el script de cliente (la interfaz).
  Imita solo la parte de la API que usan los módulos: si algo falla aquí, casi seguro falla en
  Studio. No comprueba el aspecto: para eso, exporta la muestra (exportar-rbxlx.cjs) y ábrela.
*/
const path = require("path");
const { ejecutar } = require("./simulador.cjs");

const carpeta = path.resolve(process.argv[2] || path.join(__dirname, "..", "assets"));
const servidor = process.argv[3] || "muestra-isla-servidor.lua";
const cliente = process.argv[4] || "muestra-isla-cliente.lua";

ejecutar(carpeta, `
local RS = game:GetService("ReplicatedStorage")
require(RS.ModeloJugoso).configurar({ texturaStuds = "rbxassetid://1" })
if existe(CARPETA .. ${JSON.stringify(servidor)}) then
  ejecutarScript(${JSON.stringify(servidor)}, "Script")
  local n = 0
  for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
  print("OK  ${servidor}: " .. n .. " piezas en el mapa")
end

local Mascotas = require(RS.Mascotas)
for _, e in ipairs(Mascotas.ESPECIES) do
  assert(Mascotas.RAREZAS[e.rareza], "rareza desconocida en " .. e.id .. ": " .. tostring(e.rareza))
  local modelo = Mascotas.construir(e.id, Vector3.new())
  local n = 0
  for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
  print(string.format("OK  skin %-10s %3d piezas%s", e.id, n, n > 46 and "  (muchas: intenta quedarte en 15-45)" or ""))
end
Mascotas.huevo(Color3.new(0, 0, 1), Color3.new(0, 1, 1))
print("OK  huevo")

if RS:FindFirstChild("InterfazJugosa") then
  local UI = require(RS.InterfazJugosa)
  for _, c in ipairs({ { 950, "950" }, { 1250, "1.25K" }, { 4.72e19, "47.2Qi" }, { 1.1e14, "110T" } }) do
    local r = UI.numero(c[1])
    assert(r == c[2], "UI.numero(" .. tostring(c[1]) .. ") = " .. r .. ", se esperaba " .. c[2])
  end
  print("OK  InterfazJugosa (UI.numero)")
  if existe(CARPETA .. ${JSON.stringify(cliente)}) then
    ejecutarScript(${JSON.stringify(cliente)}, "LocalScript")
    print("OK  ${cliente}: " .. #PLAYERGUI:GetDescendants() .. " objetos de interfaz")
  end
end
print("Todo se ejecuta sin errores.")
`);
