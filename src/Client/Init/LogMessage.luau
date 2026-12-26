local Types = require("./SharedTypes")
function LogMessage(Message: string, ErrorPayload: { SystemScript: ModuleScript, Role: Types.Role }?)
	local IsError = ErrorPayload ~= nil

	local Stem = "Client Bootstrapper"
	local Method = print

	if IsError then
		Message = `Failed to load {ErrorPayload.Role} {ErrorPayload.SystemScript:GetFullName()} : {Message}`
		Stem = "Client Bootstrapper Error"
		Method = warn
	end

	Method(`[{Stem}] {Message}`)
end

return LogMessage