local SyncStateEvent = {}
local RunService = game:GetService("RunService")

local function GetSyncStateEvent()
	if (RunService:IsServer()) then
		local Remote = script:FindFirstChild("SyncState")
		if (Remote) then
			return Remote
		end
		Remote = Instance.new("RemoteEvent")
		Remote.Name = "SyncState"
		Remote.Parent = script
		return Remote
	else
		return script:WaitForChild("SyncState") :: RemoteEvent
	end
end

local function GetRequestFunction()
	if (RunService:IsServer()) then
		local Remote = script:FindFirstChild("RequestInitialState")
		if (Remote) then
			return Remote
		end
		Remote = Instance.new("RemoteFunction")
		Remote.Name = "RequestInitialState"
		Remote.Parent = script
		return Remote
	else
		return script:WaitForChild("RequestInitialState") :: RemoteFunction
	end
end

local Remote = GetSyncStateEvent()
local RequestFunction = GetRequestFunction()

if (RunService:IsServer()) then
	function SyncStateEvent.BroadcastChange(Namespace: string, Path: {any}, Value: any)
		Remote:FireAllClients(Namespace, Path, Value)
	end

	function SyncStateEvent.BroadcastTargetedChange(Player: Player, Namespace: string, Path: {any}, Value: any)
		Remote:FireClient(Player, Namespace, Path, Value)
	end

	function SyncStateEvent.OnInitialStateRequested(Callback: (Player: Player) -> {})
		RequestFunction.OnServerInvoke = Callback
	end
end

if (RunService:IsClient()) then
	function SyncStateEvent.Listen(Callback: (Namespace: string, Path: {any}, Value: any) -> (), TargetNamespace: string?)
		if (not TargetNamespace) then
			return Remote.OnClientEvent:Connect(Callback)
		end

		return Remote.OnClientEvent:Connect(function(Namespace: string, Path: {any}, Value: any)
			if (Namespace ~= TargetNamespace) then
				return
			end

			Callback(Namespace, Path, Value)
		end)
	end

	function SyncStateEvent.FetchServerState()
		return RequestFunction:InvokeServer()
	end
end

return SyncStateEvent
