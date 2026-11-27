--!strict
-- Legal (rangs 41 à 50) : tâches de l'application Legal du terminal, construites
-- avec les briques de DeskCases (dossier à choix, tri, feuille, ajustement).

local DeskCases = require(script.Parent.DeskCases)
local turn, dossier, sort, sheet, adjust = DeskCases.turn, DeskCases.dossier, DeskCases.sort, DeskCases.sheet, DeskCases.adjust

local function r(a: number, b: number): number
	return math.random(a, b)
end

return {
	-- 41 ---------------------------------------------------------------------
	["legal.retrieve_files"] = sort("ARCHIVE REQUESTS", { "Contracts", "Patents", "Lawsuits" }, function()
		return {
			{ from = "Box 1987-C", subject = "Henchman employment contract #4,112", folder = 1 },
			{ from = "Box 1992-C", subject = "Volcano lease agreement, signed in lava", folder = 1 },
			{ from = "Box 2001-P", subject = "Patent: self-destruct button with snooze", folder = 2 },
			{ from = "Box 2010-P", subject = "Patent: mind-control hat (beta)", folder = 2 },
			{ from = "Box 1999-L", subject = "City of Metro v. Evil Inc. (giant robot)", folder = 3 },
			{ from = "Box 2015-L", subject = "Captain Justice v. Evil Inc. (again)", folder = 3 },
			{ from = "Box 2018-C", subject = "Shark supplier framework contract", folder = 1 },
		}
	end, 6),
	["legal.file_documents"] = sort("LEGAL DOCUMENTS", { "Signed", "Unsigned", "Expired" }, function()
		return {
			{ from = "NDA · Henchman #88", subject = "Signed and dated last week", folder = 1 },
			{ from = "Lease · Moon Base", subject = "Both parties signed, valid until 2030", folder = 1 },
			{ from = "Contract · Madame Venom", subject = "Signature line still empty", folder = 2 },
			{ from = "Waiver · Shark Tank Tour", subject = "Visitor forgot to sign", folder = 2 },
			{ from = "Permit · Death Ray Mk I", subject = "Valid until last year", folder = 3 },
			{ from = "Insurance · Lair #3", subject = "Expired three months ago", folder = 3 },
		}
	end, 6),
	["legal.correct_paperwork"] = dossier(function()
		return {
			turn("Rejected form · Lair building permit", "Rejected: 'Owner name missing'. The form says Owner: ________, Address: Mount Doom.",
				"Add the owner's legal name and resubmit", "Resubmit it unchanged", "Write 'Evil' in the owner box",
				"The rejection names exactly what is missing."),
			turn("Rejected form · Lair building permit", "Rejected again: 'Date of birth in the future'. The owner wrote 2099.",
				"Correct the date of birth and resubmit", "Leave it, the clerk is wrong", "Change the address instead",
				"Fix the field the clerk flagged."),
		}
	end),
	-- 42 ---------------------------------------------------------------------
	["legal.stamp_documents"] = sort("STAMP TRAY", { "APPROVED", "DENIED", "NEEDS SIGNATURE" }, function()
		return {
			{ from = "Purchase · 12 shark tanks", subject = "Within budget, signed by Management", folder = 1 },
			{ from = "Leave request · Henchman #7", subject = "Approved by manager, signed", folder = 1 },
			{ from = "Request · Nuke the Moon", subject = "Violates Policy 1: no moon nuking", folder = 2 },
			{ from = "Request · Pet dragon at desk", subject = "Fire hazard, against policy", folder = 2 },
			{ from = "Contract · Baron Von Doom", subject = "Approved terms, no signature yet", folder = 3 },
			{ from = "Expense · Laser repair", subject = "Correct amount, unsigned", folder = 3 },
		}
	end, 6),
	-- 43 ---------------------------------------------------------------------
	["legal.confidentiality"] = dossier(function()
		return {
			turn("NDA review · new henchman", "Clause 4: 'The employee may share the lair's location on social media.'",
				"Strike clause 4", "Keep clause 4", "Make it 'only on weekends'", "Secret lairs are supposed to stay secret."),
			turn("NDA review · new henchman", "Clause 7: 'This NDA expires after 5 minutes.'",
				"Change it to 'remains in force after employment'", "Keep the 5 minutes", "Remove the expiry and the NDA",
				"An NDA that ends in 5 minutes protects nothing."),
		}
	end),
	["legal.redact_files"] = dossier(function()
		return {
			turn("Public report · page 1", "Which line must be redacted before publication?",
				"'Secret lair coordinates: 45°N, 12°E'", "'Evil Inc. had a great quarter'", "'Our mascot is a shark'",
				"Redact what would reveal a secret."),
			turn("Public report · page 2", "Which line must be redacted?",
				"'Vault code: 0-0-0-0'", "'Coffee machine fixed on Tuesday'", "'New uniforms are red'",
				"Redact anything that grants access."),
			turn("Public report · page 3", "Which line must be redacted?",
				"'Real name of Dr. Malvora: Gerald Smith'", "'Dr. Malvora likes volcanoes'", "'Dr. Malvora joined in 1998'",
				"Protect identities, not trivia."),
		}
	end),
	-- 44 ---------------------------------------------------------------------
	["legal.approval_tray"] = sort("APPROVAL TRAY", { "Approve", "Reject", "Escalate" }, function()
		return {
			{ from = "Supplies", subject = "Order 200 pens, budget available", folder = 1 },
			{ from = "Facilities", subject = "Replace a broken trapdoor hinge", folder = 1 },
			{ from = "Henchman #13", subject = "Request: borrow the death ray for a BBQ", folder = 2 },
			{ from = "Sales", subject = "Give a client a free volcano, no reason", folder = 2 },
			{ from = "Laboratory", subject = "Open a portal to another dimension", folder = 3 },
			{ from = "Branch Management", subject = "Buy a second moon base (E$9M)", folder = 3 },
		}
	end, 6),
	-- 45 ---------------------------------------------------------------------
	["legal.company_policies"] = dossier(function()
		return {
			turn("Policy review · Dress code", "Draft: 'Capes are mandatory in the elevators.' Last month, three capes got caught in the doors.",
				"Ban capes in elevators", "Keep capes mandatory", "Ban elevators",
				"Look at last month's incidents."),
			turn("Policy review · Breaks", "Draft: 'No breaks during the evil plan.' The plan lasts 14 hours.",
				"Add a paid break every 4 hours", "Keep no breaks", "Shorten the plan to 5 minutes",
				"Henchmen are still employees with rights."),
		}
	end),
	["legal.operating_licenses"] = sheet(function()
		local lairs, fee, late = r(2, 6), r(15, 40) * 10, r(1, 4)
		return "LICENSE RENEWALS", {
			`Lairs to renew: {lairs}`, `Fee per lair: E${fee}`, `Late lairs: {late} (E$50 late fee each)`,
		}, "Total to pay: E$ ____", lairs * fee + late * 50
	end),
	-- 46 ---------------------------------------------------------------------
	["legal.disputes"] = dossier(function()
		return {
			turn("Dispute · Baron Von Doom", "“Your shark bit my submarine. I want the full price of the sub back.” The contract says sharks must be kept in a tank.",
				"Check where the shark was kept", "Pay him immediately", "Deny everything",
				"Facts first: was the contract respected?"),
			turn("Dispute · Baron Von Doom", "Delivery log: the Baron released the shark into the sea himself.",
				"Reject the claim, citing the contract", "Refund the submarine", "Send him another shark",
				"Who broke the contract terms?"),
		}
	end),
	-- 47 ---------------------------------------------------------------------
	["legal.register_patents"] = sheet(function()
		local pages, rate, claims = r(8, 30), r(2, 6) * 5, r(3, 9)
		return "PATENT FILING · Laser Toaster", {
			"Base filing fee: E$200", `Pages: {pages} (E${rate} per page)`, `Claims: {claims} (E$25 per claim)`,
		}, "Total filing fee: E$ ____", 200 + pages * rate + claims * 25
	end),
	["legal.death_ray_permits"] = dossier(function()
		local power = r(5, 9)
		return {
			turn("Permit request · Death Ray", `Requested power: level {power}. The permit allows up to level 6 inside city limits.`,
				if power <= 6 then "Approve inside city limits" else "Approve only outside city limits",
				if power <= 6 then "Approve only outside city limits" else "Approve inside city limits", "Deny any use",
				"Compare the requested level with the city limit."),
			turn("Permit request · Death Ray", "Section 3 is missing: 'Safety officer on site'.",
				"Request the name of the safety officer", "Approve without it", "Name yourself as safety officer",
				"Every death ray needs a named safety officer."),
		}
	end),
	-- 48 ---------------------------------------------------------------------
	["legal.policy_violations"] = dossier(function()
		return {
			turn("Incident report · Break Room", "Henchman #22 microwaved fish at noon. Policy: no fish in the shared microwave.",
				"Issue a written warning", "Fire him into the volcano", "Ignore it",
				"Match the sanction to a first, minor offense."),
			turn("Incident report · Laboratory", "A scientist tested a shrink ray on the Legal department's printer.",
				"Open an investigation and suspend the test", "Ask for a bigger printer", "Shrink the scientist",
				"Unauthorized testing on company property is serious."),
		}
	end),
	-- 49 ---------------------------------------------------------------------
	["legal.compliance_audit"] = adjust("COMPLIANCE FINES", "AUDIT FINDINGS", { "Facilities", "Supplies", "Sales", "Accounts", "Laboratory" }, function()
		local start, target = {}, {}
		for i = 1, 5 do
			start[i] = r(2, 20) * 100
			target[i] = start[i]
		end
		local rows = { 1, 2, 3, 4, 5 }
		for i = 5, 2, -1 do
			local j = r(1, i)
			rows[i], rows[j] = rows[j], rows[i]
		end
		for k = 1, 3 do
			local row = rows[k]
			target[row] = math.max(100, start[row] + r(1, 6) * 100 * (if r(1, 2) == 1 then -1 else 1))
		end
		return start, target
	end),
	-- 50 ---------------------------------------------------------------------
	["legal.villain_defense"] = dossier(function()
		return {
			turn("Court · The People v. Dr. Malvora", "Prosecutor: “The defendant built a giant laser pointed at the city.”",
				"“It was pointed at the sky, per the permit.”", "“What laser?”", "“The city deserved it.”",
				"Stick to what the paperwork proves."),
			turn("Court · The People v. Dr. Malvora", "Judge: “Do you have the permit?”",
				"Present the approved death ray permit", "Present a coffee receipt", "Present a drawing of a laser",
				"Show the relevant document."),
			turn("Court · The People v. Dr. Malvora", "Judge: “Permit valid. Case dismissed, but no more lasers on Tuesdays.”",
				"“Understood, Your Honor.”", "“We'll do Wednesdays then.”", "“Objection!”",
				"Accept the ruling politely."),
		}
	end),
}
