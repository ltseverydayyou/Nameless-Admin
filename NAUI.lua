local G2L = {};
G2L.__assetDownloads = {};
local function getImageAsset(fileName, fallback)
	if type(getcustomasset) ~= "function" then
		return fallback;
	end;
	local assetsRoot = "Nameless-Admin";
	local assetsFolder = assetsRoot .. "/Assets";
	local assetPath = assetsFolder .. "/" .. fileName;
	local assetUrl = "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAimages/" .. fileName;
	local function safeCall(fn, ...)
		if type(fn) ~= "function" then
			return nil;
		end;
		local ok, result = pcall(fn, ...);
		if ok then
			return result;
		end;
		return nil;
	end;
	if type(isfolder) == "function" and type(makefolder) == "function" then
		if not safeCall(isfolder, assetsRoot) then
			safeCall(makefolder, assetsRoot);
		end;
		if not safeCall(isfolder, assetsFolder) then
			safeCall(makefolder, assetsFolder);
		end;
	end;
	local hasFile = type(isfile) == "function" and safeCall(isfile, assetPath);
	if not hasFile then
		if type(writefile) == "function" and not G2L.__assetDownloads[assetPath] and type(task) == "table" and type(task.spawn) == "function" then
			G2L.__assetDownloads[assetPath] = true;
			task.spawn(function()
				local ok, data = pcall(function()
					return game:HttpGet(assetUrl);
				end);
				if ok and type(data) == "string" and data ~= "" then
					safeCall(writefile, assetPath, data);
				end;
				G2L.__assetDownloads[assetPath] = nil;
			end);
		end;
		return fallback;
	end;
	local customAsset = safeCall(getcustomasset, assetPath);
	if customAsset then
		return customAsset;
	end;
	return fallback;
