--!strict
-- Compile net/Network.blink dans un dossier hors de src/ pour valider le contrat,
-- sans brancher le code généré au jeu.
-- Usage : lune run blink -- <dossier de sortie>
-- Blink 0.18.9 échoue sous Windows (os error 5) avec des sorties relatives :
-- le script les remplace par des chemins absolus.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local out = Lib.args()[1]
if not out then
	print("Usage: lune run blink -- <output dir>")
	process.exit(1)
end
if not fs.isDir(out) then
	fs.writeDir(out)
end
local absolute = string.gsub(if string.match(out, "^%a:") or string.sub(out, 1, 1) == "/" then out else process.cwd .. out, "\\", "/")
local config = fs.readFile("net/Network.blink")
config = string.gsub(config, 'option ClientOutput = "[^"]*"', `option ClientOutput = "{absolute}/Client.luau"`)
config = string.gsub(config, 'option ServerOutput = "[^"]*"', `option ServerOutput = "{absolute}/Server.luau"`)
local configPath = absolute .. "/Network.blink"
fs.writeFile(configPath, config)
local result = process.exec("blink", { configPath, "--yes" }, { stdio = "inherit" })
process.exit(if result.ok then 0 else 1)
