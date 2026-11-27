--!strict
-- Dossiers Sales du terminal. Chaque ouverture a ses propres pièces et son propre
-- curseur. Le client reçoit uniquement la page courante et ses choix mélangés.

type Turn = {
	source: string, message: string, choices: { string }, retry: string,
}
type Page = {
	stage: number, total: number, source: string, message: string, options: { string },
}
type Update = Page | { feedback: string }
type Step = (input: any, dt: number) -> (boolean, Update?)

local function turn(source: string, message: string, answer: string, other: string, third: string, retry: string): Turn
	return { source = source, message = message, choices = { answer, other, third }, retry = retry }
end

local function dossier(makeTurns: () -> { Turn }): () -> ({ [string]: any }, Step)
	return function()
		local turns = makeTurns()
		local index = 1
		local correct = 0
		local function page(): Page
			local current = turns[index]
			local options = table.clone(current.choices)
			for i = #options, 2, -1 do
				local j = math.random(i)
				options[i], options[j] = options[j], options[i]
			end
			correct = assert(table.find(options, current.choices[1]))
			return { stage = index, total = #turns, source = current.source, message = current.message, options = options }
		end
		local first = page()
		local function step(input: any, _dt: number): (boolean, Update?)
			if index > #turns or typeof(input) ~= "table" or input.stage ~= index then return false, nil end
			local choice = input.choice
			if typeof(choice) ~= "number" or choice % 1 ~= 0 or choice < 1 or choice > #turns[index].choices then
				return false, nil
			end
			if choice ~= correct then
				return false, { feedback = turns[index].retry }
			end
			index += 1
			if index > #turns then return true, nil end
			return false, page()
		end
		return { page = first }, step
	end
end

return {
	["sales.schedule_demonstrations"] = dossier(function()
		local day = if math.random(2) == 1 then "Tuesday" else "Thursday"
		return {
			turn("Demo calendar", `Malvora needs a full hour on {day} before noon. The lab is free from 9 to 10, from 11:30 to noon and after lunch.`,
				`Reserve {day}, 9–10 AM`, `Reserve {day}, 11:30 AM–noon`, `Reserve {day}, 1–2 PM`,
				"Check both the length of the slot and the noon cutoff."),
			turn("Dr. Malvora", "Nine works! Send the lab invitation just to me. My assistant is planning a surprise coup.",
				"Send Malvora a private lab invitation", "Copy the assistant on the invitation", "Post the demo on the office calendar",
				"Please keep my assistant off the guest list."),
		}
	end),
	["sales.handle_refunds"] = dossier(function()
		local price = math.random(3, 8) * 10
		return {
			turn("Returns policy", "Unopened uniforms qualify within 14 days. R-17 arrived sealed on day 8. R-18 arrived sealed on day 20. R-19 arrived worn on day 2.",
				"Approve R-17", "Approve R-18", "Approve R-19", "Check the seal and the return date together."),
			turn("Receipt R-17", `Two uniforms at E${price} each. The E$15 shipping fee is nonrefundable. Choose the credit for both uniforms.`,
				`Credit E${2 * price}`, `Credit E${2 * price + 15}`, `Credit E${price}`, "Refund both items at their paid price. Shipping stays on the invoice."),
		}
	end),
	["sales.review_sales_reports"] = dossier(function()
		local capes, boots = math.random(8, 12), math.random(3, 7)
		local capesLead = math.random(2) == 1
		if not capesLead then capes, boots = boots, capes end
		local gross = capes * 10 + boots * 20
		return {
			turn("Weekly unit ledger", `Sold: {capes} capes, {boots} pairs of boots and 2 masks. Flag the product with the most units sold.`,
				if capesLead then "Flag capes" else "Flag boots", if capesLead then "Flag boots" else "Flag capes", "Flag masks",
				"Compare unit counts across all three product lines."),
			turn("Revenue ledger", `Capes and boots brought in E${gross}. Masks added E$30. Refunds totaled E$20. File net sales for all three lines.`,
				`File E${gross + 10}`, `File E${gross + 30}`, `File E${gross - 20}`, "Add all sales, then subtract refunds."),
		}
	end),
	["sales.negotiate_contract"] = dossier(function()
		local floor = math.random(7, 10) * 10
		return {
			turn("Baron Von Doom", `“My ceiling is E${floor + 5} per cape. What can you offer?”\nYour approved minimum is E${floor} per cape.`,
				`“E${floor} per cape.”`, `“E${floor - 10} per cape.”`, `“E${floor + 10} per cape.”`,
				"Find a price within the Baron's budget and your approved range."),
			turn("Baron Von Doom", "“Agreed. I need the first batch by Friday. Can I collect it?”\nDispatch can offer Thursday pickup or Monday delivery.",
				"“I'll write in Thursday pickup.”", "“We'll deliver on Monday.”", "“We guarantee Friday delivery.”",
				"Offer a dispatch option that meets the Baron's deadline."),
		}
	end),
	["sales.sell_henchman_insurance"] = dossier(function()
		local crew = math.random(4, 9)
		return {
			turn("Rook · Crew chief", "“A trapdoor rehearsal put two henchmen in the infirmary. Which policy covers my crew's medical bills?”",
				"“Crew Care covers workplace injuries.”", "“Lair Cover protects the building.”", "“Gear Guard replaces damaged uniforms.”",
				"“The lair is fine. It's the people I'm worried about.”"),
			turn("Rook · Crew chief", `“Crew Care it is. Enroll all {crew} of us. What's the monthly bill at E$12 per person?”`,
				`“E${crew * 12} for the whole crew.”`, "“E$12 for the whole crew.”", `“E${(crew + 1) * 12} for the whole crew.”`,
				"“I'm included in that headcount. Can you check the total?”"),
		}
	end),
	["sales.manage_vip_villains"] = dossier(function()
		local alias = if math.random(2) == 1 then "Ms. Green" else "Dr. Violet"
		return {
			turn("Madame Venom", "“My rival watches the lobby. I need a private room with a separate entrance.”\nThe vault suite has a side door. The boardroom opens onto the lobby.",
				"“I'll reserve the vault suite.”", "“I'll book the boardroom.”", "“I'll greet you in the lobby.”",
				"“Can you get me inside without crossing the lobby?”"),
			turn("Madame Venom", `“Perfect. Send the door code to my private inbox under ‘{alias}’. My staff reads the team mailbox.”`,
				`Message {alias} privately`, "Post the code in the team mailbox", "Leave the code with lobby reception",
				"“Only my alias and my private inbox, please.”"),
		}
	end),
	["sales.close_major_deal"] = dossier(function()
		local units = math.random(4, 8) * 10
		local total = units * 20
		return {
			turn("Dr. Malvora · Purchasing", `“My satellite launch needs {units} crew uniforms. Your quote was E$20 each. What's the order total?”`,
				`“E${total} for the batch.”`, `“E${total + 20} for the batch.”`, `“E${units} for the batch.”`,
				"“Please check the quantity against the unit price.”"),
			turn("Dr. Malvora · Purchasing", `“E${total} approved. Our contract calls for a quarter up front. What do I send today?”`,
				`“Send E${total / 4} today.”`, `“Send E${total / 2} today.”`, `“Send E${total} today.”`,
				"“The deposit is 25% of the agreed total.”"),
			turn("Closing file", `Signed order received. Deposit posted: E${total / 4}. Confirm the remaining balance before releasing the uniforms.`,
				`Book E${3 * total / 4} due on delivery`, "Mark the order as paid in full", `Book E${total} due on delivery`,
				"Deduct the posted deposit from the signed order total."),
		}
	end),
}
