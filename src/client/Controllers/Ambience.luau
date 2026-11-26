--!strict
-- Ambiance du décor (voir le détail des tags plus bas).
local Module = {}

function Module.start()
	-- Animations d'ambiance purement visuelles, exécutées localement.
	-- Tags CollectionService :
	--   Spin  : Model qui tourne autour de son axe (attributs SpinSpeed en degrés/s,
	--           SpinCenter : CFrame de l'axe ; l'axe de rotation est le Y local de SpinCenter).
	--           AnimateDistance optionnel : distance caméra–centre au-delà de laquelle on fige.
	--   Bob   : Model qui oscille verticalement (attributs BobHeight, BobPeriod).
	--   Blink : BasePart Neon qui clignote (attributs BlinkPeriod, BlinkOffset).
	-- Chaque pièce mémorise sa position de repos relative au centre : le streaming peut
	-- donc charger les pièces dans n'importe quel ordre sans fausser l'animation.

	local CollectionService = game:GetService("CollectionService")
	local RunService = game:GetService("RunService")

	type Animated = {
		model: Model,
		center: CFrame,
		offsets: { [BasePart]: CFrame },
		kind: "Spin" | "Bob",
		maxDistance: number,
		speed: number,
		height: number,
		period: number,
		connections: { RBXScriptConnection },
	}
	type BlinkEntry = { part: BasePart, period: number, offset: number }

	local animated: { [Model]: Animated } = {}
	local blinks: { [BasePart]: BlinkEntry } = {}

	local MAX_DISTANCE = 220

	local function numberAttribute(instance: Instance, name: string, default: number): number
		local value = instance:GetAttribute(name)
		return if typeof(value) == "number" then value else default
	end

	local function track(entry: Animated, part: Instance)
		if part:IsA("BasePart") and entry.offsets[part] == nil then
			-- Les pièces arrivent du serveur dans leur pose de repos.
			entry.offsets[part] = entry.center:ToObjectSpace(part.CFrame)
		end
	end

	local function add(kind: "Spin" | "Bob", instance: Instance)
		if not instance:IsA("Model") or animated[instance] then
			return
		end
		local centerAttribute = instance:GetAttribute("SpinCenter")
		local center = if typeof(centerAttribute) == "CFrame" then centerAttribute else instance:GetPivot()
		local entry: Animated = {
			model = instance,
			center = center,
			offsets = {},
			kind = kind,
			maxDistance = numberAttribute(instance, "AnimateDistance", MAX_DISTANCE),
			speed =numberAttribute(instance, "SpinSpeed", 10),
			height = numberAttribute(instance, "BobHeight", 0.3),
			period = math.max(numberAttribute(instance, "BobPeriod", 4), 0.1),
			connections = {},
		}
		for _, descendant in instance:GetDescendants() do
			track(entry, descendant)
		end
		table.insert(entry.connections, instance.DescendantAdded:Connect(function(descendant)
			track(entry, descendant)
		end))
		table.insert(entry.connections, instance.DescendantRemoving:Connect(function(descendant)
			if descendant:IsA("BasePart") then
				entry.offsets[descendant] = nil
			end
		end))
		animated[instance] = entry
	end

	local function remove(instance: Instance)
		local entry = animated[instance :: Model]
		if entry then
			for _, connection in entry.connections do
				connection:Disconnect()
			end
			animated[instance :: Model] = nil
		end
	end

	local function watch(tag: string, onAdd: (Instance) -> (), onRemove: (Instance) -> ())
		for _, instance in CollectionService:GetTagged(tag) do
			onAdd(instance)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(onAdd)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(onRemove)
	end

	watch("Spin", function(instance)
		add("Spin", instance)
	end, remove)
	watch("Bob", function(instance)
		add("Bob", instance)
	end, remove)
	watch("Blink", function(instance)
		if instance:IsA("BasePart") then
			blinks[instance] = {
				part = instance,
				period = math.max(numberAttribute(instance, "BlinkPeriod", 2), 0.1),
				offset = numberAttribute(instance, "BlinkOffset", 0),
			}
		end
	end, function(instance)
		blinks[instance :: BasePart] = nil
	end)

	local clock = 0
	local accumulator = 0
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}

	RunService.RenderStepped:Connect(function(dt)
		clock += dt
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else Vector3.zero

		table.clear(parts)
		table.clear(frames)
		for _, entry in animated do
			if (entry.center.Position - eye).Magnitude > entry.maxDistance then
				continue
			end
			local pose = if entry.kind == "Spin"
				then entry.center * CFrame.Angles(0, math.rad(entry.speed * clock), 0)
				else entry.center + Vector3.new(0, math.sin(clock * 2 * math.pi / entry.period) * entry.height, 0)
			for part, offset in entry.offsets do
				if part.Parent then
					table.insert(parts, part)
					table.insert(frames, pose * offset)
				end
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end

		-- Clignotements : 15 mises à jour par seconde suffisent.
		accumulator += dt
		if accumulator < 1 / 15 then
			return
		end
		accumulator = 0
		for _, entry in blinks do
			local phase = ((clock + entry.offset) % entry.period) / entry.period
			entry.part.Transparency = if phase < 0.18 then 0 else 0.85
		end
	end)
end

return Module
