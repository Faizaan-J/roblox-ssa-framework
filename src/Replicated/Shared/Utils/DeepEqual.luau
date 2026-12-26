function DeepEqual(FirstTable: {}, SecondTable: {}): boolean
	if (#FirstTable ~= #SecondTable) then
		return false
	end

	for Index, Value in ipairs(FirstTable) do
		if (SecondTable[Index] ~= Value) then
			return false
		end
	end

	return true
end

return DeepEqual