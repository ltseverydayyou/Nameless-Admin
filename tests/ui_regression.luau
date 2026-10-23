local rt = assert(shared.NAFullTest and shared.NAFullTest.runtime)
local M, U, G, S = rt.NAmanage, rt.NAUIMANAGER, rt.NAgui, rt.NAStuff
local mobile = (...) == "mobile"
local failures, passed = {}, 0
local function check(value, name)
	if value then passed += 1 else failures[#failures + 1] = name:gsub("[^ -~]", "?") end
end
local function near(a, b, tolerance) return math.abs(a - b) <= (tolerance or 1.5) end
local function tap(button)
	assert(button and button:IsA("GuiButton"), "Missing window button")
	firesignal(button.MouseButton1Down)
	task.wait(0.02)
	firesignal(button.MouseButton1Up)
end
local oldMobile, oldSafe, oldText = rt.IsOnMobile, S.CmdInputSafeMode, U.cmdInput.Text
local oldSuspend = S.cmdSearchSuspendUntil
local oldReduced = G.UIMotion.isReduced
G.UIMotion.isReduced = function() return false end
local windows = { U.SettingsFrame, U.commandsFrame, U.ExecutorFrame, U.NotepadFrame }
local visible = {}
for _, frame in windows do visible[frame] = frame.Visible end
if mobile then rt.IsOnMobile = true end
local run = NA_MCP.runSequence("settings;commands;executor;notepad")
local deadline = os.clock() + 20
while S.SettingsBuildRunning == true and os.clock() < deadline do task.wait(0.05) end
assert(S.SettingsBuildRunning ~= true, "Settings background build did not settle")
local oldTab = rt.TabManager.current
G.setTab(rt.NA_TABS.TAB_GENERAL, { user = true, forceMount = true })
task.wait(0.45)
local ok, err = xpcall(function()
	for _, frame in windows do frame.Visible = true end
	task.wait(0.35)
	check(run.ok, "NA MCP opens requested windows")
	for _, frame in windows do
		for _, name in { "Minimize", "Maximize", "Exit" } do check(frame:FindFirstChild(name, true) ~= nil, frame.Name.." "..name) end
		local rec = G.UIMotion.windows[frame]
		check(rec ~= nil, frame.Name.." shared entrance motion")
		check(rec and near(rec.scale.Scale, 1, 0.001), frame.Name.." entrance settles")
		if M.GetLogicalAbsoluteSize(frame).X < 420 then
			for _, name in { "Translate", "TranslateInput" } do
				local obj = frame.Topbar:FindFirstChild(name)
				if obj then check(not obj.Visible, frame.Name.." compact header "..name) end
			end
		end
	end
	U.commandsFrame.Visible = true
	U.ExecutorFrame.Visible = false
	U.NotepadFrame.Visible = false
	M.SettingsTabLayout.FitFrameToViewport()
	M.SettingsTabLayout.Apply()
	M.cmdResp(true)
	G.menu(U.SettingsFrame)
	U.SettingsFrame.Visible = true
	task.wait(0.35)
	for _, pair in { { U.SettingsList, U.SettingsPages, 4 }, { U.commandsList, U.commandsList.Parent, mobile and 5 or 5 } } do
		local target, parent, padding = pair[1], pair[2], pair[3]
		local rec = M.CustomScroll.frames[target]
		check(rec ~= nil, target.Name.." central scrollbar")
		local bar = rec.widgets.Y.bar
		local scale = M.GetUIScaleFactor(target)
		rec.Y.refresh()
		task.wait()
		local gap = parent.AbsolutePosition.X + parent.AbsoluteSize.X - bar.AbsolutePosition.X - bar.AbsoluteSize.X
		check(near(gap / scale, padding, 1.5), target.Name.." scrollbar uses one edge gutter")
		check(not bar.Visible or bar.AbsolutePosition.X >= target.AbsolutePosition.X + target.AbsoluteSize.X - 1, target.Name.." visible scrollbar outside content")
		check(bar.AbsolutePosition.Y >= parent.AbsolutePosition.Y - 1, target.Name.." scrollbar top inside pane")
		check(bar.AbsolutePosition.Y + bar.AbsoluteSize.Y <= parent.AbsolutePosition.Y + parent.AbsoluteSize.Y + 1, target.Name.." scrollbar bottom inside pane")
		check(target.ScrollBarThickness == 0, target.Name.." native scrollbar hidden")
		check(rec.size.X.Offset >= -10, target.Name.." no legacy scrollbar reservation")
	end
	for _, row in U.SettingsList:GetChildren() do
		if row.Name == "Button" and row:FindFirstChild("Interact") and row:FindFirstChild("Title") then
			check(row.Interact.Text == "", "Settings action clears template button text")
			check(row.Title.AbsoluteSize.X <= row.AbsoluteSize.X - 15, "Settings action title fits row")
			local indicator = row:FindFirstChild("ElementIndicator")
			if indicator and M.GetLogicalAbsoluteSize(row).X < 280 then check(not indicator.Visible, "Compact settings action hides type hint") end
		end
	end
	local names = {}
	for name, info in rt.TabManager.tabs do if info.page then names[#names + 1] = name end end
	local current = rt.TabManager.current
	for i = 1, 12 do G.setTab(names[(i % #names) + 1]); task.wait() end
	G.setTab(current)
	task.wait(0.15)
	local rec = M.CustomScroll.frames[U.SettingsList]
	check(rec.size.X.Offset == -8, "Settings width stays stable across tab unmounts")
	local viewport = S.NASCREENGUI.AbsoluteSize
	for _, frame in { U.SettingsFrame, U.commandsFrame } do
		local p, size = frame.AbsolutePosition, frame.AbsoluteSize
		check(size.X <= viewport.X + 1 and size.Y <= viewport.Y + 1, frame.Name.." fits viewport")
	end
	if not mobile then
		local frame = U.commandsFrame
		frame.Visible = true
		task.wait(0.32)
		local initial = frame.Size
		tap(frame:FindFirstChild("Minimize", true))
		task.wait(0.4)
		check(M.GetAttr(frame, "NAMenuMinimized") == true, "Commands minimizes")
		check(frame.Size.Y.Offset <= 45, "Commands minimizes to titlebar")
		tap(frame:FindFirstChild("Minimize", true))
		task.wait(0.4)
		check(M.GetAttr(frame, "NAMenuMinimized") ~= true, "Commands restores")
		check(frame.Size == initial, "Commands restores exact size")
		tap(frame:FindFirstChild("Maximize", true))
		task.wait(0.4)
		check(M.GetAttr(frame, "NAMenuMaximized") == true, "Commands maximizes")
		tap(frame:FindFirstChild("Maximize", true))
		task.wait(0.4)
		check(frame.Size == initial, "Commands maximized restore exact size")
		G.closeWindow(frame)
		task.wait(0.04)
		check(frame.Visible, "Window exit animates before hiding")
		task.wait(0.22)
		check(not frame.Visible, "Window exit completes")
		frame.Visible = true
		task.wait(0.03)
		G.closeWindow(frame)
		M.centerFrame(frame)
		task.wait(0.32)
		check(frame.Visible, "Reopen cancels pending close")
		check(near(G.UIMotion.windows[frame].scale.Scale, 1, 0.001), "Reopened window reaches full scale")
	end
	local fixture = Instance.new("Frame")
	fixture.Size = UDim2.fromOffset(20, 20)
	fixture.Parent = S.NASCREENGUI
	local stale = false
	G.tween(fixture, "Quint", "Out", 0.4, { BackgroundTransparency = 0.2 }, function() stale = true end)
	G.tween(fixture, "Quint", "Out", 0.15, { BackgroundTransparency = 0.5 })
	G.tween(fixture, "Quint", "Out", 0.08, { BackgroundTransparency = 0.8 })
	task.wait(0.2)
	check(near(fixture.BackgroundTransparency, 0.8, 0.001), "Newest conflicting tween owns property")
	check(not stale, "Cancelled tween callback does not run")
	check(G.UIMotion.active[fixture] == nil, "Completed tween bookkeeping clears")
	fixture:Destroy()
	M.SetCmdInputSafeMode(true, { save = false, notify = false })
	S.cmdSearchSuspendUntil = os.clock() + 60
	for i = 1, 60 do
		G.barSelect(0)
		M.CmdSoftInputStart()
		U.cmdInput.Text = i % 2 == 0 and "" or "test "..i
		M.CmdInputSetCursor(U.cmdInput, #U.cmdInput.Text + 1)
		task.wait()
		local label = S.cmdInputSoftTextLabel
		local expected = U.cmdInput.Text ~= "" and U.cmdInput.Text or U.cmdInput.PlaceholderText
		check(label and label.Text == expected, "Safe text stays current during suspended search "..i)
		check(U.cmdInput.TextTransparency == 1, "Native text hidden while soft overlay active "..i)
		G.barDeselect(0)
		check(not label.Visible and label.Text == "", "Blur clears overlay text "..i)
	end
	G.barSelect(0.12)
	G.barDeselect(0.12)
	G.barSelect(0.12)
	M.CmdSoftInputStart()
	U.cmdInput.Text = string.rep("long input ", 70)
	M.CmdInputSetCursor(U.cmdInput, #U.cmdInput.Text + 1)
	task.wait(0.25)
	check(S.cmdInputSoftTextLabel.Text == U.cmdInput.Text, "Rapid reopen retains current long text")
	check(S.cmdInputSoftScroll > 0, "Long input scrolls toward caret")
	local caret = S.cmdInputSoftCaretFrame
	local box = U.cmdInput
	check(caret.AbsolutePosition.X >= box.AbsolutePosition.X - 2 and caret.AbsolutePosition.X + caret.AbsoluteSize.X <= box.AbsolutePosition.X + box.AbsoluteSize.X + 2, "Long input caret remains inside input")
	local oldCaret = S.cmdInputSoftCaretFrame
	oldCaret:Destroy()
	M.CmdInputUpdateSoftVisual()
	task.wait()
	check(S.cmdInputSoftCaretFrame ~= oldCaret and S.cmdInputSoftCaretFrame.Parent == S.cmdInputSoftVisual, "Destroyed caret is repaired")
	local oldOverlay = S.cmdInputSoftOverlay
	oldOverlay:Destroy()
	M.CmdInputSyncVisual()
	task.wait()
	check(S.cmdInputSoftOverlay ~= oldOverlay and S.cmdInputSoftTextLabel.Text == box.Text, "Destroyed overlay rebuilds current text")
	box.TextTransparency = 0
	task.wait()
	check(box.TextTransparency == 1, "Soft input rejects competing native text visibility")
	M.SetCmdInputSafeMode(false, { save = false, notify = false })
	task.wait()
	check(not S.cmdInputSoftTextLabel.Visible, "Default input hides soft text")
	check(box.TextTransparency < 1, "Default input restores native text")
	G.barDeselect(0)
	if mobile then
		M.SetCmdInputSafeMode(true, { save = false, notify = false })
		G.barSelect(0)
		for i = 1, 16 do task.spawn(M.CmdSoftInputStart) end
		task.wait(0.3)
		local gui = S.cmdMobileKeyboardGui
		local count = 0
		if gui and gui.Parent then
			for _, obj in gui.Parent:GetChildren() do
				if obj:IsA("ScreenGui") and obj:GetAttribute("NACmdKeyboard") == true then count += 1 end
			end
		end
		check(count == 1, "Concurrent soft focus creates one mobile keyboard")
		check(gui and gui.Enabled and S.cmdMobileKeyboardFrame.Visible, "Mobile keyboard shows with soft focus")
		S.cmdInputForceDeselect = true
		G.barDeselect(0)
		task.wait(0.2)
		check(not gui.Enabled and not S.cmdMobileKeyboardFrame.Visible, "Blur hides every keyboard surface")
	end
	M.SetCmdInputSafeMode(oldSafe, { save = false, notify = false })
	U.cmdInput.Text = oldText
	for _, frame in windows do frame.Visible = visible[frame] end
end, debug.traceback)
if oldTab then G.setTab(oldTab, { forceMount = true }) end
rt.IsOnMobile = oldMobile
S.cmdSearchSuspendUntil = oldSuspend
G.UIMotion.isReduced = oldReduced
pcall(function()
	S.cmdInputForceDeselect = true
	G.barDeselect(0)
	M.CmdSoftInputStop()
	M.SetCmdInputSafeMode(oldSafe, { save = false, notify = false })
	U.cmdInput.Text = oldText
	for _, frame in windows do frame.Visible = visible[frame] end
end)
if not ok then failures[#failures + 1] = err end
local report = { suite = "ui"; mode = mobile and "mobile" or "desktop"; viewport = tostring(workspace.CurrentCamera.ViewportSize); passed = passed; failed = #failures; failures = failures; commands = { "settings", "commands", "executor", "notepad" }; nativeReducedMotion = oldReduced() }
shared.NAUIRegressionResults = report
return report
