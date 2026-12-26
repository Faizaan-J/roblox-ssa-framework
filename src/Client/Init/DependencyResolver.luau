local Types = require("./SharedTypes")

local Registry = require("./Registry")
local StringComparison = require("@game/ReplicatedStorage/Shared/Utils/Comparison/Levenshtein")
local LogMessage = require("./LogMessage")

local DependencyResolver = {}

function DependencyResolver.Resolve(Dependency: string, Role: Types.Role, SystemScript: ModuleScript)
	local function Err(Message: string) return LogMessage(Message, { Role = Role, SystemScript = SystemScript }) end
	
	if (not Dependency:match("Controller$")) then
		local ProperExists = Registry.Controllers[Dependency.. "Controller"] ~= nil
		local Root = `Dependency "{Dependency}" not found. Dependencies must end with "Controller".`
		if (ProperExists) then
			Err(Root:gsub('"Controller".', '"Controller", ') .. `but dependency "{Dependency.. "Controller"}" does exist.`)
			return nil
		end
		Err(Root)
		return
	end
	
	local DesiredController = Registry.Controllers[Dependency] and Registry.Controllers[Dependency].Controller or nil
	if (DesiredController) then
		return DesiredController
	end
	
	local ClosestName = nil
	local HighestSimilarity = 60
	
	for Name in Registry.Controllers do
		
		local Similarity = StringComparison.GetSimilarity(Dependency, Name)
		
		if (Similarity > HighestSimilarity) then
			HighestSimilarity = Similarity
			ClosestName = Name
		end
	end
	
	if (ClosestName) then
		Err(`Dependency "{Dependency}" not found. Did you mean "{ClosestName}"?`)
		return nil
	else
		Err(`Dependency "{Dependency}" does not exist.`)
		return nil
	end
end

return DependencyResolver