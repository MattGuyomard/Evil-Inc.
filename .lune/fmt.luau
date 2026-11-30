--!strict
-- Formate avec StyLua sans reformatage massif : fichiers passés en argument,
-- sinon fichiers src/ modifiés. Conserve les fins de ligne du fichier.
-- Usage : lune run fmt [-- chemin1 chemin2 ...]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local args = Lib.args()
local files = if #args > 0 then args else Lib.changedLuau()
local changed = 0
for _, path in files do
	local original = fs.readFile(path)
	local crlf = string.find(original, "\r\n", 1, true) ~= nil
	local source = string.gsub(original, "\r\n", "\n")
	local result = process.exec("stylua", { "--stdin-filepath", path, "-" }, { stdio = { stdin = source } })
	if not result.ok then
		print(`stylua failed on {path}: {result.stderr}`)
		process.exit(1)
	end
	if string.find(source, "%S") and not string.find(result.stdout, "%S") then
		print(`stylua returned empty output for {path}; source left intact.`)
		process.exit(1)
	end
	local output = if crlf then string.gsub(result.stdout, "\n", "\r\n") else result.stdout
	if output ~= original then
		fs.writeFile(path, output)
		changed += 1
		print("formatted " .. path)
	end
end
print(`{changed}/{#files} files formatted.`)
