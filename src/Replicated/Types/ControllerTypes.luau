local GreenTea = require("@game/ReplicatedStorage/Packages/greentea")
local Assert = require("@game/ReplicatedStorage/Shared/Utils/Assert")

local ControllerTypes = setmetatable({}, {
	__newindex = function(self, Key: string, Value: unknown)
		Assert(string.match(Key, "ControllerSchema$"), 'Invalid schema name %s: Schema must end with "ControllerSchema"', Key)
		Assert(GreenTea.isGreenTeaType(Value), "Invalid schema value %s: Value must be a GreenTea type", Value)
		rawset(self, Key, Value)
	end,
})

local DependencyMap = GreenTea.optional(GreenTea.table({
	[GreenTea.string()] = GreenTea.any(),
}))

export type Dependencies = typeof(DependencyMap)

local BaseTemplate = {
	Dependencies = GreenTea.optional(GreenTea.array(GreenTea.string())),
	Init = GreenTea.fn(GreenTea.args(DependencyMap), GreenTea.returns()),
	Start = GreenTea.fn(GreenTea.args(), GreenTea.returns()),
}

type BaseTemplateType = typeof(BaseTemplate)

function DefineController<T>(CustomMethods: T)
	local Merged = table.clone(BaseTemplate)

	if (type(CustomMethods) == "table") then
		for Key, Validator in CustomMethods do
			Merged[Key] = Validator
		end
	end

	local StrictSchema = {
		[GreenTea.any()] = GreenTea.never(),
	}

	for Key, Validator in Merged do
		StrictSchema[Key] = Validator
	end

	local Schema = GreenTea.build(GreenTea.table(StrictSchema))

	return (Schema :: any) :: typeof(Schema) & {
		_Type: BaseTemplateType & T
	}
end

ControllerTypes.BaseControllerSchema = DefineController({})
export type BaseController = typeof(ControllerTypes.BaseControllerSchema._Type)

return ControllerTypes
