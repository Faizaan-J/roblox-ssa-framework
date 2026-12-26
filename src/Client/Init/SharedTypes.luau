local SharedTypes = {}
local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ControllerTypes = require("@game/ReplicatedStorage/Types/ControllerTypes")
local ViewTypes = require("@game/ReplicatedStorage/Types/ViewTypes")

export type Role = "Controller" | "View"
export type ModuleScriptValidationResult = {
	IsValid: true,
	Role: Role,
	Validator: GreenTea.Type
} | {
	IsValid: false
}

export type ControllerEntry = {
	Controller: ControllerTypes.BaseController,
	SystemScript: ModuleScript,
}

export type ViewEntry = {
	View: ViewTypes.BaseView,
	SystemScript: ModuleScript,
}

return SharedTypes