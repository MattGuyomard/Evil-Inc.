--!strict
-- Contrat réseau : tous les remotes sont déclarés ici et rangés dans
-- ReplicatedStorage.Remotes. Le serveur les crée, le client les attend.
-- Chaque handler serveur doit valider types, bornes, permissions et cadence.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

local declarations: { [string]: "RemoteEvent" | "RemoteFunction" | "UnreliableRemoteEvent" } = {
	-- Departments : lecture du classement d'un département.
	GetDepartmentBoard = "RemoteFunction",
	-- Poste personnel : demande au serveur et réponse au seul titulaire.
	UseWorkstation = "RemoteEvent",
	OfficeDialogue = "RemoteEvent",
	-- Tâches à geste : le serveur ouvre l'interface (TaskPrompt), le client
	-- renvoie le résultat (TaskAction), le serveur le valide.
	TaskPrompt = "RemoteEvent",
	TaskAction = "RemoteEvent",
	-- Chemin en pointillés vers la prochaine étape d'une tâche (serveur → client).
	TaskGuide = "RemoteEvent",
	-- Le joueur ferme la fiche de guidage (client → serveur) : abandon de l'étape.
	TaskGuideCancel = "RemoteEvent",
	-- Bilan d'une tâche créditée : gains, note, série, record (serveur → client).
	TaskResult = "RemoteEvent",
	OfficeMail = "RemoteFunction",
	-- Application du terminal de bureau ouverte par le joueur (client → serveur).
	DeskTask = "RemoteEvent",
	-- Notifications au joueur (gains, promotion, refus).
	Notify = "RemoteEvent",
	-- Proposition de promotion vers un nouveau département.
	PromotionOffer = "RemoteEvent",
	-- Changement d'affectation demandé par le joueur.
	ChangeDepartment = "RemoteFunction",
	-- Paramètres du joueur : lecture au démarrage, sauvegarde sur « Appliquer ».
	GetSettings = "RemoteFunction",
	SaveSettings = "RemoteEvent",
	-- Réunion du matin : rejoindre (client → serveur) puis voter l'horaire du jour.
	MeetingJoin = "RemoteEvent",
	MeetingVote = "RemoteEvent",
	-- Dev Tool (réservé aux comptes de GameConfig.isDev, vérifié côté serveur).
	DevAction = "RemoteFunction",
}

local Remotes = {}

local function folder(): Folder
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing and existing:IsA("Folder") then
			return existing
		end
		local created = Instance.new("Folder")
		created.Name = FOLDER_NAME
		created.Parent = ReplicatedStorage
		return created
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

-- Serveur uniquement : crée tous les remotes déclarés.
function Remotes.setup()
	assert(RunService:IsServer(), "Remotes.setup is server-only")
	local parent = folder()
	for name, className in declarations do
		if not parent:FindFirstChild(name) then
			local remote = Instance.new(className)
			remote.Name = name
			remote.Parent = parent
		end
	end
end

local function get(name: string, className: string): Instance
	assert(declarations[name] == className, `Undeclared remote or wrong type: {name}`)
	local parent = folder()
	local remote = if RunService:IsServer() then parent:FindFirstChild(name) else parent:WaitForChild(name)
	assert(remote and remote.ClassName == className, `Remote introuvable : {name}`)
	return remote
end

function Remotes.event(name: string): RemoteEvent
	return get(name, "RemoteEvent") :: RemoteEvent
end

function Remotes.func(name: string): RemoteFunction
	return get(name, "RemoteFunction") :: RemoteFunction
end

return Remotes
