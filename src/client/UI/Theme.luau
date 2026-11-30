--!strict
-- Jetons de style communs de l'interface Evil Inc. : palette, polices, symboles
-- d'état, couches d'affichage (DisplayOrder) et durées d'animation.
-- Les nouveaux écrans lisent ces valeurs au lieu de couleurs ou d'ordres écrits
-- en dur ; les anciens modules y migrent au fil des interventions.
-- La palette reprend CopperKit (HUD cuivre et bois) et Kit (menus EI_).

local CopperKit = require(script.Parent.CopperKit)
local Kit = require(script.Parent.Kit)

local K = CopperKit.Colors
local M = Kit.Colors

local Theme = {}

Theme.Colors = table.freeze({
	-- matières
	copperLight = K.copperLight,
	copper = K.copper,
	copperDark = K.copperDark,
	wood = K.wood,
	woodDark = K.woodDark,
	panel = K.row, -- vert très sombre des lignes cerclées
	panelTop = K.greenTop,
	panelBottom = K.greenBottom,
	brass = M.brass,
	-- textes
	cream = K.cream,
	creamDim = M.creamDim,
	ink = M.ink,
	brownInk = K.brownInk,
	-- accents
	gold = K.goldLight,
	goldDeep = K.gold,
	goldRim = K.goldRim,
	mint = K.mint,
	xp = Color3.fromRGB(120, 190, 255),
	streak = Color3.fromRGB(255, 140, 60),
	-- états (toujours accompagnés d'un symbole : la couleur seule ne suffit pas)
	success = Color3.fromRGB(110, 226, 140),
	warning = Color3.fromRGB(245, 190, 80),
	danger = Color3.fromRGB(240, 110, 90),
	info = Color3.fromRGB(150, 200, 240),
	-- voiles
	scrim = Color3.new(0, 0, 0),
})

-- Les polices du kit n'affichent pas ✓, ✕ ou ⚙ : les symboles sont des emoji,
-- rendus par la police emoji de Roblox quelle que soit la police du texte.
Theme.Glyphs = table.freeze({
	success = "✅",
	warning = "⚠️",
	danger = "❌",
	info = "💡",
	money = "💰",
	xp = "⭐",
	rank = "🏅",
	streak = "🔥",
	timer = "⏱️",
	lock = "🔒",
	unlock = "🔓",
	energy = "⚡",
	task = "📋",
	department = "🏢",
	party = "🎉",
	trophy = "🏆",
})

-- Statut d'une notification ou d'une ligne : couleur + symbole + libellé lisible.
export type Status = { color: Color3, glyph: string, label: string }
Theme.Status = table.freeze({
	reward = table.freeze({ color = Theme.Colors.gold, glyph = Theme.Glyphs.money, label = "Reward" }),
	rank = table.freeze({ color = Theme.Colors.gold, glyph = Theme.Glyphs.rank, label = "Promotion" }),
	success = table.freeze({ color = Theme.Colors.success, glyph = Theme.Glyphs.success, label = "Done" }),
	info = table.freeze({ color = Theme.Colors.info, glyph = Theme.Glyphs.info, label = "Info" }),
	warning = table.freeze({ color = Theme.Colors.warning, glyph = Theme.Glyphs.warning, label = "Warning" }),
	denied = table.freeze({ color = Theme.Colors.danger, glyph = Theme.Glyphs.danger, label = "Not allowed" }),
	tip = table.freeze({ color = Theme.Colors.mint, glyph = Theme.Glyphs.info, label = "Tip" }),
} :: { [string]: Status })

function Theme.status(kind: string): Status
	return Theme.Status[kind] or Theme.Status.info
end

-- Polices : titres Oswald, libellés Roboto Condensed (kit Evil Inc.). Les panneaux
-- de tâches façon cartoon gardent Fredoka One (ADR-0009).
local OSWALD = Font.fromEnum(Enum.Font.Oswald).Family
local CONDENSED = Font.fromEnum(Enum.Font.RobotoCondensed).Family
Theme.Fonts = table.freeze({
	title = Font.new(OSWALD, Enum.FontWeight.Bold),
	heading = Font.new(OSWALD, Enum.FontWeight.Regular),
	label = Font.new(CONDENSED, Enum.FontWeight.Bold),
	body = Font.new(CONDENSED, Enum.FontWeight.Regular),
	panel = Font.fromEnum(Enum.Font.FredokaOne),
})

-- Couches d'affichage (DisplayOrder). Une valeur par écran : deux ScreenGui à
-- égalité se superposent dans un ordre non garanti.
Theme.Layers = table.freeze({
	sprint = 5, -- bouton de course tactile
	guide = 6, -- fiche « Current Task »
	hud = 8, -- carrière et portefeuille (Feedback)
	coach = 10, -- liste d'accueil des nouveaux employés
	hub = 12, -- Quota / Staff
	topBar = 15,
	officeDay = 16, -- réunion du matin et vote
	launcher = 18, -- grille Menu tactile
	departments = 19, -- volet Profile / Departments / Branch / Missions
	settings = 20,
	quickMenu = 21, -- volet compact de la barre du haut
	workstation = 22, -- terminal du poste
	topBarMenus = 23, -- Shop, Customize, Daily Rewards, Patch Notes
	devPanel = 24,
	taskPanel = 40, -- panneaux de tâches 2D
	focus = 41, -- barre de tâche et puce du chrono
	feed = 44, -- notifications et cartes de récompense
	promotion = 46, -- écran de promotion
	welcome = 48, -- accueil du premier jour
})

-- Durées d'animation (secondes). Courtes et interruptibles.
Theme.Motion = table.freeze({
	instant = 0.08,
	fast = 0.15,
	medium = 0.25,
	slow = 0.4,
	toastHold = 3.2,
})

-- Espacements (pixels à l'échelle 1).
Theme.Space = table.freeze({ xs = 4, s = 8, m = 12, l = 18, xl = 28 })

return table.freeze(Theme)
