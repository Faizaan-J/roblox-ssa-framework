local Types = require("./SharedTypes")
local __Registry = {
	Services = {} :: {[string]: Types.ServiceEntry}	
}

local function MakeReadOnly(Target)
	return setmetatable({}, {
		__index = Target,
		__newindex = function(_, Key)
			error(`Attempt to modify read-only Registry key "{tostring(Key)}"`, 2)
		end,
		__iter = function()
			return next, Target
		end,
		__metatable = "lyciab (locked)",
	})
end

local ReadOnlyServices = MakeReadOnly(__Registry.Services)

local Registry = {}
local AccessClaimed = false

function Registry.ClaimWriteAccess()
	if (AccessClaimed == false) then
		AccessClaimed = true
		return __Registry
	end

	error("Registry access is already claimed", 2)
end

return setmetatable(Registry, {
	__index = function(self, Key)
		if (Key == "Services") then
			return ReadOnlyServices
		end
		return __Registry[Key]
	end,
	__newindex = function(_, key)
		error(`Attempt to modify read-only Registry key "{tostring(key)}"`, 2)
	end,
	__metatable = "lyciab (locked)",
}) :: {
	Services: typeof(ReadOnlyServices),
	ClaimWriteAccess: () -> typeof(__Registry),
}