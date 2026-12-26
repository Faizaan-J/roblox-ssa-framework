local StringComparison = {}

function StringComparison.GetDistance(String1: string, String2: string): number
	String1 = string.lower(String1)
	String2 = string.lower(String2)

	local DistanceTable = {}

	for String1Index = 0, string.len(String1) do
		DistanceTable[String1Index] = {String1Index}
		DistanceTable[String1Index][0] = String1Index -- the algorithm uses 0 indexing but luau is 1 indexing so its like sissy baka
	end

	for String2Index = 0, string.len(String2) do
		DistanceTable[0][String2Index] = String2Index
	end

	for i = 1, string.len(String1) do
		for j = 1, string.len(String2) do
			local Cost = 0

			if (string.sub(String1, i, i) ~= string.sub(String2, j, j)) then
				Cost = 1
			end

			DistanceTable[i][j] = math.min(
				DistanceTable[i - 1][j] + 1,
				DistanceTable[i][j - 1] + 1,
				DistanceTable[i - 1][j - 1] + Cost
			)
		end
	end

	return DistanceTable[string.len(String1)][string.len(String2)]
end

function StringComparison.GetSimilarity(String1: string, String2: string): number
	local MaxLength = math.max(#String1, #String2)

	if (MaxLength == 0) then
		return 100
	end

	return (1 - StringComparison.GetDistance(String1, String2) / MaxLength) * 100
end

return StringComparison