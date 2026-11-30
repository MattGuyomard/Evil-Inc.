--!strict
-- Vérifications communes : lint (Selene), typage (Luau LSP), format (StyLua).
-- Usage : lune run check          -> fichiers src/ modifiés ou nouveaux par rapport à HEAD
--         lune run check -- --all -> tout src/ (rapport, sans écriture ; dette existante incluse)
-- Rien n'est réécrit : utiliser `lune run fmt` pour formater.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local all = table.find(process.args, "--all") ~= nil
local failed: { string } = {}
local files = if all then Lib.allLuau() else Lib.changedLuau()
print(`Scope: {if all then "all of src/" else "changed files"} ({#files} files)`)
if #files == 0 then
	print("Nothing to check.")
	process.exit(0)
end

if not fs.isFile(Lib.DEFINITIONS) then
	print("Missing Luau definitions: run `lune run setup` first.")
	process.exit(1)
end

if not Lib.run("selene", { "--allow-warnings", table.unpack(files) }) then
	table.insert(failed, "selene")
end

local analyzeArgs = {
	"analyze",
	"--platform=roblox",
	"--sourcemap=sourcemap.json",
	"--definitions=@roblox=" .. Lib.DEFINITIONS,
	"--ignore=Packages/**",
	"--ignore=ServerPackages/**",
}
for _, path in files do
	table.insert(analyzeArgs, path)
end
if not (Lib.sourcemap() and Lib.run("luau-lsp", analyzeArgs)) then
	table.insert(failed, "luau-lsp")
end

-- StyLua : contenu normalisé en LF (core.autocrlf) puis passé sur l'entrée standard.
local unformatted = {}
for _, path in files do
	local source = string.gsub(fs.readFile(path), "\r\n", "\n")
	local result = process.exec("stylua", { "--check", "--stdin-filepath", path, "-" }, { stdio = { stdin = source } })
	if not result.ok then
		table.insert(unformatted, path)
	end
end
print(`> stylua --check ({#files} files): {#unformatted} to format`)
for _, path in unformatted do
	print("  " .. path)
end
if #unformatted > 0 then
	table.insert(failed, "stylua")
end

if #failed > 0 then
	print("FAILED: " .. table.concat(failed, ", "))
	process.exit(1)
end
print("All checks passed.")
