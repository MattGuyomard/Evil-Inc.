--!strict
-- Signal : événement local typé (sans réseau), partagé client et serveur.
--
-- Chaque écouteur s'exécute dans son propre thread (task.spawn) : une erreur
-- ou une attente dans un écouteur n'empêche pas les autres de recevoir l'événement.
-- L'ordre d'appel des écouteurs n'est pas garanti.
--
-- API publique :
--   Signal.new<T...>() -> Signal<T...>
--       Crée un signal dont les arguments sont typés par T...
--   signal:Connect(handler) -> Connection
--       Abonne handler ; il est appelé à chaque Fire jusqu'à Disconnect.
--   signal:Once(handler) -> Connection
--       Abonne handler pour le prochain Fire seulement (déconnexion automatique).
--   signal:Fire(...)
--       Déclenche le signal et appelle chaque écouteur connecté avec ces arguments.
--   signal:Wait() -> T...
--       Suspend le thread courant jusqu'au prochain Fire et renvoie ses arguments.
--   connection:Disconnect() / connection.Connected
--       Retire l'écouteur ; Connected passe à false.
--
-- Types exportés : Signal<T...>, Connection.

export type Connection = { Disconnect: (self: Connection) -> (), Connected: boolean }
export type Signal<T...> = {
	Connect: (self: Signal<T...>, handler: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, handler: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	Wait: (self: Signal<T...>) -> T...,
}

local Signal = {}

function Signal.new<T...>(): Signal<T...>
	local handlers: { [Connection]: (T...) -> () } = {}
	local signal = {} :: any

	function signal:Connect(handler: (T...) -> ()): Connection
		local connection = { Connected = true } :: any
		function connection:Disconnect()
			connection.Connected = false
			handlers[connection] = nil
		end
		handlers[connection] = handler
		return connection
	end

	function signal:Once(handler: (T...) -> ()): Connection
		local connection: Connection
		connection = signal:Connect(function(...)
			connection:Disconnect()
			handler(...)
		end)
		return connection
	end

	function signal:Fire(...: T...)
		for _, handler in handlers do
			task.spawn(handler, ...)
		end
	end

	function signal:Wait(): T...
		local thread = coroutine.running()
		signal:Once(function(...)
			task.spawn(thread, ...)
		end)
		return coroutine.yield()
	end

	return signal :: Signal<T...>
end

return Signal
