--!strict

local DriftConfig = require(script:WaitForChild("DriftConfig"))
local DriftMath = require(script:WaitForChild("DriftMath"))
local Remotes = require(script:WaitForChild("Remotes"))

return {
	Config = DriftConfig,
	Math = DriftMath,
	Remotes = Remotes,
}
