--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DriftSystem = ReplicatedStorage:WaitForChild("DriftSystem")
local DriftConfig = require(DriftSystem:WaitForChild("DriftConfig"))
local DriftMath = require(DriftSystem:WaitForChild("DriftMath"))
local Remotes = require(DriftSystem:WaitForChild("Remotes")).get()

local SmokeFX = require(script.Parent:WaitForChild("SmokeFX"))
local DriftHUD = require(script.Parent:WaitForChild("DriftHUD"))

local DriftController = {}
DriftController.__index = DriftController

export type DriftController = typeof(setmetatable({} :: {
	_car: Model,
	_root: BasePart,
	_seat: VehicleSeat,
	_smoke: SmokeFX.SmokeFX,
	_hud: DriftHUD.DriftHUD,
	_conn: RBXScriptConnection?,
	_touchConn: RBXScriptConnection?,
	_scoreConn: RBXScriptConnection?,
	_pending: number,
	_driftElapsed: number,
	_chainTimer: number,
	_lastVel: Vector3,
	_crashFlag: boolean,
	_active: boolean,
}, DriftController))

local function findRearWheels(car: Model, seat: VehicleSeat): { BasePart }
	local wheels: { BasePart } = {}
	local wheelsFolder = car:FindFirstChild("Wheels")
	if wheelsFolder then
		local rl = wheelsFolder:FindFirstChild("RL")
		local rr = wheelsFolder:FindFirstChild("RR")
		if rl and rl:IsA("BasePart") then table.insert(wheels, rl) end
		if rr and rr:IsA("BasePart") then table.insert(wheels, rr) end
		if #wheels >= 2 then return wheels end
	end

	local seatCF = seat.CFrame
	local candidates: { { part: BasePart, behind: number } } = {}
	for _, descendant in car:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= seat then
			local lower = descendant.Name:lower()
			local looksLikeWheel = lower:find("wheel") or lower:find("tire") or lower:find("tyre")
			if not looksLikeWheel and descendant:IsA("Part") then
				looksLikeWheel = descendant.Shape == Enum.PartType.Cylinder
			end
			if looksLikeWheel then
				local local_ = seatCF:PointToObjectSpace(descendant.Position)
				if local_.Z > 0 then
					table.insert(candidates, { part = descendant, behind = local_.Z })
				end
			end
		end
	end
	table.sort(candidates, function(a, b) return a.behind > b.behind end)
	for i = 1, math.min(2, #candidates) do
		table.insert(wheels, candidates[i].part)
	end
	return wheels
end

function DriftController.new(player: Player, car: Model, seat: VehicleSeat): DriftController?
	local root = car.PrimaryPart or seat
	if not root or not root:IsA("BasePart") then
		return nil
	end

	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return nil end

	local wheels = findRearWheels(car, seat)
	local self = setmetatable({
		_car = car,
		_root = root,
		_seat = seat,
		_smoke = SmokeFX.new(wheels),
		_hud = DriftHUD.new(playerGui),
		_conn = nil,
		_touchConn = nil,
		_scoreConn = nil,
		_pending = 0,
		_driftElapsed = 0,
		_chainTimer = 0,
		_lastVel = root.AssemblyLinearVelocity,
		_crashFlag = false,
		_active = true,
	}, DriftController) :: DriftController

	self._touchConn = root.Touched:Connect(function(hit)
		if not self._active then return end
		if hit:IsDescendantOf(car) then return end
		local character = player.Character
		if character and hit:IsDescendantOf(character) then return end
		local accel = (root.AssemblyLinearVelocity - self._lastVel).Magnitude
		if accel >= DriftConfig.CrashDecel * (1/60) then
			self._crashFlag = true
		end
	end)

	self._scoreConn = Remotes.ScoreUpdated.OnClientEvent:Connect(function(total)
		if self._active then
			self._hud:setTotal(total)
		end
	end)

	self._conn = RunService.RenderStepped:Connect(function(dt)
		self:_step(dt)
	end)

	return self
end

function DriftController._step(self: DriftController, dt: number)
	if not self._active then return end
	if not self._root.Parent then
		self:destroy()
		return
	end

	local velocity = self._root.AssemblyLinearVelocity
	local sample = DriftMath.sample(self._root.CFrame, velocity)
	self._lastVel = velocity

	if self._crashFlag then
		self._pending = 0
		self._driftElapsed = 0
		self._chainTimer = 0
		self._crashFlag = false
		self._smoke:setIntensity(0)
		self._hud:update(dt, false, 0, 1)
		return
	end

	if sample.isDrifting then
		self._driftElapsed += dt
		self._chainTimer = DriftConfig.ChainWindow
		local mult = DriftMath.steppedMultiplier(self._driftElapsed)
		local pps = DriftMath.pointsPerSecond(sample.slipDeg, sample.planarSpeed)
		self._pending += pps * dt * mult
		self._smoke:setIntensity(DriftMath.intensity(sample.slipDeg))
		self._hud:update(dt, true, self._pending, mult)
	else
		self._smoke:setIntensity(0)
		if self._chainTimer > 0 then
			self._chainTimer -= dt
			local mult = DriftMath.steppedMultiplier(self._driftElapsed)
			self._hud:update(dt, false, self._pending, mult)
			if self._chainTimer <= 0 then
				self:_bank()
			end
		else
			self._hud:update(dt, false, 0, 1)
		end
	end
end

function DriftController._bank(self: DriftController)
	if self._pending > 0 then
		Remotes.BankDrift:FireServer(self._pending)
	end
	self._pending = 0
	self._driftElapsed = 0
	self._chainTimer = 0
end

function DriftController.destroy(self: DriftController)
	if not self._active then return end
	self._active = false
	if self._pending > 0 then
		Remotes.BankDrift:FireServer(self._pending)
	end
	if self._conn then self._conn:Disconnect() end
	if self._touchConn then self._touchConn:Disconnect() end
	if self._scoreConn then self._scoreConn:Disconnect() end
	self._smoke:destroy()
	self._hud:destroy()
end

return DriftController
