--!strict
-- Prépare l'environnement local : paquets Wally, définitions Luau LSP épinglées, source map.
-- Usage : rokit install, puis lune run setup
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")
local Lib = require("./lib")

local ok = Lib.run("wally", { "install" })

if not fs.isFile(Lib.DEFINITIONS) then
	local url = `https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/{Lib.LUAU_LSP_VERSION}/scripts/globalTypes.None.d.luau`
	print("> download " .. url)
	local response = net.request(url)
	if response.ok then
		if not fs.isDir(".luau-lsp") then
			fs.writeDir(".luau-lsp")
		end
		fs.writeFile(Lib.DEFINITIONS, response.body)
	else
		print(`Download failed: {response.statusCode}`)
		ok = false
	end
end

ok = Lib.sourcemap() and ok
process.exit(if ok then 0 else 1)
