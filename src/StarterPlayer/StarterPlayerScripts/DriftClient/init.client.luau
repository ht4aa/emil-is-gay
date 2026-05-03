--!strict

local Players = game:GetService("Players")

local DriftController = require(script:WaitForChild("DriftController"))

local player = Players.LocalPlayer

local function isAChassis(car: Instance): boolean
	if not car:IsA("Model") then return false end
	local tune = car:FindFirstChild("A-Chassis Tune", true)
	if not tune or not tune:IsA("ModuleScript") then return false end
	local values = car:FindFirstChild("Values", true)
	return values ~= nil and values:IsA("Folder")
end

local function findCarFromSeat(seat: BasePart): Model?
	local current: Instance? = seat.Parent
	while current do
		if current:IsA("Model") and isAChassis(current) then
			return current
		end
		current = current.Parent
	end
	return nil
end

local active: DriftController.DriftController? = nil

local function detach()
	if active then
		active:destroy()
		active = nil
	end
end

local function onSeated(active_: boolean, seatPart: BasePart?)
	if not active_ or not seatPart or not seatPart:IsA("VehicleSeat") then
		detach()
		return
	end
	local vehicleSeat = seatPart :: VehicleSeat
	local car = findCarFromSeat(vehicleSeat)
	if not car then
		detach()
		return
	end
	detach()
	active = DriftController.new(player, car, vehicleSeat)
end

local function bind(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.Seated:Connect(onSeated)
	if humanoid.SeatPart and humanoid.SeatPart:IsA("VehicleSeat") then
		onSeated(true, humanoid.SeatPart)
	end
end

if player.Character then
	bind(player.Character)
end
player.CharacterAdded:Connect(bind)
player.CharacterRemoving:Connect(detach)
