local HTTPService = game:GetService("HttpService")

local Backup = require("./GenerateInheritedMethods/Backup")

local function GetMethodNames()
	local Success, API_KEY = pcall(function()
		return HTTPService:GetSecret("RAWBLOCK_API_REFLECTION_KEY")
	end)

	if (not Success) then
		return Backup
	end

	local RequestSuccess, Response = pcall(function()		
		return HTTPService:RequestAsync({
			Url = "https://rawblock-api-reflection.vercel.app/api/model-instance",
			Method = "GET",
			Headers = {
				authorization = API_KEY:AddPrefix("Bearer "),
			}
		})
	end)
	
	if (not RequestSuccess) then
		return Backup
	end

	if (not Response.Success) then
		return Backup
	end

	return HTTPService:JSONDecode(Response.Body).body
end

local MethodNames = GetMethodNames()

return function(GetModel)
	local Methods = {}

	for _, Name in MethodNames do
		Methods[Name] = function(_, ...)
			local Model = GetModel()
			return Model[Name](Model, ...)
		end
	end

	return Methods
end