end;
G2L["1"] = Instance.new("ScreenGui");
G2L["1"].Name = "AdminUI";
G2L["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
G2L["2"] = Instance.new("Frame", G2L["1"]);
G2L["2"].BorderSizePixel = 0;
G2L["2"].BackgroundColor3 = Color3.fromRGB(14, 15, 20);
G2L["2"].Size = UDim2.new(0, 600, 0, 400);
G2L["2"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["2"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["2"].Name = "ChatLogs";
G2L["2"].Visible = false;
G2L["2"].BackgroundTransparency = 0.05;
G2L["2"].ClipsDescendants = true;
G2L["chat_size_constraint"] = Instance.new("UISizeConstraint", G2L["2"]);
G2L["chat_size_constraint"].MinSize = Vector2.new(300, 260);
G2L["3"] = Instance.new("Frame", G2L["2"]);
G2L["3"].BorderSizePixel = 0;
G2L["3"].BackgroundColor3 = Color3.fromRGB(18, 19, 25);
G2L["3"].AnchorPoint = Vector2.new(0.5, 1);
G2L["3"].ClipsDescendants = true;
G2L["3"].Size = UDim2.new(1, -20, 1, -98);
G2L["3"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["3"].Name = "Container";
G2L["3"].BackgroundTransparency = 1;
G2L["4"] = Instance.new("ScrollingFrame", G2L["3"]);
G2L["4"].BorderSizePixel = 0;
G2L["4"].Name = "Logs";
G2L["4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["4"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["4"].Size = UDim2.new(1, -20, 1, -16);
G2L["4"].ScrollBarImageColor3 = Color3.fromRGB(106, 109, 124);
G2L["4"].Position = UDim2.new(0.5, -4, 0.5, 0);
G2L["4"].ScrollBarThickness = 0;
G2L["4"].ScrollBarImageTransparency = 1;
G2L["4"].BackgroundTransparency = 1;
G2L["5"] = Instance.new("UIListLayout", G2L["4"]);
G2L["5"].Padding = UDim.new(0, 8);
G2L["5"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["6"] = Instance.new("TextLabel", G2L["4"]);
G2L["6"].TextWrapped = true;
G2L["6"].TextSize = 16;
G2L["6"].TextScaled = true;
G2L["6"].BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L["6"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["6"].TextColor3 = Color3.fromRGB(226, 228, 238);
G2L["6"].BackgroundTransparency = 0.2;
G2L["6"].RichText = true;
G2L["6"].Size = UDim2.new(1, -12, 0, 30);
G2L["6"].Text = "[Roblox]: Hello, World!";
G2L["7"] = Instance.new("UICorner", G2L["6"]);
G2L["7"].CornerRadius = UDim.new(0, 4);
G2L["8"] = Instance.new("Frame", G2L["2"]);
G2L["8"].BorderSizePixel = 0;
G2L["8"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["8"].Size = UDim2.new(1, 0, 0, 76);
G2L["8"].Name = "Topbar";
G2L["chat_header_accent"] = Instance.new("Frame", G2L["8"]);
G2L["chat_header_accent"].Name = "HeaderAccent";
G2L["chat_header_accent"].BorderSizePixel = 0;
G2L["chat_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["chat_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["chat_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["chat_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["chat_header_accent_corner"] = Instance.new("UICorner", G2L["chat_header_accent"]);
G2L["chat_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["chat_header_divider"] = Instance.new("Frame", G2L["8"]);
G2L["chat_header_divider"].Name = "HeaderDivider";
G2L["chat_header_divider"].BorderSizePixel = 0;
G2L["chat_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["chat_header_divider"].BackgroundTransparency = 0.9;
G2L["chat_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["chat_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["8"].BackgroundTransparency = 0.1;
G2L["9"] = Instance.new("TextLabel", G2L["8"]);
G2L["9"].BorderSizePixel = 0;
G2L["9"].TextSize = 20;
G2L["9"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["9"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["9"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["9"].BackgroundTransparency = 1;
G2L["9"].AnchorPoint = Vector2.new(0.5, 0);
G2L["9"].Size = UDim2.new(1, -150, 0, 34);
G2L["9"].Text = "Chat Logs";
G2L["9"].Name = "Title";
G2L["9"].Position = UDim2.new(0.5, 0, 0, 3);
G2L.a = Instance.new("UIGradient", G2L["8"]);
G2L.a.Rotation = 90;
G2L.a.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L.b = Instance.new("UICorner", G2L["8"]);
G2L.b.CornerRadius = UDim.new(0, 10);
G2L.c = Instance.new("TextButton", G2L["8"]);
G2L.c.BorderSizePixel = 0;
G2L.c.TextSize = 14;
G2L.c.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.c.BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L.c.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.c.AnchorPoint = Vector2.new(0, 0.5);
G2L.c.BackgroundTransparency = 0.12;
G2L.c.Size = UDim2.new(0, 82, 0, 28);
G2L.c.Text = "Translate";
G2L.c.Name = "Translate";
G2L.c.Position = UDim2.new(0, 66, 0, 56);
G2L.d = Instance.new("UICorner", G2L.c);
G2L.d.CornerRadius = UDim.new(0, 5);
G2L.e = Instance.new("UIStroke", G2L.c);
G2L.e.Thickness = 1;
G2L.e.Color = Color3.fromRGB(155, 100, 255);
G2L.e.Transparency = 0.38;
G2L.e.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f = Instance.new("TextBox", G2L["8"]);
G2L.f.Name = "TranslateInput";
G2L.f.BorderSizePixel = 0;
G2L.f.TextSize = 14;
G2L.f.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.f.BackgroundColor3 = Color3.fromRGB(29, 30, 39);
G2L.f.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.f.AnchorPoint = Vector2.new(0, 0.5);
G2L.f.PlaceholderText = "Lang";
G2L.f.Size = UDim2.new(0, 48, 0, 28);
G2L.f.Position = UDim2.new(0, 10, 0, 56);
G2L.f.Text = "EN";
G2L["10"] = Instance.new("UICorner", G2L.f);
G2L["10"].CornerRadius = UDim.new(0, 5);
G2L["11"] = Instance.new("UIStroke", G2L.f);
G2L["11"].Thickness = 1;
G2L["11"].Color = Color3.fromRGB(155, 100, 255);
G2L["11"].Transparency = 0.38;
G2L["11"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["12"] = Instance.new("TextButton", G2L["8"]);
G2L["12"].BorderSizePixel = 0;
G2L["12"].TextSize = 14;
G2L["12"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["12"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["12"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["12"].AnchorPoint = Vector2.new(1, 0.5);
G2L["12"].BackgroundTransparency = 0.12;
G2L["12"].Size = UDim2.new(0, 58, 0, 28);
G2L["12"].Text = "Clear";
G2L["12"].Name = "Clear";
G2L["12"].Position = UDim2.new(1, -10, 0, 56);
G2L["13"] = Instance.new("UICorner", G2L["12"]);
G2L["13"].CornerRadius = UDim.new(0, 5);
G2L["14"] = Instance.new("UIStroke", G2L["12"]);
G2L["14"].Thickness = 1;
G2L["14"].Color = Color3.fromRGB(155, 100, 255);
G2L["14"].Transparency = 0.38;
G2L["14"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["15"] = Instance.new("TextButton", G2L["8"]);
G2L["15"].BorderSizePixel = 0;
G2L["15"].TextSize = 16;
G2L["15"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["15"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["15"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["15"].AnchorPoint = Vector2.new(1, 0.5);
G2L["15"].BackgroundTransparency = 0.08;
G2L["15"].Size = UDim2.new(0, 28, 0, 28);
G2L["15"].Text = "x";
G2L["15"].Name = "Exit";
G2L["15"].Position = UDim2.new(1, -10, 0, 19);
G2L["16"] = Instance.new("UICorner", G2L["15"]);
G2L["16"].CornerRadius = UDim.new(0, 5);
G2L["17"] = Instance.new("UIStroke", G2L["15"]);
G2L["17"].Thickness = 1;
G2L["17"].Color = Color3.fromRGB(155, 100, 255);
G2L["17"].Transparency = 0.38;
G2L["17"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["18"] = Instance.new("TextButton", G2L["8"]);
G2L["18"].BorderSizePixel = 0;
G2L["18"].TextSize = 16;
G2L["18"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["18"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["18"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["18"].AnchorPoint = Vector2.new(1, 0.5);
G2L["18"].BackgroundTransparency = 0.12;
G2L["18"].Size = UDim2.new(0, 28, 0, 28);
G2L["18"].Text = "minus";
G2L["18"].Name = "Minimize";
G2L["18"].Position = UDim2.new(1, -78, 0, 19);
G2L["19"] = Instance.new("UICorner", G2L["18"]);
G2L["19"].CornerRadius = UDim.new(0, 5);
G2L["1a"] = Instance.new("UIStroke", G2L["18"]);
G2L["1a"].Thickness = 1;
G2L["1a"].Color = Color3.fromRGB(155, 100, 255);
G2L["1a"].Transparency = 0.38;
G2L["1a"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["chat_maximize"] = Instance.new("TextButton", G2L["8"]);
G2L["chat_maximize"].BorderSizePixel = 0;
G2L["chat_maximize"].TextSize = 16;
G2L["chat_maximize"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["chat_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["chat_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["chat_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["chat_maximize"].BackgroundTransparency = 0.12;
G2L["chat_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["chat_maximize"].Text = "square-corner-line";
G2L["chat_maximize"].Name = "Maximize";
G2L["chat_maximize"].Position = UDim2.new(1, -44, 0, 19);
G2L["chat_maximize_corner"] = Instance.new("UICorner", G2L["chat_maximize"]);
G2L["chat_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["chat_maximize_stroke"] = Instance.new("UIStroke", G2L["chat_maximize"]);
G2L["chat_maximize_stroke"].Thickness = 1;
G2L["chat_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["chat_maximize_stroke"].Transparency = 0.38;
G2L["chat_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["chat_maximize_stroke"].Name = "UIStroker";
G2L["1b"] = Instance.new("UIStroke", G2L["8"]);
G2L["1b"].Thickness = 1;
G2L["1b"].Color = Color3.fromRGB(155, 100, 255);
G2L["1b"].Transparency = 0.38;
G2L["1b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["1c"] = Instance.new("UICorner", G2L["2"]);
G2L["1c"].CornerRadius = UDim.new(0, 10);
G2L["1d"] = Instance.new("UIGradient", G2L["2"]);
G2L["1d"].Rotation = 90;
G2L["1d"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 16, 21)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 20))
});
G2L["1e"] = Instance.new("UIStroke", G2L["2"]);
G2L["1e"].Thickness = 1;
G2L["1e"].Color = Color3.fromRGB(155, 100, 255);
G2L["1e"].Transparency = 0.38;
G2L["1e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["1f"] = Instance.new("Frame", G2L["1"]);
G2L["1f"].BorderSizePixel = 0;
G2L["1f"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["1f"].Size = UDim2.new(0, 380, 0, 440);
G2L["1f"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["1f"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["1f"].Name = "Commands";
G2L["1f"].Visible = false;
G2L["1f"].BackgroundTransparency = 0.1;
G2L["1f"].ClipsDescendants = true;
G2L["20"] = Instance.new("Frame", G2L["1f"]);
G2L["20"].BorderSizePixel = 0;
G2L["20"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["20"].AnchorPoint = Vector2.new(0.5, 1);
G2L["20"].ClipsDescendants = true;
G2L["20"].Size = UDim2.new(1, -15, 1, -50);
G2L["20"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["20"].Name = "Container";
G2L["20"].BackgroundTransparency = 0.18;
G2L["21"] = Instance.new("ScrollingFrame", G2L["20"]);
G2L["21"].BorderSizePixel = 0;
G2L["21"].Name = "List";
G2L["21"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["21"].Size = UDim2.new(1, -10, 1, -67);
G2L["21"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["21"].Position = UDim2.new(0, 5, 0, 62);
G2L["21"].ScrollBarThickness = 0;
G2L["21"].ScrollBarImageTransparency = 1;
G2L["21"].BackgroundTransparency = 1;
G2L["22"] = Instance.new("UIListLayout", G2L["21"]);
G2L["22"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["22"].Padding = UDim.new(0, 5);
G2L["23"] = Instance.new("TextLabel", G2L["21"]);
G2L["23"].TextWrapped = true;
G2L["23"].TextSize = 16;
G2L["23"].TextScaled = true;
G2L["23"].BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L["23"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["23"].TextColor3 = Color3.fromRGB(226, 228, 238);
G2L["23"].BackgroundTransparency = 0.2;
G2L["23"].Size = UDim2.new(1, -12, 0, 32);
G2L["23"].Text = "example <player> <text>";
G2L["24"] = Instance.new("UICorner", G2L["23"]);
G2L["24"].CornerRadius = UDim.new(0, 4);
G2L["25"] = Instance.new("TextBox", G2L["20"]);
G2L["25"].Name = "Filter";
G2L["25"].PlaceholderColor3 = Color3.fromRGB(148, 152, 168);
G2L["25"].BorderSizePixel = 0;
G2L["25"].TextSize = 16;
G2L["25"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["25"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["25"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["25"].AnchorPoint = Vector2.new(0.5, 0);
G2L["25"].PlaceholderText = "Filter commands...";
G2L["25"].Size = UDim2.new(1, -10, 0, 24);
G2L["25"].Position = UDim2.new(0.5, 0, 0, 5);
G2L["25"].Text = "";
G2L["25"].BackgroundTransparency = 0.22;
G2L["26"] = Instance.new("UICorner", G2L["25"]);
G2L["26"].CornerRadius = UDim.new(0, 5);
G2L["27"] = Instance.new("UIStroke", G2L["25"]);
G2L["27"].Thickness = 1;
G2L["27"].Color = Color3.fromRGB(155, 100, 255);
G2L["27"].Transparency = 0.38;
G2L["27"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_category_filter"] = Instance.new("TextButton", G2L["20"]);
G2L["commands_category_filter"].Name = "CategoryFilter";
G2L["commands_category_filter"].BorderSizePixel = 0;
G2L["commands_category_filter"].BackgroundColor3 = G2L["25"].BackgroundColor3;
G2L["commands_category_filter"].BackgroundTransparency = G2L["25"].BackgroundTransparency;
G2L["commands_category_filter"].Position = UDim2.new(0, 5, 0, 33);
G2L["commands_category_filter"].Size = UDim2.new(1, -10, 0, 24);
G2L["commands_category_filter"].Text = "All categories";
G2L["commands_category_filter"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_filter"].FontFace = G2L["25"].FontFace;
G2L["commands_category_filter"].TextSize = 14;
G2L["commands_category_filter"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_filter"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_filter"].AutoButtonColor = false;
G2L["commands_category_filter"].ZIndex = 21;
G2L["commands_category_corner"] = Instance.new("UICorner", G2L["commands_category_filter"]);
G2L["commands_category_corner"].CornerRadius = UDim.new(0, 6);
G2L["commands_category_pad"] = Instance.new("UIPadding", G2L["commands_category_filter"]);
G2L["commands_category_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_pad"].PaddingRight = UDim.new(0, 24);
G2L["commands_category_arrow"] = Instance.new("TextLabel", G2L["commands_category_filter"]);
G2L["commands_category_arrow"].Name = "Arrow";
G2L["commands_category_arrow"].BackgroundTransparency = 1;
G2L["commands_category_arrow"].AnchorPoint = Vector2.new(1, 0.5);
G2L["commands_category_arrow"].Position = UDim2.new(1, 16, 0.5, 0);
G2L["commands_category_arrow"].Size = UDim2.fromOffset(16, 16);
G2L["commands_category_arrow"].Text = "v";
G2L["commands_category_arrow"].TextColor3 = G2L["25"].PlaceholderColor3;
G2L["commands_category_arrow"].FontFace = G2L["25"].FontFace;
G2L["commands_category_arrow"].TextSize = 13;
G2L["commands_category_arrow"].ZIndex = 22;
G2L["commands_category_menu"] = Instance.new("ScrollingFrame", G2L["20"]);
G2L["commands_category_menu"].Name = "CategoryMenu";
G2L["commands_category_menu"].BorderSizePixel = 0;
G2L["commands_category_menu"].BackgroundColor3 = G2L["25"].BackgroundColor3;
G2L["commands_category_menu"].BackgroundTransparency = 0;
G2L["commands_category_menu"].Position = UDim2.new(0, 5, 0, 62);
G2L["commands_category_menu"].Size = UDim2.new(1, -10, 1, -67);
G2L["commands_category_menu"].ScrollBarThickness = 4;
G2L["commands_category_menu"].ScrollBarImageColor3 = G2L["25"].PlaceholderColor3;
G2L["commands_category_menu"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["commands_category_menu"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["commands_category_menu"].CanvasSize = UDim2.new();
G2L["commands_category_menu"].ClipsDescendants = true;
G2L["commands_category_menu"].Active = true;
G2L["commands_category_menu"].Visible = false;
G2L["commands_category_menu"].ZIndex = 23;
G2L["commands_category_menu_corner"] = Instance.new("UICorner", G2L["commands_category_menu"]);
G2L["commands_category_menu_corner"].CornerRadius = UDim.new(0, 6);
G2L["commands_category_layout"] = Instance.new("UIListLayout", G2L["commands_category_menu"]);
G2L["commands_category_layout"].Name = "Layout";
G2L["commands_category_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["commands_category_all"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_all"].Name = "All";
G2L["commands_category_all"].LayoutOrder = 1;
G2L["commands_category_all"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_all"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_all"].BackgroundTransparency = 1;
G2L["commands_category_all"].BorderSizePixel = 0;
G2L["commands_category_all"].Text = "All categories";
G2L["commands_category_all"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_all"].FontFace = G2L["25"].FontFace;
G2L["commands_category_all"].TextSize = 14;
G2L["commands_category_all"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_all"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_all"].ZIndex = 24;
G2L["commands_category_all_pad"] = Instance.new("UIPadding", G2L["commands_category_all"]);
G2L["commands_category_all_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_movement"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_movement"].Name = "Movement";
G2L["commands_category_movement"].LayoutOrder = 2;
G2L["commands_category_movement"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_movement"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_movement"].BackgroundTransparency = 1;
G2L["commands_category_movement"].BorderSizePixel = 0;
G2L["commands_category_movement"].Text = "Movement";
G2L["commands_category_movement"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_movement"].FontFace = G2L["25"].FontFace;
G2L["commands_category_movement"].TextSize = 14;
G2L["commands_category_movement"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_movement"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_movement"].ZIndex = 24;
G2L["commands_category_movement_pad"] = Instance.new("UIPadding", G2L["commands_category_movement"]);
G2L["commands_category_movement_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_teleport"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_teleport"].Name = "Teleport";
G2L["commands_category_teleport"].LayoutOrder = 3;
G2L["commands_category_teleport"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_teleport"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_teleport"].BackgroundTransparency = 1;
G2L["commands_category_teleport"].BorderSizePixel = 0;
G2L["commands_category_teleport"].Text = "Teleport";
G2L["commands_category_teleport"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_teleport"].FontFace = G2L["25"].FontFace;
G2L["commands_category_teleport"].TextSize = 14;
G2L["commands_category_teleport"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_teleport"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_teleport"].ZIndex = 24;
G2L["commands_category_teleport_pad"] = Instance.new("UIPadding", G2L["commands_category_teleport"]);
G2L["commands_category_teleport_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_character"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_character"].Name = "Character";
G2L["commands_category_character"].LayoutOrder = 4;
G2L["commands_category_character"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_character"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_character"].BackgroundTransparency = 1;
G2L["commands_category_character"].BorderSizePixel = 0;
G2L["commands_category_character"].Text = "Character";
G2L["commands_category_character"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_character"].FontFace = G2L["25"].FontFace;
G2L["commands_category_character"].TextSize = 14;
G2L["commands_category_character"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_character"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_character"].ZIndex = 24;
G2L["commands_category_character_pad"] = Instance.new("UIPadding", G2L["commands_category_character"]);
G2L["commands_category_character_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_combat"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_combat"].Name = "Combat";
G2L["commands_category_combat"].LayoutOrder = 5;
G2L["commands_category_combat"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_combat"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_combat"].BackgroundTransparency = 1;
G2L["commands_category_combat"].BorderSizePixel = 0;
G2L["commands_category_combat"].Text = "Combat";
G2L["commands_category_combat"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_combat"].FontFace = G2L["25"].FontFace;
G2L["commands_category_combat"].TextSize = 14;
G2L["commands_category_combat"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_combat"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_combat"].ZIndex = 24;
G2L["commands_category_combat_pad"] = Instance.new("UIPadding", G2L["commands_category_combat"]);
G2L["commands_category_combat_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_visuals"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_visuals"].Name = "Visuals";
G2L["commands_category_visuals"].LayoutOrder = 6;
G2L["commands_category_visuals"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_visuals"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_visuals"].BackgroundTransparency = 1;
G2L["commands_category_visuals"].BorderSizePixel = 0;
G2L["commands_category_visuals"].Text = "Visuals";
G2L["commands_category_visuals"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_visuals"].FontFace = G2L["25"].FontFace;
G2L["commands_category_visuals"].TextSize = 14;
G2L["commands_category_visuals"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_visuals"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_visuals"].ZIndex = 24;
G2L["commands_category_visuals_pad"] = Instance.new("UIPadding", G2L["commands_category_visuals"]);
G2L["commands_category_visuals_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_camera"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_camera"].Name = "Camera";
G2L["commands_category_camera"].LayoutOrder = 7;
G2L["commands_category_camera"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_camera"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_camera"].BackgroundTransparency = 1;
G2L["commands_category_camera"].BorderSizePixel = 0;
G2L["commands_category_camera"].Text = "Camera";
G2L["commands_category_camera"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_camera"].FontFace = G2L["25"].FontFace;
G2L["commands_category_camera"].TextSize = 14;
G2L["commands_category_camera"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_camera"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_camera"].ZIndex = 24;
G2L["commands_category_camera_pad"] = Instance.new("UIPadding", G2L["commands_category_camera"]);
G2L["commands_category_camera_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_world"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_world"].Name = "World";
G2L["commands_category_world"].LayoutOrder = 8;
G2L["commands_category_world"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_world"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_world"].BackgroundTransparency = 1;
G2L["commands_category_world"].BorderSizePixel = 0;
G2L["commands_category_world"].Text = "World";
G2L["commands_category_world"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_world"].FontFace = G2L["25"].FontFace;
G2L["commands_category_world"].TextSize = 14;
G2L["commands_category_world"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_world"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_world"].ZIndex = 24;
G2L["commands_category_world_pad"] = Instance.new("UIPadding", G2L["commands_category_world"]);
G2L["commands_category_world_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_tools"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_tools"].Name = "Tools";
G2L["commands_category_tools"].LayoutOrder = 9;
G2L["commands_category_tools"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_tools"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_tools"].BackgroundTransparency = 1;
G2L["commands_category_tools"].BorderSizePixel = 0;
G2L["commands_category_tools"].Text = "Tools";
G2L["commands_category_tools"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_tools"].FontFace = G2L["25"].FontFace;
G2L["commands_category_tools"].TextSize = 14;
G2L["commands_category_tools"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_tools"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_tools"].ZIndex = 24;
G2L["commands_category_tools_pad"] = Instance.new("UIPadding", G2L["commands_category_tools"]);
G2L["commands_category_tools_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_audio"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_audio"].Name = "Audio";
G2L["commands_category_audio"].LayoutOrder = 10;
G2L["commands_category_audio"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_audio"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_audio"].BackgroundTransparency = 1;
G2L["commands_category_audio"].BorderSizePixel = 0;
G2L["commands_category_audio"].Text = "Audio";
G2L["commands_category_audio"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_audio"].FontFace = G2L["25"].FontFace;
G2L["commands_category_audio"].TextSize = 14;
G2L["commands_category_audio"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_audio"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_audio"].ZIndex = 24;
G2L["commands_category_audio_pad"] = Instance.new("UIPadding", G2L["commands_category_audio"]);
G2L["commands_category_audio_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_chat"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_chat"].Name = "Chat";
G2L["commands_category_chat"].LayoutOrder = 11;
G2L["commands_category_chat"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_chat"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_chat"].BackgroundTransparency = 1;
G2L["commands_category_chat"].BorderSizePixel = 0;
G2L["commands_category_chat"].Text = "Chat";
G2L["commands_category_chat"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_chat"].FontFace = G2L["25"].FontFace;
G2L["commands_category_chat"].TextSize = 14;
G2L["commands_category_chat"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_chat"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_chat"].ZIndex = 24;
G2L["commands_category_chat_pad"] = Instance.new("UIPadding", G2L["commands_category_chat"]);
G2L["commands_category_chat_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_players"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_players"].Name = "Players";
G2L["commands_category_players"].LayoutOrder = 12;
G2L["commands_category_players"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_players"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_players"].BackgroundTransparency = 1;
G2L["commands_category_players"].BorderSizePixel = 0;
G2L["commands_category_players"].Text = "Players";
G2L["commands_category_players"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_players"].FontFace = G2L["25"].FontFace;
G2L["commands_category_players"].TextSize = 14;
G2L["commands_category_players"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_players"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_players"].ZIndex = 24;
G2L["commands_category_players_pad"] = Instance.new("UIPadding", G2L["commands_category_players"]);
G2L["commands_category_players_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_scripting"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_scripting"].Name = "Scripting";
G2L["commands_category_scripting"].LayoutOrder = 13;
G2L["commands_category_scripting"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_scripting"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_scripting"].BackgroundTransparency = 1;
G2L["commands_category_scripting"].BorderSizePixel = 0;
G2L["commands_category_scripting"].Text = "Scripting";
G2L["commands_category_scripting"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_scripting"].FontFace = G2L["25"].FontFace;
G2L["commands_category_scripting"].TextSize = 14;
G2L["commands_category_scripting"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_scripting"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_scripting"].ZIndex = 24;
G2L["commands_category_scripting_pad"] = Instance.new("UIPadding", G2L["commands_category_scripting"]);
G2L["commands_category_scripting_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_utility"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_utility"].Name = "Utility";
G2L["commands_category_utility"].LayoutOrder = 14;
G2L["commands_category_utility"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_utility"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_utility"].BackgroundTransparency = 1;
G2L["commands_category_utility"].BorderSizePixel = 0;
G2L["commands_category_utility"].Text = "Utility";
G2L["commands_category_utility"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_utility"].FontFace = G2L["25"].FontFace;
G2L["commands_category_utility"].TextSize = 14;
G2L["commands_category_utility"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_utility"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_utility"].ZIndex = 24;
G2L["commands_category_utility_pad"] = Instance.new("UIPadding", G2L["commands_category_utility"]);
G2L["commands_category_utility_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_category_plugins"] = Instance.new("TextButton", G2L["commands_category_menu"]);
G2L["commands_category_plugins"].Name = "Plugins";
G2L["commands_category_plugins"].LayoutOrder = 15;
G2L["commands_category_plugins"].Size = UDim2.new(1, -6, 0, 28);
G2L["commands_category_plugins"].BackgroundColor3 = G2L["25"].TextColor3;
G2L["commands_category_plugins"].BackgroundTransparency = 1;
G2L["commands_category_plugins"].BorderSizePixel = 0;
G2L["commands_category_plugins"].Text = "Plugins";
G2L["commands_category_plugins"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_plugins"].FontFace = G2L["25"].FontFace;
G2L["commands_category_plugins"].TextSize = 14;
G2L["commands_category_plugins"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_plugins"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_plugins"].ZIndex = 24;
G2L["commands_category_plugins_pad"] = Instance.new("UIPadding", G2L["commands_category_plugins"]);
G2L["commands_category_plugins_pad"].PaddingLeft = UDim.new(0, 8);
G2L["commands_empty"] = Instance.new("TextLabel", G2L["20"]);
G2L["commands_empty"].Name = "NoCommands";
G2L["commands_empty"].BackgroundTransparency = 1;
G2L["commands_empty"].Position = UDim2.new(0, 5, 0, 62);
G2L["commands_empty"].Size = UDim2.new(1, -28, 1, -67);
G2L["commands_empty"].Text = "No matching commands";
G2L["commands_empty"].TextColor3 = G2L["25"].PlaceholderColor3;
G2L["commands_empty"].FontFace = G2L["25"].FontFace;
G2L["commands_empty"].TextSize = 14;
G2L["commands_empty"].TextWrapped = true;
G2L["commands_empty"].Visible = false;
G2L["commands_empty"].ZIndex = 2;
G2L["28"] = Instance.new("UICorner", G2L["20"]);
G2L["28"].CornerRadius = UDim.new(0, 4);
G2L["29"] = Instance.new("UIGradient", G2L["20"]);
G2L["29"].Rotation = 90;
G2L["29"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["2a"] = Instance.new("Frame", G2L["1f"]);
G2L["2a"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["2a"].Size = UDim2.new(1, 0, 0, 44);
G2L["2a"].Name = "Topbar";
G2L["commands_header_accent"] = Instance.new("Frame", G2L["2a"]);
G2L["commands_header_accent"].Name = "HeaderAccent";
G2L["commands_header_accent"].BorderSizePixel = 0;
G2L["commands_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["commands_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["commands_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["commands_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["commands_header_accent_corner"] = Instance.new("UICorner", G2L["commands_header_accent"]);
G2L["commands_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["commands_header_divider"] = Instance.new("Frame", G2L["2a"]);
G2L["commands_header_divider"].Name = "HeaderDivider";
G2L["commands_header_divider"].BorderSizePixel = 0;
G2L["commands_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["commands_header_divider"].BackgroundTransparency = 0.9;
G2L["commands_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["commands_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["2a"].BackgroundTransparency = 0.12;
G2L["commands_topbar_gradient"] = Instance.new("UIGradient", G2L["2a"]);
G2L["commands_topbar_gradient"].Name = "TopbarGradient";
G2L["commands_topbar_gradient"].Rotation = 90;
G2L["commands_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["2b"] = Instance.new("TextButton", G2L["2a"]);
G2L["2b"].BorderSizePixel = 0;
G2L["2b"].TextSize = 16;
G2L["2b"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["2b"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["2b"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["2b"].AnchorPoint = Vector2.new(1, 0.5);
G2L["2b"].BackgroundTransparency = 0.08;
G2L["2b"].Size = UDim2.new(0, 28, 0, 28);
G2L["2b"].Text = "x";
G2L["2b"].Name = "Exit";
G2L["2b"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["2c"] = Instance.new("UICorner", G2L["2b"]);
G2L["2c"].CornerRadius = UDim.new(0, 5);
G2L["2d"] = Instance.new("UIStroke", G2L["2b"]);
G2L["2d"].Thickness = 1;
G2L["2d"].Color = Color3.fromRGB(155, 100, 255);
G2L["2d"].Transparency = 0.38;
G2L["2d"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["2e"] = Instance.new("TextButton", G2L["2a"]);
G2L["2e"].BorderSizePixel = 0;
G2L["2e"].TextSize = 16;
G2L["2e"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["2e"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["2e"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["2e"].AnchorPoint = Vector2.new(1, 0.5);
G2L["2e"].BackgroundTransparency = 0.18;
G2L["2e"].Size = UDim2.new(0, 28, 0, 28);
G2L["2e"].Text = "minus";
G2L["2e"].Name = "Minimize";
G2L["2e"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["2f"] = Instance.new("UICorner", G2L["2e"]);
G2L["2f"].CornerRadius = UDim.new(0, 5);
G2L["30"] = Instance.new("UIStroke", G2L["2e"]);
G2L["30"].Thickness = 1;
G2L["30"].Color = Color3.fromRGB(155, 100, 255);
G2L["30"].Transparency = 0.38;
G2L["30"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_maximize"] = Instance.new("TextButton", G2L["2a"]);
G2L["commands_maximize"].BorderSizePixel = 0;
G2L["commands_maximize"].TextSize = 16;
G2L["commands_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["commands_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["commands_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["commands_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["commands_maximize"].BackgroundTransparency = 0.18;
G2L["commands_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["commands_maximize"].Text = "square-corner-line";
G2L["commands_maximize"].Name = "Maximize";
G2L["commands_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["commands_maximize_corner"] = Instance.new("UICorner", G2L["commands_maximize"]);
G2L["commands_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["commands_maximize_stroke"] = Instance.new("UIStroke", G2L["commands_maximize"]);
G2L["commands_maximize_stroke"].Thickness = 1;
G2L["commands_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["commands_maximize_stroke"].Transparency = 0.38;
G2L["commands_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_maximize_stroke"].Name = "UIStroker";
G2L["31"] = Instance.new("TextLabel", G2L["2a"]);
G2L["31"].BorderSizePixel = 0;
G2L["31"].TextSize = 18;
G2L["31"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["31"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["31"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["31"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["31"].BackgroundTransparency = 1;
G2L["31"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["31"].Size = UDim2.new(0, 150, 1, 0);
G2L["31"].Text = "Commands";
G2L["31"].Name = "Title";
G2L["31"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["32"] = Instance.new("UICorner", G2L["2a"]);
G2L["32"].CornerRadius = UDim.new(0, 10);
G2L["33"] = Instance.new("UIStroke", G2L["2a"]);
G2L["33"].Thickness = 1;
G2L["33"].Color = Color3.fromRGB(155, 100, 255);
G2L["33"].Transparency = 0.38;
G2L["33"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["34"] = Instance.new("UICorner", G2L["1f"]);
G2L["34"].CornerRadius = UDim.new(0, 10);
G2L["35"] = Instance.new("UIGradient", G2L["1f"]);
G2L["35"].Rotation = 90;
G2L["35"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 20))
});
G2L["36"] = Instance.new("UIStroke", G2L["1f"]);
G2L["36"].Thickness = 1;
G2L["36"].Color = Color3.fromRGB(155, 100, 255);
G2L["36"].Transparency = 0.38;
G2L["36"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["37"] = Instance.new("Frame", G2L["1"]);
G2L["37"].BorderSizePixel = 0;
G2L["37"].BackgroundColor3 = Color3.fromRGB(33, 33, 37);
G2L["37"].Size = UDim2.new(0, 560, 0, 380);
G2L["37"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["37"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["37"].Name = "soRealConsole";
G2L["37"].Visible = false;
G2L["37"].BackgroundTransparency = 0.1;
G2L["37"].ClipsDescendants = true;
G2L["38"] = Instance.new("Frame", G2L["37"]);
G2L["38"].BorderSizePixel = 0;
G2L["38"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["38"].AnchorPoint = Vector2.new(0.5, 1);
G2L["38"].ClipsDescendants = true;
G2L["38"].Size = UDim2.new(1, -20, 1, -66);
G2L["38"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["38"].Name = "Container";
G2L["38"].BackgroundTransparency = 0.18;
G2L["39"] = Instance.new("ScrollingFrame", G2L["38"]);
G2L["39"].BorderSizePixel = 0;
G2L["39"].Name = "Logs";
G2L["39"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["39"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["39"].Size = UDim2.new(1, -20, 1, -58);
G2L["39"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["39"].Position = UDim2.new(0.5, -4, 0, 50);
G2L["39"].ScrollBarThickness = 0;
G2L["39"].ScrollBarImageTransparency = 1;
G2L["39"].BackgroundTransparency = 1;
G2L["3a"] = Instance.new("UIListLayout", G2L["39"]);
G2L["3a"].Padding = UDim.new(0, 5);
G2L["3a"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["3b"] = Instance.new("TextLabel", G2L["39"]);
G2L["3b"].TextWrapped = true;
G2L["3b"].TextSize = 16;
G2L["3b"].TextScaled = true;
G2L["3b"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["3b"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["3b"].TextColor3 = Color3.fromRGB(226, 228, 238);
G2L["3b"].BackgroundTransparency = 0.22;
G2L["3b"].Size = UDim2.new(1, -10, 0, 30);
G2L["3b"].Text = "[Output]: failed print 1";
G2L["3c"] = Instance.new("UICorner", G2L["3b"]);
G2L["3c"].CornerRadius = UDim.new(0, 4);
G2L["3d"] = Instance.new("UICorner", G2L["38"]);
G2L["3d"].CornerRadius = UDim.new(0, 4);
G2L["3e"] = Instance.new("UIGradient", G2L["38"]);
G2L["3e"].Rotation = 90;
G2L["3e"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["3f"] = Instance.new("TextBox", G2L["38"]);
G2L["3f"].Name = "Filter";
G2L["3f"].PlaceholderColor3 = Color3.fromRGB(148, 152, 168);
G2L["3f"].BorderSizePixel = 0;
G2L["3f"].TextSize = 16;
G2L["3f"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["3f"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["3f"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["3f"].AnchorPoint = Vector2.new(0.5, 0);
G2L["3f"].PlaceholderText = "Search...";
G2L["3f"].Size = UDim2.new(1, -16, 0, 34);
G2L["3f"].Position = UDim2.new(0.5, 0, 0, 8);
G2L["3f"].Text = "";
G2L["3f"].BackgroundTransparency = 0.22;
G2L["40"] = Instance.new("UICorner", G2L["3f"]);
G2L["40"].CornerRadius = UDim.new(0, 5);
G2L["41"] = Instance.new("UIStroke", G2L["3f"]);
G2L["41"].Thickness = 1;
G2L["41"].Color = Color3.fromRGB(155, 100, 255);
G2L["41"].Transparency = 0.38;
G2L["41"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["42"] = Instance.new("Frame", G2L["37"]);
G2L["42"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["42"].Size = UDim2.new(1, 0, 0, 44);
G2L["42"].Name = "Topbar";
G2L["console_header_accent"] = Instance.new("Frame", G2L["42"]);
G2L["console_header_accent"].Name = "HeaderAccent";
G2L["console_header_accent"].BorderSizePixel = 0;
G2L["console_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["console_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["console_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["console_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["console_header_accent_corner"] = Instance.new("UICorner", G2L["console_header_accent"]);
G2L["console_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["console_header_divider"] = Instance.new("Frame", G2L["42"]);
G2L["console_header_divider"].Name = "HeaderDivider";
G2L["console_header_divider"].BorderSizePixel = 0;
G2L["console_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["console_header_divider"].BackgroundTransparency = 0.9;
G2L["console_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["console_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["42"].BackgroundTransparency = 0.12;
G2L["console_topbar_gradient"] = Instance.new("UIGradient", G2L["42"]);
G2L["console_topbar_gradient"].Name = "TopbarGradient";
G2L["console_topbar_gradient"].Rotation = 90;
G2L["console_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["43"] = Instance.new("TextButton", G2L["42"]);
G2L["43"].BorderSizePixel = 0;
G2L["43"].TextSize = 16;
G2L["43"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["43"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["43"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["43"].AnchorPoint = Vector2.new(1, 0.5);
G2L["43"].BackgroundTransparency = 0.08;
G2L["43"].Size = UDim2.new(0, 28, 0, 28);
G2L["43"].Text = "x";
G2L["43"].Name = "Exit";
G2L["43"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["44"] = Instance.new("UICorner", G2L["43"]);
G2L["44"].CornerRadius = UDim.new(0, 5);
G2L["45"] = Instance.new("UIStroke", G2L["43"]);
G2L["45"].Thickness = 1;
G2L["45"].Color = Color3.fromRGB(155, 100, 255);
G2L["45"].Transparency = 0.38;
G2L["45"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["46"] = Instance.new("TextButton", G2L["42"]);
G2L["46"].BorderSizePixel = 0;
G2L["46"].TextSize = 16;
G2L["46"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["46"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["46"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["46"].AnchorPoint = Vector2.new(1, 0.5);
G2L["46"].BackgroundTransparency = 0.18;
G2L["46"].Size = UDim2.new(0, 28, 0, 28);
G2L["46"].Text = "minus";
G2L["46"].Name = "Minimize";
G2L["46"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["47"] = Instance.new("UICorner", G2L["46"]);
G2L["47"].CornerRadius = UDim.new(0, 5);
G2L["48"] = Instance.new("UIStroke", G2L["46"]);
G2L["48"].Thickness = 1;
G2L["48"].Color = Color3.fromRGB(155, 100, 255);
G2L["48"].Transparency = 0.38;
G2L["48"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["console_maximize"] = Instance.new("TextButton", G2L["42"]);
G2L["console_maximize"].BorderSizePixel = 0;
G2L["console_maximize"].TextSize = 16;
G2L["console_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["console_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["console_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["console_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["console_maximize"].BackgroundTransparency = 0.18;
G2L["console_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["console_maximize"].Text = "square-corner-line";
G2L["console_maximize"].Name = "Maximize";
G2L["console_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["console_maximize_corner"] = Instance.new("UICorner", G2L["console_maximize"]);
G2L["console_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["console_maximize_stroke"] = Instance.new("UIStroke", G2L["console_maximize"]);
G2L["console_maximize_stroke"].Thickness = 1;
G2L["console_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["console_maximize_stroke"].Transparency = 0.38;
G2L["console_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["console_maximize_stroke"].Name = "UIStroker";
G2L["49"] = Instance.new("TextButton", G2L["42"]);
G2L["49"].BorderSizePixel = 0;
G2L["49"].TextSize = 14;
G2L["49"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["49"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["49"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["49"].AnchorPoint = Vector2.new(0, 0.5);
G2L["49"].BackgroundTransparency = 0.18;
G2L["49"].Size = UDim2.new(0, 60, 0, 24);
G2L["49"].Text = "Clear";
G2L["49"].Name = "Clear";
G2L["49"].Position = UDim2.new(0, 10, 0.5, 0);
G2L["4a"] = Instance.new("UICorner", G2L["49"]);
G2L["4a"].CornerRadius = UDim.new(0, 5);
G2L["4b"] = Instance.new("UIStroke", G2L["49"]);
G2L["4b"].Thickness = 1;
G2L["4b"].Color = Color3.fromRGB(155, 100, 255);
G2L["4b"].Transparency = 0.38;
G2L["4b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["4c"] = Instance.new("TextLabel", G2L["42"]);
G2L["4c"].TextWrapped = true;
G2L["4c"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["4c"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["4c"].BorderSizePixel = 0;
G2L["4c"].TextSize = 18;
G2L["4c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["4c"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["4c"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["4c"].BackgroundTransparency = 1;
G2L["4c"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["4c"].Size = UDim2.new(0, 180, 1, 0);
G2L["4c"].Text = "NA Console";
G2L["4c"].Name = "Title";
G2L["4c"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["4d"] = Instance.new("UICorner", G2L["42"]);
G2L["4d"].CornerRadius = UDim.new(0, 10);
G2L["4e"] = Instance.new("UIStroke", G2L["42"]);
G2L["4e"].Thickness = 1;
G2L["4e"].Color = Color3.fromRGB(155, 100, 255);
G2L["4e"].Transparency = 0.38;
G2L["4e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["4f"] = Instance.new("UICorner", G2L["37"]);
G2L["4f"].CornerRadius = UDim.new(0, 10);
G2L["50"] = Instance.new("UIGradient", G2L["37"]);
G2L["50"].Rotation = 90;
G2L["50"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["51"] = Instance.new("UIStroke", G2L["37"]);
G2L["51"].Thickness = 1;
G2L["51"].Color = Color3.fromRGB(155, 100, 255);
G2L["51"].Transparency = 0.38;
G2L["52"] = Instance.new("Frame", G2L["1"]);
G2L["52"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["52"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["52"].Size = UDim2.new(1, 0, 0, 46);
G2L["52"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["52"].Name = "CmdBar";
G2L["52"]:SetAttribute("NACommandUIMode", "Modern");
G2L["52"]:SetAttribute("NALegacyCommandUICompatible", true);
G2L["52"].BackgroundTransparency = 1;
G2L["53"] = Instance.new("Frame", G2L["52"]);
G2L["53"].ZIndex = 20;
G2L["53"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["53"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["53"].Size = UDim2.new(0, 520, 1, 0);
G2L["53"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["53"].Name = "CenterBar";
G2L["53"].BackgroundTransparency = 1;
G2L["53"].ClipsDescendants = true;
G2L["54"] = Instance.new("Frame", G2L["53"]);
G2L["54"].ZIndex = 20;
G2L["54"].BorderSizePixel = 0;
G2L["54"].BackgroundColor3 = Color3.fromRGB(13, 13, 15);
G2L["54"].Size = UDim2.new(1, 0, 1, 0);
G2L["54"].Name = "Horizontal";
G2L["54"].BackgroundTransparency = 0.04;
G2L["55"] = Instance.new("UICorner", G2L["54"]);
G2L["55"].CornerRadius = UDim.new(0, 4);
G2L["56"] = Instance.new("UIGradient", G2L["54"]);
G2L["56"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 23)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 12))
});
G2L["cmdbar_outline"] = Instance.new("UIStroke", G2L["54"]);
G2L["cmdbar_outline"].Name = "CmdOutline";
G2L["cmdbar_outline"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["cmdbar_outline"].Color = Color3.fromRGB(235, 235, 240);
G2L["cmdbar_outline"].Thickness = 1.25;
G2L["cmdbar_outline"].Transparency = 0.58;
G2L["57"] = Instance.new("TextBox", G2L["53"]);
G2L["57"].Active = true;
G2L["57"].Name = "Input";
G2L["57"].ZIndex = 23;
G2L["57"].TextWrapped = false;
G2L["57"].TextSize = 15;
G2L["57"].TextColor3 = Color3.fromRGB(246, 246, 248);
G2L["57"].TextScaled = false;
G2L["57"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["57"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["57"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["57"].AnchorPoint = Vector2.new(0, 0.5);
G2L["57"].ClipsDescendants = true;
G2L["57"].ClearTextOnFocus = false;
G2L["57"].PlaceholderColor3 = Color3.fromRGB(130, 130, 138);
G2L["57"].Size = UDim2.new(1, -207, 1, 0);
G2L["57"].Position = UDim2.new(0, 43, 0.5, 0);
G2L["57"].Text = "";
G2L["57"].BackgroundTransparency = 1;
G2L["cmdbar_input_padding"] = Instance.new("UIPadding", G2L["57"]);
G2L["cmdbar_input_padding"].PaddingLeft = UDim.new(0, 0);
G2L["cmdbar_input_padding"].PaddingRight = UDim.new(0, 0);
G2L["cmdbar_prompt"] = Instance.new("TextLabel", G2L["53"]);
G2L["cmdbar_prompt"].Name = "Prompt";
G2L["cmdbar_prompt"].ZIndex = 24;
G2L["cmdbar_prompt"].BackgroundTransparency = 1;
G2L["cmdbar_prompt"].Position = UDim2.new(0, 15, 0.5, 0);
G2L["cmdbar_prompt"].AnchorPoint = Vector2.new(0, 0.5);
G2L["cmdbar_prompt"].Size = UDim2.new(0, 18, 0, 22);
G2L["cmdbar_prompt"].Text = ">";
G2L["cmdbar_prompt"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["cmdbar_prompt"].TextSize = 18;
G2L["cmdbar_prompt"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cmdbar_enter"] = Instance.new("TextLabel", G2L["53"]);
G2L["cmdbar_enter"].Name = "EnterHint";
G2L["cmdbar_enter"].ZIndex = 24;
G2L["cmdbar_enter"].BorderSizePixel = 0;
G2L["cmdbar_enter"].AnchorPoint = Vector2.new(1, 0.5);
G2L["cmdbar_enter"].Position = UDim2.new(1, -12, 0.5, 0);
G2L["cmdbar_enter"].Size = UDim2.new(0, 52, 0, 22);
G2L["cmdbar_enter"].BackgroundColor3 = Color3.fromRGB(31, 31, 35);
G2L["cmdbar_enter"].BackgroundTransparency = 0.08;
G2L["cmdbar_enter"].Text = "ENTER";
G2L["cmdbar_enter"].TextColor3 = Color3.fromRGB(196, 196, 204);
G2L["cmdbar_enter"].TextSize = 9;
G2L["cmdbar_enter"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cmdbar_enter_corner"] = Instance.new("UICorner", G2L["cmdbar_enter"]);
G2L["cmdbar_enter_corner"].CornerRadius = UDim.new(0, 5);
G2L["cmdbar_enter_stroke"] = Instance.new("UIStroke", G2L["cmdbar_enter"]);
G2L["cmdbar_enter_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["cmdbar_enter_stroke"].Color = Color3.fromRGB(255, 255, 255);
G2L["cmdbar_enter_stroke"].Thickness = 1;
G2L["cmdbar_enter_stroke"].Transparency = 0.78;
G2L["cmdbar_tab"] = Instance.new("TextLabel", G2L["53"]);
G2L["cmdbar_tab"].Name = "TabHint";
G2L["cmdbar_tab"].ZIndex = 24;
G2L["cmdbar_tab"].BorderSizePixel = 0;
G2L["cmdbar_tab"].AnchorPoint = Vector2.new(1, 0.5);
G2L["cmdbar_tab"].Position = UDim2.new(1, -70, 0.5, 0);
G2L["cmdbar_tab"].Size = UDim2.new(0, 82, 0, 22);
G2L["cmdbar_tab"].BackgroundColor3 = Color3.fromRGB(27, 27, 31);
G2L["cmdbar_tab"].BackgroundTransparency = 0.18;
G2L["cmdbar_tab"].Text = "TAB  AUTOFILL";
G2L["cmdbar_tab"].TextColor3 = Color3.fromRGB(150, 150, 158);
G2L["cmdbar_tab"].TextSize = 9;
G2L["cmdbar_tab"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cmdbar_tab_corner"] = Instance.new("UICorner", G2L["cmdbar_tab"]);
G2L["cmdbar_tab_corner"].CornerRadius = UDim.new(0, 5);
G2L["cmdbar_tab_stroke"] = Instance.new("UIStroke", G2L["cmdbar_tab"]);
G2L["cmdbar_tab_stroke"].Name = "TabHintOutline";
G2L["cmdbar_tab_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["cmdbar_tab_stroke"].Color = Color3.fromRGB(255, 255, 255);
G2L["cmdbar_tab_stroke"].Thickness = 1;
G2L["cmdbar_tab_stroke"].Transparency = 0.86;
G2L["58"] = Instance.new("Frame", G2L["52"]);
G2L["58"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["58"].AnchorPoint = Vector2.new(0, 0.5);
G2L["58"].Size = UDim2.new(0, 0, 1, 0);
G2L["58"].Position = UDim2.new(0.5, -260, 0.5, 0);
G2L["58"].Name = "LeftFill";
G2L["58"].BackgroundTransparency = 1;
G2L["58"].Visible = false;
G2L["59"] = Instance.new("Frame", G2L["58"]);
G2L["59"].BorderSizePixel = 0;
G2L["59"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["59"].Size = UDim2.new(1, 0, 1, 0);
G2L["59"].Name = "Horizontal";
G2L["59"].BackgroundTransparency = 1;
G2L["5a"] = Instance.new("UICorner", G2L["59"]);
G2L["5a"].CornerRadius = UDim.new(0, 4);
G2L["5b"] = Instance.new("UIGradient", G2L["59"]);
G2L["5b"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["5c"] = Instance.new("Frame", G2L["52"]);
G2L["5c"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["5c"].AnchorPoint = Vector2.new(1, 0.5);
G2L["5c"].Size = UDim2.new(0, 0, 1, 0);
G2L["5c"].Position = UDim2.new(0.5, 260, 0.5, 0);
G2L["5c"].Name = "RightFill";
G2L["5c"].BackgroundTransparency = 1;
G2L["5c"].Visible = false;
G2L["5d"] = Instance.new("Frame", G2L["5c"]);
G2L["5d"].BorderSizePixel = 0;
G2L["5d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["5d"].Size = UDim2.new(1, 0, 1, 0);
G2L["5d"].Position = UDim2.new(0, 0, 0, 0);
G2L["5d"].Name = "Horizontal";
G2L["5d"].BackgroundTransparency = 1;
G2L["5e"] = Instance.new("UICorner", G2L["5d"]);
G2L["5e"].CornerRadius = UDim.new(0, 4);
G2L["5f"] = Instance.new("UIGradient", G2L["5d"]);
G2L["5f"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["60"] = Instance.new("ScrollingFrame", G2L["52"]);
G2L["60"].CanvasSize = UDim2.new(0, 0, 0, 0);
G2L["60"].ScrollingEnabled = false;
G2L["60"].Name = "Autofill";
G2L["60"].BackgroundColor3 = Color3.fromRGB(12, 12, 14);
G2L["60"].Selectable = false;
G2L["60"].AnchorPoint = Vector2.new(0.5, 1);
G2L["60"].Size = UDim2.new(0, 520, 0, 56);
G2L["60"].Position = UDim2.new(0.5, 0, 0, -10);
G2L["60"].BackgroundTransparency = 1;
G2L["60"].BorderSizePixel = 0;
G2L["60"].ScrollBarThickness = 0;
G2L["60"].ClipsDescendants = true;
G2L["60"].Visible = false;
G2L["60"].ZIndex = 18;
G2L["cmdautofill_corner"] = Instance.new("UICorner", G2L["60"]);
G2L["cmdautofill_corner"].CornerRadius = UDim.new(0, 4);
G2L["cmdautofill_outline"] = Instance.new("UIStroke", G2L["60"]);
G2L["cmdautofill_outline"].Name = "AutofillOutline";
G2L["cmdautofill_outline"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["cmdautofill_outline"].Color = Color3.fromRGB(235, 235, 240);
G2L["cmdautofill_outline"].Thickness = 1;
G2L["cmdautofill_outline"].Transparency = 1;
G2L["cmdautofill_gradient"] = Instance.new("UIGradient", G2L["60"]);
G2L["cmdautofill_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 23)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 12))
});
G2L["cmdautofill_padding"] = Instance.new("UIPadding", G2L["60"]);
G2L["cmdautofill_padding"].PaddingTop = UDim.new(0, 8);
G2L["cmdautofill_padding"].PaddingBottom = UDim.new(0, 8);
G2L["cmdautofill_padding"].PaddingLeft = UDim.new(0, 8);
G2L["cmdautofill_padding"].PaddingRight = UDim.new(0, 8);
G2L["61"] = Instance.new("Frame", G2L["60"]);
G2L["61"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["61"].AnchorPoint = Vector2.new(0.5, 0);
G2L["61"].Size = UDim2.new(1, -16, 0, 38);
G2L["61"].Position = UDim2.new(0.5, 0, 0, 0);
G2L["61"].Name = "Cmd";
G2L["61"].BackgroundTransparency = 1;
G2L["61"].ZIndex = 19;
G2L["62"] = Instance.new("TextButton", G2L["61"]);
G2L["62"].TextWrapped = false;
G2L["62"].TextSize = 14;
G2L["62"].TextScaled = false;
G2L["62"].TextColor3 = Color3.fromRGB(232, 232, 236);
G2L["62"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["62"].BackgroundColor3 = Color3.fromRGB(27, 27, 30);
G2L["62"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["62"].ZIndex = 22;
G2L["62"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["62"].BackgroundTransparency = 1;
G2L["62"].Size = UDim2.new(1, 0, 1, 0);
G2L["62"].ClipsDescendants = true;
G2L["62"].Text = "example <player> <text>";
G2L["62"].Name = "Input";
G2L["62"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["62"].AutoButtonColor = false;
G2L["cmdautofill_input_padding"] = Instance.new("UIPadding", G2L["62"]);
G2L["cmdautofill_input_padding"].PaddingLeft = UDim.new(0, 16);
G2L["cmdautofill_input_padding"].PaddingRight = UDim.new(0, 14);
G2L["63"] = Instance.new("Frame", G2L["61"]);
G2L["63"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["63"].AnchorPoint = Vector2.new(0.5, 0);
G2L["63"].Size = UDim2.new(1, 0, 1, 0);
G2L["63"].Position = UDim2.new(0.5, 0, 0, 0);
G2L["63"].Name = "Background";
G2L["63"].BackgroundTransparency = 1;
G2L["63"].ZIndex = 20;
G2L["64"] = Instance.new("Frame", G2L["63"]);
G2L["64"].BorderSizePixel = 0;
G2L["64"].BackgroundColor3 = Color3.fromRGB(24, 24, 27);
G2L["64"].Size = UDim2.new(1, 0, 1, 0);
G2L["64"].Name = "Horizontal";
G2L["64"].BackgroundTransparency = 0.12;
G2L["64"].ZIndex = 20;
G2L["65"] = Instance.new("UICorner", G2L["64"]);
G2L["65"].CornerRadius = UDim.new(0, 4);
G2L["66"] = Instance.new("UIGradient", G2L["64"]);
G2L["66"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 19, 22))
});
G2L["cmdautofill_item_outline"] = Instance.new("UIStroke", G2L["64"]);
G2L["cmdautofill_item_outline"].Name = "ItemOutline";
G2L["cmdautofill_item_outline"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["cmdautofill_item_outline"].Color = Color3.fromRGB(225, 225, 232);
G2L["cmdautofill_item_outline"].Thickness = 1;
G2L["cmdautofill_item_outline"].Transparency = 0.76;
G2L["cmdautofill_item_line"] = Instance.new("Frame", G2L["64"]);
G2L["cmdautofill_item_line"].Name = "SelectionLine";
G2L["cmdautofill_item_line"].BorderSizePixel = 0;
G2L["cmdautofill_item_line"].AnchorPoint = Vector2.new(0, 0.5);
G2L["cmdautofill_item_line"].Position = UDim2.new(0, 7, 0.5, 0);
G2L["cmdautofill_item_line"].Size = UDim2.new(0, 2, 1, -16);
G2L["cmdautofill_item_line"].BackgroundColor3 = Color3.fromRGB(245, 245, 248);
G2L["cmdautofill_item_line"].BackgroundTransparency = 0.42;
G2L["cmdautofill_item_line"].ZIndex = 21;
G2L["cmdautofill_item_line_corner"] = Instance.new("UICorner", G2L["cmdautofill_item_line"]);
G2L["cmdautofill_item_line_corner"].CornerRadius = UDim.new(0, 3);
G2L["67"] = Instance.new("UIListLayout", G2L["60"]);
G2L["67"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["67"].Padding = UDim.new(0, 6);
G2L["67"].VerticalAlignment = Enum.VerticalAlignment.Top;
G2L["67"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["68"] = Instance.new("TextLabel", G2L["1"]);
G2L["68"].TextWrapped = true;
G2L["68"].TextSize = 13;
G2L["68"].TextScaled = true;
G2L["68"].BackgroundColor3 = Color3.fromRGB(22, 14, 30);
G2L["68"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["68"].TextColor3 = Color3.fromRGB(251, 251, 251);
G2L["68"].BackgroundTransparency = 0.18;
G2L["68"].AnchorPoint = Vector2.new(0, 1);
G2L["68"].Size = UDim2.new(0, 191, 0, 26);
G2L["68"].Visible = false;
G2L["68"].BorderColor3 = Color3.fromRGB(63, 63, 63);
G2L["68"].Text = "Name";
G2L["68"].Name = "Description";
G2L["69"] = Instance.new("UICorner", G2L["68"]);
G2L["69"].CornerRadius = UDim.new(0, 5);
G2L["6a"] = Instance.new("UIScale", G2L["1"]);
G2L["6a"].Name = "AutoScale";
G2L["6b"] = Instance.new("ImageButton", G2L["1"]);
G2L["6b"].BackgroundTransparency = 1;
G2L["6b"].Name = "Modal";
G2L["6c"] = Instance.new("Frame", G2L["1"]);
G2L["6c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["6c"].Size = UDim2.new(1, 0, 1, 0);
G2L["6c"].Name = "Resizeable";
G2L["6c"].BackgroundTransparency = 1;
G2L["6d"] = Instance.new("Frame", G2L["6c"]);
G2L["6d"].BorderSizePixel = 0;
G2L["6d"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["6d"].AnchorPoint = Vector2.new(1, 0.5);
G2L["6d"].Size = UDim2.new(0, 8, 1, -8);
G2L["6d"].Position = UDim2.new(0, 0, 0.5, 0);
G2L["6d"].Name = "Left";
G2L["6d"].BackgroundTransparency = 1;
G2L["6e"] = Instance.new("Frame", G2L["6c"]);
G2L["6e"].BorderSizePixel = 0;
G2L["6e"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["6e"].AnchorPoint = Vector2.new(0, 0.5);
G2L["6e"].Size = UDim2.new(0, 8, 1, -8);
G2L["6e"].Position = UDim2.new(1, 0, 0.5, 0);
G2L["6e"].Name = "Right";
G2L["6e"].BackgroundTransparency = 1;
G2L["6f"] = Instance.new("Frame", G2L["6c"]);
G2L["6f"].BorderSizePixel = 0;
G2L["6f"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["6f"].AnchorPoint = Vector2.new(0.5, 1);
G2L["6f"].Size = UDim2.new(1, -8, 0, 8);
G2L["6f"].Position = UDim2.new(0.5, 0, 0, 0);
G2L["6f"].Name = "Top";
G2L["6f"].BackgroundTransparency = 1;
G2L["70"] = Instance.new("Frame", G2L["6c"]);
G2L["70"].BorderSizePixel = 0;
G2L["70"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["70"].AnchorPoint = Vector2.new(0.5, 0);
G2L["70"].Size = UDim2.new(1, -8, 0, 8);
G2L["70"].Position = UDim2.new(0.5, 0, 1, 0);
G2L["70"].Name = "Bottom";
G2L["70"].BackgroundTransparency = 1;
G2L["71"] = Instance.new("Frame", G2L["6c"]);
G2L["71"].BorderSizePixel = 0;
G2L["71"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["71"].AnchorPoint = Vector2.new(1, 1);
G2L["71"].Size = UDim2.new(0, 12, 0, 12);
G2L["71"].Position = UDim2.new(0, 4, 0, 4);
G2L["71"].Name = "TopLeft";
G2L["71"].BackgroundTransparency = 1;
G2L["72"] = Instance.new("Frame", G2L["6c"]);
G2L["72"].BorderSizePixel = 0;
G2L["72"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["72"].AnchorPoint = Vector2.new(0, 1);
G2L["72"].Size = UDim2.new(0, 12, 0, 12);
G2L["72"].Position = UDim2.new(1, -4, 0, 4);
G2L["72"].Name = "TopRight";
G2L["72"].BackgroundTransparency = 1;
G2L["73"] = Instance.new("Frame", G2L["6c"]);
G2L["73"].BorderSizePixel = 0;
G2L["73"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["73"].AnchorPoint = Vector2.new(1, 0);
G2L["73"].Size = UDim2.new(0, 12, 0, 12);
G2L["73"].Position = UDim2.new(0, 4, 1, -4);
G2L["73"].Name = "BottomLeft";
G2L["73"].BackgroundTransparency = 1;
G2L["74"] = Instance.new("Frame", G2L["6c"]);
G2L["74"].BorderSizePixel = 0;
G2L["74"].BackgroundColor3 = Color3.fromRGB(0, 210, 255);
G2L["74"].Size = UDim2.new(0, 12, 0, 12);
G2L["74"].Position = UDim2.new(1, -4, 1, -4);
G2L["74"].Name = "BottomRight";
G2L["74"].BackgroundTransparency = 1;
G2L["75"] = Instance.new("Frame", G2L["1"]);
G2L["75"].BorderSizePixel = 0;
G2L["75"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["75"].Size = UDim2.new(0, 720, 0, 480);
G2L["75"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["75"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["75"].Name = "setsettings";
G2L["75"].Visible = false;
G2L["75"].BackgroundTransparency = 0.1;
G2L["75"].ClipsDescendants = true;
G2L["76"] = Instance.new("Frame", G2L["75"]);
G2L["76"].BorderSizePixel = 0;
G2L["76"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["76"].AnchorPoint = Vector2.new(0.5, 1);
G2L["76"].ClipsDescendants = true;
G2L["76"].Size = UDim2.new(1, -20, 1, -66);
G2L["76"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["76"].Name = "Container";
G2L["76"].BackgroundTransparency = 0.18;
G2L["77"] = Instance.new("Frame", G2L["76"]);
G2L["77"].BorderSizePixel = 0;
G2L["77"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["77"].Size = UDim2.new(1, 0, 1, 0);
G2L["77"].Name = "TabContainer";
G2L["settings_sidebar_surface"] = Instance.new("Frame", G2L["77"]);
G2L["settings_sidebar_surface"].Name = "SidebarSurface";
G2L["settings_sidebar_surface"].BorderSizePixel = 0;
G2L["settings_sidebar_surface"].BackgroundColor3 = Color3.fromRGB(17, 18, 24);
G2L["settings_sidebar_surface"].BackgroundTransparency = 0.18;
G2L["settings_sidebar_surface"].Position = UDim2.new(0, 4, 0, 4);
G2L["settings_sidebar_surface"].Size = UDim2.new(0, 174, 1, -8);
G2L["settings_sidebar_surface_corner"] = Instance.new("UICorner", G2L["settings_sidebar_surface"]);
G2L["settings_sidebar_surface_corner"].CornerRadius = UDim.new(0, 4);
G2L["settings_sidebar_surface_stroke"] = Instance.new("UIStroke", G2L["settings_sidebar_surface"]);
G2L["settings_sidebar_surface_stroke"].Thickness = 1;
G2L["settings_sidebar_surface_stroke"].Color = Color3.fromRGB(255, 255, 255);
G2L["settings_sidebar_surface_stroke"].Transparency = 0.9;
G2L["77"].BackgroundTransparency = 1;
G2L["78"] = Instance.new("ScrollingFrame", G2L["77"]);
G2L["78"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["78"].BorderSizePixel = 0;
G2L["78"].Name = "TabList";
G2L["78"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["78"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["78"].Size = UDim2.new(0, 166, 1, -16);
G2L["78"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["78"].Position = UDim2.new(0, 8, 0, 8);
G2L["78"].ScrollBarThickness = 2;
G2L["78"].BackgroundTransparency = 1;
G2L["79"] = Instance.new("UIListLayout", G2L["78"]);
G2L["79"].Padding = UDim.new(0, 5);
G2L["79"].FillDirection = Enum.FillDirection.Vertical;
G2L["79"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["7a"] = Instance.new("UIPadding", G2L["78"]);
G2L["7a"].PaddingTop = UDim.new(0, 4);
G2L["7a"].PaddingRight = UDim.new(0, 4);
G2L["7a"].PaddingLeft = UDim.new(0, 4);
G2L["7a"].PaddingBottom = UDim.new(0, 4);
G2L["7b"] = Instance.new("Frame", G2L["78"]);
G2L["7b"].Visible = false;
G2L["7b"].BorderSizePixel = 0;
G2L["7b"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["7b"].Size = UDim2.new(1, -12, 0, 34);
G2L["7b"].Name = "TabButton";
G2L["7b"].BackgroundTransparency = 0.16;
G2L["7c"] = Instance.new("TextLabel", G2L["7b"]);
G2L["7c"].TextWrapped = true;
G2L["7c"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["7c"].BorderSizePixel = 0;
G2L["7c"].TextScaled = true;
G2L["7c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["7c"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["7c"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["7c"].BackgroundTransparency = 1;
G2L["7c"].RichText = true;
G2L["7c"].Size = UDim2.new(1, -20, 1, 0);
G2L["7c"].Text = "Tab";
G2L["7c"].Name = "Title";
G2L["7c"].Position = UDim2.new(0, 12, 0, 0);
G2L["7d"] = Instance.new("TextButton", G2L["7b"]);
G2L["7d"].BorderSizePixel = 0;
G2L["7d"].TextSize = 14;
G2L["7d"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["7d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["7d"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["7d"].BackgroundTransparency = 1;
G2L["7d"].Size = UDim2.new(1, 0, 1, 0);
G2L["7d"].Text = "";
G2L["7d"].Name = "Interact";
G2L["7e"] = Instance.new("UICorner", G2L["7b"]);
G2L["7e"].CornerRadius = UDim.new(0, 4);
G2L["7f"] = Instance.new("UIStroke", G2L["7b"]);
G2L["7f"].Thickness = 1;
G2L["7f"].Color = Color3.fromRGB(155, 100, 255);
G2L["7f"].Transparency = 0.38;
G2L["7f"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["80"] = Instance.new("TextBox", G2L["77"]);
G2L["80"].Name = "SearchBox";
G2L["80"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["80"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["80"].BorderSizePixel = 0;
G2L["80"].TextSize = 16;
G2L["80"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["80"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["80"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["80"].ClearTextOnFocus = false;
G2L["80"].PlaceholderText = "Search settings...";
G2L["80"].Size = UDim2.new(1, -192, 0, 36);
G2L["80"].Position = UDim2.new(0, 184, 0, 8);
G2L["80"].Text = "";
G2L["80"].BackgroundTransparency = 0.12;
G2L["81"] = Instance.new("UICorner", G2L["80"]);
G2L["81"].CornerRadius = UDim.new(0, 5);
G2L["82"] = Instance.new("UIStroke", G2L["80"]);
G2L["82"].Thickness = 1;
G2L["82"].Color = Color3.fromRGB(155, 100, 255);
G2L["82"].Transparency = 0.38;
G2L["82"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["83"] = Instance.new("UIPadding", G2L["80"]);
G2L["83"].PaddingRight = UDim.new(0, 8);
G2L["83"].PaddingLeft = UDim.new(0, 10);
G2L["84"] = Instance.new("UITextSizeConstraint", G2L["80"]);
G2L["84"].MaxTextSize = 18;
G2L["84"].MinTextSize = 12;
G2L["85"] = Instance.new("Frame", G2L["77"]);
G2L["85"].BorderSizePixel = 0;
G2L["85"].BackgroundColor3 = Color3.fromRGB(18, 19, 25);
G2L["85"].ClipsDescendants = true;
G2L["85"].Size = UDim2.new(1, -192, 1, -60);
G2L["85"].Position = UDim2.new(0, 184, 0, 52);
G2L["85"].Name = "Pages";
G2L["settings_pages_corner"] = Instance.new("UICorner", G2L["85"]);
G2L["settings_pages_corner"].CornerRadius = UDim.new(0, 0);
G2L["settings_pages_stroke"] = Instance.new("UIStroke", G2L["85"]);
G2L["settings_pages_stroke"].Thickness = 1;
G2L["settings_pages_stroke"].Color = Color3.fromRGB(255, 255, 255);
G2L["settings_pages_stroke"].Transparency = 0.9;
G2L["85"].BackgroundTransparency = 0.18;
G2L["86"] = Instance.new("ScrollingFrame", G2L["85"]);
G2L["86"].BorderSizePixel = 0;
G2L["86"].Name = "List";
G2L["86"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["86"].Size = UDim2.new(1, -8, 1, -8);
G2L["86"].Position = UDim2.fromOffset(4, 4);
G2L["86"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["86"].ScrollBarThickness = 0;
G2L["86"].ScrollBarImageTransparency = 1;
G2L["86"].BackgroundTransparency = 1;
G2L["87"] = Instance.new("UIListLayout", G2L["86"]);
G2L["87"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["87"].Padding = UDim.new(0, 5);
G2L["87"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["88"] = Instance.new("Frame", G2L["86"]);
G2L["88"].BorderSizePixel = 0;
G2L["88"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["88"].Size = UDim2.new(1, -12, 0, 48);
G2L["88"].Name = "Toggle";
G2L["89"] = Instance.new("TextLabel", G2L["88"]);
G2L["89"].TextWrapped = true;
G2L["89"].BorderSizePixel = 0;
G2L["89"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["89"].TextScaled = true;
G2L["89"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["89"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["89"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["89"].BackgroundTransparency = 1;
G2L["89"].AnchorPoint = Vector2.new(0, 0.5);
G2L["89"].Size = UDim2.new(0, 180, 0, 16);
G2L["89"].Text = "random toggle";
G2L["89"].Name = "Title";
G2L["89"].Position = UDim2.new(0, 15, 0.5, 0);
G2L["8a"] = Instance.new("TextButton", G2L["88"]);
G2L["8a"].BorderSizePixel = 0;
G2L["8a"].TextTransparency = 1;
G2L["8a"].TextSize = 14;
G2L["8a"].TextColor3 = Color3.fromRGB(0, 0, 0);
G2L["8a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["8a"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["8a"].ZIndex = 5;
G2L["8a"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["8a"].BackgroundTransparency = 1;
G2L["8a"].Size = UDim2.new(0.237, 0, 1, 0);
G2L["8a"].Text = "";
G2L["8a"].Name = "Interact";
G2L["8a"].Position = UDim2.new(0.881, 0, 0.5, 0);
G2L["8b"] = Instance.new("Frame", G2L["88"]);
G2L["8b"].BorderSizePixel = 0;
G2L["8b"].BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L["8b"].AnchorPoint = Vector2.new(1, 0.5);
G2L["8b"].Size = UDim2.new(0, 45, 0, 22);
G2L["8b"].Position = UDim2.new(1, -15, 0.5, 0);
G2L["8b"].Name = "Switch";
G2L["8c"] = Instance.new("UICorner", G2L["8b"]);
G2L["8c"].CornerRadius = UDim.new(0.5, 0);
G2L["8d"] = Instance.new("Frame", G2L["8b"]);
G2L["8d"].BorderSizePixel = 0;
G2L["8d"].BackgroundColor3 = Color3.fromRGB(102, 104, 120);
G2L["8d"].AnchorPoint = Vector2.new(0, 0.5);
G2L["8d"].Size = UDim2.new(0, 18, 0, 18);
G2L["8d"].Position = UDim2.new(1, -42, 0.5, 0);
G2L["8d"].Name = "Indicator";
G2L["8e"] = Instance.new("UICorner", G2L["8d"]);
G2L["8e"].CornerRadius = UDim.new(0.5, 0);
G2L["8f"] = Instance.new("UIStroke", G2L["8d"]);
G2L["8f"].Color = Color3.fromRGB(72, 74, 88);
G2L["90"] = Instance.new("UIStroke", G2L["8b"]);
G2L["90"].Color = Color3.fromRGB(62, 64, 76);
G2L["91"] = Instance.new("UICorner", G2L["88"]);
G2L["91"].CornerRadius = UDim.new(0, 3);
G2L["92"] = Instance.new("Frame", G2L["86"]);
G2L["92"].BorderSizePixel = 0;
G2L["92"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["92"].Size = UDim2.new(1, -12, 0, 48);
G2L["92"].Position = UDim2.new(0.01, 0, 0.45, 0);
G2L["92"].Name = "Slider";
G2L["93"] = Instance.new("UICorner", G2L["92"]);
G2L["93"].CornerRadius = UDim.new(0, 3);
G2L["94"] = Instance.new("TextLabel", G2L["92"]);
G2L["94"].TextWrapped = true;
G2L["94"].BorderSizePixel = 0;
G2L["94"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["94"].TextScaled = true;
G2L["94"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["94"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["94"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["94"].BackgroundTransparency = 1;
G2L["94"].AnchorPoint = Vector2.new(0, 0.5);
G2L["94"].Size = UDim2.new(0, 200, 0, 16);
G2L["94"].Text = "Slider";
G2L["94"].Name = "Title";
G2L["94"].Position = UDim2.new(0, 15, 0.5, 0);
G2L["95"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["95"].BorderSizePixel = 0;
G2L["95"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["95"].AnchorPoint = Vector2.new(1, 0.5);
G2L["95"].Size = UDim2.new(0, 250, 0, 32);
G2L["95"].Position = UDim2.new(1, -12, 0.5, 0);
G2L["95"].BorderColor3 = Color3.fromRGB(0, 0, 0);
G2L["95"].Name = "Main";
G2L["95"].BackgroundTransparency = 0.8;
G2L["96"] = Instance.new("UICorner", G2L["95"]);
G2L["96"].CornerRadius = UDim.new(0, 3);
G2L["97"] = Instance.new("UIStroke", G2L["95"]);
G2L["97"].Transparency = 0.4;
G2L["97"].Thickness = 1.2;
G2L["97"].Color = Color3.fromRGB(57, 57, 57);
G2L["98"] = Instance.new("TextButton", G2L["95"]);
G2L["98"].BorderSizePixel = 0;
G2L["98"].TextSize = 14;
G2L["98"].TextColor3 = Color3.fromRGB(0, 0, 0);
G2L["98"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["98"].FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["98"].ZIndex = 10;
G2L["98"].BackgroundTransparency = 1;
G2L["98"].Size = UDim2.new(1, 0, 1, 0);
G2L["98"].BorderColor3 = Color3.fromRGB(34, 49, 60);
G2L["98"].Text = "";
G2L["98"].Name = "Interact";
G2L["99"] = Instance.new("TextLabel", G2L["95"]);
G2L["99"].TextWrapped = false;
G2L["99"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["99"].ZIndex = 5;
G2L["99"].BorderSizePixel = 0;
G2L["99"].TextSize = 15;
G2L["99"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["99"].TextTransparency = 0.3;
G2L["99"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["99"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["99"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["99"].BackgroundTransparency = 1;
G2L["99"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["99"].Size = UDim2.new(0, 168, 0, 15);
G2L["99"].BorderColor3 = Color3.fromRGB(34, 49, 60);
G2L["99"].Text = "750 studs";
G2L["99"].Name = "Information";
G2L["99"].Position = UDim2.new(0.4536, 0, 0.5, 0);
G2L["9a"] = Instance.new("CanvasGroup", G2L["95"]);
G2L["9a"].BorderSizePixel = 0;
G2L["9a"].BackgroundColor3 = Color3.fromRGB(100, 100, 100);
G2L["9a"].Size = UDim2.new(0, 0, 1, 0);
G2L["9a"].BorderColor3 = Color3.fromRGB(34, 49, 60);
G2L["9a"].Name = "Progress";
G2L["9b"] = Instance.new("UICorner", G2L["9a"]);
G2L["9b"].CornerRadius = UDim.new(0, 3);
G2L["9c"] = Instance.new("UIStroke", G2L["9a"]);
G2L["9c"].Transparency = 0.3;
G2L["9c"].Thickness = 1.2;
G2L["9c"].Color = Color3.fromRGB(57, 57, 57);
G2L["9d"] = Instance.new("Frame", G2L["86"]);
G2L["9d"].BorderSizePixel = 0;
G2L["9d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["9d"].Size = UDim2.new(1, -12, 0, 28);
G2L["9d"].Name = "SectionTitle";
G2L["9d"].BackgroundTransparency = 1;
G2L["9e"] = Instance.new("TextLabel", G2L["9d"]);
G2L["9e"].TextWrapped = true;
G2L["9e"].BorderSizePixel = 0;
G2L["9e"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["9e"].TextTransparency = 0.4;
G2L["9e"].TextScaled = true;
G2L["9e"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["9e"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["9e"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["9e"].BackgroundTransparency = 1;
G2L["9e"].Size = UDim2.new(0.874, 0, 0, 16);
G2L["9e"].Text = "random title";
G2L["9e"].Name = "Title";
G2L["9e"].Position = UDim2.new(0, 12, 0.5, -8);
G2L["9f"] = Instance.new("Frame", G2L["86"]);
G2L["9f"].BorderSizePixel = 0;
G2L["9f"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["9f"].Size = UDim2.new(1, -12, 0, 48);
G2L["9f"].Position = UDim2.new(0.01, 0, 0.669, 0);
G2L["9f"].Name = "Keybind";
G2L.a0 = Instance.new("UICorner", G2L["9f"]);
G2L.a0.CornerRadius = UDim.new(0, 4);
G2L.a1 = Instance.new("TextLabel", G2L["9f"]);
G2L.a1.TextWrapped = true;
G2L.a1.BorderSizePixel = 0;
G2L.a1.TextXAlignment = Enum.TextXAlignment.Left;
G2L.a1.TextScaled = true;
G2L.a1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a1.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.a1.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a1.BackgroundTransparency = 1;
G2L.a1.AnchorPoint = Vector2.new(0, 0.5);
G2L.a1.Size = UDim2.new(0, 200, 0, 16);
G2L.a1.Text = "Keybind";
G2L.a1.Name = "Title";
G2L.a1.Position = UDim2.new(0, 15, 0.5, 0);
G2L.a2 = Instance.new("Frame", G2L["9f"]);
G2L.a2.BorderSizePixel = 0;
G2L.a2.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.a2.AnchorPoint = Vector2.new(1, 0.5);
G2L.a2.Size = UDim2.new(0, 40, 0, 28);
G2L.a2.Position = UDim2.new(1, -10, 0.5, 0);
G2L.a2.Name = "KeybindFrame";
G2L.a3 = Instance.new("TextBox", G2L.a2);
G2L.a3.Name = "KeybindBox";
G2L.a3.BorderSizePixel = 0;
G2L.a3.TextSize = 16;
G2L.a3.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a3.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.a3.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.a3.ClearTextOnFocus = false;
G2L.a3.PlaceholderText = "Keybind";
G2L.a3.Size = UDim2.new(1, -15, 0, 16);
G2L.a3.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.a3.Text = "Q";
G2L.a3.BackgroundTransparency = 1;
G2L.a4 = Instance.new("UICorner", G2L.a2);
G2L.a4.CornerRadius = UDim.new(0, 4);
G2L.a5 = Instance.new("UIStroke", G2L.a2);
G2L.a5.Color = Color3.fromRGB(62, 64, 76);
G2L.a6 = Instance.new("Frame", G2L["86"]);
G2L.a6.BorderSizePixel = 0;
G2L.a6.BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L.a6.Size = UDim2.new(1, -12, 0, 48);
G2L.a6.Position = UDim2.new(0.01, 0, 0.669, 0);
G2L.a6.Name = "Input";
G2L.a7 = Instance.new("UICorner", G2L.a6);
G2L.a7.CornerRadius = UDim.new(0, 4);
G2L.a8 = Instance.new("TextLabel", G2L.a6);
G2L.a8.TextWrapped = true;
G2L.a8.BorderSizePixel = 0;
G2L.a8.TextXAlignment = Enum.TextXAlignment.Left;
G2L.a8.TextScaled = true;
G2L.a8.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a8.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.a8.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a8.BackgroundTransparency = 1;
G2L.a8.AnchorPoint = Vector2.new(0, 0.5);
G2L.a8.Size = UDim2.new(0, 200, 0, 16);
G2L.a8.Text = "Input Element";
G2L.a8.Name = "Title";
G2L.a8.Position = UDim2.new(0, 15, 0.5, 0);
G2L.a9 = Instance.new("Frame", G2L.a6);
G2L.a9.BorderSizePixel = 0;
G2L.a9.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.a9.AnchorPoint = Vector2.new(1, 0.5);
G2L.a9.Size = UDim2.new(0, 125, 0, 28);
G2L.a9.Position = UDim2.new(1, -10, 0.5, 0);
G2L.a9.Name = "InputFrame";
G2L.aa = Instance.new("TextBox", G2L.a9);
G2L.aa.CursorPosition = -1;
G2L.aa.Name = "InputBox";
G2L.aa.BorderSizePixel = 0;
G2L.aa.TextSize = 16;
G2L.aa.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.aa.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.aa.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.aa.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.aa.ClearTextOnFocus = false;
G2L.aa.PlaceholderText = "Dynamic Input";
G2L.aa.Size = UDim2.new(1, -15, 0, 16);
G2L.aa.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.aa.Text = "";
G2L.aa.BackgroundTransparency = 1;
G2L.ab = Instance.new("UICorner", G2L.a9);
G2L.ab.CornerRadius = UDim.new(0, 4);
G2L.ac = Instance.new("UIStroke", G2L.a9);
G2L.ac.Color = Color3.fromRGB(62, 64, 76);
G2L.ad = Instance.new("Frame", G2L["86"]);
G2L.ad.BorderSizePixel = 0;
G2L.ad.BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L.ad.Size = UDim2.new(1, -10, 0, 150);
G2L.ad.Position = UDim2.new(0.01, 0, 0.573, 0);
G2L.ad.Name = "ColorPicker";
G2L.ae = Instance.new("UICorner", G2L.ad);
G2L.ae.CornerRadius = UDim.new(0, 4);
G2L.af = Instance.new("TextButton", G2L.ad);
G2L.af.BorderSizePixel = 0;
G2L.af.TextTransparency = 1;
G2L.af.TextSize = 14;
G2L.af.TextColor3 = Color3.fromRGB(0, 0, 0);
G2L.af.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.af.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.af.ZIndex = 5;
G2L.af.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.af.BackgroundTransparency = 1;
G2L.af.Size = UDim2.new(0.574, 0, 1, 0);
G2L.af.Text = "";
G2L.af.Name = "Interact";
G2L.af.Position = UDim2.new(0.289, 0, 0.5, 0);
G2L.b0 = Instance.new("Frame", G2L.ad);
G2L.b0.BorderSizePixel = 0;
G2L.b0.BackgroundColor3 = Color3.fromRGB(106, 255, 0);
G2L.b0.AnchorPoint = Vector2.new(1, 0);
G2L.b0.Size = UDim2.new(0, 180, 0, 90);
G2L.b0.Position = UDim2.new(0, 455, 0, 15);
G2L.b0.Name = "CPBackground";
G2L.b1 = Instance.new("ImageButton", G2L.b0);
G2L.b1.BorderSizePixel = 0;
G2L.b1.ImageTransparency = 0.1;
G2L.b1.BackgroundTransparency = 1;
G2L.b1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.b1.ZIndex = 2;
G2L.b1.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b1.Image = getImageAsset("shadeGradientFlipped.png", "rbxassetid://11413591840");
G2L.b1.Size = UDim2.new(1, 0, 1, 0);
G2L.b1.Name = "MainCP";
G2L.b1.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b2 = Instance.new("UICorner", G2L.b1);
G2L.b2.CornerRadius = UDim.new(0, 8);
G2L.b3 = Instance.new("ImageButton", G2L.b1);
G2L.b3.Active = false;
G2L.b3.BorderSizePixel = 0;
G2L.b3.BackgroundTransparency = 1;
G2L.b3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.b3.ImageColor3 = Color3.fromRGB(36, 80, 0);
G2L.b3.ZIndex = 3;
G2L.b3.Image = getImageAsset("DotCrosshair.png", "rbxassetid://3259050989");
G2L.b3.Size = UDim2.new(0, 60, 0, 60);
G2L.b3.Name = "MainPoint";
G2L.b3.Position = UDim2.new(0.183, 0, 0.249, 0);
G2L.b4 = Instance.new("UICorner", G2L.b0);
G2L.b4.CornerRadius = UDim.new(0, 4);
G2L.b5 = Instance.new("Frame", G2L.b0);
G2L.b5.BorderSizePixel = 0;
G2L.b5.BackgroundColor3 = Color3.fromRGB(106, 255, 0);
G2L.b5.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b5.Size = UDim2.new(1, 0, 1, 0);
G2L.b5.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b5.Name = "Display";
G2L.b6 = Instance.new("UICorner", G2L.b5);
G2L.b6.CornerRadius = UDim.new(0, 4);
G2L.b7 = Instance.new("Frame", G2L.b5);
G2L.b7.BorderSizePixel = 0;
G2L.b7.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L.b7.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b7.Size = UDim2.new(1, 0, 1, 0);
G2L.b7.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b7.BackgroundTransparency = 0.75;
G2L.b8 = Instance.new("UICorner", G2L.b7);
G2L.b8.CornerRadius = UDim.new(0, 4);
G2L.b9 = Instance.new("Frame", G2L.ad);
G2L.b9.ZIndex = 10;
G2L.b9.BorderSizePixel = 0;
G2L.b9.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.b9.Size = UDim2.new(0, 125, 0, 32);
G2L.b9.Position = UDim2.new(0, 20, 0, 75);
G2L.b9.Name = "HexInput";
G2L.ba = Instance.new("UICorner", G2L.b9);
G2L.ba.CornerRadius = UDim.new(0, 4);
G2L.bb = Instance.new("TextBox", G2L.b9);
G2L.bb.CursorPosition = -1;
G2L.bb.Name = "InputBox";
G2L.bb.TextXAlignment = Enum.TextXAlignment.Left;
G2L.bb.ZIndex = 10;
G2L.bb.BorderSizePixel = 0;
G2L.bb.TextSize = 16;
G2L.bb.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.bb.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.bb.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.bb.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.bb.ClearTextOnFocus = false;
G2L.bb.PlaceholderText = "hex";
G2L.bb.Size = UDim2.new(0.98, -15, 0, 16);
G2L.bb.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.bb.Text = "";
G2L.bb.BackgroundTransparency = 1;
G2L.bc = Instance.new("UIStroke", G2L.b9);
G2L.bc.Color = Color3.fromRGB(62, 64, 76);
G2L.bd = Instance.new("CanvasGroup", G2L.ad);
G2L.bd.BorderSizePixel = 0;
G2L.bd.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.bd.AnchorPoint = Vector2.new(1, 0);
G2L.bd.Size = UDim2.new(0, 180, 0, 14);
G2L.bd.ClipsDescendants = true;
G2L.bd.Name = "ColorSlider";
G2L.bd.Position = UDim2.new(0, 455, 0, 105);
G2L.be = Instance.new("UIGradient", G2L.bd);
G2L.be.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(0.06, Color3.fromRGB(255, 93, 0)),
	ColorSequenceKeypoint.new(0.11, Color3.fromRGB(255, 178, 0)),
	ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(0.22, Color3.fromRGB(177, 255, 0)),
	ColorSequenceKeypoint.new(0.28, Color3.fromRGB(91, 255, 0)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 9)),
	ColorSequenceKeypoint.new(0.39, Color3.fromRGB(0, 255, 94)),
	ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 255, 179)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(0.56, Color3.fromRGB(0, 175, 255)),
	ColorSequenceKeypoint.new(0.61, Color3.fromRGB(0, 90, 255)),
	ColorSequenceKeypoint.new(0.67, Color3.fromRGB(10, 0, 255)),
	ColorSequenceKeypoint.new(0.72, Color3.fromRGB(96, 0, 255)),
	ColorSequenceKeypoint.new(0.78, Color3.fromRGB(181, 0, 255)),
	ColorSequenceKeypoint.new(0.84, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(0.89, Color3.fromRGB(255, 0, 174)),
	ColorSequenceKeypoint.new(0.95, Color3.fromRGB(255, 0, 88)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
});
G2L.bf = Instance.new("ImageButton", G2L.bd);
G2L.bf.Active = false;
G2L.bf.BorderSizePixel = 0;
G2L.bf.BackgroundTransparency = 1;
G2L.bf.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.bf.ImageColor3 = Color3.fromRGB(0, 255, 0);
G2L.bf.ZIndex = 2;
G2L.bf.AnchorPoint = Vector2.new(0, 0.5);
G2L.bf.Image = getImageAsset("DotCrosshair.png", "rbxassetid://3259050989");
G2L.bf.Size = UDim2.new(0, 60, 0, 60);
G2L.bf.Name = "SliderPoint";
G2L.bf.Position = UDim2.new(0.182, 0, 0.5, 0);
G2L.c0 = Instance.new("TextLabel", G2L.bd);
G2L.c0.BorderSizePixel = 0;
G2L.c0.TextSize = 14;
G2L.c0.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L.c0.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.c0.TextColor3 = Color3.fromRGB(0, 0, 0);
G2L.c0.BackgroundTransparency = 0.8;
G2L.c0.Size = UDim2.new(1, 0, 1, 0);
G2L.c0.Text = "";
G2L.c0.Name = "TintAdder";
G2L.c1 = Instance.new("UICorner", G2L.c0);
G2L.c1.CornerRadius = UDim.new(0, 4);
G2L.c2 = Instance.new("UICorner", G2L.bd);
G2L.c2.CornerRadius = UDim.new(0, 4);
G2L.c3 = Instance.new("TextLabel", G2L.ad);
G2L.c3.TextWrapped = true;
G2L.c3.ZIndex = 3;
G2L.c3.BorderSizePixel = 0;
G2L.c3.TextXAlignment = Enum.TextXAlignment.Left;
G2L.c3.TextScaled = true;
G2L.c3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c3.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.c3.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.c3.BackgroundTransparency = 1;
G2L.c3.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.c3.Size = UDim2.new(0, 240, 0, 16);
G2L.c3.Text = "Color Picker";
G2L.c3.Name = "Title";
G2L.c3.Position = UDim2.new(0, 140, 0, 25);
G2L.c4 = Instance.new("Frame", G2L.ad);
G2L.c4.BorderSizePixel = 0;
G2L.c4.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c4.Size = UDim2.new(0, 240, 0, 30);
G2L.c4.Position = UDim2.new(0, 20, 0, 45);
G2L.c4.Name = "RGB";
G2L.c4.BackgroundTransparency = 1;
G2L.c5 = Instance.new("UIListLayout", G2L.c4);
G2L.c5.Padding = UDim.new(0, 8);
G2L.c5.SortOrder = Enum.SortOrder.LayoutOrder;
G2L.c5.FillDirection = Enum.FillDirection.Horizontal;
G2L.c6 = Instance.new("Frame", G2L.c4);
G2L.c6.ZIndex = 10;
G2L.c6.BorderSizePixel = 0;
G2L.c6.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.c6.AnchorPoint = Vector2.new(1, 0.5);
G2L.c6.Size = UDim2.new(0, 56, 0, 28);
G2L.c6.Position = UDim2.new(0.36, -7, 0.5, 0);
G2L.c6.Name = "GInput";
G2L.c6.LayoutOrder = 1;
G2L.c7 = Instance.new("UICorner", G2L.c6);
G2L.c7.CornerRadius = UDim.new(0, 4);
G2L.c8 = Instance.new("TextBox", G2L.c6);
G2L.c8.Name = "InputBox";
G2L.c8.TextXAlignment = Enum.TextXAlignment.Left;
G2L.c8.ZIndex = 10;
G2L.c8.BorderSizePixel = 0;
G2L.c8.TextSize = 14;
G2L.c8.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.c8.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c8.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.c8.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.c8.ClearTextOnFocus = false;
G2L.c8.PlaceholderText = "G";
G2L.c8.Size = UDim2.new(0.874, -15, 0, 16);
G2L.c8.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.c8.Text = "";
G2L.c8.BackgroundTransparency = 1;
G2L.c9 = Instance.new("UIStroke", G2L.c6);
G2L.c9.Color = Color3.fromRGB(62, 64, 76);
G2L.ca = Instance.new("Frame", G2L.c4);
G2L.ca.ZIndex = 10;
G2L.ca.BorderSizePixel = 0;
G2L.ca.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.ca.AnchorPoint = Vector2.new(1, 0.5);
G2L.ca.Size = UDim2.new(0, 56, 0, 28);
G2L.ca.Position = UDim2.new(0.182, -5, 0.5, 0);
G2L.ca.Name = "RInput";
G2L.cb = Instance.new("UICorner", G2L.ca);
G2L.cb.CornerRadius = UDim.new(0, 4);
G2L.cc = Instance.new("TextBox", G2L.ca);
G2L.cc.Name = "InputBox";
G2L.cc.TextXAlignment = Enum.TextXAlignment.Left;
G2L.cc.ZIndex = 10;
G2L.cc.BorderSizePixel = 0;
G2L.cc.TextSize = 14;
G2L.cc.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.cc.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.cc.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.cc.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.cc.ClearTextOnFocus = false;
G2L.cc.PlaceholderText = "R";
G2L.cc.Size = UDim2.new(0.874, -15, 0, 16);
G2L.cc.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.cc.Text = "";
G2L.cc.BackgroundTransparency = 1;
G2L.cd = Instance.new("UIStroke", G2L.ca);
G2L.cd.Color = Color3.fromRGB(62, 64, 76);
G2L.ce = Instance.new("Frame", G2L.c4);
G2L.ce.ZIndex = 10;
G2L.ce.BorderSizePixel = 0;
G2L.ce.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.ce.AnchorPoint = Vector2.new(1, 0.5);
G2L.ce.Size = UDim2.new(0, 56, 0, 28);
G2L.ce.Position = UDim2.new(0.928, -5, 0.465, 0);
G2L.ce.Name = "BInput";
G2L.ce.LayoutOrder = 2;
G2L.cf = Instance.new("UICorner", G2L.ce);
G2L.cf.CornerRadius = UDim.new(0, 4);
G2L.d0 = Instance.new("TextBox", G2L.ce);
G2L.d0.Name = "InputBox";
G2L.d0.TextXAlignment = Enum.TextXAlignment.Left;
G2L.d0.ZIndex = 10;
G2L.d0.BorderSizePixel = 0;
G2L.d0.TextSize = 14;
G2L.d0.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.d0.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.d0.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.d0.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.d0.ClearTextOnFocus = false;
G2L.d0.PlaceholderText = "B";
G2L.d0.Size = UDim2.new(0.874, -15, 0, 16);
G2L.d0.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.d0.Text = "";
G2L.d0.BackgroundTransparency = 1;
G2L.d1 = Instance.new("UIStroke", G2L.ce);
G2L.d1.Color = Color3.fromRGB(62, 64, 76);
G2L.d2 = Instance.new("Frame", G2L.ad);
G2L.d2.ZIndex = 5;
G2L.d2.BorderSizePixel = 0;
G2L.d2.BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L.d2.Size = UDim2.new(0, 240, 0, 32);
G2L.d2.Position = UDim2.new(0, 20, 0, 115);
G2L.d2.Name = "RGBToggle";
G2L.d3 = Instance.new("UICorner", G2L.d2);
G2L.d3.CornerRadius = UDim.new(0, 4);
G2L.d4 = Instance.new("UIStroke", G2L.d2);
G2L.d4.Color = Color3.fromRGB(62, 64, 76);
G2L.d4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.d5 = Instance.new("TextLabel", G2L.d2);
G2L.d5.TextWrapped = true;
G2L.d5.ZIndex = 5;
G2L.d5.BorderSizePixel = 0;
G2L.d5.TextXAlignment = Enum.TextXAlignment.Left;
G2L.d5.TextScaled = true;
G2L.d5.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.d5.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.d5.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.d5.BackgroundTransparency = 1;
G2L.d5.AnchorPoint = Vector2.new(0, 0.5);
G2L.d5.Size = UDim2.new(1, -60, 0, 16);
G2L.d5.Text = "RGB Cycle";
G2L.d5.Name = "Title";
G2L.d5.Position = UDim2.new(0, 12, 0.5, 0);
G2L.d6 = Instance.new("TextButton", G2L.d2);
G2L.d6.BorderSizePixel = 0;
G2L.d6.TextTransparency = 1;
G2L.d6.TextSize = 14;
G2L.d6.TextColor3 = Color3.fromRGB(0, 0, 0);
G2L.d6.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.d6.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.d6.ZIndex = 6;
G2L.d6.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.d6.BackgroundTransparency = 1;
G2L.d6.Size = UDim2.new(1, 0, 1, 0);
G2L.d6.Text = "";
G2L.d6.Name = "Interact";
G2L.d6.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.d7 = Instance.new("Frame", G2L.d2);
G2L.d7.ZIndex = 6;
G2L.d7.BorderSizePixel = 0;
G2L.d7.BackgroundColor3 = Color3.fromRGB(28, 29, 37);
G2L.d7.AnchorPoint = Vector2.new(1, 0.5);
G2L.d7.Size = UDim2.new(0, 45, 0, 22);
G2L.d7.Position = UDim2.new(1, -12, 0.5, 0);
G2L.d7.Name = "Switch";
G2L.d8 = Instance.new("UICorner", G2L.d7);
G2L.d8.CornerRadius = UDim.new(0.5, 0);
G2L.d9 = Instance.new("UIStroke", G2L.d7);
G2L.d9.Color = Color3.fromRGB(62, 64, 76);
G2L.da = Instance.new("Frame", G2L.d7);
G2L.da.ZIndex = 7;
G2L.da.BorderSizePixel = 0;
G2L.da.BackgroundColor3 = Color3.fromRGB(102, 104, 120);
G2L.da.AnchorPoint = Vector2.new(0, 0.5);
G2L.da.Size = UDim2.new(0, 18, 0, 18);
G2L.da.Position = UDim2.new(0, 2, 0.5, 0);
G2L.da.Name = "Indicator";
G2L.db = Instance.new("UICorner", G2L.da);
G2L.db.CornerRadius = UDim.new(0.5, 0);
G2L.dc = Instance.new("UIStroke", G2L.da);
G2L.dc.Color = Color3.fromRGB(72, 74, 88);
G2L.dd = Instance.new("Frame", G2L["86"]);
G2L.dd.BorderSizePixel = 0;
G2L.dd.BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L.dd.Size = UDim2.new(1, -12, 0, 44);
G2L.dd.Name = "Button";
G2L.de = Instance.new("UICorner", G2L.dd);
G2L.de.CornerRadius = UDim.new(0, 4);
G2L.df = Instance.new("TextLabel", G2L.dd);
G2L.df.TextWrapped = true;
G2L.df.BorderSizePixel = 0;
G2L.df.TextXAlignment = Enum.TextXAlignment.Left;
G2L.df.TextScaled = true;
G2L.df.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.df.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.df.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.df.BackgroundTransparency = 1;
G2L.df.AnchorPoint = Vector2.new(0, 0.5);
G2L.df.Size = UDim2.new(0, 190, 0, 16);
G2L.df.Text = "Button Name";
G2L.df.Name = "Title";
G2L.df.Position = UDim2.new(0, 15, 0.5, 0);
G2L.e0 = Instance.new("TextButton", G2L.dd);
G2L.e0.BorderSizePixel = 0;
G2L.e0.TextTransparency = 1;
G2L.e0.TextSize = 14;
G2L.e0.TextColor3 = Color3.fromRGB(0, 0, 0);
G2L.e0.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.e0.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e0.ZIndex = 5;
G2L.e0.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.e0.BackgroundTransparency = 1;
G2L.e0.Size = UDim2.new(1, 0, 1, 0);
G2L.e0.Text = "";
G2L.e0.Name = "Interact";
G2L.e0.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.e1 = Instance.new("TextLabel", G2L.dd);
G2L.e1.TextWrapped = true;
G2L.e1.BorderSizePixel = 0;
G2L.e1.TextSize = 14;
G2L.e1.TextXAlignment = Enum.TextXAlignment.Right;
G2L.e1.TextTransparency = 0.8;
G2L.e1.TextScaled = true;
G2L.e1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.e1.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e1.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.e1.BackgroundTransparency = 1;
G2L.e1.AnchorPoint = Vector2.new(1, 0.5);
G2L.e1.Size = UDim2.new(0, 110, 0, 14);
G2L.e1.Text = "button";
G2L.e1.Name = "ElementIndicator";
G2L.e1.Position = UDim2.new(1, -15, 0.5, 0);
G2L.e2 = Instance.new("UICorner", G2L["76"]);
G2L.e2.CornerRadius = UDim.new(0, 4);
G2L.e3 = Instance.new("UIGradient", G2L["76"]);
G2L.e3.Rotation = 90;
G2L.e3.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L.e4 = Instance.new("Frame", G2L["75"]);
G2L.e4.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L.e4.Size = UDim2.new(1, 0, 0, 44);
G2L.e4.Name = "Topbar";
G2L["settings_header_accent"] = Instance.new("Frame", G2L.e4);
G2L["settings_header_accent"].Name = "HeaderAccent";
G2L["settings_header_accent"].BorderSizePixel = 0;
G2L["settings_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["settings_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["settings_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["settings_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["settings_header_accent_corner"] = Instance.new("UICorner", G2L["settings_header_accent"]);
G2L["settings_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["settings_header_divider"] = Instance.new("Frame", G2L.e4);
G2L["settings_header_divider"].Name = "HeaderDivider";
G2L["settings_header_divider"].BorderSizePixel = 0;
G2L["settings_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["settings_header_divider"].BackgroundTransparency = 0.9;
G2L["settings_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["settings_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L.e4.BackgroundTransparency = 0.12;
G2L["settings_topbar_gradient"] = Instance.new("UIGradient", G2L.e4);
G2L["settings_topbar_gradient"].Name = "TopbarGradient";
G2L["settings_topbar_gradient"].Rotation = 90;
G2L["settings_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L.e5 = Instance.new("TextButton", G2L.e4);
G2L.e5.BorderSizePixel = 0;
G2L.e5.TextSize = 16;
G2L.e5.TextColor3 = Color3.fromRGB(255, 205, 212);
G2L.e5.BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L.e5.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e5.AnchorPoint = Vector2.new(1, 0.5);
G2L.e5.BackgroundTransparency = 0.08;
G2L.e5.Size = UDim2.new(0, 28, 0, 28);
G2L.e5.Text = "x";
G2L.e5.Name = "Exit";
G2L.e5.Position = UDim2.new(1, -10, 0.5, 0);
G2L.e6 = Instance.new("UICorner", G2L.e5);
G2L.e6.CornerRadius = UDim.new(0, 5);
G2L.e7 = Instance.new("UIStroke", G2L.e5);
G2L.e7.Thickness = 1;
G2L.e7.Color = Color3.fromRGB(155, 100, 255);
G2L.e7.Transparency = 0.38;
G2L.e7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.e7.Name = "UIStroker";
G2L.e8 = Instance.new("TextButton", G2L.e4);
G2L.e8.BorderSizePixel = 0;
G2L.e8.TextSize = 16;
G2L.e8.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.e8.BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L.e8.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e8.AnchorPoint = Vector2.new(1, 0.5);
G2L.e8.BackgroundTransparency = 0.18;
G2L.e8.Size = UDim2.new(0, 28, 0, 28);
G2L.e8.Text = "minus";
G2L.e8.Name = "Minimize";
G2L.e8.Position = UDim2.new(1, -78, 0.5, 0);
G2L.e9 = Instance.new("UICorner", G2L.e8);
G2L.e9.CornerRadius = UDim.new(0, 5);
G2L.ea = Instance.new("UIStroke", G2L.e8);
G2L.ea.Thickness = 1;
G2L.ea.Color = Color3.fromRGB(155, 100, 255);
G2L.ea.Transparency = 0.38;
G2L.ea.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ea.Name = "UIStroker";
G2L["settings_maximize"] = Instance.new("TextButton", G2L.e4);
G2L["settings_maximize"].BorderSizePixel = 0;
G2L["settings_maximize"].TextSize = 16;
G2L["settings_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["settings_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["settings_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["settings_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["settings_maximize"].BackgroundTransparency = 0.18;
G2L["settings_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["settings_maximize"].Text = "square-corner-line";
G2L["settings_maximize"].Name = "Maximize";
G2L["settings_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["settings_maximize_corner"] = Instance.new("UICorner", G2L["settings_maximize"]);
G2L["settings_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["settings_maximize_stroke"] = Instance.new("UIStroke", G2L["settings_maximize"]);
G2L["settings_maximize_stroke"].Thickness = 1;
G2L["settings_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["settings_maximize_stroke"].Transparency = 0.38;
G2L["settings_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["settings_maximize_stroke"].Name = "UIStroker";
G2L.eb = Instance.new("TextLabel", G2L.e4);
G2L.eb.TextWrapped = true;
G2L.eb.TextTruncate = Enum.TextTruncate.AtEnd;
G2L.eb.TextXAlignment = Enum.TextXAlignment.Center;
G2L.eb.BorderSizePixel = 0;
G2L.eb.TextSize = 18;
G2L.eb.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.eb.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.eb.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.eb.BackgroundTransparency = 1;
G2L.eb.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.eb.Size = UDim2.new(0, 180, 1, 0);
G2L.eb.Text = "Settings";
G2L.eb.Name = "Title";
G2L.eb.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.e4t = Instance.new("TextBox", G2L.e4);
G2L.e4t.Name = "TranslateInput";
G2L.e4t.BorderSizePixel = 0;
G2L.e4t.TextSize = 14;
G2L.e4t.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.e4t.BackgroundColor3 = Color3.fromRGB(29, 30, 39);
G2L.e4t.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e4t.AnchorPoint = Vector2.new(1, 0.5);
G2L.e4t.PlaceholderText = "Lang";
G2L.e4t.Size = UDim2.new(0, 56, 0, 28);
G2L.e4t.Position = UDim2.new(1, -198, 0.5, 0);
G2L.e4t.Text = "EN";
G2L.e4u = Instance.new("UICorner", G2L.e4t);
G2L.e4u.CornerRadius = UDim.new(0, 5);
G2L.e4v = Instance.new("UIStroke", G2L.e4t);
G2L.e4v.Thickness = 1;
G2L.e4v.Color = Color3.fromRGB(155, 100, 255);
G2L.e4v.Transparency = 0.38;
G2L.e4v.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.e4w = Instance.new("TextButton", G2L.e4);
G2L.e4w.BorderSizePixel = 0;
G2L.e4w.TextSize = 14;
G2L.e4w.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.e4w.BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L.e4w.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e4w.AnchorPoint = Vector2.new(1, 0.5);
G2L.e4w.BackgroundTransparency = 0.12;
G2L.e4w.Size = UDim2.new(0, 86, 0, 28);
G2L.e4w.Text = "Translate";
G2L.e4w.Name = "Translate";
G2L.e4w.Position = UDim2.new(1, -106, 0.5, 0);
G2L.e4x = Instance.new("UICorner", G2L.e4w);
G2L.e4x.CornerRadius = UDim.new(0, 5);
G2L.e4y = Instance.new("UIStroke", G2L.e4w);
G2L.e4y.Thickness = 1;
G2L.e4y.Color = Color3.fromRGB(155, 100, 255);
G2L.e4y.Transparency = 0.38;
G2L.e4y.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ec = Instance.new("UICorner", G2L.e4);
G2L.ec.CornerRadius = UDim.new(0, 10);
G2L.ed = Instance.new("UIStroke", G2L.e4);
G2L.ed.Thickness = 1;
G2L.ed.Color = Color3.fromRGB(155, 100, 255);
G2L.ed.Transparency = 0.38;
G2L.ed.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ed.Name = "UIStroker";
G2L.ee = Instance.new("UICorner", G2L["75"]);
G2L.ee.CornerRadius = UDim.new(0, 10);
G2L.ef = Instance.new("UIGradient", G2L["75"]);
G2L.ef.Rotation = 90;
G2L.ef.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L.f0 = Instance.new("UIStroke", G2L["75"]);
G2L.f0.Thickness = 1;
G2L.f0.Color = Color3.fromRGB(155, 100, 255);
G2L.f0.Transparency = 0.38;
G2L.f0.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f0.Name = "UIStroker";
G2L.f1 = Instance.new("Frame", G2L["1"]);
G2L.f1.BorderSizePixel = 0;
G2L.f1.BackgroundColor3 = Color3.fromRGB(18, 19, 25);
G2L.f1.Size = UDim2.new(0, 640, 0, 430);
G2L.f1.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.f1.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.f1.Name = "SuchWaypoint";
G2L.f1.Visible = false;
G2L.f1.BackgroundTransparency = 0.1;
G2L.f1.ClipsDescendants = true;
G2L["waypoint_size_constraint"] = Instance.new("UISizeConstraint", G2L.f1);
G2L["waypoint_size_constraint"].MinSize = Vector2.new(320, 270);
G2L.f2 = Instance.new("UICorner", G2L.f1);
G2L.f2.CornerRadius = UDim.new(0, 10);
G2L.f3 = Instance.new("UIGradient", G2L.f1);
G2L.f3.Rotation = 90;
G2L.f3.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 20, 26)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 22))
});
G2L.f4 = Instance.new("UIStroke", G2L.f1);
G2L.f4.Thickness = 1;
G2L.f4.Color = Color3.fromRGB(156, 101, 255);
G2L.f5 = Instance.new("Frame", G2L.f1);
G2L.f5.BackgroundColor3 = Color3.fromRGB(22, 23, 30);
G2L.f5.Size = UDim2.new(1, 0, 0, 44);
G2L.f5.Name = "Topbar";
G2L["waypoint_header_accent"] = Instance.new("Frame", G2L.f5);
G2L["waypoint_header_accent"].Name = "HeaderAccent";
G2L["waypoint_header_accent"].BorderSizePixel = 0;
G2L["waypoint_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["waypoint_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["waypoint_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["waypoint_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["waypoint_header_accent_corner"] = Instance.new("UICorner", G2L["waypoint_header_accent"]);
G2L["waypoint_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["waypoint_header_divider"] = Instance.new("Frame", G2L.f5);
G2L["waypoint_header_divider"].Name = "HeaderDivider";
G2L["waypoint_header_divider"].BorderSizePixel = 0;
G2L["waypoint_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_header_divider"].BackgroundTransparency = 0.9;
G2L["waypoint_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["waypoint_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L.f5.BackgroundTransparency = 0.12;
G2L["waypoint_topbar_gradient"] = Instance.new("UIGradient", G2L.f5);
G2L["waypoint_topbar_gradient"].Name = "TopbarGradient";
G2L["waypoint_topbar_gradient"].Rotation = 90;
G2L["waypoint_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L.f6 = Instance.new("UICorner", G2L.f5);
G2L.f6.CornerRadius = UDim.new(0, 10);
G2L.f7 = Instance.new("UIStroke", G2L.f5);
G2L.f7.Thickness = 1;
G2L.f7.Color = Color3.fromRGB(156, 101, 255);
G2L.f7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f8 = Instance.new("TextButton", G2L.f5);
G2L.f8.BorderSizePixel = 0;
G2L.f8.TextSize = 16;
G2L.f8.TextColor3 = Color3.fromRGB(255, 205, 212);
G2L.f8.BackgroundColor3 = Color3.fromRGB(186, 56, 56);
G2L.f8.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.f8.AnchorPoint = Vector2.new(1, 0.5);
G2L.f8.BackgroundTransparency = 0.08;
G2L.f8.Size = UDim2.new(0, 28, 0, 28);
G2L.f8.Text = "x";
G2L.f8.Name = "Exit";
G2L.f8.Position = UDim2.new(1, -10, 0.5, 0);
G2L.f9 = Instance.new("UICorner", G2L.f8);
G2L.f9.CornerRadius = UDim.new(0, 5);
G2L.fa = Instance.new("UIStroke", G2L.f8);
G2L.fa.Thickness = 1;
G2L.fa.Color = Color3.fromRGB(156, 101, 255);
G2L.fa.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.fb = Instance.new("TextButton", G2L.f5);
G2L.fb.BorderSizePixel = 0;
G2L.fb.TextSize = 16;
G2L.fb.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.fb.BackgroundColor3 = Color3.fromRGB(56, 56, 66);
G2L.fb.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.fb.AnchorPoint = Vector2.new(1, 0.5);
G2L.fb.BackgroundTransparency = 0.18;
G2L.fb.Size = UDim2.new(0, 28, 0, 28);
G2L.fb.Text = "minus";
G2L.fb.Name = "Minimize";
G2L.fb.Position = UDim2.new(1, -78, 0.5, 0);
G2L.fc = Instance.new("UICorner", G2L.fb);
G2L.fc.CornerRadius = UDim.new(0, 5);
G2L.fd = Instance.new("UIStroke", G2L.fb);
G2L.fd.Thickness = 1;
G2L.fd.Color = Color3.fromRGB(156, 101, 255);
G2L.fd.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_maximize"] = Instance.new("TextButton", G2L.f5);
G2L["waypoint_maximize"].BorderSizePixel = 0;
G2L["waypoint_maximize"].TextSize = 16;
G2L["waypoint_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["waypoint_maximize"].BackgroundColor3 = Color3.fromRGB(56, 56, 66);
G2L["waypoint_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["waypoint_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["waypoint_maximize"].BackgroundTransparency = 0.18;
G2L["waypoint_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["waypoint_maximize"].Text = "square-corner-line";
G2L["waypoint_maximize"].Name = "Maximize";
G2L["waypoint_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["waypoint_maximize_corner"] = Instance.new("UICorner", G2L["waypoint_maximize"]);
G2L["waypoint_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_maximize_stroke"] = Instance.new("UIStroke", G2L["waypoint_maximize"]);
G2L["waypoint_maximize_stroke"].Thickness = 1;
G2L["waypoint_maximize_stroke"].Color = Color3.fromRGB(156, 101, 255);
G2L["waypoint_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_maximize_stroke"].Name = "UIStroker";
G2L.fe = Instance.new("TextLabel", G2L.f5);
G2L.fe.TextWrapped = true;
G2L.fe.TextTruncate = Enum.TextTruncate.AtEnd;
G2L.fe.TextXAlignment = Enum.TextXAlignment.Center;
G2L.fe.BorderSizePixel = 0;
G2L.fe.TextSize = 18;
G2L.fe.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L.fe.TextColor3 = Color3.fromRGB(233, 235, 243);
G2L.fe.BackgroundTransparency = 1;
G2L.fe.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.fe.Size = UDim2.new(1, -150, 1, 0);
G2L.fe.Text = "NA Waypoints";
G2L.fe.Name = "Title";
G2L.fe.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.ff = Instance.new("Frame", G2L.f1);
G2L.ff.BorderSizePixel = 0;
G2L.ff.BackgroundColor3 = Color3.fromRGB(22, 23, 30);
G2L.ff.AnchorPoint = Vector2.new(0.5, 1);
G2L.ff.ClipsDescendants = true;
G2L.ff.Size = UDim2.new(1, -20, 1, -66);
G2L.ff.Position = UDim2.new(0.5, 0, 1, -10);
G2L.ff.Name = "Container";
G2L.ff.BackgroundTransparency = 0.18;
G2L["100"] = Instance.new("UICorner", G2L.ff);
G2L["100"].CornerRadius = UDim.new(0, 4);
G2L["101"] = Instance.new("UIGradient", G2L.ff);
G2L["101"].Rotation = 90;
G2L["101"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 27, 35)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 20, 26))
});
G2L["102"] = Instance.new("TextBox", G2L.ff);
G2L["102"].CursorPosition = -1;
G2L["102"].Name = "Filter";
G2L["102"].PlaceholderColor3 = Color3.fromRGB(156, 156, 166);
G2L["102"].BorderSizePixel = 0;
G2L["102"].TextSize = 16;
G2L["102"].TextColor3 = Color3.fromRGB(233, 235, 243);
G2L["102"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["102"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["102"].AnchorPoint = Vector2.new(0.5, 0);
G2L["102"].PlaceholderText = "Search waypoints...";
G2L["102"].Size = UDim2.new(1, -16, 0, 34);
G2L["102"].Position = UDim2.new(0.5, 0, 0, 50);
G2L["102"].Text = "";
G2L["102"].BackgroundTransparency = 0.22;
G2L["103"] = Instance.new("UICorner", G2L["102"]);
G2L["103"].CornerRadius = UDim.new(0, 5);
G2L["104"] = Instance.new("UIStroke", G2L["102"]);
G2L["104"].Thickness = 1;
G2L["104"].Color = Color3.fromRGB(156, 101, 255);
G2L["104"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_name_input"] = Instance.new("TextBox", G2L.ff);
G2L["waypoint_name_input"].Name = "NameInput";
G2L["waypoint_name_input"].PlaceholderColor3 = Color3.fromRGB(156, 156, 166);
G2L["waypoint_name_input"].BorderSizePixel = 0;
G2L["waypoint_name_input"].TextSize = 14;
G2L["waypoint_name_input"].TextColor3 = Color3.fromRGB(233, 235, 243);
G2L["waypoint_name_input"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["waypoint_name_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["waypoint_name_input"].ClearTextOnFocus = false;
G2L["waypoint_name_input"].PlaceholderText = "Waypoint name";
G2L["waypoint_name_input"].Size = UDim2.new(0.24, -6, 0, 34);
G2L["waypoint_name_input"].Position = UDim2.new(0, 8, 0, 8);
G2L["waypoint_name_input"].Text = "";
G2L["waypoint_name_input"].BackgroundTransparency = 0.22;
G2L["waypoint_name_input_corner"] = Instance.new("UICorner", G2L["waypoint_name_input"]);
G2L["waypoint_name_input_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_name_input_stroke"] = Instance.new("UIStroke", G2L["waypoint_name_input"]);
G2L["waypoint_name_input_stroke"].Thickness = 1;
G2L["waypoint_name_input_stroke"].Color = Color3.fromRGB(156, 101, 255);
G2L["waypoint_name_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_coord_input"] = Instance.new("TextBox", G2L.ff);
G2L["waypoint_coord_input"].Name = "CoordInput";
G2L["waypoint_coord_input"].PlaceholderColor3 = Color3.fromRGB(156, 156, 166);
G2L["waypoint_coord_input"].BorderSizePixel = 0;
G2L["waypoint_coord_input"].TextSize = 14;
G2L["waypoint_coord_input"].TextColor3 = Color3.fromRGB(233, 235, 243);
G2L["waypoint_coord_input"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["waypoint_coord_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["waypoint_coord_input"].ClearTextOnFocus = false;
G2L["waypoint_coord_input"].PlaceholderText = "X, Y, Z";
G2L["waypoint_coord_input"].Size = UDim2.new(0.34, -8, 0, 34);
G2L["waypoint_coord_input"].Position = UDim2.new(0.24, 4, 0, 8);
G2L["waypoint_coord_input"].Text = "";
G2L["waypoint_coord_input"].BackgroundTransparency = 0.22;
G2L["waypoint_coord_input_corner"] = Instance.new("UICorner", G2L["waypoint_coord_input"]);
G2L["waypoint_coord_input_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_coord_input_stroke"] = Instance.new("UIStroke", G2L["waypoint_coord_input"]);
G2L["waypoint_coord_input_stroke"].Thickness = 1;
G2L["waypoint_coord_input_stroke"].Color = Color3.fromRGB(156, 101, 255);
G2L["waypoint_coord_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_current_btn"] = Instance.new("TextButton", G2L.ff);
G2L["waypoint_current_btn"].Name = "CurrentBtn";
G2L["waypoint_current_btn"].BorderSizePixel = 0;
G2L["waypoint_current_btn"].TextSize = 13;
G2L["waypoint_current_btn"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["waypoint_current_btn"].BackgroundColor3 = Color3.fromRGB(65, 65, 76);
G2L["waypoint_current_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_current_btn"].AnchorPoint = Vector2.new(0, 0);
G2L["waypoint_current_btn"].BackgroundTransparency = 0.12;
G2L["waypoint_current_btn"].Size = UDim2.new(0.19, -8, 0, 34);
G2L["waypoint_current_btn"].Position = UDim2.new(0.58, 4, 0, 8);
G2L["waypoint_current_btn"].Text = "Current";
G2L["waypoint_current_btn_corner"] = Instance.new("UICorner", G2L["waypoint_current_btn"]);
G2L["waypoint_current_btn_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_current_btn_stroke"] = Instance.new("UIStroke", G2L["waypoint_current_btn"]);
G2L["waypoint_current_btn_stroke"].Thickness = 1;
G2L["waypoint_current_btn_stroke"].Color = Color3.fromRGB(156, 101, 255);
G2L["waypoint_current_btn_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_set_btn"] = Instance.new("TextButton", G2L.ff);
G2L["waypoint_set_btn"].Name = "SetBtn";
G2L["waypoint_set_btn"].BorderSizePixel = 0;
G2L["waypoint_set_btn"].TextSize = 13;
G2L["waypoint_set_btn"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_set_btn"].BackgroundColor3 = Color3.fromRGB(89, 174, 0);
G2L["waypoint_set_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_set_btn"].AnchorPoint = Vector2.new(0, 0);
G2L["waypoint_set_btn"].BackgroundTransparency = 0.12;
G2L["waypoint_set_btn"].Size = UDim2.new(0.23, -12, 0, 34);
G2L["waypoint_set_btn"].Position = UDim2.new(0.77, 4, 0, 8);
G2L["waypoint_set_btn"].Text = "Set";
G2L["waypoint_set_btn_corner"] = Instance.new("UICorner", G2L["waypoint_set_btn"]);
G2L["waypoint_set_btn_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_set_btn_stroke"] = Instance.new("UIStroke", G2L["waypoint_set_btn"]);
G2L["waypoint_set_btn_stroke"].Thickness = 1;
G2L["waypoint_set_btn_stroke"].Color = Color3.fromRGB(156, 101, 255);
G2L["waypoint_set_btn_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["105"] = Instance.new("ScrollingFrame", G2L.ff);
G2L["105"].BorderSizePixel = 0;
G2L["105"].Name = "List";
G2L["105"].AnchorPoint = Vector2.new(0.5, 0);
G2L["105"].Size = UDim2.new(1, -24, 1, -100);
G2L["105"].ScrollBarImageColor3 = Color3.fromRGB(106, 106, 116);
G2L["105"].Position = UDim2.new(0.5, -4, 0, 92);
G2L["105"].ScrollBarThickness = 0;
G2L["105"].ScrollBarImageTransparency = 1;
G2L["105"].BackgroundTransparency = 1;
G2L["106"] = Instance.new("UIListLayout", G2L["105"]);
G2L["106"].Padding = UDim.new(0, 5);
G2L["106"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["107"] = Instance.new("Frame", G2L["105"]);
G2L["107"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["107"].Size = UDim2.new(1, -4, 0, 42);
G2L["107"].Position = UDim2.new(0, 2, 0, 0);
G2L["107"].Name = "WP";
G2L["108"] = Instance.new("UICorner", G2L["107"]);
G2L["108"].CornerRadius = UDim.new(0, 4);
G2L["109"] = Instance.new("TextButton", G2L["107"]);
G2L["109"].TextWrapped = true;
G2L["109"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["109"].TextScaled = true;
G2L["109"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["109"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["109"].BackgroundTransparency = 1;
G2L["109"].Size = UDim2.new(0.38, -8, 1, 0);
G2L["109"].Text = "Loading Waypoint...";
G2L["109"].Name = "WP_Name";
G2L["10a"] = Instance.new("Frame", G2L["107"]);
G2L["10a"].AnchorPoint = Vector2.new(1, 0.5);
G2L["10a"].Size = UDim2.new(0.62, -8, 0, 30);
G2L["10a"].Position = UDim2.new(1, -8, 0.5, 0);
G2L["10a"].Name = "ButtonsHolder";
G2L["10a"].BackgroundTransparency = 1;
G2L["10b"] = Instance.new("UIListLayout", G2L["10a"]);
G2L["10b"].HorizontalAlignment = Enum.HorizontalAlignment.Right;
G2L["10b"].Padding = UDim.new(0, 2);
G2L["10b"].VerticalAlignment = Enum.VerticalAlignment.Center;
G2L["10b"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["10b"].FillDirection = Enum.FillDirection.Horizontal;
G2L["10c"] = Instance.new("TextButton", G2L["10a"]);
G2L["10c"].TextWrapped = true;
G2L["10c"].TextScaled = true;
G2L["10c"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["10c"].BackgroundColor3 = Color3.fromRGB(89, 174, 0);
G2L["10c"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["10c"].Size = UDim2.new(0.12, 0, 1, 0);
G2L["10c"].LayoutOrder = 1;
G2L["10c"].Text = "TP";
G2L["10c"].Name = "TPBtn";
G2L["10d"] = Instance.new("UICorner", G2L["10c"]);
G2L["10d"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_edit_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_edit_btn"].TextWrapped = true;
G2L["waypoint_edit_btn"].TextScaled = true;
G2L["waypoint_edit_btn"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_edit_btn"].BackgroundColor3 = Color3.fromRGB(230, 145, 56);
G2L["waypoint_edit_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_edit_btn"].Size = UDim2.new(0.14, 0, 1, 0);
G2L["waypoint_edit_btn"].LayoutOrder = 2;
G2L["waypoint_edit_btn"].Text = "Edit";
G2L["waypoint_edit_btn"].Name = "EditBtn";
G2L["waypoint_edit_btn_corner"] = Instance.new("UICorner", G2L["waypoint_edit_btn"]);
G2L["waypoint_edit_btn_corner"].CornerRadius = UDim.new(0, 5);
G2L["10e"] = Instance.new("TextButton", G2L["10a"]);
G2L["10e"].TextWrapped = true;
G2L["10e"].TextScaled = true;
G2L["10e"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["10e"].BackgroundColor3 = Color3.fromRGB(0, 125, 207);
G2L["10e"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["10e"].Size = UDim2.new(0.16, 0, 1, 0);
G2L["10e"].LayoutOrder = 5;
G2L["10e"].Text = "Copy";
G2L["10e"].Name = "CopyBtn";
G2L["10f"] = Instance.new("UICorner", G2L["10e"]);
G2L["10f"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_rename_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_rename_btn"].TextWrapped = true;
G2L["waypoint_rename_btn"].TextScaled = true;
G2L["waypoint_rename_btn"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_rename_btn"].BackgroundColor3 = Color3.fromRGB(145, 85, 255);
G2L["waypoint_rename_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_rename_btn"].Size = UDim2.new(0.20, 0, 1, 0);
G2L["waypoint_rename_btn"].LayoutOrder = 3;
G2L["waypoint_rename_btn"].Text = "Rename";
G2L["waypoint_rename_btn"].Name = "RenameBtn";
G2L["waypoint_rename_btn_corner"] = Instance.new("UICorner", G2L["waypoint_rename_btn"]);
G2L["waypoint_rename_btn_corner"].CornerRadius = UDim.new(0, 5);
G2L["waypoint_path_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_path_btn"].TextWrapped = true;
G2L["waypoint_path_btn"].TextScaled = true;
G2L["waypoint_path_btn"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_path_btn"].BackgroundColor3 = Color3.fromRGB(55, 125, 215);
G2L["waypoint_path_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_path_btn"].Size = UDim2.new(0.14, 0, 1, 0);
G2L["waypoint_path_btn"].LayoutOrder = 4;
G2L["waypoint_path_btn"].Text = "Path";
G2L["waypoint_path_btn"].Name = "PathBtn";
G2L["waypoint_path_btn_corner"] = Instance.new("UICorner", G2L["waypoint_path_btn"]);
G2L["waypoint_path_btn_corner"].CornerRadius = UDim.new(0, 5);
G2L["110"] = Instance.new("TextButton", G2L["10a"]);
G2L["110"].TextWrapped = true;
G2L["110"].TextScaled = true;
G2L["110"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["110"].BackgroundColor3 = Color3.fromRGB(255, 0, 0);
G2L["110"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["110"].Size = UDim2.new(0.12, 0, 1, 0);
G2L["110"].LayoutOrder = 6;
G2L["110"].Text = "Del";
G2L["110"].Name = "DelBtn";
G2L["111"] = Instance.new("UICorner", G2L["110"]);
G2L["111"].CornerRadius = UDim.new(0, 5);
G2L["112"] = Instance.new("Frame", G2L["1"]);
G2L["112"].BorderSizePixel = 0;
G2L["112"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["112"].Size = UDim2.new(0, 560, 0, 390);
G2L["112"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["112"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["112"].Name = "binders";
G2L["112"].Visible = false;
G2L["112"].BackgroundTransparency = 0.1;
G2L["112"].ClipsDescendants = true;
G2L["113"] = Instance.new("Frame", G2L["112"]);
G2L["113"].BorderSizePixel = 0;
G2L["113"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["113"].AnchorPoint = Vector2.new(0.5, 1);
G2L["113"].ClipsDescendants = true;
G2L["113"].Size = UDim2.new(1, -20, 1, -66);
G2L["113"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["113"].Name = "Container";
G2L["113"].BackgroundTransparency = 0.18;
G2L["114"] = Instance.new("ScrollingFrame", G2L["113"]);
G2L["114"].BorderSizePixel = 0;
G2L["114"].Name = "List";
G2L["114"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["114"].Size = UDim2.new(1, -20, 1, -16);
G2L["114"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["114"].Position = UDim2.new(0, 8, 0, 8);
G2L["114"].ScrollBarThickness = 0;
G2L["114"].ScrollBarImageTransparency = 1;
G2L["114"].BackgroundTransparency = 1;
G2L["115"] = Instance.new("UIListLayout", G2L["114"]);
G2L["115"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["115"].Padding = UDim.new(0, 5);
G2L["115"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["116"] = Instance.new("UICorner", G2L["113"]);
G2L["116"].CornerRadius = UDim.new(0, 4);
G2L["117"] = Instance.new("UIGradient", G2L["113"]);
G2L["117"].Rotation = 90;
G2L["117"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["118"] = Instance.new("Frame", G2L["112"]);
G2L["118"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["118"].Size = UDim2.new(1, 0, 0, 44);
G2L["118"].Name = "Topbar";
G2L["binders_header_accent"] = Instance.new("Frame", G2L["118"]);
G2L["binders_header_accent"].Name = "HeaderAccent";
G2L["binders_header_accent"].BorderSizePixel = 0;
G2L["binders_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["binders_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["binders_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["binders_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["binders_header_accent_corner"] = Instance.new("UICorner", G2L["binders_header_accent"]);
G2L["binders_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["binders_header_divider"] = Instance.new("Frame", G2L["118"]);
G2L["binders_header_divider"].Name = "HeaderDivider";
G2L["binders_header_divider"].BorderSizePixel = 0;
G2L["binders_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["binders_header_divider"].BackgroundTransparency = 0.9;
G2L["binders_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["binders_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["118"].BackgroundTransparency = 0.12;
G2L["binders_topbar_gradient"] = Instance.new("UIGradient", G2L["118"]);
G2L["binders_topbar_gradient"].Name = "TopbarGradient";
G2L["binders_topbar_gradient"].Rotation = 90;
G2L["binders_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["119"] = Instance.new("TextButton", G2L["118"]);
G2L["119"].BorderSizePixel = 0;
G2L["119"].TextSize = 16;
G2L["119"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["119"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["119"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["119"].AnchorPoint = Vector2.new(1, 0.5);
G2L["119"].BackgroundTransparency = 0.08;
G2L["119"].Size = UDim2.new(0, 28, 0, 28);
G2L["119"].Text = "x";
G2L["119"].Name = "Exit";
G2L["119"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["11a"] = Instance.new("UICorner", G2L["119"]);
G2L["11a"].CornerRadius = UDim.new(0, 5);
G2L["11b"] = Instance.new("UIStroke", G2L["119"]);
G2L["11b"].Thickness = 1;
G2L["11b"].Color = Color3.fromRGB(155, 100, 255);
G2L["11b"].Transparency = 0.38;
G2L["11b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["11b"].Name = "UIStroker";
G2L["11c"] = Instance.new("TextButton", G2L["118"]);
G2L["11c"].BorderSizePixel = 0;
G2L["11c"].TextSize = 16;
G2L["11c"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["11c"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["11c"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["11c"].AnchorPoint = Vector2.new(1, 0.5);
G2L["11c"].BackgroundTransparency = 0.18;
G2L["11c"].Size = UDim2.new(0, 28, 0, 28);
G2L["11c"].Text = "minus";
G2L["11c"].Name = "Minimize";
G2L["11c"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["11d"] = Instance.new("UICorner", G2L["11c"]);
G2L["11d"].CornerRadius = UDim.new(0, 5);
G2L["11e"] = Instance.new("UIStroke", G2L["11c"]);
G2L["11e"].Thickness = 1;
G2L["11e"].Color = Color3.fromRGB(155, 100, 255);
G2L["11e"].Transparency = 0.38;
G2L["11e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["11e"].Name = "UIStroker";
G2L["binders_maximize"] = Instance.new("TextButton", G2L["118"]);
G2L["binders_maximize"].BorderSizePixel = 0;
G2L["binders_maximize"].TextSize = 16;
G2L["binders_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["binders_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["binders_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["binders_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["binders_maximize"].BackgroundTransparency = 0.18;
G2L["binders_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["binders_maximize"].Text = "square-corner-line";
G2L["binders_maximize"].Name = "Maximize";
G2L["binders_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["binders_maximize_corner"] = Instance.new("UICorner", G2L["binders_maximize"]);
G2L["binders_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["binders_maximize_stroke"] = Instance.new("UIStroke", G2L["binders_maximize"]);
G2L["binders_maximize_stroke"].Thickness = 1;
G2L["binders_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["binders_maximize_stroke"].Transparency = 0.38;
G2L["binders_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["binders_maximize_stroke"].Name = "UIStroker";
G2L["11f"] = Instance.new("TextLabel", G2L["118"]);
G2L["11f"].TextWrapped = true;
G2L["11f"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["11f"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["11f"].BorderSizePixel = 0;
G2L["11f"].TextSize = 18;
G2L["11f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["11f"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["11f"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["11f"].BackgroundTransparency = 1;
G2L["11f"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["11f"].Size = UDim2.new(0, 190, 1, 0);
G2L["11f"].Text = "Event Binding";
G2L["11f"].Name = "Title";
G2L["11f"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["120"] = Instance.new("UICorner", G2L["118"]);
G2L["120"].CornerRadius = UDim.new(0, 10);
G2L["121"] = Instance.new("UIStroke", G2L["118"]);
G2L["121"].Thickness = 1;
G2L["121"].Color = Color3.fromRGB(155, 100, 255);
G2L["121"].Transparency = 0.38;
G2L["121"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["121"].Name = "UIStroker";
G2L["122"] = Instance.new("UICorner", G2L["112"]);
G2L["122"].CornerRadius = UDim.new(0, 10);
G2L["123"] = Instance.new("UIGradient", G2L["112"]);
G2L["123"].Rotation = 90;
G2L["123"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["124"] = Instance.new("UIStroke", G2L["112"]);
G2L["124"].Thickness = 1;
G2L["124"].Color = Color3.fromRGB(155, 100, 255);
G2L["124"].Transparency = 0.38;
G2L["124"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["124"].Name = "UIStroker";
G2L["125"] = Instance.new("Frame", G2L["86"]);
G2L["125"].BorderSizePixel = 0;
G2L["125"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["125"].Size = UDim2.new(1, -12, 0, 48);
G2L["125"].Name = "Dropdown";
G2L["126"] = Instance.new("UICorner", G2L["125"]);
G2L["126"].CornerRadius = UDim.new(0, 5);
G2L["127"] = Instance.new("TextLabel", G2L["125"]);
G2L["127"].TextWrapped = true;
G2L["127"].BorderSizePixel = 0;
G2L["127"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["127"].TextScaled = true;
G2L["127"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["127"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["127"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["127"].BackgroundTransparency = 1;
G2L["127"].AnchorPoint = Vector2.new(0, 0.5);
G2L["127"].Size = UDim2.new(0, 150, 0, 16);
G2L["127"].Text = "Dropdown";
G2L["127"].Name = "Title";
G2L["127"].Position = UDim2.new(0, 15, 0, 21);
G2L["129"] = Instance.new("TextLabel", G2L["125"]);
G2L["129"].TextWrapped = true;
G2L["129"].BorderSizePixel = 0;
G2L["129"].TextSize = 14;
G2L["129"].TextXAlignment = Enum.TextXAlignment.Right;
G2L["129"].TextTransparency = 0.35;
G2L["129"].TextScaled = true;
G2L["129"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["129"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["129"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["129"].BackgroundTransparency = 1;
G2L["129"].AnchorPoint = Vector2.new(1, 0.5);
G2L["129"].Size = UDim2.new(0, 150, 0, 14);
G2L["129"].Text = "Option #1";
G2L["129"].Name = "Selected";
G2L["129"].Position = UDim2.new(1, -40, 0, 21);
G2L["12a"] = Instance.new("ImageButton", G2L["125"]);
G2L["12a"].BorderSizePixel = 0;
G2L["12a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["12a"].AnchorPoint = Vector2.new(1, 0.5);
G2L["12a"].BackgroundTransparency = 1;
G2L["12a"].Size = UDim2.new(0, 24, 0, 24);
G2L["12a"].Image = getImageAsset("sheet.png", "rbxassetid://3926305904");
G2L["12a"].ImageColor3 = Color3.fromRGB(150, 150, 150);
G2L["12a"].ImageRectOffset = Vector2.new(564, 284);
G2L["12a"].ImageRectSize = Vector2.new(36, 36);
G2L["12a"].Name = "Toggle";
G2L["12a"].Position = UDim2.new(1, -12, 0, 21);
G2L["12b"] = Instance.new("TextButton", G2L["125"]);
G2L["12b"].BorderSizePixel = 0;
G2L["12b"].TextTransparency = 1;
G2L["12b"].TextSize = 14;
G2L["12b"].TextColor3 = Color3.fromRGB(0, 0, 0);
G2L["12b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["12b"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["12b"].ZIndex = 5;
G2L["12b"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["12b"].BackgroundTransparency = 1;
G2L["12b"].Size = UDim2.new(1, 0, 1, 0);
G2L["12b"].Text = "";
G2L["12b"].Name = "Interact";
G2L["12b"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["12c"] = Instance.new("ScrollingFrame", G2L["125"]);
G2L["12c"].BorderSizePixel = 0;
G2L["12c"].Name = "List";
G2L["12c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["12c"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["12c"].Size = UDim2.new(1, -10, 0, 120);
G2L["12c"].Position = UDim2.new(0, 5, 0, 38);
G2L["12c"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["12c"].ScrollBarThickness = 3;
G2L["12c"].Visible = false;
G2L["12c"].BackgroundTransparency = 1;
G2L["12d"] = Instance.new("UIListLayout", G2L["12c"]);
G2L["12d"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["12d"].Padding = UDim.new(0, 5);
G2L["12d"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["12e"] = Instance.new("UIPadding", G2L["12c"]);
G2L["12e"].PaddingTop = UDim.new(0, 4);
G2L["12e"].PaddingBottom = UDim.new(0, 4);
G2L["12f"] = Instance.new("Frame", G2L["12c"]);
G2L["12f"].BorderSizePixel = 0;
G2L["12f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["12f"].Size = UDim2.new(0, 0, 0, 0);
G2L["12f"].Name = "Placeholder";
G2L["12f"].BackgroundTransparency = 1;
G2L["130"] = Instance.new("Frame", G2L["12c"]);
G2L["130"].BorderSizePixel = 0;
G2L["130"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["130"].Size = UDim2.new(1, -8, 0, 32);
G2L["130"].Visible = false;
G2L["130"].Name = "Template";
G2L["131"] = Instance.new("UICorner", G2L["130"]);
G2L["131"].CornerRadius = UDim.new(0, 5);
G2L["133"] = Instance.new("TextLabel", G2L["130"]);
G2L["133"].TextWrapped = true;
G2L["133"].BorderSizePixel = 0;
G2L["133"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["133"].TextScaled = true;
G2L["133"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["133"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["133"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["133"].BackgroundTransparency = 1;
G2L["133"].AnchorPoint = Vector2.new(0, 0.5);
G2L["133"].Size = UDim2.new(1, -25, 0, 14);
G2L["133"].Text = "Option";
G2L["133"].Name = "Title";
G2L["133"].Position = UDim2.new(0, 10, 0.5, 0);
G2L["134"] = Instance.new("TextButton", G2L["130"]);
G2L["134"].BorderSizePixel = 0;
G2L["134"].TextTransparency = 1;
G2L["134"].TextSize = 14;
G2L["134"].TextColor3 = Color3.fromRGB(0, 0, 0);
G2L["134"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["134"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["134"].ZIndex = 5;
G2L["134"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["134"].BackgroundTransparency = 1;
G2L["134"].Size = UDim2.new(1, 0, 1, 0);
G2L["134"].Text = "";
G2L["134"].Name = "Interact";
G2L["134"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["executor_frame"] = Instance.new("Frame", G2L["1"]);
G2L["executor_frame"].BorderSizePixel = 0;
G2L["executor_frame"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["executor_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["executor_frame"].Size = UDim2.new(0, 920, 0, 540);
G2L["executor_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["executor_frame"].Name = "Executor";
G2L["executor_frame"].Visible = false;
G2L["executor_frame"].BackgroundTransparency = 0.08;
G2L["executor_frame"].ClipsDescendants = true;
G2L["executor_container"] = Instance.new("Frame", G2L["executor_frame"]);
G2L["executor_container"].BorderSizePixel = 0;
G2L["executor_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["executor_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["executor_container"].ClipsDescendants = true;
G2L["executor_container"].Size = UDim2.new(1, -20, 1, -66);
G2L["executor_container"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["executor_container"].Name = "Container";
G2L["executor_container"].BackgroundTransparency = 0.18;
G2L["executor_container_corner"] = Instance.new("UICorner", G2L["executor_container"]);
G2L["executor_container_corner"].CornerRadius = UDim.new(0, 4);
G2L["executor_container_gradient"] = Instance.new("UIGradient", G2L["executor_container"]);
G2L["executor_container_gradient"].Rotation = 90;
G2L["executor_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["executor_topbar"] = Instance.new("Frame", G2L["executor_frame"]);
G2L["executor_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["executor_topbar"].Size = UDim2.new(1, 0, 0, 44);
G2L["executor_topbar"].Name = "Topbar";
G2L["executor_header_accent"] = Instance.new("Frame", G2L["executor_topbar"]);
G2L["executor_header_accent"].Name = "HeaderAccent";
G2L["executor_header_accent"].BorderSizePixel = 0;
G2L["executor_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["executor_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["executor_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["executor_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["executor_header_accent_corner"] = Instance.new("UICorner", G2L["executor_header_accent"]);
G2L["executor_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["executor_header_divider"] = Instance.new("Frame", G2L["executor_topbar"]);
G2L["executor_header_divider"].Name = "HeaderDivider";
G2L["executor_header_divider"].BorderSizePixel = 0;
G2L["executor_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["executor_header_divider"].BackgroundTransparency = 0.9;
G2L["executor_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["executor_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["executor_topbar"].BackgroundTransparency = 0.12;
G2L["executor_topbar_gradient"] = Instance.new("UIGradient", G2L["executor_topbar"]);
G2L["executor_topbar_gradient"].Name = "TopbarGradient";
G2L["executor_topbar_gradient"].Rotation = 90;
G2L["executor_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["executor_exit"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_exit"].BorderSizePixel = 0;
G2L["executor_exit"].TextSize = 16;
G2L["executor_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["executor_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["executor_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_exit"].BackgroundTransparency = 0.08;
G2L["executor_exit"].Size = UDim2.new(0, 28, 0, 28);
G2L["executor_exit"].Text = "x";
G2L["executor_exit"].Name = "Exit";
G2L["executor_exit"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["executor_exit_corner"] = Instance.new("UICorner", G2L["executor_exit"]);
G2L["executor_exit_corner"].CornerRadius = UDim.new(0, 5);
G2L["executor_exit_stroke"] = Instance.new("UIStroke", G2L["executor_exit"]);
G2L["executor_exit_stroke"].Thickness = 1;
G2L["executor_exit_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["executor_exit_stroke"].Transparency = 0.38;
G2L["executor_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_exit_stroke"].Name = "UIStroker";
G2L["executor_minimize"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_minimize"].BorderSizePixel = 0;
G2L["executor_minimize"].TextSize = 16;
G2L["executor_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["executor_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["executor_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_minimize"].BackgroundTransparency = 0.18;
G2L["executor_minimize"].Size = UDim2.new(0, 28, 0, 28);
G2L["executor_minimize"].Text = "minus";
G2L["executor_minimize"].Name = "Minimize";
G2L["executor_minimize"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["executor_minimize_corner"] = Instance.new("UICorner", G2L["executor_minimize"]);
G2L["executor_minimize_corner"].CornerRadius = UDim.new(0, 5);
G2L["executor_minimize_stroke"] = Instance.new("UIStroke", G2L["executor_minimize"]);
G2L["executor_minimize_stroke"].Thickness = 1;
G2L["executor_minimize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["executor_minimize_stroke"].Transparency = 0.38;
G2L["executor_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_minimize_stroke"].Name = "UIStroker";
G2L["executor_maximize"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_maximize"].BorderSizePixel = 0;
G2L["executor_maximize"].TextSize = 16;
G2L["executor_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["executor_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["executor_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_maximize"].BackgroundTransparency = 0.18;
G2L["executor_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["executor_maximize"].Text = "square-corner-line";
G2L["executor_maximize"].Name = "Maximize";
G2L["executor_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["executor_maximize_corner"] = Instance.new("UICorner", G2L["executor_maximize"]);
G2L["executor_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["executor_maximize_stroke"] = Instance.new("UIStroke", G2L["executor_maximize"]);
G2L["executor_maximize_stroke"].Thickness = 1;
G2L["executor_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["executor_maximize_stroke"].Transparency = 0.38;
G2L["executor_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_maximize_stroke"].Name = "UIStroker";
G2L["executor_settings"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_settings"].BorderSizePixel = 0;
G2L["executor_settings"].TextSize = 15;
G2L["executor_settings"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["executor_settings"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["executor_settings"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_settings"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_settings"].BackgroundTransparency = 0.18;
G2L["executor_settings"].Size = UDim2.new(0, 24, 0, 24);
G2L["executor_settings"].Text = "⚙";
G2L["executor_settings"].Name = "Settings";
G2L["executor_settings"].Position = UDim2.new(1, -112, 0.5, 0);
G2L["executor_settings_corner"] = Instance.new("UICorner", G2L["executor_settings"]);
G2L["executor_settings_corner"].CornerRadius = UDim.new(0, 5);
G2L["executor_settings_stroke"] = Instance.new("UIStroke", G2L["executor_settings"]);
G2L["executor_settings_stroke"].Thickness = 1;
G2L["executor_settings_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["executor_settings_stroke"].Transparency = 0.38;
G2L["executor_settings_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_settings_stroke"].Name = "UIStroker";
G2L["executor_title"] = Instance.new("TextLabel", G2L["executor_topbar"]);
G2L["executor_title"].TextWrapped = true;
G2L["executor_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["executor_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["executor_title"].BorderSizePixel = 0;
G2L["executor_title"].TextSize = 18;
G2L["executor_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["executor_title"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["executor_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["executor_title"].BackgroundTransparency = 1;
G2L["executor_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["executor_title"].Size = UDim2.new(0, 220, 1, 0);
G2L["executor_title"].Text = "Executor";
G2L["executor_title"].Name = "Title";
G2L["executor_title"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["executor_corner"] = Instance.new("UICorner", G2L["executor_topbar"]);
G2L["executor_corner"].CornerRadius = UDim.new(0, 10);
G2L["executor_stroke"] = Instance.new("UIStroke", G2L["executor_frame"]);
G2L["executor_stroke"].Thickness = 1;
G2L["executor_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["executor_stroke"].Transparency = 0.38;
G2L["executor_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_stroke"].Name = "UIStroker";
G2L["executor_frame_corner"] = Instance.new("UICorner", G2L["executor_frame"]);
G2L["executor_frame_corner"].CornerRadius = UDim.new(0, 10);
G2L["executor_frame_gradient"] = Instance.new("UIGradient", G2L["executor_frame"]);
G2L["executor_frame_gradient"].Rotation = 90;
G2L["executor_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["command_keybinds_frame"] = Instance.new("Frame", G2L["1"]);
G2L["command_keybinds_frame"].Visible = false;
G2L["command_keybinds_frame"].BorderSizePixel = 0;
G2L["command_keybinds_frame"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["command_keybinds_frame"].Size = UDim2.new(0, 640, 0, 470);
G2L["command_keybinds_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["command_keybinds_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["command_keybinds_frame"].Name = "CommandKeybinds";
G2L["command_keybinds_frame"].BackgroundTransparency = 0.1;
G2L["command_keybinds_frame"].ClipsDescendants = true;
G2L["command_keybinds_container"] = Instance.new("Frame", G2L["command_keybinds_frame"]);
G2L["command_keybinds_container"].BorderSizePixel = 0;
G2L["command_keybinds_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["command_keybinds_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["command_keybinds_container"].ClipsDescendants = true;
G2L["command_keybinds_container"].Size = UDim2.new(1, -20, 1, -66);
G2L["command_keybinds_container"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["command_keybinds_container"].Name = "Container";
G2L["command_keybinds_container"].BackgroundTransparency = 0.18;
G2L["command_keybinds_container_corner"] = Instance.new("UICorner", G2L["command_keybinds_container"]);
G2L["command_keybinds_container_corner"].CornerRadius = UDim.new(0, 4);
G2L["command_keybinds_container_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_container"]);
G2L["command_keybinds_container_gradient"].Rotation = 90;
G2L["command_keybinds_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["command_keybinds_topbar"] = Instance.new("Frame", G2L["command_keybinds_frame"]);
G2L["command_keybinds_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["command_keybinds_topbar"].Size = UDim2.new(1, 0, 0, 44);
G2L["command_keybinds_topbar"].Name = "Topbar";
G2L["keybinds_header_accent"] = Instance.new("Frame", G2L["command_keybinds_topbar"]);
G2L["keybinds_header_accent"].Name = "HeaderAccent";
G2L["keybinds_header_accent"].BorderSizePixel = 0;
G2L["keybinds_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["keybinds_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["keybinds_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["keybinds_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["keybinds_header_accent_corner"] = Instance.new("UICorner", G2L["keybinds_header_accent"]);
G2L["keybinds_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["keybinds_header_divider"] = Instance.new("Frame", G2L["command_keybinds_topbar"]);
G2L["keybinds_header_divider"].Name = "HeaderDivider";
G2L["keybinds_header_divider"].BorderSizePixel = 0;
G2L["keybinds_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["keybinds_header_divider"].BackgroundTransparency = 0.9;
G2L["keybinds_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["keybinds_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["command_keybinds_topbar"].BackgroundTransparency = 0.12;
G2L["command_keybinds_topbar_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_gradient"].Name = "TopbarGradient";
G2L["command_keybinds_topbar_gradient"].Rotation = 90;
G2L["command_keybinds_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["command_keybinds_exit"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_exit"].BorderSizePixel = 0;
G2L["command_keybinds_exit"].TextSize = 16;
G2L["command_keybinds_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["command_keybinds_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["command_keybinds_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_exit"].BackgroundTransparency = 0.08;
G2L["command_keybinds_exit"].Size = UDim2.new(0, 28, 0, 28);
G2L["command_keybinds_exit"].Text = "x";
G2L["command_keybinds_exit"].Name = "Exit";
G2L["command_keybinds_exit"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["command_keybinds_exit_corner"] = Instance.new("UICorner", G2L["command_keybinds_exit"]);
G2L["command_keybinds_exit_corner"].CornerRadius = UDim.new(0, 5);
G2L["command_keybinds_exit_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_exit"]);
G2L["command_keybinds_exit_stroke"].Thickness = 1;
G2L["command_keybinds_exit_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["command_keybinds_exit_stroke"].Transparency = 0.38;
G2L["command_keybinds_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_minimize"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_minimize"].BorderSizePixel = 0;
G2L["command_keybinds_minimize"].TextSize = 16;
G2L["command_keybinds_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["command_keybinds_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["command_keybinds_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_minimize"].BackgroundTransparency = 0.18;
G2L["command_keybinds_minimize"].Size = UDim2.new(0, 28, 0, 28);
G2L["command_keybinds_minimize"].Text = "minus";
G2L["command_keybinds_minimize"].Name = "Minimize";
G2L["command_keybinds_minimize"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["command_keybinds_minimize_corner"] = Instance.new("UICorner", G2L["command_keybinds_minimize"]);
G2L["command_keybinds_minimize_corner"].CornerRadius = UDim.new(0, 5);
G2L["command_keybinds_minimize_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_minimize"]);
G2L["command_keybinds_minimize_stroke"].Thickness = 1;
G2L["command_keybinds_minimize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["command_keybinds_minimize_stroke"].Transparency = 0.38;
G2L["command_keybinds_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_maximize"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_maximize"].BorderSizePixel = 0;
G2L["command_keybinds_maximize"].TextSize = 16;
G2L["command_keybinds_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["command_keybinds_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["command_keybinds_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_maximize"].BackgroundTransparency = 0.18;
G2L["command_keybinds_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["command_keybinds_maximize"].Text = "square-corner-line";
G2L["command_keybinds_maximize"].Name = "Maximize";
G2L["command_keybinds_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["command_keybinds_maximize_corner"] = Instance.new("UICorner", G2L["command_keybinds_maximize"]);
G2L["command_keybinds_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["command_keybinds_maximize_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_maximize"]);
G2L["command_keybinds_maximize_stroke"].Thickness = 1;
G2L["command_keybinds_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["command_keybinds_maximize_stroke"].Transparency = 0.38;
G2L["command_keybinds_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_maximize_stroke"].Name = "UIStroker";
G2L["command_keybinds_title"] = Instance.new("TextLabel", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_title"].TextWrapped = true;
G2L["command_keybinds_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["command_keybinds_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["command_keybinds_title"].BorderSizePixel = 0;
G2L["command_keybinds_title"].TextSize = 18;
G2L["command_keybinds_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["command_keybinds_title"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["command_keybinds_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["command_keybinds_title"].BackgroundTransparency = 1;
G2L["command_keybinds_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["command_keybinds_title"].Size = UDim2.new(0, 240, 1, 0);
G2L["command_keybinds_title"].Text = "Command Keybinds";
G2L["command_keybinds_title"].Name = "Title";
G2L["command_keybinds_title"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["command_keybinds_topbar_corner"] = Instance.new("UICorner", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_corner"].CornerRadius = UDim.new(0, 10);
G2L["command_keybinds_topbar_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_stroke"].Thickness = 1;
G2L["command_keybinds_topbar_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["command_keybinds_topbar_stroke"].Transparency = 0.38;
G2L["command_keybinds_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_frame_corner"] = Instance.new("UICorner", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_corner"].CornerRadius = UDim.new(0, 10);
G2L["command_keybinds_frame_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_gradient"].Rotation = 90;
G2L["command_keybinds_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["command_keybinds_frame_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_stroke"].Thickness = 1;
G2L["command_keybinds_frame_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["command_keybinds_frame_stroke"].Transparency = 0.38;
G2L["command_keybinds_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;

G2L["notepad_frame"] = Instance.new("Frame", G2L["1"]);
G2L["notepad_frame"].Visible = false;
G2L["notepad_frame"].BorderSizePixel = 0;
G2L["notepad_frame"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["notepad_frame"].Size = UDim2.new(0, 720, 0, 455);
G2L["notepad_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["notepad_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["notepad_frame"].Name = "Notepad";
G2L["notepad_frame"].BackgroundTransparency = 0.1;
G2L["notepad_frame"].ClipsDescendants = true;
G2L["notepad_container"] = Instance.new("Frame", G2L["notepad_frame"]);
G2L["notepad_container"].BorderSizePixel = 0;
G2L["notepad_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["notepad_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["notepad_container"].ClipsDescendants = true;
G2L["notepad_container"].Size = UDim2.new(1, -20, 1, -66);
G2L["notepad_container"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["notepad_container"].Name = "Container";
G2L["notepad_container"].BackgroundTransparency = 0.18;
G2L["notepad_container_corner"] = Instance.new("UICorner", G2L["notepad_container"]);
G2L["notepad_container_corner"].CornerRadius = UDim.new(0, 4);
G2L["notepad_container_gradient"] = Instance.new("UIGradient", G2L["notepad_container"]);
G2L["notepad_container_gradient"].Rotation = 90;
G2L["notepad_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["notepad_topbar"] = Instance.new("Frame", G2L["notepad_frame"]);
G2L["notepad_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["notepad_topbar"].Size = UDim2.new(1, 0, 0, 44);
G2L["notepad_topbar"].Name = "Topbar";
G2L["notepad_header_accent"] = Instance.new("Frame", G2L["notepad_topbar"]);
G2L["notepad_header_accent"].Name = "HeaderAccent";
G2L["notepad_header_accent"].BorderSizePixel = 0;
G2L["notepad_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["notepad_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["notepad_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["notepad_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["notepad_header_accent_corner"] = Instance.new("UICorner", G2L["notepad_header_accent"]);
G2L["notepad_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["notepad_header_divider"] = Instance.new("Frame", G2L["notepad_topbar"]);
G2L["notepad_header_divider"].Name = "HeaderDivider";
G2L["notepad_header_divider"].BorderSizePixel = 0;
G2L["notepad_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["notepad_header_divider"].BackgroundTransparency = 0.9;
G2L["notepad_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["notepad_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["notepad_topbar"].BackgroundTransparency = 0.12;
G2L["notepad_topbar_gradient"] = Instance.new("UIGradient", G2L["notepad_topbar"]);
G2L["notepad_topbar_gradient"].Name = "TopbarGradient";
G2L["notepad_topbar_gradient"].Rotation = 90;
G2L["notepad_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["notepad_exit"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_exit"].BorderSizePixel = 0;
G2L["notepad_exit"].TextSize = 16;
G2L["notepad_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["notepad_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["notepad_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_exit"].BackgroundTransparency = 0.08;
G2L["notepad_exit"].Size = UDim2.new(0, 28, 0, 28);
G2L["notepad_exit"].Text = "x";
G2L["notepad_exit"].Name = "Exit";
G2L["notepad_exit"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["notepad_exit_corner"] = Instance.new("UICorner", G2L["notepad_exit"]);
G2L["notepad_exit_corner"].CornerRadius = UDim.new(0, 5);
G2L["notepad_exit_stroke"] = Instance.new("UIStroke", G2L["notepad_exit"]);
G2L["notepad_exit_stroke"].Thickness = 1;
G2L["notepad_exit_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["notepad_exit_stroke"].Transparency = 0.38;
G2L["notepad_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_minimize"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_minimize"].BorderSizePixel = 0;
G2L["notepad_minimize"].TextSize = 16;
G2L["notepad_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["notepad_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["notepad_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_minimize"].BackgroundTransparency = 0.18;
G2L["notepad_minimize"].Size = UDim2.new(0, 28, 0, 28);
G2L["notepad_minimize"].Text = "minus";
G2L["notepad_minimize"].Name = "Minimize";
G2L["notepad_minimize"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["notepad_minimize_corner"] = Instance.new("UICorner", G2L["notepad_minimize"]);
G2L["notepad_minimize_corner"].CornerRadius = UDim.new(0, 5);
G2L["notepad_minimize_stroke"] = Instance.new("UIStroke", G2L["notepad_minimize"]);
G2L["notepad_minimize_stroke"].Thickness = 1;
G2L["notepad_minimize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["notepad_minimize_stroke"].Transparency = 0.38;
G2L["notepad_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_maximize"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_maximize"].BorderSizePixel = 0;
G2L["notepad_maximize"].TextSize = 16;
G2L["notepad_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["notepad_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["notepad_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_maximize"].BackgroundTransparency = 0.18;
G2L["notepad_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["notepad_maximize"].Text = "square-corner-line";
G2L["notepad_maximize"].Name = "Maximize";
G2L["notepad_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["notepad_maximize_corner"] = Instance.new("UICorner", G2L["notepad_maximize"]);
G2L["notepad_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["notepad_maximize_stroke"] = Instance.new("UIStroke", G2L["notepad_maximize"]);
G2L["notepad_maximize_stroke"].Thickness = 1;
G2L["notepad_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["notepad_maximize_stroke"].Transparency = 0.38;
G2L["notepad_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_maximize_stroke"].Name = "UIStroker";
G2L["notepad_title"] = Instance.new("TextLabel", G2L["notepad_topbar"]);
G2L["notepad_title"].TextWrapped = true;
G2L["notepad_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["notepad_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["notepad_title"].BorderSizePixel = 0;
G2L["notepad_title"].TextSize = 18;
G2L["notepad_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["notepad_title"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["notepad_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["notepad_title"].BackgroundTransparency = 1;
G2L["notepad_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["notepad_title"].Size = UDim2.new(0, 180, 1, 0);
G2L["notepad_title"].Text = "Notepad";
G2L["notepad_title"].Name = "Title";
G2L["notepad_title"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["notepad_topbar_corner"] = Instance.new("UICorner", G2L["notepad_topbar"]);
G2L["notepad_topbar_corner"].CornerRadius = UDim.new(0, 10);
G2L["notepad_topbar_stroke"] = Instance.new("UIStroke", G2L["notepad_topbar"]);
G2L["notepad_topbar_stroke"].Thickness = 1;
G2L["notepad_topbar_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["notepad_topbar_stroke"].Transparency = 0.38;
G2L["notepad_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_frame_corner"] = Instance.new("UICorner", G2L["notepad_frame"]);
G2L["notepad_frame_corner"].CornerRadius = UDim.new(0, 10);
G2L["notepad_frame_gradient"] = Instance.new("UIGradient", G2L["notepad_frame"]);
G2L["notepad_frame_gradient"].Rotation = 90;
G2L["notepad_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["notepad_frame_stroke"] = Instance.new("UIStroke", G2L["notepad_frame"]);
G2L["notepad_frame_stroke"].Thickness = 1;
G2L["notepad_frame_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["notepad_frame_stroke"].Transparency = 0.38;
G2L["notepad_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_frame"] = Instance.new("Frame", G2L["1"]);
G2L["plugins_frame"].BorderSizePixel = 0;
G2L["plugins_frame"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["plugins_frame"].Size = UDim2.new(0, 620, 0, 440);
G2L["plugins_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["plugins_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["plugins_frame"].Name = "Plugins";
G2L["plugins_frame"].Visible = false;
G2L["plugins_frame"].BackgroundTransparency = 0.1;
G2L["plugins_frame"].ClipsDescendants = true;
G2L["plugins_container"] = Instance.new("Frame", G2L["plugins_frame"]);
G2L["plugins_container"].BorderSizePixel = 0;
G2L["plugins_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["plugins_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["plugins_container"].ClipsDescendants = true;
G2L["plugins_container"].Size = UDim2.new(1, -20, 1, -66);
G2L["plugins_container"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["plugins_container"].Name = "Container";
G2L["plugins_container"].BackgroundTransparency = 0.18;
G2L["plugins_container_corner"] = Instance.new("UICorner", G2L["plugins_container"]);
G2L["plugins_container_corner"].CornerRadius = UDim.new(0, 4);
G2L["plugins_container_gradient"] = Instance.new("UIGradient", G2L["plugins_container"]);
G2L["plugins_container_gradient"].Rotation = 90;
G2L["plugins_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["plugins_filter"] = Instance.new("TextBox", G2L["plugins_container"]);
G2L["plugins_filter"].Name = "Filter";
G2L["plugins_filter"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["plugins_filter"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["plugins_filter"].BorderSizePixel = 0;
G2L["plugins_filter"].TextSize = 15;
G2L["plugins_filter"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["plugins_filter"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_filter"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_filter"].ClearTextOnFocus = false;
G2L["plugins_filter"].PlaceholderText = "Search plugins...";
G2L["plugins_filter"].Size = UDim2.new(1, -16, 0, 30);
G2L["plugins_filter"].Position = UDim2.new(0, 8, 0, 8);
G2L["plugins_filter"].Text = "";
G2L["plugins_filter"].BackgroundTransparency = 0.12;
G2L["plugins_filter_corner"] = Instance.new("UICorner", G2L["plugins_filter"]);
G2L["plugins_filter_corner"].CornerRadius = UDim.new(0, 5);
G2L["plugins_filter_stroke"] = Instance.new("UIStroke", G2L["plugins_filter"]);
G2L["plugins_filter_stroke"].Thickness = 1;
G2L["plugins_filter_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_filter_stroke"].Transparency = 0.38;
G2L["plugins_filter_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_filter_stroke"].Name = "UIStroker";
G2L["plugins_filter_padding"] = Instance.new("UIPadding", G2L["plugins_filter"]);
G2L["plugins_filter_padding"].PaddingLeft = UDim.new(0, 10);
G2L["plugins_filter_padding"].PaddingRight = UDim.new(0, 8);
G2L["plugins_list"] = Instance.new("ScrollingFrame", G2L["plugins_container"]);
G2L["plugins_list"].BorderSizePixel = 0;
G2L["plugins_list"].Name = "List";
G2L["plugins_list"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_list"].Position = UDim2.new(0, 8, 0, 46);
G2L["plugins_list"].Size = UDim2.new(1, -16, 1, -54);
G2L["plugins_list"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["plugins_list"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["plugins_list"].ScrollBarThickness = 4;
G2L["plugins_list"].BackgroundTransparency = 1;
G2L["plugins_list_layout"] = Instance.new("UIListLayout", G2L["plugins_list"]);
G2L["plugins_list_layout"].Padding = UDim.new(0, 6);
G2L["plugins_list_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["plugins_topbar"] = Instance.new("Frame", G2L["plugins_frame"]);
G2L["plugins_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["plugins_topbar"].Size = UDim2.new(1, 0, 0, 44);
G2L["plugins_topbar"].Name = "Topbar";
G2L["plugins_header_accent"] = Instance.new("Frame", G2L["plugins_topbar"]);
G2L["plugins_header_accent"].Name = "HeaderAccent";
G2L["plugins_header_accent"].BorderSizePixel = 0;
G2L["plugins_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["plugins_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["plugins_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["plugins_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["plugins_header_accent_corner"] = Instance.new("UICorner", G2L["plugins_header_accent"]);
G2L["plugins_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["plugins_header_divider"] = Instance.new("Frame", G2L["plugins_topbar"]);
G2L["plugins_header_divider"].Name = "HeaderDivider";
G2L["plugins_header_divider"].BorderSizePixel = 0;
G2L["plugins_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_header_divider"].BackgroundTransparency = 0.9;
G2L["plugins_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["plugins_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["plugins_topbar"].BackgroundTransparency = 0.12;
G2L["plugins_topbar_gradient"] = Instance.new("UIGradient", G2L["plugins_topbar"]);
G2L["plugins_topbar_gradient"].Name = "TopbarGradient";
G2L["plugins_topbar_gradient"].Rotation = 90;
G2L["plugins_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["plugins_exit"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_exit"].BorderSizePixel = 0;
G2L["plugins_exit"].TextSize = 16;
G2L["plugins_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["plugins_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["plugins_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_exit"].BackgroundTransparency = 0.08;
G2L["plugins_exit"].Size = UDim2.new(0, 28, 0, 28);
G2L["plugins_exit"].Text = "x";
G2L["plugins_exit"].Name = "Exit";
G2L["plugins_exit"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["plugins_exit_corner"] = Instance.new("UICorner", G2L["plugins_exit"]);
G2L["plugins_exit_corner"].CornerRadius = UDim.new(0, 5);
G2L["plugins_exit_stroke"] = Instance.new("UIStroke", G2L["plugins_exit"]);
G2L["plugins_exit_stroke"].Thickness = 1;
G2L["plugins_exit_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_exit_stroke"].Transparency = 0.38;
G2L["plugins_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_exit_stroke"].Name = "UIStroker";
G2L["plugins_minimize"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_minimize"].BorderSizePixel = 0;
G2L["plugins_minimize"].TextSize = 16;
G2L["plugins_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["plugins_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_minimize"].BackgroundTransparency = 0.18;
G2L["plugins_minimize"].Size = UDim2.new(0, 28, 0, 28);
G2L["plugins_minimize"].Text = "minus";
G2L["plugins_minimize"].Name = "Minimize";
G2L["plugins_minimize"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["plugins_minimize_corner"] = Instance.new("UICorner", G2L["plugins_minimize"]);
G2L["plugins_minimize_corner"].CornerRadius = UDim.new(0, 5);
G2L["plugins_minimize_stroke"] = Instance.new("UIStroke", G2L["plugins_minimize"]);
G2L["plugins_minimize_stroke"].Thickness = 1;
G2L["plugins_minimize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_minimize_stroke"].Transparency = 0.38;
G2L["plugins_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_minimize_stroke"].Name = "UIStroker";
G2L["plugins_maximize"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_maximize"].BorderSizePixel = 0;
G2L["plugins_maximize"].TextSize = 16;
G2L["plugins_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["plugins_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_maximize"].BackgroundTransparency = 0.18;
G2L["plugins_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["plugins_maximize"].Text = "square-corner-line";
G2L["plugins_maximize"].Name = "Maximize";
G2L["plugins_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["plugins_maximize_corner"] = Instance.new("UICorner", G2L["plugins_maximize"]);
G2L["plugins_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["plugins_maximize_stroke"] = Instance.new("UIStroke", G2L["plugins_maximize"]);
G2L["plugins_maximize_stroke"].Thickness = 1;
G2L["plugins_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_maximize_stroke"].Transparency = 0.38;
G2L["plugins_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_maximize_stroke"].Name = "UIStroker";
G2L["plugins_title"] = Instance.new("TextLabel", G2L["plugins_topbar"]);
G2L["plugins_title"].TextWrapped = true;
G2L["plugins_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["plugins_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["plugins_title"].BorderSizePixel = 0;
G2L["plugins_title"].TextSize = 18;
G2L["plugins_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_title"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["plugins_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["plugins_title"].BackgroundTransparency = 1;
G2L["plugins_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["plugins_title"].Size = UDim2.new(0, 180, 1, 0);
G2L["plugins_title"].Text = "Plugins";
G2L["plugins_title"].Name = "Title";
G2L["plugins_title"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["plugins_topbar_corner"] = Instance.new("UICorner", G2L["plugins_topbar"]);
G2L["plugins_topbar_corner"].CornerRadius = UDim.new(0, 10);
G2L["plugins_topbar_stroke"] = Instance.new("UIStroke", G2L["plugins_topbar"]);
G2L["plugins_topbar_stroke"].Thickness = 1;
G2L["plugins_topbar_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_topbar_stroke"].Transparency = 0.38;
G2L["plugins_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_topbar_stroke"].Name = "UIStroker";
G2L["plugins_frame_corner"] = Instance.new("UICorner", G2L["plugins_frame"]);
G2L["plugins_frame_corner"].CornerRadius = UDim.new(0, 10);
G2L["plugins_frame_gradient"] = Instance.new("UIGradient", G2L["plugins_frame"]);
G2L["plugins_frame_gradient"].Rotation = 90;
G2L["plugins_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["plugins_frame_stroke"] = Instance.new("UIStroke", G2L["plugins_frame"]);
G2L["plugins_frame_stroke"].Thickness = 1;
G2L["plugins_frame_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["plugins_frame_stroke"].Transparency = 0.38;
G2L["plugins_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_frame_stroke"].Name = "UIStroker";

G2L["music_frame"] = Instance.new("Frame", G2L["1"]);
G2L["music_frame"].BorderSizePixel = 0;
G2L["music_frame"].BackgroundColor3 = Color3.fromRGB(15, 16, 21);
G2L["music_frame"].Size = UDim2.new(0, 620, 0, 450);
G2L["music_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["music_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["music_frame"].Name = "MusicPlayer";
G2L["music_frame"].Visible = false;
G2L["music_frame"].BackgroundTransparency = 0.1;
G2L["music_frame"].ClipsDescendants = true;
G2L["music_frame_size"] = Instance.new("UISizeConstraint", G2L["music_frame"]);
G2L["music_frame_size"].MinSize = Vector2.new(380, 35);
G2L["music_container"] = Instance.new("Frame", G2L["music_frame"]);
G2L["music_container"].BorderSizePixel = 0;
G2L["music_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["music_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["music_container"].ClipsDescendants = true;
G2L["music_container"].Size = UDim2.new(1, -20, 1, -66);
G2L["music_container"].Position = UDim2.new(0.5, 0, 1, -10);
G2L["music_container"].Name = "Container";
G2L["music_container"].BackgroundTransparency = 0.18;
G2L["music_container_corner"] = Instance.new("UICorner", G2L["music_container"]);
G2L["music_container_corner"].CornerRadius = UDim.new(0, 4);
G2L["music_container_gradient"] = Instance.new("UIGradient", G2L["music_container"]);
G2L["music_container_gradient"].Rotation = 90;
G2L["music_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["music_input"] = Instance.new("TextBox", G2L["music_container"]);
G2L["music_input"].Name = "TrackInput";
G2L["music_input"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_input"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_input"].BorderSizePixel = 0;
G2L["music_input"].TextSize = 15;
G2L["music_input"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_input"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_input"].ClearTextOnFocus = false;
G2L["music_input"].PlaceholderText = "Asset id, URL, or local file";
G2L["music_input"].Size = UDim2.new(1, -130, 0, 34);
G2L["music_input"].Position = UDim2.new(0, 8, 0, 8);
G2L["music_input"].Text = "";
G2L["music_input"].BackgroundTransparency = 0.12;
G2L["music_input_corner"] = Instance.new("UICorner", G2L["music_input"]);
G2L["music_input_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_input_stroke"] = Instance.new("UIStroke", G2L["music_input"]);
G2L["music_input_stroke"].Thickness = 1;
G2L["music_input_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_input_stroke"].Transparency = 0.38;
G2L["music_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_input_stroke"].Name = "UIStroker";
G2L["music_input_padding"] = Instance.new("UIPadding", G2L["music_input"]);
G2L["music_input_padding"].PaddingLeft = UDim.new(0, 10);
G2L["music_input_padding"].PaddingRight = UDim.new(0, 8);
G2L["music_load"] = Instance.new("TextButton", G2L["music_container"]);
G2L["music_load"].Name = "Load";
G2L["music_load"].BorderSizePixel = 0;
G2L["music_load"].TextSize = 14;
G2L["music_load"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_load"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_load"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_load"].BackgroundTransparency = 0.12;
G2L["music_load"].Size = UDim2.new(0, 104, 0, 34);
G2L["music_load"].Position = UDim2.new(1, -112, 0, 8);
G2L["music_load"].Text = "Load";
G2L["music_load_corner"] = Instance.new("UICorner", G2L["music_load"]);
G2L["music_load_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_load_stroke"] = Instance.new("UIStroke", G2L["music_load"]);
G2L["music_load_stroke"].Thickness = 1;
G2L["music_load_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_load_stroke"].Transparency = 0.38;
G2L["music_load_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_load_stroke"].Name = "UIStroker";
G2L["music_now"] = Instance.new("TextLabel", G2L["music_container"]);
G2L["music_now"].Name = "NowPlaying";
G2L["music_now"].BorderSizePixel = 0;
G2L["music_now"].BackgroundTransparency = 1;
G2L["music_now"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_now"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_now"].TextSize = 14;
G2L["music_now"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_now"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_now"].Text = "No track loaded";
G2L["music_now"].Size = UDim2.new(1, -118, 0, 22);
G2L["music_now"].Position = UDim2.new(0, 10, 0, 44);
G2L["music_status"] = Instance.new("TextLabel", G2L["music_container"]);
G2L["music_status"].Name = "Status";
G2L["music_status"].BorderSizePixel = 0;
G2L["music_status"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_status"].BackgroundTransparency = 0.12;
G2L["music_status"].TextSize = 13;
G2L["music_status"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_status"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_status"].Text = "Stopped";
G2L["music_status"].Size = UDim2.new(0, 96, 0, 22);
G2L["music_status"].Position = UDim2.new(1, -104, 0, 44);
G2L["music_status_corner"] = Instance.new("UICorner", G2L["music_status"]);
G2L["music_status_corner"].CornerRadius = UDim.new(0, 4);
G2L["music_progress"] = Instance.new("CanvasGroup", G2L["music_container"]);
G2L["music_progress"].Name = "Progress";
G2L["music_progress"].Active = true;
G2L["music_progress"].BorderSizePixel = 0;
G2L["music_progress"].BackgroundColor3 = Color3.fromRGB(50, 50, 56);
G2L["music_progress"].BackgroundTransparency = 0.12;
G2L["music_progress"].Position = UDim2.new(0, 10, 0, 76);
G2L["music_progress"].Size = UDim2.new(1, -116, 0, 12);
G2L["music_progress_corner"] = Instance.new("UICorner", G2L["music_progress"]);
G2L["music_progress_corner"].CornerRadius = UDim.new(0, 3);
G2L["music_progress_fill"] = Instance.new("Frame", G2L["music_progress"]);
G2L["music_progress_fill"].Name = "Fill";
G2L["music_progress_fill"].BorderSizePixel = 0;
G2L["music_progress_fill"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["music_progress_fill"].Size = UDim2.new(0, 0, 1, 0);
G2L["music_progress_fill_corner"] = Instance.new("UICorner", G2L["music_progress_fill"]);
G2L["music_progress_fill_corner"].CornerRadius = UDim.new(0, 3);
G2L["music_time"] = Instance.new("TextLabel", G2L["music_container"]);
G2L["music_time"].Name = "Time";
G2L["music_time"].BorderSizePixel = 0;
G2L["music_time"].BackgroundTransparency = 1;
G2L["music_time"].TextSize = 12;
G2L["music_time"].TextColor3 = Color3.fromRGB(184, 188, 202);
G2L["music_time"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_time"].Text = "00:00 / 00:00";
G2L["music_time"].Size = UDim2.new(0, 96, 0, 18);
G2L["music_time"].Position = UDim2.new(1, -104, 0, 72);
G2L["music_controls"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_controls"].Name = "Controls";
G2L["music_controls"].BackgroundTransparency = 1;
G2L["music_controls"].Position = UDim2.new(0, 10, 0, 108);
G2L["music_controls"].Size = UDim2.new(1, -20, 0, 34);
G2L["music_controls_layout"] = Instance.new("UIGridLayout", G2L["music_controls"]);
G2L["music_controls_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["music_controls_layout"].FillDirection = Enum.FillDirection.Horizontal;
G2L["music_controls_layout"].HorizontalAlignment = Enum.HorizontalAlignment.Left;
G2L["music_controls_layout"].VerticalAlignment = Enum.VerticalAlignment.Top;
G2L["music_controls_layout"].CellPadding = UDim2.new(0, 6, 0, 6);
G2L["music_controls_layout"].CellSize = UDim2.new(0, 72, 0, 32);
G2L["music_controls_layout"].FillDirectionMaxCells = 4;
local function makeMusicButton(key, text, width)
	G2L[key] = Instance.new("TextButton", G2L["music_controls"]);
	G2L[key].Name = text;
	G2L[key].BorderSizePixel = 0;
	G2L[key].TextSize = 13;
	G2L[key].TextColor3 = Color3.fromRGB(245, 246, 250);
	G2L[key].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
	G2L[key].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L[key].BackgroundTransparency = 0.22;
	G2L[key].Size = UDim2.new(0, width, 1, 0);
	G2L[key].Text = text;
	G2L[key.."_corner"] = Instance.new("UICorner", G2L[key]);
	G2L[key.."_corner"].CornerRadius = UDim.new(0, 5);
	G2L[key.."_stroke"] = Instance.new("UIStroke", G2L[key]);
	G2L[key.."_stroke"].Thickness = 1;
	G2L[key.."_stroke"].Color = Color3.fromRGB(155, 100, 255);
	G2L[key.."_stroke"].Transparency = 0.38;
	G2L[key.."_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
	G2L[key.."_stroke"].Name = "UIStroker";
end;
makeMusicButton("music_play", "Play", 50);
makeMusicButton("music_pause", "Pause", 58);
makeMusicButton("music_resume", "Resume", 66);
makeMusicButton("music_stop", "Stop", 52);
makeMusicButton("music_loop", "Loop", 56);
makeMusicButton("music_next", "Next", 54);
makeMusicButton("music_mode", "Mode", 60);
makeMusicButton("music_refresh", "Refresh", 70);
G2L["music_mix"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_mix"].Name = "Mix";
G2L["music_mix"].BackgroundTransparency = 1;
G2L["music_mix"].Position = UDim2.new(0, 10, 0, 154);
G2L["music_mix"].Size = UDim2.new(1, -20, 0, 32);
G2L["music_vol_label"] = Instance.new("TextLabel", G2L["music_mix"]);
G2L["music_vol_label"].BackgroundTransparency = 1;
G2L["music_vol_label"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_vol_label"].TextSize = 13;
G2L["music_vol_label"].TextColor3 = Color3.fromRGB(184, 188, 202);
G2L["music_vol_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_vol_label"].Text = "Volume";
G2L["music_vol_label"].Size = UDim2.new(0, 60, 1, 0);
G2L["music_vol_box"] = Instance.new("TextBox", G2L["music_mix"]);
G2L["music_vol_box"].Name = "VolumeBox";
G2L["music_vol_box"].BorderSizePixel = 0;
G2L["music_vol_box"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_vol_box"].BackgroundTransparency = 0.12;
G2L["music_vol_box"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_vol_box"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_vol_box"].TextSize = 13;
G2L["music_vol_box"].Text = "1";
G2L["music_vol_box"].ClearTextOnFocus = false;
G2L["music_vol_box"].Size = UDim2.new(0, 72, 1, 0);
G2L["music_vol_box"].Position = UDim2.new(0, 62, 0, 0);
G2L["music_vol_corner"] = Instance.new("UICorner", G2L["music_vol_box"]);
G2L["music_vol_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_speed_label"] = Instance.new("TextLabel", G2L["music_mix"]);
G2L["music_speed_label"].BackgroundTransparency = 1;
G2L["music_speed_label"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_speed_label"].TextSize = 13;
G2L["music_speed_label"].TextColor3 = Color3.fromRGB(184, 188, 202);
G2L["music_speed_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_speed_label"].Text = "Speed";
G2L["music_speed_label"].Size = UDim2.new(0, 52, 1, 0);
G2L["music_speed_label"].Position = UDim2.new(0, 150, 0, 0);
G2L["music_speed_box"] = Instance.new("TextBox", G2L["music_mix"]);
G2L["music_speed_box"].Name = "SpeedBox";
G2L["music_speed_box"].BorderSizePixel = 0;
G2L["music_speed_box"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_speed_box"].BackgroundTransparency = 0.12;
G2L["music_speed_box"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_speed_box"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_speed_box"].TextSize = 13;
G2L["music_speed_box"].Text = "1";
G2L["music_speed_box"].ClearTextOnFocus = false;
G2L["music_speed_box"].Size = UDim2.new(0, 72, 1, 0);
G2L["music_speed_box"].Position = UDim2.new(0, 204, 0, 0);
G2L["music_speed_corner"] = Instance.new("UICorner", G2L["music_speed_box"]);
G2L["music_speed_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_folder"] = Instance.new("TextLabel", G2L["music_mix"]);
G2L["music_folder"].Name = "FolderHint";
G2L["music_folder"].BackgroundTransparency = 1;
G2L["music_folder"].TextXAlignment = Enum.TextXAlignment.Right;
G2L["music_folder"].TextSize = 12;
G2L["music_folder"].TextColor3 = Color3.fromRGB(170, 170, 185);
G2L["music_folder"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_folder"].Text = "Nameless-Admin/Music";
G2L["music_folder"].Size = UDim2.new(1, -292, 1, 0);
G2L["music_folder"].Position = UDim2.new(0, 292, 0, 0);
G2L["music_list"] = Instance.new("ScrollingFrame", G2L["music_container"]);
G2L["music_list"].Name = "LocalList";
G2L["music_list"].BorderSizePixel = 0;
G2L["music_list"].BackgroundTransparency = 1;
G2L["music_list"].Position = UDim2.new(0, 8, 0, 198);
G2L["music_list"].Size = UDim2.new(1, -16, 1, -206);
G2L["music_list"].ScrollBarThickness = 4;
G2L["music_list"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["music_list"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["music_list"].CanvasSize = UDim2.new(0, 0, 0, 0);
G2L["music_list_layout"] = Instance.new("UIListLayout", G2L["music_list"]);
G2L["music_list_layout"].Padding = UDim.new(0, 6);
G2L["music_list_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["music_topbar"] = Instance.new("Frame", G2L["music_frame"]);
G2L["music_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 29);
G2L["music_topbar"].Size = UDim2.new(1, 0, 0, 44);
G2L["music_topbar"].Name = "Topbar";
G2L["music_header_accent"] = Instance.new("Frame", G2L["music_topbar"]);
G2L["music_header_accent"].Name = "HeaderAccent";
G2L["music_header_accent"].BorderSizePixel = 0;
G2L["music_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["music_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["music_header_accent"].Size = UDim2.new(0, 34, 0, 2);
G2L["music_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["music_header_accent_corner"] = Instance.new("UICorner", G2L["music_header_accent"]);
G2L["music_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["music_header_divider"] = Instance.new("Frame", G2L["music_topbar"]);
G2L["music_header_divider"].Name = "HeaderDivider";
G2L["music_header_divider"].BorderSizePixel = 0;
G2L["music_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["music_header_divider"].BackgroundTransparency = 0.9;
G2L["music_header_divider"].Position = UDim2.new(0, 14, 1, -1);
G2L["music_header_divider"].Size = UDim2.new(1, -28, 0, 1);
G2L["music_topbar"].BackgroundTransparency = 0.12;
G2L["commands_topbar_gradient0"] = Instance.new("UIGradient", G2L["music_topbar"]);
G2L["commands_topbar_gradient0"].Rotation = 90;
G2L["commands_topbar_gradient0"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
});
G2L["music_exit"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_exit"].BorderSizePixel = 0;
G2L["music_exit"].TextSize = 16;
G2L["music_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["music_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["music_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_exit"].BackgroundTransparency = 0.08;
G2L["music_exit"].Size = UDim2.new(0, 28, 0, 28);
G2L["music_exit"].Text = "x";
G2L["music_exit"].Name = "Exit";
G2L["music_exit"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["music_exit_corner"] = Instance.new("UICorner", G2L["music_exit"]);
G2L["music_exit_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_exit_stroke"] = Instance.new("UIStroke", G2L["music_exit"]);
G2L["music_exit_stroke"].Thickness = 1;
G2L["music_exit_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_exit_stroke"].Transparency = 0.38;
G2L["music_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_exit_stroke"].Name = "UIStroker";
G2L["music_minimize"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_minimize"].BorderSizePixel = 0;
G2L["music_minimize"].TextSize = 16;
G2L["music_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_minimize"].BackgroundTransparency = 0.18;
G2L["music_minimize"].Size = UDim2.new(0, 28, 0, 28);
G2L["music_minimize"].Text = "minus";
G2L["music_minimize"].Name = "Minimize";
G2L["music_minimize"].Position = UDim2.new(1, -78, 0.5, 0);
G2L["music_minimize_corner"] = Instance.new("UICorner", G2L["music_minimize"]);
G2L["music_minimize_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_minimize_stroke"] = Instance.new("UIStroke", G2L["music_minimize"]);
G2L["music_minimize_stroke"].Thickness = 1;
G2L["music_minimize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_minimize_stroke"].Transparency = 0.38;
G2L["music_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_minimize_stroke"].Name = "UIStroker";
G2L["music_maximize"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_maximize"].BorderSizePixel = 0;
G2L["music_maximize"].TextSize = 16;
G2L["music_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_maximize"].BackgroundTransparency = 0.18;
G2L["music_maximize"].Size = UDim2.new(0, 28, 0, 28);
G2L["music_maximize"].Text = "square-corner-line";
G2L["music_maximize"].Name = "Maximize";
G2L["music_maximize"].Position = UDim2.new(1, -44, 0.5, 0);
G2L["music_maximize_corner"] = Instance.new("UICorner", G2L["music_maximize"]);
G2L["music_maximize_corner"].CornerRadius = UDim.new(0, 5);
G2L["music_maximize_stroke"] = Instance.new("UIStroke", G2L["music_maximize"]);
G2L["music_maximize_stroke"].Thickness = 1;
G2L["music_maximize_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_maximize_stroke"].Transparency = 0.38;
G2L["music_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_maximize_stroke"].Name = "UIStroker";
G2L["music_title"] = Instance.new("TextLabel", G2L["music_topbar"]);
G2L["music_title"].TextWrapped = true;
G2L["music_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["music_title"].BorderSizePixel = 0;
G2L["music_title"].TextSize = 18;
G2L["music_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["music_title"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["music_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_title"].BackgroundTransparency = 1;
G2L["music_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["music_title"].Size = UDim2.new(0, 190, 1, 0);
G2L["music_title"].Text = "Music Player";
G2L["music_title"].Name = "Title";
G2L["music_title"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["music_topbar_corner"] = Instance.new("UICorner", G2L["music_topbar"]);
G2L["music_topbar_corner"].CornerRadius = UDim.new(0, 10);
G2L["music_topbar_stroke"] = Instance.new("UIStroke", G2L["music_topbar"]);
G2L["music_topbar_stroke"].Thickness = 1;
G2L["music_topbar_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_topbar_stroke"].Transparency = 0.38;
G2L["music_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_topbar_stroke"].Name = "UIStroker";
G2L["music_frame_corner"] = Instance.new("UICorner", G2L["music_frame"]);
G2L["music_frame_corner"].CornerRadius = UDim.new(0, 10);
G2L["music_frame_gradient"] = Instance.new("UIGradient", G2L["music_frame"]);
G2L["music_frame_gradient"].Rotation = 90;
G2L["music_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
});
G2L["music_frame_stroke"] = Instance.new("UIStroke", G2L["music_frame"]);
G2L["music_frame_stroke"].Thickness = 1;
G2L["music_frame_stroke"].Color = Color3.fromRGB(155, 100, 255);
G2L["music_frame_stroke"].Transparency = 0.38;
G2L["music_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_frame_stroke"].Name = "UIStroker";


do
	local c = G2L["music_container"]
	local ctrls = G2L["music_controls"]
	local grid = G2L["music_controls_layout"]
	local mix = G2L["music_mix"]
	local list = G2L["music_list"]
	local input = G2L["music_input"]
	local load = G2L["music_load"]
	local now = G2L["music_now"]
	local status = G2L["music_status"]
	local progress = G2L["music_progress"]
	local time = G2L["music_time"]
	local vlab = G2L["music_vol_label"]
	local vbox = G2L["music_vol_box"]
	local slab = G2L["music_speed_label"]
	local sbox = G2L["music_speed_box"]
	local folder = G2L["music_folder"]
	local buttons = {G2L["music_play"], G2L["music_pause"], G2L["music_resume"], G2L["music_stop"], G2L["music_loop"], G2L["music_next"], G2L["music_mode"], G2L["music_refresh"]}
	local function addTextLimit(obj, minv, maxv)
		if not obj or obj:FindFirstChild("MusicTextLimit") then return end
		local t = Instance.new("UITextSizeConstraint", obj)
		t.Name = "MusicTextLimit"
		t.MinTextSize = minv
		t.MaxTextSize = maxv
	end
	addTextLimit(G2L["music_title"], 12, 18)
	addTextLimit(input, 11, 15)
	addTextLimit(load, 11, 14)
	addTextLimit(now, 11, 14)
	addTextLimit(status, 10, 13)
	addTextLimit(time, 10, 12)
	addTextLimit(vlab, 10, 13)
	addTextLimit(vbox, 10, 13)
	addTextLimit(slab, 10, 13)
	addTextLimit(sbox, 10, 13)
	addTextLimit(folder, 9, 12)
	for _, b in buttons do
		if b then
			b.TextScaled = true
			addTextLimit(b, 10, 13)
		end
	end
	local function lay()
		if not (c and c.Parent) then return end
		local w = math.max(0, c.AbsoluteSize.X)
		local h = math.max(0, c.AbsoluteSize.Y)
		if w <= 0 or h <= 0 then return end
		local pad = 8
		local rightW = w < 430 and 78 or 96
		if input then
			input.Position = UDim2.new(0, pad, 0, 8)
			input.Size = UDim2.new(1, -(rightW + (pad * 3)), 0, 30)
		end
		if load then
			load.Position = UDim2.new(1, -(rightW + pad), 0, 8)
			load.Size = UDim2.new(0, rightW, 0, 30)
		end
		if now then
			now.Position = UDim2.new(0, pad + 2, 0, 44)
			now.Size = UDim2.new(1, -(rightW + (pad * 3) + 2), 0, 22)
		end
		if status then
			status.Position = UDim2.new(1, -(rightW + pad), 0, 44)
			status.Size = UDim2.new(0, rightW, 0, 22)
		end
		if progress then
			progress.Position = UDim2.new(0, pad + 2, 0, 76)
			progress.Size = UDim2.new(1, -(rightW + (pad * 3) + 2), 0, 12)
		end
		if time then
			time.Position = UDim2.new(1, -(rightW + pad), 0, 72)
			time.Size = UDim2.new(0, rightW, 0, 18)
		end
		local avail = math.max(1, w - 20)
		local minBtn = w < 410 and 66 or 72
		local cols = math.clamp(math.floor((avail + 6) / (minBtn + 6)), 2, 8)
		if w < 430 then cols = math.min(cols, 4) end
		local cellW = math.floor((avail - ((cols - 1) * 6)) / cols)
		local rows = math.ceil(#buttons / cols)
		local ch = (rows * 32) + ((rows - 1) * 6)
		if grid then
			grid.FillDirectionMaxCells = cols
			grid.CellPadding = UDim2.new(0, 6, 0, 6)
			grid.CellSize = UDim2.new(0, cellW, 0, 32)
		end
		if ctrls then
			ctrls.Position = UDim2.new(0, 10, 0, 102)
			ctrls.Size = UDim2.new(1, -20, 0, ch)
		end
		local mixY = 102 + ch + 12
		local mixH = w < 430 and 58 or 32
		if mix then
			mix.Position = UDim2.new(0, 10, 0, mixY)
			mix.Size = UDim2.new(1, -20, 0, mixH)
		end
		local boxW = w < 390 and 58 or 72
		if vlab then vlab.Position = UDim2.new(0, 0, 0, 0); vlab.Size = UDim2.new(0, 56, 0, 32) end
		if vbox then vbox.Position = UDim2.new(0, 62, 0, 0); vbox.Size = UDim2.new(0, boxW, 0, 32) end
		local sx = 74 + boxW
		if slab then slab.Position = UDim2.new(0, sx, 0, 0); slab.Size = UDim2.new(0, 48, 0, 32) end
		if sbox then sbox.Position = UDim2.new(0, sx + 54, 0, 0); sbox.Size = UDim2.new(0, boxW, 0, 32) end
		if folder then
			if w < 430 then
				folder.TextXAlignment = Enum.TextXAlignment.Left
				folder.Position = UDim2.new(0, 0, 0, 34)
				folder.Size = UDim2.new(1, 0, 0, 20)
			else
				folder.TextXAlignment = Enum.TextXAlignment.Right
				folder.Position = UDim2.new(0, sx + 60 + boxW, 0, 0)
				folder.Size = UDim2.new(1, -(sx + 60 + boxW), 0, 32)
			end
		end
		local ly = mixY + mixH + 10
		if list then
			list.Position = UDim2.new(0, 8, 0, ly)
			list.Size = UDim2.new(1, -16, 1, -(ly + 8))
		end
	end
	c:GetPropertyChangedSignal("AbsoluteSize"):Connect(lay)
	task.defer(lay)
end

do
	local root = G2L["1"];
	local accent = Color3.fromRGB(155, 100, 255);
	local regularFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	local semiboldFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
	local function addCorner(parent, radius)
		local item = Instance.new("UICorner", parent);
		item.CornerRadius = UDim.new(0, radius or 5);
		return item;
	end;
	local function addStroke(parent, thickness)
		local item = Instance.new("UIStroke", parent);
		item.Thickness = thickness or 1.5;
		item.Color = accent;
		item.Transparency = 0.38;
		item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
		item.Name = "UIStroker";
		return item;
	end;
	local function makeButton(parent, name, text, size, position, background)
		local item = Instance.new("TextButton", parent);
		item.Name = name;
		item.BorderSizePixel = 0;
		item.AutoButtonColor = true;
		item.BackgroundColor3 = background or Color3.fromRGB(31, 32, 42);
		item.BackgroundTransparency = 0.12;
		item.Text = text;
		item.TextColor3 = Color3.fromRGB(245, 246, 250);
		item.TextSize = 13;
		item.FontFace = semiboldFont;
		item.Size = size;
		item.Position = position;
		addCorner(item, 5);
		addStroke(item, 1.5);
		return item;
	end;

	local frame = Instance.new("Frame", root);
	frame.Name = "ScriptHub";
	frame.BorderSizePixel = 0;
	frame.BackgroundColor3 = Color3.fromRGB(15, 16, 21);
	frame.BackgroundTransparency = 0.1;
	frame.AnchorPoint = Vector2.new(0.5, 0.5);
	frame.Position = UDim2.new(0.5, 0, 0.5, 0);
	frame.Size = UDim2.new(0, 760, 0, 520);
	frame.Visible = false;
	frame.ClipsDescendants = true;
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame);
	frameSizeConstraint.MinSize = Vector2.new(320, 300);
	addCorner(frame, 10);
	addStroke(frame, 1);
	local frameGradient = Instance.new("UIGradient", frame);
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
	});

	local topbar = Instance.new("Frame", frame);
	topbar.Name = "Topbar";
	topbar.BorderSizePixel = 0;
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	topbar.BackgroundTransparency = 0.12;
	topbar.Size = UDim2.new(1, 0, 0, 76);
	local topbarGradient = Instance.new("UIGradient", topbar);
	topbarGradient.Name = "TopbarGradient";
	topbarGradient.Rotation = 90;
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	});
	addCorner(topbar, 10);
	addStroke(topbar, 1);

	local publicTab = makeButton(topbar, "PublicTab", "Public Hub", UDim2.new(0.20, -8, 0, 24), UDim2.new(0, 10, 0, 56), Color3.fromRGB(52, 46, 74));
	publicTab.TextSize = 12;
	publicTab.AnchorPoint = Vector2.new(0, 0.5);
	publicTab.Position = UDim2.new(0, 10, 0, 56);

	local supportedTab = makeButton(topbar, "SupportedTab", "NA Scripts", UDim2.new(0.22, -8, 0, 24), UDim2.new(0.20, 6, 0, 56), Color3.fromRGB(29, 30, 40));
	supportedTab.TextSize = 12;
	supportedTab.AnchorPoint = Vector2.new(0, 0.5);

	local savedTab = makeButton(topbar, "SavedTab", "Saved Scripts", UDim2.new(0.24, -8, 0, 24), UDim2.new(0.42, 6, 0, 56), Color3.fromRGB(29, 30, 40));
	savedTab.TextSize = 12;
	savedTab.AnchorPoint = Vector2.new(0, 0.5);

	local engine = makeButton(topbar, "Engine", "Engine: RScripts", UDim2.new(0.34, -16, 0, 24), UDim2.new(0.66, 6, 0, 56), Color3.fromRGB(29, 30, 40));
	engine.TextSize = 12;
	engine.AnchorPoint = Vector2.new(0, 0.5);

	local title = Instance.new("TextLabel", topbar);
	title.Name = "Title";
	local headerAccent = Instance.new("Frame", topbar);
	headerAccent.Name = "HeaderAccent";
	headerAccent.BorderSizePixel = 0;
	headerAccent.BackgroundColor3 = Color3.fromRGB(155, 100, 255);
	headerAccent.AnchorPoint = Vector2.new(0.5, 1);
	headerAccent.Size = UDim2.new(0, 34, 0, 2);
	headerAccent.Position = UDim2.new(0.5, 0, 1, -2);
	addCorner(headerAccent, 1);
	title.BorderSizePixel = 0;
	title.BackgroundTransparency = 1;
	title.AnchorPoint = Vector2.new(0.5, 0);
	title.Position = UDim2.new(0.5, 0, 0, 3);
	title.Size = UDim2.new(1, -150, 0, 34);
	title.TextXAlignment = Enum.TextXAlignment.Center;
	title.TextTruncate = Enum.TextTruncate.AtEnd;
	title.Text = "Script Hub";
	title.TextColor3 = Color3.fromRGB(232, 234, 242);
	title.TextSize = 18;
	title.FontFace = semiboldFont;

	local minimize = makeButton(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -70, 0, 19), Color3.fromRGB(31, 32, 42));
	minimize.AnchorPoint = Vector2.new(1, 0.5);
	minimize.BackgroundTransparency = 0.18;
	minimize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	minimize.TextSize = 16;
	local minimizeStroke = minimize:FindFirstChild("UIStroker");
	if minimizeStroke then minimizeStroke.Thickness = 1; end;
	local maximize = makeButton(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -40, 0, 19), Color3.fromRGB(31, 32, 42));
	maximize.AnchorPoint = Vector2.new(1, 0.5);
	maximize.BackgroundTransparency = 0.18;
	maximize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	maximize.TextSize = 16;
	local maximizeStroke = maximize:FindFirstChild("UIStroker");
	if maximizeStroke then maximizeStroke.Thickness = 1; end;
	local exit = makeButton(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -10, 0, 19), Color3.fromRGB(60, 32, 39));
	exit.AnchorPoint = Vector2.new(1, 0.5);
	exit.BackgroundTransparency = 0.18;
	exit.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	exit.TextSize = 16;
	local exitStroke = exit:FindFirstChild("UIStroker");
	if exitStroke then exitStroke.Thickness = 1; end;

	local container = Instance.new("Frame", frame);
	container.Name = "Container";
	container.BorderSizePixel = 0;
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	container.BackgroundTransparency = 0.18;
	container.AnchorPoint = Vector2.new(0.5, 1);
	container.Position = UDim2.new(0.5, 0, 1, -10);
	container.Size = UDim2.new(1, -20, 1, -98);
	container.ClipsDescendants = true;
	addCorner(container, 4);
	local containerGradient = Instance.new("UIGradient", container);
	containerGradient.Rotation = 90;
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	});

	local searchRow = Instance.new("Frame", container);
	searchRow.Name = "SearchRow";
	searchRow.BorderSizePixel = 0;
	searchRow.BackgroundColor3 = Color3.fromRGB(28, 29, 38);
	searchRow.BackgroundTransparency = 0.12;
	searchRow.Position = UDim2.new(0, 10, 0, 10);
	searchRow.Size = UDim2.new(1, -20, 0, 38);
	addCorner(searchRow, 4);

	local searchBox = Instance.new("TextBox", searchRow);
	searchBox.Name = "SearchBox";
	searchBox.BorderSizePixel = 0;
	searchBox.BackgroundTransparency = 1;
	searchBox.ClearTextOnFocus = false;
	searchBox.TextXAlignment = Enum.TextXAlignment.Left;
	searchBox.PlaceholderText = "Search for scripts (rscripts.net)";
	searchBox.PlaceholderColor3 = Color3.fromRGB(132, 136, 152);
	searchBox.Text = "";
	searchBox.TextColor3 = Color3.fromRGB(232, 234, 242);
	searchBox.TextSize = 14;
	searchBox.FontFace = regularFont;
	searchBox.Position = UDim2.new(0, 10, 0, 0);
	searchBox.Size = UDim2.new(1, -112, 1, 0);

	local search = makeButton(searchRow, "Search", "Search", UDim2.new(0, 92, 0, 26), UDim2.new(1, -98, 0.5, -13), Color3.fromRGB(52, 46, 74));

	local controls = Instance.new("ScrollingFrame", container);
	controls.Name = "Controls";
	controls.BorderSizePixel = 0;
	controls.BackgroundTransparency = 1;
	controls.Position = UDim2.new(0, 10, 0, 56);
	controls.Size = UDim2.new(1, -20, 0, 34);
	controls.AutomaticCanvasSize = Enum.AutomaticSize.X;
	controls.CanvasSize = UDim2.new();
	controls.ScrollingDirection = Enum.ScrollingDirection.X;
	controls.ScrollBarThickness = 2;
	controls.ScrollBarImageColor3 = Color3.fromRGB(100, 92, 124);

	local controlsLayout = Instance.new("UIListLayout", controls);
	controlsLayout.FillDirection = Enum.FillDirection.Horizontal;
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left;
	controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center;
	controlsLayout.Padding = UDim.new(0, 6);
	controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder;

	local function controlButton(name, text, width, order)
		local item = makeButton(controls, name, text, UDim2.new(0, width, 0, 28), UDim2.new(), Color3.fromRGB(31, 32, 42));
		item.LayoutOrder = order;
		return item;
	end;
	controlButton("First", "First", 58, 1);
	controlButton("Prev", "Prev", 58, 2);
	local pageInfo = Instance.new("TextLabel", controls);
	pageInfo.Name = "PageInfo";
	pageInfo.BackgroundTransparency = 1;
	pageInfo.Size = UDim2.new(0, 126, 0, 28);
	pageInfo.LayoutOrder = 3;
	pageInfo.Text = "Page 1 / 1";
	pageInfo.TextColor3 = Color3.fromRGB(206, 209, 220);
	pageInfo.TextSize = 13;
	pageInfo.FontFace = regularFont;
	controlButton("Next", "Next", 58, 4);
	controlButton("Last", "Last", 58, 5);
	controlButton("Filter", "Filter: All", 112, 6);

	local results = Instance.new("ScrollingFrame", container);
	results.Name = "Results";
	results.BorderSizePixel = 0;
	results.BackgroundTransparency = 1;
	results.Position = UDim2.new(0, 10, 0, 98);
	results.Size = UDim2.new(1, -34, 1, -108);
	results.ScrollBarThickness = 0;
	results.ScrollBarImageTransparency = 1;
	results.AutomaticCanvasSize = Enum.AutomaticSize.Y;
	results.CanvasSize = UDim2.new();

	local resultsLayout = Instance.new("UIListLayout", results);
	resultsLayout.Name = "Layout";
	resultsLayout.Padding = UDim.new(0, 8);
	resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder;
	local resultsPadding = Instance.new("UIPadding", results);
	resultsPadding.PaddingTop = UDim.new(0, 2);
	resultsPadding.PaddingBottom = UDim.new(0, 8);
	resultsPadding.PaddingLeft = UDim.new(0, 2);
	resultsPadding.PaddingRight = UDim.new(0, 2);
end


do
	local root = G2L["1"]
	local accent = Color3.fromRGB(155, 100, 255)
	local regularFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	local semiboldFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	local function corner(parent, radius)
		local item = Instance.new("UICorner", parent)
		item.CornerRadius = UDim.new(0, radius or 5)
		return item
	end
	local function stroke(parent, thickness)
		local item = Instance.new("UIStroke", parent)
		item.Name = "UIStroker"
		item.Thickness = thickness or 1.5
		item.Color = accent
		item.Transparency = 0.38
		item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		return item
	end
	local function button(parent, name, text, size, position, color)
		local item = Instance.new("TextButton", parent)
		item.Name = name
		item.BorderSizePixel = 0
		item.AutoButtonColor = true
		item.BackgroundColor3 = color or Color3.fromRGB(31, 32, 42)
		item.BackgroundTransparency = 0.18
		item.Text = text
		item.TextColor3 = Color3.fromRGB(245, 246, 250)
		item.TextSize = 13
		item.FontFace = semiboldFont
		item.Size = size
		item.Position = position
		corner(item, 5)
		stroke(item, 1.5)
		return item
	end

	local frame = Instance.new("Frame", root)
	frame.Name = "SubplaceViewer"
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.fromRGB(15, 16, 21)
	frame.BackgroundTransparency = 0.1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.Size = UDim2.new(0, 780, 0, 530)
	frame.Visible = false
	frame.ClipsDescendants = true
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame)
	frameSizeConstraint.MinSize = Vector2.new(320, 280)
	corner(frame, 10)
	stroke(frame, 1)
	local frameGradient = Instance.new("UIGradient", frame)
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
	})

	local topbar = Instance.new("Frame", frame)
	topbar.Name = "Topbar"
	topbar.BorderSizePixel = 0
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 29)
	topbar.BackgroundTransparency = 0.12
	topbar.Size = UDim2.new(1, 0, 0, 76)
	local topbarGradient = Instance.new("UIGradient", topbar)
	topbarGradient.Name = "TopbarGradient"
	topbarGradient.Rotation = 90
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	})
	corner(topbar, 10)
	stroke(topbar, 1)

	local title = Instance.new("TextLabel", topbar)
	title.Name = "Title"
	local headerAccent = Instance.new("Frame", topbar)
	headerAccent.Name = "HeaderAccent"
	headerAccent.BorderSizePixel = 0
	headerAccent.BackgroundColor3 = Color3.fromRGB(155, 100, 255)
	headerAccent.AnchorPoint = Vector2.new(0.5, 1)
	headerAccent.Size = UDim2.new(0, 34, 0, 2)
	headerAccent.Position = UDim2.new(0.5, 0, 1, -2)
	corner(headerAccent, 1)
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0, 3)
	title.Size = UDim2.new(1, -150, 0, 34)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = "Subplace Viewer"
	title.TextColor3 = Color3.fromRGB(242, 243, 248)
	title.TextSize = 18
	title.FontFace = semiboldFont

	local refresh = button(topbar, "Refresh", "Refresh", UDim2.new(0.42, -10, 0, 24), UDim2.new(0, 10, 0, 56), Color3.fromRGB(48, 42, 68))
	refresh.AnchorPoint = Vector2.new(0, 0.5)
	local minimize = button(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -70, 0, 19))
	minimize.AnchorPoint = Vector2.new(1, 0.5)
	minimize.BackgroundTransparency = 0.18
	minimize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	minimize.TextSize = 16
	local minimizeStroke = minimize:FindFirstChild("UIStroker")
	if minimizeStroke then minimizeStroke.Thickness = 1 end
	local maximize = button(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -40, 0, 19))
	maximize.AnchorPoint = Vector2.new(1, 0.5)
	maximize.BackgroundTransparency = 0.18
	maximize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	maximize.TextSize = 16
	local maximizeStroke = maximize:FindFirstChild("UIStroker")
	if maximizeStroke then maximizeStroke.Thickness = 1 end
	local exit = button(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -10, 0, 19), Color3.fromRGB(60, 32, 39))
	exit.AnchorPoint = Vector2.new(1, 0.5)
	exit.BackgroundTransparency = 0.18
	exit.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	exit.TextSize = 16
	local exitStroke = exit:FindFirstChild("UIStroker")
	if exitStroke then exitStroke.Thickness = 1 end

	local container = Instance.new("Frame", frame)
	container.Name = "Container"
	container.BorderSizePixel = 0
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 29)
	container.BackgroundTransparency = 0.18
	container.AnchorPoint = Vector2.new(0.5, 1)
	container.Position = UDim2.new(0.5, 0, 1, -10)
	container.Size = UDim2.new(1, -20, 1, -98)
	container.ClipsDescendants = true
	corner(container, 4)
	local containerGradient = Instance.new("UIGradient", container)
	containerGradient.Rotation = 90
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	})

	local search = Instance.new("TextBox", container)
	search.Name = "Search"
	search.BorderSizePixel = 0
	search.BackgroundColor3 = Color3.fromRGB(28, 29, 38)
	search.BackgroundTransparency = 0.1
	search.ClearTextOnFocus = false
	search.PlaceholderText = "Search subplaces..."
	search.PlaceholderColor3 = Color3.fromRGB(132, 136, 152)
	search.Text = ""
	search.TextColor3 = Color3.fromRGB(232, 234, 242)
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.TextSize = 14
	search.FontFace = regularFont
	search.Position = UDim2.new(0, 8, 0, 8)
	search.Size = UDim2.new(1, -16, 0, 32)
	corner(search, 5)
	stroke(search, 1.25)

	button(container, "Filter", "All Places", UDim2.new(0.31, -8, 0, 30), UDim2.new(0, 8, 0, 46))
	button(container, "Sort", "Sort: Name", UDim2.new(0.37, -8, 0, 30), UDim2.new(0.31, 4, 0, 46))
	button(container, "Current", "Current", UDim2.new(0.32, -12, 0, 30), UDim2.new(0.68, 4, 0, 46))

	local status = Instance.new("TextLabel", container)
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 10, 0, 80)
	status.Size = UDim2.new(1, -20, 0, 22)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Ready"
	status.TextColor3 = Color3.fromRGB(184, 188, 202)
	status.TextSize = 13
	status.FontFace = regularFont

	local list = Instance.new("ScrollingFrame", container)
	list.Name = "List"
	list.BorderSizePixel = 0
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 8, 0, 106)
	list.Size = UDim2.new(1, -32, 1, -114)
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()

	local layout = Instance.new("UIListLayout", list)
	layout.Name = "Layout"
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local padding = Instance.new("UIPadding", list)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 4)
end


do
	local root = G2L["1"]
	local accent = Color3.fromRGB(155, 100, 255)
	local regularFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	local semiboldFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	local iconFont = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	local function corner(parent, radius)
		local item = Instance.new("UICorner", parent)
		item.CornerRadius = UDim.new(0, radius or 5)
		return item
	end
	local function stroke(parent, thickness)
		local item = Instance.new("UIStroke", parent)
		item.Name = "UIStroker"
		item.Thickness = thickness or 1.5
		item.Color = accent
		item.Transparency = 0.38
		item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		return item
	end
	local function button(parent, name, text, size, position, color)
		local item = Instance.new("TextButton", parent)
		item.Name = name
		item.BorderSizePixel = 0
		item.AutoButtonColor = true
		item.BackgroundColor3 = color or Color3.fromRGB(31, 32, 42)
		item.BackgroundTransparency = 0.18
		item.Text = text
		item.TextColor3 = Color3.fromRGB(245, 246, 250)
		item.TextSize = 13
		item.FontFace = semiboldFont
		item.Size = size
		item.Position = position
		corner(item, 5)
		stroke(item, 1.5)
		return item
	end

	local frame = Instance.new("Frame", root)
	frame.Name = "ServerList"
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.fromRGB(15, 16, 21)
	frame.BackgroundTransparency = 0.1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.Size = UDim2.new(0, 820, 0, 560)
	frame.Visible = false
	frame.ClipsDescendants = true
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame)
	frameSizeConstraint.MinSize = Vector2.new(340, 300)
	corner(frame, 10)
	stroke(frame, 1)
	local frameGradient = Instance.new("UIGradient", frame)
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
	})

	local topbar = Instance.new("Frame", frame)
	topbar.Name = "Topbar"
	topbar.BorderSizePixel = 0
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 29)
	topbar.BackgroundTransparency = 0.12
	topbar.Size = UDim2.new(1, 0, 0, 84)
	local topbarGradient = Instance.new("UIGradient", topbar)
	topbarGradient.Rotation = 90
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	})
	corner(topbar, 10)
	stroke(topbar, 1)

	local title = Instance.new("TextLabel", topbar)
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0, 3)
	title.Size = UDim2.new(1, -150, 0, 34)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = "Server List"
	title.TextColor3 = Color3.fromRGB(242, 243, 248)
	title.TextSize = 18
	title.FontFace = semiboldFont

	local minimize = button(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -70, 0, 19))
	minimize.AnchorPoint = Vector2.new(1, 0.5)
	minimize.FontFace = iconFont
	minimize.TextSize = 16
	local maximize = button(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -40, 0, 19))
	maximize.AnchorPoint = Vector2.new(1, 0.5)
	maximize.FontFace = iconFont
	maximize.TextSize = 16
	local exit = button(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -10, 0, 19), Color3.fromRGB(60, 32, 39))
	exit.AnchorPoint = Vector2.new(1, 0.5)
	exit.FontFace = iconFont
	exit.TextSize = 16

	local placeId = Instance.new("TextBox", topbar)
	placeId.Name = "PlaceId"
	placeId.BorderSizePixel = 0
	placeId.BackgroundColor3 = Color3.fromRGB(28, 29, 38)
	placeId.BackgroundTransparency = 0.08
	placeId.ClearTextOnFocus = false
	placeId.PlaceholderText = "Place ID"
	placeId.PlaceholderColor3 = Color3.fromRGB(132, 136, 152)
	placeId.Text = ""
	placeId.TextColor3 = Color3.fromRGB(232, 234, 242)
	placeId.TextXAlignment = Enum.TextXAlignment.Left
	placeId.TextSize = 13
	placeId.FontFace = regularFont
	placeId.Position = UDim2.new(0, 10, 0, 46)
	placeId.Size = UDim2.new(1, -226, 0, 28)
	corner(placeId, 5)
	stroke(placeId, 1.25)
	local placePad = Instance.new("UIPadding", placeId)
	placePad.PaddingLeft = UDim.new(0, 9)
	placePad.PaddingRight = UDim.new(0, 9)

	local current = button(topbar, "Current", "Current Place", UDim2.new(0, 96, 0, 28), UDim2.new(1, -206, 0, 46), Color3.fromRGB(48, 42, 68))
	local refresh = button(topbar, "Refresh", "Refresh", UDim2.new(0, 96, 0, 28), UDim2.new(1, -106, 0, 46), Color3.fromRGB(48, 42, 68))

	local container = Instance.new("Frame", frame)
	container.Name = "Container"
	container.BorderSizePixel = 0
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 29)
	container.BackgroundTransparency = 0.18
	container.AnchorPoint = Vector2.new(0.5, 1)
	container.Position = UDim2.new(0.5, 0, 1, -10)
	container.Size = UDim2.new(1, -20, 1, -106)
	container.ClipsDescendants = true
	corner(container, 5)
	local containerGradient = Instance.new("UIGradient", container)
	containerGradient.Rotation = 90
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	})

	local controls = Instance.new("Frame", container)
	controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.Position = UDim2.new(0, 8, 0, 8)
	controls.Size = UDim2.new(1, -16, 0, 32)
	local controlsGrid = Instance.new("UIGridLayout", controls)
	controlsGrid.CellPadding = UDim2.new(0, 6, 0, 0)
	controlsGrid.CellSize = UDim2.new(0.25, -5, 1, 0)
	controlsGrid.FillDirectionMaxCells = 4
	controlsGrid.SortOrder = Enum.SortOrder.LayoutOrder
	local layoutMode = button(controls, "Layout", "Layout: List", UDim2.new(), UDim2.new(), Color3.fromRGB(48, 42, 68))
	layoutMode.LayoutOrder = 1
	local sortMode = button(controls, "Sort", "Sort: Latency", UDim2.new(), UDim2.new(), Color3.fromRGB(48, 42, 68))
	sortMode.LayoutOrder = 2
	local hideFull = button(controls, "HideFull", "Hide Full: OFF", UDim2.new(), UDim2.new())
	hideFull.LayoutOrder = 3
	local copyPlayers = button(controls, "CopyPlayers", "Copy Players", UDim2.new(), UDim2.new())
	copyPlayers.LayoutOrder = 4

	local status = Instance.new("TextLabel", container)
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 10, 0, 44)
	status.Size = UDim2.new(1, -20, 0, 22)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Ready"
	status.TextColor3 = Color3.fromRGB(184, 188, 202)
	status.TextSize = 13
	status.FontFace = regularFont

	local list = Instance.new("ScrollingFrame", container)
	list.Name = "List"
	list.BorderSizePixel = 0
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 8, 0, 70)
	list.Size = UDim2.new(1, -32, 1, -78)
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y

	local layout = Instance.new("UIListLayout", list)
	layout.Name = "Layout"
	layout.Padding = UDim.new(0, 7)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local padding = Instance.new("UIPadding", list)
	padding.Name = "Padding"
	padding.PaddingTop = UDim.new(0, 2)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 2)
	padding.PaddingRight = UDim.new(0, 6)
end
G2L.nc0 = Instance.new("Frame", G2L["1"]);
G2L.nc0.BorderSizePixel = 0;
G2L.nc0.BackgroundColor3 = Color3.fromRGB(24, 24, 29);
G2L.nc0.Size = UDim2.new(0, 480, 0, 400);
G2L.nc0.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.nc0.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.nc0.Name = "NAChatUI";
G2L.nc0.Visible = false;
G2L.nc0.ZIndex = 1;
G2L.nc0.BackgroundTransparency = 0.05;
G2L.nc0.ClipsDescendants = true;
G2L.ndr = Instance.new("UICorner", G2L.nc0);
G2L.ndr.CornerRadius = UDim.new(0, 10);
G2L.nds = Instance.new("UIGradient", G2L.nc0);
G2L.nds.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(29, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 24, 29))
});
G2L.ndt = Instance.new("UIStroke", G2L.nc0);
G2L.ndt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndt.Thickness = 2;
G2L.ndt.Color = Color3.fromRGB(154, 99, 255);
G2L.nc1 = Instance.new("Frame", G2L.nc0);
G2L.nc1.BorderSizePixel = 0;
G2L.nc1.BackgroundColor3 = Color3.fromRGB(39, 39, 44);
G2L.nc1.Size = UDim2.new(1, 0, 0, 40);
G2L.nc1.Name = "Topbar";
G2L.nc1.BackgroundTransparency = 0.1;
G2L.nc1.ZIndex = 5;
G2L.nc2 = Instance.new("TextButton", G2L.nc1);
G2L.nc2.BorderSizePixel = 0;
G2L.nc2.TextSize = 16;
G2L.nc2.TextColor3 = Color3.fromRGB(244, 244, 244);
G2L.nc2.BackgroundColor3 = Color3.fromRGB(184, 54, 54);
G2L.nc2.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nc2.AnchorPoint = Vector2.new(1, 0.5);
G2L.nc2.BackgroundTransparency = 0.2;
G2L.nc2.Size = UDim2.new(0, 26, 0, 26);
G2L.nc2.Text = "×";
G2L.nc2.Name = "Exit";
G2L.nc2.Position = UDim2.new(1, -10, 0.5, 0);
G2L.nc2.ZIndex = 5;
G2L.nc3 = Instance.new("UICorner", G2L.nc2);
G2L.nc3.CornerRadius = UDim.new(0, 6);
G2L.nc4 = Instance.new("UIStroke", G2L.nc2);
G2L.nc4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.nc4.Thickness = 2;
G2L.nc4.Color = Color3.fromRGB(154, 99, 255);
G2L.nc5 = Instance.new("TextButton", G2L.nc1);
G2L.nc5.BorderSizePixel = 0;
G2L.nc5.TextSize = 16;
G2L.nc5.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nc5.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nc5.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nc5.AnchorPoint = Vector2.new(1, 0.5);
G2L.nc5.BackgroundTransparency = 0.2;
G2L.nc5.Size = UDim2.new(0, 26, 0, 26);
G2L.nc5.Text = "−";
G2L.nc5.Name = "Minimize";
G2L.nc5.Position = UDim2.new(1, -40, 0.5, 0);
G2L.nc5.ZIndex = 5;
G2L.nc6 = Instance.new("UICorner", G2L.nc5);
G2L.nc6.CornerRadius = UDim.new(0, 6);
G2L.nc7 = Instance.new("UIStroke", G2L.nc5);
G2L.nc7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.nc7.Thickness = 2;
G2L.nc7.Color = Color3.fromRGB(154, 99, 255);
G2L.nc8 = Instance.new("TextButton", G2L.nc1);
G2L.nc8.BorderSizePixel = 0;
G2L.nc8.TextSize = 14;
G2L.nc8.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nc8.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nc8.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nc8.AnchorPoint = Vector2.new(1, 0.5);
G2L.nc8.BackgroundTransparency = 0.2;
G2L.nc8.Size = UDim2.new(0, 70, 0, 26);
G2L.nc8.Text = "Clear";
G2L.nc8.Name = "ClearChat";
G2L.nc8.Position = UDim2.new(1, -80, 0.5, 0);
G2L.nc8.ZIndex = 5;
G2L.nc9 = Instance.new("UICorner", G2L.nc8);
G2L.nc9.CornerRadius = UDim.new(0, 6);
G2L.nca = Instance.new("UIStroke", G2L.nc8);
G2L.nca.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.nca.Thickness = 2;
G2L.nca.Color = Color3.fromRGB(154, 99, 255);
G2L.ncb = Instance.new("TextLabel", G2L.nc1);
G2L.ncb.BorderSizePixel = 0;
G2L.ncb.TextSize = 18;
G2L.ncb.TextXAlignment = Enum.TextXAlignment.Left;
G2L.ncb.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ncb.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ncb.BackgroundTransparency = 1;
G2L.ncb.AnchorPoint = Vector2.new(0, 0.5);
G2L.ncb.Size = UDim2.new(0.5, 0, 1, 0);
G2L.ncb.Text = "NA Chat";
G2L.ncb.Name = "Title";
G2L.ncb.Position = UDim2.new(0, 12, 0.5, 0);
G2L.ncb.ZIndex = 5;
G2L.ncc = Instance.new("UIGradient", G2L.nc1);
G2L.ncc.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 49)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 39))
});
G2L.ncd = Instance.new("UICorner", G2L.nc1);
G2L.ncd.CornerRadius = UDim.new(0, 10);
G2L.nce = Instance.new("UIStroke", G2L.nc1);
G2L.nce.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.nce.Thickness = 2;
G2L.nce.Color = Color3.fromRGB(154, 99, 255);
G2L.ncf = Instance.new("ScrollingFrame", G2L.nc0);
G2L.ncf.BackgroundColor3 = Color3.fromRGB(39, 39, 44);
G2L.ncf.Size = UDim2.new(1, -20, 0, 32);
G2L.ncf.Position = UDim2.new(0, 10, 0, 45);
G2L.ncf.Name = "Tabs";
G2L.ncf.BackgroundTransparency = 0.15;
G2L.ncf.ScrollingDirection = Enum.ScrollingDirection.X;
G2L.ncf.ScrollBarThickness = 2;
G2L.ncf.AutomaticCanvasSize = Enum.AutomaticSize.X;
G2L.ncf.CanvasSize = UDim2.new(0, 0, 1, 0);
G2L.nd0 = Instance.new("UICorner", G2L.ncf);
G2L.nd0.CornerRadius = UDim.new(0, 6);
G2L.nd1 = Instance.new("UIStroke", G2L.ncf);
G2L.nd1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.nd1.Thickness = 2;
G2L.nd1.Color = Color3.fromRGB(154, 99, 255);
G2L.nd2 = Instance.new("UIListLayout", G2L.ncf);
G2L.nd2.FillDirection = Enum.FillDirection.Horizontal;
G2L.nd2.HorizontalAlignment = Enum.HorizontalAlignment.Left;
G2L.nd2.SortOrder = Enum.SortOrder.LayoutOrder;
G2L.nd2.Padding = UDim.new(0, 8);
G2L.nd2.VerticalAlignment = Enum.VerticalAlignment.Top;
G2L.ndAdmin = Instance.new("TextButton", G2L.ncf);
G2L.ndAdmin.BorderSizePixel = 0;
G2L.ndAdmin.TextSize = 14;
G2L.ndAdmin.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndAdmin.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndAdmin.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndAdmin.BackgroundTransparency = 0.1;
G2L.ndAdmin.Size = UDim2.new(0, 80, 0, 30);
G2L.ndAdmin.Text = "Admin";
G2L.ndAdmin.Name = "AdminTab";
G2L.ndAdmin.LayoutOrder = 0;
G2L.ndAdminCorner = Instance.new("UICorner", G2L.ndAdmin);
G2L.ndAdminCorner.CornerRadius = UDim.new(0, 6);
G2L.nd3 = Instance.new("TextButton", G2L.ncf);
G2L.nd3.BorderSizePixel = 0;
G2L.nd3.TextSize = 14;
G2L.nd3.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nd3.BackgroundColor3 = Color3.fromRGB(100, 80, 180);
G2L.nd3.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nd3.BackgroundTransparency = 0.1;
G2L.nd3.Size = UDim2.new(0, 80, 0, 30);
G2L.nd3.Text = "Chat";
G2L.nd3.Name = "ChatTab";
G2L.nd3.LayoutOrder = 1;
G2L.nd4 = Instance.new("UICorner", G2L.nd3);
G2L.nd4.CornerRadius = UDim.new(0, 6);
G2L.nd5 = Instance.new("TextButton", G2L.ncf);
G2L.nd5.BorderSizePixel = 0;
G2L.nd5.TextSize = 14;
G2L.nd5.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nd5.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nd5.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nd5.BackgroundTransparency = 0.1;
G2L.nd5.Size = UDim2.new(0, 80, 0, 30);
G2L.nd5.Text = "Users";
G2L.nd5.Name = "UsersTab";
G2L.nd5.LayoutOrder = 2;
G2L.nd6 = Instance.new("UICorner", G2L.nd5);
G2L.nd6.CornerRadius = UDim.new(0, 6);
G2L.nd7 = Instance.new("TextButton", G2L.ncf);
G2L.nd7.BorderSizePixel = 0;
G2L.nd7.TextSize = 14;
G2L.nd7.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nd7.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nd7.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nd7.BackgroundTransparency = 0.1;
G2L.nd7.Size = UDim2.new(0, 90, 0, 30);
G2L.nd7.Text = "Visible";
G2L.nd7.Name = "Visibility";
G2L.nd7.LayoutOrder = 4;
G2L.nd8 = Instance.new("UICorner", G2L.nd7);
G2L.nd8.CornerRadius = UDim.new(0, 6);
G2L.nd7b = Instance.new("TextButton", G2L.ncf);
G2L.nd7b.BorderSizePixel = 0;
G2L.nd7b.TextSize = 14;
G2L.nd7b.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nd7b.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nd7b.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nd7b.BackgroundTransparency = 0.1;
G2L.nd7b.Size = UDim2.new(0, 110, 0, 30);
G2L.nd7b.Text = "Game Activity On";
G2L.nd7b.Name = "GameActivity";
G2L.nd7b.LayoutOrder = 5;
G2L.nd8b = Instance.new("UICorner", G2L.nd7b);
G2L.nd8b.CornerRadius = UDim.new(0, 6);
G2L.nd7c = Instance.new("TextButton", G2L.ncf);
G2L.nd7c.BorderSizePixel = 0;
G2L.nd7c.TextSize = 14;
G2L.nd7c.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.nd7c.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.nd7c.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.nd7c.BackgroundTransparency = 0.1;
G2L.nd7c.Size = UDim2.new(0, 120, 0, 30);
G2L.nd7c.Text = "DM Notifs On";
G2L.nd7c.Name = "DMNotifs";
G2L.nd7c.LayoutOrder = 3;
G2L.nd8c = Instance.new("UICorner", G2L.nd7c);
G2L.nd8c.CornerRadius = UDim.new(0, 6);
G2L.ndSettings = Instance.new("TextButton", G2L.ncf);
G2L.ndSettings.BorderSizePixel = 0;
G2L.ndSettings.TextSize = 14;
G2L.ndSettings.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndSettings.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndSettings.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndSettings.BackgroundTransparency = 0.1;
G2L.ndSettings.Size = UDim2.new(0, 88, 0, 30);
G2L.ndSettings.Text = "Settings";
G2L.ndSettings.Name = "Settings";
G2L.ndSettings.LayoutOrder = 6;
G2L.ndSettingsCorner = Instance.new("UICorner", G2L.ndSettings);
G2L.ndSettingsCorner.CornerRadius = UDim.new(0, 6);
G2L.nd9 = Instance.new("Frame", G2L.nc0);
G2L.nd9.BorderSizePixel = 0;
G2L.nd9.BackgroundColor3 = Color3.fromRGB(34, 34, 39);
G2L.nd9.AnchorPoint = Vector2.new(0.5, 0);
G2L.nd9.ClipsDescendants = true;
G2L.nd9.Size = UDim2.new(1, -16, 1, -170);
G2L.nd9.Position = UDim2.new(0.5, 0, 0, 82);
G2L.nd9.Name = "Container";
G2L.nd9.BackgroundTransparency = 0.2;
G2L.nda = Instance.new("UICorner", G2L.nd9);
G2L.nda.CornerRadius = UDim.new(0, 8);
G2L.ndb = Instance.new("UIGradient", G2L.nd9);
G2L.ndb.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 49)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 39))
});
G2L.ndc = Instance.new("UIStroke", G2L.nd9);
G2L.ndc.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndc.Thickness = 2;
G2L.ndc.Color = Color3.fromRGB(154, 99, 255);
G2L.ndd = Instance.new("ScrollingFrame", G2L.nd9);
G2L.ndd.BorderSizePixel = 0;
G2L.ndd.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.ndd.Name = "ChatScroll";
G2L.ndd.AnchorPoint = Vector2.new(0.5, 0);
G2L.ndd.Size = UDim2.new(1, -10, 1, -10);
G2L.ndd.ScrollBarImageColor3 = Color3.fromRGB(124, 124, 134);
G2L.ndd.Position = UDim2.new(0.5, 0, 0, 6);
G2L.ndd.ScrollBarThickness = 3;
G2L.ndd.BackgroundTransparency = 1;
G2L.ndd.CanvasSize = UDim2.new(0, 0, 0, 0);
G2L.nde = Instance.new("UIListLayout", G2L.ndd);
G2L.nde.Padding = UDim.new(0, 6);
G2L.nde.SortOrder = Enum.SortOrder.LayoutOrder;
G2L.nde.VerticalAlignment = Enum.VerticalAlignment.Bottom;
G2L.ndf = Instance.new("ScrollingFrame", G2L.nd9);
G2L.ndf.BorderSizePixel = 0;
G2L.ndf.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.ndf.Name = "UsersScroll";
G2L.ndf.AnchorPoint = Vector2.new(0.5, 0);
G2L.ndf.Size = UDim2.new(1, -10, 1, -40);
G2L.ndf.ScrollBarImageColor3 = Color3.fromRGB(124, 124, 134);
G2L.ndf.Position = UDim2.new(0.5, 0, 0, 36);
G2L.ndf.ScrollBarThickness = 3;
G2L.ndf.BackgroundTransparency = 1;
G2L.ndf.Visible = false;
G2L.ndf.CanvasSize = UDim2.new(0, 0, 0, 0);
G2L.ndg = Instance.new("UIListLayout", G2L.ndf);
G2L.ndg.Padding = UDim.new(0, 6);
G2L.ndg.SortOrder = Enum.SortOrder.Name;
G2L.ndu = Instance.new("TextBox", G2L.nd9);
G2L.ndu.BorderSizePixel = 0;
G2L.ndu.TextSize = 14;
G2L.ndu.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndu.BackgroundColor3 = Color3.fromRGB(48, 48, 58);
G2L.ndu.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndu.AnchorPoint = Vector2.new(0.5, 0);
G2L.ndu.PlaceholderText = "Search users...";
G2L.ndu.Size = UDim2.new(1, -10, 0, 26);
G2L.ndu.Text = "";
G2L.ndu.Name = "UsersSearch";
G2L.ndu.Position = UDim2.new(0.5, 0, 0, 6);
G2L.ndu.ClearTextOnFocus = false;
G2L.ndu.Visible = false;
G2L.ndv = Instance.new("UICorner", G2L.ndu);
G2L.ndv.CornerRadius = UDim.new(0, 6);
G2L.ndw = Instance.new("UIStroke", G2L.ndu);
G2L.ndw.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndw.Thickness = 1;
G2L.ndw.Color = Color3.fromRGB(71, 71, 81);
G2L.ndh = Instance.new("Frame", G2L.nc0);
G2L.ndh.BorderSizePixel = 0;
G2L.ndh.BackgroundColor3 = Color3.fromRGB(39, 39, 44);
G2L.ndh.AnchorPoint = Vector2.new(0.5, 1);
G2L.ndh.Size = UDim2.new(1, -16, 0, 78);
G2L.ndh.Position = UDim2.new(0.5, 0, 1, -8);
G2L.ndh.Name = "MessageBar";
G2L.ndh.BackgroundTransparency = 0.1;
G2L.ndi = Instance.new("UICorner", G2L.ndh);
G2L.ndi.CornerRadius = UDim.new(0, 8);
G2L.ndj = Instance.new("UIStroke", G2L.ndh);
G2L.ndj.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndj.Thickness = 2;
G2L.ndj.Color = Color3.fromRGB(154, 99, 255);
G2L.ndk = Instance.new("TextLabel", G2L.ndh);
G2L.ndk.TextWrapped = true;
G2L.ndk.BorderSizePixel = 0;
G2L.ndk.TextSize = 12;
G2L.ndk.TextXAlignment = Enum.TextXAlignment.Left;
G2L.ndk.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndk.TextColor3 = Color3.fromRGB(214, 214, 224);
G2L.ndk.BackgroundTransparency = 1;
G2L.ndk.AnchorPoint = Vector2.new(0, 0);
G2L.ndk.Size = UDim2.new(1, -196, 0, 14);
G2L.ndk.Text = "NA Chat: Connecting...";
G2L.ndk.Name = "ChatStatus";
G2L.ndk.Position = UDim2.new(0, 6, 0, 6);
G2L.ndl = Instance.new("TextBox", G2L.ndh);
G2L.ndl.BorderSizePixel = 0;
G2L.ndl.TextSize = 14;
G2L.ndl.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndl.BackgroundColor3 = Color3.fromRGB(48, 48, 58);
G2L.ndl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndl.AnchorPoint = Vector2.new(0, 1);
G2L.ndl.PlaceholderText = "Send a message (/w name)...";
G2L.ndl.Size = UDim2.new(1, -110, 0, 32);
G2L.ndl.Position = UDim2.new(0, 6, 1, -8);
G2L.ndl.Text = "";
G2L.ndl.TextScaled = true;
G2L.ndl.Name = "ChatInput";
G2L.ndl.BackgroundTransparency = 0.2;
G2L.ndl.ClearTextOnFocus = false;
G2L.ndm = Instance.new("UICorner", G2L.ndl);
G2L.ndm.CornerRadius = UDim.new(0, 6);
G2L.ndn = Instance.new("UIStroke", G2L.ndl);
G2L.ndn.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndn.Thickness = 2;
G2L.ndn.Color = Color3.fromRGB(154, 99, 255);
G2L.ndReconnect = Instance.new("TextButton", G2L.ndh);
G2L.ndReconnect.BorderSizePixel = 0;
G2L.ndReconnect.TextSize = 12;
G2L.ndReconnect.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndReconnect.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndReconnect.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L.ndReconnect.BackgroundTransparency = 0.1;
G2L.ndReconnect.AnchorPoint = Vector2.new(1, 0);
G2L.ndReconnect.Size = UDim2.new(0, 72, 0, 18);
G2L.ndReconnect.Position = UDim2.new(1, -6, 0, 6);
G2L.ndReconnect.Text = "Reconnect";
G2L.ndReconnect.Name = "ReconnectButton";
G2L.ndDisconnect = Instance.new("TextButton", G2L.ndh);
G2L.ndDisconnect.BorderSizePixel = 0;
G2L.ndDisconnect.TextSize = 11;
G2L.ndDisconnect.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndDisconnect.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndDisconnect.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L.ndDisconnect.BackgroundTransparency = 0.1;
G2L.ndDisconnect.AnchorPoint = Vector2.new(1, 0);
G2L.ndDisconnect.Size = UDim2.new(0, 104, 0, 18);
G2L.ndDisconnect.Position = UDim2.new(1, -82, 0, 6);
G2L.ndDisconnect.Text = "Disconnect • Off";
G2L.ndDisconnect.Name = "DisconnectButton";
G2L.ndDisconnectCorner = Instance.new("UICorner", G2L.ndDisconnect);
G2L.ndDisconnectCorner.CornerRadius = UDim.new(0, 6);
G2L.ndReconnectCorner = Instance.new("UICorner", G2L.ndReconnect);
G2L.ndReconnectCorner.CornerRadius = UDim.new(0, 6);
G2L.ndu = Instance.new("TextBox", G2L.nc1);
G2L.ndu.BorderSizePixel = 0;
G2L.ndu.TextSize = 14;
G2L.ndu.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndu.BackgroundColor3 = Color3.fromRGB(48, 48, 58);
G2L.ndu.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndu.AnchorPoint = Vector2.new(1, 0.5);
G2L.ndu.PlaceholderText = "Lang";
G2L.ndu.Size = UDim2.new(0, 70, 0, 24);
G2L.ndu.Text = "EN";
G2L.ndu.Name = "NAChatTranslateInput";
G2L.ndu.Position = UDim2.new(1, -260, 0.5, 0);
G2L.ndu.ZIndex = 5;
G2L.ndv = Instance.new("UICorner", G2L.ndu);
G2L.ndv.CornerRadius = UDim.new(0, 6);
G2L.ndw = Instance.new("UIStroke", G2L.ndu);
G2L.ndw.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndw.Thickness = 2;
G2L.ndw.Color = Color3.fromRGB(154, 99, 255);
G2L.ndx = Instance.new("TextButton", G2L.nc1);
G2L.ndx.BorderSizePixel = 0;
G2L.ndx.TextSize = 14;
G2L.ndx.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndx.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndx.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndx.AnchorPoint = Vector2.new(1, 0.5);
G2L.ndx.BackgroundTransparency = 0.2;
G2L.ndx.Size = UDim2.new(0, 88, 0, 24);
G2L.ndx.Text = "Translate";
G2L.ndx.Name = "NAChatTranslate";
G2L.ndx.Position = UDim2.new(1, -160, 0.5, 0);
G2L.ndx.ZIndex = 5;
G2L.ndy = Instance.new("UICorner", G2L.ndx);
G2L.ndy.CornerRadius = UDim.new(0, 6);
G2L.ndz = Instance.new("UIStroke", G2L.ndx);
G2L.ndz.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndz.Thickness = 2;
G2L.ndz.Color = Color3.fromRGB(154, 99, 255);
G2L.ndo = Instance.new("TextButton", G2L.ndh);
G2L.ndo.BorderSizePixel = 0;
G2L.ndo.TextSize = 14;
G2L.ndo.TextColor3 = Color3.fromRGB(234, 234, 244);
G2L.ndo.BackgroundColor3 = Color3.fromRGB(54, 54, 64);
G2L.ndo.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.ndo.AnchorPoint = Vector2.new(1, 1);
G2L.ndo.BackgroundTransparency = 0.1;
G2L.ndo.Size = UDim2.new(0, 90, 0, 32);
G2L.ndo.Text = "Send";
G2L.ndo.Name = "SendButton";
G2L.ndo.Position = UDim2.new(1, -6, 1, -8);
G2L.ndp = Instance.new("UICorner", G2L.ndo);
G2L.ndp.CornerRadius = UDim.new(0, 6);
G2L.ndq = Instance.new("UIStroke", G2L.ndo);
G2L.ndq.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ndq.Thickness = 2;
G2L.ndq.Color = Color3.fromRGB(154, 99, 255);

do
	local chat = G2L.nc0;
	local topbar = G2L.nc1;
	local container = G2L.nd9;
	local accent = Color3.fromRGB(155, 100, 255);
	local iconFont = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);

	chat.BackgroundColor3 = Color3.fromRGB(15, 16, 21);
	chat.BackgroundTransparency = 0.02;
	chat.Size = UDim2.new(0, 760, 0, 520);
	chat.ClipsDescendants = true;
	local chatConstraint = Instance.new("UISizeConstraint", chat);
	chatConstraint.Name = "WindowSizeConstraint";
	chatConstraint.MinSize = Vector2.new(520, 360);
	local chatGradient = chat:FindFirstChild("WindowGradient") or Instance.new("UIGradient", chat);
	chatGradient.Name = "WindowGradient";
	chatGradient.Rotation = 90;
	chatGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 19, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 16, 21))
	});
	G2L.ndt.Thickness = 1;
	G2L.ndt.Color = accent;
	G2L.ndt.Transparency = 0.38;
	G2L.ndr.CornerRadius = UDim.new(0, 10);

	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	topbar.BackgroundTransparency = 0.04;
	topbar.Size = UDim2.new(1, 0, 0, 44);
	local topGradient = topbar:FindFirstChild("TopbarGradient") or Instance.new("UIGradient", topbar);
	topGradient.Name = "TopbarGradient";
	topGradient.Rotation = 90;
	topGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 36)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	});
	local headerAccent = topbar:FindFirstChild("HeaderAccent") or Instance.new("Frame", topbar);
	headerAccent.Name = "HeaderAccent";
	headerAccent.BorderSizePixel = 0;
	headerAccent.BackgroundColor3 = accent;
	headerAccent.AnchorPoint = Vector2.new(0.5, 1);
	headerAccent.Size = UDim2.new(0, 34, 0, 2);
	headerAccent.Position = UDim2.new(0.5, 0, 1, -2);
	local headerAccentCorner = headerAccent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", headerAccent);
	headerAccentCorner.CornerRadius = UDim.new(0, 1);
	local divider = topbar:FindFirstChild("HeaderDivider") or Instance.new("Frame", topbar);
	divider.Name = "HeaderDivider";
	divider.BorderSizePixel = 0;
	divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
	divider.BackgroundTransparency = 0.9;
	divider.Position = UDim2.new(0, 14, 1, -1);
	divider.Size = UDim2.new(1, -28, 0, 1);
	topbar.ClipsDescendants = false;
	G2L.ncd.CornerRadius = UDim.new(0, 10);
	G2L.nce.Thickness = 1;
	G2L.nce.Color = accent;
	G2L.nce.Transparency = 0.38;

	local title = G2L.ncb;
	title.AnchorPoint = Vector2.new(0.5, 0.5);
	title.Position = UDim2.new(0.5, 0, 0.5, 0);
	title.Size = UDim2.new(0, 180, 1, 0);
	title.TextXAlignment = Enum.TextXAlignment.Center;
	title.TextSize = 18;
	title.TextScaled = false;
	title.TextColor3 = Color3.fromRGB(232, 234, 242);
	title.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);

	local function skinButton(button, background, textColor)
		if not button then return end;
		button.BackgroundColor3 = background;
		button.BackgroundTransparency = 0.18;
		button.TextColor3 = textColor or Color3.fromRGB(245, 246, 250);
		local corner = button:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", button);
		corner.CornerRadius = UDim.new(0, 5);
		local stroke = button:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", button);
		stroke.Name = "UIStroker";
		stroke.Thickness = 1;
		stroke.Color = accent;
		stroke.Transparency = 0.38;
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
	end

	skinButton(G2L.nc2, Color3.fromRGB(60, 32, 39), Color3.fromRGB(255, 205, 212));
	G2L.nc2.FontFace = iconFont;
	G2L.nc2.Text = "x";
	G2L.nc2.Size = UDim2.new(0, 28, 0, 28);
	G2L.nc2.Position = UDim2.new(1, -10, 0.5, 0);
	skinButton(G2L.nc5, Color3.fromRGB(31, 32, 42));
	G2L.nc5.FontFace = iconFont;
	G2L.nc5.Text = "minus";
	G2L.nc5.Size = UDim2.new(0, 28, 0, 28);
	G2L.nc5.Position = UDim2.new(1, -78, 0.5, 0);
	skinButton(G2L.nc8, Color3.fromRGB(31, 32, 42));
	G2L.nc8.Size = UDim2.new(0, 70, 0, 28);
	G2L.nc8.Position = UDim2.new(0, 160, 0.5, 0);

	local maximize = topbar:FindFirstChild("Maximize");
	if not maximize then
		maximize = Instance.new("TextButton", topbar);
		maximize.Name = "Maximize";
		maximize.BorderSizePixel = 0;
		maximize.TextSize = 16;
		maximize.FontFace = iconFont;
		maximize.Text = "square-corner-line";
		maximize.AnchorPoint = Vector2.new(1, 0.5);
		maximize.Size = UDim2.new(0, 28, 0, 28);
		maximize.Position = UDim2.new(1, -44, 0.5, 0);
		maximize.ZIndex = 5;
		skinButton(maximize, Color3.fromRGB(31, 32, 42));
	end
	maximize.AnchorPoint = Vector2.new(1, 0.5);
	maximize.Size = UDim2.new(0, 28, 0, 28);
	maximize.Position = UDim2.new(1, -44, 0.5, 0);

	local toolsBar = topbar:FindFirstChild("ToolsBar");
	if not toolsBar then
		toolsBar = Instance.new("Frame", topbar);
		toolsBar.Name = "ToolsBar";
	end
	toolsBar.BorderSizePixel = 0;
	toolsBar.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	toolsBar.BackgroundTransparency = 0.08;
	toolsBar.Position = UDim2.new(0, 10, 0, 48);
	toolsBar.Size = UDim2.new(1, -20, 0, 30);
	toolsBar.ZIndex = 8;
	local toolsCorner = toolsBar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", toolsBar);
	toolsCorner.CornerRadius = UDim.new(0, 5);
	local toolsStroke = toolsBar:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", toolsBar);
	toolsStroke.Name = "ToolsStroke";
	toolsStroke.Thickness = 1;
	toolsStroke.Color = accent;
	toolsStroke.Transparency = 0.55;
	toolsStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
	G2L.ndu.Parent = toolsBar;
	G2L.ndx.Parent = toolsBar;
	G2L.nc8.Parent = toolsBar;
	G2L.ndu.AnchorPoint = Vector2.new(0, 0.5);
	G2L.ndu.Size = UDim2.new(0, 54, 0, 24);
	G2L.ndu.Position = UDim2.new(0, 8, 0.5, 0);
	G2L.ndx.AnchorPoint = Vector2.new(0, 0.5);
	G2L.ndx.Size = UDim2.new(0, 78, 0, 24);
	G2L.ndx.Position = UDim2.new(0, 70, 0.5, 0);
	G2L.nc8.AnchorPoint = Vector2.new(0, 0.5);
	G2L.nc8.Size = UDim2.new(0, 70, 0, 24);
	G2L.nc8.Position = UDim2.new(0, 156, 0.5, 0);

	local toolsInputCorner = G2L.ndu:FindFirstChildOfClass("UICorner");
	if toolsInputCorner then toolsInputCorner.CornerRadius = UDim.new(0, 5); end
	local toolsInputStroke = G2L.ndu:FindFirstChildOfClass("UIStroke");
	if toolsInputStroke then toolsInputStroke.Thickness = 1; toolsInputStroke.Color = accent; toolsInputStroke.Transparency = 0.38; end

	G2L.ndu.ZIndex = 9;
	G2L.ndx.ZIndex = 9;
	G2L.nc8.ZIndex = 9;

	G2L.ncf.Position = UDim2.new(0, 10, 0, 84);
	G2L.ncf.Size = UDim2.new(1, -20, 0, 34);
	G2L.ncf.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	G2L.ncf.BackgroundTransparency = 0.06;
	G2L.nd1.Thickness = 1;
	G2L.nd1.Color = accent;
	G2L.nd1.Transparency = 0.38;
	local tabButtons = { G2L.ndAdmin, G2L.nd3, G2L.nd5, G2L.nd7, G2L.nd7b, G2L.nd7c };
	for _, button in ipairs(tabButtons) do
		button.AutoButtonColor = false;
		button.TextSize = 12;
		button.BackgroundTransparency = 0.06;
		skinButton(button, button == G2L.nd3 and Color3.fromRGB(52, 46, 74) or Color3.fromRGB(31, 32, 42), Color3.fromRGB(232, 234, 242));
	end
	G2L.ndAdmin.Size = UDim2.new(0, 86, 0, 30);
	G2L.nd3.Size = UDim2.new(0, 86, 0, 30);
	G2L.nd5.Size = UDim2.new(0, 86, 0, 30);
	G2L.nd7c.Size = UDim2.new(0, 132, 0, 30);
	G2L.nd7.Size = UDim2.new(0, 122, 0, 30);
	G2L.nd7b.Size = UDim2.new(0, 146, 0, 30);
	G2L.nd7c.Text = "DM Notifications  •  On";
	G2L.nd7.Text = "Visibility  •  Visible";
	G2L.nd7b.Text = "Activity  •  On";
	G2L.ndAdmin.Visible = false;

	container.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	container.BackgroundTransparency = 0.06;
	container.Position = UDim2.new(0.5, 0, 0, 124);
	container.Size = UDim2.new(1, -20, 1, -214);
	local containerGradient = container:FindFirstChild("ContainerGradient") or Instance.new("UIGradient", container);
	containerGradient.Name = "ContainerGradient";
	containerGradient.Rotation = 90;
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 25))
	});
	G2L.ndc.Thickness = 1;
	G2L.ndc.Color = accent;
	G2L.ndc.Transparency = 0.38;
	G2L.nda.CornerRadius = UDim.new(0, 4);

	G2L.ndh.BackgroundColor3 = Color3.fromRGB(21, 22, 29);
	G2L.ndh.BackgroundTransparency = 0.06;
	G2L.ndj.Thickness = 1;
	G2L.ndj.Color = accent;
	G2L.ndj.Transparency = 0.38;
	G2L.ndi.CornerRadius = UDim.new(0, 4);
	G2L.ndl.BackgroundColor3 = Color3.fromRGB(28, 29, 38);
	G2L.ndl.BackgroundTransparency = 0.12;
	G2L.ndn.Thickness = 1;
	G2L.ndn.Color = accent;
	G2L.ndn.Transparency = 0.38;
	skinButton(G2L.ndo, Color3.fromRGB(52, 46, 74));
	skinButton(G2L.ndReconnect, Color3.fromRGB(31, 32, 42));
	G2L.ndk.TextColor3 = Color3.fromRGB(206, 209, 220);
	G2L.ndl.TextScaled = false;
	G2L.ndl.TextSize = 15;
	G2L.ndl.PlaceholderColor3 = Color3.fromRGB(146, 148, 162);
	G2L.ndo.AutoButtonColor = false;
	G2L.ndReconnect.AutoButtonColor = false;

	G2L.ncb.ZIndex = 6;
	G2L.nc2.ZIndex = 9;
	G2L.nc5.ZIndex = 9;
	maximize.ZIndex = 9;
	G2L.ncf.ZIndex = 3;
	G2L.nd9.ZIndex = 3;
	G2L.ndh.ZIndex = 4;
	G2L.ndd.ZIndex = 5;
	G2L.ndf.ZIndex = 5;
	G2L.ndf.ClipsDescendants = true;
	G2L.ndu.ZIndex = 7;
	G2L.ndl.ZIndex = 6;
	G2L.ndo.ZIndex = 7;
	G2L.ndk.ZIndex = 7;

end
do
	const colors = {
		back = Color3.fromRGB(15, 16, 21);
		panel = Color3.fromRGB(31, 32, 42);
		text = Color3.fromRGB(245, 246, 250);
		muted = Color3.fromRGB(160, 167, 184);
		accent = Color3.fromRGB(115, 72, 195);
		danger = Color3.fromRGB(135, 46, 62);
		stroke = Color3.fromRGB(155, 100, 255);
	}
	const fonts = {
		body = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
		bold = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
		icon = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	}
	const function make(class, parent, name, props)
		const obj = Instance.new(class)
		obj.Name = name
		for key, value in props do obj[key] = value end
		obj.Parent = parent
		return obj
	end
	const function round(obj, stroke)
		make("UICorner", obj, "Corner", { CornerRadius = UDim.new(0, 6) })
		if stroke then
			make("UIStroke", obj, "UIStroker", {
				Color = colors.stroke;
				Transparency = 0.38;
				Thickness = 1;
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
			})
		end
	end
	const function gradient(obj, top, bottom)
		make("UIGradient", obj, "Gradient", {
			Rotation = 90;
			Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(1, bottom) });
		})
	end
	const function label(parent, name, text, pos, size, fontSize)
		return make("TextLabel", parent, name, {
			BackgroundTransparency = 1;
			Position = pos;
			Size = size;
			FontFace = fonts.body;
			Text = text;
			TextSize = fontSize or 12;
			TextColor3 = colors.muted;
			TextXAlignment = Enum.TextXAlignment.Left;
			TextTruncate = Enum.TextTruncate.AtEnd;
			ZIndex = parent.ZIndex + 1;
		})
	end
	const function button(parent, name, text, pos, size, color)
		const obj = make("TextButton", parent, name, {
			BorderSizePixel = 0;
			BackgroundColor3 = color or colors.panel;
			BackgroundTransparency = 0.12;
			Position = pos;
			Size = size;
			FontFace = fonts.bold;
			Text = text;
			TextSize = 12;
			TextColor3 = colors.text;
			TextTruncate = Enum.TextTruncate.AtEnd;
			ZIndex = parent.ZIndex + 1;
		})
		round(obj, true)
		return obj
	end
	const function box(parent, name, hint, text, pos, size)
		const obj = make("TextBox", parent, name, {
			BorderSizePixel = 0;
			BackgroundColor3 = colors.panel;
			BackgroundTransparency = 0.12;
			Position = pos;
			Size = size;
			ClearTextOnFocus = false;
			FontFace = fonts.body;
			Text = text;
			TextSize = 12;
			TextColor3 = colors.text;
			PlaceholderText = hint;
			PlaceholderColor3 = colors.muted;
			TextTruncate = Enum.TextTruncate.AtEnd;
			ZIndex = parent.ZIndex + 1;
		})
		round(obj, true)
		make("UIPadding", obj, "Padding", { PaddingLeft = UDim.new(0, 8); PaddingRight = UDim.new(0, 8); })
		return obj
	end
	const win = make("Frame", G2L["1"], "Purchases", {
		BorderSizePixel = 0;
		BackgroundColor3 = colors.back;
		BackgroundTransparency = 0.1;
		AnchorPoint = Vector2.new(0.5, 0.5);
		Position = UDim2.fromScale(0.5, 0.5);
		Size = UDim2.fromOffset(820, 640);
		ClipsDescendants = true;
		Visible = false;
		ZIndex = 3;
	})
	round(win, true)
	gradient(win, Color3.fromRGB(18, 19, 25), colors.back)
	const top = make("Frame", win, "Topbar", {
		BorderSizePixel = 0;
		BackgroundColor3 = Color3.fromRGB(21, 22, 29);
		BackgroundTransparency = 0.12;
		Size = UDim2.new(1, 0, 0, 44);
		Active = true;
		ZIndex = 4;
	})
	round(top, true)
	gradient(top, Color3.fromRGB(27, 28, 36), Color3.fromRGB(18, 19, 25))
	const accent = make("Frame", top, "HeaderAccent", {
		BorderSizePixel = 0;
		BackgroundColor3 = colors.stroke;
		AnchorPoint = Vector2.new(0.5, 1);
		Position = UDim2.new(0.5, 0, 1, -2);
		Size = UDim2.fromOffset(34, 2);
		ZIndex = 5;
	})
	round(accent, false)
	accent:SetAttribute("NAAccentSurface", true)
	make("Frame", top, "HeaderDivider", {
		BorderSizePixel = 0;
		BackgroundColor3 = Color3.fromRGB(255, 255, 255);
		BackgroundTransparency = 0.9;
		Position = UDim2.new(0, 14, 1, -1);
		Size = UDim2.new(1, -28, 0, 1);
		ZIndex = 5;
	})
	const title = label(top, "Title", "Purchases", UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), 18)
	title.FontFace = fonts.bold
	title.TextColor3 = colors.text
	title.TextXAlignment = Enum.TextXAlignment.Center
	for _, data in { { "Minimize", "minus", -78 }, { "Maximize", "square-corner-line", -44 }, { "Exit", "x", -10 } } do
		const btn = button(top, data[1], data[2], UDim2.new(1, data[3], 0.5, 0), UDim2.fromOffset(28, 28))
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.FontFace = fonts.icon
		btn.TextSize = 16
		btn.BackgroundTransparency = data[1] == "Exit" and 0.08 or 0.18
		if data[1] == "Exit" then
			btn.BackgroundColor3 = Color3.fromRGB(60, 32, 39)
			btn.TextColor3 = Color3.fromRGB(255, 205, 212)
		end
	end
	const body = make("Frame", win, "Container", {
		BorderSizePixel = 0;
		BackgroundColor3 = Color3.fromRGB(21, 22, 29);
		BackgroundTransparency = 0.18;
		AnchorPoint = Vector2.new(0.5, 1);
		Position = UDim2.new(0.5, 0, 1, -10);
		Size = UDim2.new(1, -20, 1, -66);
		ClipsDescendants = true;
		ZIndex = 4;
	})
	round(body, false)
	gradient(body, Color3.fromRGB(25, 26, 34), Color3.fromRGB(18, 19, 25))
	const tabs = make("Frame", body, "Tabs", {
		BackgroundTransparency = 1;
		Size = UDim2.new(1, 0, 0, 34);
		ZIndex = 5;
	})
	button(tabs, "Products", "Products", UDim2.fromOffset(0, 0), UDim2.new(0.5, -4, 1, 0), colors.accent)
	button(tabs, "GamePasses", "Game Passes", UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 1, 0))
	const pages = make("Frame", body, "Pages", {
		BackgroundTransparency = 1;
		Position = UDim2.fromOffset(0, 42);
		Size = UDim2.new(1, 0, 1, -42);
		ClipsDescendants = true;
		ZIndex = 5;
	})
	for index, name in { "Products", "GamePasses" } do
		const page = make("ScrollingFrame", pages, name, {
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.fromScale(1, 1);
			CanvasSize = UDim2.new();
			AutomaticCanvasSize = Enum.AutomaticSize.Y;
			ScrollingDirection = Enum.ScrollingDirection.Y;
			ScrollBarThickness = 4;
			ScrollBarImageColor3 = colors.muted;
			ClipsDescendants = true;
			Visible = index == 1;
			ZIndex = 5;
		})
		const content = make("Frame", page, "Content", {
			BackgroundTransparency = 1;
			Size = UDim2.new(1, -6, 1, 0);
			ZIndex = 5;
		})
		make("UISizeConstraint", content, "MinSize", { MinSize = Vector2.new(0, 200); })
		const controls = make("Frame", content, "Controls", {
			BackgroundTransparency = 1;
			Size = UDim2.new(1, 0, 0, 106);
			ZIndex = 6;
		})
		box(controls, "Search", "Search name or ID", "", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 28))
		for i, data in { { "Refresh", "Refresh" }, { "RunAll", "Run all", colors.accent }, { "StopAll", "Stop all", colors.danger }, { "Method", "Auto method" } } do
			button(controls, data[1], data[2], UDim2.new((i - 1) / 4, (i - 1) * 2, 0, 34), UDim2.new(1 / 4, -6, 0, 28), data[3])
		end
		box(controls, "ID", "Manual item ID", "", UDim2.fromOffset(0, 68), UDim2.new(0.5, -4, 0, 28))
		button(controls, "Add", "Add ID", UDim2.new(0.5, 4, 0, 68), UDim2.new(0.22, -8, 0, 28))
		box(controls, "Delay", "Delay (s)", "0.25", UDim2.new(0.72, 4, 0, 68), UDim2.new(0.28, -4, 0, 28))
		label(controls, "DelayLabel", "Delay (sec)", UDim2.new(0.72, 4, 0, 97), UDim2.new(0.28, -4, 0, 10), 10)
		const listBody = make("Frame", content, "Body", {
			BackgroundTransparency = 1;
			Position = UDim2.fromOffset(0, 112);
			Size = UDim2.new(1, 0, 1, -142);
			ClipsDescendants = true;
			ZIndex = 6;
		})
		const list = make("ScrollingFrame", listBody, "List", {
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.fromScale(1, 1);
			CanvasSize = UDim2.new();
			AutomaticCanvasSize = Enum.AutomaticSize.Y;
			ScrollingDirection = Enum.ScrollingDirection.Y;
			ScrollBarThickness = 4;
			ScrollBarImageColor3 = colors.muted;
			ZIndex = 7;
		})
		make("UIListLayout", list, "Layout", { SortOrder = Enum.SortOrder.LayoutOrder; Padding = UDim.new(0, 8); })
		const empty = label(listBody, "Empty", "No items yet. Add an ID or open a purchase prompt in the game.", UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), 14)
		empty.TextWrapped = true
		empty.TextTruncate = Enum.TextTruncate.None
		label(content, "Count", "0 / 0 items  |  0 auto", UDim2.new(0, 0, 1, -28), UDim2.new(1, 0, 0, 14), 11)
		label(content, "Status", "Fake purchase signals; no Robux are spent.", UDim2.new(0, 0, 1, -14), UDim2.new(1, 0, 0, 14), 11)
		const templates = make("Folder", content, "Templates", {})
		const row = make("Frame", templates, "Row", {
			BorderSizePixel = 0;
			BackgroundColor3 = colors.panel;
			BackgroundTransparency = 0.12;
			Size = UDim2.new(1, -8, 0, 134);
			Visible = false;
			ZIndex = 7;
		})
		round(row, true)
		const icon = make("ImageLabel", row, "Icon", {
			BackgroundTransparency = 1;
			Position = UDim2.fromOffset(12, 10);
			Size = UDim2.fromOffset(48, 48);
			Image = "";
			ScaleType = Enum.ScaleType.Fit;
			ZIndex = 8;
		})
		round(icon, false)
		const rowName = label(row, "ItemName", "Item", UDim2.fromOffset(70, 10), UDim2.new(1, -82, 0, 24), 15)
		rowName.FontFace = fonts.bold
		rowName.TextColor3 = colors.text
		label(row, "Meta", "ID  |  Price  |  Catalog", UDim2.fromOffset(70, 36), UDim2.new(1, -82, 0, 20), 11)
		label(row, "Result", "Ready", UDim2.fromOffset(12, 64), UDim2.new(1, -24, 0, 20), 11)
		for i, data in { { "Run", "Fake once", colors.accent }, { "Auto", "Auto" }, { "Copy", "Copy ID" } } do
			button(row, data[1], data[2], UDim2.new((i - 1) / 3, 12 - (i - 1) * 4, 0, 92), UDim2.new(1 / 3, -16, 0, 30), data[3])
		end
	end
end
do
	const colors = { back = Color3.fromRGB(15, 16, 21), panel = Color3.fromRGB(31, 32, 42), text = Color3.fromRGB(245, 246, 250), muted = Color3.fromRGB(161, 169, 188), accent = Color3.fromRGB(155, 100, 255) }
	const function make(class, parent, name, props)
		const obj = Instance.new(class)
		obj.Name = name
		for key, value in props do obj[key] = value end
		obj.Parent = parent
		return obj
	end
	const function round(obj)
		make("UICorner", obj, "Corner", { CornerRadius = UDim.new(0, 6) })
	end
	const function text(parent, name, value, height, class)
		const obj = make(class or "TextLabel", parent, name, {
			Size = UDim2.new(1, -12, 0, height or 32), BackgroundTransparency = class and 0 or 1,
			BackgroundColor3 = colors.panel, BorderSizePixel = 0, Text = value, TextSize = 13,
			FontFace = Font.new("rbxasset://fonts/families/Roboto.json"), TextColor3 = colors.text,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
		})
		if class then
			round(obj)
			obj.BackgroundTransparency = 0.12
			make("UIStroke", obj, "UIStroker", { Color = colors.accent, Transparency = 0.38, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			make("UIPadding", obj, "Padding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		end
		if class == "TextBox" then
			obj.ClearTextOnFocus = false
			obj.PlaceholderText = value
			obj.PlaceholderColor3 = colors.muted
			obj.Text = ""
		elseif class == "TextButton" then
			obj.AutoButtonColor = true
		end
		return obj
	end
	const function window(name, title)
		const win = G2L["1"]:FindFirstChild("Notepad"):Clone()
		win.Name = name
		win.Size = UDim2.fromOffset(820, 610)
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Visible = false
		win.ZIndex = 3
		for _, obj in win:GetChildren() do
			if obj.Name ~= "Topbar" and obj.Name ~= "Container" and not obj:IsA("UICorner") and not obj:IsA("UIStroke") and not obj:IsA("UIGradient") then obj:Destroy() end
		end
		const top = win.Topbar
		top.Active = true
		top.ZIndex = 4
		top.Title.Text = title
		top.Title.Position = UDim2.new(0.5, 0, 0.5, 0)
		top.Title.Size = UDim2.new(1, -120, 1, 0)
		top.Title.TextWrapped = false
		for _, obj in top:GetDescendants() do if obj:IsA("GuiObject") then obj.ZIndex = 5 end end
		const body = win.Container
		body.ZIndex = 4
		for _, obj in body:GetChildren() do
			if not obj:IsA("UICorner") and not obj:IsA("UIStroke") and not obj:IsA("UIGradient") then obj:Destroy() end
		end
		for _, obj in win:GetDescendants() do if obj:IsA("UICorner") then obj.CornerRadius = UDim.new(0, 6) end end
		win.Parent = G2L["1"]
		const bar = make("Frame", body, "Toolbar", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 72), ZIndex = 5 })
		const search = text(bar, "Search", "Search", 30, "TextBox")
		search.Size = UDim2.new(1, -92, 0, 30)
		const refresh = text(bar, "Refresh", "Refresh", 30, "TextButton")
		refresh.Size = UDim2.fromOffset(84, 30)
		refresh.Position = UDim2.new(1, -84, 0, 0)
		for i, data in { { "Filter", "All" }, { "Mode", "All games" }, { "Prev", "<" }, { "Next", ">" } } do
			const btn = text(bar, data[1], data[2], 30, "TextButton")
			btn.Size = UDim2.new(i <= 2 and 0.38 or 0.12, -5, 0, 30)
			btn.Position = UDim2.new(i <= 2 and (i - 1) * 0.38 or 0.76 + (i - 3) * 0.12, 0, 0, 38)
			btn.TextXAlignment = Enum.TextXAlignment.Center
		end
		const cols = make("Frame", body, "Columns", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 1, -102), ZIndex = 5 })
		const list = make("ScrollingFrame", cols, "List", {
			Size = UDim2.new(0.45, -5, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ClipsDescendants = true, ZIndex = 6,
		})
		make("UIListLayout", list, "Layout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
		const detail = make("ScrollingFrame", cols, "Detail", {
			Position = UDim2.fromScale(0.45, 0), Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ClipsDescendants = true, ZIndex = 6,
		})
		make("UIPadding", detail, "Padding", { PaddingLeft = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) })
		make("UIListLayout", detail, "Layout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder })
		const status = text(body, "Status", "Ready", 18)
		status.Position = UDim2.new(0, 0, 1, -18)
		status.TextColor3 = colors.muted
		const templates = make("Folder", win, "Templates", {})
		const row = text(templates, "Row", "", 58, "TextButton")
		row.Visible = false
		const titleObj = text(row, "Title", "Item", 26)
		titleObj.Position = UDim2.fromOffset(4, 3)
		titleObj.Size = UDim2.new(1, -8, 0, 26)
		const meta = text(row, "Meta", "", 22)
		meta.Position = UDim2.fromOffset(4, 29)
		meta.Size = UDim2.new(1, -8, 0, 22)
		meta.TextSize = 11
		meta.TextColor3 = colors.muted
		const empty = text(cols, "Empty", "No items yet", 60)
		empty.Size = UDim2.new(0.45, -12, 1, 0)
		empty.TextWrapped = true
		empty.TextTruncate = Enum.TextTruncate.None
		empty.TextXAlignment = Enum.TextXAlignment.Center
		return win, detail
	end
	const function fields(detail, defs)
		for i, data in defs do
			if data[3] == "TextBox" then
				const cap = text(detail, data[1].."Label", data[2], 16)
				cap.LayoutOrder = i * 10 - 2
				cap.TextSize = 11
				cap.TextColor3 = colors.muted
			end
			const obj = text(detail, data[1], data[2], data[4] or 32, data[3])
			obj.LayoutOrder = i * 10
			if data[3] == "TextBox" and data[5] then obj.Text = data[5] end
			if data[4] and data[4] > 40 then
				obj.TextWrapped = true
				obj.TextTruncate = Enum.TextTruncate.None
				obj.TextYAlignment = Enum.TextYAlignment.Top
				if data[3] == "TextBox" then obj.MultiLine = true end
			end
		end
	end
	const rec, rd = window("ActionRecorder", "Action Recorder")
	fields(rd, {
		{ "Hint", "Record actions, edit the steps, then replay them.", nil, 44 },
		{ "Name", "Recording name", "TextBox" }, { "Capture", "Capture: actions", "TextButton" },
		{ "Record", "Record", "TextButton" }, { "Stop", "Stop", "TextButton" },
		{ "Play", "Play", "TextButton" }, { "Pause", "Pause / resume", "TextButton" },
		{ "Repeats", "Repeat count", "TextBox", nil, "1" }, { "Rate", "Playback speed", "TextBox", nil, "1" },
		{ "New", "New recording", "TextButton" }, { "Save", "Save recording", "TextButton" },
		{ "Load", "Load selected recording", "TextButton" }, { "Kind", "Step: command", "TextButton" },
		{ "Value", "Command, key, or Workspace/Folder/Object", "TextBox", 64 },
		{ "Delay", "Delay before step (seconds)", "TextBox", nil, "0" },
		{ "Extra", "Hold / wait timeout (seconds)", "TextBox", nil, "5" },
		{ "Add", "Add step", "TextButton" }, { "Update", "Update selected step", "TextButton" },
		{ "Up", "Move step up", "TextButton" }, { "Down", "Move step down", "TextButton" },
		{ "Delete", "Delete selected step / recording", "TextButton" },
		{ "Export", "Export recording", "TextButton" }, { "Plugin", "Export as NA plugin", "TextButton" },
		{ "Import", "Import recording", "TextButton" },
	})
	rec.Container.Toolbar.Filter.Text = "Steps"
	rec.Container.Toolbar.Mode.Text = "This game"
	const actions = make("Frame", rd, "Actions", { Size = UDim2.new(1, -12, 0, 72), BackgroundTransparency = 1, LayoutOrder = 35, ZIndex = 7 })
	make("UIGridLayout", actions, "Grid", { CellSize = UDim2.new(0.5, -3, 0, 32), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	for _, name in { "Record", "Stop", "Play", "Pause" } do rd:FindFirstChild(name).Parent = actions end
	const inter, id = window("InteractionBrowser", "Interaction Browser")
	fields(id, {
		{ "Title", "Select an interaction", nil, 40 }, { "Info", "Prompts, click detectors, touch parts, and game buttons.", nil, 72 },
		{ "Path", "Object path", "TextBox", 72 }, { "Radius", "Nearby radius (studs)", "TextBox", nil, "100" },
		{ "Signal", "Button event: Activated", "TextButton" }, { "Once", "Activate once", "TextButton" },
		{ "Repeat", "Repeat selected", "TextButton" }, { "Interval", "Repeat interval (seconds)", "TextBox", nil, "1" },
		{ "Stop", "Stop all repeats", "TextButton" }, { "Highlight", "Highlight selected", "TextButton" },
		{ "Copy", "Copy object path", "TextButton" }, { "Record", "Add to recording", "TextButton" },
	})
	inter.Container.Toolbar.Mode.Text = "Nearby"
	const prof, pd = window("GameProfiles", "Game Profiles")
	fields(pd, {
		{ "Hint", "Save a setup and choose which parts to apply.", nil, 44 },
		{ "Name", "Profile name", "TextBox" }, { "Scope", "Assign: this game", "TextButton" },
		{ "Controls", "Settings: on", "TextButton" }, { "Keys", "Keybinds: on", "TextButton" },
		{ "Buttons", "Mobile buttons: on", "TextButton" }, { "Plugins", "Plugins: off", "TextButton" },
		{ "Startup", "Run startup commands: off", "TextButton" },
		{ "Commands", "Startup commands (one per line)", "TextBox", 110 },
		{ "Save", "Save current setup", "TextButton" }, { "New", "New profile", "TextButton" },
		{ "Preview", "Preview changes", "TextButton" }, { "Apply", "Apply selected profile", "TextButton" },
		{ "Auto", "Use automatically: off", "TextButton" }, { "Duplicate", "Duplicate selected", "TextButton" },
		{ "Delete", "Delete selected profile", "TextButton" }, { "Export", "Export profile", "TextButton" },
		{ "Import", "Import profile", "TextButton" },
	})
	prof.Container.Toolbar.Mode.Text = "This game"
	const assets, ad = window("AssetBrowser", "Asset Browser")
	fields(ad, {
		{ "Title", "Select an asset", nil, 36 }, { "Info", "Browse sounds, animations, images, and meshes loaded on your client.", nil, 64 },
		{ "ID", "Asset ID", "TextBox", 44 }, { "Paths", "Instance paths", "TextBox", 100 },
		{ "Preview", "Preview selected", "TextButton" }, { "Stop", "Stop preview", "TextButton" },
		{ "Rotate", "Rotate 3D preview", "TextButton" }, { "Favorite", "Add to favorites", "TextButton" },
		{ "Copy", "Copy asset ID", "TextButton" }, { "CopyPath", "Copy instance path", "TextButton" },
		{ "Export", "Export visible results", "TextButton" },
	})
	const image = make("ImageLabel", ad, "Image", { Size = UDim2.new(1, -12, 0, 200), BackgroundColor3 = colors.panel, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit, Visible = false, LayoutOrder = 45, ZIndex = 7 })
	round(image)
	const view = make("ViewportFrame", ad, "Viewport", { Size = UDim2.new(1, -12, 0, 220), BackgroundColor3 = colors.panel, BorderSizePixel = 0, Visible = false, LayoutOrder = 46, Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.new(1, 1, 1), ZIndex = 7 })
	round(view)
	assets.Container.Toolbar.Mode.Text = "All loaded"
	for _, win in { rec, inter, prof, assets } do
		const overlay = make("Frame", win.Container, "Transfer", { BackgroundColor3 = colors.back, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 })
		round(overlay)
		const title = text(overlay, "Title", "Import / export", 32)
		title.ZIndex = 21
		const scroller = make("ScrollingFrame", overlay, "Content", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, -18, 1, -92), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ClipsDescendants = true, ZIndex = 21 })
		const body = text(scroller, "Text", "Paste exported JSON here", 200, "TextBox")
		body.Size = UDim2.new(1, 0, 0, 200)
		body.AutomaticSize = Enum.AutomaticSize.None
		body.MultiLine = true
		body.TextWrapped = true
		body.TextTruncate = Enum.TextTruncate.None
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.ZIndex = 21
		for i, data in { { "Confirm", "Import" }, { "Close", "Close" } } do
			const btn = text(overlay, data[1], data[2], 36, "TextButton")
			btn.Size = UDim2.new(0.5, -5, 0, 36)
			btn.Position = UDim2.new((i - 1) * 0.5, (i - 1) * 5, 1, -40)
			btn.ZIndex = 21
		end
	end
	const stop = text(G2L["1"], "ToolsStop", "Stop actions", 36, "TextButton")
	stop.Size = UDim2.fromOffset(144, 36)
	stop.Position = UDim2.new(0.5, -72, 0, 60)
	stop.Visible = false
	stop.TextXAlignment = Enum.TextXAlignment.Center
	stop.ZIndex = 100
end

return G2L["1"];
