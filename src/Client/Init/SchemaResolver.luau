local Types = require("./SharedTypes")
local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ControllerTypes = require("@game/ReplicatedStorage/Types/ControllerTypes")
local ViewTypes = require("@game/ReplicatedStorage/Types/ViewTypes")

local StringComparison = require("@game/ReplicatedStorage/Shared/Utils/Comparison/Levenshtein")
local LogMessage = require("./LogMessage")

local SchemaResolver = {}

function SchemaResolver.Resolve(ModuleScript: ModuleScript, Role: Types.Role): Types.ModuleScriptValidationResult
	local function Err(Message: string) LogMessage(Message, { Role = Role, SystemScript = ModuleScript }) end
	
	local SchemaName = ModuleScript.Name.. "Schema"
	local TypeRegistry = if (Role == "Controller") then ControllerTypes else ViewTypes
	local Validator = TypeRegistry[SchemaName]
	
	if (Validator ~= nil) then	
		if (not GreenTea.isGreenTeaType(Validator)) then
			Err(`Schema "{SchemaName}" exists, but is not a GreenTea type. This must be a mistake.`)
			return { IsValid = false }
		end
		return {
			IsValid = true,
			Role = Role,
			Validator = Validator
		}
	end
	
	local ClosestName = nil
	local HighestSimilarity = 60
	
	for Name in TypeRegistry do
		local Similarity = StringComparison.GetSimilarity(SchemaName, Name)
		
		if (Similarity > HighestSimilarity) then
			HighestSimilarity = Similarity
			ClosestName = Name
		end
	end
	
	if (ClosestName) then
		Err(`Schema "{SchemaName}" not found. Closest match is "{ClosestName}". Did you name it incorrectly?`)
	else
		Err(`Schema "{SchemaName}" does not exist. You must create a type named "{SchemaName}" for "{ModuleScript.Name}".`)
	end
	
	return { IsValid = false }
end

return SchemaResolver