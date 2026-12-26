local Player = require("./Player")

local State = {
	Model = Player.Character or Player.CharacterAdded:Wait(),
}

local GenerateMethods = require("@self/GenerateInheritedMethods")
local Methods = GenerateMethods(function()
	return State.Model
end)

Player.CharacterAdded:Connect(function(NewCharacter)
	State.Model = NewCharacter
	
	Methods = GenerateMethods(function()
		return State.Model
	end)
end)


return setmetatable({}, {
	__index = function(_, Key)
		local Model = State.Model
		if not Model then
			return nil
		end

		if (Methods[Key]) then
			return Methods[Key]
		end

		local Success, Value = pcall(function()
			return Model[Key]
		end)

		if (Success) then
			return Value
		end
		
		if (Key == "GetActualModel") then
			return function()
				return Model
			end
		end

		return Model:FindFirstChild(Key)
	end,

	__newindex = function()
		error("Character module is read-only.")
	end,
}) :: Model & {GetActualModel: () -> Model}
