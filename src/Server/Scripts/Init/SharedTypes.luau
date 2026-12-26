local SharedTypes = {}
local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ServiceTypes = require("@game/ServerStorage/Types/ServiceTypes")

export type ModuleScriptValidationResult = {
	IsValid: true,
	Validator: GreenTea.Type
} | {
	IsValid: false
}

export type ServiceEntry = {
	Service: ServiceTypes.BaseService,
	ServiceScript: ModuleScript,
}

return SharedTypes