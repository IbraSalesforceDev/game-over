#!/usr/bin/env node
/*
  Crea un archivo .rbxlx que se ve en Roblox Studio NADA MÁS ABRIRLO (sin pulsar Play):
  ejecuta el script de servidor con la imitación de Roblox, guarda todas las piezas que construye
  dentro de Workspace, coloca la cámara mirando a la escena y añade los módulos y scripts para
  que al pulsar Play todo cobre vida.

  Uso:   npm i fengari          (una vez)
         node scripts/exportar-rbxlx.cjs salida.rbxlx [script-servidor.lua] [script-cliente.lua] [carpeta-de-modulos]

  Por defecto exporta la muestra de la isla. Si el script crea una Part llamada "CamaraMuestra",
  la cámara del archivo se coloca en ella (y la Part no se guarda). Las texturas de studs quedan puestas pero sin imagen:
  sube assets/texturas/studs.png con el Asset Manager y pega esto en la barra de comandos de Studio
  (cambiando el número) para que aparezcan en todas las piezas:
    for _, t in ipairs(workspace:GetDescendants()) do if t:IsA("Texture") then t.Texture = "rbxassetid://123" end end
*/
const fs = require("fs");
const path = require("path");
const { ejecutar, MODULOS } = require("./simulador.cjs");

const salida = path.resolve(process.argv[2] || "Muestra.rbxlx");
const servidor = process.argv[3] || "muestra-isla-servidor.lua";
const cliente = process.argv[4] || "muestra-isla-cliente.lua";
const carpeta = path.resolve(process.argv[5] || path.join(__dirname, "..", "assets"));
const tmp = salida + ".json";

// 1. Construir con la imitación y volcar el árbol de Workspace a JSON.
ejecutar(carpeta, `
local RS = game:GetService("ReplicatedStorage")
require(RS.ModeloJugoso).configurar({ texturaStuds = "rbxassetid://0" })
ejecutarScript(${JSON.stringify(servidor)}, "Script")

local CLASES = { Folder = true, Model = true, Part = true, WedgePart = true, SpawnLocation = true, Texture = true,
  SurfaceGui = true, Frame = true, TextLabel = true, UIStroke = true, SpecialMesh = true }
local ids, siguiente = {}, 0
local function id(o) if not ids[o] then siguiente = siguiente + 1; ids[o] = siguiente end return ids[o] end
local function esc(s) s = tostring(s); s = s:gsub('\\\\', '\\\\\\\\'):gsub('"', '\\\\"'):gsub('\\n', '\\\\n') return s end
local function num(x) return string.format("%.4f", x) end
local function valor(v)
  local t = type(v)
  if t == "number" then return num(v) end
  if t == "boolean" then return tostring(v) end
  if t == "string" then return '"' .. esc(v) .. '"' end
  if t == "table" then
    local g = function(k) return rawget(v, k) end
    if g("__clase") then return '{"ref":' .. id(v) .. '}' end
    if g("EnumType") then return '{"enum":"' .. g("Name") .. '"}' end
    if g("tipo") == "UDim2" then return '{"udim2":[' .. num(v[1]) .. ',' .. num(v[2]) .. ',' .. num(v[3]) .. ',' .. num(v[4]) .. ']}' end
    if g("r") and g("g") and g("b") then return '{"color":[' .. num(g("r")) .. ',' .. num(g("g")) .. ',' .. num(g("b")) .. ']}' end
    if g("x") and g("y") and g("z") then return '{"v3":[' .. num(g("x")) .. ',' .. num(g("y")) .. ',' .. num(g("z")) .. ']}' end
    if g("p") and g("R") then
      local P, R = g("p"), g("R")
      return '{"cf":[' .. table.concat({ num(P.x), num(P.y), num(P.z), num(R[1][1]), num(R[1][2]), num(R[1][3]), num(R[2][1]), num(R[2][2]), num(R[2][3]), num(R[3][1]), num(R[3][2]), num(R[3][3]) }, ",") .. ']}'
    end
  end
  return nil
end
local function volcar(o)
  local partes = { '"c":"' .. o.__clase .. '"', '"id":' .. id(o) }
  local props = {}
  for k, v in pairs(o.__props) do
    if type(k) == "string" and k:sub(1, 2) ~= "__" then
      local s = valor(v)
      if s then table.insert(props, '"' .. esc(k) .. '":' .. s) end
    end
  end
  table.insert(partes, '"p":{' .. table.concat(props, ",") .. '}')
  local hijos = {}
  for _, h in ipairs(o.__hijos) do if CLASES[h.__clase] then table.insert(hijos, volcar(h)) end end
  table.insert(partes, '"h":[' .. table.concat(hijos, ",") .. ']')
  return "{" .. table.concat(partes, ",") .. "}"
end
-- Una Part llamada "CamaraMuestra" (si existe) marca desde dónde mira la cámara al abrir el archivo.
local camara = "null"
for _, d in ipairs(workspace:GetDescendants()) do
  if d.Name == "CamaraMuestra" and d:IsA("BasePart") then camara = valor(d.CFrame) d.Parent = nil break end
end
local raices = {}
for _, h in ipairs(workspace.__hijos) do if CLASES[h.__clase] then table.insert(raices, volcar(h)) end end
escribir(${JSON.stringify(tmp)}, '{"camara":' .. camara .. ',"arbol":[' .. table.concat(raices, ",") .. "]}")
`);
const volcado = JSON.parse(fs.readFileSync(tmp, "utf8"));
const arbol = volcado.arbol;
fs.unlinkSync(tmp);

