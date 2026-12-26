function Assert<T>(Condition: T, Template: string?, ...: any)
	if (not Condition) then
		local Message = if Template then string.format(Template, ...) else "String template is missing or invalid"
		error(Message, 2)
	end
	return Condition
end

return Assert