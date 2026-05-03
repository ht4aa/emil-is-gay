--!strict

local DriftHUD = {}
DriftHUD.__index = DriftHUD

export type DriftHUD = typeof(setmetatable({} :: {
	_gui: ScreenGui,
	_pendingLabel: TextLabel,
	_multLabel: TextLabel,
	_callout: TextLabel,
	_totalLabel: TextLabel,
	_calloutAlpha: number,
}, DriftHUD))

local function makeLabel(parent: Instance, name: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.2
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextScaled = true
	label.Parent = parent
	return label
end

function DriftHUD.new(playerGui: PlayerGui): DriftHUD
	local gui = Instance.new("ScreenGui")
	gui.Name = "DriftHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui

	local pending = makeLabel(gui, "Pending")
	pending.Size = UDim2.fromScale(0.4, 0.08)
	pending.Position = UDim2.fromScale(0.3, 0.78)
	pending.TextXAlignment = Enum.TextXAlignment.Center
	pending.Text = ""

	local mult = makeLabel(gui, "Multiplier")
	mult.Size = UDim2.fromScale(0.2, 0.05)
	mult.Position = UDim2.fromScale(0.4, 0.86)
	mult.TextColor3 = Color3.fromRGB(255, 200, 80)
	mult.TextXAlignment = Enum.TextXAlignment.Center
	mult.Text = ""

	local callout = makeLabel(gui, "Callout")
	callout.Size = UDim2.fromScale(0.3, 0.06)
	callout.Position = UDim2.fromScale(0.35, 0.7)
	callout.TextColor3 = Color3.fromRGB(255, 80, 80)
	callout.TextXAlignment = Enum.TextXAlignment.Center
	callout.TextTransparency = 1
	callout.TextStrokeTransparency = 1
	callout.Text = "DRIFT!"

	local total = makeLabel(gui, "Total")
	total.Size = UDim2.fromScale(0.2, 0.04)
	total.Position = UDim2.fromScale(0.78, 0.02)
	total.TextXAlignment = Enum.TextXAlignment.Right
	total.Text = "Total: 0"

	return setmetatable({
		_gui = gui,
		_pendingLabel = pending,
		_multLabel = mult,
		_callout = callout,
		_totalLabel = total,
		_calloutAlpha = 0,
	}, DriftHUD) :: any
end

function DriftHUD.update(self: DriftHUD, dt: number, isDrifting: boolean, pending: number, multiplier: number)
	local target = isDrifting and 1 or 0
	self._calloutAlpha += (target - self._calloutAlpha) * math.min(dt * 8, 1)
	local hidden = self._calloutAlpha < 0.02

	self._callout.TextTransparency = 1 - self._calloutAlpha
	self._callout.TextStrokeTransparency = 1 - self._calloutAlpha * 0.8

	if pending > 0 then
		self._pendingLabel.Text = string.format("%d", math.floor(pending + 0.5))
		self._multLabel.Text = string.format("x%.1f", multiplier)
	elseif hidden then
		self._pendingLabel.Text = ""
		self._multLabel.Text = ""
	end
end

function DriftHUD.setTotal(self: DriftHUD, total: number)
	self._totalLabel.Text = string.format("Total: %d", total)
end

function DriftHUD.destroy(self: DriftHUD)
	self._gui:Destroy()
end

return DriftHUD