// 2. Escribir el XML de Roblox.
const MATERIAL = { Plastic: 256, SmoothPlastic: 272, Neon: 288, Wood: 512, WoodPlanks: 528, Slate: 800, Concrete: 816, Grass: 1280, Sand: 1296, Ice: 1536, Glass: 1568, ForceField: 1584 };
const NORMAL = { Right: 0, Top: 1, Back: 2, Left: 3, Bottom: 4, Front: 5 };
const FORMA = { Ball: 0, Block: 1, Cylinder: 2 };
const SUPERFICIE = { Smooth: 0, Glue: 1, Weld: 2, Studs: 3, Inlet: 4, Universal: 5 };
const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const cdata = s => "<![CDATA[" + s.replace(/]]>/g, "]]]]><![CDATA[>") + "]]>";
let ref = 100000;
const rid = n => "RBX" + n;
const c3 = (nombre, c) => `<Color3 name="${nombre}"><R>${c[0]}</R><G>${c[1]}</G><B>${c[2]}</B></Color3>`;
const c3u8 = c => ((0xFF000000 | (Math.round(c[0] * 255) << 16) | (Math.round(c[1] * 255) << 8) | Math.round(c[2] * 255)) >>> 0);
const udim2 = (nombre, u) => `<UDim2 name="${nombre}"><XS>${u[0]}</XS><XO>${Math.round(u[1])}</XO><YS>${u[2]}</YS><YO>${Math.round(u[3])}</YO></UDim2>`;
const cframe = (nombre, f) => `<CoordinateFrame name="${nombre}"><X>${f[0]}</X><Y>${f[1]}</Y><Z>${f[2]}</Z><R00>${f[3]}</R00><R01>${f[4]}</R01><R02>${f[5]}</R02><R10>${f[6]}</R10><R11>${f[7]}</R11><R12>${f[8]}</R12><R20>${f[9]}</R20><R21>${f[10]}</R21><R22>${f[11]}</R22></CoordinateFrame>`;
const str = (n, v) => `<string name="${n}">${esc(v)}</string>`;
const flt = (n, v) => `<float name="${n}">${v}</float>`;
const bool = (n, v) => `<bool name="${n}">${v ? "true" : "false"}</bool>`;
const tok = (n, v) => `<token name="${n}">${v}</token>`;
const fuente = familia => `<Font name="FontFace"><Family><url>rbxasset://fonts/families/${familia}.json</url></Family><Weight>400</Weight><Style>Normal</Style></Font>`;

let piezas = 0;
function nodo(n) {
  const p = n.p, x = [str("Name", p.Name || n.c)];
  const color = p.Color && p.Color.color;
  switch (n.c) {
    case "Part": case "WedgePart": case "SpawnLocation":
      piezas++;
      x.push(bool("Anchored", true), cframe("CFrame", p.CFrame.cf), `<Vector3 name="size"><X>${p.Size.v3[0]}</X><Y>${p.Size.v3[1]}</Y><Z>${p.Size.v3[2]}</Z></Vector3>`);
      if (color) x.push(`<Color3uint8 name="Color3uint8">${c3u8(color)}</Color3uint8>`);
      x.push(tok("Material", MATERIAL[(p.Material || {}).enum] || 272));
      if (n.c === "Part" && p.Shape) x.push(tok("shape", FORMA[p.Shape.enum] ?? 1));
      x.push(flt("Transparency", p.Transparency || 0), flt("Reflectance", p.Reflectance || 0));
      x.push(tok("TopSurface", SUPERFICIE[(p.TopSurface || {}).enum] || 0), tok("BottomSurface", SUPERFICIE[(p.BottomSurface || {}).enum] || 0));
      x.push(bool("CanCollide", p.CanCollide !== false), bool("CastShadow", p.CastShadow !== false));
      break;
    case "Model":
      if (p.PrimaryPart && p.PrimaryPart.ref) x.push(`<Ref name="PrimaryPart">${rid(p.PrimaryPart.ref)}</Ref>`);
      break;
    case "Texture":
      x.push(`<Content name="Texture"><null></null></Content>`, tok("Face", NORMAL[(p.Face || {}).enum] ?? 1));
      x.push(flt("StudsPerTileU", p.StudsPerTileU || 8), flt("StudsPerTileV", p.StudsPerTileV || 8));
      if (p.Color3) x.push(c3("Color3", p.Color3.color));
      break;
    case "SpecialMesh":
      x.push(tok("MeshType", 3));
      break;
    case "SurfaceGui":
      x.push(tok("Face", NORMAL[(p.Face || {}).enum] ?? 5), tok("SizingMode", 1), flt("PixelsPerStud", p.PixelsPerStud || 50));
      break;
    case "Frame":
      x.push(flt("BackgroundTransparency", p.BackgroundTransparency ?? 0));
      if (p.Size) x.push(udim2("Size", p.Size.udim2));
      if (p.Position) x.push(udim2("Position", p.Position.udim2));
      break;
    case "TextLabel":
      x.push(str("Text", p.Text || ""), flt("BackgroundTransparency", p.BackgroundTransparency ?? 1), bool("TextScaled", !!p.TextScaled));
      if (p.Size) x.push(udim2("Size", p.Size.udim2));
      if (p.TextColor3) x.push(c3("TextColor3", p.TextColor3.color));
      x.push(fuente((p.Font && p.Font.enum) || "FredokaOne"));
      break;
    case "UIStroke":
      x.push(flt("Thickness", p.Thickness || 1), tok("LineJoinMode", 0));
      if (p.Color) x.push(c3("Color", p.Color.color));
      break;
  }
  return `<Item class="${n.c}" referent="${rid(n.id)}"><Properties>${x.join("")}</Properties>${n.h.map(nodo).join("")}</Item>\n`;
}
const leer = f => fs.readFileSync(path.join(carpeta, f), "utf8");
const script = (clase, nombre, fuenteLua) => `<Item class="${clase}" referent="RBX${ref++}"><Properties>${str("Name", nombre)}<ProtectedString name="Source">${cdata(fuenteLua)}</ProtectedString></Properties></Item>\n`;

