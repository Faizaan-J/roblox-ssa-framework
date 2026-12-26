-- for use in singleplayer games
local RunService = game:GetService("RunService")

local Players = game.Players

if (RunService:IsClient()) then
	return Players.LocalPlayer -- for parity with Character module
end

local Player = Players:GetPlayers()[1]

if (not Player) then
	Players.PlayerAdded:Wait()
	Player = Players:GetPlayers()[1]
end

return Player :: Player