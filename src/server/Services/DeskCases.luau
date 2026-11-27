--!strict
-- Briques communes des tâches de bureau (terminal) : dossiers à choix (une page
-- à la fois, réponses mélangées côté serveur) et constructeurs de données pour
-- les panneaux existants (tri, feuille de calcul, ajustement de valeurs).
-- Un mauvais choix bloque 1,5 s et ramène à la question précédente : cliquer
-- les trois réponses au hasard ne suffit plus.

local GestureRules = require(script.Parent.GestureRules)

export type Turn = { source: string, message: string, choices: { string }, retry: string }
type Step = (input: any, dt: number) -> (boolean, any?)
export type Builder = () -> ({ [string]: any }, Step)

local PENALTY = 1.5

local DeskCases = {}

-- Une étape : la première réponse est la bonne (mélangée à l'affichage).
function DeskCases.turn(source: string, message: string, answer: string, other: string, third: string, retry: string): Turn
	return { source = source, message = message, choices = { answer, other, third }, retry = retry }
end

function DeskCases.dossier(makeTurns: () -> { Turn }): Builder
	return function()
		local turns = makeTurns()
		local index = 1
		local correct = 0
		local lockedUntil = 0
		local function page(feedback: string?): { [string]: any }
			local current = turns[index]
			local options = table.clone(current.choices)
			for i = #options, 2, -1 do
				local j = math.random(i)
				options[i], options[j] = options[j], options[i]
			end
			correct = assert(table.find(options, current.choices[1]))
			return { stage = index, total = #turns, source = current.source, message = current.message,
				options = options, feedback = feedback, locked = if feedback then PENALTY else nil }
		end
		local first = page()
		local function step(input: any, _dt: number): (boolean, any?)
			if index > #turns or typeof(input) ~= "table" or input.stage ~= index then return false, nil end
			local choice = input.choice
			if typeof(choice) ~= "number" or choice % 1 ~= 0 or choice < 1 or choice > #turns[index].choices then
				return false, nil
			end
			local now = os.clock()
			if now < lockedUntil then return false, nil end
			if choice ~= correct then
				lockedUntil = now + PENALTY
				local retry = turns[index].retry
				index = math.max(1, index - 1)
				return false, page(retry)
			end
			index += 1
			if index > #turns then return true, nil end
			return false, page()
		end
		return { page = first }, step
	end
end

-- Tri (panneau inbox) : items { from, subject, folder } ; on en montre `count`.
function DeskCases.sort(header: string, folders: { string }, makeItems: () -> { { from: string, subject: string, folder: number } },
	count: number): Builder
	return function()
		local pool = makeItems()
		for i = #pool, 2, -1 do
			local j = math.random(i)
			pool[i], pool[j] = pool[j], pool[i]
		end
		local mails, answers = {}, {}
		for i = 1, math.min(count, #pool) do
			mails[i] = { from = pool[i].from, subject = pool[i].subject }
			answers[i] = pool[i].folder
		end
		return { mails = mails, folders = folders, header = header }, GestureRules.inbox(answers)
	end
end

-- Feuille de calcul (panneau quote / count_inventory, mode feuille) : lignes de
-- texte, résultat à taper au clavier (4 chiffres au plus).
function DeskCases.sheet(makeSheet: () -> (string, { string }, string, number)): Builder
	return function()
		local title, rows, footer, answer = makeSheet()
		assert(answer >= 0 and answer <= 9999 and answer % 1 == 0, "sheet answer out of keypad range")
		return { sheet = { title = title, rows = rows, footer = footer } }, GestureRules.count(answer)
	end
end

-- Ajustement (panneau catalog) : lignes nommées, valeurs à corriger d'après un mémo.
function DeskCases.adjust(heading: string, memoTitle: string, names: { string }, makeValues: () -> ({ number }, { number })): Builder
	return function()
		local start, target = makeValues()
		local changes = {}
		for i, value in target do
			if value ~= start[i] then table.insert(changes, { row = i, from = start[i], to = value }) end
		end
		return { products = names, prices = start, changes = changes, heading = heading, memoTitle = memoTitle },
			GestureRules.catalog(start, target)
	end
end

return DeskCases
