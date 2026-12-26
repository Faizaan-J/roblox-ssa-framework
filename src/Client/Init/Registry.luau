local Types = require("./SharedTypes")
local __Registry = {
	Controllers = {} :: {[string]: Types.ControllerEntry},
	Views = {} :: {[string]: Types.ViewEntry},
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

local ReadOnlyViews = MakeReadOnly(__Registry.Views)
local ReadOnlyControllers = MakeReadOnly(__Registry.Controllers)

local Registry = {}
local AccessClaimed = false

local Proxy = setmetatable({}, {
	__index = function(self, Key)
		return __Registry[Key]
	end,
})

function Registry.ClaimWriteAccess()
	if (AccessClaimed == false) then
		AccessClaimed = true
		return __Registry
	end
	
	error("Registry access is already claimed", 2)
end

return setmetatable(Registry, {
	__index = function(self, Key)
		if (Key == "Controllers") then
			return ReadOnlyControllers
		elseif (Key == "Views") then
			return ReadOnlyViews
		else
			return __Registry[Key]
		end
	end,
	__newindex = function(_, key)
		error(`Attempt to modify read-only Registry key "{tostring(key)}"`, 2)
	end,
	__metatable = "lyciab (locked)",
}) :: {
	Controllers: typeof(ReadOnlyControllers),
	Views: typeof(ReadOnlyViews),
	ClaimWriteAccess: () -> typeof(__Registry),
}