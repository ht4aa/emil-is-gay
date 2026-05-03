--!strict

local DriftConfig = require(script.Parent.DriftConfig)

local DriftMath = {}

export type Sample = {
	planarSpeed: number,
	slipDeg: number,
	vForward: number,
	vRight: number,
	isDrifting: boolean,
}

local function clamp(x: number, lo: number, hi: number): number
	if x < lo then return lo end
	if x > hi then return hi end
	return x
end

function DriftMath.sample(cf: CFrame, velocity: Vector3): Sample
	local fwd = cf.LookVector
	local right = cf.RightVector
	local vForward = velocity:Dot(fwd)
	local vRight = velocity:Dot(right)
	local planarSpeed = math.sqrt(vForward * vForward + vRight * vRight)
	local slipRad = math.atan2(math.abs(vRight), math.max(vForward, 0.01))
	local slipDeg = math.deg(slipRad)
	local isDrifting = vForward > 0
		and planarSpeed >= DriftConfig.MinDriftSpeed
		and slipDeg >= DriftConfig.MinDriftAngle
	return {
		planarSpeed = planarSpeed,
		slipDeg = slipDeg,
		vForward = vForward,
		vRight = vRight,
		isDrifting = isDrifting,
	}
end

function DriftMath.intensity(slipDeg: number): number
	local span = DriftConfig.PeakAngle - DriftConfig.MinDriftAngle
	if span <= 0 then return 1 end
	return clamp((slipDeg - DriftConfig.MinDriftAngle) / span, 0, 1)
end

function DriftMath.pointsPerSecond(slipDeg: number, planarSpeed: number): number
	local intensity = DriftMath.intensity(slipDeg)
	local speedMul = clamp(planarSpeed / DriftConfig.RefSpeed, 0.5, 2.0)
	return DriftConfig.BasePointsPerSec * intensity * speedMul
end

function DriftMath.steppedMultiplier(driftElapsed: number): number
	local steps = math.floor(driftElapsed / DriftConfig.MultInterval)
	local mult = 1.0 + steps * DriftConfig.MultStep
	return math.min(mult, DriftConfig.MultMax)
end

return DriftMath
