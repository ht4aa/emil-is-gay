--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local function getOrCreate(parent: Instance, name: string, className: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing then return existing end
	if RunService:IsServer() then
		local inst = Instance.new(className)
		inst.Name = name
		inst.Parent = parent
		return inst
	end
	return parent:WaitForChild(name)
end

function Remotes.get(): { BankDrift: RemoteEvent, ScoreUpdated: RemoteEvent }
	local folder = getOrCreate(ReplicatedStorage, "DriftRemotes", "Folder")
	return {
		BankDrift = getOrCreate(folder, "BankDrift", "RemoteEvent") :: RemoteEvent,
		ScoreUpdated = getOrCreate(folder, "ScoreUpdated", "RemoteEvent") :: RemoteEvent,
	}
end

return Remotes
