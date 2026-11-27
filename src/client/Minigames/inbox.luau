--!strict
-- Sort the Inbox (application Mail du terminal), écran vert rétro.
-- Glisser chaque e-mail dans le bon dossier : Clients, Spam, Threats & Complaints.
-- Un mauvais dossier renvoie l'e-mail. Le serveur connaît le classement
-- (GestureRules.inbox).

local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 700, 540
local GREEN = Color3.fromRGB(120, 255, 150)
local DIM = Color3.fromRGB(60, 140, 80)
local PALETTE = { Color3.fromRGB(60, 120, 200), Color3.fromRGB(150, 150, 150), Color3.fromRGB(200, 60, 50) }
local FOLDERS = {
	{ name = "Clients", color = Color3.fromRGB(60, 120, 200) },
	{ name = "Spam", color = Color3.fromRGB(150, 150, 150) },
	{ name = "Threats & Complaints", color = Color3.fromRGB(200, 60, 50) },
}

function Module.start(ctx: any)
	-- dossiers et en-tête fournis par le serveur (tri générique : factures, reçus…)
	local folders = FOLDERS
	if typeof(ctx.payload.folders) == "table" then
		folders = {}
		for i, name in ctx.payload.folders do
			folders[i] = { name = name, color = PALETTE[(i - 1) % #PALETTE + 1] }
		end
	end
	local headerName: string = ctx.payload.header or "INBOX"
	local unread = if ctx.payload.header then "TO FILE" else "UNREAD"
	local panel = TaskPanel.open({ width = W, height = H, caption = ctx.payload.title or "Mail — Evil Inc. Sales", screen = Color3.fromRGB(10, 24, 14), window = ctx.payload.desk == true })
	panel.onClose(ctx.close)
	local content = panel.content
	local mails = ctx.payload.mails or {}

	local screen = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(10, 26, 16), z = 1 })
	TaskPanel.gradient(screen, Color3.fromRGB(16, 40, 24), Color3.fromRGB(6, 16, 10))
	local header = TaskPanel.text(content, headerName .. " — " .. #mails .. " " .. unread, Vector2.new(190, 34), Vector2.new(340, 30), 24, GREEN, 3)
	header.TextStrokeTransparency = 1

	local rows: { Frame } = {}
	local homes: { Vector2 } = {}
	for i, mail in mails do
		local home = Vector2.new(190, 60 + i * 66)
		local row = TaskPanel.box(content, { pos = home, size = Vector2.new(340, 56), color = Color3.fromRGB(16, 44, 26), stroke = 2, radius = 6, z = 4 })
		local stroke = row:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Color = DIM end
		local from = TaskPanel.text(row, mail.from, Vector2.new(170, 16), Vector2.new(320, 22), 17, GREEN, 5)
		from.TextXAlignment = Enum.TextXAlignment.Left
		from.TextStrokeTransparency = 1
		local subject = TaskPanel.text(row, mail.subject, Vector2.new(170, 39), Vector2.new(320, 20), 14, Color3.fromRGB(190, 230, 200), 5)
		subject.TextXAlignment = Enum.TextXAlignment.Left
		subject.TextStrokeTransparency = 1
		subject.TextTruncate = Enum.TextTruncate.AtEnd
		rows[i] = row
		homes[i] = home
	end

	local folderCenters: { Vector2 } = {}
	local counters: { TextLabel } = {}
	for f, folder in folders do
		local at = Vector2.new(545, 90 + (f - 1) * 150)
		local box = TaskPanel.box(content, { pos = at, size = Vector2.new(220, 124), color = folder.color, stroke = 3, radius = 10, z = 2 })
		TaskPanel.gradient(box, folder.color, folder.color:Lerp(Color3.new(0, 0, 0), 0.4))
		TaskPanel.text(box, folder.name, Vector2.new(110, 44), Vector2.new(200, 50), 22, nil, 3).TextWrapped = true
		counters[f] = TaskPanel.text(box, "0", Vector2.new(110, 96), Vector2.new(60, 26), 20, nil, 3)
		folderCenters[f] = at
	end
	local hint = TaskPanel.text(content, if ctx.payload.header then "Drag each item into the right folder" else "Drag each email into the right folder", Vector2.new(W / 2, H - 24), Vector2.new(W - 40, 26), 20, nil, 50)

	local dragging: number? = nil
	local offset = Vector2.zero
	local lastPoint = Vector2.zero
	local filed: { [number]: boolean } = {}
	local counts = { 0, 0, 0 }
	local pendingFolder: { [number]: number } = {}

	local stop = Pointer.listen({
		down = function(point)
			local p = panel.toLocal(point)
			lastPoint = p
			for i, row in rows do
				local at = Vector2.new(row.Position.X.Offset, row.Position.Y.Offset)
				if not filed[i] and math.abs(p.X - at.X) < 170 and math.abs(p.Y - at.Y) < 28 then
					dragging = i
					offset = at - p
					row.ZIndex = 20
					ctx.sound("keyTap", 0.3, 1.2)
				end
			end
		end,
		move = function(point)
			lastPoint = panel.toLocal(point)
			if dragging then
				local at = lastPoint + offset
				rows[dragging].Position = UDim2.fromOffset(at.X, at.Y)
			end
		end,
		up = function()
			local i = dragging
			dragging = nil
			if not i then return end
			rows[i].ZIndex = 4
			for f, center in folderCenters do
				if math.abs(lastPoint.X - center.X) < 110 and math.abs(lastPoint.Y - center.Y) < 62 then
					pendingFolder[i] = f
					ctx.input(`file:{i}:{f}`)
					return
				end
			end
			TweenService:Create(rows[i], TweenInfo.new(0.2), { Position = UDim2.fromOffset(homes[i].X, homes[i].Y) }):Play()
		end,
	})

	local result = {}
	result.finishDelay = 1.2
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.filed) == "number" then
			local i = state.filed
			filed[i] = true
			local f = pendingFolder[i] or 1
			counts[f] += 1
			counters[f].Text = tostring(counts[f])
			ctx.sound("paperDrop", 0.3, 1.3)
			TweenService:Create(rows[i], TweenInfo.new(0.2), { Position = UDim2.fromOffset(folderCenters[f].X, folderCenters[f].Y), Size = UDim2.fromOffset(20, 10) }):Play()
			task.delay(0.22, function() rows[i].Visible = false end)
			header.Text = headerName .. " — " .. (state.left or 0) .. " " .. unread
		end
		if typeof(state.wrong) == "number" then
			local i = state.wrong
			ctx.sound("denied", 0.5)
			panel.shake(6)
			hint.Text = "Wrong folder! Read the sender and subject again"
			TweenService:Create(rows[i], TweenInfo.new(0.3, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(homes[i].X, homes[i].Y) }):Play()
		end
	end
	function result.confirm()
		hint.Text = ""
		header.Text = if ctx.payload.header then headerName .. " — DONE" else "INBOX ZERO"
		ctx.sound("toggle", 0.5, 1)
		panel.stamp(if ctx.payload.header then "FILED!" else "INBOX ZERO!")
	end
	function result.stop()
		stop()
		panel.close()
	end
	return result
end

return Module
