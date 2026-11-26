--!strict
local Players = game:GetService("Players")

-- Vêtements classiques, coiffures et visages vérifiés dans la Marketplace Roblox.
local outfits = {
	{ 10927011211, 9420677538, 88881218945531, 144075659 },
	{ 10731744557, 73193710080149, 6413034281, 7074764 },
	{ 7786890316, 7802126072, 7330983010, 616380929 },
	{ 7758016377, 79200576501186, 92663474769203, 7074786 },
	{ 10900872717, 113630628094828, 113341753185298, 144075659 },
	{ 12652839365, 9420677538, 117086356051576, 86487700 },
	{ 8310952696, 73193710080149, 78932965949594, 7074786 },
	{ 10647003076, 7802126072, 125793662316485, 616380929 },
	{ 12479946640, 79200576501186, 123331943944936, 20418658 },
	{ 11522946869, 113630628094828, 13948162055, 7074764 },
}

export type Friend = { Id: number, DisplayName: string, Username: string }
type Cache = { [Player]: { Friend } }
local Wardrobe = { count = #outfits }
local random = Random.new()

function Wardrobe.friendPool(): () -> Friend?
	local lists: Cache = {}
	local function fetch(player: Player)
		if player.UserId <= 0 then return end
		task.spawn(function()
			local ok, page = pcall(Players.GetFriendsAsync, Players, player.UserId)
			if not ok or player.Parent ~= Players then return end
			local list: { Friend } = {}
			for _, friend in page:GetCurrentPage() do
				if typeof(friend.Id) == "number" and typeof(friend.Username) == "string" then
					table.insert(list, friend)
				end
			end
			lists[player] = list
		end)
	end
	Players.PlayerAdded:Connect(fetch)
	Players.PlayerRemoving:Connect(function(player) lists[player] = nil end)
	for _, player in Players:GetPlayers() do fetch(player) end
	return function()
		local candidates: { Friend } = {}
		local seen: { [number]: boolean } = {}
		for _, list in lists do
			for _, friend in list do
				if not seen[friend.Id] and not Players:GetPlayerByUserId(friend.Id) then
					seen[friend.Id] = true
					table.insert(candidates, friend)
				end
			end
		end
		return if #candidates > 0 then candidates[random:NextInteger(1, #candidates)] else nil
	end
end

function Wardrobe.description(index: number, skin: string, friend: Friend?): (HumanoidDescription, boolean)
	local outfit = outfits[(index - 1) % #outfits + 1]
	local description = Instance.new("HumanoidDescription")
	description.Shirt, description.Pants = outfit[1], outfit[2]
	description.HairAccessory, description.Face = tostring(outfit[3]), outfit[4]
	local color = Color3.fromHex(skin)
	description.HeadColor, description.TorsoColor = color, color
	description.LeftArmColor, description.RightArmColor = color, color
	description.LeftLegColor, description.RightLegColor = color, color
	local borrowed = false
	if friend then
		local ok, look = pcall(Players.GetHumanoidDescriptionFromUserIdAsync, Players, friend.Id)
		if ok then
			-- Les proportions et les vêtements restent adaptés aux fauteuils du bureau.
			description.HeadColor, description.TorsoColor = look.HeadColor, look.TorsoColor
			description.LeftArmColor, description.RightArmColor = look.LeftArmColor, look.RightArmColor
			description.LeftLegColor, description.RightLegColor = look.LeftLegColor, look.RightLegColor
			if look.HairAccessory ~= "" then description.HairAccessory = look.HairAccessory end
			if look.Face ~= 0 then description.Face = look.Face end
			look:Destroy()
			borrowed = true
		end
	end
	return description, borrowed
end

return Wardrobe
