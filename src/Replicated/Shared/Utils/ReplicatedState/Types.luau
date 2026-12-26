export type StateTable = { [any]: any }
export type MutationPath = { any }
export type StateMutator<T> = (Draft: T) -> ()

export type StateHandleInstance<T> = {
	Namespace: string,
	State: T,
	TargetedPlayer: Player?,
	Get: (self: StateHandleInstance<T>) -> T,
	Update: (self: StateHandleInstance<T>, Mutator: StateMutator<T>) -> (),
	OnChanged: (self: StateHandleInstance<T>, Consumer: (NewValue: T, OldValue: T) -> (), MutationPath: MutationPath?) -> RBXScriptConnection,
}

export type StateHandleClass = {
	__index: StateHandleClass,
	new: <T>(Namespace: string, InitialState: T, TargetedPlayer: Player?) -> StateHandleInstance<T>,
	ListenForChanges: <T>(Namespace: string, Consumer: (NewValue: T, OldValue: T) -> (), MutationPath: MutationPath?) -> RBXScriptConnection,
}

export type ServerMasterRegistry = {
	[string]: {
		Global: any?,
		Targeted: { [Player]: any },
		GlobalHandle: StateHandleInstance<any>?,
		TargetedHandles: { [Player]: StateHandleInstance<any> },
	}
}

return {}