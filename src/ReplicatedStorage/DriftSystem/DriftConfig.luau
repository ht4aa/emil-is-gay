--!strict

local DriftConfig = {
	MinDriftSpeed = 30,
	MinDriftAngle = 12,
	PeakAngle = 55,

	RefSpeed = 80,
	BasePointsPerSec = 60,

	MultStep = 0.5,
	MultInterval = 1.5,
	MultMax = 5.0,
	ChainWindow = 1.5,

	CrashDecel = 250,

	MaxSmokeRate = 80,
	SmokeColor = Color3.fromRGB(220, 220, 220),
	SmokeLifetime = 1.4,
	SmokeSize = 4,

	MaxPointsPerSecond = 1500,
}

return DriftConfig
