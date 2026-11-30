--!strict
-- Fonctions communes aux scripts de vérification (Lune). Partagé par Codex et Claude Code.
local fs = require("@lune/fs")
local process = require("@lune/process")

local Lib = {}

Lib.LUAU_LSP_VERSION = "1.70.1"
Lib.DEFINITIONS = ".luau-lsp/globalTypes.None.d.luau"

-- Exécute une commande en affichant sa sortie ; renvoie vrai si elle réussit.
function Lib.run(program: string, args: { string }): boolean
	print("> " .. program .. " " .. table.concat(args, " "))
	local result = process.exec(program, args, { stdio = "inherit" })
	return result.ok
end

-- Arguments du script, sans le séparateur "--" transmis par `lune run x -- ...`.
function Lib.args(): { string }
	local out = {}
	for _, arg in process.args do
		if arg ~= "--" then
			table.insert(out, arg)
		end
	end
	return out
end

-- Lit la sortie d'une commande (lignes non vides).
function Lib.lines(program: string, args: { string }): { string }
	local result = process.exec(program, args)
	local out = {}
	for line in string.gmatch(result.stdout, "[^\r\n]+") do
		table.insert(out, line)
	end
	return out
end

-- Fichiers Luau de src/ modifiés ou nouveaux par rapport à HEAD.
function Lib.changedLuau(): { string }
	local seen: { [string]: boolean } = {}
	local files = {}
	local function add(list: { string })
		for _, path in list do
			if not seen[path] and string.match(path, "%.luau?$") and fs.isFile(path) then
				seen[path] = true
				table.insert(files, path)
			end
		end
	end
	add(Lib.lines("git", { "diff", "--name-only", "HEAD", "--", "src" }))
	add(Lib.lines("git", { "ls-files", "--others", "--exclude-standard", "--", "src" }))
	return files
end

-- Tous les fichiers Luau de src/.
function Lib.allLuau(): { string }
	return Lib.lines("git", { "ls-files", "--cached", "--others", "--exclude-standard", "--", "src/*.luau", "src/*.lua" })
end

-- Prépare la source map Rojo (sourcemap.json, ignorée par Git).
function Lib.sourcemap(): boolean
	return Lib.run("rojo", { "sourcemap", "default.project.json", "-o", "sourcemap.json" })
end

return Lib
