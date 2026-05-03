--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DriftSystem = ReplicatedStorage:WaitForChild("DriftSystem")
local DriftConfig = require(DriftSystem:WaitForChild("DriftConfig"))
local Remotes = require(DriftSystem:WaitForChild("Remotes")).get()

type State = { total: number, lastBank: number }
local state: { [Player]: State } = {}

local function ensure(player: Player): State
	local s = state[player]
	if not s then
		s = { total = 0, lastBank = os.clock() }
		state[player] = s
	end
	return s
end

Remotes.BankDrift.OnServerEvent:Connect(function(player: Player, claimed: any)
	if typeof(claimed) ~= "number" or claimed ~= claimed or claimed < 0 then
		return
	end
	local s = ensure(player)
	local now = os.clock()
	local elapsed = math.max(now - s.lastBank, 0.05)
	s.lastBank = now

	local cap = DriftConfig.MaxPointsPerSecond * elapsed
	local awarded = math.min(claimed, cap)
	if awarded <= 0 then return end

	s.total += math.floor(awarded + 0.5)
	Remotes.ScoreUpdated:FireClient(player, s.total)
end)

Players.PlayerAdded:Connect(function(player: Player)
	ensure(player)
	Remotes.ScoreUpdated:FireClient(player, 0)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	state[player] = nil
end)

-- TODO: persist `state[player].total` via DataStoreService for cross-session score.
