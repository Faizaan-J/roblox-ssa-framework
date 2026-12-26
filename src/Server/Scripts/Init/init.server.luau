local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ServiceTypes = require("@game/ServerStorage/Types/ServiceTypes")
local SharedTypes = require("@self/SharedTypes")

local Registry = require("@self/Registry").ClaimWriteAccess()
local Services = Registry.Services

local SchemaResolver = require("@self/SchemaResolver")
local DependencyResolver = require("@self/DependencyResolver")
local LogMessage = require("@self/LogMessage")

local ServicesFolder = game:GetService("ServerScriptService").Services

LogMessage("Launching bootstrapper")

function LoadService(ServiceScript: ModuleScript, Schema: GreenTea.Type)
	local Service = require(ServiceScript)
	return Schema:assert(Service)
end

for _ = 1, 5 do
	task.wait()
end

local function ValidateModuleScript(ModuleScript: ModuleScript): SharedTypes.ModuleScriptValidationResult
	if (not ModuleScript:IsA("ModuleScript")) then 
		return { IsValid = false }
	end
	local ComponentName = string.match(ModuleScript.Name, "^(.+)" .. "Service" .."$")
	if (not ComponentName) then
		return { IsValid = false }
	end	

	local SchemaValidationResult = SchemaResolver.Resolve(ModuleScript)

	if (not SchemaValidationResult.IsValid) then
		return { IsValid = false }
	end

	return {
		IsValid = true,
		Validator = SchemaValidationResult.Validator
	}
end

-------------------
-- Load services --
-------------------

for _, ModuleScript: ModuleScript in (ServicesFolder:GetDescendants()) do
	local ValidationResult = ValidateModuleScript(ModuleScript)
	if (not ValidationResult.IsValid) then continue end

	local Success, Service = pcall(function()
		return LoadService(ModuleScript, ValidationResult.Validator)
	end)

	if (not Success) then
		LogMessage(Service, { ServiceScript = ModuleScript })
		continue
	end

	Services[ModuleScript.Name] = {
		ServiceScript = ModuleScript,
		Service = Service
	}
end

-------------------------------------------
-- Init services and inject dependencies --
-------------------------------------------

local function ResolveDependencies(Dependencies: {string}, ServiceScript: ModuleScript)
	if (not Dependencies or #Dependencies == 0) then
		return nil
	end

	local IsVaid = true
	local DependencyMap = {} :: ServiceTypes.Dependencies
	for _, Dependency in Dependencies do
		local DesiredService = DependencyResolver.Resolve(Dependency, ServiceScript)

		if (not DesiredService) then 
			IsVaid = false -- Not just returning nil so that all errors are logged instead of one a time (i hate when they do that)
			continue 
		end
		DependencyMap[Dependency] = DesiredService
	end
	if (not IsVaid) then
		return false
	end

	return DependencyMap
end

for _, ServiceEntry in Services do
	local Service = ServiceEntry.Service
	
	local DependencyMap = ResolveDependencies(Service.Dependencies, ServiceEntry.ServiceScript)
	task.spawn(function()
		if (DependencyMap == false) then
			return
		end
		
		if (DependencyMap) then
			Service.Init(DependencyMap)
		else
			Service.Init()
		end
		
		Service.Start()
	end)
end
