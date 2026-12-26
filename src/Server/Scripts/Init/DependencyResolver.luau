local Types = require("./SharedTypes")

local Registry = require("./Registry")
local StringComparison = require("@game/ReplicatedStorage/Shared/Utils/Comparison/Levenshtein")
local LogMessage = require("./LogMessage")

local DependencyResolver = {}

function DependencyResolver.Resolve(Dependency: string, ServiceScript: ModuleScript)
	local function Err(Message: string) return LogMessage(Message, { ServiceScript = ServiceScript }) end

	if (not Dependency:match("Service$")) then
		local ProperExists = Registry.Services[Dependency.. "Service"] ~= nil
		local Root = `Dependency "{Dependency}" not found. Dependencies must end with "Service".`
		if (ProperExists) then
			Err(Root:gsub('"Service".', '"Service", ') .. `but dependency "{Dependency.. "Service"}" does exist.`)
			return nil
		end
		Err(Root)
		return nil
	end

	local DesiredService = Registry.Services[Dependency] and Registry.Services[Dependency].Services or nil
	if (DesiredService) then
		return DesiredService
	end

	local ClosestName = nil
	local HighestSimilarity = 60

	for Name in Registry.Services do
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