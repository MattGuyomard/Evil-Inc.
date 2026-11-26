--!strict
-- Signal minimal : chaque écouteur s'exécute dans son propre thread,
-- une erreur dans un écouteur n'empêche pas les autres de recevoir l'événement.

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
