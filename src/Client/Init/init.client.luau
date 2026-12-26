local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local ControllerTypes = require("@game/ReplicatedStorage/Types/ControllerTypes")
local ViewTypes = require("@game/ReplicatedStorage/Types/ViewTypes")
local SharedTypes = require("@self/SharedTypes")

local Registry = require("@self/Registry").ClaimWriteAccess()
local Controllers = Registry.Controllers
local Views = Registry.Views

local SchemaResolver = require("@self/SchemaResolver")
local DependencyResolver = require("@self/DependencyResolver")
local LogMessage = require("@self/LogMessage")

local Player = game.Players.LocalPlayer
local PlayerGui = Player.PlayerGui

local ClientFolder = game:GetService("ReplicatedStorage"):WaitForChild("Client")
local ControllersFolder = ClientFolder:WaitForChild("Controllers")
local ViewsFolder = ClientFolder:WaitForChild("Views")

LogMessage("Launching bootstrapper...")

local function LoadController(ControllerScript: ModuleScript, Schema: GreenTea.Type)
	local Controller = require(ControllerScript)
	return Schema:assert(Controller)
end

local function LoadView(ViewScript: ModuleScript, Schema: GreenTea.Type)
	local View = require(ViewScript)
	return Schema:assert(View)
end

for _ = 1, 5 do
	task.wait()
end

local function ValidateModuleScript(ModuleScript: ModuleScript, Role: SharedTypes.Role): SharedTypes.ModuleScriptValidationResult
	if (not ModuleScript:IsA("ModuleScript")) then 
		return { IsValid = false }
	end
	local ComponentName = string.match(ModuleScript.Name, "^(.+)" .. Role .."$")
	if (not ComponentName) then
		return { IsValid = false }
	end	
	
	local SchemaValidationResult = SchemaResolver.Resolve(ModuleScript, Role)
	
	if (not SchemaValidationResult.IsValid) then
		return { IsValid = false }
	end
	
	return {
		IsValid = true,
		Role = Role,
		Validator = SchemaValidationResult.Validator
	}
end

--------------------------------
-- Load controllers and views --
--------------------------------

for _, ModuleScript: ModuleScript in (ControllersFolder:GetDescendants()) do
	local ValidationResult = ValidateModuleScript(ModuleScript, "Controller")
	if (not ValidationResult.IsValid) then continue end
	
	local Success, Controller = pcall(function()
		return LoadController(ModuleScript, ValidationResult.Validator)
	end)
	
	if (not Success) then
		LogMessage(Controller, { SystemScript = ModuleScript, Role = "Controller" })
		continue
	end
	
	Controllers[ModuleScript.Name] = {
		SystemScript = ModuleScript,
		Controller = Controller
	}
end

for _, ModuleScript: ModuleScript in (ViewsFolder:GetDescendants()) do
	local ValidationResult = ValidateModuleScript(ModuleScript, "View")
	if (not ValidationResult.IsValid) then continue end
	 
	local Success, View = pcall(function()
		return LoadView(ModuleScript, ValidationResult.Validator)
	end)
	
	if (not Success) then
		LogMessage(View, { SystemScript = ModuleScript, Role = "View" })
		continue
	end
	
	Views[ModuleScript.Name] = {
		SystemScript = ModuleScript,
		View = View
	}
end

------------------------------------------------------
-- Init controllers + views and inject dependencies --
------------------------------------------------------

local function ResolveDependencies(Dependencies: {string}, SystemScript: ModuleScript, Role: SharedTypes.Role)
	if (not Dependencies or #Dependencies == 0) then
		return nil
	end
	
	local IsVaid = true
	local DependencyMap = {} :: ControllerTypes.Dependencies
	for _, Dependency in Dependencies do
		local DesiredController = DependencyResolver.Resolve(Dependency, Role, SystemScript)
		
		if (not DesiredController) then 
			IsVaid = false -- Not just returning nil so that all errors are logged instead of one a time (i hate when they do that)
			continue 
		end
		DependencyMap[Dependency] = DesiredController
	end
	if (not IsVaid) then
		return false
	end
	
	return DependencyMap
end

for _, ControllerEntry in Controllers do
	local Controller = ControllerEntry.Controller

	local DependencyMap = ResolveDependencies(Controller.Dependencies, ControllerEntry.SystemScript, "Controller")
	task.spawn(function()
		if (DependencyMap == false) then
			return
		end
		
		if (DependencyMap) then
			Controller.Init(DependencyMap)
		else
			Controller.Init()
		end

		Controller.Start()
	end)
end

for _, ViewEntry in Views do
	local View = ViewEntry.View

	local DependencyMap = ResolveDependencies(View.Dependencies, ViewEntry.SystemScript, "View")
	task.spawn(function()
		if (DependencyMap) then
			View.Init(DependencyMap)
		else
			View.Init()
		end

		View.Hydrate()
	end)
end

--------------------------------------------------
-- Initial sync between server and client state --
--------------------------------------------------

local ReplicatedState = require("@game/ReplicatedStorage/Shared/Utils/ReplicatedState")
ReplicatedState.RequestInitialDeepSync()
