function LogMessage(Message: string, ErrorPayload: { ServiceScript: ModuleScript }?)
	local IsError = ErrorPayload ~= nil

	local Stem = "Server Bootstrapper"
	local Method = print

	if (IsError) then
		Message = `Failed to load service {ErrorPayload.ServiceScript:GetFullName()} : {Message}`
		Stem = "Server Bootstrapper Error"

		Method = warn
	end

	Method(`[{Stem}] {Message}`)
end

return LogMessage
