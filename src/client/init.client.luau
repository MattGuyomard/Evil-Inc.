--!strict
-- Point d'entrée client : chaque contrôleur démarre dans son propre thread,
-- une erreur dans l'un n'empêche pas les autres de fonctionner.

for _, module in script.Controllers:GetChildren() do
	if module:IsA("ModuleScript") then
		task.spawn(function()
			local controller = require(module) :: any
			controller.start()
		end)
	end
end
