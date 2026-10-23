local rt = assert(shared.NAFullTest and shared.NAFullTest.runtime)
local M, G, S = rt.NAmanage, rt.NAgui, rt.NAStuff
local passed, failures = 0, {}
local function check(value, name) if value then passed += 1 else failures[#failures + 1] = name end end
local panel = Instance.new("Frame")
panel.Name = "NA_ScrollRegression"
panel.Size = UDim2.fromOffset(220, 150)
panel.BackgroundTransparency = 1
panel.Parent = S.NASCREENGUI
local target = Instance.new("ScrollingFrame")
target.Position = UDim2.fromOffset(8, 8)
target.Size = UDim2.new(1, -16, 1, -16)
target.CanvasSize = UDim2.fromOffset(800, 700)
target.ScrollingDirection = Enum.ScrollingDirection.XY
target.Parent = panel
local original = target.Size
local oldMobile = rt.IsOnMobile
rt.IsOnMobile = true
local inputService = game:GetService("UserInputService")
local ok, err = xpcall(function()
	task.wait(0.1)
	local rec = assert(M.CustomScroll.frames[target], "Scrollbar fixture was not discovered")
	for _, axis in { "X", "Y" } do
		local ctrl, w = rec[axis], rec.widgets[axis]
		check(w.bar.Visible, axis.." overflow rail visible")
		check((axis == "X" and w.bar.AbsoluteSize.Y or w.bar.AbsoluteSize.X) >= 16, axis.." mobile rail size")
		local function point(obj)
			local pos = obj.AbsolutePosition + obj.AbsoluteSize * 0.5
			return Vector3.new(pos.X, pos.Y, 0)
		end
		for _, kind in { Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch } do
			ctrl.scrollTo(0)
			task.wait()
			local input = { UserInputType = kind; Position = point(w.downButton) }
			firesignal(w.downButton.InputBegan, input)
			task.wait(0.03)
			firesignal(inputService.InputEnded, input)
			check(ctrl.getPosition(target) > 0, axis.." arrow "..kind.Name)
			check(ctrl._arrowHold == nil, axis.." arrow release "..kind.Name)
			ctrl.scrollTo(0)
			task.wait()
			input = { UserInputType = kind; Position = point(w.thumb) }
			firesignal(w.thumb.InputBegan, input)
			task.wait()
			local finish = w.track.AbsolutePosition + w.track.AbsoluteSize + Vector2.new(4, 4)
			if kind == Enum.UserInputType.Touch then
				input.Position = Vector3.new(finish.X, finish.Y, 0)
				firesignal(inputService.InputChanged, input)
			else
				firesignal(inputService.InputChanged, { UserInputType = Enum.UserInputType.MouseMovement; Position = Vector3.new(finish.X, finish.Y, 0) })
			end
			task.wait()
			firesignal(inputService.InputEnded, input)
			check(math.abs(ctrl.getPosition(target) - ctrl.getMaxPosition(target)) <= 1.5, axis.." thumb reaches end "..kind.Name)
			check(ctrl._thumbDrag == nil, axis.." thumb release "..kind.Name)
		end
	end
	for i = 1, 10 do
		target.Parent = nil
		task.wait()
		check(target.Size == original, "Detached size restored "..i)
		target.Parent = panel
		task.wait()
		check(M.CustomScroll.frames[target].size == original, "Remount keeps original size "..i)
	end
	local scale = Instance.new("UIScale", panel)
	scale.Scale = 0.75
	task.wait(0.1)
	rec = M.CustomScroll.frames[target]
	local bar = rec.widgets.Y.bar
	check(bar.AbsolutePosition.X >= target.AbsolutePosition.X + target.AbsoluteSize.X - 1, "Scaled rail stays outside viewport")
	target.CanvasSize = UDim2.fromOffset(0, 0)
	task.wait(0.1)
	check(not rec.widgets.X.bar.Visible and not rec.widgets.Y.bar.Visible, "Rails hide without overflow")
	check(target.Size == original, "No-overflow viewport uses original size")
end, debug.traceback)
rt.IsOnMobile = oldMobile
panel:Destroy()
if not ok then failures[#failures + 1] = err end
local report = { suite = "scrollbars"; viewport = tostring(workspace.CurrentCamera.ViewportSize); passed = passed; failed = #failures; failures = failures; input = "mouse and simulated touch" }
shared.NAScrollRegressionResults = report
return report
