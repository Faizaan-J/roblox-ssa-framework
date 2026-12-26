local DeepCopy = require("../DeepCopy")
local DeepEqual = require("../DeepEqual")

local Types = require("./Types")
local SyncStateEvent = require("@game/ReplicatedStorage/Shared/Network/SyncStateEvent")

local StateHandle = {}
StateHandle.__index = StateHandle

local OnChangedEvent = Instance.new("BindableEvent");
OnChangedEvent.Name = "OnChanged"
OnChangedEvent.Parent = script.Parent

local function DiffAndEmit(Old: any, New: any, Path: Types.MutationPath, Emit: (NewPath: Types.MutationPath, NewValue: any, OldValue: any) -> ())
	if (typeof(Old) ~= "table" or typeof(New) ~= "table") then
		if (Old ~= New) then
			Emit(Path, New, Old)
		end
		return
	end

	for Key, NewValue in New do
		local NewPath = table.clone(Path)
		table.insert(NewPath, Key)

		local OldValue = Old[Key]
		if (typeof(NewValue) == "table" and typeof(OldValue) == "table") then
			DiffAndEmit(OldValue, NewValue, NewPath, Emit)
		elseif (OldValue ~= NewValue) then
			Emit(NewPath, NewValue, OldValue)
		end
	end

	for Key in Old do
		if (New[Key] == nil) then
			local NewPath = table.clone(Path)
			table.insert(NewPath, Key)
			Emit(NewPath, nil, Old[Key])
		end
	end
end

-- static method
function StateHandle.ListenForChanges<T>(Namespace: string, Consumer: (NewValue: T, OldValue: T) -> (), MutationPath: Types.MutationPath?): RBXScriptConnection
	return OnChangedEvent.Event:Connect(function(_namespace: string, _mutationpath: Types.MutationPath, _newvalue: T, _oldvalue: T)
		if (_namespace ~= Namespace) then return end
		if (MutationPath and not DeepEqual(MutationPath, _mutationpath)) then return end

		Consumer(_newvalue, _oldvalue)
	end)
end

function StateHandle.new<T>(Namespace: string, InitialState: T, TargetedPlayer: Player?): Types.StateHandleInstance<T>
	local self: Types.StateHandleInstance<T> = setmetatable({}, StateHandle) :: any

	self.Namespace = Namespace
	self.State = InitialState
	if (TargetedPlayer) then
		self.TargetedPlayer = TargetedPlayer
	end

	return self
end

function StateHandle.Get(self: Types.StateHandleInstance<any>)
	return self.State
end

function StateHandle.Update(self: Types.StateHandleInstance<any>, Mutator: Types.StateMutator<any>)
	local RawState = self.State
	local Before = DeepCopy(RawState)

	Mutator(RawState)
	
	DiffAndEmit(Before :: any, RawState :: any, {}, function(MutationPath: Types.MutationPath, NewValue: any, OldValue: any)
		OnChangedEvent:Fire(self.Namespace, MutationPath, NewValue, OldValue)

		local CleanValue = DeepCopy(NewValue)
		if (self.TargetedPlayer) then
			SyncStateEvent.BroadcastTargetedChange(self.TargetedPlayer, self.Namespace, MutationPath, CleanValue)
		else
			SyncStateEvent.BroadcastChange(self.Namespace, MutationPath, CleanValue)
		end
	end)
end

function StateHandle.OnChanged<T>(self: Types.StateHandleInstance<any>, Consumer: (NewValue: T, OldValue: T) -> (), MutationPath: Types.MutationPath?): RBXScriptConnection
	return StateHandle.ListenForChanges(self.Namespace, Consumer, MutationPath)
end

return StateHandle