--!strict
-- Musique d'ambiance : lit en boucle les morceaux de ReplicatedStorage.Music_Folder
-- dans le SoundGroup « Music » (volume réglé dans les Paramètres).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Module = {}

function Module.start()
	local folder = ReplicatedStorage:WaitForChild("Music_Folder", 20)
	local group = SoundService:WaitForChild("Music", 20)
	if not folder or not group or not group:IsA("SoundGroup") then
		return
	end
	local tracks: { Sound } = {}
	for _, child in folder:GetChildren() do
		if child:IsA("Sound") then
			table.insert(tracks, child)
		end
	end
	if #tracks == 0 then
		return
	end
	local index = math.random(1, #tracks)
	while true do
		local sound = tracks[index]:Clone()
		sound.Looped = false
		sound.Volume = 0.5
		sound.SoundGroup = group
		sound.Parent = SoundService
		sound:Play()
		-- Un morceau indisponible ne doit pas bloquer la playlist.
		local started = os.clock()
		while sound.Parent and (sound.IsPlaying or os.clock() - started < 3) do
			task.wait(1)
		end
		sound:Destroy()
		index = index % #tracks + 1
		task.wait(2)
	end
end

return Module
