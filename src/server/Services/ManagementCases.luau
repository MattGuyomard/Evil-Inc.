--!strict
-- Management (rangs 61 à 70) : tâches de l'application Board du terminal,
-- construites avec les briques de DeskCases (dossier à choix, tri, feuille, ajustement).

local DeskCases = require(script.Parent.DeskCases)
local turn, dossier, sort, sheet, adjust = DeskCases.turn, DeskCases.dossier, DeskCases.sort, DeskCases.sheet, DeskCases.adjust

local function r(a: number, b: number): number
	return math.random(a, b)
end

local DEPARTMENTS = { "Facilities", "Supplies", "Sales", "Accounts", "Legal" }

-- valeurs de départ et cibles d'un ajustement : 3 lignes sur 5 changent
local function memoChanges(low: number, high: number, maxStep: number): ({ number }, { number })
	local start, target = {}, {}
	for i = 1, 5 do
		start[i] = r(low, high) * 100
		target[i] = start[i]
	end
	local rows = { 1, 2, 3, 4, 5 }
	for i = 5, 2, -1 do
		local j = r(1, i)
		rows[i], rows[j] = rows[j], rows[i]
	end
	for k = 1, 3 do
		local row = rows[k]
		target[row] = math.max(100, start[row] + r(1, maxStep) * 100 * (if r(1, 2) == 1 then -1 else 1))
	end
	return start, target
end

