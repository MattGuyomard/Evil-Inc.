--!strict
-- HR (rangs 51 à 60) : tâches de l'application HR du terminal, construites
-- avec les briques de DeskCases (dossier à choix, tri, feuille, ajustement).

local DeskCases = require(script.Parent.DeskCases)
local turn, dossier, sort, sheet, adjust = DeskCases.turn, DeskCases.dossier, DeskCases.sort, DeskCases.sheet, DeskCases.adjust

local function r(a: number, b: number): number
	return math.random(a, b)
end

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
	-- 51 ---------------------------------------------------------------------
	["hr.sort_applications"] = sort("JOB APPLICATIONS", { "Interview", "Reject", "Talent Pool" }, function()
		return {
			{ from = "Grunk, henchman", subject = "10 years of lair security, references", folder = 1 },
			{ from = "Dr. Fizz, scientist", subject = "PhD in laser optics, available now", folder = 1 },
			{ from = "Captain Justice", subject = "'Totally not a spy', wants vault access", folder = 2 },
			{ from = "Kevin, intern", subject = "Applied for 'Supreme Overlord' role", folder = 2 },
			{ from = "Mira, pilot", subject = "Great profile, no opening until spring", folder = 3 },
			{ from = "Bob, shark trainer", subject = "Strong skills, team already full", folder = 3 },
			{ from = "Vex, hacker", subject = "Hacked our job portal to apply. Impressive.", folder = 1 },
		}
	end, 6),
	["hr.update_records"] = sort("PERSONNEL FORMS", { "Promotion", "Transfer", "Leave" }, function()
		return {
			{ from = "Henchman #7", subject = "Now Senior Henchman, new pay grade", folder = 1 },
			{ from = "Guard Ortiz", subject = "Promoted to Head of Vault Security", folder = 1 },
			{ from = "Dr. Fizz", subject = "Moves from Laboratory to Moon Base", folder = 2 },
			{ from = "Minion #301", subject = "Moves from Supplies to Facilities", folder = 2 },
			{ from = "Henchman #22", subject = "Parental leave, 3 months", folder = 3 },
			{ from = "Pilot Mira", subject = "Sick leave after a volcano landing", folder = 3 },
		}
	end, 6),
	["hr.onboard_henchman"] = dossier(function()
		return {
			turn("Onboarding · Henchman #412", "First day. What does the new henchman receive first?",
				"Badge, uniform and the safety briefing", "The vault code", "A death ray, no training",
				"Start with access and safety, not secrets."),
			turn("Onboarding · Henchman #412", "He asks where the emergency exits are.",
				"Walk him through the evacuation map", "“There are none, it's a lair.”", "“Follow the sharks.”",
				"Every employee must know the exits."),
		}
	end),
	-- 52 ---------------------------------------------------------------------
	["hr.schedule_shifts"] = sheet(function()
		local posts, shifts, available = r(3, 8), r(2, 3), r(4, 10)
		return "SHIFT COVERAGE · Vault", {
			`Guard posts: {posts}`, `Shifts per day: {shifts}`, "One guard per post per shift", `Guards already on the roster: {available}`,
		}, "Guards still needed: ____", math.max(0, posts * shifts - available)
	end),
	-- 53 ---------------------------------------------------------------------
	["hr.employee_complaints"] = dossier(function()
		return {
			turn("Complaint · Laboratory", "“My lab partner keeps turning me into a frog during meetings.”",
				"Open a formal complaint and meet both", "Tell him frogs are cute", "Turn the partner into a frog",
				"Every complaint gets a fair process."),
			turn("Complaint · Laboratory", "The partner says it was “an experiment”. No consent form was signed.",
				"Issue a warning and require consent forms", "Close the case, science is science", "Fire them both",
				"No consent, no experiment on colleagues."),
		}
	end),
	["hr.sort_timesheets"] = sort("TIMESHEETS", { "Approve", "Missing Hours", "Overtime" }, function()
		return {
			{ from = "Henchman #12", subject = "40 h, signed by supervisor", folder = 1 },
			{ from = "Guard Ortiz", subject = "38 h, approved leave on Friday", folder = 1 },
			{ from = "Minion #88", subject = "Tuesday is blank, no leave filed", folder = 2 },
			{ from = "Dr. Fizz", subject = "Forgot to clock out all week", folder = 2 },
			{ from = "Pilot Mira", subject = "52 h, night flights", folder = 3 },
			{ from = "Henchman #44", subject = "47 h, volcano emergency", folder = 3 },
		}
	end, 6),
	-- 54 ---------------------------------------------------------------------
	["hr.recruit_henchmen"] = dossier(function()
		return {
			turn("Interview · Grunk", "“Why do you want to work for Evil Inc.?”  Grunk: “I like rules and I never miss a shift.”",
				"Ask about his last lair job", "Hire him on the spot", "Ask about his favorite color",
				"Check his experience before deciding."),
			turn("Interview · Grunk", "“I guarded Baron Von Doom's lair for 10 years. It never got breached.”",
				"Ask for a reference from the Baron", "Assume he's lying", "Ask him to breach our lair",
				"Verify the claim."),
			turn("Interview · Grunk", "The Baron's reference: “Reliable, punctual, a bit too honest.”",
				"Send Grunk a job offer", "Reject him for being honest", "Put him on the waitlist forever",
				"A good reference and a good fit: make the offer."),
		}
	end),
	-- 55 ---------------------------------------------------------------------
	["hr.set_salaries"] = adjust("SALARY GRID", "PAY REVIEW", { "Minion", "Henchman", "Guard", "Scientist", "Pilot" }, function()
		return memoChanges(10, 40, 5)
	end),
	["hr.vacation_days"] = sheet(function()
		local years, used, carried = r(1, 9), r(3, 14), r(0, 5)
		local allowance = 20 + years
		return "VACATION BALANCE · Guard Ortiz", {
			"Base allowance: 20 days", `Seniority: +1 day per year ({years} years)`, `Carried over from last year: {carried}`, `Days already taken: {used}`,
		}, "Days left: ____", allowance + carried - used
	end),
	-- 56 ---------------------------------------------------------------------
	["hr.performance_reviews"] = dossier(function()
		local goals = r(2, 5)
		return {
			turn("Review · Henchman #7", `Goals met: {goals} of 5. Rule: 4 or more is 'Exceeds', 2 to 3 is 'Meets'.`,
				if goals >= 4 then "Rate him 'Exceeds'" else "Rate him 'Meets'",
				if goals >= 4 then "Rate him 'Meets'" else "Rate him 'Exceeds'", "Rate him 'Fired'",
				"Apply the rating rule to the goal count."),
			turn("Review · Henchman #7", "He asks how to improve next year.",
				"Agree on two clear goals and a training", "“Be more evil.”", "“Just work harder.”",
				"Feedback must be specific."),
		}
	end),
	-- 57 ---------------------------------------------------------------------
	["hr.resolve_conflict"] = dossier(function()
		return {
			turn("Conflict · Break Room", "Two henchmen argue: one takes the last coffee every morning and never refills the machine.",
				"Meet them together and set a refill rota", "Ban coffee", "Side with the louder one",
				"Fix the cause, fairly."),
			turn("Conflict · Break Room", "They agree on a rota but want it written down.",
				"Post the rota and send it to both", "Keep it verbal", "Write it on a napkin",
				"Agreements should be recorded."),
		}
	end),
	["hr.training_budget"] = sheet(function()
		local people, cost, seats = r(4, 12), r(3, 9) * 10, r(1, 3)
		return "TRAINING · Laser Safety 101", {
			`Henchmen to train: {people}`, `Course fee per person: E${cost}`, `Free seats from the trainer: {seats}`,
		}, "Training budget needed: E$ ____", math.max(0, people - seats) * cost
	end),
	-- 58 ---------------------------------------------------------------------
	["hr.exit_interview"] = dossier(function()
		return {
			turn("Exit interview · Dr. Fizz", "“I'm leaving for a rival villain. They offered a bigger lab.”",
				"Ask what would have made him stay", "Threaten him", "Lock him in the lab",
				"Learn from departures."),
			turn("Exit interview · Dr. Fizz", "Before he leaves: he still has his badge and the lab keys.",
				"Collect the badge and keys, revoke access", "Let him keep them as a souvenir", "Ignore it",
				"Former staff must not keep access."),
		}
	end),
	-- 59 ---------------------------------------------------------------------
	["hr.benefits_package"] = adjust("BENEFIT BUDGETS", "BENEFITS MEMO", { "Dental", "Lava Insurance", "Gym", "Cafeteria", "Cape Cleaning" }, function()
		return memoChanges(5, 30, 4)
	end),
	-- 60 ---------------------------------------------------------------------
	["hr.minion_strike"] = dossier(function()
		return {
			turn("Minion Union · strike", "The minions stopped working. Their demand: “Helmets that actually fit.”",
				"Open talks with the union representative", "Replace them all with robots", "Ignore the strike",
				"Talk before anything else."),
			turn("Minion Union · talks", "Fitted helmets cost E$20 each. The strike costs E$5,000 a day.",
				"Order fitted helmets for everyone", "Offer one helmet to share", "Offer a pizza party instead",
				"Compare the cost of the fix with the cost of the strike."),
			turn("Minion Union · agreement", "The union accepts. How do you close the deal?",
				"Sign the agreement and announce it to all staff", "Keep it secret", "Change the terms after signing",
				"A deal is done when it's signed and shared."),
		}
	end),
}