// Cámara: la de la Part "CamaraMuestra" si el script la creó; si no, desde delante y arriba mirando al centro.
const camId = ref++;
const cam = [0, 46, -86, -1, 0, 0, 0, 0.88, 0.47, 0, 0.47, -0.88];
{
  const pos = [0, 38, -70], obj = [0, 2, 4];
  const look = obj.map((v, i) => v - pos[i]); const L = Math.hypot(...look); const f = look.map(v => v / L);
  const z = f.map(v => -v); const up = [0, 1, 0];
  let xx = [up[1] * z[2] - up[2] * z[1], up[2] * z[0] - up[0] * z[2], up[0] * z[1] - up[1] * z[0]]; const xl = Math.hypot(...xx); xx = xx.map(v => v / xl);
  const y = [z[1] * xx[2] - z[2] * xx[1], z[2] * xx[0] - z[0] * xx[2], z[0] * xx[1] - z[1] * xx[0]];
  cam.splice(0, 12, ...pos, xx[0], y[0], z[0], xx[1], y[1], z[1], xx[2], y[2], z[2]);
}
if (volcado.camara && volcado.camara.cf) cam.splice(0, 12, ...volcado.camara.cf);
const modulos = MODULOS.filter(m => fs.existsSync(path.join(carpeta, m + ".lua"))).map(m => script("ModuleScript", m, leer(m + ".lua"))).join("");
const xml = `<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
<Item class="Workspace" referent="RBX${ref++}"><Properties>${str("Name", "Workspace")}<Ref name="CurrentCamera">RBX${camId}</Ref></Properties>
<Item class="Camera" referent="RBX${camId}"><Properties>${str("Name", "Camera")}${cframe("CFrame", cam)}${flt("FieldOfView", 70)}</Properties></Item>
${arbol.map(nodo).join("")}</Item>
<Item class="Lighting" referent="RBX${ref++}"><Properties>${str("Name", "Lighting")}${flt("ClockTime", 14)}${flt("Brightness", 2)}</Properties></Item>
<Item class="ReplicatedStorage" referent="RBX${ref++}"><Properties>${str("Name", "ReplicatedStorage")}</Properties>
${modulos}</Item>
<Item class="ServerScriptService" referent="RBX${ref++}"><Properties>${str("Name", "ServerScriptService")}</Properties>
${fs.existsSync(path.join(carpeta, servidor)) ? script("Script", path.basename(servidor, ".lua"), leer(servidor)) : ""}</Item>
<Item class="StarterPlayer" referent="RBX${ref++}"><Properties>${str("Name", "StarterPlayer")}</Properties>
<Item class="StarterPlayerScripts" referent="RBX${ref++}"><Properties>${str("Name", "StarterPlayerScripts")}</Properties>
${fs.existsSync(path.join(carpeta, cliente)) ? script("LocalScript", path.basename(cliente, ".lua"), leer(cliente)) : ""}</Item></Item>
</roblox>
`;
fs.writeFileSync(salida, xml);
console.log(`Escrito ${salida}: ${piezas} piezas ya construidas, cámara colocada y ${MODULOS.length} módulos + scripts.`);