return {
	-- 61 ---------------------------------------------------------------------
	["management.approve_requests"] = sort("MANAGER INBOX", { "Approve", "Delegate", "Decline" }, function()
		return {
			{ from = "Legal", subject = "Sign the renewed volcano lease", folder = 1 },
			{ from = "Accounts", subject = "Approve the quarterly budget, all checked", folder = 1 },
			{ from = "Supplies", subject = "Choose the new stapler brand", folder = 2 },
			{ from = "Facilities", subject = "Pick a color for the break room", folder = 2 },
			{ from = "Henchman #13", subject = "Request: a throne for my desk", folder = 3 },
			{ from = "Laboratory", subject = "Release the kraken 'just to see'", folder = 3 },
		}
	end, 6),
	["management.assign_work"] = sort("WORK ORDERS", { "Facilities", "Supplies", "Sales" }, function()
		return {
			{ from = "Order #881", subject = "Broken trapdoor in the lobby", folder = 1 },
			{ from = "Order #882", subject = "Flickering lights in the vault", folder = 1 },
			{ from = "Order #883", subject = "Restock 400 henchman helmets", folder = 2 },
			{ from = "Order #884", subject = "Ship a crate of lasers to the moon", folder = 2 },
			{ from = "Order #885", subject = "Baron Von Doom wants a quote", folder = 3 },
			{ from = "Order #886", subject = "Pitch our new volcano model to clients", folder = 3 },
		}
	end, 6),
	["management.weekly_report"] = sheet(function()
		local done, failed, extra = r(40, 90), r(2, 12), r(0, 15)
		return "WEEKLY REPORT · Branch", {
			`Tasks completed: {done}`, `Tasks failed: {failed}`, `Bonus tasks from events: {extra}`, "Score = completed + bonus − 2 × failed",
		}, "Branch score: ____", math.max(0, done + extra - 2 * failed)
	end),
	-- 62 ---------------------------------------------------------------------
	["management.team_meeting"] = dossier(function()
		return {
			turn("Team meeting · Monday", "The meeting has no agenda and has already lasted an hour.",
				"Set three agenda points and a time limit", "Keep talking until lunch", "Cancel all meetings forever",
				"Meetings need a goal and an end."),
			turn("Team meeting · Monday", "Two decisions were made, but nobody wrote them down.",
				"Send a summary with owners and deadlines", "Trust everyone to remember", "Decide again next week",
				"Decisions need owners."),
		}
	end),
	-- 63 ---------------------------------------------------------------------
	["management.quarterly_targets"] = adjust("DEPARTMENT TARGETS", "BOARD TARGETS", DEPARTMENTS, function()
		return memoChanges(10, 60, 6)
	end),
	-- 64 ---------------------------------------------------------------------
	["management.investor_call"] = dossier(function()
		return {
			turn("Investor call · Lord Gloom Capital", "“Your profits fell 5% this quarter. Why should I keep investing?”",
				"Explain the cause and the recovery plan", "Blame the investors", "Hang up",
				"Be honest and show a plan."),
			turn("Investor call · Lord Gloom Capital", "“What is the plan, exactly?”",
				"Cut the extra-glowy lava and expand Sales", "“World domination, eventually.”", "“We'll think about it.”",
				"Give concrete actions."),
		}
	end),
	["management.profit_forecast"] = sheet(function()
		local monthly, months, cost = r(40, 90) * 10, 3, r(30, 90) * 10
		return "FORECAST · Next quarter", {
			`Expected profit per month: E${monthly}`, `Months in a quarter: {months}`, `One-off moving cost: E${cost}`,
		}, "Forecast for the quarter: E$ ____", monthly * months - cost
	end),
	-- 65 ---------------------------------------------------------------------
	["management.lair_expansion"] = dossier(function()
		local budget = r(5, 9) * 1000
		return {
			turn("Expansion · New lair", `Budget: E${budget}. Option A: underwater lair, E${budget + 2000}. Option B: mountain lair, E${budget - 1000}.`,
				"Choose the mountain lair", "Choose the underwater lair", "Build both",
				"Stay within the budget."),
			turn("Expansion · New lair", "The mountain lair has no road access in winter.",
				"Add a helipad to the plan", "Ignore winter", "Make the henchmen climb",
				"Solve the access problem."),
		}
	end),
	["management.prioritize_projects"] = sort("PROJECT BACKLOG", { "Now", "Next Quarter", "Never" }, function()
		return {
			{ from = "Security", subject = "Fix the vault door before the audit", folder = 1 },
			{ from = "Sales", subject = "Deliver Baron Von Doom's signed order", folder = 1 },
			{ from = "Laboratory", subject = "Prototype of the laser toaster", folder = 2 },
			{ from = "Facilities", subject = "Redecorate the break room", folder = 2 },
			{ from = "Henchman #13", subject = "Moat full of lemonade", folder = 3 },
			{ from = "Dr. Malvora", subject = "Paint the moon company red", folder = 3 },
		}
	end, 6),
	-- 66 ---------------------------------------------------------------------
	["management.headcount_budget"] = sheet(function()
		local hires, salary, leaving = r(3, 9), r(20, 40) * 10, r(1, 3)
		return "HEADCOUNT · Next month", {
			`New hires: {hires}`, `Monthly salary per hire: E${salary}`, `Departures (salary saved): {leaving}`,
		}, "Extra payroll per month: E$ ____", math.max(0, hires - leaving) * salary
	end),
	-- 67 ---------------------------------------------------------------------
	["management.corporate_crisis"] = dossier(function()
		return {
			turn("Crisis · Lab explosion", "The Laboratory blew up. Nobody is hurt, but the news is spreading.",
				"Make sure everyone is safe and evacuate the wing", "Post a meme about it", "Pretend nothing happened",
				"People first."),
			turn("Crisis · Press", "Reporters are outside the lair asking questions.",
				"Give a short, factual statement", "Release the sharks", "Deny the lab exists",
				"Calm and factual beats silence."),
			turn("Crisis · Afterward", "What now?",
				"Investigate the cause and update safety rules", "Rebuild it exactly the same", "Blame the intern",
				"Make sure it can't happen again."),
		}
	end),
	-- 68 ---------------------------------------------------------------------
	["management.rival_takeover"] = dossier(function()
		return {
			turn("Takeover bid · Count Rotgut", "“I'll buy Evil Inc. for E$1. Final offer.” The company is worth millions.",
				"Reject the offer", "Accept, E$1 is E$1", "Counter with E$2",
				"Compare the offer with the company's value."),
			turn("Takeover bid · Count Rotgut", "He threatens to buy our shark supplier instead.",
				"Sign a long-term deal with the supplier", "Buy all the sharks in the world", "Give up sharks",
				"Protect the supply chain."),
		}
	end),
	["management.review_departments"] = sort("DEPARTMENT REVIEW", { "On Track", "At Risk", "Over Budget" }, function()
		return {
			{ from = "Facilities", subject = "All repairs done on time", folder = 1 },
			{ from = "Legal", subject = "Every permit filed, no fines", folder = 1 },
			{ from = "Sales", subject = "Half the quarter's target missed", folder = 2 },
			{ from = "HR", subject = "Minion strike still unresolved", folder = 2 },
			{ from = "Laboratory", subject = "Spent twice its budget on lava", folder = 3 },
			{ from = "Supplies", subject = "E$4,000 over on shark food", folder = 3 },
		}
	end, 6),
	-- 69 ---------------------------------------------------------------------
	["management.bonus_pool"] = adjust("BONUS POOL", "CEO MEMO", DEPARTMENTS, function()
		return memoChanges(5, 30, 5)
	end),
	-- 70 ---------------------------------------------------------------------
	["management.board_meeting"] = dossier(function()
		return {
			turn("Board meeting · Opening", "The board of supervillains is seated. How do you open?",
				"Present the quarter's results", "Tell a joke about heroes", "Ask who wants coffee",
				"Lead with the numbers."),
			turn("Board meeting · Questions", "Dr. Malvora: “Why did the Laboratory go over budget?”",
				"Explain the cause and the fix already in place", "“Ask the Laboratory.”", "“What budget?”",
				"Own the answer as the leader."),
			turn("Board meeting · Vote", "The board votes on next year's plan. It passes.",
				"Thank the board and share the plan with staff", "Celebrate with the death ray", "Change the plan after the vote",
				"Close cleanly and communicate."),
		}
	end),
}
