local Types = require("./SharedTypes")
local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ServiceTypes = require("@game/ServerStorage/Types/ServiceTypes")

local StringComparison = require("@game/ReplicatedStorage/Shared/Utils/Comparison/Levenshtein")
local LogMessage = require("./LogMessage")

local SchemaResolver = {}

function SchemaResolver.Resolve(ServiceScript: ModuleScript): Types.ModuleScriptValidationResult
	local function Err(Message: string) LogMessage(Message, { ServiceScript = ServiceScript }) end

	local SchemaName = ServiceScript.Name.. "Schema"
	local Validator = ServiceTypes[SchemaName]

	if (Validator ~= nil) then	
		if (not GreenTea.isGreenTeaType(Validator)) then
			Err(`Schema "{SchemaName}" exists, but is not a GreenTea type. This must be a mistake.`)
			return { IsValid = false }
		end
		return {
			IsValid = true,
			Validator = Validator
		}
	end

	local ClosestName = nil
	local HighestSimilarity = 60

	for Name in ServiceTypes do
		local Similarity = StringComparison.GetSimilarity(SchemaName, Name)

		if (Similarity > HighestSimilarity) then
			HighestSimilarity = Similarity
			ClosestName = Name
		end
	end

	if (ClosestName) then
		Err(`Schema "{SchemaName}" not found. Closest match is "{ClosestName}". Did you name it incorrectly?`)
	else
		Err(`Schema "{SchemaName}" does not exist. You must create a type named "{SchemaName}" for "{ServiceScript.Name}".`)
	end

	return { IsValid = false }
end

return SchemaResolver