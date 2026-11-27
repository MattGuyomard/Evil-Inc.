--!strict
-- Accounts (rangs 31 à 40) : tâches de l'application Ledger du terminal.
-- Chaque entrée construit la charge utile et la règle serveur d'une ouverture,
-- à partir des briques de DeskCases (dossier à choix, tri, feuille, ajustement).

local DeskCases = require(script.Parent.DeskCases)
local turn, dossier, sort, sheet, adjust = DeskCases.turn, DeskCases.dossier, DeskCases.sort, DeskCases.sheet, DeskCases.adjust

local function r(a: number, b: number): number
	return math.random(a, b)
end

return {
	-- 31 ---------------------------------------------------------------------
	["accounts.check_expenses"] = dossier(function()
		local dinner = r(6, 12) * 10
		return {
			turn("Expense claim · Henchman #44", `Dinner with a client: E${dinner}. Policy: client meals are reimbursed up to E$80, receipt required. Receipt attached.`,
				if dinner <= 80 then `Approve E${dinner}` else "Approve E$80 (policy cap)",
				if dinner <= 80 then "Reject: over the cap" else `Approve E${dinner}`, "Reject: no receipt",
				"Check the amount against the E$80 cap."),
			turn("Expense claim · Henchman #44", "Second line: 'Moat piranha food, personal pet'. Policy: personal expenses are never reimbursed.",
				"Reject the piranha food", "Approve the piranha food", "Approve half of it",
				"Personal pets are not company expenses."),
		}
	end),
	["accounts.pay_bills"] = sort("BILLS", { "Pay Now", "Disputed", "Not Our Lair" }, function()
		return {
			{ from = "Volcano Power Co.", subject = "Lava heating, due today, contract #V-12", folder = 1 },
			{ from = "Shark Supplies", subject = "12 sharks delivered and signed for", folder = 1 },
			{ from = "Laser Repair Ltd", subject = "Billed twice for the same repair", folder = 2 },
			{ from = "Minion Uniforms", subject = "Charged for 400 hats, only 40 arrived", folder = 2 },
			{ from = "Hero Gym", subject = "Membership for 'Captain Justice'", folder = 3 },
			{ from = "Moon Base Rentals", subject = "Rent for a moon base we never had", folder = 3 },
			{ from = "Evil Cola", subject = "Monthly vending restock, as ordered", folder = 1 },
		}
	end, 6),
	["accounts.process_invoices"] = sort("INVOICES", { "Paid", "Send Reminder", "Write Off" }, function()
		return {
			{ from = "Baron Von Doom · #204", subject = "Payment received in full", folder = 1 },
			{ from = "Madame Venom · #219", subject = "Paid by bank transfer, confirmed", folder = 1 },
			{ from = "Dr. Malvora · #231", subject = "12 days overdue, no reply", folder = 2 },
			{ from = "Count Rotgut · #240", subject = "Due last week, still unpaid", folder = 2 },
			{ from = "Lord Gloom · #247", subject = "Client fell into his own volcano", folder = 3 },
			{ from = "The Shredder Twins · #252", subject = "Company dissolved by the courts", folder = 3 },
		}
	end, 6),
	["accounts.file_receipts"] = sort("RECEIPTS", { "Travel", "Office Supplies", "Lair Upkeep" }, function()
		return {
			{ from = "Sky Taxi", subject = "Helicopter ride to the island lair", folder = 1 },
			{ from = "Grand Hotel", subject = "Two nights, villain conference", folder = 1 },
			{ from = "Paper & Co", subject = "Staplers, pens, 5 reams of paper", folder = 2 },
			{ from = "Ink World", subject = "Printer toner, evil red", folder = 2 },
			{ from = "Moat Services", subject = "Moat drained and refilled", folder = 3 },
			{ from = "Trapdoor Pros", subject = "Trapdoor hinge replaced", folder = 3 },
			{ from = "Rail Pass", subject = "Monthly train pass, henchman #12", folder = 1 },
		}
	end, 6),
	-- 32 ---------------------------------------------------------------------
	["accounts.petty_cash"] = sheet(function()
		local fifties, twenties, fives, ones = r(1, 6), r(2, 9), r(3, 9), r(4, 19)
		local total = fifties * 50 + twenties * 20 + fives * 5 + ones
		return "PETTY CASH COUNT", {
			`{fifties} × E$50 notes`, `{twenties} × E$20 notes`, `{fives} × E$5 notes`, `{ones} × E$1 coins`,
		}, "Count the drawer. TOTAL: E$ ____", total
	end),
	-- 33 ---------------------------------------------------------------------
	["accounts.process_payroll"] = sheet(function()
		local hours, rate, bonus = r(30, 45), r(12, 25), r(0, 4) * 25
		return "PAYSLIP · HENCHMAN #12", {
			`Hours worked: {hours} h`, `Hourly rate: E${rate}`, `Loyalty bonus: E${bonus}`, "Overtime is paid separately.",
		}, "Gross pay (hours × rate + bonus): E$ ____", hours * rate + bonus
	end),
	["accounts.calculate_overtime"] = sheet(function()
		local hours, rate = r(42, 58), r(4, 10) * 2
		return "OVERTIME · NIGHT SHIFT", {
			`Hours this week: {hours} h`, "Standard week: 40 h", `Hourly rate: E${rate}`, "Overtime pays 1.5 × the rate.",
		}, "Overtime pay only: E$ ____", (hours - 40) * rate * 3 // 2
	end),
	-- 34 ---------------------------------------------------------------------
	["accounts.balance_ledger"] = sheet(function()
		local opening, income, spent = r(20, 60) * 10, r(30, 90) * 10, r(10, 50) * 10
		return "LEDGER · MONTH END", {
			`Opening balance: E${opening}`, `Income this month: E${income}`, `Expenses this month: E${spent}`,
		}, "Closing balance: E$ ____", opening + income - spent
	end),
	-- 35 ---------------------------------------------------------------------
	["accounts.review_purchase_orders"] = dossier(function()
		local ordered = r(4, 9) * 10
		local delivered = ordered - r(1, 3) * 10
		return {
			turn("Purchase order PO-883", `Ordered: {ordered} laser batteries. Delivery note: {delivered} received. The supplier invoices for {ordered}.`,
				`Pay for {delivered} only`, `Pay for {ordered}`, "Pay nothing", "Pay for what actually arrived."),
			turn("Purchase order PO-884", "PO approved by 'Dr. Malvora'. The signature is spelled 'Dr. Malvorra' and it's dated next year.",
				"Hold it and flag the signature", "Approve it, close enough", "Pay it twice to be safe", "Look closely at the name and the date."),
		}
	end),
	-- 36 ---------------------------------------------------------------------
	["accounts.recover_payments"] = dossier(function()
		local owed = r(5, 20) * 100
		return {
			turn("Count Rotgut · on the phone", `“Ah, the accountant. About that E${owed} invoice… my bats ate it. Can it wait a few months?”`,
				"“I'll send a copy today, due in 7 days.”", "“No problem, take a few months.”", "“We'll just forget about it.”",
				"Be firm, but give him a clear deadline."),
			turn("Count Rotgut · on the phone", "“Fine, fine. Can I pay half now and half next week?”",
				`“Yes: E${owed // 2} today, the rest next week.”`, `“Yes: E${owed // 4} today.”`, "“Only the full amount, right now.”",
				"A clear split of the same total is acceptable."),
		}
	end),
	-- 37 ---------------------------------------------------------------------
	["accounts.lair_costs"] = dossier(function()
		local budget = r(40, 70) * 100
		local spent = budget + r(5, 20) * 100
		return {
			turn("Lair project · Mount Doom II", `Budget: E${budget}. Spent so far: E${spent}. Biggest line: 'Decorative lava, extra glowy'.`,
				`Over budget by E${spent - budget}`, `Under budget by E${spent - budget}`, "Exactly on budget", "Compare spent against budget."),
			turn("Lair project · Mount Doom II", "Which line should be cut first to get back on budget?",
				"Cut the extra-glowy decorative lava", "Cut the structural walls", "Cut the fire exits",
				"Never cut anything that keeps the lair standing or safe."),
		}
	end),
	-- 38 ---------------------------------------------------------------------
	["accounts.set_budgets"] = adjust("DEPARTMENT BUDGETS", "BUDGET MEMO", { "Facilities", "Supplies", "Sales", "Legal", "Laboratory" }, function()
		local start, target = {}, {}
		for i = 1, 5 do
			start[i] = r(10, 50) * 100
			target[i] = start[i]
		end
		local rows = { 1, 2, 3, 4, 5 }
		for i = 5, 2, -1 do
			local j = r(1, i)
			rows[i], rows[j] = rows[j], rows[i]
		end
		for k = 1, 3 do
			local row = rows[k]
			target[row] = math.max(100, start[row] + r(1, 5) * 100 * (if r(1, 2) == 1 then -1 else 1))
		end
		return start, target
	end),
	["accounts.missing_funds"] = dossier(function()
		local missing = r(3, 9) * 100
		return {
			turn("Audit trail · vault", `The vault count is E${missing} short. Three transfers happened at 3 AM.`,
				"Pull the 3 AM transfer log", "Blame the night janitor", "Add the money back quietly", "Follow the money, not a guess."),
			turn("Transfer log · 3 AM", `Transfers: E${missing} to 'Secret Hamster Fund', E$40 to 'Coffee', E$15 to 'Pens'.`,
				"Flag the 'Secret Hamster Fund' transfer", "Flag the coffee transfer", "Flag the pens transfer",
				"Which transfer matches the missing amount?"),
			turn("Audit trail · hamster fund", "The hamster fund belongs to the Laboratory. Its director is on vacation on a moon base.",
				"Freeze the fund and report it to Management", "Close the case, hamsters need love too", "Move the money into your own drawer",
				"Escalate it and stop more money leaving."),
		}
	end),
	-- 39 ---------------------------------------------------------------------
	["accounts.tax_auditor"] = dossier(function()
		return {
			turn("Tax auditor · Ms. Ledgerworth", "“Your books list 'Doomsday Device' as an office supply. Can you explain?”",
				"“We'll reclassify it as heavy equipment.”", "“It is technically on a desk.”", "“What doomsday device?”",
				"“I need a correct category, not a joke.”"),
			turn("Tax auditor · Ms. Ledgerworth", "“And the receipts for the 2,000 henchman uniforms?”",
				"Hand over the filed supplier receipts", "Say the shark ate them", "Offer her a uniform",
				"“Receipts, please. Real ones.”"),
			turn("Tax auditor · Ms. Ledgerworth", "“Everything checks out. Sign here to close the audit.”",
				"Sign the audit closing form", "Sign it as 'Dr. Evil'", "Refuse to sign",
				"“Just your own signature, thank you.”"),
		}
	end),
	-- 40 ---------------------------------------------------------------------
	["accounts.close_period"] = sheet(function()
		local revenue, costs = r(40, 90) * 100, r(20, 40) * 100
		local profit = revenue - costs
		local tax = profit // 10
		return "QUARTER CLOSE · Q3", {
			`Revenue: E${revenue}`, `Operating costs: E${costs}`, "Evil tax rate: 10% of profit", "Net result = profit − tax",
		}, "Net result after tax: E$ ____", profit - tax
	end),
}
