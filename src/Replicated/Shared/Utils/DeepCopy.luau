function DeepCopy<T>(Table: T): T
	if (typeof(Table) ~= "table") then
		return Table
	end

	local Copy = {}
	for Key, Value in Table do
		Copy[Key] = DeepCopy(Value)
	end
	return (Copy :: any) :: T
end

return DeepCopy