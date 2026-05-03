--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DriftConfig = require(ReplicatedStorage:WaitForChild("DriftSystem"):WaitForChild("DriftConfig"))

local SmokeFX = {}
SmokeFX.__index = SmokeFX

export type SmokeFX = typeof(setmetatable({} :: {
	_emitters: { ParticleEmitter },
}, SmokeFX))

local function buildEmitter(part: BasePart): ParticleEmitter
	local attachment = Instance.new("Attachment")
	attachment.Name = "DriftSmokeAttachment"
	attachment.Parent = part

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "DriftSmoke"
	emitter.Color = ColorSequence.new(DriftConfig.SmokeColor)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, DriftConfig.SmokeSize),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(DriftConfig.SmokeLifetime * 0.7, DriftConfig.SmokeLifetime)
	emitter.Speed = NumberRange.new(2, 6)
	emitter.SpreadAngle = Vector2.new(20, 20)
	emitter.Rate = 0
	emitter.LightEmission = 0.05
	emitter.LightInfluence = 1
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-30, 30)
	emitter.Parent = attachment

	return emitter
end

function SmokeFX.new(wheels: { BasePart }): SmokeFX
	local emitters: { ParticleEmitter } = {}
	for _, wheel in wheels do
		table.insert(emitters, buildEmitter(wheel))
	end
	return setmetatable({ _emitters = emitters }, SmokeFX) :: any
end

function SmokeFX.setIntensity(self: SmokeFX, intensity: number)
	local rate = math.clamp(intensity, 0, 1) * DriftConfig.MaxSmokeRate
	for _, e in self._emitters do
		e.Rate = rate
	end
end

function SmokeFX.destroy(self: SmokeFX)
	for _, e in self._emitters do
		local attachment = e.Parent
		e:Destroy()
		if attachment and attachment:IsA("Attachment") and attachment.Name == "DriftSmokeAttachment" then
			attachment:Destroy()
		end
	end
	table.clear(self._emitters)
end

return SmokeFX
