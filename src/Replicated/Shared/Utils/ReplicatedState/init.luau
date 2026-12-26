local Fusion = require("@game/ReplicatedStorage/Packages/fusion")

local SyncStateEvent = require("@game/ReplicatedStorage/Shared/Network/SyncStateEvent")
local RunService = game:GetService("RunService")

local Types = require("@self/Types")

local DeepCopy = require("@game/ReplicatedStorage/Shared/Utils/DeepCopy")
local DeepEqual = require("@game/ReplicatedStorage/Shared/Utils/DeepEqual")

local StateHandleClass = require("@self/StateHandle")

export type StateHandleInstance<T> = StateHandleClass.StateHandleInstance<T>
export type StateMutator<T> = StateHandleClass.StateMutator<T>

local ReplicatedState = {}

if (RunService:IsServer()) then
	local ServerMasterRegistry = {} :: Types.ServerMasterRegistry

	function ReplicatedState.CreateServerState<T>(Namespace: string, InitialState: T, TargetedPlayer: Player?): StateHandleClass.StateHandleInstance<T>
		local Registry = ServerMasterRegistry[Namespace]
		if (not Registry) then
			Registry = { Global = nil, Targeted = {}, GlobalHandle = nil, TargetedHandles = {} }
			ServerMasterRegistry[Namespace] = Registry
		end

		local StateHandle = StateHandleClass.new(Namespace, InitialState, TargetedPlayer)

		if (TargetedPlayer) then
			Registry.Targeted[TargetedPlayer] = InitialState
			Registry.TargetedHandles[TargetedPlayer] = StateHandle
		else
			Registry.Global = InitialState
			Registry.GlobalHandle = StateHandle
		end
		
		return StateHandle
	end

	function ReplicatedState.OnChanged<T>(Namespace: string, Consumer: (NewValue: T, OldValue: T) -> (), MutationPath: Types.MutationPath?): RBXScriptConnection
		return StateHandleClass.ListenForChanges(Namespace, Consumer, MutationPath)
	end

	SyncStateEvent.OnInitialStateRequested(function(Player: Player)
		local HandshakePayload = {}
		for Namespace, Registry in (ServerMasterRegistry) do
			local State = Registry.Targeted[Player] or Registry.Global
			if (State) then
				HandshakePayload[Namespace] = DeepCopy(State)
			end
		end
		return HandshakePayload
	end)
end

if (RunService:IsClient()) then
	local ClientRegistry = {}

	function ReplicatedState.RegisterClientState(Namespace: string, FusionStateTable: {})
		ClientRegistry[Namespace] = FusionStateTable
		return FusionStateTable
	end

	local function DeepSetClientState(RootState: {}, Path: {any}, Value: any)
		local PathLength = #Path
		if (PathLength == 0) then
			return
		end

		local TopFusionObject = nil

		local Current = RootState

		for Index, Key in ipairs(Path) do
			if (typeof(Current) == "table" and typeof(Current[Key]) == "table" and Current[Key].set) then
				if (not TopFusionObject) then
					TopFusionObject = Current[Key]
				end
			end

			if (Index == PathLength) then
				if (typeof(Current) == "table") then
					if (Current[Key] ~= nil and typeof(Current[Key]) == "table" and Current[Key].set) then
						Current[Key]:set(Value)
					else
						if (Current.set and not Current[Key]) then
							local EmbeddedData = Fusion.peek(Current)
							if (typeof(EmbeddedData) == "table") then
								EmbeddedData[Key] = Value
								Current:set(EmbeddedData)
							end
						else
							Current[Key] = Value
						end
					end
				end
			else
				if (typeof(Current) == "table") then
					if (Current[Key] ~= nil) then
						if (typeof(Current[Key]) == "table" and Current[Key].set) then
							Current = Fusion.peek(Current[Key])
						else
							Current = Current[Key]
						end
					elseif (Current.set) then
						local Peeked = Fusion.peek(Current)
						if (not Peeked[Key]) then
							Peeked[Key] = {}
						end
						Current = Peeked[Key]
					else
						Current[Key] = {}
						Current = Current[Key]
					end
				else
					break
				end
			end
		end

		if (TopFusionObject) then
			local RawData = Fusion.peek(TopFusionObject)
			TopFusionObject:set(DeepCopy(RawData))
		end
	end

	function ReplicatedState.RequestInitialDeepSync()
		local Success, ServerState = pcall(function()
			return SyncStateEvent.FetchServerState()
		end)

		if (not Success or not ServerState) then
			return
		end

		for Namespace, StateData in ServerState do
			local ClientState = ClientRegistry[Namespace]
			if (not ClientState) then
				continue
			end

			for Key, Value in StateData do
				DeepSetClientState(ClientState, {Key}, Value)
			end
		end
	end

	SyncStateEvent.Listen(function(Namespace: string, Path: {any}, NewValue: any)
		print("yo yo yo", Namespace, Path, NewValue)
		local ClientState = ClientRegistry[Namespace]
		if (not ClientState) then
			return
		end

		DeepSetClientState(ClientState, Path, NewValue)
	end)
end

return ReplicatedState