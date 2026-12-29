--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE-MIT.html
]]
local G2L = {};
local uiAssets = ...;
if type(uiAssets) ~= "table" then uiAssets = {}; end;
local fontMed = typeof(uiAssets.fontMed) == "Font" and uiAssets.fontMed or Font.new("rbxasset://fonts/families/Roboto.json");
local fontBold = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Bold);
local shade, dot, sheet = uiAssets.shade, uiAssets.dot, uiAssets.sheet;
local white = "rbxasset://textures/ui/InGameMenu/WhiteSquare.png";
local point = dot or "rbxasset://textures/StudioSharedUI/dot.png";
local pointSize = dot and UDim2.fromOffset(60, 60) or UDim2.fromOffset(6, 6);
G2L["1"] = Instance.new("ScreenGui");
G2L["1"].Name = "AdminUI";
G2L["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
G2L["2"] = Instance.new("Frame", G2L["1"]);
G2L["2"].BorderSizePixel = 0;
G2L["2"].BackgroundColor3 = Color3.fromRGB(18, 19, 23);
G2L["2"].Size = UDim2.new(0, 560, 0, 365);
G2L["2"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["2"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["2"].Name = "ChatLogs";
G2L["2"].Visible = false;
G2L["2"].BackgroundTransparency = 0.02;
G2L["2"].ClipsDescendants = true;
G2L["chat_bg"] = Instance.new("ImageLabel", G2L["2"]);
G2L["chat_bg"].Name = "NAWindowBackground";
G2L["chat_bg"].BackgroundTransparency = 1;
G2L["chat_bg"].BorderSizePixel = 0;
G2L["chat_bg"].Position = UDim2.fromScale(0, 0);
G2L["chat_bg"].Size = UDim2.fromScale(1, 1);
G2L["chat_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["chat_bg"].ImageTransparency = 0;
G2L["chat_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["chat_bg"].ZIndex = 0;
G2L["chat_bg"].Visible = false;
G2L["chat_bg"].Active = false;
G2L["chat_bg"].Selectable = false;
G2L["chat_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["chat_bg_edge"] = Instance.new("UICorner", G2L["chat_bg"]);
G2L["chat_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["chat_bg_dim"] = Instance.new("Frame", G2L["chat_bg"]);
G2L["chat_bg_dim"].Name = "NAWindowShade";
G2L["chat_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["chat_bg_dim"].BackgroundTransparency = 1;
G2L["chat_bg_dim"].BorderSizePixel = 0;
G2L["chat_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["chat_bg_dim"].ZIndex = 0;
G2L["chat_bg_dim"].Active = false;
G2L["chat_bg_dim"].Selectable = false;
G2L["chat_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["chat_bg_dim_edge"] = Instance.new("UICorner", G2L["chat_bg_dim"]);
G2L["chat_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["chat_size_constraint"] = Instance.new("UISizeConstraint", G2L["2"]);
G2L["chat_size_constraint"].MinSize = Vector2.new(300, 260);
G2L["3"] = Instance.new("Frame", G2L["2"]);
G2L["3"].BorderSizePixel = 0;
G2L["3"].BackgroundColor3 = Color3.fromRGB(20, 21, 25);
G2L["3"].AnchorPoint = Vector2.new(0.5, 1);
G2L["3"].ClipsDescendants = true;
G2L["3"].Size = UDim2.new(1, -16, 1, -48);
G2L["3"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["3"].Name = "Container";
G2L["3"].BackgroundTransparency = 1;
G2L["4"] = Instance.new("ScrollingFrame", G2L["3"]);
G2L["4"].BorderSizePixel = 0;
G2L["4"].Name = "Logs";
G2L["4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["4"].Size = UDim2.new(1, 0, 1, -36);
G2L["4"].ScrollBarImageColor3 = Color3.fromRGB(106, 109, 124);
G2L["4"].Position = UDim2.fromOffset(0, 36);
G2L["4"].ScrollBarThickness = 0;
G2L["4"].ScrollBarImageTransparency = 1;
G2L["4"].BackgroundTransparency = 0;
G2L["5"] = Instance.new("UIListLayout", G2L["4"]);
G2L["5"].Padding = UDim.new(0,1);
G2L["5"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["6"] = Instance.new("TextLabel", G2L["4"]);
G2L["6"].TextWrapped = true;
G2L["6"].TextSize = 13;
G2L["6"].TextScaled = false;
G2L["6"].TextSize = 13;
G2L["6"].BackgroundColor3 = Color3.fromRGB(29, 31, 37);
G2L["6"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["6"].TextColor3 = Color3.fromRGB(232, 233, 242);
G2L["6"].BackgroundTransparency = 0.12;
G2L["6"].RichText = true;
G2L["6"].Size = UDim2.new(1, -8, 0, 28);
G2L["6"].Text = "[Roblox]: Hello, World!";
G2L["7"] = Instance.new("UICorner", G2L["6"]);
G2L["7"].CornerRadius = UDim.new(0,0);
G2L["8"] = Instance.new("Frame", G2L["2"]);
G2L["8"].BorderSizePixel = 0;
G2L["8"].BackgroundColor3 = Color3.fromRGB(25, 26, 31);
G2L["8"].Size = UDim2.new(1, 0, 0, 36);
G2L["8"].Name = "Topbar";
G2L["chat_header_accent"] = Instance.new("Frame", G2L["8"]);
G2L["chat_header_accent"].Name = "HeaderAccent";
G2L["chat_header_accent"].BorderSizePixel = 0;
G2L["chat_header_accent"].BackgroundColor3 = Color3.fromRGB(138, 114, 196);
G2L["chat_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["chat_header_accent"].Size = UDim2.new(0, 2, 0, 14);
G2L["chat_header_accent"].Position = UDim2.new(0, 6, 0, 18);
G2L["chat_header_accent_corner"] = Instance.new("UICorner", G2L["chat_header_accent"]);
G2L["chat_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["chat_header_divider"] = Instance.new("Frame", G2L["8"]);
G2L["chat_header_divider"].Name = "HeaderDivider";
G2L["chat_header_divider"].BorderSizePixel = 0;
G2L["chat_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["chat_header_divider"].BackgroundTransparency = 0.4;
G2L["chat_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["chat_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["8"].BackgroundTransparency = 0;
G2L["9"] = Instance.new("TextLabel", G2L["8"]);
G2L["9"].BorderSizePixel = 0;
G2L["9"].TextSize = 15;
G2L["9"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["9"].FontFace = fontMed;
G2L["9"].TextColor3 = Color3.fromRGB(246, 246, 252);
G2L["9"].BackgroundTransparency = 1;
G2L["9"].AnchorPoint = Vector2.new(0,0.5);
G2L["9"].Size = UDim2.new(1,-150,1,0);
G2L["9"].Text = "Chat Logs";
G2L["9"].Name = "Title";
G2L["9"].Position = UDim2.new(0,43,0.5,0);
G2L.a = Instance.new("UIGradient", G2L["8"]);
G2L.a.Rotation = 90;
G2L.a.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(21, 22, 27))
});
G2L.b = Instance.new("UICorner", G2L["8"]);
G2L.b.CornerRadius = UDim.new(0,0);
G2L["chat_tools"] = Instance.new("Frame", G2L["3"]);
G2L["chat_tools"].Name = "ToolsBar";
G2L["chat_tools"].BackgroundTransparency = 1;
G2L["chat_tools"].Size = UDim2.new(1, 0, 0, 32);
G2L.c = Instance.new("TextButton", G2L["chat_tools"]);
G2L.c.BorderSizePixel = 0;
G2L.c.TextSize = 14;
G2L.c.TextColor3 = Color3.fromRGB(236, 236, 244);
G2L.c.BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L.c.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.c.AnchorPoint = Vector2.new(0, 0.5);
G2L.c.BackgroundTransparency = 0.06;
G2L.c.Size = UDim2.new(0, 68, 0, 28);
G2L.c.Text = "Translate";
G2L.c.Name = "Translate";
G2L.c.Position = UDim2.new(0, 52, 0.5, 0);
G2L.d = Instance.new("UICorner", G2L.c);
G2L.d.CornerRadius = UDim.new(0,6);
G2L.e = Instance.new("UIStroke", G2L.c);
G2L.e.Thickness = 1;
G2L.e.Color = Color3.fromRGB(100,111,131);
G2L.e.Transparency = 0.65;
G2L.e.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f = Instance.new("TextBox", G2L["chat_tools"]);
G2L.f.Name = "TranslateInput";
G2L.f.BorderSizePixel = 0;
G2L.f.TextSize = 14;
G2L.f.TextColor3 = Color3.fromRGB(236, 236, 244);
G2L.f.BackgroundColor3 = Color3.fromRGB(32, 33, 42);
G2L.f.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.f.AnchorPoint = Vector2.new(0, 0.5);
G2L.f.PlaceholderColor3 = Color3.fromRGB(152, 154, 172);
G2L.f.PlaceholderText = "Lang";
G2L.f.Size = UDim2.new(0, 38, 0, 28);
G2L.f.Position = UDim2.new(0, 8, 0.5, 0);
G2L.f.Text = "EN";
G2L["10"] = Instance.new("UICorner", G2L.f);
G2L["10"].CornerRadius = UDim.new(0,6);
G2L["11"] = Instance.new("UIStroke", G2L.f);
G2L["11"].Thickness = 1;
G2L["11"].Color = Color3.fromRGB(100,111,131);
G2L["11"].Transparency = 0.65;
G2L["11"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["12"] = Instance.new("TextButton", G2L["chat_tools"]);
G2L["12"].BorderSizePixel = 0;
G2L["12"].TextSize = 14;
G2L["12"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["12"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["12"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["12"].AnchorPoint = Vector2.new(1, 0.5);
G2L["12"].BackgroundTransparency = 0.06;
G2L["12"].Size = UDim2.new(0, 50, 0, 28);
G2L["12"].Text = "Clear";
G2L["12"].Name = "Clear";
G2L["12"].Position = UDim2.new(1, -8, 0.5, 0);
G2L["13"] = Instance.new("UICorner", G2L["12"]);
G2L["13"].CornerRadius = UDim.new(0,6);
G2L["14"] = Instance.new("UIStroke", G2L["12"]);
G2L["14"].Thickness = 1;
G2L["14"].Color = Color3.fromRGB(100,111,131);
G2L["14"].Transparency = 0.65;
G2L["14"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["15"] = Instance.new("TextButton", G2L["8"]);
G2L["15"].BorderSizePixel = 0;
G2L["15"].TextSize = 14;
G2L["15"].TextColor3 = Color3.fromRGB(255, 212, 218);
G2L["15"].BackgroundColor3 = Color3.fromRGB(54, 30, 38);
G2L["15"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["15"].AnchorPoint = Vector2.new(1, 0.5);
G2L["15"].BackgroundTransparency = 1;
G2L["15"].Size = UDim2.new(0,29,0,29);
G2L["15"].Text = "x";
G2L["15"].Name = "Exit";
G2L["15"].Position = UDim2.new(1,-4,0.5,0);
G2L["16"] = Instance.new("UICorner", G2L["15"]);
G2L["16"].CornerRadius = UDim.new(0,6);
G2L["17"] = Instance.new("UIStroke", G2L["15"]);
G2L["17"].Thickness = 1;
G2L["17"].Color = Color3.fromRGB(100,111,131);
G2L["17"].Transparency = 0.65;
G2L["17"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["18"] = Instance.new("TextButton", G2L["8"]);
G2L["18"].BorderSizePixel = 0;
G2L["18"].TextSize = 14;
G2L["18"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["18"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["18"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["18"].AnchorPoint = Vector2.new(1, 0.5);
G2L["18"].BackgroundTransparency = 1;
G2L["18"].Size = UDim2.new(0,29,0,29);
G2L["18"].Text = "minus";
G2L["18"].Name = "Minimize";
G2L["18"].Position = UDim2.new(1,-68,0.5,0);
G2L["19"] = Instance.new("UICorner", G2L["18"]);
G2L["19"].CornerRadius = UDim.new(0,6);
G2L["1a"] = Instance.new("UIStroke", G2L["18"]);
G2L["1a"].Thickness = 1;
G2L["1a"].Color = Color3.fromRGB(100,111,131);
G2L["1a"].Transparency = 0.65;
G2L["1a"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["chat_maximize"] = Instance.new("TextButton", G2L["8"]);
G2L["chat_maximize"].BorderSizePixel = 0;
G2L["chat_maximize"].TextSize = 14;
G2L["chat_maximize"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["chat_maximize"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["chat_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["chat_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["chat_maximize"].BackgroundTransparency = 1;
G2L["chat_maximize"].Size = UDim2.new(0,29,0,29);
G2L["chat_maximize"].Text = "square-corner-line";
G2L["chat_maximize"].Name = "Maximize";
G2L["chat_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["chat_maximize_corner"] = Instance.new("UICorner", G2L["chat_maximize"]);
G2L["chat_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["chat_maximize_stroke"] = Instance.new("UIStroke", G2L["chat_maximize"]);
G2L["chat_maximize_stroke"].Thickness = 1;
G2L["chat_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["chat_maximize_stroke"].Transparency = 0.65;
G2L["chat_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["chat_maximize_stroke"].Name = "UIStroker";
G2L["1b"] = Instance.new("UIStroke", G2L["8"]);
G2L["1b"].Thickness = 1;
G2L["1b"].Color = Color3.fromRGB(100,111,131);
G2L["1b"].Transparency = 0.65;
G2L["1b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["1c"] = Instance.new("UICorner", G2L["2"]);
G2L["1c"].CornerRadius = UDim.new(0,6);
G2L["1d"] = Instance.new("UIGradient", G2L["2"]);
G2L["1d"].Rotation = 90;
G2L["1d"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 20, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 23))
});
G2L["1e"] = Instance.new("UIStroke", G2L["2"]);
G2L["1e"].Thickness = 1;
G2L["1e"].Color = Color3.fromRGB(100,111,131);
G2L["1e"].Transparency = 0.65;
G2L["1e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["1f"] = Instance.new("Frame", G2L["1"]);
G2L["1f"].BorderSizePixel = 0;
G2L["1f"].BackgroundColor3 = Color3.fromRGB(18, 19, 23);
G2L["1f"].Size = UDim2.new(0,573,0,404);
G2L["1f"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["1f"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["1f"].Name = "Commands";
G2L["1f"].Visible = false;
G2L["1f"].BackgroundTransparency = 0.02;
G2L["1f"].ClipsDescendants = true;
G2L["cmd_bg"] = Instance.new("ImageLabel", G2L["1f"]);
G2L["cmd_bg"].Name = "NAWindowBackground";
G2L["cmd_bg"].BackgroundTransparency = 1;
G2L["cmd_bg"].BorderSizePixel = 0;
G2L["cmd_bg"].Position = UDim2.fromScale(0, 0);
G2L["cmd_bg"].Size = UDim2.fromScale(1, 1);
G2L["cmd_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["cmd_bg"].ImageTransparency = 0;
G2L["cmd_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["cmd_bg"].ZIndex = 0;
G2L["cmd_bg"].Visible = false;
G2L["cmd_bg"].Active = false;
G2L["cmd_bg"].Selectable = false;
G2L["cmd_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["cmd_bg_edge"] = Instance.new("UICorner", G2L["cmd_bg"]);
G2L["cmd_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["cmd_bg_dim"] = Instance.new("Frame", G2L["cmd_bg"]);
G2L["cmd_bg_dim"].Name = "NAWindowShade";
G2L["cmd_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["cmd_bg_dim"].BackgroundTransparency = 1;
G2L["cmd_bg_dim"].BorderSizePixel = 0;
G2L["cmd_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["cmd_bg_dim"].ZIndex = 0;
G2L["cmd_bg_dim"].Active = false;
G2L["cmd_bg_dim"].Selectable = false;
G2L["cmd_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["cmd_bg_dim_edge"] = Instance.new("UICorner", G2L["cmd_bg_dim"]);
G2L["cmd_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["20"] = Instance.new("Frame", G2L["1f"]);
G2L["20"].BorderSizePixel = 0;
G2L["20"].BackgroundColor3 = Color3.fromRGB(25, 26, 31);
G2L["20"].AnchorPoint = Vector2.new(0.5, 1);
G2L["20"].ClipsDescendants = true;
G2L["20"].Size = UDim2.new(1, -12, 1, -48);
G2L["20"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["20"].Name = "Container";
G2L["20"].BackgroundTransparency = 0;
G2L["21"] = Instance.new("ScrollingFrame", G2L["20"]);
G2L["21"].BorderSizePixel = 0;
G2L["21"].Name = "List";
G2L["21"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["21"].Size = UDim2.new(1,-174,1,-44);
G2L["21"].ScrollBarImageColor3 = Color3.fromRGB(130, 132, 150);
G2L["21"].Position = UDim2.new(0,167,0,39);
G2L["21"].ScrollBarThickness = 0;
G2L["21"].ScrollBarImageTransparency = 1;
G2L["21"].BackgroundTransparency = 0;
G2L["22"] = Instance.new("UIListLayout", G2L["21"]);
G2L["22"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["22"].Padding = UDim.new(0,1);
G2L["23"] = Instance.new("TextLabel", G2L["21"]);
G2L["23"].TextWrapped = true;
G2L["23"].TextSize = 13;
G2L["23"].TextScaled = false;
G2L["23"].BackgroundColor3 = Color3.fromRGB(29, 31, 37);
G2L["23"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["23"].TextColor3 = Color3.fromRGB(232, 233, 242);
G2L["23"].BackgroundTransparency = 0.12;
G2L["23"].Size = UDim2.new(1, -8, 0, 28);
G2L["23"].Text = "example <player> <text>";
G2L["24"] = Instance.new("UICorner", G2L["23"]);
G2L["24"].CornerRadius = UDim.new(0,0);
G2L["25"] = Instance.new("TextBox", G2L["20"]);
G2L["25"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_filter_padding"] = Instance.new("UIPadding", G2L["25"]);
G2L["commands_filter_padding"].PaddingLeft = UDim.new(0, 10);
G2L["commands_filter_padding"].PaddingRight = UDim.new(0,10);
G2L["25"].Name = "Filter";
G2L["25"].PlaceholderColor3 = Color3.fromRGB(152, 154, 172);
G2L["25"].BorderSizePixel = 0;
G2L["25"].TextSize = 13;
G2L["25"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["25"].BackgroundColor3 = Color3.fromRGB(29, 31, 37);
G2L["25"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["25"].AnchorPoint = Vector2.new(0,0);
G2L["25"].PlaceholderText = "Find a command";
G2L["25"].Size = UDim2.new(1,-174,0,29);
G2L["25"].Position = UDim2.new(0,167,0,5);
G2L["25"].Text = "";
G2L["25"].BackgroundTransparency = 0.04;
G2L["26"] = Instance.new("UICorner", G2L["25"]);
G2L["26"].CornerRadius = UDim.new(0,6);
G2L["27"] = Instance.new("UIStroke", G2L["25"]);
G2L["27"].Thickness = 1;
G2L["27"].Color = Color3.fromRGB(100,111,131);
G2L["27"].Transparency = 0.65;
G2L["27"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_category_filter"] = Instance.new("TextButton", G2L["20"]);
G2L["commands_category_filter"].Name = "CategoryFilter";
G2L["commands_category_filter"].BorderSizePixel = 0;
G2L["commands_category_filter"].BackgroundColor3 = G2L["25"].BackgroundColor3;
G2L["commands_category_filter"].BackgroundTransparency = 0;
G2L["commands_category_filter"].Position = UDim2.new(0,5,0,5);
G2L["commands_category_filter"].Size = UDim2.new(0,154,0,29);
G2L["commands_category_filter"].Text = "All categories";
G2L["commands_category_filter"].TextColor3 = G2L["25"].TextColor3;
G2L["commands_category_filter"].FontFace = G2L["25"].FontFace;
G2L["commands_category_filter"].TextSize = 12;
G2L["commands_category_filter"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_filter"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_filter"].AutoButtonColor = false;
G2L["commands_category_filter"].ZIndex = 21;
G2L["commands_category_corner"] = Instance.new("UICorner", G2L["commands_category_filter"]);
G2L["commands_category_corner"].CornerRadius = UDim.new(0,6);
G2L["commands_category_pad"] = Instance.new("UIPadding", G2L["commands_category_filter"]);
G2L["commands_category_pad"].PaddingLeft = UDim.new(0,9);
G2L["commands_category_pad"].PaddingRight = UDim.new(0,9);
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
G2L["commands_category_menu"].Position = UDim2.new(0,5,0,39);
G2L["commands_category_menu"].Size = UDim2.new(0,154,1,-44);
G2L["commands_category_menu"].ScrollBarThickness = 4;
G2L["commands_category_menu"].ScrollBarImageColor3 = G2L["25"].PlaceholderColor3;
G2L["commands_category_menu"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["commands_category_menu"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["commands_category_menu"].CanvasSize = UDim2.new();
G2L["commands_category_menu"].ClipsDescendants = true;
G2L["commands_category_menu"].Active = true;
G2L["commands_category_menu"].Visible = true;
G2L["commands_category_menu"].ZIndex = 23;
G2L["commands_category_menu_corner"] = Instance.new("UICorner", G2L["commands_category_menu"]);
G2L["commands_category_menu_corner"].CornerRadius = UDim.new(0,2);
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
G2L["commands_category_all"].TextSize = 12;
G2L["commands_category_all"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_all"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_all"].ZIndex = 24;
G2L["commands_category_all_pad"] = Instance.new("UIPadding", G2L["commands_category_all"]);
G2L["commands_category_all_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_movement"].TextSize = 12;
G2L["commands_category_movement"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_movement"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_movement"].ZIndex = 24;
G2L["commands_category_movement_pad"] = Instance.new("UIPadding", G2L["commands_category_movement"]);
G2L["commands_category_movement_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_teleport"].TextSize = 12;
G2L["commands_category_teleport"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_teleport"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_teleport"].ZIndex = 24;
G2L["commands_category_teleport_pad"] = Instance.new("UIPadding", G2L["commands_category_teleport"]);
G2L["commands_category_teleport_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_character"].TextSize = 12;
G2L["commands_category_character"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_character"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_character"].ZIndex = 24;
G2L["commands_category_character_pad"] = Instance.new("UIPadding", G2L["commands_category_character"]);
G2L["commands_category_character_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_combat"].TextSize = 12;
G2L["commands_category_combat"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_combat"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_combat"].ZIndex = 24;
G2L["commands_category_combat_pad"] = Instance.new("UIPadding", G2L["commands_category_combat"]);
G2L["commands_category_combat_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_visuals"].TextSize = 12;
G2L["commands_category_visuals"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_visuals"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_visuals"].ZIndex = 24;
G2L["commands_category_visuals_pad"] = Instance.new("UIPadding", G2L["commands_category_visuals"]);
G2L["commands_category_visuals_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_camera"].TextSize = 12;
G2L["commands_category_camera"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_camera"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_camera"].ZIndex = 24;
G2L["commands_category_camera_pad"] = Instance.new("UIPadding", G2L["commands_category_camera"]);
G2L["commands_category_camera_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_world"].TextSize = 12;
G2L["commands_category_world"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_world"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_world"].ZIndex = 24;
G2L["commands_category_world_pad"] = Instance.new("UIPadding", G2L["commands_category_world"]);
G2L["commands_category_world_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_tools"].TextSize = 12;
G2L["commands_category_tools"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_tools"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_tools"].ZIndex = 24;
G2L["commands_category_tools_pad"] = Instance.new("UIPadding", G2L["commands_category_tools"]);
G2L["commands_category_tools_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_audio"].TextSize = 12;
G2L["commands_category_audio"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_audio"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_audio"].ZIndex = 24;
G2L["commands_category_audio_pad"] = Instance.new("UIPadding", G2L["commands_category_audio"]);
G2L["commands_category_audio_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_chat"].TextSize = 12;
G2L["commands_category_chat"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_chat"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_chat"].ZIndex = 24;
G2L["commands_category_chat_pad"] = Instance.new("UIPadding", G2L["commands_category_chat"]);
G2L["commands_category_chat_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_players"].TextSize = 12;
G2L["commands_category_players"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_players"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_players"].ZIndex = 24;
G2L["commands_category_players_pad"] = Instance.new("UIPadding", G2L["commands_category_players"]);
G2L["commands_category_players_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_scripting"].TextSize = 12;
G2L["commands_category_scripting"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_scripting"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_scripting"].ZIndex = 24;
G2L["commands_category_scripting_pad"] = Instance.new("UIPadding", G2L["commands_category_scripting"]);
G2L["commands_category_scripting_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_utility"].TextSize = 12;
G2L["commands_category_utility"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_utility"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_utility"].ZIndex = 24;
G2L["commands_category_utility_pad"] = Instance.new("UIPadding", G2L["commands_category_utility"]);
G2L["commands_category_utility_pad"].PaddingLeft = UDim.new(0,9);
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
G2L["commands_category_plugins"].TextSize = 12;
G2L["commands_category_plugins"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["commands_category_plugins"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["commands_category_plugins"].ZIndex = 24;
G2L["commands_category_plugins_pad"] = Instance.new("UIPadding", G2L["commands_category_plugins"]);
G2L["commands_category_plugins_pad"].PaddingLeft = UDim.new(0,9);
G2L["commands_empty"] = Instance.new("TextLabel", G2L["20"]);
G2L["commands_empty"].Name = "NoCommands";
G2L["commands_empty"].BackgroundTransparency = 1;
G2L["commands_empty"].Position = UDim2.new(0,167,0,39);
G2L["commands_empty"].Size = UDim2.new(1,-174,1,-44);
G2L["commands_empty"].Text = "No matching commands";
G2L["commands_empty"].TextColor3 = G2L["25"].PlaceholderColor3;
G2L["commands_empty"].FontFace = G2L["25"].FontFace;
G2L["commands_empty"].TextSize = 14;
G2L["commands_empty"].TextWrapped = true;
G2L["commands_empty"].Visible = false;
G2L["commands_empty"].ZIndex = 2;
G2L["28"] = Instance.new("UICorner", G2L["20"]);
G2L["28"].CornerRadius = UDim.new(0,6);
G2L["29"] = Instance.new("UIGradient", G2L["20"]);
G2L["29"].Rotation = 90;
G2L["29"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(21, 22, 27))
});
G2L["2a"] = Instance.new("Frame", G2L["1f"]);
G2L["2a"].BackgroundColor3 = Color3.fromRGB(25, 26, 31);
G2L["2a"].Size = UDim2.new(1, 0, 0, 36);
G2L["2a"].Name = "Topbar";
G2L["commands_header_accent"] = Instance.new("Frame", G2L["2a"]);
G2L["commands_header_accent"].Name = "HeaderAccent";
G2L["commands_header_accent"].BorderSizePixel = 0;
G2L["commands_header_accent"].BackgroundColor3 = Color3.fromRGB(138, 114, 196);
G2L["commands_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["commands_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["commands_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["commands_header_accent_corner"] = Instance.new("UICorner", G2L["commands_header_accent"]);
G2L["commands_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["commands_header_divider"] = Instance.new("Frame", G2L["2a"]);
G2L["commands_header_divider"].Name = "HeaderDivider";
G2L["commands_header_divider"].BorderSizePixel = 0;
G2L["commands_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["commands_header_divider"].BackgroundTransparency = 0.4;
G2L["commands_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["commands_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["2a"].BackgroundTransparency = 0;
G2L["commands_topbar_gradient"] = Instance.new("UIGradient", G2L["2a"]);
G2L["commands_topbar_gradient"].Name = "TopbarGradient";
G2L["commands_topbar_gradient"].Rotation = 90;
G2L["commands_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(21, 22, 27))
});
G2L["2b"] = Instance.new("TextButton", G2L["2a"]);
G2L["2b"].BorderSizePixel = 0;
G2L["2b"].TextSize = 14;
G2L["2b"].TextColor3 = Color3.fromRGB(255, 212, 218);
G2L["2b"].BackgroundColor3 = Color3.fromRGB(54, 30, 38);
G2L["2b"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["2b"].AnchorPoint = Vector2.new(1, 0.5);
G2L["2b"].BackgroundTransparency = 1;
G2L["2b"].Size = UDim2.new(0,29,0,29);
G2L["2b"].Text = "x";
G2L["2b"].Name = "Exit";
G2L["2b"].Position = UDim2.new(1,-4,0.5,0);
G2L["2c"] = Instance.new("UICorner", G2L["2b"]);
G2L["2c"].CornerRadius = UDim.new(0,6);
G2L["2d"] = Instance.new("UIStroke", G2L["2b"]);
G2L["2d"].Thickness = 1;
G2L["2d"].Color = Color3.fromRGB(100,111,131);
G2L["2d"].Transparency = 0.65;
G2L["2d"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["2e"] = Instance.new("TextButton", G2L["2a"]);
G2L["2e"].BorderSizePixel = 0;
G2L["2e"].TextSize = 14;
G2L["2e"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["2e"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["2e"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["2e"].AnchorPoint = Vector2.new(1, 0.5);
G2L["2e"].BackgroundTransparency = 1;
G2L["2e"].Size = UDim2.new(0,29,0,29);
G2L["2e"].Text = "minus";
G2L["2e"].Name = "Minimize";
G2L["2e"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["2f"] = Instance.new("UICorner", G2L["2e"]);
G2L["2f"].CornerRadius = UDim.new(0,6);
G2L["30"] = Instance.new("UIStroke", G2L["2e"]);
G2L["30"].Thickness = 1;
G2L["30"].Color = Color3.fromRGB(100,111,131);
G2L["30"].Transparency = 0.65;
G2L["30"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_maximize"] = Instance.new("TextButton", G2L["2a"]);
G2L["commands_maximize"].BorderSizePixel = 0;
G2L["commands_maximize"].TextSize = 14;
G2L["commands_maximize"].TextColor3 = Color3.fromRGB(236, 236, 244);
G2L["commands_maximize"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["commands_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["commands_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["commands_maximize"].BackgroundTransparency = 1;
G2L["commands_maximize"].Size = UDim2.new(0,29,0,29);
G2L["commands_maximize"].Text = "square-corner-line";
G2L["commands_maximize"].Name = "Maximize";
G2L["commands_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["commands_maximize_corner"] = Instance.new("UICorner", G2L["commands_maximize"]);
G2L["commands_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["commands_maximize_stroke"] = Instance.new("UIStroke", G2L["commands_maximize"]);
G2L["commands_maximize_stroke"].Thickness = 1;
G2L["commands_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["commands_maximize_stroke"].Transparency = 0.65;
G2L["commands_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["commands_maximize_stroke"].Name = "UIStroker";
G2L["31"] = Instance.new("TextLabel", G2L["2a"]);
G2L["31"].BorderSizePixel = 0;
G2L["31"].TextSize = 15;
G2L["31"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["31"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["31"].FontFace = fontMed;
G2L["31"].TextColor3 = Color3.fromRGB(240, 240, 248);
G2L["31"].BackgroundTransparency = 1;
G2L["31"].AnchorPoint = Vector2.new(0, 0.5);
G2L["31"].Size = UDim2.new(1,-150,1,0);
G2L["31"].Text = "Commands";
G2L["31"].Name = "Title";
G2L["31"].Position = UDim2.new(0,43,0.5,0);
G2L["32"] = Instance.new("UICorner", G2L["2a"]);
G2L["32"].CornerRadius = UDim.new(0,0);
G2L["33"] = Instance.new("UIStroke", G2L["2a"]);
G2L["33"].Thickness = 1;
G2L["33"].Color = Color3.fromRGB(100,111,131);
G2L["33"].Transparency = 0.65;
G2L["33"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["34"] = Instance.new("UICorner", G2L["1f"]);
G2L["34"].CornerRadius = UDim.new(0,6);
G2L["35"] = Instance.new("UIGradient", G2L["1f"]);
G2L["35"].Rotation = 90;
G2L["35"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 20, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 23))
});
G2L["36"] = Instance.new("UIStroke", G2L["1f"]);
G2L["36"].Thickness = 1;
G2L["36"].Color = Color3.fromRGB(100,111,131);
G2L["36"].Transparency = 0.65;
G2L["36"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["37"] = Instance.new("Frame", G2L["1"]);
G2L["37"].BorderSizePixel = 0;
G2L["37"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["37"].Size = UDim2.new(0, 530, 0, 345);
G2L["37"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["37"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["37"].Name = "soRealConsole";
G2L["37"].Visible = false;
G2L["37"].BackgroundTransparency = 0.02;
G2L["37"].ClipsDescendants = true;
G2L["con_bg"] = Instance.new("ImageLabel", G2L["37"]);
G2L["con_bg"].Name = "NAWindowBackground";
G2L["con_bg"].BackgroundTransparency = 1;
G2L["con_bg"].BorderSizePixel = 0;
G2L["con_bg"].Position = UDim2.fromScale(0, 0);
G2L["con_bg"].Size = UDim2.fromScale(1, 1);
G2L["con_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["con_bg"].ImageTransparency = 0;
G2L["con_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["con_bg"].ZIndex = 0;
G2L["con_bg"].Visible = false;
G2L["con_bg"].Active = false;
G2L["con_bg"].Selectable = false;
G2L["con_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["con_bg_edge"] = Instance.new("UICorner", G2L["con_bg"]);
G2L["con_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["con_bg_dim"] = Instance.new("Frame", G2L["con_bg"]);
G2L["con_bg_dim"].Name = "NAWindowShade";
G2L["con_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["con_bg_dim"].BackgroundTransparency = 1;
G2L["con_bg_dim"].BorderSizePixel = 0;
G2L["con_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["con_bg_dim"].ZIndex = 0;
G2L["con_bg_dim"].Active = false;
G2L["con_bg_dim"].Selectable = false;
G2L["con_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["con_bg_dim_edge"] = Instance.new("UICorner", G2L["con_bg_dim"]);
G2L["con_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["38"] = Instance.new("Frame", G2L["37"]);
G2L["38"].BorderSizePixel = 0;
G2L["38"].BackgroundColor3 = Color3.fromRGB(23, 24, 30);
G2L["38"].AnchorPoint = Vector2.new(0.5, 1);
G2L["38"].ClipsDescendants = true;
G2L["38"].Size = UDim2.new(1, -12, 1, -43);
G2L["38"].Position = UDim2.new(0.5, 0, 1, -5);
G2L["38"].Name = "Container";
G2L["38"].BackgroundTransparency = 0;
G2L["39"] = Instance.new("ScrollingFrame", G2L["38"]);
G2L["39"].BorderSizePixel = 0;
G2L["39"].Name = "Logs";
G2L["39"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["39"].AnchorPoint = Vector2.new(0.5, 0);
G2L["39"].Size = UDim2.new(1, -16, 1, -76);
G2L["39"].ScrollBarImageColor3 = Color3.fromRGB(110, 113, 130);
G2L["39"].Position = UDim2.new(0.5, 0, 0, 62);
G2L["39"].ScrollBarThickness = 0;
G2L["39"].ScrollBarImageTransparency = 1;
G2L["39"].BackgroundTransparency = 0;
G2L["3a"] = Instance.new("UIListLayout", G2L["39"]);
G2L["3a"].Padding = UDim.new(0,1);
G2L["3a"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["3b"] = Instance.new("TextLabel", G2L["39"]);
G2L["3b"].TextWrapped = true;
G2L["3b"].TextSize = 13;
G2L["3b"].TextScaled = false;
G2L["3b"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["3b"].TextYAlignment = Enum.TextYAlignment.Top;
G2L["3b"].ClipsDescendants = true;
G2L["3b"].BackgroundColor3 = Color3.fromRGB(29, 30, 37);
G2L["3b"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["3b"].TextColor3 = Color3.fromRGB(226, 228, 236);
G2L["3b"].BackgroundTransparency = 0.12;
G2L["3b"].Size = UDim2.new(1, 0, 0, 22);
G2L["3b"].Text = "[12:00:00] [Output]: sample console message";
G2L["3c"] = Instance.new("UICorner", G2L["3b"]);
G2L["3c"].CornerRadius = UDim.new(0,0);
G2L["3d"] = Instance.new("UICorner", G2L["38"]);
G2L["3d"].CornerRadius = UDim.new(0,6);
G2L["3e"] = Instance.new("UIGradient", G2L["38"]);
G2L["3e"].Rotation = 90;
G2L["3e"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 31)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 20, 26))
});
G2L["3f"] = Instance.new("TextBox", G2L["38"]);
G2L["3f"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["console_filter_padding"] = Instance.new("UIPadding", G2L["3f"]);
G2L["console_filter_padding"].PaddingLeft = UDim.new(0,10);
G2L["console_filter_padding"].PaddingRight = UDim.new(0,10);
G2L["3f"].Name = "Filter";
G2L["3f"].PlaceholderColor3 = Color3.fromRGB(126, 129, 143);
G2L["3f"].BorderSizePixel = 0;
G2L["3f"].TextSize = 12;
G2L["3f"].TextColor3 = Color3.fromRGB(230, 232, 240);
G2L["3f"].BackgroundColor3 = Color3.fromRGB(27, 28, 35);
G2L["3f"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["3f"].AnchorPoint = Vector2.new(0.5, 0);
G2L["3f"].PlaceholderText = "Search logs...";
G2L["3f"].Size = UDim2.new(1, -12, 0, 24);
G2L["3f"].Position = UDim2.new(0.5, 0, 0, 4);
G2L["3f"].Text = "";
G2L["3f"].BackgroundTransparency = 0.04;
G2L["40"] = Instance.new("UICorner", G2L["3f"]);
G2L["40"].CornerRadius = UDim.new(0,6);
G2L["41"] = Instance.new("UIStroke", G2L["3f"]);
G2L["41"].Thickness = 1;
G2L["41"].Color = Color3.fromRGB(100,111,131);
G2L["41"].Transparency = 0.55;
G2L["41"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["42"] = Instance.new("Frame", G2L["37"]);
G2L["42"].BackgroundColor3 = Color3.fromRGB(26, 27, 33);
G2L["42"].Size = UDim2.new(1, 0, 0, 34);
G2L["42"].Name = "Topbar";
G2L["console_header_accent"] = Instance.new("Frame", G2L["42"]);
G2L["console_header_accent"].Name = "HeaderAccent";
G2L["console_header_accent"].BorderSizePixel = 0;
G2L["console_header_accent"].BackgroundColor3 = Color3.fromRGB(120, 124, 150);
G2L["console_header_accent"].AnchorPoint = Vector2.new(0.5, 1);
G2L["console_header_accent"].Size = UDim2.new(0, 26, 0, 2);
G2L["console_header_accent"].Position = UDim2.new(0.5, 0, 1, -2);
G2L["console_header_accent_corner"] = Instance.new("UICorner", G2L["console_header_accent"]);
G2L["console_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["console_header_divider"] = Instance.new("Frame", G2L["42"]);
G2L["console_header_divider"].Name = "HeaderDivider";
G2L["console_header_divider"].BorderSizePixel = 0;
G2L["console_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["console_header_divider"].BackgroundTransparency = 0.4;
G2L["console_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["console_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["42"].BackgroundTransparency = 0;
G2L["console_topbar_gradient"] = Instance.new("UIGradient", G2L["42"]);
G2L["console_topbar_gradient"].Name = "TopbarGradient";
G2L["console_topbar_gradient"].Rotation = 90;
G2L["console_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 28, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(21, 22, 28))
});
G2L["43"] = Instance.new("TextButton", G2L["42"]);
G2L["43"].BorderSizePixel = 0;
G2L["43"].TextSize = 13;
G2L["43"].TextColor3 = Color3.fromRGB(255, 204, 210);
G2L["43"].BackgroundColor3 = Color3.fromRGB(48, 29, 37);
G2L["43"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["43"].AnchorPoint = Vector2.new(1, 0.5);
G2L["43"].BackgroundTransparency = 1;
G2L["43"].Size = UDim2.new(0,29,0,29);
G2L["43"].Text = "x";
G2L["43"].Name = "Exit";
G2L["43"].Position = UDim2.new(1,-4,0.5,0);
G2L["44"] = Instance.new("UICorner", G2L["43"]);
G2L["44"].CornerRadius = UDim.new(0,6);
G2L["45"] = Instance.new("UIStroke", G2L["43"]);
G2L["45"].Thickness = 1;
G2L["45"].Color = Color3.fromRGB(100,111,131);
G2L["45"].Transparency = 0.65;
G2L["45"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["46"] = Instance.new("TextButton", G2L["42"]);
G2L["46"].BorderSizePixel = 0;
G2L["46"].TextSize = 13;
G2L["46"].TextColor3 = Color3.fromRGB(210, 213, 224);
G2L["46"].BackgroundColor3 = Color3.fromRGB(32, 33, 41);
G2L["46"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["46"].AnchorPoint = Vector2.new(1, 0.5);
G2L["46"].BackgroundTransparency = 1;
G2L["46"].Size = UDim2.new(0,29,0,29);
G2L["46"].Text = "minus";
G2L["46"].Name = "Minimize";
G2L["46"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["47"] = Instance.new("UICorner", G2L["46"]);
G2L["47"].CornerRadius = UDim.new(0,6);
G2L["48"] = Instance.new("UIStroke", G2L["46"]);
G2L["48"].Thickness = 1;
G2L["48"].Color = Color3.fromRGB(100,111,131);
G2L["48"].Transparency = 0.65;
G2L["48"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["console_maximize"] = Instance.new("TextButton", G2L["42"]);
G2L["console_maximize"].BorderSizePixel = 0;
G2L["console_maximize"].TextSize = 13;
G2L["console_maximize"].TextColor3 = Color3.fromRGB(210, 213, 224);
G2L["console_maximize"].BackgroundColor3 = Color3.fromRGB(32, 33, 41);
G2L["console_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["console_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["console_maximize"].BackgroundTransparency = 1;
G2L["console_maximize"].Size = UDim2.new(0,29,0,29);
G2L["console_maximize"].Text = "square-corner-line";
G2L["console_maximize"].Name = "Maximize";
G2L["console_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["console_maximize_corner"] = Instance.new("UICorner", G2L["console_maximize"]);
G2L["console_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["console_maximize_stroke"] = Instance.new("UIStroke", G2L["console_maximize"]);
G2L["console_maximize_stroke"].Thickness = 1;
G2L["console_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["console_maximize_stroke"].Transparency = 0.65;
G2L["console_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["console_maximize_stroke"].Name = "UIStroker";
G2L["49"] = Instance.new("TextButton", G2L["42"]);
G2L["49"].BorderSizePixel = 0;
G2L["49"].TextSize = 12;
G2L["49"].TextColor3 = Color3.fromRGB(218, 221, 230);
G2L["49"].BackgroundColor3 = Color3.fromRGB(32, 33, 41);
G2L["49"].FontFace = fontMed;
G2L["49"].AnchorPoint = Vector2.new(0, 0.5);
G2L["49"].BackgroundTransparency = 0.06;
G2L["49"].Size = UDim2.new(0, 48, 0, 22);
G2L["49"].Text = "Clear";
G2L["49"].Name = "Clear";
G2L["49"].Position = UDim2.new(0, 10, 0.5, 0);
G2L["4a"] = Instance.new("UICorner", G2L["49"]);
G2L["4a"].CornerRadius = UDim.new(0,6);
G2L["4b"] = Instance.new("UIStroke", G2L["49"]);
G2L["4b"].Thickness = 1;
G2L["4b"].Color = Color3.fromRGB(100,111,131);
G2L["4b"].Transparency = 0.55;
G2L["4b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["4c"] = Instance.new("TextLabel", G2L["42"]);
G2L["4c"].TextWrapped = false;
G2L["4c"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["4c"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["4c"].BorderSizePixel = 0;
G2L["4c"].TextSize = 15;
G2L["4c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["4c"].FontFace = fontMed;
G2L["4c"].TextColor3 = Color3.fromRGB(224, 227, 236);
G2L["4c"].BackgroundTransparency = 1;
G2L["4c"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["4c"].Size = UDim2.new(1, -180, 1, 0);
G2L["4c"].Text = "NA Console";
G2L["4c"].Name = "Title";
G2L["4c"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["4d"] = Instance.new("UICorner", G2L["42"]);
G2L["4d"].CornerRadius = UDim.new(0,0);
G2L["4e"] = Instance.new("UIStroke", G2L["42"]);
G2L["4e"].Thickness = 1;
G2L["4e"].Color = Color3.fromRGB(100,111,131);
G2L["4e"].Transparency = 0.65;
G2L["4e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["4f"] = Instance.new("UICorner", G2L["37"]);
G2L["4f"].CornerRadius = UDim.new(0,6);
G2L["50"] = Instance.new("UIGradient", G2L["37"]);
G2L["50"].Rotation = 90;
G2L["50"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 25, 31)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 19, 23))
});
G2L["51"] = Instance.new("UIStroke", G2L["37"]);
G2L["51"].Thickness = 1;
G2L["51"].Color = Color3.fromRGB(100,111,131);
G2L["51"].Transparency = 0.55;
G2L["52"] = Instance.new("Frame", G2L["1"]);
G2L["52"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["52"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["52"].Size = UDim2.new(1, 0, 0, 40);
G2L["52"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["52"].Name = "CmdBar";
G2L["52"]:SetAttribute("NACommandUIMode", "Modern");
G2L["52"]:SetAttribute("NALegacyCommandUICompatible", true);
G2L["52"].BackgroundTransparency = 1;
G2L["53"] = Instance.new("Frame", G2L["52"]);
G2L["53"].ZIndex = 20;
G2L["53"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["53"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["53"].Size = UDim2.new(0, 480, 1, 0);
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
G2L["54"].BackgroundTransparency = 0;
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
G2L["cmdbar_outline"].Color = Color3.fromRGB(100,111,131);
G2L["cmdbar_outline"].Thickness = 1;
G2L["cmdbar_outline"].Transparency = 0.58;
G2L["57"] = Instance.new("TextBox", G2L["53"]);
G2L["57"].Active = true;
G2L["57"].Name = "Input";
G2L["57"].ZIndex = 23;
G2L["57"].TextWrapped = false;
G2L["57"].TextSize = 13;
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
G2L["cmdbar_enter_corner"].CornerRadius = UDim.new(0,6);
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
G2L["cmdbar_tab_corner"].CornerRadius = UDim.new(0,6);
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
G2L["58"].Position = UDim2.new(0.5, -240, 0.5, 0);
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
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["5c"] = Instance.new("Frame", G2L["52"]);
G2L["5c"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["5c"].AnchorPoint = Vector2.new(1, 0.5);
G2L["5c"].Size = UDim2.new(0, 0, 1, 0);
G2L["5c"].Position = UDim2.new(0.5, 240, 0.5, 0);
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
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["60"] = Instance.new("ScrollingFrame", G2L["52"]);
G2L["60"].CanvasSize = UDim2.new(0, 0, 0, 0);
G2L["60"].ScrollingEnabled = false;
G2L["60"].Name = "Autofill";
G2L["60"].BackgroundColor3 = Color3.fromRGB(12, 12, 14);
G2L["60"].Selectable = false;
G2L["60"].AnchorPoint = Vector2.new(0.5, 1);
G2L["60"].Size = UDim2.new(0, 480, 0, 48);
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
G2L["61"].Size = UDim2.new(1, -12, 0, 30);
G2L["61"].Position = UDim2.new(0.5, 0, 0, 0);
G2L["61"].Name = "Cmd";
G2L["61"].BackgroundTransparency = 1;
G2L["61"].ZIndex = 19;
G2L["62"] = Instance.new("TextButton", G2L["61"]);
G2L["62"].TextWrapped = false;
G2L["62"].TextSize = 12;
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
G2L["cmdautofill_item_line_corner"].CornerRadius = UDim.new(0,6);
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
G2L["69"].CornerRadius = UDim.new(0,6);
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
G2L["75"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["75"].Size = UDim2.new(0,714,0,448);
G2L["75"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["75"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["75"].Name = "setsettings";
G2L["75"].Visible = false;
G2L["75"].BackgroundTransparency = 0.02;
G2L["75"].ClipsDescendants = true;
G2L["set_bg"] = Instance.new("ImageLabel", G2L["75"]);
G2L["set_bg"].Name = "NAWindowBackground";
G2L["set_bg"].BackgroundTransparency = 1;
G2L["set_bg"].BorderSizePixel = 0;
G2L["set_bg"].Position = UDim2.fromScale(0, 0);
G2L["set_bg"].Size = UDim2.fromScale(1, 1);
G2L["set_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["set_bg"].ImageTransparency = 0;
G2L["set_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["set_bg"].ZIndex = 0;
G2L["set_bg"].Visible = false;
G2L["set_bg"].Active = false;
G2L["set_bg"].Selectable = false;
G2L["set_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["set_bg_edge"] = Instance.new("UICorner", G2L["set_bg"]);
G2L["set_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["set_bg_dim"] = Instance.new("Frame", G2L["set_bg"]);
G2L["set_bg_dim"].Name = "NAWindowShade";
G2L["set_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["set_bg_dim"].BackgroundTransparency = 1;
G2L["set_bg_dim"].BorderSizePixel = 0;
G2L["set_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["set_bg_dim"].ZIndex = 0;
G2L["set_bg_dim"].Active = false;
G2L["set_bg_dim"].Selectable = false;
G2L["set_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["set_bg_dim_edge"] = Instance.new("UICorner", G2L["set_bg_dim"]);
G2L["set_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["76"] = Instance.new("Frame", G2L["75"]);
G2L["76"].BorderSizePixel = 0;
G2L["76"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["76"].AnchorPoint = Vector2.new(0.5, 1);
G2L["76"].ClipsDescendants = true;
G2L["76"].Size = UDim2.new(1, -16, 1, -50);
G2L["76"].Position = UDim2.new(0.5, 0, 1, -8);
G2L["76"].Name = "Container";
G2L["76"].BackgroundTransparency = 0;
G2L["77"] = Instance.new("Frame", G2L["76"]);
G2L["77"].BorderSizePixel = 0;
G2L["77"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["77"].Size = UDim2.new(1, 0, 1, 0);
G2L["77"].Name = "TabContainer";
G2L["settings_sidebar_surface"] = Instance.new("Frame", G2L["77"]);
G2L["settings_sidebar_surface"].Name = "SidebarSurface";
G2L["settings_sidebar_surface"].BorderSizePixel = 0;
G2L["settings_sidebar_surface"].BackgroundColor3 = Color3.fromRGB(19, 20, 24);
G2L["settings_sidebar_surface"].BackgroundTransparency = 0;
G2L["settings_sidebar_surface"].Position = UDim2.new(0, 0, 0, 0);
G2L["settings_sidebar_surface"].Size = UDim2.new(0, 132, 1, 0);
G2L["settings_sidebar_surface_corner"] = Instance.new("UICorner", G2L["settings_sidebar_surface"]);
G2L["settings_sidebar_surface_corner"].CornerRadius = UDim.new(0,2);
G2L["settings_sidebar_surface_stroke"] = Instance.new("UIStroke", G2L["settings_sidebar_surface"]);
G2L["settings_sidebar_surface_stroke"].Thickness = 1;
G2L["settings_sidebar_surface_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["settings_sidebar_surface_stroke"].Transparency = 0.95;
G2L["77"].BackgroundTransparency = 1;
G2L["78"] = Instance.new("ScrollingFrame", G2L["77"]);
G2L["78"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["78"].BorderSizePixel = 0;
G2L["78"].Name = "TabList";
G2L["78"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["78"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["78"].Size = UDim2.new(0, 120, 1, -12);
G2L["78"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["78"].Position = UDim2.new(0, 6, 0, 6);
G2L["78"].ScrollBarThickness = 2;
G2L["78"].BackgroundTransparency = 1;
G2L["79"] = Instance.new("UIListLayout", G2L["78"]);
G2L["79"].Padding = UDim.new(0, 2);
G2L["79"].FillDirection = Enum.FillDirection.Vertical;
G2L["79"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["7a"] = Instance.new("UIPadding", G2L["78"]);
G2L["7a"].PaddingTop = UDim.new(0, 4);
G2L["7a"].PaddingRight = UDim.new(0, 3);
G2L["7a"].PaddingLeft = UDim.new(0, 3);
G2L["7a"].PaddingBottom = UDim.new(0, 4);
G2L["7b"] = Instance.new("Frame", G2L["78"]);
G2L["7b"].Visible = false;
G2L["7b"].BorderSizePixel = 0;
G2L["7b"].BackgroundColor3 = Color3.fromRGB(36, 38, 45);
G2L["7b"].Size = UDim2.new(1, -8, 0, 28);
G2L["7b"].Name = "TabButton";
G2L["7b"].BackgroundTransparency = 1;
G2L["7c"] = Instance.new("TextLabel", G2L["7b"]);
G2L["7c"].TextWrapped = false;
G2L["7c"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["7c"].TextYAlignment = Enum.TextYAlignment.Center;
G2L["7c"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["7c"].BorderSizePixel = 0;
G2L["7c"].TextScaled = false;
G2L["7c"].TextSize = 15;
G2L["7c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["7c"].FontFace = fontMed;
G2L["7c"].TextColor3 = Color3.fromRGB(236, 238, 246);
G2L["7c"].BackgroundTransparency = 1;
G2L["7c"].RichText = true;
G2L["7c"].Size = UDim2.new(1, -16, 1, 0);
G2L["7c"].Text = "Tab";
G2L["7c"].Name = "Title";
G2L["7c"].Position = UDim2.new(0, 8, 0, 0);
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
G2L["7e"].CornerRadius = UDim.new(0,2);
G2L["7f"] = Instance.new("UIStroke", G2L["7b"]);
G2L["7f"].Thickness = 1;
G2L["7f"].Color = Color3.fromRGB(100,111,131);
G2L["7f"].Transparency = 0.15;
G2L["7f"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["80"] = Instance.new("TextBox", G2L["77"]);
G2L["80"].Name = "SearchBox";
G2L["80"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["80"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["80"].BorderSizePixel = 0;
G2L["80"].TextSize = 12;
G2L["80"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["80"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["80"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["80"].ClearTextOnFocus = false;
G2L["80"].PlaceholderText = "Search settings...";
G2L["80"].Size = UDim2.new(1, -144, 0, 28);
G2L["80"].Position = UDim2.new(0, 138, 0, 6);
G2L["80"].Text = "";
G2L["80"].BackgroundTransparency = 0;
G2L["81"] = Instance.new("UICorner", G2L["80"]);
G2L["81"].CornerRadius = UDim.new(0,6);
G2L["82"] = Instance.new("UIStroke", G2L["80"]);
G2L["82"].Thickness = 1;
G2L["82"].Color = Color3.fromRGB(100,111,131);
G2L["82"].Transparency = 0.5;
G2L["82"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["83"] = Instance.new("UIPadding", G2L["80"]);
G2L["83"].PaddingRight = UDim.new(0,10);
G2L["83"].PaddingLeft = UDim.new(0,10);
G2L["84"] = Instance.new("UITextSizeConstraint", G2L["80"]);
G2L["84"].MaxTextSize = 18;
G2L["84"].MinTextSize = 12;
G2L["85"] = Instance.new("Frame", G2L["77"]);
G2L["85"].BorderSizePixel = 0;
G2L["85"].BackgroundColor3 = Color3.fromRGB(20, 21, 25);
G2L["85"].ClipsDescendants = true;
G2L["85"].Size = UDim2.new(1, -144, 1, -42);
G2L["85"].Position = UDim2.new(0, 138, 0, 36);
G2L["85"].Name = "Pages";
G2L["settings_pages_corner"] = Instance.new("UICorner", G2L["85"]);
G2L["settings_pages_corner"].CornerRadius = UDim.new(0,2);
G2L["settings_pages_stroke"] = Instance.new("UIStroke", G2L["85"]);
G2L["settings_pages_stroke"].Thickness = 1;
G2L["settings_pages_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["settings_pages_stroke"].Transparency = 0.95;
G2L["85"].BackgroundTransparency = 0;
G2L["86"] = Instance.new("ScrollingFrame", G2L["85"]);
G2L["86"].BorderSizePixel = 0;
G2L["86"].Name = "List";
G2L["86"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["86"].Size = UDim2.new(1, -4, 1, -4);
G2L["86"].Position = UDim2.fromOffset(2, 2);
G2L["86"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["86"].ScrollBarThickness = 2;
G2L["86"].ScrollBarImageTransparency = 0.4;
G2L["86"].BackgroundTransparency = 1;
G2L["87"] = Instance.new("UIListLayout", G2L["86"]);
G2L["87"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["87"].Padding = UDim.new(0, 2);
G2L["87"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["88"] = Instance.new("Frame", G2L["86"]);
G2L["88"].BorderSizePixel = 0;
G2L["88"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["88"].Size = UDim2.new(1, -6, 0, 28);
G2L["88"].Name = "Toggle";
G2L["89"] = Instance.new("TextLabel", G2L["88"]);
G2L["89"].TextWrapped = true;
G2L["89"].TextTruncate = Enum.TextTruncate.None;
G2L["89"].TextYAlignment = Enum.TextYAlignment.Center;
G2L["89"].BorderSizePixel = 0;
G2L["89"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["89"].TextScaled = false;
G2L["89"].TextSize = 13;
G2L["89"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["89"].FontFace = fontMed;
G2L["89"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["89"].BackgroundTransparency = 1;
G2L["89"].AnchorPoint = Vector2.new(0, 0.5);
G2L["89"].Size = UDim2.new(1, -76, 1, 0);
G2L["89"].Text = "random toggle";
G2L["89"].Name = "Title";
G2L["89"].Position = UDim2.new(0, 10, 0.5, 0);
G2L["8a"] = Instance.new("TextButton", G2L["88"]);
G2L["8a"].BorderSizePixel = 0;
G2L["8a"].TextTransparency = 1;
G2L["8a"].TextSize = 14;
G2L["8a"].TextColor3 = Color3.fromRGB(0, 0, 0);
G2L["8a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["8a"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["8a"].ZIndex = 5;
G2L["8a"].AnchorPoint = Vector2.new(1, 0.5);
G2L["8a"].BackgroundTransparency = 1;
G2L["8a"].Size = UDim2.new(0, 60, 1, 0);
G2L["8a"].Text = "";
G2L["8a"].Name = "Interact";
G2L["8a"].Position = UDim2.new(1, -4, 0.5, 0);
G2L["8b"] = Instance.new("Frame", G2L["88"]);
G2L["8b"].BorderSizePixel = 0;
G2L["8b"].BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L["8b"].AnchorPoint = Vector2.new(1, 0.5);
G2L["8b"].Size = UDim2.new(0, 45, 0, 22);
G2L["8b"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["8b"].Name = "Switch";
G2L["8c"] = Instance.new("UICorner", G2L["8b"]);
G2L["8c"].CornerRadius = UDim.new(0,6);
G2L["8d"] = Instance.new("Frame", G2L["8b"]);
G2L["8d"].BorderSizePixel = 0;
G2L["8d"].BackgroundColor3 = Color3.fromRGB(112, 114, 132);
G2L["8d"].AnchorPoint = Vector2.new(0, 0.5);
G2L["8d"].Size = UDim2.new(0, 18, 0, 18);
G2L["8d"].Position = UDim2.new(1, -42, 0.5, 0);
G2L["8d"].Name = "Indicator";
G2L["8e"] = Instance.new("UICorner", G2L["8d"]);
G2L["8e"].CornerRadius = UDim.new(0.5, 0);
G2L["8f"] = Instance.new("UIStroke", G2L["8d"]);
G2L["8f"].Color = Color3.fromRGB(66, 68, 82);
G2L["90"] = Instance.new("UIStroke", G2L["8b"]);
G2L["90"].Color = Color3.fromRGB(100,111,131);
G2L["91"] = Instance.new("UICorner", G2L["88"]);
G2L["91"].CornerRadius = UDim.new(0,0);
G2L["92"] = Instance.new("Frame", G2L["86"]);
G2L["92"].BorderSizePixel = 0;
G2L["92"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["92"].Size = UDim2.new(1, -6, 0, 28);
G2L["92"].Position = UDim2.new(0.01, 0, 0.45, 0);
G2L["92"].Name = "Slider";
G2L["93"] = Instance.new("UICorner", G2L["92"]);
G2L["93"].CornerRadius = UDim.new(0,0);
G2L["94"] = Instance.new("TextLabel", G2L["92"]);
G2L["94"].TextWrapped = true;
G2L["94"].TextTruncate = Enum.TextTruncate.None;
G2L["94"].TextYAlignment = Enum.TextYAlignment.Center;
G2L["94"].BorderSizePixel = 0;
G2L["94"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["94"].TextScaled = false;
G2L["94"].TextSize = 13;
G2L["94"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["94"].FontFace = fontMed;
G2L["94"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["94"].BackgroundTransparency = 1;
G2L["94"].AnchorPoint = Vector2.new(0, 0.5);
G2L["94"].Size = UDim2.new(1, -212, 1, 0);
G2L["94"].Text = "Slider";
G2L["94"].Name = "Title";
G2L["94"].Position = UDim2.new(0, 10, 0.5, 0);
G2L["95"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["95"].BorderSizePixel = 0;
G2L["95"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["95"].AnchorPoint = Vector2.new(1, 0.5);
G2L["95"].Size = UDim2.new(0, 176, 0, 22);
G2L["95"].Position = UDim2.new(1, -10, 0.5, 0);
G2L["95"].BorderColor3 = Color3.fromRGB(0, 0, 0);
G2L["95"].Name = "Main";
G2L["95"].BackgroundTransparency = 0.8;
G2L["96"] = Instance.new("UICorner", G2L["95"]);
G2L["96"].CornerRadius = UDim.new(0, 6);
G2L["97"] = Instance.new("UIStroke", G2L["95"]);
G2L["97"].Transparency = 0.5;
G2L["97"].Thickness = 1.2;
G2L["97"].Color = Color3.fromRGB(70, 72, 86);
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
G2L["99"].TextSize = 12;
G2L["99"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["99"].TextTransparency = 0.2;
G2L["99"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["99"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["99"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["99"].BackgroundTransparency = 1;
G2L["99"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["99"].Size = UDim2.new(1, -18, 0, 14);
G2L["99"].BorderColor3 = Color3.fromRGB(34, 49, 60);
G2L["99"].Text = "750 studs";
G2L["99"].Name = "Information";
G2L["99"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["9a"] = Instance.new("CanvasGroup", G2L["95"]);
G2L["9a"].BorderSizePixel = 0;
G2L["9a"].BackgroundColor3 = Color3.fromRGB(100, 100, 100);
G2L["9a"].Size = UDim2.new(0, 0, 1, 0);
G2L["9a"].BorderColor3 = Color3.fromRGB(34, 49, 60);
G2L["9a"].Name = "Progress";
G2L["9b"] = Instance.new("UICorner", G2L["9a"]);
G2L["9b"].CornerRadius = UDim.new(0, 6);
G2L["9c"] = Instance.new("UIStroke", G2L["9a"]);
G2L["9c"].Transparency = 0.5;
G2L["9c"].Thickness = 1.2;
G2L["9c"].Color = Color3.fromRGB(70, 72, 86);
G2L["9d"] = Instance.new("Frame", G2L["86"]);
G2L["9d"].BorderSizePixel = 0;
G2L["9d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["9d"].Size = UDim2.new(1, -6, 0, 18);
G2L["9d"].Name = "SectionTitle";
G2L["9d"].BackgroundTransparency = 1;
G2L["9e"] = Instance.new("TextLabel", G2L["9d"]);
G2L["9e"].TextWrapped = true;
G2L["9e"].TextTruncate = Enum.TextTruncate.None;
G2L["9e"].TextYAlignment = Enum.TextYAlignment.Center;
G2L["9e"].BorderSizePixel = 0;
G2L["9e"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["9e"].TextTransparency = 0.2;
G2L["9e"].TextScaled = false;
G2L["9e"].TextSize = 13;
G2L["9e"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["9e"].FontFace = fontMed;
G2L["9e"].TextColor3 = Color3.fromRGB(190, 192, 206);
G2L["9e"].BackgroundTransparency = 1;
G2L["9e"].Size = UDim2.new(1, -18, 1, 0);
G2L["9e"].Text = "random title";
G2L["9e"].Name = "Title";
G2L["9e"].Position = UDim2.new(0, 10, 0, 0);
G2L["9f"] = Instance.new("Frame", G2L["86"]);
G2L["9f"].BorderSizePixel = 0;
G2L["9f"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["9f"].Size = UDim2.new(1, -6, 0, 28);
G2L["9f"].Position = UDim2.new(0.01, 0, 0.669, 0);
G2L["9f"].Name = "Keybind";
G2L.a0 = Instance.new("UICorner", G2L["9f"]);
G2L.a0.CornerRadius = UDim.new(0,0);
G2L.a1 = Instance.new("TextLabel", G2L["9f"]);
G2L.a1.TextWrapped = true;
G2L.a1.TextTruncate = Enum.TextTruncate.None;
G2L.a1.TextYAlignment = Enum.TextYAlignment.Center;
G2L.a1.BorderSizePixel = 0;
G2L.a1.TextXAlignment = Enum.TextXAlignment.Left;
G2L.a1.TextScaled = false;
G2L.a1.TextSize = 13;
G2L.a1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a1.FontFace = fontMed;
G2L.a1.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a1.BackgroundTransparency = 1;
G2L.a1.AnchorPoint = Vector2.new(0, 0.5);
G2L.a1.Size = UDim2.new(1, -70, 1, 0);
G2L.a1.Text = "Keybind";
G2L.a1.Name = "Title";
G2L.a1.Position = UDim2.new(0, 10, 0.5, 0);
G2L.a2 = Instance.new("Frame", G2L["9f"]);
G2L.a2.BorderSizePixel = 0;
G2L.a2.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.a2.AnchorPoint = Vector2.new(1, 0.5);
G2L.a2.Size = UDim2.new(0, 42, 0, 22);
G2L.a2.Position = UDim2.new(1, -10, 0.5, 0);
G2L.a2.Name = "KeybindFrame";
G2L.a3 = Instance.new("TextBox", G2L.a2);
G2L.a3.Name = "KeybindBox";
G2L.a3.BorderSizePixel = 0;
G2L.a3.TextSize = 12;
G2L.a3.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a3.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.a3.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.a3.ClearTextOnFocus = false;
G2L.a3.PlaceholderText = "Keybind";
G2L.a3.Size = UDim2.new(1, -12, 0, 16);
G2L.a3.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.a3.Text = "Q";
G2L.a3.BackgroundTransparency = 1;
G2L.a4 = Instance.new("UICorner", G2L.a2);
G2L.a4.CornerRadius = UDim.new(0,6);
G2L.a5 = Instance.new("UIStroke", G2L.a2);
G2L.a5.Color = Color3.fromRGB(100,111,131);
G2L.a5.Transparency = 0.2;
G2L.a6 = Instance.new("Frame", G2L["86"]);
G2L.a6.BorderSizePixel = 0;
G2L.a6.BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L.a6.Size = UDim2.new(1, -6, 0, 28);
G2L.a6.Position = UDim2.new(0.01, 0, 0.669, 0);
G2L.a6.Name = "Input";
G2L.a7 = Instance.new("UICorner", G2L.a6);
G2L.a7.CornerRadius = UDim.new(0,0);
G2L.a8 = Instance.new("TextLabel", G2L.a6);
G2L.a8.TextWrapped = true;
G2L.a8.TextTruncate = Enum.TextTruncate.None;
G2L.a8.TextYAlignment = Enum.TextYAlignment.Center;
G2L.a8.BorderSizePixel = 0;
G2L.a8.TextXAlignment = Enum.TextXAlignment.Left;
G2L.a8.TextScaled = false;
G2L.a8.TextSize = 13;
G2L.a8.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.a8.FontFace = fontMed;
G2L.a8.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.a8.BackgroundTransparency = 1;
G2L.a8.AnchorPoint = Vector2.new(0, 0.5);
G2L.a8.Size = UDim2.new(1, -150, 1, 0);
G2L.a8.Text = "Input Element";
G2L.a8.Name = "Title";
G2L.a8.Position = UDim2.new(0, 10, 0.5, 0);
G2L.a9 = Instance.new("Frame", G2L.a6);
G2L.a9.BorderSizePixel = 0;
G2L.a9.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.a9.AnchorPoint = Vector2.new(1, 0.5);
G2L.a9.Size = UDim2.new(0, 118, 0, 22);
G2L.a9.Position = UDim2.new(1, -10, 0.5, 0);
G2L.a9.Name = "InputFrame";
G2L.aa = Instance.new("TextBox", G2L.a9);
G2L.aa.CursorPosition = -1;
G2L.aa.Name = "InputBox";
G2L.aa.BorderSizePixel = 0;
G2L.aa.TextSize = 12;
G2L.aa.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.aa.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.aa.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.aa.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.aa.ClearTextOnFocus = false;
G2L.aa.PlaceholderText = "Dynamic Input";
G2L.aa.Size = UDim2.new(1, -12, 0, 16);
G2L.aa.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.aa.Text = "";
G2L.aa.BackgroundTransparency = 1;
G2L.ab = Instance.new("UICorner", G2L.a9);
G2L.ab.CornerRadius = UDim.new(0,6);
G2L.ac = Instance.new("UIStroke", G2L.a9);
G2L.ac.Color = Color3.fromRGB(100,111,131);
G2L.ac.Transparency = 0.2;
G2L.ad = Instance.new("Frame", G2L["86"]);
G2L.ad.BorderSizePixel = 0;
G2L.ad.BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L.ad.Size = UDim2.new(1, -6, 0, 132);
G2L.ad.Position = UDim2.new(0.01, 0, 0.573, 0);
G2L.ad.Name = "ColorPicker";
G2L.ae = Instance.new("UICorner", G2L.ad);
G2L.ae.CornerRadius = UDim.new(0,0);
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
G2L.b0.Size = UDim2.new(0, 164, 0, 86);
G2L.b0.Position = UDim2.new(1, -12, 0, 10);
G2L.b0.Name = "CPBackground";
G2L.b1 = Instance.new("ImageButton", G2L.b0);
G2L.b1.BorderSizePixel = 0;
G2L.b1.ImageTransparency = 0.1;
G2L.b1.BackgroundTransparency = 1;
G2L.b1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.b1.ZIndex = 2;
G2L.b1.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b1.Image = shade or white;
G2L.b1.Size = UDim2.new(1, 0, 1, 0);
G2L.b1.Name = "MainCP";
G2L.b1.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b2 = Instance.new("UICorner", G2L.b1);
G2L.b2.CornerRadius = UDim.new(0, 6);
if not shade then
	local sat = Instance.new("UIGradient", G2L.b1);
	sat.Transparency = NumberSequence.new(0, 1);
	local value = Instance.new("ImageLabel", G2L.b1);
	value.Name = "ValueShade";
	value.Size = UDim2.fromScale(1, 1);
	value.BackgroundTransparency = 1;
	value.Image = white;
	value.ImageColor3 = Color3.new(0, 0, 0);
	value.ImageTransparency = G2L.b1.ImageTransparency;
	value.ZIndex = G2L.b1.ZIndex;
	local dim = Instance.new("UIGradient", value);
	dim.Rotation = 90;
	dim.Transparency = NumberSequence.new(1, 0);
	Instance.new("UICorner", value).CornerRadius = G2L.b2.CornerRadius;
end;
G2L.b3 = Instance.new("ImageButton", G2L.b1);
G2L.b3.Active = false;
G2L.b3.BorderSizePixel = 0;
G2L.b3.BackgroundTransparency = 1;
G2L.b3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.b3.ImageColor3 = Color3.fromRGB(36, 80, 0);
G2L.b3.ZIndex = 3;
G2L.b3.Image = point;
G2L.b3.Size = pointSize;
G2L.b3.Name = "MainPoint";
G2L.b3.Position = UDim2.new(0.183, 0, 0.249, 0);
G2L.b4 = Instance.new("UICorner", G2L.b0);
G2L.b4.CornerRadius = UDim.new(0, 6);
G2L.b5 = Instance.new("Frame", G2L.b0);
G2L.b5.BorderSizePixel = 0;
G2L.b5.BackgroundColor3 = Color3.fromRGB(106, 255, 0);
G2L.b5.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b5.Size = UDim2.new(1, 0, 1, 0);
G2L.b5.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b5.Name = "Display";
G2L.b6 = Instance.new("UICorner", G2L.b5);
G2L.b6.CornerRadius = UDim.new(0, 6);
G2L.b7 = Instance.new("Frame", G2L.b5);
G2L.b7.BorderSizePixel = 0;
G2L.b7.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L.b7.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.b7.Size = UDim2.new(1, 0, 1, 0);
G2L.b7.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.b7.BackgroundTransparency = 0.14;
G2L.b8 = Instance.new("UICorner", G2L.b7);
G2L.b8.CornerRadius = UDim.new(0,6);
G2L.b9 = Instance.new("Frame", G2L.ad);
G2L.b9.ZIndex = 10;
G2L.b9.BorderSizePixel = 0;
G2L.b9.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.b9.Size = UDim2.new(0, 120, 0, 25);
G2L.b9.Position = UDim2.new(0, 14, 0, 70);
G2L.b9.Name = "HexInput";
G2L.ba = Instance.new("UICorner", G2L.b9);
G2L.ba.CornerRadius = UDim.new(0,6);
G2L.bb = Instance.new("TextBox", G2L.b9);
G2L.bb.CursorPosition = -1;
G2L.bb.Name = "InputBox";
G2L.bb.TextXAlignment = Enum.TextXAlignment.Left;
G2L.bb.ZIndex = 10;
G2L.bb.BorderSizePixel = 0;
G2L.bb.TextSize = 13;
G2L.bb.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.bb.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.bb.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.bb.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.bb.ClearTextOnFocus = false;
G2L.bb.PlaceholderText = "hex";
G2L.bb.Size = UDim2.new(0.98, -16, 0, 16);
G2L.bb.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.bb.Text = "";
G2L.bb.BackgroundTransparency = 1;
G2L.bc = Instance.new("UIStroke", G2L.b9);
G2L.bc.Color = Color3.fromRGB(100,111,131);
G2L.bc.Transparency = 0.2;
G2L.bd = Instance.new("CanvasGroup", G2L.ad);
G2L.bd.BorderSizePixel = 0;
G2L.bd.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.bd.AnchorPoint = Vector2.new(1, 0);
G2L.bd.Size = UDim2.new(0, 164, 0, 12);
G2L.bd.ClipsDescendants = true;
G2L.bd.Name = "ColorSlider";
G2L.bd.Position = UDim2.new(1, -12, 0, 101);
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
G2L.bf.Image = point;
G2L.bf.Size = pointSize;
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
G2L.c1.CornerRadius = UDim.new(0, 6);
G2L.c2 = Instance.new("UICorner", G2L.bd);
G2L.c2.CornerRadius = UDim.new(0, 6);
G2L.c3 = Instance.new("TextLabel", G2L.ad);
G2L.c3.TextWrapped = true;
G2L.c3.TextTruncate = Enum.TextTruncate.None;
G2L.c3.TextYAlignment = Enum.TextYAlignment.Center;
G2L.c3.ZIndex = 3;
G2L.c3.BorderSizePixel = 0;
G2L.c3.TextXAlignment = Enum.TextXAlignment.Left;
G2L.c3.TextScaled = false;
G2L.c3.TextSize = 13;
G2L.c3.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c3.FontFace = fontMed;
G2L.c3.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.c3.BackgroundTransparency = 1;
G2L.c3.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.c3.Size = UDim2.new(0, 220, 0, 16);
G2L.c3.Text = "Color Picker";
G2L.c3.Name = "Title";
G2L.c3.Position = UDim2.new(0, 124, 0, 12);
G2L.c4 = Instance.new("Frame", G2L.ad);
G2L.c4.BorderSizePixel = 0;
G2L.c4.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c4.Size = UDim2.new(0, 215, 0, 26);
G2L.c4.Position = UDim2.new(0, 14, 0, 38);
G2L.c4.Name = "RGB";
G2L.c4.BackgroundTransparency = 1;
G2L.c5 = Instance.new("UIListLayout", G2L.c4);
G2L.c5.Padding = UDim.new(0, 4);
G2L.c5.SortOrder = Enum.SortOrder.LayoutOrder;
G2L.c5.FillDirection = Enum.FillDirection.Horizontal;
G2L.c6 = Instance.new("Frame", G2L.c4);
G2L.c6.ZIndex = 10;
G2L.c6.BorderSizePixel = 0;
G2L.c6.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.c6.AnchorPoint = Vector2.new(1, 0.5);
G2L.c6.Size = UDim2.new(0, 52, 0, 23);
G2L.c6.Position = UDim2.new(0.36, -7, 0.5, 0);
G2L.c6.Name = "GInput";
G2L.c6.LayoutOrder = 1;
G2L.c7 = Instance.new("UICorner", G2L.c6);
G2L.c7.CornerRadius = UDim.new(0,6);
G2L.c8 = Instance.new("TextBox", G2L.c6);
G2L.c8.Name = "InputBox";
G2L.c8.TextXAlignment = Enum.TextXAlignment.Left;
G2L.c8.ZIndex = 10;
G2L.c8.BorderSizePixel = 0;
G2L.c8.TextSize = 12;
G2L.c8.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.c8.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.c8.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.c8.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.c8.ClearTextOnFocus = false;
G2L.c8.PlaceholderText = "G";
G2L.c8.Size = UDim2.new(0.874, -16, 0, 16);
G2L.c8.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.c8.Text = "";
G2L.c8.BackgroundTransparency = 1;
G2L.c9 = Instance.new("UIStroke", G2L.c6);
G2L.c9.Color = Color3.fromRGB(100,111,131);
G2L.c9.Transparency = 0.2;
G2L.ca = Instance.new("Frame", G2L.c4);
G2L.ca.ZIndex = 10;
G2L.ca.BorderSizePixel = 0;
G2L.ca.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.ca.AnchorPoint = Vector2.new(1, 0.5);
G2L.ca.Size = UDim2.new(0, 52, 0, 23);
G2L.ca.Position = UDim2.new(0.182, -5, 0.5, 0);
G2L.ca.Name = "RInput";
G2L.cb = Instance.new("UICorner", G2L.ca);
G2L.cb.CornerRadius = UDim.new(0,6);
G2L.cc = Instance.new("TextBox", G2L.ca);
G2L.cc.Name = "InputBox";
G2L.cc.TextXAlignment = Enum.TextXAlignment.Left;
G2L.cc.ZIndex = 10;
G2L.cc.BorderSizePixel = 0;
G2L.cc.TextSize = 12;
G2L.cc.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.cc.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.cc.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.cc.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.cc.ClearTextOnFocus = false;
G2L.cc.PlaceholderText = "R";
G2L.cc.Size = UDim2.new(0.874, -16, 0, 16);
G2L.cc.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.cc.Text = "";
G2L.cc.BackgroundTransparency = 1;
G2L.cd = Instance.new("UIStroke", G2L.ca);
G2L.cd.Color = Color3.fromRGB(100,111,131);
G2L.cd.Transparency = 0.2;
G2L.ce = Instance.new("Frame", G2L.c4);
G2L.ce.ZIndex = 10;
G2L.ce.BorderSizePixel = 0;
G2L.ce.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.ce.AnchorPoint = Vector2.new(1, 0.5);
G2L.ce.Size = UDim2.new(0, 52, 0, 23);
G2L.ce.Position = UDim2.new(0.928, -5, 0.465, 0);
G2L.ce.Name = "BInput";
G2L.ce.LayoutOrder = 2;
G2L.cf = Instance.new("UICorner", G2L.ce);
G2L.cf.CornerRadius = UDim.new(0,6);
G2L.d0 = Instance.new("TextBox", G2L.ce);
G2L.d0.Name = "InputBox";
G2L.d0.TextXAlignment = Enum.TextXAlignment.Left;
G2L.d0.ZIndex = 10;
G2L.d0.BorderSizePixel = 0;
G2L.d0.TextSize = 12;
G2L.d0.TextColor3 = Color3.fromRGB(220, 222, 232);
G2L.d0.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.d0.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.d0.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.d0.ClearTextOnFocus = false;
G2L.d0.PlaceholderText = "B";
G2L.d0.Size = UDim2.new(0.874, -16, 0, 16);
G2L.d0.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.d0.Text = "";
G2L.d0.BackgroundTransparency = 1;
G2L.d1 = Instance.new("UIStroke", G2L.ce);
G2L.d1.Color = Color3.fromRGB(100,111,131);
G2L.d1.Transparency = 0.2;
G2L.d2 = Instance.new("Frame", G2L.ad);
G2L.d2.ZIndex = 5;
G2L.d2.BorderSizePixel = 0;
G2L.d2.BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L.d2.Size = UDim2.new(0, 220, 0, 26);
G2L.d2.Position = UDim2.new(0, 14, 0, 98);
G2L.d2.Name = "RGBToggle";
G2L.d3 = Instance.new("UICorner", G2L.d2);
G2L.d3.CornerRadius = UDim.new(0,6);
G2L.d4 = Instance.new("UIStroke", G2L.d2);
G2L.d4.Color = Color3.fromRGB(100,111,131);
G2L.d4.Transparency = 0.2;
G2L.d4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.d5 = Instance.new("TextLabel", G2L.d2);
G2L.d5.TextWrapped = true;
G2L.d5.TextTruncate = Enum.TextTruncate.None;
G2L.d5.TextYAlignment = Enum.TextYAlignment.Center;
G2L.d5.ZIndex = 5;
G2L.d5.BorderSizePixel = 0;
G2L.d5.TextXAlignment = Enum.TextXAlignment.Left;
G2L.d5.TextScaled = false;
G2L.d5.TextSize = 12;
G2L.d5.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.d5.FontFace = fontMed;
G2L.d5.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.d5.BackgroundTransparency = 1;
G2L.d5.AnchorPoint = Vector2.new(0, 0.5);
G2L.d5.Size = UDim2.new(1, -66, 1, 0);
G2L.d5.Text = "RGB Cycle";
G2L.d5.Name = "Title";
G2L.d5.Position = UDim2.new(0, 10, 0.5, 0);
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
G2L.d7.BackgroundColor3 = Color3.fromRGB(30, 31, 40);
G2L.d7.AnchorPoint = Vector2.new(1, 0.5);
G2L.d7.Size = UDim2.new(0, 45, 0, 22);
G2L.d7.Position = UDim2.new(1, -12, 0.5, 0);
G2L.d7.Name = "Switch";
G2L.d8 = Instance.new("UICorner", G2L.d7);
G2L.d8.CornerRadius = UDim.new(0,6);
G2L.d9 = Instance.new("UIStroke", G2L.d7);
G2L.d9.Color = Color3.fromRGB(100,111,131);
G2L.da = Instance.new("Frame", G2L.d7);
G2L.da.ZIndex = 7;
G2L.da.BorderSizePixel = 0;
G2L.da.BackgroundColor3 = Color3.fromRGB(112, 114, 132);
G2L.da.AnchorPoint = Vector2.new(0, 0.5);
G2L.da.Size = UDim2.new(0, 18, 0, 18);
G2L.da.Position = UDim2.new(0, 2, 0.5, 0);
G2L.da.Name = "Indicator";
G2L.db = Instance.new("UICorner", G2L.da);
G2L.db.CornerRadius = UDim.new(0.5, 0);
G2L.dc = Instance.new("UIStroke", G2L.da);
G2L.dc.Color = Color3.fromRGB(66, 68, 82);
G2L.dd = Instance.new("Frame", G2L["86"]);
G2L.dd.BorderSizePixel = 0;
G2L.dd.BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L.dd.Size = UDim2.new(1, -6, 0, 28);
G2L.dd.Name = "Button";
G2L.de = Instance.new("UICorner", G2L.dd);
G2L.de.CornerRadius = UDim.new(0,0);
G2L.df = Instance.new("TextLabel", G2L.dd);
G2L.df.TextWrapped = true;
G2L.df.TextTruncate = Enum.TextTruncate.None;
G2L.df.TextYAlignment = Enum.TextYAlignment.Center;
G2L.df.BorderSizePixel = 0;
G2L.df.TextXAlignment = Enum.TextXAlignment.Left;
G2L.df.TextScaled = false;
G2L.df.TextSize = 13;
G2L.df.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.df.FontFace = fontMed;
G2L.df.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.df.BackgroundTransparency = 1;
G2L.df.AnchorPoint = Vector2.new(0, 0.5);
G2L.df.Size = UDim2.new(1, -125, 1, 0);
G2L.df.Text = "Button Name";
G2L.df.Name = "Title";
G2L.df.Position = UDim2.new(0, 10, 0.5, 0);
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
G2L.e1.TextTruncate = Enum.TextTruncate.None;
G2L.e1.TextYAlignment = Enum.TextYAlignment.Center;
G2L.e1.BorderSizePixel = 0;
G2L.e1.TextSize = 12;
G2L.e1.TextXAlignment = Enum.TextXAlignment.Right;
G2L.e1.TextTransparency = 0.55;
G2L.e1.TextScaled = false;
G2L.e1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.e1.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e1.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.e1.BackgroundTransparency = 1;
G2L.e1.AnchorPoint = Vector2.new(1, 0.5);
G2L.e1.Size = UDim2.new(0, 90, 0, 14);
G2L.e1.Text = "button";
G2L.e1.Name = "ElementIndicator";
G2L.e1.Position = UDim2.new(1, -10, 0.5, 0);
G2L.e2 = Instance.new("UICorner", G2L["76"]);
G2L.e2.CornerRadius = UDim.new(0,6);
G2L.e3 = Instance.new("UIGradient", G2L["76"]);
G2L.e3.Rotation = 90;
G2L.e3.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L.e4 = Instance.new("Frame", G2L["75"]);
G2L.e4.BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L.e4.Size = UDim2.new(1, 0, 0, 36);
G2L.e4.Name = "Topbar";
G2L["settings_header_accent"] = Instance.new("Frame", G2L.e4);
G2L["settings_header_accent"].Name = "HeaderAccent";
G2L["settings_header_accent"].BorderSizePixel = 0;
G2L["settings_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["settings_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["settings_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["settings_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["settings_header_accent_corner"] = Instance.new("UICorner", G2L["settings_header_accent"]);
G2L["settings_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["settings_header_divider"] = Instance.new("Frame", G2L.e4);
G2L["settings_header_divider"].Name = "HeaderDivider";
G2L["settings_header_divider"].BorderSizePixel = 0;
G2L["settings_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["settings_header_divider"].BackgroundTransparency = 0.4;
G2L["settings_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["settings_header_divider"].Size = UDim2.new(1,0,0,1);
G2L.e4.BackgroundTransparency = 0;
G2L["settings_topbar_gradient"] = Instance.new("UIGradient", G2L.e4);
G2L["settings_topbar_gradient"].Name = "TopbarGradient";
G2L["settings_topbar_gradient"].Rotation = 90;
G2L["settings_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L.e5 = Instance.new("TextButton", G2L.e4);
G2L.e5.BorderSizePixel = 0;
G2L.e5.TextSize = 14;
G2L.e5.TextColor3 = Color3.fromRGB(255, 205, 212);
G2L.e5.BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L.e5.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e5.AnchorPoint = Vector2.new(1, 0.5);
G2L.e5.BackgroundTransparency = 1;
G2L.e5.Size = UDim2.new(0,29,0,29);
G2L.e5.Text = "x";
G2L.e5.Name = "Exit";
G2L.e5.Position = UDim2.new(1,-4,0.5,0);
G2L.e6 = Instance.new("UICorner", G2L.e5);
G2L.e6.CornerRadius = UDim.new(0,6);
G2L.e7 = Instance.new("UIStroke", G2L.e5);
G2L.e7.Thickness = 1;
G2L.e7.Color = Color3.fromRGB(100,111,131);
G2L.e7.Transparency = 0.38;
G2L.e7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.e7.Name = "UIStroker";
G2L.e8 = Instance.new("TextButton", G2L.e4);
G2L.e8.BorderSizePixel = 0;
G2L.e8.TextSize = 14;
G2L.e8.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.e8.BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L.e8.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e8.AnchorPoint = Vector2.new(1, 0.5);
G2L.e8.BackgroundTransparency = 1;
G2L.e8.Size = UDim2.new(0,29,0,29);
G2L.e8.Text = "minus";
G2L.e8.Name = "Minimize";
G2L.e8.Position = UDim2.new(1, -68, 0.5, 0);
G2L.e9 = Instance.new("UICorner", G2L.e8);
G2L.e9.CornerRadius = UDim.new(0,6);
G2L.ea = Instance.new("UIStroke", G2L.e8);
G2L.ea.Thickness = 1;
G2L.ea.Color = Color3.fromRGB(100,111,131);
G2L.ea.Transparency = 0.38;
G2L.ea.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ea.Name = "UIStroker";
G2L["settings_maximize"] = Instance.new("TextButton", G2L.e4);
G2L["settings_maximize"].BorderSizePixel = 0;
G2L["settings_maximize"].TextSize = 14;
G2L["settings_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["settings_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["settings_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["settings_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["settings_maximize"].BackgroundTransparency = 1;
G2L["settings_maximize"].Size = UDim2.new(0,29,0,29);
G2L["settings_maximize"].Text = "square-corner-line";
G2L["settings_maximize"].Name = "Maximize";
G2L["settings_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["settings_maximize_corner"] = Instance.new("UICorner", G2L["settings_maximize"]);
G2L["settings_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["settings_maximize_stroke"] = Instance.new("UIStroke", G2L["settings_maximize"]);
G2L["settings_maximize_stroke"].Thickness = 1;
G2L["settings_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["settings_maximize_stroke"].Transparency = 0.38;
G2L["settings_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["settings_maximize_stroke"].Name = "UIStroker";
G2L.eb = Instance.new("TextLabel", G2L.e4);
G2L.eb.TextWrapped = false;
G2L.eb.TextTruncate = Enum.TextTruncate.AtEnd;
G2L.eb.TextXAlignment = Enum.TextXAlignment.Left;
G2L.eb.BorderSizePixel = 0;
G2L.eb.TextSize = 15;
G2L.eb.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L.eb.FontFace = fontMed;
G2L.eb.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.eb.BackgroundTransparency = 1;
G2L.eb.AnchorPoint = Vector2.new(0, 0.5);
G2L.eb.Size = UDim2.new(1,-231,1,0);
G2L.eb.Text = "Settings";
G2L.eb.Name = "Title";
G2L.eb.Position = UDim2.new(0,43,0.5,0);
G2L.e4t = Instance.new("TextBox", G2L.e4);
G2L.e4t.Name = "TranslateInput";
G2L.e4t.BorderSizePixel = 0;
G2L.e4t.TextSize = 12;
G2L.e4t.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.e4t.BackgroundColor3 = Color3.fromRGB(29, 30, 39);
G2L.e4t.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e4t.AnchorPoint = Vector2.new(1, 0.5);
G2L.e4t.PlaceholderText = "Lang";
G2L.e4t.Size = UDim2.new(0, 50, 0, 22);
G2L.e4t.Position = UDim2.new(1, -190, 0.5, 0);
G2L.e4t.Text = "EN";
G2L.e4u = Instance.new("UICorner", G2L.e4t);
G2L.e4u.CornerRadius = UDim.new(0,6);
G2L.e4v = Instance.new("UIStroke", G2L.e4t);
G2L.e4v.Thickness = 1;
G2L.e4v.Color = Color3.fromRGB(100,111,131);
G2L.e4v.Transparency = 0.38;
G2L.e4v.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.e4w = Instance.new("TextButton", G2L.e4);
G2L.e4w.BorderSizePixel = 0;
G2L.e4w.TextSize = 12;
G2L.e4w.TextColor3 = Color3.fromRGB(232, 234, 242);
G2L.e4w.BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L.e4w.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.e4w.AnchorPoint = Vector2.new(1, 0.5);
G2L.e4w.BackgroundTransparency = 0.06;
G2L.e4w.Size = UDim2.new(0, 74, 0, 22);
G2L.e4w.Text = "Translate";
G2L.e4w.Name = "Translate";
G2L.e4w.Position = UDim2.new(1, -104, 0.5, 0);
G2L.e4x = Instance.new("UICorner", G2L.e4w);
G2L.e4x.CornerRadius = UDim.new(0,6);
G2L.e4y = Instance.new("UIStroke", G2L.e4w);
G2L.e4y.Thickness = 1;
G2L.e4y.Color = Color3.fromRGB(100,111,131);
G2L.e4y.Transparency = 0.38;
G2L.e4y.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ec = Instance.new("UICorner", G2L.e4);
G2L.ec.CornerRadius = UDim.new(0,0);
G2L.ed = Instance.new("UIStroke", G2L.e4);
G2L.ed.Thickness = 1;
G2L.ed.Color = Color3.fromRGB(100,111,131);
G2L.ed.Transparency = 0.84;
G2L.ed.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.ed.Name = "UIStroker";
G2L.ee = Instance.new("UICorner", G2L["75"]);
G2L.ee.CornerRadius = UDim.new(0,6);
G2L.ef = Instance.new("UIGradient", G2L["75"]);
G2L.ef.Rotation = 90;
G2L.ef.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L.f0 = Instance.new("UIStroke", G2L["75"]);
G2L.f0.Thickness = 1;
G2L.f0.Color = Color3.fromRGB(100,111,131);
G2L.f0.Transparency = 0.38;
G2L.f0.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f0.Name = "UIStroker";
G2L.f1 = Instance.new("Frame", G2L["1"]);
G2L.f1.BorderSizePixel = 0;
G2L.f1.BackgroundColor3 = Color3.fromRGB(20, 21, 25);
G2L.f1.Size = UDim2.new(0, 590, 0, 390);
G2L.f1.AnchorPoint = Vector2.new(0.5, 0.5);
G2L.f1.Position = UDim2.new(0.5, 0, 0.5, 0);
G2L.f1.Name = "SuchWaypoint";
G2L.f1.Visible = false;
G2L.f1.BackgroundTransparency = 0.02;
G2L.f1.ClipsDescendants = true;
G2L["wp_bg"] = Instance.new("ImageLabel", G2L.f1);
G2L["wp_bg"].Name = "NAWindowBackground";
G2L["wp_bg"].BackgroundTransparency = 1;
G2L["wp_bg"].BorderSizePixel = 0;
G2L["wp_bg"].Position = UDim2.fromScale(0, 0);
G2L["wp_bg"].Size = UDim2.fromScale(1, 1);
G2L["wp_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["wp_bg"].ImageTransparency = 0;
G2L["wp_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["wp_bg"].ZIndex = 0;
G2L["wp_bg"].Visible = false;
G2L["wp_bg"].Active = false;
G2L["wp_bg"].Selectable = false;
G2L["wp_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["wp_bg_edge"] = Instance.new("UICorner", G2L["wp_bg"]);
G2L["wp_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["wp_bg_dim"] = Instance.new("Frame", G2L["wp_bg"]);
G2L["wp_bg_dim"].Name = "NAWindowShade";
G2L["wp_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["wp_bg_dim"].BackgroundTransparency = 1;
G2L["wp_bg_dim"].BorderSizePixel = 0;
G2L["wp_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["wp_bg_dim"].ZIndex = 0;
G2L["wp_bg_dim"].Active = false;
G2L["wp_bg_dim"].Selectable = false;
G2L["wp_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["wp_bg_dim_edge"] = Instance.new("UICorner", G2L["wp_bg_dim"]);
G2L["wp_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["waypoint_size_constraint"] = Instance.new("UISizeConstraint", G2L.f1);
G2L["waypoint_size_constraint"].MinSize = Vector2.new(320, 270);
G2L.f2 = Instance.new("UICorner", G2L.f1);
G2L.f2.CornerRadius = UDim.new(0,6);
G2L.f3 = Instance.new("UIGradient", G2L.f1);
G2L.f3.Rotation = 90;
G2L.f3.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 20, 26)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 22))
});
G2L.f4 = Instance.new("UIStroke", G2L.f1);
G2L.f4.Thickness = 1;
G2L.f4.Color = Color3.fromRGB(100,111,131);
G2L.f5 = Instance.new("Frame", G2L.f1);
G2L.f5.BackgroundColor3 = Color3.fromRGB(22, 23, 30);
G2L.f5.Size = UDim2.new(1, 0, 0, 36);
G2L.f5.Name = "Topbar";
G2L["waypoint_header_accent"] = Instance.new("Frame", G2L.f5);
G2L["waypoint_header_accent"].Name = "HeaderAccent";
G2L["waypoint_header_accent"].BorderSizePixel = 0;
G2L["waypoint_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["waypoint_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["waypoint_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["waypoint_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["waypoint_header_accent_corner"] = Instance.new("UICorner", G2L["waypoint_header_accent"]);
G2L["waypoint_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["waypoint_header_divider"] = Instance.new("Frame", G2L.f5);
G2L["waypoint_header_divider"].Name = "HeaderDivider";
G2L["waypoint_header_divider"].BorderSizePixel = 0;
G2L["waypoint_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["waypoint_header_divider"].BackgroundTransparency = 0.4;
G2L["waypoint_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["waypoint_header_divider"].Size = UDim2.new(1,0,0,1);
G2L.f5.BackgroundTransparency = 0;
G2L["waypoint_topbar_gradient"] = Instance.new("UIGradient", G2L.f5);
G2L["waypoint_topbar_gradient"].Name = "TopbarGradient";
G2L["waypoint_topbar_gradient"].Rotation = 90;
G2L["waypoint_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L.f6 = Instance.new("UICorner", G2L.f5);
G2L.f6.CornerRadius = UDim.new(0,0);
G2L.f7 = Instance.new("UIStroke", G2L.f5);
G2L.f7.Thickness = 1;
G2L.f7.Color = Color3.fromRGB(100,111,131);
G2L.f7.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.f8 = Instance.new("TextButton", G2L.f5);
G2L.f8.BorderSizePixel = 0;
G2L.f8.TextSize = 16;
G2L.f8.TextColor3 = Color3.fromRGB(255, 205, 212);
G2L.f8.BackgroundColor3 = Color3.fromRGB(57, 32, 40);
G2L.f8.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.f8.AnchorPoint = Vector2.new(1, 0.5);
G2L.f8.BackgroundTransparency = 1;
G2L.f8.Size = UDim2.new(0,29,0,29);
G2L.f8.Text = "x";
G2L.f8.Name = "Exit";
G2L.f8.Position = UDim2.new(1,-4,0.5,0);
G2L.f9 = Instance.new("UICorner", G2L.f8);
G2L.f9.CornerRadius = UDim.new(0,6);
G2L.fa = Instance.new("UIStroke", G2L.f8);
G2L.fa.Thickness = 1;
G2L.fa.Color = Color3.fromRGB(100,111,131);
G2L.fa.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L.fb = Instance.new("TextButton", G2L.f5);
G2L.fb.BorderSizePixel = 0;
G2L.fb.TextSize = 16;
G2L.fb.TextColor3 = Color3.fromRGB(245, 246, 250);
G2L.fb.BackgroundColor3 = Color3.fromRGB(56, 56, 66);
G2L.fb.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L.fb.AnchorPoint = Vector2.new(1, 0.5);
G2L.fb.BackgroundTransparency = 1;
G2L.fb.Size = UDim2.new(0,29,0,29);
G2L.fb.Text = "minus";
G2L.fb.Name = "Minimize";
G2L.fb.Position = UDim2.new(1, -68, 0.5, 0);
G2L.fc = Instance.new("UICorner", G2L.fb);
G2L.fc.CornerRadius = UDim.new(0,6);
G2L.fd = Instance.new("UIStroke", G2L.fb);
G2L.fd.Thickness = 1;
G2L.fd.Color = Color3.fromRGB(100,111,131);
G2L.fd.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_maximize"] = Instance.new("TextButton", G2L.f5);
G2L["waypoint_maximize"].BorderSizePixel = 0;
G2L["waypoint_maximize"].TextSize = 16;
G2L["waypoint_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["waypoint_maximize"].BackgroundColor3 = Color3.fromRGB(56, 56, 66);
G2L["waypoint_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["waypoint_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["waypoint_maximize"].BackgroundTransparency = 1;
G2L["waypoint_maximize"].Size = UDim2.new(0,29,0,29);
G2L["waypoint_maximize"].Text = "square-corner-line";
G2L["waypoint_maximize"].Name = "Maximize";
G2L["waypoint_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["waypoint_maximize_corner"] = Instance.new("UICorner", G2L["waypoint_maximize"]);
G2L["waypoint_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_maximize_stroke"] = Instance.new("UIStroke", G2L["waypoint_maximize"]);
G2L["waypoint_maximize_stroke"].Thickness = 1;
G2L["waypoint_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["waypoint_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_maximize_stroke"].Name = "UIStroker";
G2L.fe = Instance.new("TextLabel", G2L.f5);
G2L.fe.TextWrapped = false;
G2L.fe.TextTruncate = Enum.TextTruncate.AtEnd;
G2L.fe.TextXAlignment = Enum.TextXAlignment.Left;
G2L.fe.BorderSizePixel = 0;
G2L.fe.TextSize = 15;
G2L.fe.FontFace = fontMed;
G2L.fe.TextColor3 = Color3.fromRGB(233, 235, 243);
G2L.fe.BackgroundTransparency = 1;
G2L.fe.AnchorPoint = Vector2.new(0, 0.5);
G2L.fe.Size = UDim2.new(1, -150, 1, 0);
G2L.fe.Text = "NA Waypoints";
G2L.fe.Name = "Title";
G2L.fe.Position = UDim2.new(0,43,0.5,0);
G2L.ff = Instance.new("Frame", G2L.f1);
G2L.ff.BorderSizePixel = 0;
G2L.ff.BackgroundColor3 = Color3.fromRGB(22, 23, 30);
G2L.ff.AnchorPoint = Vector2.new(0.5, 1);
G2L.ff.ClipsDescendants = true;
G2L.ff.Size = UDim2.new(1, -12, 1, -48);
G2L.ff.Position = UDim2.new(0.5, 0, 1, -6);
G2L.ff.Name = "Container";
G2L.ff.BackgroundTransparency = 0;
G2L["100"] = Instance.new("UICorner", G2L.ff);
G2L["100"].CornerRadius = UDim.new(0,6);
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
G2L["102"].TextSize = 13;
G2L["102"].TextColor3 = Color3.fromRGB(233, 235, 243);
G2L["102"].BackgroundColor3 = Color3.fromRGB(26, 27, 35);
G2L["102"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["102"].AnchorPoint = Vector2.new(0.5, 0);
G2L["102"].PlaceholderText = "Search waypoints...";
G2L["102"].Size = UDim2.new(1, -12, 0, 28);
G2L["102"].Position = UDim2.new(0.5, 0, 0, 40);
G2L["102"].Text = "";
G2L["102"].BackgroundTransparency = 0.04;
G2L["103"] = Instance.new("UICorner", G2L["102"]);
G2L["103"].CornerRadius = UDim.new(0,6);
G2L["104"] = Instance.new("UIStroke", G2L["102"]);
G2L["104"].Thickness = 1;
G2L["104"].Color = Color3.fromRGB(100,111,131);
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
G2L["waypoint_name_input"].Size = UDim2.new(0.24, -6, 0, 28);
G2L["waypoint_name_input"].Position = UDim2.new(0, 6, 0, 6);
G2L["waypoint_name_input"].Text = "";
G2L["waypoint_name_input"].BackgroundTransparency = 0.04;
G2L["waypoint_name_input_corner"] = Instance.new("UICorner", G2L["waypoint_name_input"]);
G2L["waypoint_name_input_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_name_input_stroke"] = Instance.new("UIStroke", G2L["waypoint_name_input"]);
G2L["waypoint_name_input_stroke"].Thickness = 1;
G2L["waypoint_name_input_stroke"].Color = Color3.fromRGB(100,111,131);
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
G2L["waypoint_coord_input"].Size = UDim2.new(0.34, -8, 0, 28);
G2L["waypoint_coord_input"].Position = UDim2.new(0.24, 4, 0, 6);
G2L["waypoint_coord_input"].Text = "";
G2L["waypoint_coord_input"].BackgroundTransparency = 0.04;
G2L["waypoint_coord_input_corner"] = Instance.new("UICorner", G2L["waypoint_coord_input"]);
G2L["waypoint_coord_input_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_coord_input_stroke"] = Instance.new("UIStroke", G2L["waypoint_coord_input"]);
G2L["waypoint_coord_input_stroke"].Thickness = 1;
G2L["waypoint_coord_input_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["waypoint_coord_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_current_btn"] = Instance.new("TextButton", G2L.ff);
G2L["waypoint_current_btn"].Name = "CurrentBtn";
G2L["waypoint_current_btn"].BorderSizePixel = 0;
G2L["waypoint_current_btn"].TextSize = 13;
G2L["waypoint_current_btn"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["waypoint_current_btn"].BackgroundColor3 = Color3.fromRGB(65, 65, 76);
G2L["waypoint_current_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_current_btn"].AnchorPoint = Vector2.new(0, 0);
G2L["waypoint_current_btn"].BackgroundTransparency = 0.06;
G2L["waypoint_current_btn"].Size = UDim2.new(0.19, -8, 0, 28);
G2L["waypoint_current_btn"].Position = UDim2.new(0.58, 4, 0, 6);
G2L["waypoint_current_btn"].Text = "Current";
G2L["waypoint_current_btn_corner"] = Instance.new("UICorner", G2L["waypoint_current_btn"]);
G2L["waypoint_current_btn_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_current_btn_stroke"] = Instance.new("UIStroke", G2L["waypoint_current_btn"]);
G2L["waypoint_current_btn_stroke"].Thickness = 1;
G2L["waypoint_current_btn_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["waypoint_current_btn_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["waypoint_set_btn"] = Instance.new("TextButton", G2L.ff);
G2L["waypoint_set_btn"].Name = "SetBtn";
G2L["waypoint_set_btn"].BorderSizePixel = 0;
G2L["waypoint_set_btn"].TextSize = 13;
G2L["waypoint_set_btn"].TextColor3 = Color3.fromRGB(185, 230, 193);
G2L["waypoint_set_btn"].BackgroundColor3 = Color3.fromRGB(36, 57, 42);
G2L["waypoint_set_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_set_btn"].AnchorPoint = Vector2.new(0, 0);
G2L["waypoint_set_btn"].BackgroundTransparency = 0.06;
G2L["waypoint_set_btn"].Size = UDim2.new(0.23, -12, 0, 28);
G2L["waypoint_set_btn"].Position = UDim2.new(0.77, 4, 0, 6);
G2L["waypoint_set_btn"].Text = "Set";
G2L["waypoint_set_btn_corner"] = Instance.new("UICorner", G2L["waypoint_set_btn"]);
G2L["waypoint_set_btn_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_set_btn_stroke"] = Instance.new("UIStroke", G2L["waypoint_set_btn"]);
G2L["waypoint_set_btn_stroke"].Thickness = 1;
G2L["waypoint_set_btn_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["waypoint_set_btn_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["105"] = Instance.new("ScrollingFrame", G2L.ff);
G2L["105"].BorderSizePixel = 0;
G2L["105"].Name = "List";
G2L["105"].AnchorPoint = Vector2.new(0.5, 0);
G2L["105"].Size = UDim2.new(1, -16, 1, -80);
G2L["105"].ScrollBarImageColor3 = Color3.fromRGB(106, 106, 116);
G2L["105"].Position = UDim2.new(0.5, -3, 0, 72);
G2L["105"].ScrollBarThickness = 0;
G2L["105"].ScrollBarImageTransparency = 1;
G2L["105"].BackgroundTransparency = 1;
G2L["106"] = Instance.new("UIListLayout", G2L["105"]);
G2L["106"].Padding = UDim.new(0, 3);
G2L["106"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["107"] = Instance.new("Frame", G2L["105"]);
G2L["107"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["107"].Size = UDim2.new(1, -4, 0, 34);
G2L["107"].Position = UDim2.new(0, 2, 0, 0);
G2L["107"].Name = "WP";
G2L["108"] = Instance.new("UICorner", G2L["107"]);
G2L["108"].CornerRadius = UDim.new(0,6);
G2L["109"] = Instance.new("TextButton", G2L["107"]);
G2L["109"].TextWrapped = true;
G2L["109"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["109"].TextScaled = false;
G2L["109"].TextSize = 12;
G2L["109"].TextColor3 = Color3.fromRGB(255, 255, 255);
G2L["109"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["109"].BackgroundTransparency = 1;
G2L["109"].Size = UDim2.new(0.38, -8, 1, 0);
G2L["109"].Text = "Loading Waypoint...";
G2L["109"].Name = "WP_Name";
G2L["10a"] = Instance.new("Frame", G2L["107"]);
G2L["10a"].AnchorPoint = Vector2.new(1, 0.5);
G2L["10a"].Size = UDim2.new(0.62, -8, 0, 26);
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
G2L["10c"].TextScaled = false;
G2L["10c"].TextSize = 11;
G2L["10c"].TextColor3 = Color3.fromRGB(183, 229, 191);
G2L["10c"].BackgroundColor3 = Color3.fromRGB(31, 49, 36);
G2L["10c"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["10c"].Size = UDim2.new(0.12, 0, 1, 0);
G2L["10c"].LayoutOrder = 1;
G2L["10c"].Text = "TP";
G2L["10c"].Name = "TPBtn";
G2L["10d"] = Instance.new("UICorner", G2L["10c"]);
G2L["10d"].CornerRadius = UDim.new(0,6);
G2L["waypoint_edit_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_edit_btn"].TextWrapped = true;
G2L["waypoint_edit_btn"].TextScaled = false;
G2L["waypoint_edit_btn"].TextSize = 11;
G2L["waypoint_edit_btn"].TextColor3 = Color3.fromRGB(241, 208, 166);
G2L["waypoint_edit_btn"].BackgroundColor3 = Color3.fromRGB(49, 40, 31);
G2L["waypoint_edit_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_edit_btn"].Size = UDim2.new(0.14, 0, 1, 0);
G2L["waypoint_edit_btn"].LayoutOrder = 2;
G2L["waypoint_edit_btn"].Text = "Edit";
G2L["waypoint_edit_btn"].Name = "EditBtn";
G2L["waypoint_edit_btn_corner"] = Instance.new("UICorner", G2L["waypoint_edit_btn"]);
G2L["waypoint_edit_btn_corner"].CornerRadius = UDim.new(0,6);
G2L["10e"] = Instance.new("TextButton", G2L["10a"]);
G2L["10e"].TextWrapped = true;
G2L["10e"].TextScaled = false;
G2L["10e"].TextSize = 11;
G2L["10e"].TextColor3 = Color3.fromRGB(177, 204, 241);
G2L["10e"].BackgroundColor3 = Color3.fromRGB(30, 41, 54);
G2L["10e"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["10e"].Size = UDim2.new(0.16, 0, 1, 0);
G2L["10e"].LayoutOrder = 5;
G2L["10e"].Text = "Copy";
G2L["10e"].Name = "CopyBtn";
G2L["10f"] = Instance.new("UICorner", G2L["10e"]);
G2L["10f"].CornerRadius = UDim.new(0,6);
G2L["waypoint_rename_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_rename_btn"].TextWrapped = true;
G2L["waypoint_rename_btn"].TextScaled = false;
G2L["waypoint_rename_btn"].TextSize = 11;
G2L["waypoint_rename_btn"].TextColor3 = Color3.fromRGB(212, 190, 244);
G2L["waypoint_rename_btn"].BackgroundColor3 = Color3.fromRGB(44, 37, 56);
G2L["waypoint_rename_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_rename_btn"].Size = UDim2.new(0.20, 0, 1, 0);
G2L["waypoint_rename_btn"].LayoutOrder = 3;
G2L["waypoint_rename_btn"].Text = "Rename";
G2L["waypoint_rename_btn"].Name = "RenameBtn";
G2L["waypoint_rename_btn_corner"] = Instance.new("UICorner", G2L["waypoint_rename_btn"]);
G2L["waypoint_rename_btn_corner"].CornerRadius = UDim.new(0,6);
G2L["waypoint_path_btn"] = Instance.new("TextButton", G2L["10a"]);
G2L["waypoint_path_btn"].TextWrapped = true;
G2L["waypoint_path_btn"].TextScaled = false;
G2L["waypoint_path_btn"].TextSize = 11;
G2L["waypoint_path_btn"].TextColor3 = Color3.fromRGB(180, 207, 236);
G2L["waypoint_path_btn"].BackgroundColor3 = Color3.fromRGB(31, 40, 53);
G2L["waypoint_path_btn"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["waypoint_path_btn"].Size = UDim2.new(0.14, 0, 1, 0);
G2L["waypoint_path_btn"].LayoutOrder = 4;
G2L["waypoint_path_btn"].Text = "Path";
G2L["waypoint_path_btn"].Name = "PathBtn";
G2L["waypoint_path_btn_corner"] = Instance.new("UICorner", G2L["waypoint_path_btn"]);
G2L["waypoint_path_btn_corner"].CornerRadius = UDim.new(0,6);
G2L["110"] = Instance.new("TextButton", G2L["10a"]);
G2L["110"].TextWrapped = true;
G2L["110"].TextScaled = false;
G2L["110"].TextSize = 11;
G2L["110"].TextColor3 = Color3.fromRGB(250, 190, 199);
G2L["110"].BackgroundColor3 = Color3.fromRGB(55, 31, 38);
G2L["110"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["110"].Size = UDim2.new(0.12, 0, 1, 0);
G2L["110"].LayoutOrder = 6;
G2L["110"].Text = "Del";
G2L["110"].Name = "DelBtn";
G2L["111"] = Instance.new("UICorner", G2L["110"]);
G2L["111"].CornerRadius = UDim.new(0,6);
G2L["112"] = Instance.new("Frame", G2L["1"]);
G2L["112"].BorderSizePixel = 0;
G2L["112"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["112"].Size = UDim2.new(0, 530, 0, 365);
G2L["112"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["112"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["112"].Name = "binders";
G2L["112"].Visible = false;
G2L["112"].BackgroundTransparency = 0.02;
G2L["112"].ClipsDescendants = true;
G2L["bind_bg"] = Instance.new("ImageLabel", G2L["112"]);
G2L["bind_bg"].Name = "NAWindowBackground";
G2L["bind_bg"].BackgroundTransparency = 1;
G2L["bind_bg"].BorderSizePixel = 0;
G2L["bind_bg"].Position = UDim2.fromScale(0, 0);
G2L["bind_bg"].Size = UDim2.fromScale(1, 1);
G2L["bind_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["bind_bg"].ImageTransparency = 0;
G2L["bind_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["bind_bg"].ZIndex = 0;
G2L["bind_bg"].Visible = false;
G2L["bind_bg"].Active = false;
G2L["bind_bg"].Selectable = false;
G2L["bind_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["bind_bg_edge"] = Instance.new("UICorner", G2L["bind_bg"]);
G2L["bind_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["bind_bg_dim"] = Instance.new("Frame", G2L["bind_bg"]);
G2L["bind_bg_dim"].Name = "NAWindowShade";
G2L["bind_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["bind_bg_dim"].BackgroundTransparency = 1;
G2L["bind_bg_dim"].BorderSizePixel = 0;
G2L["bind_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["bind_bg_dim"].ZIndex = 0;
G2L["bind_bg_dim"].Active = false;
G2L["bind_bg_dim"].Selectable = false;
G2L["bind_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["bind_bg_dim_edge"] = Instance.new("UICorner", G2L["bind_bg_dim"]);
G2L["bind_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["113"] = Instance.new("Frame", G2L["112"]);
G2L["113"].BorderSizePixel = 0;
G2L["113"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["113"].AnchorPoint = Vector2.new(0.5, 1);
G2L["113"].ClipsDescendants = true;
G2L["113"].Size = UDim2.new(1, -12, 1, -48);
G2L["113"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["113"].Name = "Container";
G2L["113"].BackgroundTransparency = 0;
G2L["114"] = Instance.new("ScrollingFrame", G2L["113"]);
G2L["114"].BorderSizePixel = 0;
G2L["114"].Name = "List";
G2L["114"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["114"].Size = UDim2.new(1, -12, 1, -12);
G2L["114"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["114"].Position = UDim2.new(0, 6, 0, 6);
G2L["114"].ScrollBarThickness = 0;
G2L["114"].ScrollBarImageTransparency = 1;
G2L["114"].BackgroundTransparency = 1;
G2L["115"] = Instance.new("UIListLayout", G2L["114"]);
G2L["115"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["115"].Padding = UDim.new(0, 5);
G2L["115"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["116"] = Instance.new("UICorner", G2L["113"]);
G2L["116"].CornerRadius = UDim.new(0,6);
G2L["117"] = Instance.new("UIGradient", G2L["113"]);
G2L["117"].Rotation = 90;
G2L["117"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["118"] = Instance.new("Frame", G2L["112"]);
G2L["118"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["118"].Size = UDim2.new(1, 0, 0, 36);
G2L["118"].Name = "Topbar";
G2L["binders_header_accent"] = Instance.new("Frame", G2L["118"]);
G2L["binders_header_accent"].Name = "HeaderAccent";
G2L["binders_header_accent"].BorderSizePixel = 0;
G2L["binders_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["binders_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["binders_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["binders_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["binders_header_accent_corner"] = Instance.new("UICorner", G2L["binders_header_accent"]);
G2L["binders_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["binders_header_divider"] = Instance.new("Frame", G2L["118"]);
G2L["binders_header_divider"].Name = "HeaderDivider";
G2L["binders_header_divider"].BorderSizePixel = 0;
G2L["binders_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["binders_header_divider"].BackgroundTransparency = 0.4;
G2L["binders_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["binders_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["118"].BackgroundTransparency = 0;
G2L["binders_topbar_gradient"] = Instance.new("UIGradient", G2L["118"]);
G2L["binders_topbar_gradient"].Name = "TopbarGradient";
G2L["binders_topbar_gradient"].Rotation = 90;
G2L["binders_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["119"] = Instance.new("TextButton", G2L["118"]);
G2L["119"].BorderSizePixel = 0;
G2L["119"].TextSize = 14;
G2L["119"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["119"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["119"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["119"].AnchorPoint = Vector2.new(1, 0.5);
G2L["119"].BackgroundTransparency = 1;
G2L["119"].Size = UDim2.new(0,29,0,29);
G2L["119"].Text = "x";
G2L["119"].Name = "Exit";
G2L["119"].Position = UDim2.new(1,-4,0.5,0);
G2L["11a"] = Instance.new("UICorner", G2L["119"]);
G2L["11a"].CornerRadius = UDim.new(0,6);
G2L["11b"] = Instance.new("UIStroke", G2L["119"]);
G2L["11b"].Thickness = 1;
G2L["11b"].Color = Color3.fromRGB(100,111,131);
G2L["11b"].Transparency = 0.38;
G2L["11b"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["11b"].Name = "UIStroker";
G2L["11c"] = Instance.new("TextButton", G2L["118"]);
G2L["11c"].BorderSizePixel = 0;
G2L["11c"].TextSize = 14;
G2L["11c"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["11c"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["11c"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["11c"].AnchorPoint = Vector2.new(1, 0.5);
G2L["11c"].BackgroundTransparency = 1;
G2L["11c"].Size = UDim2.new(0,29,0,29);
G2L["11c"].Text = "minus";
G2L["11c"].Name = "Minimize";
G2L["11c"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["11d"] = Instance.new("UICorner", G2L["11c"]);
G2L["11d"].CornerRadius = UDim.new(0,6);
G2L["11e"] = Instance.new("UIStroke", G2L["11c"]);
G2L["11e"].Thickness = 1;
G2L["11e"].Color = Color3.fromRGB(100,111,131);
G2L["11e"].Transparency = 0.38;
G2L["11e"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["11e"].Name = "UIStroker";
G2L["binders_maximize"] = Instance.new("TextButton", G2L["118"]);
G2L["binders_maximize"].BorderSizePixel = 0;
G2L["binders_maximize"].TextSize = 14;
G2L["binders_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["binders_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["binders_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["binders_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["binders_maximize"].BackgroundTransparency = 1;
G2L["binders_maximize"].Size = UDim2.new(0,29,0,29);
G2L["binders_maximize"].Text = "square-corner-line";
G2L["binders_maximize"].Name = "Maximize";
G2L["binders_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["binders_maximize_corner"] = Instance.new("UICorner", G2L["binders_maximize"]);
G2L["binders_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["binders_maximize_stroke"] = Instance.new("UIStroke", G2L["binders_maximize"]);
G2L["binders_maximize_stroke"].Thickness = 1;
G2L["binders_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["binders_maximize_stroke"].Transparency = 0.38;
G2L["binders_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["binders_maximize_stroke"].Name = "UIStroker";
G2L["11f"] = Instance.new("TextLabel", G2L["118"]);
G2L["11f"].TextWrapped = false;
G2L["11f"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["11f"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["11f"].BorderSizePixel = 0;
G2L["11f"].TextSize = 15;
G2L["11f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["11f"].FontFace = fontMed;
G2L["11f"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["11f"].BackgroundTransparency = 1;
G2L["11f"].AnchorPoint = Vector2.new(0, 0.5);
G2L["11f"].Size = UDim2.new(1,-150,1,0);
G2L["11f"].Text = "Event Binding";
G2L["11f"].Name = "Title";
G2L["11f"].Position = UDim2.new(0,43,0.5,0);
G2L["120"] = Instance.new("UICorner", G2L["118"]);
G2L["120"].CornerRadius = UDim.new(0,0);
G2L["121"] = Instance.new("UIStroke", G2L["118"]);
G2L["121"].Thickness = 1;
G2L["121"].Color = Color3.fromRGB(100,111,131);
G2L["121"].Transparency = 0.38;
G2L["121"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["121"].Name = "UIStroker";
G2L["122"] = Instance.new("UICorner", G2L["112"]);
G2L["122"].CornerRadius = UDim.new(0,6);
G2L["123"] = Instance.new("UIGradient", G2L["112"]);
G2L["123"].Rotation = 90;
G2L["123"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["124"] = Instance.new("UIStroke", G2L["112"]);
G2L["124"].Thickness = 1;
G2L["124"].Color = Color3.fromRGB(100,111,131);
G2L["124"].Transparency = 0.38;
G2L["124"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["124"].Name = "UIStroker";
G2L["125"] = Instance.new("Frame", G2L["86"]);
G2L["125"].BorderSizePixel = 0;
G2L["125"].BackgroundColor3 = Color3.fromRGB(25, 26, 34);
G2L["125"].Size = UDim2.new(1, -12, 0, 32);
G2L["125"].Name = "Dropdown";
G2L["126"] = Instance.new("UICorner", G2L["125"]);
G2L["126"].CornerRadius = UDim.new(0,0);
G2L["127"] = Instance.new("TextLabel", G2L["125"]);
G2L["127"].TextWrapped = true;
G2L["127"].BorderSizePixel = 0;
G2L["127"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["127"].TextScaled = true;
G2L["127"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["127"].FontFace = fontMed;
G2L["127"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["127"].BackgroundTransparency = 1;
G2L["127"].AnchorPoint = Vector2.new(0, 0.5);
G2L["127"].Size = UDim2.new(0, 150, 0, 16);
G2L["127"].Text = "Dropdown";
G2L["127"].Name = "Title";
G2L["127"].Position = UDim2.new(0, 15, 0, 16);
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
G2L["129"].Position = UDim2.new(1, -40, 0, 16);
G2L["12a"] = Instance.new("ImageButton", G2L["125"]);
G2L["12a"].BorderSizePixel = 0;
G2L["12a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["12a"].AnchorPoint = Vector2.new(1, 0.5);
G2L["12a"].BackgroundTransparency = 1;
G2L["12a"].Size = UDim2.new(0, 24, 0, 24);
G2L["12a"].Image = sheet or "rbxasset://textures/DevConsole/ArrowDown.png";
G2L["12a"].ImageColor3 = Color3.fromRGB(150, 150, 150);
G2L["12a"].ImageRectOffset = sheet and Vector2.new(564, 284) or Vector2.zero;
G2L["12a"].ImageRectSize = sheet and Vector2.new(36, 36) or Vector2.zero;
G2L["12a"].Name = "Toggle";
G2L["12a"]:SetAttribute("NAIcon", "chevron-down");
G2L["12a"].Position = UDim2.new(1, -12, 0, 16);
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
G2L["12c"].Position = UDim2.new(0, 5, 0, 34);
G2L["12c"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["12c"].ScrollBarThickness = 3;
G2L["12c"].Visible = false;
G2L["12c"].BackgroundTransparency = 1;
G2L["12d"] = Instance.new("UIListLayout", G2L["12c"]);
G2L["12d"].HorizontalAlignment = Enum.HorizontalAlignment.Center;
G2L["12d"].Padding = UDim.new(0, 3);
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
G2L["130"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["130"].Size = UDim2.new(1, -8, 0, 28);
G2L["130"].Visible = false;
G2L["130"].Name = "Template";
G2L["131"] = Instance.new("UICorner", G2L["130"]);
G2L["131"].CornerRadius = UDim.new(0,6);
G2L["133"] = Instance.new("TextLabel", G2L["130"]);
G2L["133"].TextWrapped = true;
G2L["133"].BorderSizePixel = 0;
G2L["133"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["133"].TextScaled = true;
G2L["133"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["133"].FontFace = fontMed;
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
G2L["executor_frame"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["executor_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["executor_frame"].Size = UDim2.new(0, 850, 0, 495);
G2L["executor_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["executor_frame"].Name = "Executor";
G2L["executor_frame"].Visible = false;
G2L["executor_frame"].BackgroundTransparency = 0.02;
G2L["executor_frame"].ClipsDescendants = true;
G2L["exec_bg"] = Instance.new("ImageLabel", G2L["executor_frame"]);
G2L["exec_bg"].Name = "NAWindowBackground";
G2L["exec_bg"].BackgroundTransparency = 1;
G2L["exec_bg"].BorderSizePixel = 0;
G2L["exec_bg"].Position = UDim2.fromScale(0, 0);
G2L["exec_bg"].Size = UDim2.fromScale(1, 1);
G2L["exec_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["exec_bg"].ImageTransparency = 0;
G2L["exec_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["exec_bg"].ZIndex = 0;
G2L["exec_bg"].Visible = false;
G2L["exec_bg"].Active = false;
G2L["exec_bg"].Selectable = false;
G2L["exec_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["exec_bg_edge"] = Instance.new("UICorner", G2L["exec_bg"]);
G2L["exec_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["exec_bg_dim"] = Instance.new("Frame", G2L["exec_bg"]);
G2L["exec_bg_dim"].Name = "NAWindowShade";
G2L["exec_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["exec_bg_dim"].BackgroundTransparency = 1;
G2L["exec_bg_dim"].BorderSizePixel = 0;
G2L["exec_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["exec_bg_dim"].ZIndex = 0;
G2L["exec_bg_dim"].Active = false;
G2L["exec_bg_dim"].Selectable = false;
G2L["exec_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["exec_bg_dim_edge"] = Instance.new("UICorner", G2L["exec_bg_dim"]);
G2L["exec_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["executor_container"] = Instance.new("Frame", G2L["executor_frame"]);
G2L["executor_container"].BorderSizePixel = 0;
G2L["executor_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["executor_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["executor_container"].ClipsDescendants = true;
G2L["executor_container"].Size = UDim2.new(1, -12, 1, -48);
G2L["executor_container"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["executor_container"].Name = "Container";
G2L["executor_container"].BackgroundTransparency = 0;
G2L["executor_container_corner"] = Instance.new("UICorner", G2L["executor_container"]);
G2L["executor_container_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_container_gradient"] = Instance.new("UIGradient", G2L["executor_container"]);
G2L["executor_container_gradient"].Rotation = 90;
G2L["executor_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["executor_topbar"] = Instance.new("Frame", G2L["executor_frame"]);
G2L["executor_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["executor_topbar"].Size = UDim2.new(1, 0, 0, 36);
G2L["executor_topbar"].Name = "Topbar";
G2L["executor_header_accent"] = Instance.new("Frame", G2L["executor_topbar"]);
G2L["executor_header_accent"].Name = "HeaderAccent";
G2L["executor_header_accent"].BorderSizePixel = 0;
G2L["executor_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["executor_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["executor_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["executor_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["executor_header_accent_corner"] = Instance.new("UICorner", G2L["executor_header_accent"]);
G2L["executor_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["executor_header_divider"] = Instance.new("Frame", G2L["executor_topbar"]);
G2L["executor_header_divider"].Name = "HeaderDivider";
G2L["executor_header_divider"].BorderSizePixel = 0;
G2L["executor_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["executor_header_divider"].BackgroundTransparency = 0.4;
G2L["executor_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["executor_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["executor_topbar"].BackgroundTransparency = 0;
G2L["executor_topbar_gradient"] = Instance.new("UIGradient", G2L["executor_topbar"]);
G2L["executor_topbar_gradient"].Name = "TopbarGradient";
G2L["executor_topbar_gradient"].Rotation = 90;
G2L["executor_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["executor_exit"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_exit"].BorderSizePixel = 0;
G2L["executor_exit"].TextSize = 14;
G2L["executor_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["executor_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["executor_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_exit"].BackgroundTransparency = 1;
G2L["executor_exit"].Size = UDim2.new(0,29,0,29);
G2L["executor_exit"].Text = "x";
G2L["executor_exit"].Name = "Exit";
G2L["executor_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["executor_exit_corner"] = Instance.new("UICorner", G2L["executor_exit"]);
G2L["executor_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_exit_stroke"] = Instance.new("UIStroke", G2L["executor_exit"]);
G2L["executor_exit_stroke"].Thickness = 1;
G2L["executor_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["executor_exit_stroke"].Transparency = 0.38;
G2L["executor_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_exit_stroke"].Name = "UIStroker";
G2L["executor_minimize"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_minimize"].BorderSizePixel = 0;
G2L["executor_minimize"].TextSize = 14;
G2L["executor_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["executor_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["executor_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_minimize"].BackgroundTransparency = 1;
G2L["executor_minimize"].Size = UDim2.new(0,29,0,29);
G2L["executor_minimize"].Text = "minus";
G2L["executor_minimize"].Name = "Minimize";
G2L["executor_minimize"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["executor_minimize_corner"] = Instance.new("UICorner", G2L["executor_minimize"]);
G2L["executor_minimize_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_minimize_stroke"] = Instance.new("UIStroke", G2L["executor_minimize"]);
G2L["executor_minimize_stroke"].Thickness = 1;
G2L["executor_minimize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["executor_minimize_stroke"].Transparency = 0.38;
G2L["executor_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_minimize_stroke"].Name = "UIStroker";
G2L["executor_maximize"] = Instance.new("TextButton", G2L["executor_topbar"]);
G2L["executor_maximize"].BorderSizePixel = 0;
G2L["executor_maximize"].TextSize = 14;
G2L["executor_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["executor_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["executor_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["executor_maximize"].BackgroundTransparency = 1;
G2L["executor_maximize"].Size = UDim2.new(0,29,0,29);
G2L["executor_maximize"].Text = "square-corner-line";
G2L["executor_maximize"].Name = "Maximize";
G2L["executor_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["executor_maximize_corner"] = Instance.new("UICorner", G2L["executor_maximize"]);
G2L["executor_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_maximize_stroke"] = Instance.new("UIStroke", G2L["executor_maximize"]);
G2L["executor_maximize_stroke"].Thickness = 1;
G2L["executor_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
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
G2L["executor_settings"].BackgroundTransparency = 0.06;
G2L["executor_settings"].Size = UDim2.new(0, 24, 0, 24);
G2L["executor_settings"].Text = "gear";
G2L["executor_settings"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["executor_settings"].Name = "Settings";
G2L["executor_settings"].Position = UDim2.new(1, -112, 0.5, 0);
G2L["executor_settings_corner"] = Instance.new("UICorner", G2L["executor_settings"]);
G2L["executor_settings_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_settings_stroke"] = Instance.new("UIStroke", G2L["executor_settings"]);
G2L["executor_settings_stroke"].Thickness = 1;
G2L["executor_settings_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["executor_settings_stroke"].Transparency = 0.38;
G2L["executor_settings_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_settings_stroke"].Name = "UIStroker";
G2L["executor_title"] = Instance.new("TextLabel", G2L["executor_topbar"]);
G2L["executor_title"].TextWrapped = false;
G2L["executor_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["executor_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["executor_title"].BorderSizePixel = 0;
G2L["executor_title"].TextSize = 15;
G2L["executor_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["executor_title"].FontFace = fontMed;
G2L["executor_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["executor_title"].BackgroundTransparency = 1;
G2L["executor_title"].AnchorPoint = Vector2.new(0, 0.5);
G2L["executor_title"].Size = UDim2.new(1,-189,1,0);
G2L["executor_title"].Text = "Executor";
G2L["executor_title"].Name = "Title";
G2L["executor_title"].Position = UDim2.new(0,43,0.5,0);
G2L["executor_corner"] = Instance.new("UICorner", G2L["executor_topbar"]);
G2L["executor_corner"].CornerRadius = UDim.new(0,0);
G2L["executor_stroke"] = Instance.new("UIStroke", G2L["executor_frame"]);
G2L["executor_stroke"].Thickness = 1;
G2L["executor_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["executor_stroke"].Transparency = 0.38;
G2L["executor_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["executor_stroke"].Name = "UIStroker";
G2L["executor_frame_corner"] = Instance.new("UICorner", G2L["executor_frame"]);
G2L["executor_frame_corner"].CornerRadius = UDim.new(0,6);
G2L["executor_frame_gradient"] = Instance.new("UIGradient", G2L["executor_frame"]);
G2L["executor_frame_gradient"].Rotation = 90;
G2L["executor_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["command_keybinds_frame"] = Instance.new("Frame", G2L["1"]);
G2L["command_keybinds_frame"].Visible = false;
G2L["command_keybinds_frame"].BorderSizePixel = 0;
G2L["command_keybinds_frame"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["command_keybinds_frame"].Size = UDim2.new(0, 600, 0, 420);
G2L["command_keybinds_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["command_keybinds_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["command_keybinds_frame"].Name = "CommandKeybinds";
G2L["command_keybinds_frame"].BackgroundTransparency = 0.02;
G2L["command_keybinds_frame"].ClipsDescendants = true;
G2L["keys_bg"] = Instance.new("ImageLabel", G2L["command_keybinds_frame"]);
G2L["keys_bg"].Name = "NAWindowBackground";
G2L["keys_bg"].BackgroundTransparency = 1;
G2L["keys_bg"].BorderSizePixel = 0;
G2L["keys_bg"].Position = UDim2.fromScale(0, 0);
G2L["keys_bg"].Size = UDim2.fromScale(1, 1);
G2L["keys_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["keys_bg"].ImageTransparency = 0;
G2L["keys_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["keys_bg"].ZIndex = 0;
G2L["keys_bg"].Visible = false;
G2L["keys_bg"].Active = false;
G2L["keys_bg"].Selectable = false;
G2L["keys_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["keys_bg_edge"] = Instance.new("UICorner", G2L["keys_bg"]);
G2L["keys_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["keys_bg_dim"] = Instance.new("Frame", G2L["keys_bg"]);
G2L["keys_bg_dim"].Name = "NAWindowShade";
G2L["keys_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["keys_bg_dim"].BackgroundTransparency = 1;
G2L["keys_bg_dim"].BorderSizePixel = 0;
G2L["keys_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["keys_bg_dim"].ZIndex = 0;
G2L["keys_bg_dim"].Active = false;
G2L["keys_bg_dim"].Selectable = false;
G2L["keys_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["keys_bg_dim_edge"] = Instance.new("UICorner", G2L["keys_bg_dim"]);
G2L["keys_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_container"] = Instance.new("Frame", G2L["command_keybinds_frame"]);
G2L["command_keybinds_container"].BorderSizePixel = 0;
G2L["command_keybinds_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["command_keybinds_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["command_keybinds_container"].ClipsDescendants = true;
G2L["command_keybinds_container"].Size = UDim2.new(1, -12, 1, -48);
G2L["command_keybinds_container"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["command_keybinds_container"].Name = "Container";
G2L["command_keybinds_container"].BackgroundTransparency = 0;
G2L["command_keybinds_container_corner"] = Instance.new("UICorner", G2L["command_keybinds_container"]);
G2L["command_keybinds_container_corner"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_container_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_container"]);
G2L["command_keybinds_container_gradient"].Rotation = 90;
G2L["command_keybinds_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["command_keybinds_topbar"] = Instance.new("Frame", G2L["command_keybinds_frame"]);
G2L["command_keybinds_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["command_keybinds_topbar"].Size = UDim2.new(1, 0, 0, 36);
G2L["command_keybinds_topbar"].Name = "Topbar";
G2L["keybinds_header_accent"] = Instance.new("Frame", G2L["command_keybinds_topbar"]);
G2L["keybinds_header_accent"].Name = "HeaderAccent";
G2L["keybinds_header_accent"].BorderSizePixel = 0;
G2L["keybinds_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["keybinds_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["keybinds_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["keybinds_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["keybinds_header_accent_corner"] = Instance.new("UICorner", G2L["keybinds_header_accent"]);
G2L["keybinds_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["keybinds_header_divider"] = Instance.new("Frame", G2L["command_keybinds_topbar"]);
G2L["keybinds_header_divider"].Name = "HeaderDivider";
G2L["keybinds_header_divider"].BorderSizePixel = 0;
G2L["keybinds_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["keybinds_header_divider"].BackgroundTransparency = 0.4;
G2L["keybinds_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["keybinds_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["command_keybinds_topbar"].BackgroundTransparency = 0;
G2L["command_keybinds_topbar_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_gradient"].Name = "TopbarGradient";
G2L["command_keybinds_topbar_gradient"].Rotation = 90;
G2L["command_keybinds_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["command_keybinds_exit"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_exit"].BorderSizePixel = 0;
G2L["command_keybinds_exit"].TextSize = 14;
G2L["command_keybinds_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["command_keybinds_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["command_keybinds_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_exit"].BackgroundTransparency = 1;
G2L["command_keybinds_exit"].Size = UDim2.new(0,29,0,29);
G2L["command_keybinds_exit"].Text = "x";
G2L["command_keybinds_exit"].Name = "Exit";
G2L["command_keybinds_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["command_keybinds_exit_corner"] = Instance.new("UICorner", G2L["command_keybinds_exit"]);
G2L["command_keybinds_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_exit_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_exit"]);
G2L["command_keybinds_exit_stroke"].Thickness = 1;
G2L["command_keybinds_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["command_keybinds_exit_stroke"].Transparency = 0.38;
G2L["command_keybinds_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_minimize"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_minimize"].BorderSizePixel = 0;
G2L["command_keybinds_minimize"].TextSize = 14;
G2L["command_keybinds_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["command_keybinds_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["command_keybinds_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_minimize"].BackgroundTransparency = 1;
G2L["command_keybinds_minimize"].Size = UDim2.new(0,29,0,29);
G2L["command_keybinds_minimize"].Text = "minus";
G2L["command_keybinds_minimize"].Name = "Minimize";
G2L["command_keybinds_minimize"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["command_keybinds_minimize_corner"] = Instance.new("UICorner", G2L["command_keybinds_minimize"]);
G2L["command_keybinds_minimize_corner"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_minimize_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_minimize"]);
G2L["command_keybinds_minimize_stroke"].Thickness = 1;
G2L["command_keybinds_minimize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["command_keybinds_minimize_stroke"].Transparency = 0.38;
G2L["command_keybinds_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_maximize"] = Instance.new("TextButton", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_maximize"].BorderSizePixel = 0;
G2L["command_keybinds_maximize"].TextSize = 14;
G2L["command_keybinds_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["command_keybinds_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["command_keybinds_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["command_keybinds_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["command_keybinds_maximize"].BackgroundTransparency = 1;
G2L["command_keybinds_maximize"].Size = UDim2.new(0,29,0,29);
G2L["command_keybinds_maximize"].Text = "square-corner-line";
G2L["command_keybinds_maximize"].Name = "Maximize";
G2L["command_keybinds_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["command_keybinds_maximize_corner"] = Instance.new("UICorner", G2L["command_keybinds_maximize"]);
G2L["command_keybinds_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_maximize_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_maximize"]);
G2L["command_keybinds_maximize_stroke"].Thickness = 1;
G2L["command_keybinds_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["command_keybinds_maximize_stroke"].Transparency = 0.38;
G2L["command_keybinds_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_maximize_stroke"].Name = "UIStroker";
G2L["command_keybinds_title"] = Instance.new("TextLabel", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_title"].TextWrapped = false;
G2L["command_keybinds_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["command_keybinds_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["command_keybinds_title"].BorderSizePixel = 0;
G2L["command_keybinds_title"].TextSize = 15;
G2L["command_keybinds_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["command_keybinds_title"].FontFace = fontMed;
G2L["command_keybinds_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["command_keybinds_title"].BackgroundTransparency = 1;
G2L["command_keybinds_title"].AnchorPoint = Vector2.new(0, 0.5);
G2L["command_keybinds_title"].Size = UDim2.new(1,-150,1,0);
G2L["command_keybinds_title"].Text = "Command Keybinds";
G2L["command_keybinds_title"].Name = "Title";
G2L["command_keybinds_title"].Position = UDim2.new(0,43,0.5,0);
G2L["command_keybinds_topbar_corner"] = Instance.new("UICorner", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_corner"].CornerRadius = UDim.new(0,0);
G2L["command_keybinds_topbar_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_topbar"]);
G2L["command_keybinds_topbar_stroke"].Thickness = 1;
G2L["command_keybinds_topbar_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["command_keybinds_topbar_stroke"].Transparency = 0.38;
G2L["command_keybinds_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["command_keybinds_frame_corner"] = Instance.new("UICorner", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_corner"].CornerRadius = UDim.new(0,6);
G2L["command_keybinds_frame_gradient"] = Instance.new("UIGradient", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_gradient"].Rotation = 90;
G2L["command_keybinds_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["command_keybinds_frame_stroke"] = Instance.new("UIStroke", G2L["command_keybinds_frame"]);
G2L["command_keybinds_frame_stroke"].Thickness = 1;
G2L["command_keybinds_frame_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["command_keybinds_frame_stroke"].Transparency = 0.38;
G2L["command_keybinds_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;

G2L["notepad_frame"] = Instance.new("Frame", G2L["1"]);
G2L["notepad_frame"].Visible = false;
G2L["notepad_frame"].BorderSizePixel = 0;
G2L["notepad_frame"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["notepad_frame"].Size = UDim2.new(0, 690, 0, 425);
G2L["notepad_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["notepad_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["notepad_frame"].Name = "Notepad";
G2L["notepad_frame"].BackgroundTransparency = 0.02;
G2L["notepad_frame"].ClipsDescendants = true;
G2L["note_bg"] = Instance.new("ImageLabel", G2L["notepad_frame"]);
G2L["note_bg"].Name = "NAWindowBackground";
G2L["note_bg"].BackgroundTransparency = 1;
G2L["note_bg"].BorderSizePixel = 0;
G2L["note_bg"].Position = UDim2.fromScale(0, 0);
G2L["note_bg"].Size = UDim2.fromScale(1, 1);
G2L["note_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["note_bg"].ImageTransparency = 0;
G2L["note_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["note_bg"].ZIndex = 0;
G2L["note_bg"].Visible = false;
G2L["note_bg"].Active = false;
G2L["note_bg"].Selectable = false;
G2L["note_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["note_bg_edge"] = Instance.new("UICorner", G2L["note_bg"]);
G2L["note_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["note_bg_dim"] = Instance.new("Frame", G2L["note_bg"]);
G2L["note_bg_dim"].Name = "NAWindowShade";
G2L["note_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["note_bg_dim"].BackgroundTransparency = 1;
G2L["note_bg_dim"].BorderSizePixel = 0;
G2L["note_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["note_bg_dim"].ZIndex = 0;
G2L["note_bg_dim"].Active = false;
G2L["note_bg_dim"].Selectable = false;
G2L["note_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["note_bg_dim_edge"] = Instance.new("UICorner", G2L["note_bg_dim"]);
G2L["note_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["notepad_container"] = Instance.new("Frame", G2L["notepad_frame"]);
G2L["notepad_container"].BorderSizePixel = 0;
G2L["notepad_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["notepad_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["notepad_container"].ClipsDescendants = true;
G2L["notepad_container"].Size = UDim2.new(1, -12, 1, -48);
G2L["notepad_container"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["notepad_container"].Name = "Container";
G2L["notepad_container"].BackgroundTransparency = 0;
G2L["notepad_container_corner"] = Instance.new("UICorner", G2L["notepad_container"]);
G2L["notepad_container_corner"].CornerRadius = UDim.new(0,6);
G2L["notepad_container_gradient"] = Instance.new("UIGradient", G2L["notepad_container"]);
G2L["notepad_container_gradient"].Rotation = 90;
G2L["notepad_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["notepad_topbar"] = Instance.new("Frame", G2L["notepad_frame"]);
G2L["notepad_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["notepad_topbar"].Size = UDim2.new(1, 0, 0, 36);
G2L["notepad_topbar"].Name = "Topbar";
G2L["notepad_header_accent"] = Instance.new("Frame", G2L["notepad_topbar"]);
G2L["notepad_header_accent"].Name = "HeaderAccent";
G2L["notepad_header_accent"].BorderSizePixel = 0;
G2L["notepad_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["notepad_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["notepad_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["notepad_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["notepad_header_accent_corner"] = Instance.new("UICorner", G2L["notepad_header_accent"]);
G2L["notepad_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["notepad_header_divider"] = Instance.new("Frame", G2L["notepad_topbar"]);
G2L["notepad_header_divider"].Name = "HeaderDivider";
G2L["notepad_header_divider"].BorderSizePixel = 0;
G2L["notepad_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["notepad_header_divider"].BackgroundTransparency = 0.4;
G2L["notepad_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["notepad_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["notepad_topbar"].BackgroundTransparency = 0;
G2L["notepad_topbar_gradient"] = Instance.new("UIGradient", G2L["notepad_topbar"]);
G2L["notepad_topbar_gradient"].Name = "TopbarGradient";
G2L["notepad_topbar_gradient"].Rotation = 90;
G2L["notepad_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["notepad_exit"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_exit"].BorderSizePixel = 0;
G2L["notepad_exit"].TextSize = 14;
G2L["notepad_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["notepad_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["notepad_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_exit"].BackgroundTransparency = 1;
G2L["notepad_exit"].Size = UDim2.new(0,29,0,29);
G2L["notepad_exit"].Text = "x";
G2L["notepad_exit"].Name = "Exit";
G2L["notepad_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["notepad_exit_corner"] = Instance.new("UICorner", G2L["notepad_exit"]);
G2L["notepad_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["notepad_exit_stroke"] = Instance.new("UIStroke", G2L["notepad_exit"]);
G2L["notepad_exit_stroke"].Thickness = 1;
G2L["notepad_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["notepad_exit_stroke"].Transparency = 0.38;
G2L["notepad_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_minimize"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_minimize"].BorderSizePixel = 0;
G2L["notepad_minimize"].TextSize = 14;
G2L["notepad_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["notepad_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["notepad_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_minimize"].BackgroundTransparency = 1;
G2L["notepad_minimize"].Size = UDim2.new(0,29,0,29);
G2L["notepad_minimize"].Text = "minus";
G2L["notepad_minimize"].Name = "Minimize";
G2L["notepad_minimize"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["notepad_minimize_corner"] = Instance.new("UICorner", G2L["notepad_minimize"]);
G2L["notepad_minimize_corner"].CornerRadius = UDim.new(0,6);
G2L["notepad_minimize_stroke"] = Instance.new("UIStroke", G2L["notepad_minimize"]);
G2L["notepad_minimize_stroke"].Thickness = 1;
G2L["notepad_minimize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["notepad_minimize_stroke"].Transparency = 0.38;
G2L["notepad_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_maximize"] = Instance.new("TextButton", G2L["notepad_topbar"]);
G2L["notepad_maximize"].BorderSizePixel = 0;
G2L["notepad_maximize"].TextSize = 14;
G2L["notepad_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["notepad_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["notepad_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["notepad_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["notepad_maximize"].BackgroundTransparency = 1;
G2L["notepad_maximize"].Size = UDim2.new(0,29,0,29);
G2L["notepad_maximize"].Text = "square-corner-line";
G2L["notepad_maximize"].Name = "Maximize";
G2L["notepad_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["notepad_maximize_corner"] = Instance.new("UICorner", G2L["notepad_maximize"]);
G2L["notepad_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["notepad_maximize_stroke"] = Instance.new("UIStroke", G2L["notepad_maximize"]);
G2L["notepad_maximize_stroke"].Thickness = 1;
G2L["notepad_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["notepad_maximize_stroke"].Transparency = 0.38;
G2L["notepad_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_maximize_stroke"].Name = "UIStroker";
G2L["notepad_title"] = Instance.new("TextLabel", G2L["notepad_topbar"]);
G2L["notepad_title"].TextWrapped = false;
G2L["notepad_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["notepad_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["notepad_title"].BorderSizePixel = 0;
G2L["notepad_title"].TextSize = 15;
G2L["notepad_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["notepad_title"].FontFace = fontMed;
G2L["notepad_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["notepad_title"].BackgroundTransparency = 1;
G2L["notepad_title"].AnchorPoint = Vector2.new(0, 0.5);
G2L["notepad_title"].Size = UDim2.new(1,-150,1,0);
G2L["notepad_title"].Text = "Notepad";
G2L["notepad_title"].Name = "Title";
G2L["notepad_title"].Position = UDim2.new(0,43,0.5,0);
G2L["notepad_topbar_corner"] = Instance.new("UICorner", G2L["notepad_topbar"]);
G2L["notepad_topbar_corner"].CornerRadius = UDim.new(0,0);
G2L["notepad_topbar_stroke"] = Instance.new("UIStroke", G2L["notepad_topbar"]);
G2L["notepad_topbar_stroke"].Thickness = 1;
G2L["notepad_topbar_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["notepad_topbar_stroke"].Transparency = 0.38;
G2L["notepad_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["notepad_frame_corner"] = Instance.new("UICorner", G2L["notepad_frame"]);
G2L["notepad_frame_corner"].CornerRadius = UDim.new(0,6);
G2L["notepad_frame_gradient"] = Instance.new("UIGradient", G2L["notepad_frame"]);
G2L["notepad_frame_gradient"].Rotation = 90;
G2L["notepad_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["notepad_frame_stroke"] = Instance.new("UIStroke", G2L["notepad_frame"]);
G2L["notepad_frame_stroke"].Thickness = 1;
G2L["notepad_frame_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["notepad_frame_stroke"].Transparency = 0.38;
G2L["notepad_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_frame"] = Instance.new("Frame", G2L["1"]);
G2L["plugins_frame"].BorderSizePixel = 0;
G2L["plugins_frame"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["plugins_frame"].Size = UDim2.new(0, 585, 0, 390);
G2L["plugins_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["plugins_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["plugins_frame"].Name = "Plugins";
G2L["plugins_frame"].Visible = false;
G2L["plugins_frame"].BackgroundTransparency = 0.02;
G2L["plugins_frame"].ClipsDescendants = true;
G2L["plug_bg"] = Instance.new("ImageLabel", G2L["plugins_frame"]);
G2L["plug_bg"].Name = "NAWindowBackground";
G2L["plug_bg"].BackgroundTransparency = 1;
G2L["plug_bg"].BorderSizePixel = 0;
G2L["plug_bg"].Position = UDim2.fromScale(0, 0);
G2L["plug_bg"].Size = UDim2.fromScale(1, 1);
G2L["plug_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["plug_bg"].ImageTransparency = 0;
G2L["plug_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["plug_bg"].ZIndex = 0;
G2L["plug_bg"].Visible = false;
G2L["plug_bg"].Active = false;
G2L["plug_bg"].Selectable = false;
G2L["plug_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["plug_bg_edge"] = Instance.new("UICorner", G2L["plug_bg"]);
G2L["plug_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["plug_bg_dim"] = Instance.new("Frame", G2L["plug_bg"]);
G2L["plug_bg_dim"].Name = "NAWindowShade";
G2L["plug_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["plug_bg_dim"].BackgroundTransparency = 1;
G2L["plug_bg_dim"].BorderSizePixel = 0;
G2L["plug_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["plug_bg_dim"].ZIndex = 0;
G2L["plug_bg_dim"].Active = false;
G2L["plug_bg_dim"].Selectable = false;
G2L["plug_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["plug_bg_dim_edge"] = Instance.new("UICorner", G2L["plug_bg_dim"]);
G2L["plug_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["plugins_container"] = Instance.new("Frame", G2L["plugins_frame"]);
G2L["plugins_container"].BorderSizePixel = 0;
G2L["plugins_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["plugins_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["plugins_container"].ClipsDescendants = true;
G2L["plugins_container"].Size = UDim2.new(1, -12, 1, -48);
G2L["plugins_container"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["plugins_container"].Name = "Container";
G2L["plugins_container"].BackgroundTransparency = 0;
G2L["plugins_container_corner"] = Instance.new("UICorner", G2L["plugins_container"]);
G2L["plugins_container_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_container_gradient"] = Instance.new("UIGradient", G2L["plugins_container"]);
G2L["plugins_container_gradient"].Rotation = 90;
G2L["plugins_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["plugins_filter"] = Instance.new("TextBox", G2L["plugins_container"]);
G2L["plugins_filter"].Name = "Filter";
G2L["plugins_filter"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["plugins_filter"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["plugins_filter"].BorderSizePixel = 0;
G2L["plugins_filter"].TextSize = 13;
G2L["plugins_filter"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["plugins_filter"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_filter"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_filter"].ClearTextOnFocus = false;
G2L["plugins_filter"].PlaceholderText = "Search plugins...";
G2L["plugins_filter"].Size = UDim2.new(1, -12, 0, 26);
G2L["plugins_filter"].Position = UDim2.new(0, 6, 0, 6);
G2L["plugins_filter"].Text = "";
G2L["plugins_filter"].BackgroundTransparency = 0.04;
G2L["plugins_filter_corner"] = Instance.new("UICorner", G2L["plugins_filter"]);
G2L["plugins_filter_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_filter_stroke"] = Instance.new("UIStroke", G2L["plugins_filter"]);
G2L["plugins_filter_stroke"].Thickness = 1;
G2L["plugins_filter_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_filter_stroke"].Transparency = 0.38;
G2L["plugins_filter_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_filter_stroke"].Name = "UIStroker";
G2L["plugins_filter_padding"] = Instance.new("UIPadding", G2L["plugins_filter"]);
G2L["plugins_filter_padding"].PaddingLeft = UDim.new(0, 10);
G2L["plugins_filter_padding"].PaddingRight = UDim.new(0,10);
G2L["plugins_list"] = Instance.new("ScrollingFrame", G2L["plugins_container"]);
G2L["plugins_list"].BorderSizePixel = 0;
G2L["plugins_list"].Name = "List";
G2L["plugins_list"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_list"].Position = UDim2.new(0, 6, 0, 38);
G2L["plugins_list"].Size = UDim2.new(1, -12, 1, -44);
G2L["plugins_list"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["plugins_list"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["plugins_list"].ScrollBarThickness = 4;
G2L["plugins_list"].BackgroundTransparency = 1;
G2L["plugins_list_layout"] = Instance.new("UIListLayout", G2L["plugins_list"]);
G2L["plugins_list_layout"].Padding = UDim.new(0, 3);
G2L["plugins_list_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["plugins_topbar"] = Instance.new("Frame", G2L["plugins_frame"]);
G2L["plugins_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["plugins_topbar"].Size = UDim2.new(1, 0, 0, 36);
G2L["plugins_topbar"].Name = "Topbar";
G2L["plugins_header_accent"] = Instance.new("Frame", G2L["plugins_topbar"]);
G2L["plugins_header_accent"].Name = "HeaderAccent";
G2L["plugins_header_accent"].BorderSizePixel = 0;
G2L["plugins_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["plugins_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["plugins_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["plugins_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["plugins_header_accent_corner"] = Instance.new("UICorner", G2L["plugins_header_accent"]);
G2L["plugins_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["plugins_header_divider"] = Instance.new("Frame", G2L["plugins_topbar"]);
G2L["plugins_header_divider"].Name = "HeaderDivider";
G2L["plugins_header_divider"].BorderSizePixel = 0;
G2L["plugins_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_header_divider"].BackgroundTransparency = 0.4;
G2L["plugins_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["plugins_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["plugins_topbar"].BackgroundTransparency = 0;
G2L["plugins_topbar_gradient"] = Instance.new("UIGradient", G2L["plugins_topbar"]);
G2L["plugins_topbar_gradient"].Name = "TopbarGradient";
G2L["plugins_topbar_gradient"].Rotation = 90;
G2L["plugins_topbar_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["plugins_exit"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_exit"].BorderSizePixel = 0;
G2L["plugins_exit"].TextSize = 14;
G2L["plugins_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["plugins_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["plugins_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_exit"].BackgroundTransparency = 1;
G2L["plugins_exit"].Size = UDim2.new(0,29,0,29);
G2L["plugins_exit"].Text = "x";
G2L["plugins_exit"].Name = "Exit";
G2L["plugins_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["plugins_exit_corner"] = Instance.new("UICorner", G2L["plugins_exit"]);
G2L["plugins_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_exit_stroke"] = Instance.new("UIStroke", G2L["plugins_exit"]);
G2L["plugins_exit_stroke"].Thickness = 1;
G2L["plugins_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_exit_stroke"].Transparency = 0.38;
G2L["plugins_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_exit_stroke"].Name = "UIStroker";
G2L["plugins_minimize"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_minimize"].BorderSizePixel = 0;
G2L["plugins_minimize"].TextSize = 14;
G2L["plugins_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["plugins_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_minimize"].BackgroundTransparency = 1;
G2L["plugins_minimize"].Size = UDim2.new(0,29,0,29);
G2L["plugins_minimize"].Text = "minus";
G2L["plugins_minimize"].Name = "Minimize";
G2L["plugins_minimize"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["plugins_minimize_corner"] = Instance.new("UICorner", G2L["plugins_minimize"]);
G2L["plugins_minimize_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_minimize_stroke"] = Instance.new("UIStroke", G2L["plugins_minimize"]);
G2L["plugins_minimize_stroke"].Thickness = 1;
G2L["plugins_minimize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_minimize_stroke"].Transparency = 0.38;
G2L["plugins_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_minimize_stroke"].Name = "UIStroker";
G2L["plugins_maximize"] = Instance.new("TextButton", G2L["plugins_topbar"]);
G2L["plugins_maximize"].BorderSizePixel = 0;
G2L["plugins_maximize"].TextSize = 14;
G2L["plugins_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["plugins_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["plugins_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["plugins_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["plugins_maximize"].BackgroundTransparency = 1;
G2L["plugins_maximize"].Size = UDim2.new(0,29,0,29);
G2L["plugins_maximize"].Text = "square-corner-line";
G2L["plugins_maximize"].Name = "Maximize";
G2L["plugins_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["plugins_maximize_corner"] = Instance.new("UICorner", G2L["plugins_maximize"]);
G2L["plugins_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_maximize_stroke"] = Instance.new("UIStroke", G2L["plugins_maximize"]);
G2L["plugins_maximize_stroke"].Thickness = 1;
G2L["plugins_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_maximize_stroke"].Transparency = 0.38;
G2L["plugins_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_maximize_stroke"].Name = "UIStroker";
G2L["plugins_title"] = Instance.new("TextLabel", G2L["plugins_topbar"]);
G2L["plugins_title"].TextWrapped = false;
G2L["plugins_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["plugins_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["plugins_title"].BorderSizePixel = 0;
G2L["plugins_title"].TextSize = 15;
G2L["plugins_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["plugins_title"].FontFace = fontMed;
G2L["plugins_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["plugins_title"].BackgroundTransparency = 1;
G2L["plugins_title"].AnchorPoint = Vector2.new(0, 0.5);
G2L["plugins_title"].Size = UDim2.new(1,-150,1,0);
G2L["plugins_title"].Text = "Plugins";
G2L["plugins_title"].Name = "Title";
G2L["plugins_title"].Position = UDim2.new(0,43,0.5,0);
G2L["plugins_topbar_corner"] = Instance.new("UICorner", G2L["plugins_topbar"]);
G2L["plugins_topbar_corner"].CornerRadius = UDim.new(0,0);
G2L["plugins_topbar_stroke"] = Instance.new("UIStroke", G2L["plugins_topbar"]);
G2L["plugins_topbar_stroke"].Thickness = 1;
G2L["plugins_topbar_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_topbar_stroke"].Transparency = 0.38;
G2L["plugins_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_topbar_stroke"].Name = "UIStroker";
G2L["plugins_frame_corner"] = Instance.new("UICorner", G2L["plugins_frame"]);
G2L["plugins_frame_corner"].CornerRadius = UDim.new(0,6);
G2L["plugins_frame_gradient"] = Instance.new("UIGradient", G2L["plugins_frame"]);
G2L["plugins_frame_gradient"].Rotation = 90;
G2L["plugins_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["plugins_frame_stroke"] = Instance.new("UIStroke", G2L["plugins_frame"]);
G2L["plugins_frame_stroke"].Thickness = 1;
G2L["plugins_frame_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["plugins_frame_stroke"].Transparency = 0.38;
G2L["plugins_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["plugins_frame_stroke"].Name = "UIStroker";

G2L["music_frame"] = Instance.new("Frame", G2L["1"]);
G2L["music_frame"].BorderSizePixel = 0;
G2L["music_frame"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["music_frame"].Size = UDim2.new(0, 720, 0, 640);
G2L["music_frame"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["music_frame"].Position = UDim2.new(0.5, 0, 0.5, 0);
G2L["music_frame"].Name = "MusicPlayer";
G2L["music_frame"].Visible = false;
G2L["music_frame"].BackgroundTransparency = 0.02;
G2L["music_frame"].ClipsDescendants = true;
G2L["music_bg"] = Instance.new("ImageLabel", G2L["music_frame"]);
G2L["music_bg"].Name = "NAWindowBackground";
G2L["music_bg"].BackgroundTransparency = 1;
G2L["music_bg"].BorderSizePixel = 0;
G2L["music_bg"].Position = UDim2.fromScale(0, 0);
G2L["music_bg"].Size = UDim2.fromScale(1, 1);
G2L["music_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
G2L["music_bg"].ImageTransparency = 0;
G2L["music_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["music_bg"].ZIndex = 0;
G2L["music_bg"].Visible = false;
G2L["music_bg"].Active = false;
G2L["music_bg"].Selectable = false;
G2L["music_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["music_bg_edge"] = Instance.new("UICorner", G2L["music_bg"]);
G2L["music_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["music_bg_dim"] = Instance.new("Frame", G2L["music_bg"]);
G2L["music_bg_dim"].Name = "NAWindowShade";
G2L["music_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["music_bg_dim"].BackgroundTransparency = 1;
G2L["music_bg_dim"].BorderSizePixel = 0;
G2L["music_bg_dim"].Size = UDim2.fromScale(1, 1);
G2L["music_bg_dim"].ZIndex = 0;
G2L["music_bg_dim"].Active = false;
G2L["music_bg_dim"].Selectable = false;
G2L["music_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["music_bg_dim_edge"] = Instance.new("UICorner", G2L["music_bg_dim"]);
G2L["music_bg_dim_edge"].CornerRadius = UDim.new(0,6);
G2L["music_frame_size"] = Instance.new("UISizeConstraint", G2L["music_frame"]);
G2L["music_frame_size"].MinSize = Vector2.new(340, 35);
G2L["music_container"] = Instance.new("Frame", G2L["music_frame"]);
G2L["music_container"].BorderSizePixel = 0;
G2L["music_container"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["music_container"].AnchorPoint = Vector2.new(0.5, 1);
G2L["music_container"].ClipsDescendants = true;
G2L["music_container"].Size = UDim2.new(1, -12, 1, -48);
G2L["music_container"].Position = UDim2.new(0.5, 0, 1, -6);
G2L["music_container"].Name = "Container";
G2L["music_container"].BackgroundTransparency = 0;
G2L["music_container_corner"] = Instance.new("UICorner", G2L["music_container"]);
G2L["music_container_corner"].CornerRadius = UDim.new(0,6);
G2L["music_container_gradient"] = Instance.new("UIGradient", G2L["music_container"]);
G2L["music_container_gradient"].Rotation = 90;
G2L["music_container_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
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
G2L["music_input"].ClipsDescendants = true;
G2L["music_input"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_input"].PlaceholderText = "Asset id, URL, or local file";
G2L["music_input"].Size = UDim2.new(1, -130, 0, 34);
G2L["music_input"].Position = UDim2.new(0, 8, 0, 8);
G2L["music_input"].Text = "";
G2L["music_input"].BackgroundTransparency = 0.04;
G2L["music_input_corner"] = Instance.new("UICorner", G2L["music_input"]);
G2L["music_input_corner"].CornerRadius = UDim.new(0,6);
G2L["music_input_stroke"] = Instance.new("UIStroke", G2L["music_input"]);
G2L["music_input_stroke"].Thickness = 1;
G2L["music_input_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_input_stroke"].Transparency = 0.38;
G2L["music_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_input_stroke"].Name = "UIStroker";
G2L["music_input_padding"] = Instance.new("UIPadding", G2L["music_input"]);
G2L["music_input_padding"].PaddingLeft = UDim.new(0, 10);
G2L["music_input_padding"].PaddingRight = UDim.new(0,10);
G2L["music_load"] = Instance.new("TextButton", G2L["music_container"]);
G2L["music_load"].Name = "Load";
G2L["music_load"].BorderSizePixel = 0;
G2L["music_load"].TextSize = 14;
G2L["music_load"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_load"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_load"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_load"].BackgroundTransparency = 0.06;
G2L["music_load"].Size = UDim2.new(0, 104, 0, 34);
G2L["music_load"].Position = UDim2.new(1, -112, 0, 8);
G2L["music_load"].Text = "Load";
G2L["music_load_corner"] = Instance.new("UICorner", G2L["music_load"]);
G2L["music_load_corner"].CornerRadius = UDim.new(0,6);
G2L["music_load_stroke"] = Instance.new("UIStroke", G2L["music_load"]);
G2L["music_load_stroke"].Thickness = 1;
G2L["music_load_stroke"].Color = Color3.fromRGB(100,111,131);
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
G2L["music_progress_corner"].CornerRadius = UDim.new(0,6);
G2L["music_progress_fill"] = Instance.new("Frame", G2L["music_progress"]);
G2L["music_progress_fill"].Name = "Fill";
G2L["music_progress_fill"].BorderSizePixel = 0;
G2L["music_progress_fill"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["music_progress_fill"].Size = UDim2.new(0, 0, 1, 0);
G2L["music_progress_fill_corner"] = Instance.new("UICorner", G2L["music_progress_fill"]);
G2L["music_progress_fill_corner"].CornerRadius = UDim.new(0,6);
G2L["music_region"] = Instance.new("Frame", G2L["music_progress"]);
G2L["music_region"].Name = "LoopRegion";
G2L["music_region"].BorderSizePixel = 0;
G2L["music_region"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["music_region"].BackgroundTransparency = 0.65;
G2L["music_region"].Size = UDim2.fromScale(0,1);
G2L["music_region"].Visible = false;
G2L["music_region"].ZIndex = 2;
G2L["music_start_mark"] = Instance.new("Frame", G2L["music_progress"]);
G2L["music_start_mark"].Name = "StartMark";
G2L["music_start_mark"].BorderSizePixel = 0;
G2L["music_start_mark"].BackgroundColor3 = Color3.fromRGB(255, 196, 90);
G2L["music_start_mark"].BackgroundTransparency = 0;
G2L["music_start_mark"].AnchorPoint = Vector2.new(0.5,0);
G2L["music_start_mark"].Size = UDim2.new(0,2,1,0);
G2L["music_start_mark"].Visible = false;
G2L["music_start_mark"].ZIndex = 3;
G2L["music_end_mark"] = Instance.new("Frame", G2L["music_progress"]);
G2L["music_end_mark"].Name = "EndMark";
G2L["music_end_mark"].BorderSizePixel = 0;
G2L["music_end_mark"].BackgroundColor3 = Color3.fromRGB(255, 196, 90);
G2L["music_end_mark"].BackgroundTransparency = 0;
G2L["music_end_mark"].AnchorPoint = Vector2.new(0.5,0);
G2L["music_end_mark"].Size = UDim2.new(0,2,1,0);
G2L["music_end_mark"].Visible = false;
G2L["music_end_mark"].ZIndex = 3;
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
G2L["music_controls"].Position = UDim2.new(0, 10, 0, 102);
G2L["music_controls"].Size = UDim2.new(1, -20, 0, 34);
G2L["music_controls_layout"] = Instance.new("UIGridLayout", G2L["music_controls"]);
G2L["music_controls_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["music_controls_layout"].FillDirection = Enum.FillDirection.Horizontal;
G2L["music_controls_layout"].HorizontalAlignment = Enum.HorizontalAlignment.Left;
G2L["music_controls_layout"].VerticalAlignment = Enum.VerticalAlignment.Top;
G2L["music_controls_layout"].CellPadding = UDim2.new(0, 6, 0, 6);
G2L["music_controls_layout"].CellSize = UDim2.new(0, 72, 0, 32);
G2L["music_controls_layout"].FillDirectionMaxCells = 9;
G2L["music_play"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_play"].Name = "Play";
G2L["music_play"].BorderSizePixel = 0;
G2L["music_play"].BackgroundTransparency = 0.06;
G2L["music_play"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_play"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_play"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_play"].TextSize = 13;
G2L["music_play"].Text = "Play";
G2L["music_play"].Position = UDim2.fromOffset(0, 0);
G2L["music_play"].Size = UDim2.fromOffset(70, 30);
G2L["music_play_corner"] = Instance.new("UICorner", G2L["music_play"]);
G2L["music_play_corner"].Name = "Corner";
G2L["music_play_corner"].CornerRadius = UDim.new(0,6);
G2L["music_play_stroke"] = Instance.new("UIStroke", G2L["music_play"]);
G2L["music_play_stroke"].Name = "UIStroker";
G2L["music_play_stroke"].Thickness = 1;
G2L["music_play_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_play_stroke"].Transparency = 0.38;
G2L["music_play_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_play"].LayoutOrder = 1;
G2L["music_play"].TextScaled = true;
G2L["music_play_limit"] = Instance.new("UITextSizeConstraint", G2L["music_play"]);
G2L["music_play_limit"].Name = "MusicTextLimit";
G2L["music_play_limit"].MinTextSize = 10;
G2L["music_play_limit"].MaxTextSize = 13;
G2L["music_pause"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_pause"].Name = "Pause";
G2L["music_pause"].BorderSizePixel = 0;
G2L["music_pause"].BackgroundTransparency = 0.06;
G2L["music_pause"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_pause"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_pause"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_pause"].TextSize = 13;
G2L["music_pause"].Text = "Pause";
G2L["music_pause"].Position = UDim2.fromOffset(0, 0);
G2L["music_pause"].Size = UDim2.fromOffset(70, 30);
G2L["music_pause_corner"] = Instance.new("UICorner", G2L["music_pause"]);
G2L["music_pause_corner"].Name = "Corner";
G2L["music_pause_corner"].CornerRadius = UDim.new(0,6);
G2L["music_pause_stroke"] = Instance.new("UIStroke", G2L["music_pause"]);
G2L["music_pause_stroke"].Name = "UIStroker";
G2L["music_pause_stroke"].Thickness = 1;
G2L["music_pause_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_pause_stroke"].Transparency = 0.38;
G2L["music_pause_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_pause"].LayoutOrder = 2;
G2L["music_pause"].TextScaled = true;
G2L["music_pause_limit"] = Instance.new("UITextSizeConstraint", G2L["music_pause"]);
G2L["music_pause_limit"].Name = "MusicTextLimit";
G2L["music_pause_limit"].MinTextSize = 10;
G2L["music_pause_limit"].MaxTextSize = 13;
G2L["music_resume"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_resume"].Name = "Resume";
G2L["music_resume"].BorderSizePixel = 0;
G2L["music_resume"].BackgroundTransparency = 0.06;
G2L["music_resume"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_resume"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_resume"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_resume"].TextSize = 13;
G2L["music_resume"].Text = "Resume";
G2L["music_resume"].Position = UDim2.fromOffset(0, 0);
G2L["music_resume"].Size = UDim2.fromOffset(70, 30);
G2L["music_resume_corner"] = Instance.new("UICorner", G2L["music_resume"]);
G2L["music_resume_corner"].Name = "Corner";
G2L["music_resume_corner"].CornerRadius = UDim.new(0,6);
G2L["music_resume_stroke"] = Instance.new("UIStroke", G2L["music_resume"]);
G2L["music_resume_stroke"].Name = "UIStroker";
G2L["music_resume_stroke"].Thickness = 1;
G2L["music_resume_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_resume_stroke"].Transparency = 0.38;
G2L["music_resume_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_resume"].LayoutOrder = 3;
G2L["music_resume"].TextScaled = true;
G2L["music_resume_limit"] = Instance.new("UITextSizeConstraint", G2L["music_resume"]);
G2L["music_resume_limit"].Name = "MusicTextLimit";
G2L["music_resume_limit"].MinTextSize = 10;
G2L["music_resume_limit"].MaxTextSize = 13;
G2L["music_stop"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_stop"].Name = "Stop";
G2L["music_stop"].BorderSizePixel = 0;
G2L["music_stop"].BackgroundTransparency = 0.06;
G2L["music_stop"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_stop"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_stop"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_stop"].TextSize = 13;
G2L["music_stop"].Text = "Stop";
G2L["music_stop"].Position = UDim2.fromOffset(0, 0);
G2L["music_stop"].Size = UDim2.fromOffset(70, 30);
G2L["music_stop_corner"] = Instance.new("UICorner", G2L["music_stop"]);
G2L["music_stop_corner"].Name = "Corner";
G2L["music_stop_corner"].CornerRadius = UDim.new(0,6);
G2L["music_stop_stroke"] = Instance.new("UIStroke", G2L["music_stop"]);
G2L["music_stop_stroke"].Name = "UIStroker";
G2L["music_stop_stroke"].Thickness = 1;
G2L["music_stop_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_stop_stroke"].Transparency = 0.38;
G2L["music_stop_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_stop"].LayoutOrder = 4;
G2L["music_stop"].TextScaled = true;
G2L["music_stop_limit"] = Instance.new("UITextSizeConstraint", G2L["music_stop"]);
G2L["music_stop_limit"].Name = "MusicTextLimit";
G2L["music_stop_limit"].MinTextSize = 10;
G2L["music_stop_limit"].MaxTextSize = 13;
G2L["music_prev"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_prev"].Name = "Previous";
G2L["music_prev"].BorderSizePixel = 0;
G2L["music_prev"].BackgroundTransparency = 0.06;
G2L["music_prev"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_prev"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_prev"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_prev"].TextSize = 13;
G2L["music_prev"].Text = "Previous";
G2L["music_prev"].Position = UDim2.fromOffset(0, 0);
G2L["music_prev"].Size = UDim2.fromOffset(70, 30);
G2L["music_prev_corner"] = Instance.new("UICorner", G2L["music_prev"]);
G2L["music_prev_corner"].Name = "Corner";
G2L["music_prev_corner"].CornerRadius = UDim.new(0,6);
G2L["music_prev_stroke"] = Instance.new("UIStroke", G2L["music_prev"]);
G2L["music_prev_stroke"].Name = "UIStroker";
G2L["music_prev_stroke"].Thickness = 1;
G2L["music_prev_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_prev_stroke"].Transparency = 0.38;
G2L["music_prev_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_prev"].LayoutOrder = 5;
G2L["music_prev"].TextScaled = true;
G2L["music_prev_limit"] = Instance.new("UITextSizeConstraint", G2L["music_prev"]);
G2L["music_prev_limit"].Name = "MusicTextLimit";
G2L["music_prev_limit"].MinTextSize = 10;
G2L["music_prev_limit"].MaxTextSize = 13;
G2L["music_next"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_next"].Name = "Next";
G2L["music_next"].BorderSizePixel = 0;
G2L["music_next"].BackgroundTransparency = 0.06;
G2L["music_next"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_next"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_next"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_next"].TextSize = 13;
G2L["music_next"].Text = "Next";
G2L["music_next"].Position = UDim2.fromOffset(0, 0);
G2L["music_next"].Size = UDim2.fromOffset(70, 30);
G2L["music_next_corner"] = Instance.new("UICorner", G2L["music_next"]);
G2L["music_next_corner"].Name = "Corner";
G2L["music_next_corner"].CornerRadius = UDim.new(0,6);
G2L["music_next_stroke"] = Instance.new("UIStroke", G2L["music_next"]);
G2L["music_next_stroke"].Name = "UIStroker";
G2L["music_next_stroke"].Thickness = 1;
G2L["music_next_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_next_stroke"].Transparency = 0.38;
G2L["music_next_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_next"].LayoutOrder = 6;
G2L["music_next"].TextScaled = true;
G2L["music_next_limit"] = Instance.new("UITextSizeConstraint", G2L["music_next"]);
G2L["music_next_limit"].Name = "MusicTextLimit";
G2L["music_next_limit"].MinTextSize = 10;
G2L["music_next_limit"].MaxTextSize = 13;
G2L["music_loop"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_loop"].Name = "Loop";
G2L["music_loop"].BorderSizePixel = 0;
G2L["music_loop"].BackgroundTransparency = 0.06;
G2L["music_loop"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_loop"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_loop"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_loop"].TextSize = 13;
G2L["music_loop"].Text = "Loop";
G2L["music_loop"].Position = UDim2.fromOffset(0, 0);
G2L["music_loop"].Size = UDim2.fromOffset(70, 30);
G2L["music_loop_corner"] = Instance.new("UICorner", G2L["music_loop"]);
G2L["music_loop_corner"].Name = "Corner";
G2L["music_loop_corner"].CornerRadius = UDim.new(0,6);
G2L["music_loop_stroke"] = Instance.new("UIStroke", G2L["music_loop"]);
G2L["music_loop_stroke"].Name = "UIStroker";
G2L["music_loop_stroke"].Thickness = 1;
G2L["music_loop_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_loop_stroke"].Transparency = 0.38;
G2L["music_loop_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_loop"].LayoutOrder = 7;
G2L["music_loop"].TextScaled = true;
G2L["music_loop_limit"] = Instance.new("UITextSizeConstraint", G2L["music_loop"]);
G2L["music_loop_limit"].Name = "MusicTextLimit";
G2L["music_loop_limit"].MinTextSize = 10;
G2L["music_loop_limit"].MaxTextSize = 13;
G2L["music_mode"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_mode"].Name = "Mode";
G2L["music_mode"].BorderSizePixel = 0;
G2L["music_mode"].BackgroundTransparency = 0.06;
G2L["music_mode"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_mode"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_mode"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_mode"].TextSize = 13;
G2L["music_mode"].Text = "Mode";
G2L["music_mode"].Position = UDim2.fromOffset(0, 0);
G2L["music_mode"].Size = UDim2.fromOffset(70, 30);
G2L["music_mode_corner"] = Instance.new("UICorner", G2L["music_mode"]);
G2L["music_mode_corner"].Name = "Corner";
G2L["music_mode_corner"].CornerRadius = UDim.new(0,6);
G2L["music_mode_stroke"] = Instance.new("UIStroke", G2L["music_mode"]);
G2L["music_mode_stroke"].Name = "UIStroker";
G2L["music_mode_stroke"].Thickness = 1;
G2L["music_mode_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_mode_stroke"].Transparency = 0.38;
G2L["music_mode_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_mode"].LayoutOrder = 8;
G2L["music_mode"].TextScaled = true;
G2L["music_mode_limit"] = Instance.new("UITextSizeConstraint", G2L["music_mode"]);
G2L["music_mode_limit"].Name = "MusicTextLimit";
G2L["music_mode_limit"].MinTextSize = 10;
G2L["music_mode_limit"].MaxTextSize = 13;
G2L["music_refresh"] = Instance.new("TextButton", G2L["music_controls"]);
G2L["music_refresh"].Name = "Refresh";
G2L["music_refresh"].BorderSizePixel = 0;
G2L["music_refresh"].BackgroundTransparency = 0.06;
G2L["music_refresh"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_refresh"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_refresh"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_refresh"].TextSize = 13;
G2L["music_refresh"].Text = "Refresh";
G2L["music_refresh"].Position = UDim2.fromOffset(0, 0);
G2L["music_refresh"].Size = UDim2.fromOffset(70, 30);
G2L["music_refresh_corner"] = Instance.new("UICorner", G2L["music_refresh"]);
G2L["music_refresh_corner"].Name = "Corner";
G2L["music_refresh_corner"].CornerRadius = UDim.new(0,6);
G2L["music_refresh_stroke"] = Instance.new("UIStroke", G2L["music_refresh"]);
G2L["music_refresh_stroke"].Name = "UIStroker";
G2L["music_refresh_stroke"].Thickness = 1;
G2L["music_refresh_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_refresh_stroke"].Transparency = 0.38;
G2L["music_refresh_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_refresh"].LayoutOrder = 9;
G2L["music_refresh"].TextScaled = true;
G2L["music_refresh_limit"] = Instance.new("UITextSizeConstraint", G2L["music_refresh"]);
G2L["music_refresh_limit"].Name = "MusicTextLimit";
G2L["music_refresh_limit"].MinTextSize = 10;
G2L["music_refresh_limit"].MaxTextSize = 13;
G2L["music_mix"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_mix"].Name = "Mix";
G2L["music_mix"].BackgroundTransparency = 1;
G2L["music_mix"].Position = UDim2.new(0, 10, 0, 140);
G2L["music_mix"].Size = UDim2.new(1, -20, 0, 30);
G2L["music_vol_label"] = Instance.new("TextLabel", G2L["music_mix"]);
G2L["music_vol_label"].BackgroundTransparency = 1;
G2L["music_vol_label"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_vol_label"].TextSize = 13;
G2L["music_vol_label"].TextColor3 = Color3.fromRGB(184, 188, 202);
G2L["music_vol_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_vol_label"].Name = "VolumeLabel";
G2L["music_vol_label"].Text = "Volume";
G2L["music_vol_label"].Size = UDim2.new(0, 60, 1, 0);
G2L["music_vol_box"] = Instance.new("TextBox", G2L["music_mix"]);
G2L["music_vol_box"].Name = "VolumeBox";
G2L["music_vol_box"].BorderSizePixel = 0;
G2L["music_vol_box"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_vol_box"].BackgroundTransparency = 0.04;
G2L["music_vol_box"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_vol_box"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_vol_box"].TextSize = 13;
G2L["music_vol_box"].Text = "1";
G2L["music_vol_box"].ClearTextOnFocus = false;
G2L["music_vol_box"].Size = UDim2.new(0, 72, 1, 0);
G2L["music_vol_box"].Position = UDim2.new(0, 62, 0, 0);
G2L["music_vol_corner"] = Instance.new("UICorner", G2L["music_vol_box"]);
G2L["music_vol_corner"].CornerRadius = UDim.new(0,6);
G2L["music_speed_label"] = Instance.new("TextLabel", G2L["music_mix"]);
G2L["music_speed_label"].BackgroundTransparency = 1;
G2L["music_speed_label"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_speed_label"].TextSize = 13;
G2L["music_speed_label"].TextColor3 = Color3.fromRGB(184, 188, 202);
G2L["music_speed_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_speed_label"].Name = "SpeedLabel";
G2L["music_speed_label"].Text = "Speed";
G2L["music_speed_label"].Size = UDim2.new(0, 52, 1, 0);
G2L["music_speed_label"].Position = UDim2.new(0, 150, 0, 0);
G2L["music_speed_box"] = Instance.new("TextBox", G2L["music_mix"]);
G2L["music_speed_box"].Name = "SpeedBox";
G2L["music_speed_box"].BorderSizePixel = 0;
G2L["music_speed_box"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_speed_box"].BackgroundTransparency = 0.04;
G2L["music_speed_box"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_speed_box"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_speed_box"].TextSize = 13;
G2L["music_speed_box"].Text = "1";
G2L["music_speed_box"].ClearTextOnFocus = false;
G2L["music_speed_box"].Size = UDim2.new(0, 72, 1, 0);
G2L["music_speed_box"].Position = UDim2.new(0, 204, 0, 0);
G2L["music_speed_corner"] = Instance.new("UICorner", G2L["music_speed_box"]);
G2L["music_speed_corner"].CornerRadius = UDim.new(0,6);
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
G2L["music_range"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_range"].Name = "LoopRange";
G2L["music_range"].BackgroundTransparency = 1;
G2L["music_range"].Position = UDim2.new(0, 10, 0, 178);
G2L["music_range"].Size = UDim2.new(1, -20, 0, 30);
G2L["music_start_label"] = Instance.new("TextLabel", G2L["music_range"]);
G2L["music_start_label"].Name = "StartLabel";
G2L["music_start_label"].BorderSizePixel = 0;
G2L["music_start_label"].BackgroundTransparency = 1;
G2L["music_start_label"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_start_label"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_start_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_start_label"].TextSize = 13;
G2L["music_start_label"].Text = "Loop start";
G2L["music_start_label"].Position = UDim2.fromOffset(0,0);
G2L["music_start_label"].Size = UDim2.fromOffset(64,30);
G2L["music_start_label"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_start"] = Instance.new("TextBox", G2L["music_range"]);
G2L["music_start"].Name = "StartBox";
G2L["music_start"].BorderSizePixel = 0;
G2L["music_start"].BackgroundTransparency = 0.04;
G2L["music_start"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_start"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_start"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_start"].TextSize = 13;
G2L["music_start"].Text = "00:00";
G2L["music_start"].Position = UDim2.fromOffset(66,0);
G2L["music_start"].Size = UDim2.fromOffset(66,30);
G2L["music_start"].ClearTextOnFocus = false;
G2L["music_start"].ClipsDescendants = true;
G2L["music_start"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_start"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_start"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_start_corner"] = Instance.new("UICorner", G2L["music_start"]);
G2L["music_start_corner"].Name = "Corner";
G2L["music_start_corner"].CornerRadius = UDim.new(0,6);
G2L["music_start_stroke"] = Instance.new("UIStroke", G2L["music_start"]);
G2L["music_start_stroke"].Name = "UIStroker";
G2L["music_start_stroke"].Thickness = 1;
G2L["music_start_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_start_stroke"].Transparency = 0.38;
G2L["music_start_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_start_pad"] = Instance.new("UIPadding", G2L["music_start"]);
G2L["music_start_pad"].Name = "Padding";
G2L["music_start_pad"].PaddingLeft = UDim.new(0,10);
G2L["music_start_pad"].PaddingRight = UDim.new(0,10);
G2L["music_start"].PlaceholderText = "0:00";
G2L["music_end_label"] = Instance.new("TextLabel", G2L["music_range"]);
G2L["music_end_label"].Name = "EndLabel";
G2L["music_end_label"].BorderSizePixel = 0;
G2L["music_end_label"].BackgroundTransparency = 1;
G2L["music_end_label"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_end_label"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_end_label"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_end_label"].TextSize = 13;
G2L["music_end_label"].Text = "End";
G2L["music_end_label"].Position = UDim2.fromOffset(140,0);
G2L["music_end_label"].Size = UDim2.fromOffset(26,30);
G2L["music_end"] = Instance.new("TextBox", G2L["music_range"]);
G2L["music_end"].Name = "EndBox";
G2L["music_end"].BorderSizePixel = 0;
G2L["music_end"].BackgroundTransparency = 0.04;
G2L["music_end"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_end"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_end"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_end"].TextSize = 13;
G2L["music_end"].Text = "";
G2L["music_end"].Position = UDim2.fromOffset(168,0);
G2L["music_end"].Size = UDim2.fromOffset(66,30);
G2L["music_end"].ClearTextOnFocus = false;
G2L["music_end"].ClipsDescendants = true;
G2L["music_end"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_end"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_end"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_end_corner"] = Instance.new("UICorner", G2L["music_end"]);
G2L["music_end_corner"].Name = "Corner";
G2L["music_end_corner"].CornerRadius = UDim.new(0,6);
G2L["music_end_stroke"] = Instance.new("UIStroke", G2L["music_end"]);
G2L["music_end_stroke"].Name = "UIStroker";
G2L["music_end_stroke"].Thickness = 1;
G2L["music_end_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_end_stroke"].Transparency = 0.38;
G2L["music_end_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_end_pad"] = Instance.new("UIPadding", G2L["music_end"]);
G2L["music_end_pad"].Name = "Padding";
G2L["music_end_pad"].PaddingLeft = UDim.new(0,10);
G2L["music_end_pad"].PaddingRight = UDim.new(0,10);
G2L["music_end"].PlaceholderText = "End";
G2L["music_start_here"] = Instance.new("TextButton", G2L["music_range"]);
G2L["music_start_here"].Name = "SetStart";
G2L["music_start_here"].BorderSizePixel = 0;
G2L["music_start_here"].BackgroundTransparency = 0.06;
G2L["music_start_here"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_start_here"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_start_here"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_start_here"].TextSize = 13;
G2L["music_start_here"].Text = "Start here";
G2L["music_start_here"].Position = UDim2.fromOffset(244,0);
G2L["music_start_here"].Size = UDim2.fromOffset(72,30);
G2L["music_start_here_corner"] = Instance.new("UICorner", G2L["music_start_here"]);
G2L["music_start_here_corner"].Name = "Corner";
G2L["music_start_here_corner"].CornerRadius = UDim.new(0,6);
G2L["music_start_here_stroke"] = Instance.new("UIStroke", G2L["music_start_here"]);
G2L["music_start_here_stroke"].Name = "UIStroker";
G2L["music_start_here_stroke"].Thickness = 1;
G2L["music_start_here_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_start_here_stroke"].Transparency = 0.38;
G2L["music_start_here_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_start_here"].TextScaled = true;
G2L["music_start_here_limit"] = Instance.new("UITextSizeConstraint", G2L["music_start_here"]);
G2L["music_start_here_limit"].Name = "MusicTextLimit";
G2L["music_start_here_limit"].MinTextSize = 10;
G2L["music_start_here_limit"].MaxTextSize = 13;
G2L["music_end_here"] = Instance.new("TextButton", G2L["music_range"]);
G2L["music_end_here"].Name = "SetEnd";
G2L["music_end_here"].BorderSizePixel = 0;
G2L["music_end_here"].BackgroundTransparency = 0.06;
G2L["music_end_here"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_end_here"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_end_here"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_end_here"].TextSize = 13;
G2L["music_end_here"].Text = "End here";
G2L["music_end_here"].Position = UDim2.fromOffset(322,0);
G2L["music_end_here"].Size = UDim2.fromOffset(72,30);
G2L["music_end_here_corner"] = Instance.new("UICorner", G2L["music_end_here"]);
G2L["music_end_here_corner"].Name = "Corner";
G2L["music_end_here_corner"].CornerRadius = UDim.new(0,6);
G2L["music_end_here_stroke"] = Instance.new("UIStroke", G2L["music_end_here"]);
G2L["music_end_here_stroke"].Name = "UIStroker";
G2L["music_end_here_stroke"].Thickness = 1;
G2L["music_end_here_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_end_here_stroke"].Transparency = 0.38;
G2L["music_end_here_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_end_here"].TextScaled = true;
G2L["music_end_here_limit"] = Instance.new("UITextSizeConstraint", G2L["music_end_here"]);
G2L["music_end_here_limit"].Name = "MusicTextLimit";
G2L["music_end_here_limit"].MinTextSize = 10;
G2L["music_end_here_limit"].MaxTextSize = 13;
G2L["music_clear_loop"] = Instance.new("TextButton", G2L["music_range"]);
G2L["music_clear_loop"].Name = "Clear";
G2L["music_clear_loop"].BorderSizePixel = 0;
G2L["music_clear_loop"].BackgroundTransparency = 0.06;
G2L["music_clear_loop"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_clear_loop"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_clear_loop"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_clear_loop"].TextSize = 13;
G2L["music_clear_loop"].Text = "Clear";
G2L["music_clear_loop"].Position = UDim2.fromOffset(400,0);
G2L["music_clear_loop"].Size = UDim2.fromOffset(60,30);
G2L["music_clear_loop_corner"] = Instance.new("UICorner", G2L["music_clear_loop"]);
G2L["music_clear_loop_corner"].Name = "Corner";
G2L["music_clear_loop_corner"].CornerRadius = UDim.new(0,6);
G2L["music_clear_loop_stroke"] = Instance.new("UIStroke", G2L["music_clear_loop"]);
G2L["music_clear_loop_stroke"].Name = "UIStroker";
G2L["music_clear_loop_stroke"].Thickness = 1;
G2L["music_clear_loop_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_clear_loop_stroke"].Transparency = 0.38;
G2L["music_clear_loop_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_clear_loop"].TextScaled = true;
G2L["music_clear_loop_limit"] = Instance.new("UITextSizeConstraint", G2L["music_clear_loop"]);
G2L["music_clear_loop_limit"].Name = "MusicTextLimit";
G2L["music_clear_loop_limit"].MinTextSize = 10;
G2L["music_clear_loop_limit"].MaxTextSize = 13;
G2L["music_files"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_files"].Name = "FileTools";
G2L["music_files"].BackgroundTransparency = 1;
G2L["music_files"].Position = UDim2.new(0,10,0,216);
G2L["music_files"].Size = UDim2.new(1,-20,0,30);
G2L["music_name"] = Instance.new("TextBox", G2L["music_files"]);
G2L["music_name"].Name = "NameBox";
G2L["music_name"].BorderSizePixel = 0;
G2L["music_name"].BackgroundTransparency = 0.04;
G2L["music_name"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_name"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_name"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_name"].TextSize = 13;
G2L["music_name"].Text = "";
G2L["music_name"].Position = UDim2.fromOffset(0,0);
G2L["music_name"].Size = UDim2.new(1,-84,1,0);
G2L["music_name"].ClearTextOnFocus = false;
G2L["music_name"].ClipsDescendants = true;
G2L["music_name"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_name"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_name"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_name_corner"] = Instance.new("UICorner", G2L["music_name"]);
G2L["music_name_corner"].Name = "Corner";
G2L["music_name_corner"].CornerRadius = UDim.new(0,6);
G2L["music_name_stroke"] = Instance.new("UIStroke", G2L["music_name"]);
G2L["music_name_stroke"].Name = "UIStroker";
G2L["music_name_stroke"].Thickness = 1;
G2L["music_name_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_name_stroke"].Transparency = 0.38;
G2L["music_name_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_name_pad"] = Instance.new("UIPadding", G2L["music_name"]);
G2L["music_name_pad"].Name = "Padding";
G2L["music_name_pad"].PaddingLeft = UDim.new(0,10);
G2L["music_name_pad"].PaddingRight = UDim.new(0,10);
G2L["music_name"].PlaceholderText = "Rename selected local audio";
G2L["music_rename"] = Instance.new("TextButton", G2L["music_files"]);
G2L["music_rename"].Name = "Rename";
G2L["music_rename"].BorderSizePixel = 0;
G2L["music_rename"].BackgroundTransparency = 0.06;
G2L["music_rename"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_rename"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_rename"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_rename"].TextSize = 13;
G2L["music_rename"].Text = "Rename";
G2L["music_rename"].Position = UDim2.new(1,-76,0,0);
G2L["music_rename"].Size = UDim2.new(0,76,1,0);
G2L["music_rename_corner"] = Instance.new("UICorner", G2L["music_rename"]);
G2L["music_rename_corner"].Name = "Corner";
G2L["music_rename_corner"].CornerRadius = UDim.new(0,6);
G2L["music_rename_stroke"] = Instance.new("UIStroke", G2L["music_rename"]);
G2L["music_rename_stroke"].Name = "UIStroker";
G2L["music_rename_stroke"].Thickness = 1;
G2L["music_rename_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_rename_stroke"].Transparency = 0.38;
G2L["music_rename_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_library"] = Instance.new("Frame", G2L["music_container"]);
G2L["music_library"].Name = "LibraryTools";
G2L["music_library"].BackgroundTransparency = 1;
G2L["music_library"].Position = UDim2.new(0,10,0,254);
G2L["music_library"].Size = UDim2.new(1,-20,0,30);
G2L["music_search"] = Instance.new("TextBox", G2L["music_library"]);
G2L["music_search"].Name = "SearchBox";
G2L["music_search"].BorderSizePixel = 0;
G2L["music_search"].BackgroundTransparency = 0.04;
G2L["music_search"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_search"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_search"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_search"].TextSize = 13;
G2L["music_search"].Text = "";
G2L["music_search"].Position = UDim2.fromOffset(0,0);
G2L["music_search"].Size = UDim2.new(1,-140,1,0);
G2L["music_search"].ClearTextOnFocus = false;
G2L["music_search"].ClipsDescendants = true;
G2L["music_search"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_search"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_search"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_search_corner"] = Instance.new("UICorner", G2L["music_search"]);
G2L["music_search_corner"].Name = "Corner";
G2L["music_search_corner"].CornerRadius = UDim.new(0,6);
G2L["music_search_stroke"] = Instance.new("UIStroke", G2L["music_search"]);
G2L["music_search_stroke"].Name = "UIStroker";
G2L["music_search_stroke"].Thickness = 1;
G2L["music_search_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_search_stroke"].Transparency = 0.38;
G2L["music_search_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_search_pad"] = Instance.new("UIPadding", G2L["music_search"]);
G2L["music_search_pad"].Name = "Padding";
G2L["music_search_pad"].PaddingLeft = UDim.new(0,10);
G2L["music_search_pad"].PaddingRight = UDim.new(0,10);
G2L["music_search"].PlaceholderText = "Search local audio...";
G2L["music_seek_box"] = Instance.new("TextBox", G2L["music_library"]);
G2L["music_seek_box"].Name = "SeekBox";
G2L["music_seek_box"].BorderSizePixel = 0;
G2L["music_seek_box"].BackgroundTransparency = 0.04;
G2L["music_seek_box"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_seek_box"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_seek_box"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_seek_box"].TextSize = 13;
G2L["music_seek_box"].Text = "";
G2L["music_seek_box"].Position = UDim2.new(1,-132,0,0);
G2L["music_seek_box"].Size = UDim2.new(0,72,1,0);
G2L["music_seek_box"].ClearTextOnFocus = false;
G2L["music_seek_box"].ClipsDescendants = true;
G2L["music_seek_box"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_seek_box"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_seek_box"].PlaceholderColor3 = Color3.fromRGB(126, 130, 145);
G2L["music_seek_box_corner"] = Instance.new("UICorner", G2L["music_seek_box"]);
G2L["music_seek_box_corner"].Name = "Corner";
G2L["music_seek_box_corner"].CornerRadius = UDim.new(0,6);
G2L["music_seek_box_stroke"] = Instance.new("UIStroke", G2L["music_seek_box"]);
G2L["music_seek_box_stroke"].Name = "UIStroker";
G2L["music_seek_box_stroke"].Thickness = 1;
G2L["music_seek_box_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_seek_box_stroke"].Transparency = 0.38;
G2L["music_seek_box_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_seek_box_pad"] = Instance.new("UIPadding", G2L["music_seek_box"]);
G2L["music_seek_box_pad"].Name = "Padding";
G2L["music_seek_box_pad"].PaddingLeft = UDim.new(0,10);
G2L["music_seek_box_pad"].PaddingRight = UDim.new(0,10);
G2L["music_seek_box"].PlaceholderText = "0:00";
G2L["music_seek"] = Instance.new("TextButton", G2L["music_library"]);
G2L["music_seek"].Name = "Seek";
G2L["music_seek"].BorderSizePixel = 0;
G2L["music_seek"].BackgroundTransparency = 0.06;
G2L["music_seek"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_seek"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_seek"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_seek"].TextSize = 13;
G2L["music_seek"].Text = "Seek";
G2L["music_seek"].Position = UDim2.new(1,-52,0,0);
G2L["music_seek"].Size = UDim2.new(0,52,1,0);
G2L["music_seek_corner"] = Instance.new("UICorner", G2L["music_seek"]);
G2L["music_seek_corner"].Name = "Corner";
G2L["music_seek_corner"].CornerRadius = UDim.new(0,6);
G2L["music_seek_stroke"] = Instance.new("UIStroke", G2L["music_seek"]);
G2L["music_seek_stroke"].Name = "UIStroker";
G2L["music_seek_stroke"].Thickness = 1;
G2L["music_seek_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_seek_stroke"].Transparency = 0.38;
G2L["music_seek_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_list"] = Instance.new("ScrollingFrame", G2L["music_container"]);
G2L["music_list"].Name = "LocalList";
G2L["music_list"].BorderSizePixel = 0;
G2L["music_list"].BackgroundTransparency = 1;
G2L["music_list"].Position = UDim2.new(0, 8, 0, 292);
G2L["music_list"].Size = UDim2.new(1, -16, 1, -300);
G2L["music_list"].ScrollBarThickness = 4;
G2L["music_list"].ScrollBarImageColor3 = Color3.fromRGB(92, 94, 110);
G2L["music_list"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["music_list"].CanvasSize = UDim2.new(0, 0, 0, 0);
G2L["music_list_layout"] = Instance.new("UIListLayout", G2L["music_list"]);
G2L["music_list_layout"].Padding = UDim.new(0, 6);
G2L["music_list_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["music_topbar"] = Instance.new("Frame", G2L["music_frame"]);
G2L["music_topbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["music_topbar"].Size = UDim2.new(1, 0, 0, 36);
G2L["music_topbar"].Name = "Topbar";
G2L["music_header_accent"] = Instance.new("Frame", G2L["music_topbar"]);
G2L["music_header_accent"].Name = "HeaderAccent";
G2L["music_header_accent"].BorderSizePixel = 0;
G2L["music_header_accent"].BackgroundColor3 = Color3.fromRGB(155, 100, 255);
G2L["music_header_accent"].AnchorPoint = Vector2.new(0, 0.5);
G2L["music_header_accent"].Size = UDim2.new(0, 2, 0, 16);
G2L["music_header_accent"].Position = UDim2.new(0, 6, 0.5, 0);
G2L["music_header_accent_corner"] = Instance.new("UICorner", G2L["music_header_accent"]);
G2L["music_header_accent_corner"].CornerRadius = UDim.new(0, 1);
G2L["music_header_divider"] = Instance.new("Frame", G2L["music_topbar"]);
G2L["music_header_divider"].Name = "HeaderDivider";
G2L["music_header_divider"].BorderSizePixel = 0;
G2L["music_header_divider"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["music_header_divider"].BackgroundTransparency = 0.4;
G2L["music_header_divider"].Position = UDim2.new(0,0,1,-1);
G2L["music_header_divider"].Size = UDim2.new(1,0,0,1);
G2L["music_topbar"].BackgroundTransparency = 0;
G2L["commands_topbar_gradient0"] = Instance.new("UIGradient", G2L["music_topbar"]);
G2L["commands_topbar_gradient0"].Rotation = 90;
G2L["commands_topbar_gradient0"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
});
G2L["music_exit"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_exit"].BorderSizePixel = 0;
G2L["music_exit"].TextSize = 14;
G2L["music_exit"].TextColor3 = Color3.fromRGB(255, 205, 212);
G2L["music_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["music_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_exit"].BackgroundTransparency = 1;
G2L["music_exit"].Size = UDim2.new(0,29,0,29);
G2L["music_exit"].Text = "x";
G2L["music_exit"].Name = "Exit";
G2L["music_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["music_exit_corner"] = Instance.new("UICorner", G2L["music_exit"]);
G2L["music_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["music_exit_stroke"] = Instance.new("UIStroke", G2L["music_exit"]);
G2L["music_exit_stroke"].Thickness = 1;
G2L["music_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_exit_stroke"].Transparency = 0.38;
G2L["music_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_exit_stroke"].Name = "UIStroker";
G2L["music_minimize"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_minimize"].BorderSizePixel = 0;
G2L["music_minimize"].TextSize = 14;
G2L["music_minimize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_minimize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_minimize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_minimize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_minimize"].BackgroundTransparency = 1;
G2L["music_minimize"].Size = UDim2.new(0,29,0,29);
G2L["music_minimize"].Text = "minus";
G2L["music_minimize"].Name = "Minimize";
G2L["music_minimize"].Position = UDim2.new(1, -68, 0.5, 0);
G2L["music_minimize_corner"] = Instance.new("UICorner", G2L["music_minimize"]);
G2L["music_minimize_corner"].CornerRadius = UDim.new(0,6);
G2L["music_minimize_stroke"] = Instance.new("UIStroke", G2L["music_minimize"]);
G2L["music_minimize_stroke"].Thickness = 1;
G2L["music_minimize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_minimize_stroke"].Transparency = 0.38;
G2L["music_minimize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_minimize_stroke"].Name = "UIStroker";
G2L["music_maximize"] = Instance.new("TextButton", G2L["music_topbar"]);
G2L["music_maximize"].BorderSizePixel = 0;
G2L["music_maximize"].TextSize = 14;
G2L["music_maximize"].TextColor3 = Color3.fromRGB(245, 246, 250);
G2L["music_maximize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["music_maximize"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["music_maximize"].AnchorPoint = Vector2.new(1, 0.5);
G2L["music_maximize"].BackgroundTransparency = 1;
G2L["music_maximize"].Size = UDim2.new(0,29,0,29);
G2L["music_maximize"].Text = "square-corner-line";
G2L["music_maximize"].Name = "Maximize";
G2L["music_maximize"].Position = UDim2.new(1,-36,0.5,0);
G2L["music_maximize_corner"] = Instance.new("UICorner", G2L["music_maximize"]);
G2L["music_maximize_corner"].CornerRadius = UDim.new(0,6);
G2L["music_maximize_stroke"] = Instance.new("UIStroke", G2L["music_maximize"]);
G2L["music_maximize_stroke"].Thickness = 1;
G2L["music_maximize_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_maximize_stroke"].Transparency = 0.38;
G2L["music_maximize_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_maximize_stroke"].Name = "UIStroker";
G2L["music_title"] = Instance.new("TextLabel", G2L["music_topbar"]);
G2L["music_title"].TextWrapped = false;
G2L["music_title"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["music_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["music_title"].BorderSizePixel = 0;
G2L["music_title"].TextSize = 15;
G2L["music_title"].BackgroundColor3 = Color3.fromRGB(255, 255, 255);
G2L["music_title"].FontFace = fontMed;
G2L["music_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["music_title"].BackgroundTransparency = 1;
G2L["music_title"].AnchorPoint = Vector2.new(0, 0.5);
G2L["music_title"].Size = UDim2.new(1,-150,1,0);
G2L["music_title"].Text = "Music Player";
G2L["music_title"].Name = "Title";
G2L["music_title"].Position = UDim2.new(0,43,0.5,0);
G2L["music_topbar_corner"] = Instance.new("UICorner", G2L["music_topbar"]);
G2L["music_topbar_corner"].CornerRadius = UDim.new(0,0);
G2L["music_topbar_stroke"] = Instance.new("UIStroke", G2L["music_topbar"]);
G2L["music_topbar_stroke"].Thickness = 1;
G2L["music_topbar_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_topbar_stroke"].Transparency = 0.38;
G2L["music_topbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_topbar_stroke"].Name = "UIStroker";
G2L["music_frame_corner"] = Instance.new("UICorner", G2L["music_frame"]);
G2L["music_frame_corner"].CornerRadius = UDim.new(0,6);
G2L["music_frame_gradient"] = Instance.new("UIGradient", G2L["music_frame"]);
G2L["music_frame_gradient"].Rotation = 90;
G2L["music_frame_gradient"].Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
});
G2L["music_frame_stroke"] = Instance.new("UIStroke", G2L["music_frame"]);
G2L["music_frame_stroke"].Thickness = 1;
G2L["music_frame_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["music_frame_stroke"].Transparency = 0.38;
G2L["music_frame_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["music_frame_stroke"].Name = "UIStroker";



G2L["music_title_limit"] = Instance.new("UITextSizeConstraint", G2L["music_title"]);
G2L["music_title_limit"].Name = "MusicTextLimit";
G2L["music_title_limit"].MinTextSize = 12;
G2L["music_title_limit"].MaxTextSize = 18;
G2L["music_input_limit"] = Instance.new("UITextSizeConstraint", G2L["music_input"]);
G2L["music_input_limit"].Name = "MusicTextLimit";
G2L["music_input_limit"].MinTextSize = 11;
G2L["music_input_limit"].MaxTextSize = 15;
G2L["music_load_limit"] = Instance.new("UITextSizeConstraint", G2L["music_load"]);
G2L["music_load_limit"].Name = "MusicTextLimit";
G2L["music_load_limit"].MinTextSize = 11;
G2L["music_load_limit"].MaxTextSize = 14;
G2L["music_now_limit"] = Instance.new("UITextSizeConstraint", G2L["music_now"]);
G2L["music_now_limit"].Name = "MusicTextLimit";
G2L["music_now_limit"].MinTextSize = 11;
G2L["music_now_limit"].MaxTextSize = 14;
G2L["music_status_limit"] = Instance.new("UITextSizeConstraint", G2L["music_status"]);
G2L["music_status_limit"].Name = "MusicTextLimit";
G2L["music_status_limit"].MinTextSize = 10;
G2L["music_status_limit"].MaxTextSize = 13;
G2L["music_time_limit"] = Instance.new("UITextSizeConstraint", G2L["music_time"]);
G2L["music_time_limit"].Name = "MusicTextLimit";
G2L["music_time_limit"].MinTextSize = 10;
G2L["music_time_limit"].MaxTextSize = 12;
G2L["music_vol_label_limit"] = Instance.new("UITextSizeConstraint", G2L["music_vol_label"]);
G2L["music_vol_label_limit"].Name = "MusicTextLimit";
G2L["music_vol_label_limit"].MinTextSize = 10;
G2L["music_vol_label_limit"].MaxTextSize = 13;
G2L["music_vol_box_limit"] = Instance.new("UITextSizeConstraint", G2L["music_vol_box"]);
G2L["music_vol_box_limit"].Name = "MusicTextLimit";
G2L["music_vol_box_limit"].MinTextSize = 10;
G2L["music_vol_box_limit"].MaxTextSize = 13;
G2L["music_speed_label_limit"] = Instance.new("UITextSizeConstraint", G2L["music_speed_label"]);
G2L["music_speed_label_limit"].Name = "MusicTextLimit";
G2L["music_speed_label_limit"].MinTextSize = 10;
G2L["music_speed_label_limit"].MaxTextSize = 13;
G2L["music_speed_box_limit"] = Instance.new("UITextSizeConstraint", G2L["music_speed_box"]);
G2L["music_speed_box_limit"].Name = "MusicTextLimit";
G2L["music_speed_box_limit"].MinTextSize = 10;
G2L["music_speed_box_limit"].MaxTextSize = 13;
G2L["music_folder_limit"] = Instance.new("UITextSizeConstraint", G2L["music_folder"]);
G2L["music_folder_limit"].Name = "MusicTextLimit";
G2L["music_folder_limit"].MinTextSize = 9;
G2L["music_folder_limit"].MaxTextSize = 12;

do
	local root = G2L["1"];
	local accent = Color3.fromRGB(155, 100, 255);
	local regularFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	local semiboldFont = fontBold;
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
	G2L["hub_bg"] = Instance.new("ImageLabel", frame);
	G2L["hub_bg"].Name = "NAWindowBackground";
	G2L["hub_bg"].BackgroundTransparency = 1;
	G2L["hub_bg"].BorderSizePixel = 0;
	G2L["hub_bg"].Position = UDim2.fromScale(0, 0);
	G2L["hub_bg"].Size = UDim2.fromScale(1, 1);
	G2L["hub_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["hub_bg"].ImageTransparency = 0;
	G2L["hub_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["hub_bg"].ZIndex = 0;
	G2L["hub_bg"].Visible = false;
	G2L["hub_bg"].Active = false;
	G2L["hub_bg"].Selectable = false;
	G2L["hub_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["hub_bg_edge"] = Instance.new("UICorner", G2L["hub_bg"]);
	G2L["hub_bg_edge"].CornerRadius = UDim.new(0, 10);
	G2L["hub_bg_dim"] = Instance.new("Frame", G2L["hub_bg"]);
	G2L["hub_bg_dim"].Name = "NAWindowShade";
	G2L["hub_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["hub_bg_dim"].BackgroundTransparency = 1;
	G2L["hub_bg_dim"].BorderSizePixel = 0;
	G2L["hub_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["hub_bg_dim"].ZIndex = 0;
	G2L["hub_bg_dim"].Active = false;
	G2L["hub_bg_dim"].Selectable = false;
	G2L["hub_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["hub_bg_dim_edge"] = Instance.new("UICorner", G2L["hub_bg_dim"]);
	G2L["hub_bg_dim_edge"].CornerRadius = UDim.new(0, 10);
	frame.BorderSizePixel = 0;
	frame.BackgroundColor3 = Color3.fromRGB(16, 17, 20);
	frame.BackgroundTransparency = 0.1;
	frame.AnchorPoint = Vector2.new(0.5, 0.5);
	frame.Position = UDim2.new(0.5, 0, 0.5, 0);
	frame.Size = UDim2.new(0, 710, 0, 475);
	frame.Visible = false;
	frame.ClipsDescendants = true;
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame);
	frameSizeConstraint.MinSize = Vector2.new(320, 300);
	addCorner(frame, 6);
	addStroke(frame, 1);
	local frameGradient = Instance.new("UIGradient", frame);
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
	});

	local topbar = Instance.new("Frame", frame);
	topbar.Name = "Topbar";
	topbar.BorderSizePixel = 0;
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 27);
	topbar.BackgroundTransparency = 0.12;
	topbar.Size = UDim2.new(1, 0, 0, 68);
	local topbarGradient = Instance.new("UIGradient", topbar);
	topbarGradient.Name = "TopbarGradient";
	topbarGradient.Rotation = 90;
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
	});
	addCorner(topbar, 6);
	addStroke(topbar, 1);

	local publicTab = makeButton(topbar, "PublicTab", "Public Hub", UDim2.new(0.20, -8, 0, 24), UDim2.new(0, 10, 0, 56), Color3.fromRGB(52, 46, 74));
	publicTab.TextSize = 12;
	publicTab.AnchorPoint = Vector2.new(0, 0.5);
	publicTab.Position = UDim2.new(0, 10, 0, 42);

	local supportedTab = makeButton(topbar, "SupportedTab", "NA Scripts", UDim2.new(0.22, -8, 0, 24), UDim2.new(0.20, 6, 0, 42), Color3.fromRGB(29, 30, 40));
	supportedTab.TextSize = 12;
	supportedTab.AnchorPoint = Vector2.new(0, 0.5);

	local savedTab = makeButton(topbar, "SavedTab", "Saved Scripts", UDim2.new(0.24, -8, 0, 24), UDim2.new(0.42, 6, 0, 42), Color3.fromRGB(29, 30, 40));
	savedTab.TextSize = 12;
	savedTab.AnchorPoint = Vector2.new(0, 0.5);

	local engine = makeButton(topbar, "Engine", "Engine: ScriptBlox", UDim2.new(0.34, -16, 0, 24), UDim2.new(0.66, 6, 0, 42), Color3.fromRGB(29, 30, 40));
	engine.TextSize = 12;
	engine.AnchorPoint = Vector2.new(0, 0.5);

	local title = Instance.new("TextLabel", topbar);
	title.Name = "Title";
	local headerAccent = Instance.new("Frame", topbar);
	headerAccent.Name = "HeaderAccent";
	headerAccent.BorderSizePixel = 0;
	headerAccent.BackgroundColor3 = Color3.fromRGB(155, 100, 255);
	headerAccent.AnchorPoint = Vector2.new(0, 0.5);
	headerAccent.Size = UDim2.new(0, 2, 0, 14);
	headerAccent.Position = UDim2.new(0, 6, 0, 18);
	addCorner(headerAccent, 1);
	title.BorderSizePixel = 0;
	title.BackgroundTransparency = 1;
	title.AnchorPoint = Vector2.new(0, 0);
	title.Position = UDim2.new(0, 16, 0, 3);
	title.Size = UDim2.new(0, 160, 0, 30);
	title.TextXAlignment = Enum.TextXAlignment.Left;
	title.TextTruncate = Enum.TextTruncate.AtEnd;
	title.Text = "Script Hub";
	title.TextColor3 = Color3.fromRGB(232, 234, 242);
	title.TextSize = 15;
	title.FontFace = semiboldFont;

	local minimize = makeButton(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -68, 0, 16), Color3.fromRGB(31, 32, 42));
	minimize.AnchorPoint = Vector2.new(1, 0.5);
	minimize.BackgroundTransparency = 0.18;
	minimize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	minimize.TextSize = 14;
	local minimizeStroke = minimize:FindFirstChild("UIStroker");
	if minimizeStroke then minimizeStroke.Thickness = 1; end;
	local maximize = makeButton(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -38, 0, 16), Color3.fromRGB(31, 32, 42));
	maximize.AnchorPoint = Vector2.new(1, 0.5);
	maximize.BackgroundTransparency = 0.18;
	maximize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	maximize.TextSize = 14;
	local maximizeStroke = maximize:FindFirstChild("UIStroker");
	if maximizeStroke then maximizeStroke.Thickness = 1; end;
	local exit = makeButton(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -8, 0, 16), Color3.fromRGB(60, 32, 39));
	exit.AnchorPoint = Vector2.new(1, 0.5);
	exit.BackgroundTransparency = 0.18;
	exit.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	exit.TextSize = 14;
	local exitStroke = exit:FindFirstChild("UIStroker");
	if exitStroke then exitStroke.Thickness = 1; end;

	local container = Instance.new("Frame", frame);
	container.Name = "Container";
	container.BorderSizePixel = 0;
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 27);
	container.BackgroundTransparency = 0.18;
	container.AnchorPoint = Vector2.new(0.5, 1);
	container.Position = UDim2.new(0.5, 0, 1, -6);
	container.Size = UDim2.new(1, -12, 1, -80);
	container.ClipsDescendants = true;
	addCorner(container, 4);
	local containerGradient = Instance.new("UIGradient", container);
	containerGradient.Rotation = 90;
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
	});

	local searchRow = Instance.new("Frame", container);
	searchRow.Name = "SearchRow";
	searchRow.BorderSizePixel = 0;
	searchRow.BackgroundColor3 = Color3.fromRGB(28, 29, 38);
	searchRow.BackgroundTransparency = 0.12;
	searchRow.Position = UDim2.new(0, 8, 0, 8);
	searchRow.Size = UDim2.new(1, -16, 0, 32);
	addCorner(searchRow, 4);

	local searchBox = Instance.new("TextBox", searchRow);
	searchBox.Name = "SearchBox";
	searchBox.BorderSizePixel = 0;
	searchBox.BackgroundTransparency = 1;
	searchBox.ClearTextOnFocus = false;
	searchBox.TextXAlignment = Enum.TextXAlignment.Left;
	searchBox.PlaceholderText = "Search for scripts (scriptblox.com)";
	searchBox.PlaceholderColor3 = Color3.fromRGB(132, 136, 152);
	searchBox.Text = "";
	searchBox.TextColor3 = Color3.fromRGB(232, 234, 242);
	searchBox.TextSize = 12;
	searchBox.FontFace = regularFont;
	searchBox.Position = UDim2.new(0, 10, 0, 0);
	searchBox.Size = UDim2.new(1, -112, 1, 0);

	local search = makeButton(searchRow, "Search", "Search", UDim2.new(0, 92, 0, 26), UDim2.new(1, -98, 0.5, -13), Color3.fromRGB(52, 46, 74));

	local controls = Instance.new("ScrollingFrame", container);
	controls.Name = "Controls";
	controls.BorderSizePixel = 0;
	controls.BackgroundTransparency = 1;
	controls.Position = UDim2.new(0, 8, 0, 46);
	controls.Size = UDim2.new(1, -16, 0, 28);
	controls.AutomaticCanvasSize = Enum.AutomaticSize.X;
	controls.CanvasSize = UDim2.new();
	controls.ScrollingDirection = Enum.ScrollingDirection.X;
	controls.ScrollBarThickness = 2;
	controls.ScrollBarImageColor3 = Color3.fromRGB(100, 92, 124);

	local controlsLayout = Instance.new("UIListLayout", controls);
	controlsLayout.FillDirection = Enum.FillDirection.Horizontal;
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left;
	controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center;
	controlsLayout.Padding = UDim.new(0, 4);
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
	pageInfo.Size = UDim2.new(0, 118, 0, 24);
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
	results.Position = UDim2.new(0, 8, 0, 82);
	results.Size = UDim2.new(1, -24, 1, -90);
	results.ScrollBarThickness = 0;
	results.ScrollBarImageTransparency = 1;
	results.AutomaticCanvasSize = Enum.AutomaticSize.Y;
	results.CanvasSize = UDim2.new();

	local resultsLayout = Instance.new("UIListLayout", results);
	resultsLayout.Name = "Layout";
	resultsLayout.Padding = UDim.new(0, 4);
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
	local semiboldFont = fontBold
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
	G2L["place_bg"] = Instance.new("ImageLabel", frame);
	G2L["place_bg"].Name = "NAWindowBackground";
	G2L["place_bg"].BackgroundTransparency = 1;
	G2L["place_bg"].BorderSizePixel = 0;
	G2L["place_bg"].Position = UDim2.fromScale(0, 0);
	G2L["place_bg"].Size = UDim2.fromScale(1, 1);
	G2L["place_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["place_bg"].ImageTransparency = 0;
	G2L["place_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["place_bg"].ZIndex = 0;
	G2L["place_bg"].Visible = false;
	G2L["place_bg"].Active = false;
	G2L["place_bg"].Selectable = false;
	G2L["place_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["place_bg_edge"] = Instance.new("UICorner", G2L["place_bg"]);
	G2L["place_bg_edge"].CornerRadius = UDim.new(0, 10);
	G2L["place_bg_dim"] = Instance.new("Frame", G2L["place_bg"]);
	G2L["place_bg_dim"].Name = "NAWindowShade";
	G2L["place_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["place_bg_dim"].BackgroundTransparency = 1;
	G2L["place_bg_dim"].BorderSizePixel = 0;
	G2L["place_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["place_bg_dim"].ZIndex = 0;
	G2L["place_bg_dim"].Active = false;
	G2L["place_bg_dim"].Selectable = false;
	G2L["place_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["place_bg_dim_edge"] = Instance.new("UICorner", G2L["place_bg_dim"]);
	G2L["place_bg_dim_edge"].CornerRadius = UDim.new(0, 10);
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.fromRGB(16, 17, 20)
	frame.BackgroundTransparency = 0.1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.Size = UDim2.new(0, 725, 0, 475)
	frame.Visible = false
	frame.ClipsDescendants = true
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame)
	frameSizeConstraint.MinSize = Vector2.new(320, 280)
	corner(frame, 6)
	stroke(frame, 1)
	local frameGradient = Instance.new("UIGradient", frame)
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
	})

	local topbar = Instance.new("Frame", frame)
	topbar.Name = "Topbar"
	topbar.BorderSizePixel = 0
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 27)
	topbar.BackgroundTransparency = 0.12
	topbar.Size = UDim2.new(1, 0, 0, 66)
	local topbarGradient = Instance.new("UIGradient", topbar)
	topbarGradient.Name = "TopbarGradient"
	topbarGradient.Rotation = 90
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
	})
	corner(topbar, 6)
	stroke(topbar, 1)

	local title = Instance.new("TextLabel", topbar)
	title.Name = "Title"
	local headerAccent = Instance.new("Frame", topbar)
	headerAccent.Name = "HeaderAccent"
	headerAccent.BorderSizePixel = 0
	headerAccent.BackgroundColor3 = Color3.fromRGB(155, 100, 255)
	headerAccent.AnchorPoint = Vector2.new(0, 0.5)
	headerAccent.Size = UDim2.new(0, 2, 0, 14)
	headerAccent.Position = UDim2.new(0, 6, 0, 18)
	corner(headerAccent, 1)
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0, 0)
	title.Position = UDim2.new(0, 16, 0, 3)
	title.Size = UDim2.new(0, 195, 0, 30)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = "Subplace Viewer"
	title.TextColor3 = Color3.fromRGB(242, 243, 248)
	title.TextSize = 15
	title.FontFace = semiboldFont

	local refresh = button(topbar, "Refresh", "Refresh", UDim2.new(0.42, -10, 0, 24), UDim2.new(0, 10, 0, 42), Color3.fromRGB(48, 42, 68))
	refresh.AnchorPoint = Vector2.new(0, 0.5)
	local minimize = button(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -68, 0, 16))
	minimize.AnchorPoint = Vector2.new(1, 0.5)
	minimize.BackgroundTransparency = 0.18
	minimize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	minimize.TextSize = 14
	local minimizeStroke = minimize:FindFirstChild("UIStroker")
	if minimizeStroke then minimizeStroke.Thickness = 1 end
	local maximize = button(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -38, 0, 16))
	maximize.AnchorPoint = Vector2.new(1, 0.5)
	maximize.BackgroundTransparency = 0.18
	maximize.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	maximize.TextSize = 14
	local maximizeStroke = maximize:FindFirstChild("UIStroker")
	if maximizeStroke then maximizeStroke.Thickness = 1 end
	local exit = button(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -8, 0, 16), Color3.fromRGB(60, 32, 39))
	exit.AnchorPoint = Vector2.new(1, 0.5)
	exit.BackgroundTransparency = 0.18
	exit.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	exit.TextSize = 14
	local exitStroke = exit:FindFirstChild("UIStroker")
	if exitStroke then exitStroke.Thickness = 1 end

	local container = Instance.new("Frame", frame)
	container.Name = "Container"
	container.BorderSizePixel = 0
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 27)
	container.BackgroundTransparency = 0.18
	container.AnchorPoint = Vector2.new(0.5, 1)
	container.Position = UDim2.new(0.5, 0, 1, -6)
	container.Size = UDim2.new(1, -12, 1, -78)
	container.ClipsDescendants = true
	corner(container, 4)
	local containerGradient = Instance.new("UIGradient", container)
	containerGradient.Rotation = 90
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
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
	search.TextSize = 12
	search.FontFace = regularFont
	search.Position = UDim2.new(0, 8, 0, 8)
	search.Size = UDim2.new(1, -16, 0, 28)
	corner(search, 5)
	stroke(search, 1.25)

	button(container, "Filter", "All Places", UDim2.new(0.31, -8, 0, 30), UDim2.new(0, 8, 0, 46))
	button(container, "Sort", "Sort: Name", UDim2.new(0.37, -8, 0, 30), UDim2.new(0.31, 4, 0, 46))
	button(container, "Current", "Current", UDim2.new(0.32, -12, 0, 30), UDim2.new(0.68, 4, 0, 46))

	local status = Instance.new("TextLabel", container)
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 8, 0, 66)
	status.Size = UDim2.new(1, -16, 0, 18)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Ready"
	status.TextColor3 = Color3.fromRGB(184, 188, 202)
	status.TextSize = 12
	status.FontFace = regularFont

	local list = Instance.new("ScrollingFrame", container)
	list.Name = "List"
	list.BorderSizePixel = 0
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 8, 0, 88)
	list.Size = UDim2.new(1, -24, 1, -94)
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()

	local layout = Instance.new("UIListLayout", list)
	layout.Name = "Layout"
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local padding = Instance.new("UIPadding", list)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 4)
end


do
	local root = G2L["1"]
	local accent = Color3.fromRGB(155, 100, 255)
	local regularFont = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	local semiboldFont = fontBold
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
	G2L["server_bg"] = Instance.new("ImageLabel", frame);
	G2L["server_bg"].Name = "NAWindowBackground";
	G2L["server_bg"].BackgroundTransparency = 1;
	G2L["server_bg"].BorderSizePixel = 0;
	G2L["server_bg"].Position = UDim2.fromScale(0, 0);
	G2L["server_bg"].Size = UDim2.fromScale(1, 1);
	G2L["server_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["server_bg"].ImageTransparency = 0;
	G2L["server_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["server_bg"].ZIndex = 0;
	G2L["server_bg"].Visible = false;
	G2L["server_bg"].Active = false;
	G2L["server_bg"].Selectable = false;
	G2L["server_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["server_bg_edge"] = Instance.new("UICorner", G2L["server_bg"]);
	G2L["server_bg_edge"].CornerRadius = UDim.new(0, 10);
	G2L["server_bg_dim"] = Instance.new("Frame", G2L["server_bg"]);
	G2L["server_bg_dim"].Name = "NAWindowShade";
	G2L["server_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["server_bg_dim"].BackgroundTransparency = 1;
	G2L["server_bg_dim"].BorderSizePixel = 0;
	G2L["server_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["server_bg_dim"].ZIndex = 0;
	G2L["server_bg_dim"].Active = false;
	G2L["server_bg_dim"].Selectable = false;
	G2L["server_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["server_bg_dim_edge"] = Instance.new("UICorner", G2L["server_bg_dim"]);
	G2L["server_bg_dim_edge"].CornerRadius = UDim.new(0, 10);
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.fromRGB(16, 17, 20)
	frame.BackgroundTransparency = 0.1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.Size = UDim2.new(0, 750, 0, 500)
	frame.Visible = false
	frame.ClipsDescendants = true
	local frameSizeConstraint = Instance.new("UISizeConstraint", frame)
	frameSizeConstraint.MinSize = Vector2.new(340, 300)
	corner(frame, 6)
	stroke(frame, 1)
	local frameGradient = Instance.new("UIGradient", frame)
	frameGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 21, 25)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 17, 20))
	})

	local topbar = Instance.new("Frame", frame)
	topbar.Name = "Topbar"
	topbar.BorderSizePixel = 0
	topbar.BackgroundColor3 = Color3.fromRGB(21, 22, 27)
	topbar.BackgroundTransparency = 0.12
	topbar.Size = UDim2.new(1, 0, 0, 74)
	local topbarGradient = Instance.new("UIGradient", topbar)
	topbarGradient.Rotation = 90
	topbarGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 29, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
	})
	corner(topbar, 6)
	stroke(topbar, 1)

	local title = Instance.new("TextLabel", topbar)
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0, 0)
	title.Position = UDim2.new(0, 16, 0, 3)
	title.Size = UDim2.new(0, 175, 0, 30)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = "Server List"
	title.TextColor3 = Color3.fromRGB(242, 243, 248)
	title.TextSize = 15
	title.FontFace = semiboldFont

	local minimize = button(topbar, "Minimize", "minus", UDim2.new(0, 24, 0, 24), UDim2.new(1, -68, 0, 16))
	minimize.AnchorPoint = Vector2.new(1, 0.5)
	minimize.FontFace = iconFont
	minimize.TextSize = 14
	local maximize = button(topbar, "Maximize", "square-corner-line", UDim2.new(0, 24, 0, 24), UDim2.new(1, -38, 0, 16))
	maximize.AnchorPoint = Vector2.new(1, 0.5)
	maximize.FontFace = iconFont
	maximize.TextSize = 14
	local exit = button(topbar, "Exit", "x", UDim2.new(0, 24, 0, 24), UDim2.new(1, -8, 0, 16), Color3.fromRGB(60, 32, 39))
	exit.AnchorPoint = Vector2.new(1, 0.5)
	exit.FontFace = iconFont
	exit.TextSize = 14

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
	placeId.Position = UDim2.new(0, 10, 0, 40)
	placeId.Size = UDim2.new(1, -226, 0, 24)
	corner(placeId, 5)
	stroke(placeId, 1.25)
	local placePad = Instance.new("UIPadding", placeId)
	placePad.PaddingLeft = UDim.new(0, 9)
	placePad.PaddingRight = UDim.new(0, 9)

	local current = button(topbar, "Current", "Current Place", UDim2.new(0, 96, 0, 24), UDim2.new(1, -206, 0, 40), Color3.fromRGB(48, 42, 68))
	local refresh = button(topbar, "Refresh", "Refresh", UDim2.new(0, 96, 0, 24), UDim2.new(1, -106, 0, 40), Color3.fromRGB(48, 42, 68))

	local container = Instance.new("Frame", frame)
	container.Name = "Container"
	container.BorderSizePixel = 0
	container.BackgroundColor3 = Color3.fromRGB(21, 22, 27)
	container.BackgroundTransparency = 0.18
	container.AnchorPoint = Vector2.new(0.5, 1)
	container.Position = UDim2.new(0.5, 0, 1, -6)
	container.Size = UDim2.new(1, -12, 1, -86)
	container.ClipsDescendants = true
	corner(container, 5)
	local containerGradient = Instance.new("UIGradient", container)
	containerGradient.Rotation = 90
	containerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 21, 25))
	})

	local controls = Instance.new("Frame", container)
	controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.Position = UDim2.new(0, 8, 0, 6)
	controls.Size = UDim2.new(1, -16, 0, 28)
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
	status.Position = UDim2.new(0, 8, 0, 40)
	status.Size = UDim2.new(1, -16, 0, 18)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = "Ready"
	status.TextColor3 = Color3.fromRGB(184, 188, 202)
	status.TextSize = 12
	status.FontFace = regularFont

	local list = Instance.new("ScrollingFrame", container)
	list.Name = "List"
	list.BorderSizePixel = 0
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 8, 0, 64)
	list.Size = UDim2.new(1, -24, 1, -70)
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y

	local layout = Instance.new("UIListLayout", list)
	layout.Name = "Layout"
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local padding = Instance.new("UIPadding", list)
	padding.Name = "Padding"
	padding.PaddingTop = UDim.new(0, 2)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 2)
	padding.PaddingRight = UDim.new(0, 6)
end
G2L["nachat"] = Instance.new("Frame", G2L["1"]);
G2L["nachat"].Name = "NAChatUI";
G2L["nachat"].BorderSizePixel = 0;
G2L["nachat"].BackgroundTransparency = 0.02;
G2L["nachat"].ClipsDescendants = true;
G2L["nachat"].Visible = false;
G2L["nachat"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["nachat"].Size = UDim2.fromOffset(760, 495);
G2L["nachat"].Position = UDim2.fromScale(0.5, 0.5);
G2L["nachat"].BackgroundColor3 = Color3.fromRGB(16, 17, 20);
G2L["nachat_corner"] = Instance.new("UICorner", G2L["nachat"]);
G2L["nachat_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_stroke"] = Instance.new("UIStroke", G2L["nachat"]);
G2L["nachat_stroke"].Name = "UIStroker";
G2L["nachat_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_stroke"].Thickness = 1;
G2L["nachat_stroke"].Transparency = 0.38;
G2L["nachat_limit"] = Instance.new("UISizeConstraint", G2L["nachat"]);
G2L["nachat_limit"].Name = "WindowSizeConstraint";
G2L["nachat_limit"].MinSize = Vector2.new(260, 180);
G2L["nachat_bg"] = Instance.new("ImageLabel", G2L["nachat"]);
G2L["nachat_bg"].Name = "NAWindowBackground";
G2L["nachat_bg"].Size = UDim2.fromScale(1, 1);
G2L["nachat_bg"].BorderSizePixel = 0;
G2L["nachat_bg"].BackgroundTransparency = 1;
G2L["nachat_bg"].ScaleType = Enum.ScaleType.Crop;
G2L["nachat_bg"].Visible = false;
G2L["nachat_bg"].ZIndex = 0;
G2L["nachat_bg"].Active = false;
G2L["nachat_bg"].Selectable = false;
G2L["nachat_bg_corner"] = Instance.new("UICorner", G2L["nachat_bg"]);
G2L["nachat_bg_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["nachat_shade"] = Instance.new("Frame", G2L["nachat_bg"]);
G2L["nachat_shade"].Name = "NAWindowShade";
G2L["nachat_shade"].BorderSizePixel = 0;
G2L["nachat_shade"].BackgroundTransparency = 1;
G2L["nachat_shade"].ZIndex = 0;
G2L["nachat_shade"].Active = false;
G2L["nachat_shade"].Selectable = false;
G2L["nachat_shade"].Size = UDim2.fromScale(1, 1);
G2L["nachat_shade"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
G2L["nachat_shade_corner"] = Instance.new("UICorner", G2L["nachat_shade"]);
G2L["nachat_shade_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_shade"]:SetAttribute("NAWindowBackgroundLayer", true);
G2L["nachat_top"] = Instance.new("Frame", G2L["nachat"]);
G2L["nachat_top"].Name = "Topbar";
G2L["nachat_top"].BorderSizePixel = 0;
G2L["nachat_top"].BackgroundTransparency = 0;
G2L["nachat_top"].ZIndex = 5;
G2L["nachat_top"].Size = UDim2.new(1, 0, 0, 40);
G2L["nachat_top"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["nachat_top_corner"] = Instance.new("UICorner", G2L["nachat_top"]);
G2L["nachat_top_corner"].CornerRadius = UDim.new(0,0);
G2L["nachat_top_stroke"] = Instance.new("UIStroke", G2L["nachat_top"]);
G2L["nachat_top_stroke"].Name = "UIStroker";
G2L["nachat_top_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_top_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_top_stroke"].Thickness = 1;
G2L["nachat_top_stroke"].Transparency = 0.38;
G2L["nachat_title"] = Instance.new("TextLabel", G2L["nachat_top"]);
G2L["nachat_title"].Name = "Title";
G2L["nachat_title"].BorderSizePixel = 0;
G2L["nachat_title"].FontFace = fontMed;
G2L["nachat_title"].TextSize = 15;
G2L["nachat_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_title"].Text = "NA Chat";
G2L["nachat_title"].Size = UDim2.new(0.82, -172, 1, 0);
G2L["nachat_title"].Position = UDim2.fromScale(0.5, 0.5);
G2L["nachat_title"].BackgroundTransparency = 1;
G2L["nachat_title"].AnchorPoint = Vector2.new(0.5, 0.5);
G2L["nachat_title"].TextXAlignment = Enum.TextXAlignment.Center;
G2L["nachat_title_width"] = Instance.new("UISizeConstraint", G2L["nachat_title"]);
G2L["nachat_title_width"].MaxSize = Vector2.new(140, 40);
G2L["nachat_title"].TextScaled = true;
G2L["nachat_title_text_size"] = Instance.new("UITextSizeConstraint", G2L["nachat_title"]);
G2L["nachat_title_text_size"].MinTextSize = 9;
G2L["nachat_title_text_size"].MaxTextSize = 15;
G2L["nachat_tr"] = Instance.new("Frame", G2L["nachat_top"]);
G2L["nachat_tr"].Name = "Translation";
G2L["nachat_tr"].BorderSizePixel = 0;
G2L["nachat_tr"].BackgroundTransparency = 1;
G2L["nachat_tr"].AnchorPoint = Vector2.new(0, 0.5);
G2L["nachat_tr"].Size = UDim2.new(0.09, 72, 0, 28);
G2L["nachat_tr"].Position = UDim2.new(0, 8, 0.5, 0);
G2L["nachat_tr_width"] = Instance.new("UISizeConstraint", G2L["nachat_tr"]);
G2L["nachat_tr_width"].MaxSize = Vector2.new(138, 28);
G2L["nachat_lang"] = Instance.new("TextBox", G2L["nachat_tr"]);
G2L["nachat_lang"].Name = "NAChatTranslateInput";
G2L["nachat_lang"].BorderSizePixel = 0;
G2L["nachat_lang"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_lang"].TextSize = 14;
G2L["nachat_lang"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_lang"].Text = "EN";
G2L["nachat_lang"].Size = UDim2.new(0.4, -1, 1, 0);
G2L["nachat_lang"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_lang"].BackgroundTransparency = 0.04;
G2L["nachat_lang"].ClearTextOnFocus = false;
G2L["nachat_lang"].PlaceholderText = "Lang";
G2L["nachat_lang"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_lang_corner"] = Instance.new("UICorner", G2L["nachat_lang"]);
G2L["nachat_lang_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_lang_stroke"] = Instance.new("UIStroke", G2L["nachat_lang"]);
G2L["nachat_lang_stroke"].Name = "UIStroker";
G2L["nachat_lang_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_lang_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_lang_stroke"].Thickness = 1;
G2L["nachat_lang_stroke"].Transparency = 0.38;
G2L["nachat_lang"].TextScaled = true;
G2L["nachat_lang_text_size"] = Instance.new("UITextSizeConstraint", G2L["nachat_lang"]);
G2L["nachat_lang_text_size"].MinTextSize = 8;
G2L["nachat_lang_text_size"].MaxTextSize = 14;
G2L["nachat_translate"] = Instance.new("TextButton", G2L["nachat_tr"]);
G2L["nachat_translate"].Name = "NAChatTranslate";
G2L["nachat_translate"].BorderSizePixel = 0;
G2L["nachat_translate"].FontFace = fontBold;
G2L["nachat_translate"].TextSize = 14;
G2L["nachat_translate"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_translate"].Text = "Translate";
G2L["nachat_translate"].Size = UDim2.new(0.6, -5, 1, 0);
G2L["nachat_translate"].Position = UDim2.fromScale(1, 0);
G2L["nachat_translate"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_translate"].BackgroundTransparency = 0.06;
G2L["nachat_translate"].AutoButtonColor = false;
G2L["nachat_translate"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_translate_corner"] = Instance.new("UICorner", G2L["nachat_translate"]);
G2L["nachat_translate_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_translate_stroke"] = Instance.new("UIStroke", G2L["nachat_translate"]);
G2L["nachat_translate_stroke"].Name = "UIStroker";
G2L["nachat_translate_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_translate_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_translate_stroke"].Thickness = 1;
G2L["nachat_translate_stroke"].Transparency = 0.38;
G2L["nachat_translate"].AnchorPoint = Vector2.new(1, 0);
G2L["nachat_translate"].TextScaled = true;
G2L["nachat_translate_text_size"] = Instance.new("UITextSizeConstraint", G2L["nachat_translate"]);
G2L["nachat_translate_text_size"].MinTextSize = 8;
G2L["nachat_translate_text_size"].MaxTextSize = 14;
G2L["nachat_min"] = Instance.new("TextButton", G2L["nachat_top"]);
G2L["nachat_min"].Name = "Minimize";
G2L["nachat_min"].BorderSizePixel = 0;
G2L["nachat_min"].TextSize = 16;
G2L["nachat_min"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_min"].Text = "minus";
G2L["nachat_min"].Size = UDim2.new(0,29,0,29);
G2L["nachat_min"].Position = UDim2.new(1,-68,0.5,0);
G2L["nachat_min"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_min"].BackgroundTransparency = 1;
G2L["nachat_min"].AutoButtonColor = false;
G2L["nachat_min"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_min_corner"] = Instance.new("UICorner", G2L["nachat_min"]);
G2L["nachat_min_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_min_stroke"] = Instance.new("UIStroke", G2L["nachat_min"]);
G2L["nachat_min_stroke"].Name = "UIStroker";
G2L["nachat_min_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_min_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_min_stroke"].Thickness = 1;
G2L["nachat_min_stroke"].Transparency = 0.38;
G2L["nachat_min"].AnchorPoint = Vector2.new(1, 0.5);
G2L["nachat_min"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_max"] = Instance.new("TextButton", G2L["nachat_top"]);
G2L["nachat_max"].Name = "Maximize";
G2L["nachat_max"].BorderSizePixel = 0;
G2L["nachat_max"].TextSize = 16;
G2L["nachat_max"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_max"].Text = "square-corner-line";
G2L["nachat_max"].Size = UDim2.new(0,29,0,29);
G2L["nachat_max"].Position = UDim2.new(1,-36,0.5,0);
G2L["nachat_max"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_max"].BackgroundTransparency = 1;
G2L["nachat_max"].AutoButtonColor = false;
G2L["nachat_max"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_max_corner"] = Instance.new("UICorner", G2L["nachat_max"]);
G2L["nachat_max_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_max_stroke"] = Instance.new("UIStroke", G2L["nachat_max"]);
G2L["nachat_max_stroke"].Name = "UIStroker";
G2L["nachat_max_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_max_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_max_stroke"].Thickness = 1;
G2L["nachat_max_stroke"].Transparency = 0.38;
G2L["nachat_max"].AnchorPoint = Vector2.new(1, 0.5);
G2L["nachat_max"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_exit"] = Instance.new("TextButton", G2L["nachat_top"]);
G2L["nachat_exit"].Name = "Exit";
G2L["nachat_exit"].BorderSizePixel = 0;
G2L["nachat_exit"].TextSize = 16;
G2L["nachat_exit"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_exit"].Text = "x";
G2L["nachat_exit"].Size = UDim2.new(0,29,0,29);
G2L["nachat_exit"].Position = UDim2.new(1,-4,0.5,0);
G2L["nachat_exit"].BackgroundColor3 = Color3.fromRGB(60, 32, 39);
G2L["nachat_exit"].BackgroundTransparency = 1;
G2L["nachat_exit"].AutoButtonColor = false;
G2L["nachat_exit"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_exit_corner"] = Instance.new("UICorner", G2L["nachat_exit"]);
G2L["nachat_exit_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_exit_stroke"] = Instance.new("UIStroke", G2L["nachat_exit"]);
G2L["nachat_exit_stroke"].Name = "UIStroker";
G2L["nachat_exit_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_exit_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_exit_stroke"].Thickness = 1;
G2L["nachat_exit_stroke"].Transparency = 0.38;
G2L["nachat_exit"].AnchorPoint = Vector2.new(1, 0.5);
G2L["nachat_exit"].FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_tabs"] = Instance.new("ScrollingFrame", G2L["nachat"]);
G2L["nachat_tabs"].Name = "Tabs";
G2L["nachat_tabs"].BorderSizePixel = 0;
G2L["nachat_tabs"].BackgroundTransparency = 0.06;
G2L["nachat_tabs"].ScrollBarThickness = 3;
G2L["nachat_tabs"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_tabs"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_tabs"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_tabs"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["nachat_tabs"].Size = UDim2.new(0.09, 40, 1, -54);
G2L["nachat_tabs"].Position = UDim2.fromOffset(6, 46);
G2L["nachat_tabs"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["nachat_tabs_corner"] = Instance.new("UICorner", G2L["nachat_tabs"]);
G2L["nachat_tabs_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_tabs_stroke"] = Instance.new("UIStroke", G2L["nachat_tabs"]);
G2L["nachat_tabs_stroke"].Name = "UIStroker";
G2L["nachat_tabs_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_tabs_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_tabs_stroke"].Thickness = 1;
G2L["nachat_tabs_stroke"].Transparency = 0.38;
G2L["nachat_tabs_pad"] = Instance.new("UIPadding", G2L["nachat_tabs"]);
G2L["nachat_tabs_pad"].PaddingLeft = UDim.new(0, 4);
G2L["nachat_tabs_pad"].PaddingTop = UDim.new(0, 4);
G2L["nachat_tabs_pad"].PaddingRight = UDim.new(0, 4);
G2L["nachat_tabs_pad"].PaddingBottom = UDim.new(0, 4);
G2L["nachat_tabs_list"] = Instance.new("UIListLayout", G2L["nachat_tabs"]);
G2L["nachat_tabs_list"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_tabs_list"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_tabs_list"].Padding = UDim.new(0, 5);
G2L["nachat_tab_chat"] = Instance.new("TextButton", G2L["nachat_tabs"]);
G2L["nachat_tab_chat"].Name = "ChatTab";
G2L["nachat_tab_chat"].BorderSizePixel = 0;
G2L["nachat_tab_chat"].FontFace = fontBold;
G2L["nachat_tab_chat"].TextSize = 12;
G2L["nachat_tab_chat"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_tab_chat"].Text = "Chat";
G2L["nachat_tab_chat"].Size = UDim2.new(1, -2, 0, 36);
G2L["nachat_tab_chat"].BackgroundColor3 = Color3.fromRGB(72, 54, 126);
G2L["nachat_tab_chat"].BackgroundTransparency = 0.08;
G2L["nachat_tab_chat"].AutoButtonColor = false;
G2L["nachat_tab_chat"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_tab_chat_corner"] = Instance.new("UICorner", G2L["nachat_tab_chat"]);
G2L["nachat_tab_chat_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_tab_chat_stroke"] = Instance.new("UIStroke", G2L["nachat_tab_chat"]);
G2L["nachat_tab_chat_stroke"].Name = "UIStroker";
G2L["nachat_tab_chat_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_tab_chat_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_tab_chat_stroke"].Thickness = 1;
G2L["nachat_tab_chat_stroke"].Transparency = 0.38;
G2L["nachat_tab_chat"].LayoutOrder = 1;
G2L["nachat_tab_users"] = Instance.new("TextButton", G2L["nachat_tabs"]);
G2L["nachat_tab_users"].Name = "UsersTab";
G2L["nachat_tab_users"].BorderSizePixel = 0;
G2L["nachat_tab_users"].FontFace = fontBold;
G2L["nachat_tab_users"].TextSize = 12;
G2L["nachat_tab_users"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_tab_users"].Text = "Users";
G2L["nachat_tab_users"].Size = UDim2.new(1, -2, 0, 36);
G2L["nachat_tab_users"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_tab_users"].BackgroundTransparency = 0.06;
G2L["nachat_tab_users"].AutoButtonColor = false;
G2L["nachat_tab_users"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_tab_users_corner"] = Instance.new("UICorner", G2L["nachat_tab_users"]);
G2L["nachat_tab_users_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_tab_users_stroke"] = Instance.new("UIStroke", G2L["nachat_tab_users"]);
G2L["nachat_tab_users_stroke"].Name = "UIStroker";
G2L["nachat_tab_users_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_tab_users_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_tab_users_stroke"].Thickness = 1;
G2L["nachat_tab_users_stroke"].Transparency = 0.38;
G2L["nachat_tab_users"].LayoutOrder = 2;
G2L["nachat_tab_admin"] = Instance.new("TextButton", G2L["nachat_tabs"]);
G2L["nachat_tab_admin"].Name = "AdminTab";
G2L["nachat_tab_admin"].BorderSizePixel = 0;
G2L["nachat_tab_admin"].FontFace = fontBold;
G2L["nachat_tab_admin"].TextSize = 12;
G2L["nachat_tab_admin"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_tab_admin"].Text = "Admin";
G2L["nachat_tab_admin"].Size = UDim2.new(1, -2, 0, 36);
G2L["nachat_tab_admin"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_tab_admin"].BackgroundTransparency = 0.06;
G2L["nachat_tab_admin"].AutoButtonColor = false;
G2L["nachat_tab_admin"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_tab_admin_corner"] = Instance.new("UICorner", G2L["nachat_tab_admin"]);
G2L["nachat_tab_admin_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_tab_admin_stroke"] = Instance.new("UIStroke", G2L["nachat_tab_admin"]);
G2L["nachat_tab_admin_stroke"].Name = "UIStroker";
G2L["nachat_tab_admin_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_tab_admin_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_tab_admin_stroke"].Thickness = 1;
G2L["nachat_tab_admin_stroke"].Transparency = 0.38;
G2L["nachat_tab_admin"].LayoutOrder = 3;
G2L["nachat_tab_admin"].Visible = false;
G2L["nachat_tab_settings"] = Instance.new("TextButton", G2L["nachat_tabs"]);
G2L["nachat_tab_settings"].Name = "Settings";
G2L["nachat_tab_settings"].BorderSizePixel = 0;
G2L["nachat_tab_settings"].FontFace = fontBold;
G2L["nachat_tab_settings"].TextSize = 12;
G2L["nachat_tab_settings"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_tab_settings"].Text = "Settings";
G2L["nachat_tab_settings"].Size = UDim2.new(1, -2, 0, 36);
G2L["nachat_tab_settings"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_tab_settings"].BackgroundTransparency = 0.06;
G2L["nachat_tab_settings"].AutoButtonColor = false;
G2L["nachat_tab_settings"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_tab_settings_corner"] = Instance.new("UICorner", G2L["nachat_tab_settings"]);
G2L["nachat_tab_settings_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_tab_settings_stroke"] = Instance.new("UIStroke", G2L["nachat_tab_settings"]);
G2L["nachat_tab_settings_stroke"].Name = "UIStroker";
G2L["nachat_tab_settings_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_tab_settings_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_tab_settings_stroke"].Thickness = 1;
G2L["nachat_tab_settings_stroke"].Transparency = 0.38;
G2L["nachat_tab_settings"].LayoutOrder = 4;
G2L["nachat_body"] = Instance.new("Frame", G2L["nachat"]);
G2L["nachat_body"].Name = "Container";
G2L["nachat_body"].BorderSizePixel = 0;
G2L["nachat_body"].BackgroundTransparency = 0;
G2L["nachat_body"].ClipsDescendants = true;
G2L["nachat_body"].Size = UDim2.new(0.91, -60, 1, -54);
G2L["nachat_body"].Position = UDim2.new(0.09, 54, 0, 46);
G2L["nachat_body"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["nachat_body_corner"] = Instance.new("UICorner", G2L["nachat_body"]);
G2L["nachat_body_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_body_stroke"] = Instance.new("UIStroke", G2L["nachat_body"]);
G2L["nachat_body_stroke"].Name = "UIStroker";
G2L["nachat_body_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_body_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_body_stroke"].Thickness = 1;
G2L["nachat_body_stroke"].Transparency = 0.38;
G2L["nachat_tools"] = Instance.new("Frame", G2L["nachat_body"]);
G2L["nachat_tools"].Name = "ToolsBar";
G2L["nachat_tools"].BorderSizePixel = 0;
G2L["nachat_tools"].BackgroundTransparency = 1;
G2L["nachat_tools"].Size = UDim2.new(1, -12, 0, 32);
G2L["nachat_tools"].Position = UDim2.fromOffset(6, 6);
G2L["nachat_group"] = Instance.new("TextButton", G2L["nachat_tools"]);
G2L["nachat_group"].Name = "NAChatGroups";
G2L["nachat_group"].BorderSizePixel = 0;
G2L["nachat_group"].FontFace = fontBold;
G2L["nachat_group"].TextSize = 12;
G2L["nachat_group"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group"].Text = "Public Chat";
G2L["nachat_group"].Size = UDim2.new(1, -56, 1, 0);
G2L["nachat_group"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_group"].BackgroundTransparency = 0.06;
G2L["nachat_group"].AutoButtonColor = false;
G2L["nachat_group"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_group_corner"] = Instance.new("UICorner", G2L["nachat_group"]);
G2L["nachat_group_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_stroke"] = Instance.new("UIStroke", G2L["nachat_group"]);
G2L["nachat_group_stroke"].Name = "UIStroker";
G2L["nachat_group_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_stroke"].Thickness = 1;
G2L["nachat_group_stroke"].Transparency = 0.38;
G2L["nachat_clear"] = Instance.new("TextButton", G2L["nachat_tools"]);
G2L["nachat_clear"].Name = "ClearChat";
G2L["nachat_clear"].BorderSizePixel = 0;
G2L["nachat_clear"].FontFace = fontBold;
G2L["nachat_clear"].TextSize = 12;
G2L["nachat_clear"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_clear"].Text = "Clear";
G2L["nachat_clear"].Size = UDim2.fromOffset(49, 32);
G2L["nachat_clear"].Position = UDim2.fromScale(1, 0);
G2L["nachat_clear"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_clear"].BackgroundTransparency = 0.06;
G2L["nachat_clear"].AutoButtonColor = false;
G2L["nachat_clear"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_clear_corner"] = Instance.new("UICorner", G2L["nachat_clear"]);
G2L["nachat_clear_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_clear_stroke"] = Instance.new("UIStroke", G2L["nachat_clear"]);
G2L["nachat_clear_stroke"].Name = "UIStroker";
G2L["nachat_clear_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_clear_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_clear_stroke"].Thickness = 1;
G2L["nachat_clear_stroke"].Transparency = 0.38;
G2L["nachat_clear"].AnchorPoint = Vector2.new(1, 0);
G2L["nachat_messages"] = Instance.new("ScrollingFrame", G2L["nachat_body"]);
G2L["nachat_messages"].Name = "ChatScroll";
G2L["nachat_messages"].BorderSizePixel = 0;
G2L["nachat_messages"].BackgroundTransparency = 1;
G2L["nachat_messages"].ScrollBarThickness = 3;
G2L["nachat_messages"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_messages"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_messages"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_messages"].Size = UDim2.new(1, -12, 1, -112);
G2L["nachat_messages"].Position = UDim2.fromOffset(6, 43);
G2L["nachat_message_list"] = Instance.new("UIListLayout", G2L["nachat_messages"]);
G2L["nachat_message_list"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_message_list"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_message_list"].Padding = UDim.new(0, 4);
G2L["nachat_message_list"].VerticalAlignment = Enum.VerticalAlignment.Bottom;
G2L["nachat_search"] = Instance.new("TextBox", G2L["nachat_body"]);
G2L["nachat_search"].Name = "UsersSearch";
G2L["nachat_search"].BorderSizePixel = 0;
G2L["nachat_search"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_search"].TextSize = 14;
G2L["nachat_search"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_search"].Text = "";
G2L["nachat_search"].Size = UDim2.new(1, -12, 0, 32);
G2L["nachat_search"].Position = UDim2.fromOffset(6, 6);
G2L["nachat_search"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_search"].BackgroundTransparency = 0.04;
G2L["nachat_search"].ClearTextOnFocus = false;
G2L["nachat_search"].PlaceholderText = "Search users...";
G2L["nachat_search"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_search_corner"] = Instance.new("UICorner", G2L["nachat_search"]);
G2L["nachat_search_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_search_stroke"] = Instance.new("UIStroke", G2L["nachat_search"]);
G2L["nachat_search_stroke"].Name = "UIStroker";
G2L["nachat_search_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_search_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_search_stroke"].Thickness = 1;
G2L["nachat_search_stroke"].Transparency = 0.38;
G2L["nachat_search"].Visible = false;
G2L["nachat_users"] = Instance.new("ScrollingFrame", G2L["nachat_body"]);
G2L["nachat_users"].Name = "UsersScroll";
G2L["nachat_users"].BorderSizePixel = 0;
G2L["nachat_users"].BackgroundTransparency = 1;
G2L["nachat_users"].ScrollBarThickness = 3;
G2L["nachat_users"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_users"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_users"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_users"].Visible = false;
G2L["nachat_users"].Size = UDim2.new(1, -12, 1, -50);
G2L["nachat_users"].Position = UDim2.fromOffset(6, 44);
G2L["nachat_user_list"] = Instance.new("UIListLayout", G2L["nachat_users"]);
G2L["nachat_user_list"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_user_list"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_user_list"].Padding = UDim.new(0, 6);
G2L["nachat_msgbar"] = Instance.new("Frame", G2L["nachat_body"]);
G2L["nachat_msgbar"].Name = "MessageBar";
G2L["nachat_msgbar"].BorderSizePixel = 0;
G2L["nachat_msgbar"].BackgroundTransparency = 0.06;
G2L["nachat_msgbar"].AnchorPoint = Vector2.new(0, 1);
G2L["nachat_msgbar"].Size = UDim2.new(1, -12, 0, 58);
G2L["nachat_msgbar"].Position = UDim2.new(0, 6, 1, -6);
G2L["nachat_msgbar"].BackgroundColor3 = Color3.fromRGB(21, 22, 27);
G2L["nachat_msgbar_corner"] = Instance.new("UICorner", G2L["nachat_msgbar"]);
G2L["nachat_msgbar_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_msgbar_stroke"] = Instance.new("UIStroke", G2L["nachat_msgbar"]);
G2L["nachat_msgbar_stroke"].Name = "UIStroker";
G2L["nachat_msgbar_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_msgbar_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_msgbar_stroke"].Thickness = 1;
G2L["nachat_msgbar_stroke"].Transparency = 0.38;
G2L["nachat_status"] = Instance.new("TextLabel", G2L["nachat_msgbar"]);
G2L["nachat_status"].Name = "ChatStatus";
G2L["nachat_status"].BorderSizePixel = 0;
G2L["nachat_status"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_status"].TextSize = 12;
G2L["nachat_status"].TextColor3 = Color3.fromRGB(206, 209, 220);
G2L["nachat_status"].Text = "NA Chat: Connecting...";
G2L["nachat_status"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_status"].Size = UDim2.new(1, -12, 0, 16);
G2L["nachat_status"].Position = UDim2.fromOffset(6, 3);
G2L["nachat_status"].BackgroundTransparency = 1;
G2L["nachat_status"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_input"] = Instance.new("TextBox", G2L["nachat_msgbar"]);
G2L["nachat_input"].Name = "ChatInput";
G2L["nachat_input"].BorderSizePixel = 0;
G2L["nachat_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_input"].TextSize = 15;
G2L["nachat_input"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_input"].Text = "";
G2L["nachat_input"].Size = UDim2.new(1, -67, 0, 32);
G2L["nachat_input"].Position = UDim2.new(0, 5, 1, -5);
G2L["nachat_input"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_input"].BackgroundTransparency = 0.04;
G2L["nachat_input"].ClearTextOnFocus = false;
G2L["nachat_input"].PlaceholderText = "Send a message (/w name)...";
G2L["nachat_input"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_input_corner"] = Instance.new("UICorner", G2L["nachat_input"]);
G2L["nachat_input_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_input_stroke"] = Instance.new("UIStroke", G2L["nachat_input"]);
G2L["nachat_input_stroke"].Name = "UIStroker";
G2L["nachat_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_input_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_input_stroke"].Thickness = 1;
G2L["nachat_input_stroke"].Transparency = 0.38;
G2L["nachat_input"].AnchorPoint = Vector2.new(0, 1);
G2L["nachat_send"] = Instance.new("TextButton", G2L["nachat_msgbar"]);
G2L["nachat_send"].Name = "SendButton";
G2L["nachat_send"].BorderSizePixel = 0;
G2L["nachat_send"].FontFace = fontBold;
G2L["nachat_send"].TextSize = 14;
G2L["nachat_send"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_send"].Text = "Send";
G2L["nachat_send"].Size = UDim2.fromOffset(52, 32);
G2L["nachat_send"].Position = UDim2.new(1, -5, 1, -5);
G2L["nachat_send"].BackgroundColor3 = Color3.fromRGB(72, 54, 126);
G2L["nachat_send"].BackgroundTransparency = 0.08;
G2L["nachat_send"].AutoButtonColor = false;
G2L["nachat_send"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_send_corner"] = Instance.new("UICorner", G2L["nachat_send"]);
G2L["nachat_send_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_send_stroke"] = Instance.new("UIStroke", G2L["nachat_send"]);
G2L["nachat_send_stroke"].Name = "UIStroker";
G2L["nachat_send_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_send_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_send_stroke"].Thickness = 1;
G2L["nachat_send_stroke"].Transparency = 0.38;
G2L["nachat_send"].AnchorPoint = Vector2.new(1, 1);
G2L["nachat_settings"] = Instance.new("ScrollingFrame", G2L["nachat_body"]);
G2L["nachat_settings"].Name = "NAChatSettings";
G2L["nachat_settings"].BorderSizePixel = 0;
G2L["nachat_settings"].BackgroundTransparency = 1;
G2L["nachat_settings"].ScrollBarThickness = 3;
G2L["nachat_settings"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_settings"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_settings"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_settings"].Visible = false;
G2L["nachat_settings"].Size = UDim2.new(1, -8, 1, -8);
G2L["nachat_settings"].Position = UDim2.fromOffset(4, 4);
G2L["nachat_settings"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["nachat_settings_status"] = Instance.new("TextLabel", G2L["nachat_settings"]);
G2L["nachat_settings_status"].Name = "ChatStatus";
G2L["nachat_settings_status"].BorderSizePixel = 0;
G2L["nachat_settings_status"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_settings_status"].TextSize = 12;
G2L["nachat_settings_status"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_settings_status"].Text = "NA Chat: Connecting...";
G2L["nachat_settings_status"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_settings_status"].Size = UDim2.new(1, -20, 0, 33);
G2L["nachat_settings_status"].Position = UDim2.fromOffset(10, 4);
G2L["nachat_settings_status"].BackgroundTransparency = 1;
G2L["nachat_settings_status"].TextWrapped = true;
G2L["nachat_reconnect"] = Instance.new("TextButton", G2L["nachat_settings"]);
G2L["nachat_reconnect"].Name = "ReconnectButton";
G2L["nachat_reconnect"].BorderSizePixel = 0;
G2L["nachat_reconnect"].FontFace = fontBold;
G2L["nachat_reconnect"].TextSize = 12;
G2L["nachat_reconnect"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_reconnect"].Text = "Reconnect";
G2L["nachat_reconnect"].Size = UDim2.new(1, -20, 0, 32);
G2L["nachat_reconnect"].Position = UDim2.fromOffset(10, 42);
G2L["nachat_reconnect"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_reconnect"].BackgroundTransparency = 0.06;
G2L["nachat_reconnect"].AutoButtonColor = false;
G2L["nachat_reconnect"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_reconnect_corner"] = Instance.new("UICorner", G2L["nachat_reconnect"]);
G2L["nachat_reconnect_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_reconnect_stroke"] = Instance.new("UIStroke", G2L["nachat_reconnect"]);
G2L["nachat_reconnect_stroke"].Name = "UIStroker";
G2L["nachat_reconnect_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_reconnect_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_reconnect_stroke"].Thickness = 1;
G2L["nachat_reconnect_stroke"].Transparency = 0.38;
G2L["nachat_disconnect"] = Instance.new("TextButton", G2L["nachat_settings"]);
G2L["nachat_disconnect"].Name = "DisconnectButton";
G2L["nachat_disconnect"].BorderSizePixel = 0;
G2L["nachat_disconnect"].FontFace = fontBold;
G2L["nachat_disconnect"].TextSize = 12;
G2L["nachat_disconnect"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_disconnect"].Text = "Disconnect";
G2L["nachat_disconnect"].Size = UDim2.new(1, -20, 0, 32);
G2L["nachat_disconnect"].Position = UDim2.fromOffset(10, 80);
G2L["nachat_disconnect"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_disconnect"].BackgroundTransparency = 0.06;
G2L["nachat_disconnect"].AutoButtonColor = false;
G2L["nachat_disconnect"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_disconnect_corner"] = Instance.new("UICorner", G2L["nachat_disconnect"]);
G2L["nachat_disconnect_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_disconnect_stroke"] = Instance.new("UIStroke", G2L["nachat_disconnect"]);
G2L["nachat_disconnect_stroke"].Name = "UIStroker";
G2L["nachat_disconnect_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_disconnect_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_disconnect_stroke"].Thickness = 1;
G2L["nachat_disconnect_stroke"].Transparency = 0.38;
G2L["nachat_visibility"] = Instance.new("TextButton", G2L["nachat_settings"]);
G2L["nachat_visibility"].Name = "Visibility";
G2L["nachat_visibility"].BorderSizePixel = 0;
G2L["nachat_visibility"].FontFace = fontBold;
G2L["nachat_visibility"].TextSize = 12;
G2L["nachat_visibility"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_visibility"].Text = "Visibility";
G2L["nachat_visibility"].Size = UDim2.new(1, -20, 0, 32);
G2L["nachat_visibility"].Position = UDim2.fromOffset(10, 118);
G2L["nachat_visibility"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_visibility"].BackgroundTransparency = 0.06;
G2L["nachat_visibility"].AutoButtonColor = false;
G2L["nachat_visibility"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_visibility_corner"] = Instance.new("UICorner", G2L["nachat_visibility"]);
G2L["nachat_visibility_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_visibility_stroke"] = Instance.new("UIStroke", G2L["nachat_visibility"]);
G2L["nachat_visibility_stroke"].Name = "UIStroker";
G2L["nachat_visibility_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_visibility_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_visibility_stroke"].Thickness = 1;
G2L["nachat_visibility_stroke"].Transparency = 0.38;
G2L["nachat_activity"] = Instance.new("TextButton", G2L["nachat_settings"]);
G2L["nachat_activity"].Name = "GameActivity";
G2L["nachat_activity"].BorderSizePixel = 0;
G2L["nachat_activity"].FontFace = fontBold;
G2L["nachat_activity"].TextSize = 12;
G2L["nachat_activity"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_activity"].Text = "Activity";
G2L["nachat_activity"].Size = UDim2.new(1, -20, 0, 32);
G2L["nachat_activity"].Position = UDim2.fromOffset(10, 156);
G2L["nachat_activity"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_activity"].BackgroundTransparency = 0.06;
G2L["nachat_activity"].AutoButtonColor = false;
G2L["nachat_activity"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_activity_corner"] = Instance.new("UICorner", G2L["nachat_activity"]);
G2L["nachat_activity_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_activity_stroke"] = Instance.new("UIStroke", G2L["nachat_activity"]);
G2L["nachat_activity_stroke"].Name = "UIStroker";
G2L["nachat_activity_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_activity_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_activity_stroke"].Thickness = 1;
G2L["nachat_activity_stroke"].Transparency = 0.38;
G2L["nachat_dmnotifs"] = Instance.new("TextButton", G2L["nachat_settings"]);
G2L["nachat_dmnotifs"].Name = "DMNotifs";
G2L["nachat_dmnotifs"].BorderSizePixel = 0;
G2L["nachat_dmnotifs"].FontFace = fontBold;
G2L["nachat_dmnotifs"].TextSize = 12;
G2L["nachat_dmnotifs"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_dmnotifs"].Text = "DM Notifications";
G2L["nachat_dmnotifs"].Size = UDim2.new(1, -20, 0, 32);
G2L["nachat_dmnotifs"].Position = UDim2.fromOffset(10, 194);
G2L["nachat_dmnotifs"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_dmnotifs"].BackgroundTransparency = 0.06;
G2L["nachat_dmnotifs"].AutoButtonColor = false;
G2L["nachat_dmnotifs"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_dmnotifs_corner"] = Instance.new("UICorner", G2L["nachat_dmnotifs"]);
G2L["nachat_dmnotifs_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_dmnotifs_stroke"] = Instance.new("UIStroke", G2L["nachat_dmnotifs"]);
G2L["nachat_dmnotifs_stroke"].Name = "UIStroker";
G2L["nachat_dmnotifs_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_dmnotifs_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_dmnotifs_stroke"].Thickness = 1;
G2L["nachat_dmnotifs_stroke"].Transparency = 0.38;
G2L["nachat_appearance"] = Instance.new("Frame", G2L["nachat_settings"]);
G2L["nachat_appearance"].Name = "Appearance";
G2L["nachat_appearance"].BorderSizePixel = 0;
G2L["nachat_appearance"].BackgroundTransparency = 1;
G2L["nachat_appearance"].Size = UDim2.new(1, 0, 0, 364);
G2L["nachat_appearance"].Position = UDim2.fromOffset(0, 234);
G2L["nachat_appearance_title"] = Instance.new("TextLabel", G2L["nachat_appearance"]);
G2L["nachat_appearance_title"].Name = "Title";
G2L["nachat_appearance_title"].BorderSizePixel = 0;
G2L["nachat_appearance_title"].FontFace = fontBold;
G2L["nachat_appearance_title"].TextSize = 13;
G2L["nachat_appearance_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_appearance_title"].Text = "Message appearance";
G2L["nachat_appearance_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_appearance_title"].Size = UDim2.new(1, -20, 0, 20);
G2L["nachat_appearance_title"].Position = UDim2.fromOffset(10, 8);
G2L["nachat_appearance_title"].BackgroundTransparency = 1;
G2L["nachat_appearance_hint"] = Instance.new("TextLabel", G2L["nachat_appearance"]);
G2L["nachat_appearance_hint"].Name = "Hint";
G2L["nachat_appearance_hint"].BorderSizePixel = 0;
G2L["nachat_appearance_hint"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_appearance_hint"].TextSize = 11;
G2L["nachat_appearance_hint"].TextColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_appearance_hint"].Text = "Enter hex or RGB. Leave the second color blank for a solid color.";
G2L["nachat_appearance_hint"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_appearance_hint"].Size = UDim2.new(1, -20, 0, 30);
G2L["nachat_appearance_hint"].Position = UDim2.fromOffset(10, 29);
G2L["nachat_appearance_hint"].BackgroundTransparency = 1;
G2L["nachat_appearance_hint"].TextWrapped = true;
G2L["nachat_appearance_hint"].TextYAlignment = Enum.TextYAlignment.Top;
G2L["nachat_color"] = Instance.new("TextBox", G2L["nachat_appearance"]);
G2L["nachat_color"].Name = "PrimaryColor";
G2L["nachat_color"].BorderSizePixel = 0;
G2L["nachat_color"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_color"].TextSize = 13;
G2L["nachat_color"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_color"].Text = "";
G2L["nachat_color"].Size = UDim2.new(1, -20, 0, 28);
G2L["nachat_color"].Position = UDim2.fromOffset(10, 65);
G2L["nachat_color"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_color"].BackgroundTransparency = 0.04;
G2L["nachat_color"].ClearTextOnFocus = false;
G2L["nachat_color"].PlaceholderText = "Primary color";
G2L["nachat_color"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_color_corner"] = Instance.new("UICorner", G2L["nachat_color"]);
G2L["nachat_color_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_color_stroke"] = Instance.new("UIStroke", G2L["nachat_color"]);
G2L["nachat_color_stroke"].Name = "UIStroker";
G2L["nachat_color_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_color_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_color_stroke"].Thickness = 1;
G2L["nachat_color_stroke"].Transparency = 0.38;
G2L["nachat_gradient"] = Instance.new("TextBox", G2L["nachat_appearance"]);
G2L["nachat_gradient"].Name = "GradientColor";
G2L["nachat_gradient"].BorderSizePixel = 0;
G2L["nachat_gradient"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_gradient"].TextSize = 13;
G2L["nachat_gradient"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_gradient"].Text = "";
G2L["nachat_gradient"].Size = UDim2.new(1, -20, 0, 28);
G2L["nachat_gradient"].Position = UDim2.fromOffset(10, 99);
G2L["nachat_gradient"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_gradient"].BackgroundTransparency = 0.04;
G2L["nachat_gradient"].ClearTextOnFocus = false;
G2L["nachat_gradient"].PlaceholderText = "Gradient end color";
G2L["nachat_gradient"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_gradient_corner"] = Instance.new("UICorner", G2L["nachat_gradient"]);
G2L["nachat_gradient_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_gradient_stroke"] = Instance.new("UIStroke", G2L["nachat_gradient"]);
G2L["nachat_gradient_stroke"].Name = "UIStroker";
G2L["nachat_gradient_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_gradient_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_gradient_stroke"].Thickness = 1;
G2L["nachat_gradient_stroke"].Transparency = 0.38;
G2L["nachat_preview"] = Instance.new("Frame", G2L["nachat_appearance"]);
G2L["nachat_preview"].Name = "ColorPreview";
G2L["nachat_preview"].BorderSizePixel = 0;
G2L["nachat_preview"].BackgroundTransparency = 0;
G2L["nachat_preview"].Size = UDim2.fromOffset(28, 28);
G2L["nachat_preview"].Position = UDim2.fromOffset(10, 135);
G2L["nachat_preview"].BackgroundColor3 = Color3.fromRGB(120, 170, 255);
G2L["nachat_preview_corner"] = Instance.new("UICorner", G2L["nachat_preview"]);
G2L["nachat_preview_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_preview_stroke"] = Instance.new("UIStroke", G2L["nachat_preview"]);
G2L["nachat_preview_stroke"].Name = "UIStroker";
G2L["nachat_preview_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_preview_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_preview_stroke"].Thickness = 1;
G2L["nachat_preview_stroke"].Transparency = 0.38;
G2L["nachat_preview_text"] = Instance.new("TextLabel", G2L["nachat_appearance"]);
G2L["nachat_preview_text"].Name = "ColorPreviewText";
G2L["nachat_preview_text"].BorderSizePixel = 0;
G2L["nachat_preview_text"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_preview_text"].TextSize = 12;
G2L["nachat_preview_text"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_preview_text"].Text = "";
G2L["nachat_preview_text"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_preview_text"].Size = UDim2.new(1, -57, 0, 28);
G2L["nachat_preview_text"].Position = UDim2.fromOffset(47, 135);
G2L["nachat_preview_text"].BackgroundTransparency = 1;
G2L["nachat_apply"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_apply"].Name = "Apply";
G2L["nachat_apply"].BorderSizePixel = 0;
G2L["nachat_apply"].FontFace = fontBold;
G2L["nachat_apply"].TextSize = 12;
G2L["nachat_apply"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_apply"].Text = "Apply";
G2L["nachat_apply"].Size = UDim2.new(0.5, -15, 0, 28);
G2L["nachat_apply"].Position = UDim2.fromOffset(10, 176);
G2L["nachat_apply"].BackgroundColor3 = Color3.fromRGB(36, 111, 83);
G2L["nachat_apply"].BackgroundTransparency = 0.08;
G2L["nachat_apply"].AutoButtonColor = false;
G2L["nachat_apply"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_apply_corner"] = Instance.new("UICorner", G2L["nachat_apply"]);
G2L["nachat_apply_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_reset"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_reset"].Name = "Reset";
G2L["nachat_reset"].BorderSizePixel = 0;
G2L["nachat_reset"].FontFace = fontBold;
G2L["nachat_reset"].TextSize = 12;
G2L["nachat_reset"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_reset"].Text = "Reset";
G2L["nachat_reset"].Size = UDim2.new(0.5, -15, 0, 28);
G2L["nachat_reset"].Position = UDim2.new(1, -10, 0, 176);
G2L["nachat_reset"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_reset"].BackgroundTransparency = 0.06;
G2L["nachat_reset"].AutoButtonColor = false;
G2L["nachat_reset"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_reset_corner"] = Instance.new("UICorner", G2L["nachat_reset"]);
G2L["nachat_reset_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_reset"].AnchorPoint = Vector2.new(1, 0);
G2L["nachat_timestamps"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_timestamps"].Name = "Timestamps";
G2L["nachat_timestamps"].BorderSizePixel = 0;
G2L["nachat_timestamps"].FontFace = fontBold;
G2L["nachat_timestamps"].TextSize = 12;
G2L["nachat_timestamps"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_timestamps"].Text = "Timestamps";
G2L["nachat_timestamps"].Size = UDim2.new(1, -20, 0, 30);
G2L["nachat_timestamps"].Position = UDim2.fromOffset(10, 214);
G2L["nachat_timestamps"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_timestamps"].BackgroundTransparency = 0.06;
G2L["nachat_timestamps"].AutoButtonColor = false;
G2L["nachat_timestamps"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_timestamps_corner"] = Instance.new("UICorner", G2L["nachat_timestamps"]);
G2L["nachat_timestamps_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_timestamps"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_timestamps_pad"] = Instance.new("UIPadding", G2L["nachat_timestamps"]);
G2L["nachat_timestamps_pad"].PaddingLeft = UDim.new(0, 10);
G2L["nachat_timestamps_pad"].PaddingTop = UDim.new(0, 0);
G2L["nachat_timestamps_pad"].PaddingRight = UDim.new(0, 8);
G2L["nachat_timestamps_pad"].PaddingBottom = UDim.new(0, 0);
G2L["nachat_compact"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_compact"].Name = "CompactMessages";
G2L["nachat_compact"].BorderSizePixel = 0;
G2L["nachat_compact"].FontFace = fontBold;
G2L["nachat_compact"].TextSize = 12;
G2L["nachat_compact"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_compact"].Text = "Compact messages";
G2L["nachat_compact"].Size = UDim2.new(1, -20, 0, 30);
G2L["nachat_compact"].Position = UDim2.fromOffset(10, 250);
G2L["nachat_compact"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_compact"].BackgroundTransparency = 0.06;
G2L["nachat_compact"].AutoButtonColor = false;
G2L["nachat_compact"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_compact_corner"] = Instance.new("UICorner", G2L["nachat_compact"]);
G2L["nachat_compact_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_compact"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_compact_pad"] = Instance.new("UIPadding", G2L["nachat_compact"]);
G2L["nachat_compact_pad"].PaddingLeft = UDim.new(0, 10);
G2L["nachat_compact_pad"].PaddingTop = UDim.new(0, 0);
G2L["nachat_compact_pad"].PaddingRight = UDim.new(0, 8);
G2L["nachat_compact_pad"].PaddingBottom = UDim.new(0, 0);
G2L["nachat_system"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_system"].Name = "SystemMessages";
G2L["nachat_system"].BorderSizePixel = 0;
G2L["nachat_system"].FontFace = fontBold;
G2L["nachat_system"].TextSize = 12;
G2L["nachat_system"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_system"].Text = "System messages";
G2L["nachat_system"].Size = UDim2.new(1, -20, 0, 30);
G2L["nachat_system"].Position = UDim2.fromOffset(10, 286);
G2L["nachat_system"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_system"].BackgroundTransparency = 0.06;
G2L["nachat_system"].AutoButtonColor = false;
G2L["nachat_system"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_system_corner"] = Instance.new("UICorner", G2L["nachat_system"]);
G2L["nachat_system_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_system"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_system_pad"] = Instance.new("UIPadding", G2L["nachat_system"]);
G2L["nachat_system_pad"].PaddingLeft = UDim.new(0, 10);
G2L["nachat_system_pad"].PaddingTop = UDim.new(0, 0);
G2L["nachat_system_pad"].PaddingRight = UDim.new(0, 8);
G2L["nachat_system_pad"].PaddingBottom = UDim.new(0, 0);
G2L["nachat_fontsize"] = Instance.new("TextButton", G2L["nachat_appearance"]);
G2L["nachat_fontsize"].Name = "MessageSize";
G2L["nachat_fontsize"].BorderSizePixel = 0;
G2L["nachat_fontsize"].FontFace = fontBold;
G2L["nachat_fontsize"].TextSize = 12;
G2L["nachat_fontsize"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_fontsize"].Text = "Message size";
G2L["nachat_fontsize"].Size = UDim2.new(1, -20, 0, 30);
G2L["nachat_fontsize"].Position = UDim2.fromOffset(10, 322);
G2L["nachat_fontsize"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_fontsize"].BackgroundTransparency = 0.06;
G2L["nachat_fontsize"].AutoButtonColor = false;
G2L["nachat_fontsize"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_fontsize_corner"] = Instance.new("UICorner", G2L["nachat_fontsize"]);
G2L["nachat_fontsize_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_fontsize"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_fontsize_pad"] = Instance.new("UIPadding", G2L["nachat_fontsize"]);
G2L["nachat_fontsize_pad"].PaddingLeft = UDim.new(0, 10);
G2L["nachat_fontsize_pad"].PaddingTop = UDim.new(0, 0);
G2L["nachat_fontsize_pad"].PaddingRight = UDim.new(0, 8);
G2L["nachat_fontsize_pad"].PaddingBottom = UDim.new(0, 0);
G2L["nachat_admin"] = Instance.new("ScrollingFrame", G2L["nachat_body"]);
G2L["nachat_admin"].Name = "AdminFrame";
G2L["nachat_admin"].BorderSizePixel = 0;
G2L["nachat_admin"].BackgroundTransparency = 0.02;
G2L["nachat_admin"].ScrollBarThickness = 3;
G2L["nachat_admin"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_admin"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_admin"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_admin"].BackgroundColor3 = Color3.fromRGB(24, 26, 36);
G2L["nachat_admin"].Visible = false;
G2L["nachat_admin"].Size = UDim2.new(1, -8, 1, -8);
G2L["nachat_admin"].Position = UDim2.fromOffset(4, 4);
G2L["nachat_admin"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["nachat_admin_corner"] = Instance.new("UICorner", G2L["nachat_admin"]);
G2L["nachat_admin_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_admin_stroke"] = Instance.new("UIStroke", G2L["nachat_admin"]);
G2L["nachat_admin_stroke"].Name = "UIStroker";
G2L["nachat_admin_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_stroke"].Thickness = 1;
G2L["nachat_admin_stroke"].Transparency = 0.38;
G2L["nachat_admin_title"] = Instance.new("TextLabel", G2L["nachat_admin"]);
G2L["nachat_admin_title"].Name = "AdminTitle";
G2L["nachat_admin_title"].BorderSizePixel = 0;
G2L["nachat_admin_title"].FontFace = fontBold;
G2L["nachat_admin_title"].TextSize = 14;
G2L["nachat_admin_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_title"].Text = "Moderation console";
G2L["nachat_admin_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_admin_title"].Size = UDim2.new(1, -20, 0, 22);
G2L["nachat_admin_title"].Position = UDim2.fromOffset(10, 8);
G2L["nachat_admin_title"].BackgroundTransparency = 1;
G2L["nachat_admin_user"] = Instance.new("TextBox", G2L["nachat_admin"]);
G2L["nachat_admin_user"].Name = "AdminUserInput";
G2L["nachat_admin_user"].BorderSizePixel = 0;
G2L["nachat_admin_user"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_admin_user"].TextSize = 13;
G2L["nachat_admin_user"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_user"].Text = "";
G2L["nachat_admin_user"].Size = UDim2.new(1, -20, 0, 34);
G2L["nachat_admin_user"].Position = UDim2.fromOffset(10, 36);
G2L["nachat_admin_user"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_admin_user"].BackgroundTransparency = 0.04;
G2L["nachat_admin_user"].ClearTextOnFocus = false;
G2L["nachat_admin_user"].PlaceholderText = "Username or display name";
G2L["nachat_admin_user"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_admin_user_corner"] = Instance.new("UICorner", G2L["nachat_admin_user"]);
G2L["nachat_admin_user_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_admin_user_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_user"]);
G2L["nachat_admin_user_stroke"].Name = "UIStroker";
G2L["nachat_admin_user_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_user_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_user_stroke"].Thickness = 1;
G2L["nachat_admin_user_stroke"].Transparency = 0.38;
G2L["nachat_admin_dur"] = Instance.new("TextBox", G2L["nachat_admin"]);
G2L["nachat_admin_dur"].Name = "AdminMuteDurationInput";
G2L["nachat_admin_dur"].BorderSizePixel = 0;
G2L["nachat_admin_dur"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_admin_dur"].TextSize = 12;
G2L["nachat_admin_dur"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_dur"].Text = "";
G2L["nachat_admin_dur"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_dur"].Position = UDim2.fromOffset(10, 76);
G2L["nachat_admin_dur"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_admin_dur"].BackgroundTransparency = 0.04;
G2L["nachat_admin_dur"].ClearTextOnFocus = false;
G2L["nachat_admin_dur"].PlaceholderText = "Duration (sec)";
G2L["nachat_admin_dur"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_admin_dur_corner"] = Instance.new("UICorner", G2L["nachat_admin_dur"]);
G2L["nachat_admin_dur_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_admin_dur_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_dur"]);
G2L["nachat_admin_dur_stroke"].Name = "UIStroker";
G2L["nachat_admin_dur_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_dur_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_dur_stroke"].Thickness = 1;
G2L["nachat_admin_dur_stroke"].Transparency = 0.38;
G2L["nachat_admin_reason"] = Instance.new("TextBox", G2L["nachat_admin"]);
G2L["nachat_admin_reason"].Name = "AdminMuteReasonInput";
G2L["nachat_admin_reason"].BorderSizePixel = 0;
G2L["nachat_admin_reason"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_admin_reason"].TextSize = 12;
G2L["nachat_admin_reason"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_reason"].Text = "";
G2L["nachat_admin_reason"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_reason"].Position = UDim2.new(0.5, 3, 0, 76);
G2L["nachat_admin_reason"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_admin_reason"].BackgroundTransparency = 0.04;
G2L["nachat_admin_reason"].ClearTextOnFocus = false;
G2L["nachat_admin_reason"].PlaceholderText = "Reason";
G2L["nachat_admin_reason"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_admin_reason_corner"] = Instance.new("UICorner", G2L["nachat_admin_reason"]);
G2L["nachat_admin_reason_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_admin_reason_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_reason"]);
G2L["nachat_admin_reason_stroke"].Name = "UIStroker";
G2L["nachat_admin_reason_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_reason_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_reason_stroke"].Thickness = 1;
G2L["nachat_admin_reason_stroke"].Transparency = 0.38;
G2L["nachat_admin_mute"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_mute"].Name = "AdminMuteButton";
G2L["nachat_admin_mute"].BorderSizePixel = 0;
G2L["nachat_admin_mute"].FontFace = fontBold;
G2L["nachat_admin_mute"].TextSize = 12;
G2L["nachat_admin_mute"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_mute"].Text = "Mute";
G2L["nachat_admin_mute"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_mute"].Position = UDim2.fromOffset(10, 116);
G2L["nachat_admin_mute"].BackgroundColor3 = Color3.fromRGB(36, 111, 83);
G2L["nachat_admin_mute"].BackgroundTransparency = 0.08;
G2L["nachat_admin_mute"].AutoButtonColor = false;
G2L["nachat_admin_mute"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_mute_corner"] = Instance.new("UICorner", G2L["nachat_admin_mute"]);
G2L["nachat_admin_mute_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_mute_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_mute"]);
G2L["nachat_admin_mute_stroke"].Name = "UIStroker";
G2L["nachat_admin_mute_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_mute_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_mute_stroke"].Thickness = 1;
G2L["nachat_admin_mute_stroke"].Transparency = 0.38;
G2L["nachat_admin_ban"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_ban"].Name = "AdminBanButton";
G2L["nachat_admin_ban"].BorderSizePixel = 0;
G2L["nachat_admin_ban"].FontFace = fontBold;
G2L["nachat_admin_ban"].TextSize = 12;
G2L["nachat_admin_ban"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_ban"].Text = "Ban";
G2L["nachat_admin_ban"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_ban"].Position = UDim2.new(0.5, 3, 0, 116);
G2L["nachat_admin_ban"].BackgroundColor3 = Color3.fromRGB(133, 78, 42);
G2L["nachat_admin_ban"].BackgroundTransparency = 0.08;
G2L["nachat_admin_ban"].AutoButtonColor = false;
G2L["nachat_admin_ban"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_ban_corner"] = Instance.new("UICorner", G2L["nachat_admin_ban"]);
G2L["nachat_admin_ban_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_ban_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_ban"]);
G2L["nachat_admin_ban_stroke"].Name = "UIStroker";
G2L["nachat_admin_ban_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_ban_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_ban_stroke"].Thickness = 1;
G2L["nachat_admin_ban_stroke"].Transparency = 0.38;
G2L["nachat_admin_unmute"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_unmute"].Name = "AdminUnmuteButton";
G2L["nachat_admin_unmute"].BorderSizePixel = 0;
G2L["nachat_admin_unmute"].FontFace = fontBold;
G2L["nachat_admin_unmute"].TextSize = 12;
G2L["nachat_admin_unmute"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_unmute"].Text = "Unmute";
G2L["nachat_admin_unmute"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_unmute"].Position = UDim2.fromOffset(10, 156);
G2L["nachat_admin_unmute"].BackgroundColor3 = Color3.fromRGB(57, 76, 113);
G2L["nachat_admin_unmute"].BackgroundTransparency = 0.08;
G2L["nachat_admin_unmute"].AutoButtonColor = false;
G2L["nachat_admin_unmute"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_unmute_corner"] = Instance.new("UICorner", G2L["nachat_admin_unmute"]);
G2L["nachat_admin_unmute_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_unmute_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_unmute"]);
G2L["nachat_admin_unmute_stroke"].Name = "UIStroker";
G2L["nachat_admin_unmute_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_unmute_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_unmute_stroke"].Thickness = 1;
G2L["nachat_admin_unmute_stroke"].Transparency = 0.38;
G2L["nachat_admin_unban"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_unban"].Name = "AdminUnbanButton";
G2L["nachat_admin_unban"].BorderSizePixel = 0;
G2L["nachat_admin_unban"].FontFace = fontBold;
G2L["nachat_admin_unban"].TextSize = 12;
G2L["nachat_admin_unban"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_unban"].Text = "Unban";
G2L["nachat_admin_unban"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_unban"].Position = UDim2.new(0.5, 3, 0, 156);
G2L["nachat_admin_unban"].BackgroundColor3 = Color3.fromRGB(126, 52, 66);
G2L["nachat_admin_unban"].BackgroundTransparency = 0.08;
G2L["nachat_admin_unban"].AutoButtonColor = false;
G2L["nachat_admin_unban"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_unban_corner"] = Instance.new("UICorner", G2L["nachat_admin_unban"]);
G2L["nachat_admin_unban_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_unban_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_unban"]);
G2L["nachat_admin_unban_stroke"].Name = "UIStroker";
G2L["nachat_admin_unban_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_unban_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_unban_stroke"].Thickness = 1;
G2L["nachat_admin_unban_stroke"].Transparency = 0.38;
G2L["nachat_admin_hwban"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_hwban"].Name = "AdminHWIDBanButton";
G2L["nachat_admin_hwban"].BorderSizePixel = 0;
G2L["nachat_admin_hwban"].FontFace = fontBold;
G2L["nachat_admin_hwban"].TextSize = 12;
G2L["nachat_admin_hwban"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_hwban"].Text = "HWID Ban";
G2L["nachat_admin_hwban"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_hwban"].Position = UDim2.fromOffset(10, 196);
G2L["nachat_admin_hwban"].BackgroundColor3 = Color3.fromRGB(133, 78, 42);
G2L["nachat_admin_hwban"].BackgroundTransparency = 0.08;
G2L["nachat_admin_hwban"].AutoButtonColor = false;
G2L["nachat_admin_hwban"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_hwban_corner"] = Instance.new("UICorner", G2L["nachat_admin_hwban"]);
G2L["nachat_admin_hwban_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_hwban_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_hwban"]);
G2L["nachat_admin_hwban_stroke"].Name = "UIStroker";
G2L["nachat_admin_hwban_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_hwban_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_hwban_stroke"].Thickness = 1;
G2L["nachat_admin_hwban_stroke"].Transparency = 0.38;
G2L["nachat_admin_hwunban"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_hwunban"].Name = "AdminHWIDUnbanButton";
G2L["nachat_admin_hwunban"].BorderSizePixel = 0;
G2L["nachat_admin_hwunban"].FontFace = fontBold;
G2L["nachat_admin_hwunban"].TextSize = 12;
G2L["nachat_admin_hwunban"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_hwunban"].Text = "HWID Unban";
G2L["nachat_admin_hwunban"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_hwunban"].Position = UDim2.new(0.5, 3, 0, 196);
G2L["nachat_admin_hwunban"].BackgroundColor3 = Color3.fromRGB(57, 76, 113);
G2L["nachat_admin_hwunban"].BackgroundTransparency = 0.08;
G2L["nachat_admin_hwunban"].AutoButtonColor = false;
G2L["nachat_admin_hwunban"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_hwunban_corner"] = Instance.new("UICorner", G2L["nachat_admin_hwunban"]);
G2L["nachat_admin_hwunban_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_hwunban_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_hwunban"]);
G2L["nachat_admin_hwunban_stroke"].Name = "UIStroker";
G2L["nachat_admin_hwunban_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_hwunban_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_hwunban_stroke"].Thickness = 1;
G2L["nachat_admin_hwunban_stroke"].Transparency = 0.38;
G2L["nachat_admin_count"] = Instance.new("TextBox", G2L["nachat_admin"]);
G2L["nachat_admin_count"].Name = "AdminPurgeCountInput";
G2L["nachat_admin_count"].BorderSizePixel = 0;
G2L["nachat_admin_count"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_admin_count"].TextSize = 12;
G2L["nachat_admin_count"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_count"].Text = "";
G2L["nachat_admin_count"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_count"].Position = UDim2.fromOffset(10, 236);
G2L["nachat_admin_count"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_admin_count"].BackgroundTransparency = 0.04;
G2L["nachat_admin_count"].ClearTextOnFocus = false;
G2L["nachat_admin_count"].PlaceholderText = "Purge count";
G2L["nachat_admin_count"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_admin_count_corner"] = Instance.new("UICorner", G2L["nachat_admin_count"]);
G2L["nachat_admin_count_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_admin_count_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_count"]);
G2L["nachat_admin_count_stroke"].Name = "UIStroker";
G2L["nachat_admin_count_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_count_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_count_stroke"].Thickness = 1;
G2L["nachat_admin_count_stroke"].Transparency = 0.38;
G2L["nachat_admin_purge"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_purge"].Name = "AdminPurgeButton";
G2L["nachat_admin_purge"].BorderSizePixel = 0;
G2L["nachat_admin_purge"].FontFace = fontBold;
G2L["nachat_admin_purge"].TextSize = 12;
G2L["nachat_admin_purge"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_purge"].Text = "Purge";
G2L["nachat_admin_purge"].Size = UDim2.new(0.5, -13, 0, 34);
G2L["nachat_admin_purge"].Position = UDim2.new(0.5, 3, 0, 236);
G2L["nachat_admin_purge"].BackgroundColor3 = Color3.fromRGB(126, 52, 66);
G2L["nachat_admin_purge"].BackgroundTransparency = 0.08;
G2L["nachat_admin_purge"].AutoButtonColor = false;
G2L["nachat_admin_purge"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_purge_corner"] = Instance.new("UICorner", G2L["nachat_admin_purge"]);
G2L["nachat_admin_purge_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_purge_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_purge"]);
G2L["nachat_admin_purge_stroke"].Name = "UIStroker";
G2L["nachat_admin_purge_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_purge_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_purge_stroke"].Thickness = 1;
G2L["nachat_admin_purge_stroke"].Transparency = 0.38;
G2L["nachat_admin_tag"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_tag"].Name = "AdminTagToggleButton";
G2L["nachat_admin_tag"].BorderSizePixel = 0;
G2L["nachat_admin_tag"].FontFace = fontBold;
G2L["nachat_admin_tag"].TextSize = 12;
G2L["nachat_admin_tag"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_tag"].Text = "Admin tag";
G2L["nachat_admin_tag"].Size = UDim2.new(1, -20, 0, 34);
G2L["nachat_admin_tag"].Position = UDim2.fromOffset(10, 276);
G2L["nachat_admin_tag"].BackgroundColor3 = Color3.fromRGB(36, 111, 83);
G2L["nachat_admin_tag"].BackgroundTransparency = 0.08;
G2L["nachat_admin_tag"].AutoButtonColor = false;
G2L["nachat_admin_tag"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_tag_corner"] = Instance.new("UICorner", G2L["nachat_admin_tag"]);
G2L["nachat_admin_tag_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_tag_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_tag"]);
G2L["nachat_admin_tag_stroke"].Name = "UIStroker";
G2L["nachat_admin_tag_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_tag_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_tag_stroke"].Thickness = 1;
G2L["nachat_admin_tag_stroke"].Transparency = 0.38;
G2L["nachat_admin_rgb"] = Instance.new("TextButton", G2L["nachat_admin"]);
G2L["nachat_admin_rgb"].Name = "AdminRainbowToggleButton";
G2L["nachat_admin_rgb"].BorderSizePixel = 0;
G2L["nachat_admin_rgb"].FontFace = fontBold;
G2L["nachat_admin_rgb"].TextSize = 12;
G2L["nachat_admin_rgb"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_rgb"].Text = "Rainbow messages";
G2L["nachat_admin_rgb"].Size = UDim2.new(1, -20, 0, 34);
G2L["nachat_admin_rgb"].Position = UDim2.fromOffset(10, 316);
G2L["nachat_admin_rgb"].BackgroundColor3 = Color3.fromRGB(36, 111, 83);
G2L["nachat_admin_rgb"].BackgroundTransparency = 0.08;
G2L["nachat_admin_rgb"].AutoButtonColor = false;
G2L["nachat_admin_rgb"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_admin_rgb_corner"] = Instance.new("UICorner", G2L["nachat_admin_rgb"]);
G2L["nachat_admin_rgb_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_admin_rgb_stroke"] = Instance.new("UIStroke", G2L["nachat_admin_rgb"]);
G2L["nachat_admin_rgb_stroke"].Name = "UIStroker";
G2L["nachat_admin_rgb_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_admin_rgb_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_admin_rgb_stroke"].Thickness = 1;
G2L["nachat_admin_rgb_stroke"].Transparency = 0.38;
G2L["nachat_admin_access"] = Instance.new("TextLabel", G2L["nachat_admin"]);
G2L["nachat_admin_access"].Name = "AdminAccessLabel";
G2L["nachat_admin_access"].BorderSizePixel = 0;
G2L["nachat_admin_access"].FontFace = fontBold;
G2L["nachat_admin_access"].TextSize = 14;
G2L["nachat_admin_access"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_admin_access"].Text = "Access list";
G2L["nachat_admin_access"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_admin_access"].Size = UDim2.new(1, -20, 0, 22);
G2L["nachat_admin_access"].Position = UDim2.fromOffset(10, 356);
G2L["nachat_admin_access"].BackgroundTransparency = 1;
G2L["nachat_admin_list"] = Instance.new("Frame", G2L["nachat_admin"]);
G2L["nachat_admin_list"].Name = "AdminBanList";
G2L["nachat_admin_list"].BorderSizePixel = 0;
G2L["nachat_admin_list"].BackgroundTransparency = 1;
G2L["nachat_admin_list"].AutomaticSize = Enum.AutomaticSize.Y;
G2L["nachat_admin_list"].Size = UDim2.new(1, -22, 0, 8);
G2L["nachat_admin_list"].Position = UDim2.fromOffset(10, 384);
G2L["nachat_admin_items"] = Instance.new("UIListLayout", G2L["nachat_admin_list"]);
G2L["nachat_admin_items"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_admin_items"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_admin_items"].Padding = UDim.new(0, 4);
G2L["nachat_group_page"] = Instance.new("ScrollingFrame", G2L["nachat_body"]);
G2L["nachat_group_page"].Name = "NAChatGroupPopup";
G2L["nachat_group_page"].BorderSizePixel = 0;
G2L["nachat_group_page"].BackgroundTransparency = 0.02;
G2L["nachat_group_page"].ScrollBarThickness = 3;
G2L["nachat_group_page"].ScrollBarImageColor3 = Color3.fromRGB(155, 100, 255);
G2L["nachat_group_page"].ScrollingDirection = Enum.ScrollingDirection.Y;
G2L["nachat_group_page"].CanvasSize = UDim2.fromOffset(0, 0);
G2L["nachat_group_page"].BackgroundColor3 = Color3.fromRGB(29, 31, 42);
G2L["nachat_group_page"].Visible = false;
G2L["nachat_group_page"].ZIndex = 70;
G2L["nachat_group_page"].Size = UDim2.new(1, -12, 1, -48);
G2L["nachat_group_page"].Position = UDim2.fromOffset(6, 42);
G2L["nachat_group_page"].AutomaticCanvasSize = Enum.AutomaticSize.Y;
G2L["nachat_group_page_corner"] = Instance.new("UICorner", G2L["nachat_group_page"]);
G2L["nachat_group_page_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_page_stroke"] = Instance.new("UIStroke", G2L["nachat_group_page"]);
G2L["nachat_group_page_stroke"].Name = "UIStroker";
G2L["nachat_group_page_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_page_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_page_stroke"].Thickness = 1;
G2L["nachat_group_page_stroke"].Transparency = 0.38;
G2L["nachat_group_limit"] = Instance.new("UISizeConstraint", G2L["nachat_group_page"]);
G2L["nachat_group_limit"].MaxSize = Vector2.new(1400, 310);
G2L["nachat_group_pad"] = Instance.new("UIPadding", G2L["nachat_group_page"]);
G2L["nachat_group_pad"].PaddingLeft = UDim.new(0, 10);
G2L["nachat_group_pad"].PaddingTop = UDim.new(0, 8);
G2L["nachat_group_pad"].PaddingRight = UDim.new(0, 10);
G2L["nachat_group_pad"].PaddingBottom = UDim.new(0, 8);
G2L["nachat_group_layout"] = Instance.new("UIListLayout", G2L["nachat_group_page"]);
G2L["nachat_group_layout"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_group_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_group_layout"].Padding = UDim.new(0, 6);
G2L["nachat_group_title"] = Instance.new("TextLabel", G2L["nachat_group_page"]);
G2L["nachat_group_title"].Name = "Title";
G2L["nachat_group_title"].BorderSizePixel = 0;
G2L["nachat_group_title"].FontFace = fontBold;
G2L["nachat_group_title"].TextSize = 14;
G2L["nachat_group_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_title"].Text = "Conversations";
G2L["nachat_group_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_group_title"].Size = UDim2.new(1, 0, 0, 22);
G2L["nachat_group_title"].BackgroundTransparency = 1;
G2L["nachat_group_title"].LayoutOrder = 1;
G2L["nachat_group_list"] = Instance.new("Frame", G2L["nachat_group_page"]);
G2L["nachat_group_list"].Name = "GroupList";
G2L["nachat_group_list"].BorderSizePixel = 0;
G2L["nachat_group_list"].BackgroundTransparency = 1;
G2L["nachat_group_list"].AutomaticSize = Enum.AutomaticSize.Y;
G2L["nachat_group_list"].LayoutOrder = 2;
G2L["nachat_group_list"].Size = UDim2.new(1, 0, 0, 0);
G2L["nachat_group_list_layout"] = Instance.new("UIListLayout", G2L["nachat_group_list"]);
G2L["nachat_group_list_layout"].FillDirection = Enum.FillDirection.Vertical;
G2L["nachat_group_list_layout"].SortOrder = Enum.SortOrder.LayoutOrder;
G2L["nachat_group_list_layout"].Padding = UDim.new(0, 5);
G2L["nachat_group_create_row"] = Instance.new("Frame", G2L["nachat_group_page"]);
G2L["nachat_group_create_row"].Name = "CreateRow";
G2L["nachat_group_create_row"].BorderSizePixel = 0;
G2L["nachat_group_create_row"].BackgroundTransparency = 1;
G2L["nachat_group_create_row"].LayoutOrder = 3;
G2L["nachat_group_create_row"].Size = UDim2.new(1, 0, 0, 30);
G2L["nachat_group_create_input"] = Instance.new("TextBox", G2L["nachat_group_create_row"]);
G2L["nachat_group_create_input"].Name = "GroupNameInput";
G2L["nachat_group_create_input"].BorderSizePixel = 0;
G2L["nachat_group_create_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_group_create_input"].TextSize = 12;
G2L["nachat_group_create_input"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_create_input"].Text = "";
G2L["nachat_group_create_input"].Size = UDim2.new(1, -72, 1, 0);
G2L["nachat_group_create_input"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_group_create_input"].BackgroundTransparency = 0.04;
G2L["nachat_group_create_input"].ClearTextOnFocus = false;
G2L["nachat_group_create_input"].PlaceholderText = "New group name";
G2L["nachat_group_create_input"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_group_create_input_corner"] = Instance.new("UICorner", G2L["nachat_group_create_input"]);
G2L["nachat_group_create_input_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_create_input_stroke"] = Instance.new("UIStroke", G2L["nachat_group_create_input"]);
G2L["nachat_group_create_input_stroke"].Name = "UIStroker";
G2L["nachat_group_create_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_create_input_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_create_input_stroke"].Thickness = 1;
G2L["nachat_group_create_input_stroke"].Transparency = 0.38;
G2L["nachat_group_create_button"] = Instance.new("TextButton", G2L["nachat_group_create_row"]);
G2L["nachat_group_create_button"].Name = "CreateGroup";
G2L["nachat_group_create_button"].BorderSizePixel = 0;
G2L["nachat_group_create_button"].FontFace = fontBold;
G2L["nachat_group_create_button"].TextSize = 12;
G2L["nachat_group_create_button"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_create_button"].Text = "Create";
G2L["nachat_group_create_button"].Size = UDim2.fromOffset(66, 30);
G2L["nachat_group_create_button"].Position = UDim2.new(1, -66, 0, 0);
G2L["nachat_group_create_button"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_group_create_button"].BackgroundTransparency = 0.06;
G2L["nachat_group_create_button"].AutoButtonColor = false;
G2L["nachat_group_create_button"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_group_create_button_corner"] = Instance.new("UICorner", G2L["nachat_group_create_button"]);
G2L["nachat_group_create_button_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_create_button_stroke"] = Instance.new("UIStroke", G2L["nachat_group_create_button"]);
G2L["nachat_group_create_button_stroke"].Name = "UIStroker";
G2L["nachat_group_create_button_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_create_button_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_create_button_stroke"].Thickness = 1;
G2L["nachat_group_create_button_stroke"].Transparency = 0.38;
G2L["nachat_group_invite_row"] = Instance.new("Frame", G2L["nachat_group_page"]);
G2L["nachat_group_invite_row"].Name = "InviteRow";
G2L["nachat_group_invite_row"].BorderSizePixel = 0;
G2L["nachat_group_invite_row"].BackgroundTransparency = 1;
G2L["nachat_group_invite_row"].LayoutOrder = 4;
G2L["nachat_group_invite_row"].Size = UDim2.new(1, 0, 0, 30);
G2L["nachat_group_invite_row"].Visible = false;
G2L["nachat_group_invite_input"] = Instance.new("TextBox", G2L["nachat_group_invite_row"]);
G2L["nachat_group_invite_input"].Name = "GroupInviteInput";
G2L["nachat_group_invite_input"].BorderSizePixel = 0;
G2L["nachat_group_invite_input"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_group_invite_input"].TextSize = 12;
G2L["nachat_group_invite_input"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_invite_input"].Text = "";
G2L["nachat_group_invite_input"].Size = UDim2.new(1, -72, 1, 0);
G2L["nachat_group_invite_input"].BackgroundColor3 = Color3.fromRGB(34, 36, 49);
G2L["nachat_group_invite_input"].BackgroundTransparency = 0.04;
G2L["nachat_group_invite_input"].ClearTextOnFocus = false;
G2L["nachat_group_invite_input"].PlaceholderText = "Invite username";
G2L["nachat_group_invite_input"].PlaceholderColor3 = Color3.fromRGB(155, 160, 179);
G2L["nachat_group_invite_input_corner"] = Instance.new("UICorner", G2L["nachat_group_invite_input"]);
G2L["nachat_group_invite_input_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_invite_input_stroke"] = Instance.new("UIStroke", G2L["nachat_group_invite_input"]);
G2L["nachat_group_invite_input_stroke"].Name = "UIStroker";
G2L["nachat_group_invite_input_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_invite_input_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_invite_input_stroke"].Thickness = 1;
G2L["nachat_group_invite_input_stroke"].Transparency = 0.38;
G2L["nachat_group_invite_button"] = Instance.new("TextButton", G2L["nachat_group_invite_row"]);
G2L["nachat_group_invite_button"].Name = "InviteGroup";
G2L["nachat_group_invite_button"].BorderSizePixel = 0;
G2L["nachat_group_invite_button"].FontFace = fontBold;
G2L["nachat_group_invite_button"].TextSize = 12;
G2L["nachat_group_invite_button"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_invite_button"].Text = "Invite";
G2L["nachat_group_invite_button"].Size = UDim2.fromOffset(66, 30);
G2L["nachat_group_invite_button"].Position = UDim2.new(1, -66, 0, 0);
G2L["nachat_group_invite_button"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_group_invite_button"].BackgroundTransparency = 0.06;
G2L["nachat_group_invite_button"].AutoButtonColor = false;
G2L["nachat_group_invite_button"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_group_invite_button_corner"] = Instance.new("UICorner", G2L["nachat_group_invite_button"]);
G2L["nachat_group_invite_button_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_invite_button_stroke"] = Instance.new("UIStroke", G2L["nachat_group_invite_button"]);
G2L["nachat_group_invite_button_stroke"].Name = "UIStroker";
G2L["nachat_group_invite_button_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_invite_button_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_invite_button_stroke"].Thickness = 1;
G2L["nachat_group_invite_button_stroke"].Transparency = 0.38;
G2L["nachat_group_leave"] = Instance.new("TextButton", G2L["nachat_group_page"]);
G2L["nachat_group_leave"].Name = "LeaveGroup";
G2L["nachat_group_leave"].BorderSizePixel = 0;
G2L["nachat_group_leave"].FontFace = fontBold;
G2L["nachat_group_leave"].TextSize = 12;
G2L["nachat_group_leave"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_group_leave"].Text = "Leave group";
G2L["nachat_group_leave"].Size = UDim2.new(1, 0, 0, 30);
G2L["nachat_group_leave"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_group_leave"].BackgroundTransparency = 0.06;
G2L["nachat_group_leave"].AutoButtonColor = false;
G2L["nachat_group_leave"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_group_leave_corner"] = Instance.new("UICorner", G2L["nachat_group_leave"]);
G2L["nachat_group_leave_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_group_leave_stroke"] = Instance.new("UIStroke", G2L["nachat_group_leave"]);
G2L["nachat_group_leave_stroke"].Name = "UIStroker";
G2L["nachat_group_leave_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_group_leave_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_group_leave_stroke"].Thickness = 1;
G2L["nachat_group_leave_stroke"].Transparency = 0.38;
G2L["nachat_group_leave"].Visible = false;
G2L["nachat_group_leave"].LayoutOrder = 5;
G2L["nachat_invite"] = Instance.new("Frame", G2L["nachat"]);
G2L["nachat_invite"].Name = "NAChatInvitePrompt";
G2L["nachat_invite"].BorderSizePixel = 0;
G2L["nachat_invite"].BackgroundTransparency = 0.02;
G2L["nachat_invite"].AnchorPoint = Vector2.new(1,0);
G2L["nachat_invite"].Visible = false;
G2L["nachat_invite"].ZIndex = 71;
G2L["nachat_invite"].Size = UDim2.new(1, -16, 0, 126);
G2L["nachat_invite"].Position = UDim2.new(1, -8, 0, 46);
G2L["nachat_invite"].BackgroundColor3 = Color3.fromRGB(29, 31, 42);
G2L["nachat_invite_corner"] = Instance.new("UICorner", G2L["nachat_invite"]);
G2L["nachat_invite_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_invite_stroke"] = Instance.new("UIStroke", G2L["nachat_invite"]);
G2L["nachat_invite_stroke"].Name = "UIStroker";
G2L["nachat_invite_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_invite_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_invite_stroke"].Thickness = 1;
G2L["nachat_invite_stroke"].Transparency = 0.38;
G2L["nachat_invite_limit"] = Instance.new("UISizeConstraint", G2L["nachat_invite"]);
G2L["nachat_invite_limit"].MaxSize = Vector2.new(280, 126);
G2L["nachat_invite_title"] = Instance.new("TextLabel", G2L["nachat_invite"]);
G2L["nachat_invite_title"].Name = "Title";
G2L["nachat_invite_title"].BorderSizePixel = 0;
G2L["nachat_invite_title"].FontFace = fontBold;
G2L["nachat_invite_title"].TextSize = 14;
G2L["nachat_invite_title"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_invite_title"].Text = "Group invitation";
G2L["nachat_invite_title"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_invite_title"].Size = UDim2.new(1, -20, 0, 22);
G2L["nachat_invite_title"].Position = UDim2.fromOffset(10, 8);
G2L["nachat_invite_title"].BackgroundTransparency = 1;
G2L["nachat_invite_text"] = Instance.new("TextLabel", G2L["nachat_invite"]);
G2L["nachat_invite_text"].Name = "Message";
G2L["nachat_invite_text"].BorderSizePixel = 0;
G2L["nachat_invite_text"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["nachat_invite_text"].TextSize = 12;
G2L["nachat_invite_text"].TextColor3 = Color3.fromRGB(205, 208, 224);
G2L["nachat_invite_text"].Text = "";
G2L["nachat_invite_text"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_invite_text"].Size = UDim2.new(1, -20, 0, 48);
G2L["nachat_invite_text"].Position = UDim2.fromOffset(10, 34);
G2L["nachat_invite_text"].BackgroundTransparency = 1;
G2L["nachat_invite_text"].TextWrapped = true;
G2L["nachat_invite_text"].TextYAlignment = Enum.TextYAlignment.Top;
G2L["nachat_invite_accept"] = Instance.new("TextButton", G2L["nachat_invite"]);
G2L["nachat_invite_accept"].Name = "AcceptGroupInvite";
G2L["nachat_invite_accept"].BorderSizePixel = 0;
G2L["nachat_invite_accept"].FontFace = fontBold;
G2L["nachat_invite_accept"].TextSize = 12;
G2L["nachat_invite_accept"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_invite_accept"].Text = "Accept";
G2L["nachat_invite_accept"].Size = UDim2.new(0.5, -13, 0, 28);
G2L["nachat_invite_accept"].Position = UDim2.new(0, 10, 1, -38);
G2L["nachat_invite_accept"].BackgroundColor3 = Color3.fromRGB(72, 54, 126);
G2L["nachat_invite_accept"].BackgroundTransparency = 0.08;
G2L["nachat_invite_accept"].AutoButtonColor = false;
G2L["nachat_invite_accept"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_invite_accept_corner"] = Instance.new("UICorner", G2L["nachat_invite_accept"]);
G2L["nachat_invite_accept_corner"].CornerRadius = UDim.new(0, 6);
G2L["nachat_invite_accept_stroke"] = Instance.new("UIStroke", G2L["nachat_invite_accept"]);
G2L["nachat_invite_accept_stroke"].Name = "UIStroker";
G2L["nachat_invite_accept_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_invite_accept_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_invite_accept_stroke"].Thickness = 1;
G2L["nachat_invite_accept_stroke"].Transparency = 0.38;
G2L["nachat_invite_decline"] = Instance.new("TextButton", G2L["nachat_invite"]);
G2L["nachat_invite_decline"].Name = "DeclineGroupInvite";
G2L["nachat_invite_decline"].BorderSizePixel = 0;
G2L["nachat_invite_decline"].FontFace = fontBold;
G2L["nachat_invite_decline"].TextSize = 12;
G2L["nachat_invite_decline"].TextColor3 = Color3.fromRGB(232, 234, 242);
G2L["nachat_invite_decline"].Text = "Decline";
G2L["nachat_invite_decline"].Size = UDim2.new(0.5, -13, 0, 28);
G2L["nachat_invite_decline"].Position = UDim2.new(0.5, 3, 1, -38);
G2L["nachat_invite_decline"].BackgroundColor3 = Color3.fromRGB(31, 32, 42);
G2L["nachat_invite_decline"].BackgroundTransparency = 0.06;
G2L["nachat_invite_decline"].AutoButtonColor = false;
G2L["nachat_invite_decline"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["nachat_invite_decline_corner"] = Instance.new("UICorner", G2L["nachat_invite_decline"]);
G2L["nachat_invite_decline_corner"].CornerRadius = UDim.new(0,6);
G2L["nachat_invite_decline_stroke"] = Instance.new("UIStroke", G2L["nachat_invite_decline"]);
G2L["nachat_invite_decline_stroke"].Name = "UIStroker";
G2L["nachat_invite_decline_stroke"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
G2L["nachat_invite_decline_stroke"].Color = Color3.fromRGB(100,111,131);
G2L["nachat_invite_decline_stroke"].Thickness = 1;
G2L["nachat_invite_decline_stroke"].Transparency = 0.38;

do
	const colors = {
		back = Color3.fromRGB(16, 17, 20);
		panel = Color3.fromRGB(31, 32, 42);
		text = Color3.fromRGB(245, 246, 250);
		muted = Color3.fromRGB(160, 167, 184);
		accent = Color3.fromRGB(115, 72, 195);
		danger = Color3.fromRGB(135, 46, 62);
		stroke = Color3.fromRGB(155, 100, 255);
	}
	const fonts = {
		body = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
		bold = fontMed;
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
		Size = UDim2.fromOffset(750, 580);
		ClipsDescendants = true;
		Visible = false;
		ZIndex = 3;
	})
	round(win, true)
	gradient(win, Color3.fromRGB(20, 21, 25), colors.back)
	G2L["buy_bg"] = Instance.new("ImageLabel", win);
	G2L["buy_bg"].Name = "NAWindowBackground";
	G2L["buy_bg"].BackgroundTransparency = 1;
	G2L["buy_bg"].BorderSizePixel = 0;
	G2L["buy_bg"].Position = UDim2.fromScale(0, 0);
	G2L["buy_bg"].Size = UDim2.fromScale(1, 1);
	G2L["buy_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["buy_bg"].ImageTransparency = 0;
	G2L["buy_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["buy_bg"].ZIndex = 0;
	G2L["buy_bg"].Visible = false;
	G2L["buy_bg"].Active = false;
	G2L["buy_bg"].Selectable = false;
	G2L["buy_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["buy_bg_edge"] = Instance.new("UICorner", G2L["buy_bg"]);
	G2L["buy_bg_edge"].CornerRadius = UDim.new(0, 6);
	G2L["buy_bg_dim"] = Instance.new("Frame", G2L["buy_bg"]);
	G2L["buy_bg_dim"].Name = "NAWindowShade";
	G2L["buy_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["buy_bg_dim"].BackgroundTransparency = 1;
	G2L["buy_bg_dim"].BorderSizePixel = 0;
	G2L["buy_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["buy_bg_dim"].ZIndex = 0;
	G2L["buy_bg_dim"].Active = false;
	G2L["buy_bg_dim"].Selectable = false;
	G2L["buy_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["buy_bg_dim_edge"] = Instance.new("UICorner", G2L["buy_bg_dim"]);
	G2L["buy_bg_dim_edge"].CornerRadius = UDim.new(0, 6);
	const top = make("Frame", win, "Topbar", {
		BorderSizePixel = 0;
		BackgroundColor3 = Color3.fromRGB(21, 22, 27);
		BackgroundTransparency = 0.12;
		Size = UDim2.new(1, 0, 0, 36);
		Active = true;
		ZIndex = 4;
	})
	round(top, true)
	gradient(top, Color3.fromRGB(28, 29, 34), Color3.fromRGB(20, 21, 25))
	const accent = make("Frame", top, "HeaderAccent", {
		BorderSizePixel = 0;
		BackgroundColor3 = colors.stroke;
		AnchorPoint = Vector2.new(0, 0.5);
		Position = UDim2.new(0, 6, 0.5, 0);
		Size = UDim2.fromOffset(2, 16);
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
	const title = label(top, "Title", "Purchases", UDim2.fromOffset(16, 0), UDim2.new(1, -145, 1, 0), 15)
	title.FontFace = fonts.bold
	title.TextColor3 = colors.text
	title.TextXAlignment = Enum.TextXAlignment.Left
	for _, data in { { "Minimize", "minus", -68 }, { "Maximize", "square-corner-line", -38 }, { "Exit", "x", -8 } } do
		const btn = button(top, data[1], data[2], UDim2.new(1, data[3], 0.5, 0), UDim2.fromOffset(24, 24))
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.FontFace = fonts.icon
		btn.TextSize = 14
		btn.BackgroundTransparency = data[1] == "Exit" and 0.08 or 0.18
		if data[1] == "Exit" then
			btn.BackgroundColor3 = Color3.fromRGB(60, 32, 39)
			btn.TextColor3 = Color3.fromRGB(255, 205, 212)
		end
	end
	const body = make("Frame", win, "Container", {
		BorderSizePixel = 0;
		BackgroundColor3 = Color3.fromRGB(21, 22, 27);
		BackgroundTransparency = 0.18;
		AnchorPoint = Vector2.new(0.5, 1);
		Position = UDim2.new(0.5, 0, 1, -6);
		Size = UDim2.new(1, -12, 1, -48);
		ClipsDescendants = true;
		ZIndex = 4;
	})
	round(body, false)
	gradient(body, Color3.fromRGB(25, 26, 34), Color3.fromRGB(20, 21, 25))
	const tabs = make("Frame", body, "Tabs", {
		BackgroundTransparency = 1;
		Size = UDim2.new(1, 0, 0, 28);
		ZIndex = 5;
	})
	button(tabs, "Products", "Products", UDim2.fromOffset(0, 0), UDim2.new(0.5, -4, 1, 0), Color3.fromRGB(54, 44, 72))
	button(tabs, "GamePasses", "Game Passes", UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 1, 0))
	const pages = make("Frame", body, "Pages", {
		BackgroundTransparency = 1;
		Position = UDim2.fromOffset(0, 34);
		Size = UDim2.new(1, 0, 1, -34);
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
			Size = UDim2.new(1, 0, 0, 96);
			ZIndex = 6;
		})
		box(controls, "Search", "Search name or ID", "", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 28))
		for i, data in { { "Refresh", "Refresh" }, { "RunAll", "Run all", Color3.fromRGB(54, 44, 72) }, { "StopAll", "Stop all", Color3.fromRGB(69, 36, 44) }, { "Method", "Auto method" } } do
			button(controls, data[1], data[2], UDim2.new((i - 1) / 4, (i - 1) * 2, 0, 34), UDim2.new(1 / 4, -6, 0, 28), data[3])
		end
		box(controls, "ID", "Manual item ID", "", UDim2.fromOffset(0, 68), UDim2.new(0.5, -4, 0, 28))
		button(controls, "Add", "Add ID", UDim2.new(0.5, 4, 0, 68), UDim2.new(0.22, -8, 0, 28))
		box(controls, "Delay", "Delay (s)", "0.25", UDim2.new(0.72, 4, 0, 68), UDim2.new(0.28, -4, 0, 28))
		label(controls, "DelayLabel", "Delay (sec)", UDim2.new(0.72, 4, 0, 97), UDim2.new(0.28, -4, 0, 10), 10)
		const listBody = make("Frame", content, "Body", {
			BackgroundTransparency = 1;
			Position = UDim2.fromOffset(0, 102);
			Size = UDim2.new(1, 0, 1, -132);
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
			Size = UDim2.new(1, -8, 0, 118);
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
		for i, data in { { "Run", "Fake once", Color3.fromRGB(54, 44, 72) }, { "Auto", "Auto" }, { "Copy", "Copy ID" } } do
			button(row, data[1], data[2], UDim2.new((i - 1) / 3, 12 - (i - 1) * 4, 0, 86), UDim2.new(1 / 3, -16, 0, 26), data[3])
		end
	end
end
do
	const colors = { back = Color3.fromRGB(16, 17, 20), panel = Color3.fromRGB(31, 32, 42), text = Color3.fromRGB(245, 246, 250), muted = Color3.fromRGB(161, 169, 188), accent = Color3.fromRGB(155, 100, 255) }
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
			Size = UDim2.new(1, -12, 0, height or 28), BackgroundTransparency = class and 0 or 1,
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
		win.Size = UDim2.fromOffset(750, 550)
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
		top.Title.Position = UDim2.new(0, 16, 0.5, 0)
		top.Title.Size = UDim2.new(1, -128, 1, 0)
		top.Title.TextWrapped = false
		for _, obj in top:GetDescendants() do if obj:IsA("GuiObject") then obj.ZIndex = 5 end end
		const body = win.Container
		body.ZIndex = 4
		for _, obj in body:GetChildren() do
			if not obj:IsA("UICorner") and not obj:IsA("UIStroke") and not obj:IsA("UIGradient") then obj:Destroy() end
		end
		for _, obj in win:GetDescendants() do if obj:IsA("UICorner") then obj.CornerRadius = UDim.new(0, 6) end end
		win.Parent = G2L["1"]
		const bar = make("Frame", body, "Toolbar", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), ZIndex = 5 })
		const search = text(bar, "Search", "Search", 26, "TextBox")
		search.Size = UDim2.new(1, -82, 0, 26)
		const refresh = text(bar, "Refresh", "Refresh", 26, "TextButton")
		refresh.Size = UDim2.fromOffset(74, 26)
		refresh.Position = UDim2.new(1, -74, 0, 0)
		for i, data in { { "Filter", "All" }, { "Mode", "All games" }, { "Prev", "<" }, { "Next", ">" } } do
			const btn = text(bar, data[1], data[2], 26, "TextButton")
			btn.Size = UDim2.new(i <= 2 and 0.38 or 0.12, -5, 0, 26)
			btn.Position = UDim2.new(i <= 2 and (i - 1) * 0.38 or 0.76 + (i - 3) * 0.12, 0, 0, 32)
			btn.TextXAlignment = Enum.TextXAlignment.Center
		end
		const cols = make("Frame", body, "Columns", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 1, -92), ZIndex = 5 })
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
		make("UIListLayout", detail, "Layout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
		const status = text(body, "Status", "Ready", 18)
		status.Position = UDim2.new(0, 0, 1, -18)
		status.TextColor3 = colors.muted
		const templates = make("Folder", win, "Templates", {})
		const row = text(templates, "Row", "", 50, "TextButton")
		row.Visible = false
		const titleObj = text(row, "Title", "Item", 22)
		titleObj.Position = UDim2.fromOffset(4, 3)
		titleObj.Size = UDim2.new(1, -8, 0, 22)
		const meta = text(row, "Meta", "", 18)
		meta.Position = UDim2.fromOffset(4, 25)
		meta.Size = UDim2.new(1, -8, 0, 18)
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
			const obj = text(detail, data[1], data[2], data[4] or 28, data[3])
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
	G2L["rec_bg"] = Instance.new("ImageLabel", rec);
	G2L["rec_bg"].Name = "NAWindowBackground";
	G2L["rec_bg"].BackgroundTransparency = 1;
	G2L["rec_bg"].BorderSizePixel = 0;
	G2L["rec_bg"].Position = UDim2.fromScale(0, 0);
	G2L["rec_bg"].Size = UDim2.fromScale(1, 1);
	G2L["rec_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["rec_bg"].ImageTransparency = 0;
	G2L["rec_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["rec_bg"].ZIndex = 0;
	G2L["rec_bg"].Visible = false;
	G2L["rec_bg"].Active = false;
	G2L["rec_bg"].Selectable = false;
	G2L["rec_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["rec_bg_edge"] = Instance.new("UICorner", G2L["rec_bg"]);
	G2L["rec_bg_edge"].CornerRadius = UDim.new(0, 6);
	G2L["rec_bg_dim"] = Instance.new("Frame", G2L["rec_bg"]);
	G2L["rec_bg_dim"].Name = "NAWindowShade";
	G2L["rec_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["rec_bg_dim"].BackgroundTransparency = 1;
	G2L["rec_bg_dim"].BorderSizePixel = 0;
	G2L["rec_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["rec_bg_dim"].ZIndex = 0;
	G2L["rec_bg_dim"].Active = false;
	G2L["rec_bg_dim"].Selectable = false;
	G2L["rec_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["rec_bg_dim_edge"] = Instance.new("UICorner", G2L["rec_bg_dim"]);
	G2L["rec_bg_dim_edge"].CornerRadius = UDim.new(0, 6);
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
	const actions = make("Frame", rd, "Actions", { Size = UDim2.new(1, -12, 0, 64), BackgroundTransparency = 1, LayoutOrder = 35, ZIndex = 7 })
	make("UIGridLayout", actions, "Grid", { CellSize = UDim2.new(0.5, -3, 0, 28), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	for _, name in { "Record", "Stop", "Play", "Pause" } do rd:FindFirstChild(name).Parent = actions end
	const inter, id = window("InteractionBrowser", "Interaction Browser")
	G2L["inter_bg"] = Instance.new("ImageLabel", inter);
	G2L["inter_bg"].Name = "NAWindowBackground";
	G2L["inter_bg"].BackgroundTransparency = 1;
	G2L["inter_bg"].BorderSizePixel = 0;
	G2L["inter_bg"].Position = UDim2.fromScale(0, 0);
	G2L["inter_bg"].Size = UDim2.fromScale(1, 1);
	G2L["inter_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["inter_bg"].ImageTransparency = 0;
	G2L["inter_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["inter_bg"].ZIndex = 0;
	G2L["inter_bg"].Visible = false;
	G2L["inter_bg"].Active = false;
	G2L["inter_bg"].Selectable = false;
	G2L["inter_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["inter_bg_edge"] = Instance.new("UICorner", G2L["inter_bg"]);
	G2L["inter_bg_edge"].CornerRadius = UDim.new(0, 6);
	G2L["inter_bg_dim"] = Instance.new("Frame", G2L["inter_bg"]);
	G2L["inter_bg_dim"].Name = "NAWindowShade";
	G2L["inter_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["inter_bg_dim"].BackgroundTransparency = 1;
	G2L["inter_bg_dim"].BorderSizePixel = 0;
	G2L["inter_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["inter_bg_dim"].ZIndex = 0;
	G2L["inter_bg_dim"].Active = false;
	G2L["inter_bg_dim"].Selectable = false;
	G2L["inter_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["inter_bg_dim_edge"] = Instance.new("UICorner", G2L["inter_bg_dim"]);
	G2L["inter_bg_dim_edge"].CornerRadius = UDim.new(0, 6);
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
	G2L["prof_bg"] = Instance.new("ImageLabel", prof);
	G2L["prof_bg"].Name = "NAWindowBackground";
	G2L["prof_bg"].BackgroundTransparency = 1;
	G2L["prof_bg"].BorderSizePixel = 0;
	G2L["prof_bg"].Position = UDim2.fromScale(0, 0);
	G2L["prof_bg"].Size = UDim2.fromScale(1, 1);
	G2L["prof_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["prof_bg"].ImageTransparency = 0;
	G2L["prof_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["prof_bg"].ZIndex = 0;
	G2L["prof_bg"].Visible = false;
	G2L["prof_bg"].Active = false;
	G2L["prof_bg"].Selectable = false;
	G2L["prof_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["prof_bg_edge"] = Instance.new("UICorner", G2L["prof_bg"]);
	G2L["prof_bg_edge"].CornerRadius = UDim.new(0, 6);
	G2L["prof_bg_dim"] = Instance.new("Frame", G2L["prof_bg"]);
	G2L["prof_bg_dim"].Name = "NAWindowShade";
	G2L["prof_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["prof_bg_dim"].BackgroundTransparency = 1;
	G2L["prof_bg_dim"].BorderSizePixel = 0;
	G2L["prof_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["prof_bg_dim"].ZIndex = 0;
	G2L["prof_bg_dim"].Active = false;
	G2L["prof_bg_dim"].Selectable = false;
	G2L["prof_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["prof_bg_dim_edge"] = Instance.new("UICorner", G2L["prof_bg_dim"]);
	G2L["prof_bg_dim_edge"].CornerRadius = UDim.new(0, 6);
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
	G2L["asset_bg"] = Instance.new("ImageLabel", assets);
	G2L["asset_bg"].Name = "NAWindowBackground";
	G2L["asset_bg"].BackgroundTransparency = 1;
	G2L["asset_bg"].BorderSizePixel = 0;
	G2L["asset_bg"].Position = UDim2.fromScale(0, 0);
	G2L["asset_bg"].Size = UDim2.fromScale(1, 1);
	G2L["asset_bg"].ImageColor3 = Color3.fromRGB(255, 255, 255);
	G2L["asset_bg"].ImageTransparency = 0;
	G2L["asset_bg"].ScaleType = Enum.ScaleType.Crop;
	G2L["asset_bg"].ZIndex = 0;
	G2L["asset_bg"].Visible = false;
	G2L["asset_bg"].Active = false;
	G2L["asset_bg"].Selectable = false;
	G2L["asset_bg"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["asset_bg_edge"] = Instance.new("UICorner", G2L["asset_bg"]);
	G2L["asset_bg_edge"].CornerRadius = UDim.new(0, 6);
	G2L["asset_bg_dim"] = Instance.new("Frame", G2L["asset_bg"]);
	G2L["asset_bg_dim"].Name = "NAWindowShade";
	G2L["asset_bg_dim"].BackgroundColor3 = Color3.fromRGB(0, 0, 0);
	G2L["asset_bg_dim"].BackgroundTransparency = 1;
	G2L["asset_bg_dim"].BorderSizePixel = 0;
	G2L["asset_bg_dim"].Size = UDim2.fromScale(1, 1);
	G2L["asset_bg_dim"].ZIndex = 0;
	G2L["asset_bg_dim"].Active = false;
	G2L["asset_bg_dim"].Selectable = false;
	G2L["asset_bg_dim"]:SetAttribute("NAWindowBackgroundLayer", true);
	G2L["asset_bg_dim_edge"] = Instance.new("UICorner", G2L["asset_bg_dim"]);
	G2L["asset_bg_dim_edge"].CornerRadius = UDim.new(0, 6);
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
	stop.Size = UDim2.fromOffset(132, 30)
	stop.Position = UDim2.new(0.5, -72, 0, 60)
	stop.Visible = false
	stop.TextXAlignment = Enum.TextXAlignment.Center
	stop.ZIndex = 100
end


do
	const panel = Color3.fromRGB(31, 32, 42)
	const ink = Color3.fromRGB(245, 246, 250)
	const accent = Color3.fromRGB(155, 100, 255)
	const font = Font.new("rbxasset://fonts/families/Roboto.json")
	const function make(class, parent, name, props)
		const obj = Instance.new(class)
		obj.Name = name
		for key, value in props do obj[key] = value end
		obj.Parent = parent
		return obj
	end
	const function text(parent, name, value, class)
		const obj = make(class or "TextLabel", parent, name, {
			BackgroundTransparency = class and 0 or 1, BackgroundColor3 = panel, BorderSizePixel = 0,
			Text = value, TextSize = 11, FontFace = font, TextColor3 = ink,
			TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, 22), ZIndex = 7,
		})
		if class then make("UICorner", obj, "Corner", { CornerRadius = UDim.new(0, 6) }) end
		if class == "TextBox" then
			obj.ClearTextOnFocus = false
			obj.PlaceholderText = value
			obj.Text = ""
			make("UIPadding", obj, "Padding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
		end
		return obj
	end
	for _, data in {
		{ "EmotePicker", "Emote Picker", "Search catalog emotes", { "Play", "Set slot", "Open wheel", "Stop", "Clear slot", "Restore" }, { "1", "2", "3", "4", "5", "6", "7", "8" } },
		{ "AnimationPicker", "Animation Picker", "Search animation packs", { "Preview", "Apply type", "Apply pack", "Stop", "Reset type", "Reset all" }, { "All", "Idle", "Walk", "Run", "Jump", "Fall", "Climb", "Swim", "Swim idle", "Mood", "Sit" } },
	} do
		const win = G2L["1"]:FindFirstChild("Notepad"):Clone()
		win.Name = data[1]
		win.Size = UDim2.fromOffset(635, 550)
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Visible = false
		win.ZIndex = 3
		for _, obj in win:GetChildren() do
			if obj.Name ~= "Topbar" and obj.Name ~= "Container" and obj.Name ~= "NAWindowBackground" and not obj:IsA("UICorner") and not obj:IsA("UIStroke") and not obj:IsA("UIGradient") then obj:Destroy() end
		end
		const top = win.Topbar
		top.Size = UDim2.new(1, 0, 0, 36)
		top.Active = true
		top.ZIndex = 4
		top.Title.Text = data[2]
		top.Title.TextWrapped = false
		top.Title.Size = UDim2.new(1, -128, 1, 0)
		for _, obj in top:GetDescendants() do if obj:IsA("GuiObject") then obj.ZIndex = 5 end end
		const body = win.Container
		body:ClearAllChildren()
		body.AnchorPoint = Vector2.zero
		body.Position = UDim2.fromOffset(8, 42)
		body.Size = UDim2.new(1, -16, 1, -50)
		body.BackgroundTransparency = 1
		body.Visible = true
		body.ZIndex = 5
		const search = text(body, "Search", data[3], "TextBox")
		search.Size = UDim2.new(1, -78, 0, 26)
		const submit = text(body, "SearchButton", "Search", "TextButton")
		submit.Position = UDim2.new(1, -72, 0, 0)
		submit.Size = UDim2.fromOffset(72, 26)
		const status = text(body, "Status", "Ready")
		status.TextXAlignment = Enum.TextXAlignment.Left
		status.Position = UDim2.fromOffset(0, 30)
		status.Size = UDim2.new(1, data[1] == "AnimationPicker" and -180 or -106, 0, 20)
		if data[1] == "AnimationPicker" then
			const mode = text(body, "Mode", "Packs", "TextButton")
			mode.Position = UDim2.new(1, -174, 0, 29)
			mode.Size = UDim2.fromOffset(68, 22)
		end
		for i, name in { "Previous", "Next" } do
			const btn = text(body, name, i == 1 and "Prev" or "Next", "TextButton")
			btn.Position = UDim2.new(1, i == 1 and -100 or -48, 0, 29)
			btn.Size = UDim2.fromOffset(48, 22)
		end
		const filters = make("Frame", body, "Filters", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 22), ZIndex = 6 })
		for i, row in { { "Source", "Catalog" }, { "Sale", "All items" }, { "Sort", "Relevant" }, { "Cost", "Any price" } } do
			const btn = text(filters, row[1], row[2], "TextButton")
			btn.Position = UDim2.new((i - 1) / 4, 0, 0, 0)
			btn.Size = UDim2.new(0.25, -4, 0, 23)
		end
		const list = make("ScrollingFrame", body, "Results", {
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = accent,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
			Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 1, -254), ZIndex = 6,
		})
		make("UIGridLayout", list, "Grid", { CellSize = UDim2.new(0.25, -6, 0, 78), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder })
		const controls = make("ScrollingFrame", body, "Controls", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = accent, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Position = UDim2.new(0, 0, 1, -122), Size = UDim2.new(1, 0, 0, 122), ZIndex = 6 })
		const selected = text(controls, "Selected", "Select an item")
		selected.TextXAlignment = Enum.TextXAlignment.Left
		selected.Size = UDim2.new(1, 0, 0, 16)
		const selectors = make("Frame", controls, "Selectors", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 46), ZIndex = 6 })
		for i, label in data[5] do text(selectors, "Choice"..i, label, "TextButton") end
		const info = text(controls, "Current", "")
		info.TextXAlignment = Enum.TextXAlignment.Left
		for i, label in data[4] do text(controls, "Action"..i, label, "TextButton") end
		for _, row in { { "Favorite", "☆ Favorite" }, { "SavedSets", "Saved setups" }, { "Density", "Compact cards" } } do text(controls, row[1], row[2], "TextButton") end
		const saved = make("ScrollingFrame", body, "Saved", {
			Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), BackgroundColor3 = Color3.fromRGB(21, 22, 27),
			BackgroundTransparency = 0, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = accent,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, ZIndex = 16,
		})
		make("UICorner", saved, "Corner", { CornerRadius = UDim.new(0, 6) })
		make("UIPadding", saved, "Pad", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
		make("UIListLayout", saved, "Layout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		const head = make("Frame", saved, "Header", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 26), LayoutOrder = 1, ZIndex = 17 })
		const label = text(head, "Title", data[1] == "EmotePicker" and "Saved wheels" or "Saved animation sets")
		label.TextXAlignment, label.TextSize, label.Size = Enum.TextXAlignment.Left, 14, UDim2.new(1, -64, 1, 0)
		const close = text(head, "Close", "Back", "TextButton")
		close.Position, close.Size = UDim2.new(1, -58, 0, 0), UDim2.fromOffset(58, 26)
		const setName = text(saved, "SetName", "Name this setup", "TextBox")
		setName.LayoutOrder, setName.Size = 2, UDim2.new(1, -4, 0, 28)
		const setList = make("ScrollingFrame", saved, "List", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -4, 0, 126), AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = accent, LayoutOrder = 3, ZIndex = 17 })
		make("UIListLayout", setList, "Layout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
		const template = text(saved, "Template", "Saved setup", "TextButton")
		template.Visible, template.Size, template.ZIndex = false, UDim2.new(1, -4, 0, 26), 18
		const setActions = make("Frame", saved, "Actions", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 26), LayoutOrder = 4, ZIndex = 17 })
		for i, row in { { "Save", "Save current" }, { "Apply", "Apply setup" }, { "Delete", "Delete setup" } } do
			const btn = text(setActions, row[1], row[2], "TextButton")
			btn.Position, btn.Size = UDim2.new((i - 1) / 3, 0, 0, 0), UDim2.new(1 / 3, -4, 1, 0)
		end
		const heading = text(saved, "Heading", "Try a combo")
		heading.LayoutOrder, heading.TextXAlignment = 5, Enum.TextXAlignment.Left
		const combos = make("Frame", saved, "Combos", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 26), LayoutOrder = 6, ZIndex = 17 })
		for i = 1, 3 do
			const btn = text(combos, "Combo"..i, "Combo "..i, "TextButton")
			btn.Position, btn.Size = UDim2.new((i - 1) / 3, 0, 0, 0), UDim2.new(1 / 3, -4, 1, 0)
		end
		const prefs = make("Frame", saved, "Prefs", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 26), LayoutOrder = 7, ZIndex = 17 })
		for i, row in { { "Auto", "Apply on respawn: on" }, { "Speed", "Preview speed: 1×" } } do
			const btn = text(prefs, row[1], row[2], "TextButton")
			btn.Position, btn.Size = UDim2.new((i - 1) / 2, 0, 0, 0), UDim2.new(0.5, -4, 1, 0)
		end
		const help = text(saved, "Help", "Use the same name to update a setup. Favorites, setups and preferences save on this device.")
		help.LayoutOrder, help.Size, help.TextWrapped, help.TextTruncate = 8, UDim2.new(1, -4, 0, 32), true, Enum.TextTruncate.None
		for _, obj in saved:GetDescendants() do if obj:IsA("GuiObject") then obj.ZIndex = (obj:IsA("TextButton") or obj:IsA("TextBox")) and 19 or 18 end end
		const templates = make("Folder", win, "Templates", {})
		const card = text(templates, "Card", "", "TextButton")
		card.Visible = false
		card.Size = UDim2.fromOffset(78, 78)
		make("ImageLabel", card, "Preview", { BackgroundTransparency = 1, Image = "", Position = UDim2.fromOffset(4, 3), Size = UDim2.new(1, -8, 1, -46), ScaleType = Enum.ScaleType.Fit, ZIndex = 8 })
		const name = text(card, "ItemName", "Item")
		name.Position = UDim2.new(0, 4, 1, -42)
		name.Size = UDim2.new(1, -8, 0, 24)
		name.TextWrapped = true
		name.TextTruncate = Enum.TextTruncate.None
		name.ZIndex = 8
		const price = text(card, "Price", "")
		price.Position, price.Size = UDim2.new(0, 4, 1, -17), UDim2.new(1, -8, 0, 14)
		price.TextSize, price.TextColor3, price.ZIndex = 10, Color3.fromRGB(190, 192, 205), 8
		const favorite = text(card, "Favorite", "☆", "TextButton")
		favorite.Position, favorite.Size, favorite.TextSize, favorite.ZIndex = UDim2.new(1, -24, 0, 2), UDim2.fromOffset(22, 22), 18, 10
		favorite.BackgroundTransparency = 0.15
		for _, obj in win:GetDescendants() do if obj:IsA("UICorner") then obj.CornerRadius = UDim.new(0, 6) end end
		win.Parent = G2L["1"]
		if data[1] == "EmotePicker" then
			selected.Size = UDim2.new(1, -78, 0, 18)
			const btn = text(controls, "Preview", "Preview", "TextButton")
			btn.Position, btn.Size = UDim2.new(1, -72, 0, 0), UDim2.fromOffset(72, 18)
			btn.Active, btn.AutoButtonColor, btn.TextTransparency = false, false, 0.5
		end
		const peek = G2L["1"]:FindFirstChild("Notepad"):Clone()
		peek.Name = data[1]:gsub("Picker$", "Preview")
		peek.Size, peek.Position, peek.AnchorPoint = UDim2.fromOffset(320, 450), UDim2.fromScale(0.5, 0.5), Vector2.zero
		peek.Visible, peek.ZIndex = false, 3
		for _, obj in peek:GetChildren() do
			if obj.Name ~= "Topbar" and obj.Name ~= "Container" and obj.Name ~= "NAWindowBackground" and not obj:IsA("UICorner") and not obj:IsA("UIStroke") and not obj:IsA("UIGradient") then obj:Destroy() end
		end
		const bar = peek.Topbar
		bar.Size, bar.Active, bar.ZIndex = UDim2.new(1, 0, 0, 36), true, 4
		bar.Title.Text = data[1] == "EmotePicker" and "Emote preview" or "Animation preview"
		bar.Title.TextWrapped, bar.Title.Size = false, UDim2.new(1, -44, 1, 0)
		for _, obj in bar:GetDescendants() do
			if obj.Name == "Minimize" or obj.Name == "Maximize" then obj:Destroy()
			elseif obj:IsA("GuiObject") then obj.ZIndex = 5 end
		end
		const pane = peek.Container
		pane:ClearAllChildren()
		pane.AnchorPoint, pane.Position, pane.Size = Vector2.zero, UDim2.fromOffset(8, 42), UDim2.new(1, -16, 1, -50)
		pane.BackgroundTransparency, pane.Visible, pane.ZIndex = 1, true, 5
		const title = text(pane, "ItemName", "Select an item")
		title.Size, title.TextXAlignment = UDim2.new(1, 0, 0, 20), Enum.TextXAlignment.Left
		const clip = text(pane, "Clip", "Animation type", "TextButton")
		clip.Position, clip.Size = UDim2.fromOffset(0, 24), UDim2.new(1, 0, 0, 22)
		clip.Active, clip.AutoButtonColor = false, false
		const view = make("ViewportFrame", pane, "RigViewport", {
			Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 1, -154), BackgroundTransparency = 1,
			BorderSizePixel = 0, Ambient = Color3.fromRGB(180, 180, 195), LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1), Active = true, ZIndex = 7,
		})
		const note = text(pane, "Status", "Press Preview to view your selection")
		note.Position, note.Size, note.TextSize = UDim2.new(0, 0, 1, -98), UDim2.new(1, 0, 0, 30), 10
		note.TextWrapped, note.TextTruncate = true, Enum.TextTruncate.None
		for i, row in { { "Left", "↶ Left" }, { "Front", "Front" }, { "Right", "Right ↷" }, { "Spin", "Spin: off" }, { "Speed", "1× speed" }, { "Pause", "Pause" } } do
			const btn = text(pane, row[1], row[2], "TextButton")
			btn.Position = UDim2.new(((i - 1) % 3) / 3, 0, 1, -62 + math.floor((i - 1) / 3) * 32)
			btn.Size = UDim2.new(1 / 3, -3, 0, 26)
		end
		for _, obj in peek:GetDescendants() do if obj:IsA("UICorner") then obj.CornerRadius = UDim.new(0, 6) end end
		peek.Parent = G2L["1"]
	end
end

local W = {};
W[1] = G2L["1"]:FindFirstChild("ScriptHub");
W[2] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("UICorner");
W[3] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("UIStroker");
W[4] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("UIGradient");
W[5] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar");
W[6] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[7] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[8] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("UIStroker");
W[9] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("PublicTab"):FindFirstChild("UIStroker");
W[10] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SupportedTab");
W[11] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SupportedTab"):FindFirstChild("UICorner");
W[12] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SupportedTab"):FindFirstChild("UIStroker");
W[13] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SavedTab");
W[14] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SavedTab"):FindFirstChild("UICorner");
W[15] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("SavedTab"):FindFirstChild("UIStroker");
W[16] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Engine");
W[17] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Engine"):FindFirstChild("UICorner");
W[18] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Engine"):FindFirstChild("UIStroker");
W[19] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[20] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[21] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[22] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[23] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroker");
W[24] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[25] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[26] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[27] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[28] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[29] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroker");
W[30] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container");
W[31] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[32] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[33] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("SearchRow");
W[34] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("SearchRow"):FindFirstChild("UICorner");
W[35] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("SearchRow"):FindFirstChild("SearchBox");
W[36] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("SearchRow"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[37] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls");
W[38] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("First");
W[39] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("First"):FindFirstChild("UICorner");
W[40] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("First"):FindFirstChild("UIStroker");
W[41] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Prev");
W[42] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Prev"):FindFirstChild("UICorner");
W[43] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Prev"):FindFirstChild("UIStroker");
W[44] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Next");
W[45] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Next"):FindFirstChild("UICorner");
W[46] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Next"):FindFirstChild("UIStroker");
W[47] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Last");
W[48] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Last"):FindFirstChild("UICorner");
W[49] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Last"):FindFirstChild("UIStroker");
W[50] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Filter");
W[51] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Filter"):FindFirstChild("UICorner");
W[52] = G2L["1"]:FindFirstChild("ScriptHub"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[53] = G2L["1"]:FindFirstChild("SubplaceViewer");
W[54] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("UICorner");
W[55] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("UIStroker");
W[56] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("UIGradient");
W[57] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar");
W[58] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[59] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[60] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("UIStroker");
W[61] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[62] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[63] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[64] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[65] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[66] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroker");
W[67] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[68] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[69] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[70] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[71] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[72] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroker");
W[73] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container");
W[74] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[75] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[76] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Search");
W[77] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Search"):FindFirstChild("UICorner");
W[78] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[79] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Filter");
W[80] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Filter"):FindFirstChild("UICorner");
W[81] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[82] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Sort");
W[83] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Sort"):FindFirstChild("UICorner");
W[84] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Sort"):FindFirstChild("UIStroker");
W[85] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Current");
W[86] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Current"):FindFirstChild("UICorner");
W[87] = G2L["1"]:FindFirstChild("SubplaceViewer"):FindFirstChild("Container"):FindFirstChild("Current"):FindFirstChild("UIStroker");
W[88] = G2L["1"]:FindFirstChild("ServerList");
W[89] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("UICorner");
W[90] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("UIStroker");
W[91] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("UIGradient");
W[92] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar");
W[93] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("UIGradient");
W[94] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[95] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("UIStroker");
W[96] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[97] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[98] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[99] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroker");
W[100] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[101] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[102] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[103] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[104] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[105] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroker");
W[106] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("PlaceId");
W[107] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("PlaceId"):FindFirstChild("UICorner");
W[108] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("PlaceId"):FindFirstChild("UIStroker");
W[109] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("PlaceId"):FindFirstChild("UIPadding");
W[110] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Current"):FindFirstChild("UIStroker");
W[111] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Topbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[112] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container");
W[113] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[114] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[115] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Layout"):FindFirstChild("UIStroker");
W[116] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Sort"):FindFirstChild("UIStroker");
W[117] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("HideFull");
W[118] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("HideFull"):FindFirstChild("UICorner");
W[119] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("HideFull"):FindFirstChild("UIStroker");
W[120] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("CopyPlayers");
W[121] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("CopyPlayers"):FindFirstChild("UICorner");
W[122] = G2L["1"]:FindFirstChild("ServerList"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("CopyPlayers"):FindFirstChild("UIStroker");
W[123] = G2L["1"]:FindFirstChild("Purchases");
W[124] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Corner");
W[125] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("UIStroker");
W[126] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Gradient");
W[127] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar");
W[128] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Corner");
W[129] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("UIStroker");
W[130] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Gradient");
W[131] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[132] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[133] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[134] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[135] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("Corner");
W[136] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroker");
W[137] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[138] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("Corner");
W[139] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[140] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[141] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("Corner");
W[142] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroker");
W[143] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container");
W[144] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Corner");
W[145] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Gradient");
W[146] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Tabs"):FindFirstChild("Products"):FindFirstChild("UIStroker");
W[147] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Tabs"):FindFirstChild("GamePasses");
W[148] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Tabs"):FindFirstChild("GamePasses"):FindFirstChild("Corner");
W[149] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Tabs"):FindFirstChild("GamePasses"):FindFirstChild("UIStroker");
W[150] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products");
W[151] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search");
W[152] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search"):FindFirstChild("Corner");
W[153] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[154] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh");
W[155] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[156] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[157] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("RunAll"):FindFirstChild("UIStroker");
W[158] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("StopAll"):FindFirstChild("UIStroker");
W[159] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method");
W[160] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method"):FindFirstChild("Corner");
W[161] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method"):FindFirstChild("UIStroker");
W[162] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID");
W[163] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID"):FindFirstChild("Corner");
W[164] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID"):FindFirstChild("UIStroker");
W[165] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add");
W[166] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add"):FindFirstChild("Corner");
W[167] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add"):FindFirstChild("UIStroker");
W[168] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay");
W[169] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay"):FindFirstChild("Corner");
W[170] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay"):FindFirstChild("UIStroker");
W[171] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Body"):FindFirstChild("List");
W[172] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row");
W[173] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[174] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[175] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Run"):FindFirstChild("UIStroker");
W[176] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto");
W[177] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto"):FindFirstChild("Corner");
W[178] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto"):FindFirstChild("UIStroker");
W[179] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy");
W[180] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy"):FindFirstChild("Corner");
W[181] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("Products"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy"):FindFirstChild("UIStroker");
W[182] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses");
W[183] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search");
W[184] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search"):FindFirstChild("Corner");
W[185] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[186] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh");
W[187] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[188] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[189] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("RunAll"):FindFirstChild("UIStroker");
W[190] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("StopAll"):FindFirstChild("UIStroker");
W[191] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method");
W[192] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method"):FindFirstChild("Corner");
W[193] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Method"):FindFirstChild("UIStroker");
W[194] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID");
W[195] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID"):FindFirstChild("Corner");
W[196] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("ID"):FindFirstChild("UIStroker");
W[197] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add");
W[198] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add"):FindFirstChild("Corner");
W[199] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Add"):FindFirstChild("UIStroker");
W[200] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay");
W[201] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay"):FindFirstChild("Corner");
W[202] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Controls"):FindFirstChild("Delay"):FindFirstChild("UIStroker");
W[203] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Body"):FindFirstChild("List");
W[204] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row");
W[205] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[206] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[207] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Run"):FindFirstChild("UIStroker");
W[208] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto");
W[209] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto"):FindFirstChild("Corner");
W[210] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Auto"):FindFirstChild("UIStroker");
W[211] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy");
W[212] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy"):FindFirstChild("Corner");
W[213] = G2L["1"]:FindFirstChild("Purchases"):FindFirstChild("Container"):FindFirstChild("Pages"):FindFirstChild("GamePasses"):FindFirstChild("Content"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Copy"):FindFirstChild("UIStroker");
W[214] = G2L["1"]:FindFirstChild("ActionRecorder");
W[215] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container");
W[216] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[217] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[218] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search");
W[219] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Corner");
W[220] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[221] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Padding");
W[222] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh");
W[223] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[224] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[225] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter");
W[226] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("Corner");
W[227] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[228] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode");
W[229] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("Corner");
W[230] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("UIStroker");
W[231] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev");
W[232] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("Corner");
W[233] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("UIStroker");
W[234] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next");
W[235] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("Corner");
W[236] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("UIStroker");
W[237] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name");
W[238] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("Corner");
W[239] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("UIStroker");
W[240] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("Padding");
W[241] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Capture");
W[242] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Capture"):FindFirstChild("Corner");
W[243] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Capture"):FindFirstChild("UIStroker");
W[244] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Record");
W[245] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Record"):FindFirstChild("Corner");
W[246] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Record"):FindFirstChild("UIStroker");
W[247] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Stop");
W[248] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Stop"):FindFirstChild("Corner");
W[249] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Stop"):FindFirstChild("UIStroker");
W[250] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Play");
W[251] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Play"):FindFirstChild("Corner");
W[252] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Play"):FindFirstChild("UIStroker");
W[253] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Pause");
W[254] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Pause"):FindFirstChild("Corner");
W[255] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Actions"):FindFirstChild("Pause"):FindFirstChild("UIStroker");
W[256] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import");
W[257] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import"):FindFirstChild("Corner");
W[258] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import"):FindFirstChild("UIStroker");
W[259] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugin");
W[260] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugin"):FindFirstChild("Corner");
W[261] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugin"):FindFirstChild("UIStroker");
W[262] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export");
W[263] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("Corner");
W[264] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("UIStroker");
W[265] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeats");
W[266] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeats"):FindFirstChild("Corner");
W[267] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeats"):FindFirstChild("UIStroker");
W[268] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeats"):FindFirstChild("Padding");
W[269] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rate");
W[270] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rate"):FindFirstChild("Corner");
W[271] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rate"):FindFirstChild("UIStroker");
W[272] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rate"):FindFirstChild("Padding");
W[273] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New");
W[274] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New"):FindFirstChild("Corner");
W[275] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New"):FindFirstChild("UIStroker");
W[276] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save");
W[277] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save"):FindFirstChild("Corner");
W[278] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save"):FindFirstChild("UIStroker");
W[279] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Load");
W[280] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Load"):FindFirstChild("Corner");
W[281] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Load"):FindFirstChild("UIStroker");
W[282] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Kind");
W[283] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Kind"):FindFirstChild("Corner");
W[284] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Kind"):FindFirstChild("UIStroker");
W[285] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Value");
W[286] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Value"):FindFirstChild("Corner");
W[287] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Value"):FindFirstChild("UIStroker");
W[288] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delay");
W[289] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delay"):FindFirstChild("Corner");
W[290] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delay"):FindFirstChild("UIStroker");
W[291] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delay"):FindFirstChild("Padding");
W[292] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Extra");
W[293] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Extra"):FindFirstChild("Corner");
W[294] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Extra"):FindFirstChild("UIStroker");
W[295] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Extra"):FindFirstChild("Padding");
W[296] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Add");
W[297] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Add"):FindFirstChild("Corner");
W[298] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Add"):FindFirstChild("UIStroker");
W[299] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Update");
W[300] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Update"):FindFirstChild("Corner");
W[301] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Update"):FindFirstChild("UIStroker");
W[302] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Up");
W[303] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Up"):FindFirstChild("Corner");
W[304] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Up"):FindFirstChild("UIStroker");
W[305] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Down");
W[306] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Down"):FindFirstChild("Corner");
W[307] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Down"):FindFirstChild("UIStroker");
W[308] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete");
W[309] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete"):FindFirstChild("Corner");
W[310] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete"):FindFirstChild("UIStroker");
W[311] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer");
W[312] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Corner");
W[313] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text");
W[314] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("Corner");
W[315] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("UIStroker");
W[316] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm");
W[317] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("Corner");
W[318] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("UIStroker");
W[319] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close");
W[320] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("Corner");
W[321] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("UIStroker");
W[322] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar");
W[323] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[324] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[325] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[326] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[327] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[328] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[329] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[330] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[331] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[332] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[333] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[334] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[335] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[336] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[337] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[338] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("UICorner");
W[339] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("UIGradient");
W[340] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("UIStroke");
W[341] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Templates"):FindFirstChild("Row");
W[342] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[343] = G2L["1"]:FindFirstChild("ActionRecorder"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[344] = G2L["1"]:FindFirstChild("InteractionBrowser");
W[345] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container");
W[346] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[347] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[348] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search");
W[349] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Corner");
W[350] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[351] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Padding");
W[352] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh");
W[353] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[354] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[355] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter");
W[356] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("Corner");
W[357] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[358] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode");
W[359] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("Corner");
W[360] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("UIStroker");
W[361] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev");
W[362] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("Corner");
W[363] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("UIStroker");
W[364] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next");
W[365] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("Corner");
W[366] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("UIStroker");
W[367] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Path");
W[368] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Path"):FindFirstChild("Corner");
W[369] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Path"):FindFirstChild("UIStroker");
W[370] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Radius");
W[371] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Radius"):FindFirstChild("Corner");
W[372] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Radius"):FindFirstChild("UIStroker");
W[373] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Radius"):FindFirstChild("Padding");
W[374] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Signal");
W[375] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Signal"):FindFirstChild("Corner");
W[376] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Signal"):FindFirstChild("UIStroker");
W[377] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Once");
W[378] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Once"):FindFirstChild("Corner");
W[379] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Once"):FindFirstChild("UIStroker");
W[380] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeat");
W[381] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeat"):FindFirstChild("Corner");
W[382] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Repeat"):FindFirstChild("UIStroker");
W[383] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Interval");
W[384] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Interval"):FindFirstChild("Corner");
W[385] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Interval"):FindFirstChild("UIStroker");
W[386] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Interval"):FindFirstChild("Padding");
W[387] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop");
W[388] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop"):FindFirstChild("Corner");
W[389] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop"):FindFirstChild("UIStroker");
W[390] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Highlight");
W[391] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Highlight"):FindFirstChild("Corner");
W[392] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Highlight"):FindFirstChild("UIStroker");
W[393] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy");
W[394] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy"):FindFirstChild("Corner");
W[395] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy"):FindFirstChild("UIStroker");
W[396] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Record");
W[397] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Record"):FindFirstChild("Corner");
W[398] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Record"):FindFirstChild("UIStroker");
W[399] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer");
W[400] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Corner");
W[401] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text");
W[402] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("Corner");
W[403] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("UIStroker");
W[404] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm");
W[405] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("Corner");
W[406] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("UIStroker");
W[407] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close");
W[408] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("Corner");
W[409] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("UIStroker");
W[410] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar");
W[411] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[412] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[413] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[414] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[415] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[416] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[417] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[418] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[419] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[420] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[421] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[422] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[423] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[424] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[425] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[426] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("UICorner");
W[427] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("UIGradient");
W[428] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("UIStroke");
W[429] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Templates"):FindFirstChild("Row");
W[430] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[431] = G2L["1"]:FindFirstChild("InteractionBrowser"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[432] = G2L["1"]:FindFirstChild("GameProfiles");
W[433] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container");
W[434] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[435] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[436] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search");
W[437] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Corner");
W[438] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[439] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Padding");
W[440] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh");
W[441] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[442] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[443] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter");
W[444] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("Corner");
W[445] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[446] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode");
W[447] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("Corner");
W[448] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("UIStroker");
W[449] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev");
W[450] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("Corner");
W[451] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("UIStroker");
W[452] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next");
W[453] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("Corner");
W[454] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("UIStroker");
W[455] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name");
W[456] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("Corner");
W[457] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("UIStroker");
W[458] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Name"):FindFirstChild("Padding");
W[459] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Scope");
W[460] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Scope"):FindFirstChild("Corner");
W[461] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Scope"):FindFirstChild("UIStroker");
W[462] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Controls");
W[463] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Controls"):FindFirstChild("Corner");
W[464] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Controls"):FindFirstChild("UIStroker");
W[465] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Keys");
W[466] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Keys"):FindFirstChild("Corner");
W[467] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Keys"):FindFirstChild("UIStroker");
W[468] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Buttons");
W[469] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Buttons"):FindFirstChild("Corner");
W[470] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Buttons"):FindFirstChild("UIStroker");
W[471] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugins");
W[472] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugins"):FindFirstChild("Corner");
W[473] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Plugins"):FindFirstChild("UIStroker");
W[474] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Startup");
W[475] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Startup"):FindFirstChild("Corner");
W[476] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Startup"):FindFirstChild("UIStroker");
W[477] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Commands");
W[478] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Commands"):FindFirstChild("Corner");
W[479] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Commands"):FindFirstChild("UIStroker");
W[480] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save");
W[481] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save"):FindFirstChild("Corner");
W[482] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Save"):FindFirstChild("UIStroker");
W[483] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New");
W[484] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New"):FindFirstChild("Corner");
W[485] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("New"):FindFirstChild("UIStroker");
W[486] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview");
W[487] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview"):FindFirstChild("Corner");
W[488] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview"):FindFirstChild("UIStroker");
W[489] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Apply");
W[490] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Apply"):FindFirstChild("Corner");
W[491] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Apply"):FindFirstChild("UIStroker");
W[492] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Auto");
W[493] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Auto"):FindFirstChild("Corner");
W[494] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Auto"):FindFirstChild("UIStroker");
W[495] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Duplicate");
W[496] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Duplicate"):FindFirstChild("Corner");
W[497] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Duplicate"):FindFirstChild("UIStroker");
W[498] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete");
W[499] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete"):FindFirstChild("Corner");
W[500] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Delete"):FindFirstChild("UIStroker");
W[501] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export");
W[502] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("Corner");
W[503] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("UIStroker");
W[504] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import");
W[505] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import"):FindFirstChild("Corner");
W[506] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Import"):FindFirstChild("UIStroker");
W[507] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer");
W[508] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Corner");
W[509] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text");
W[510] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("Corner");
W[511] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("UIStroker");
W[512] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm");
W[513] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("Corner");
W[514] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("UIStroker");
W[515] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close");
W[516] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("Corner");
W[517] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("UIStroker");
W[518] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar");
W[519] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[520] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[521] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[522] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[523] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[524] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[525] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[526] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[527] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[528] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[529] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[530] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[531] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[532] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[533] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[534] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("UICorner");
W[535] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("UIGradient");
W[536] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("UIStroke");
W[537] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Templates"):FindFirstChild("Row");
W[538] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[539] = G2L["1"]:FindFirstChild("GameProfiles"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[540] = G2L["1"]:FindFirstChild("AssetBrowser");
W[541] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container");
W[542] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("UICorner");
W[543] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("UIGradient");
W[544] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search");
W[545] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Corner");
W[546] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("UIStroker");
W[547] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Search"):FindFirstChild("Padding");
W[548] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh");
W[549] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("Corner");
W[550] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Refresh"):FindFirstChild("UIStroker");
W[551] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter");
W[552] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("Corner");
W[553] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Filter"):FindFirstChild("UIStroker");
W[554] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode");
W[555] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("Corner");
W[556] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Mode"):FindFirstChild("UIStroker");
W[557] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev");
W[558] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("Corner");
W[559] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Prev"):FindFirstChild("UIStroker");
W[560] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next");
W[561] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("Corner");
W[562] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Toolbar"):FindFirstChild("Next"):FindFirstChild("UIStroker");
W[563] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("ID");
W[564] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("ID"):FindFirstChild("Corner");
W[565] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("ID"):FindFirstChild("UIStroker");
W[566] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Paths");
W[567] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Paths"):FindFirstChild("Corner");
W[568] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Paths"):FindFirstChild("UIStroker");
W[569] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview");
W[570] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview"):FindFirstChild("Corner");
W[571] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Preview"):FindFirstChild("UIStroker");
W[572] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop");
W[573] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop"):FindFirstChild("Corner");
W[574] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Stop"):FindFirstChild("UIStroker");
W[575] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rotate");
W[576] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rotate"):FindFirstChild("Corner");
W[577] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Rotate"):FindFirstChild("UIStroker");
W[578] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Favorite");
W[579] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Favorite"):FindFirstChild("Corner");
W[580] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Favorite"):FindFirstChild("UIStroker");
W[581] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy");
W[582] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy"):FindFirstChild("Corner");
W[583] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Copy"):FindFirstChild("UIStroker");
W[584] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("CopyPath");
W[585] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("CopyPath"):FindFirstChild("Corner");
W[586] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("CopyPath"):FindFirstChild("UIStroker");
W[587] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export");
W[588] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("Corner");
W[589] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Columns"):FindFirstChild("Detail"):FindFirstChild("Export"):FindFirstChild("UIStroker");
W[590] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer");
W[591] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Corner");
W[592] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text");
W[593] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("Corner");
W[594] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Content"):FindFirstChild("Text"):FindFirstChild("UIStroker");
W[595] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm");
W[596] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("Corner");
W[597] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Confirm"):FindFirstChild("UIStroker");
W[598] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close");
W[599] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("Corner");
W[600] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Container"):FindFirstChild("Transfer"):FindFirstChild("Close"):FindFirstChild("UIStroker");
W[601] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar");
W[602] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[603] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[604] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[605] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[606] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[607] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[608] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[609] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[610] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[611] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[612] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[613] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[614] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[615] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[616] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[617] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("UICorner");
W[618] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("UIGradient");
W[619] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("UIStroke");
W[620] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Templates"):FindFirstChild("Row");
W[621] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("Corner");
W[622] = G2L["1"]:FindFirstChild("AssetBrowser"):FindFirstChild("Templates"):FindFirstChild("Row"):FindFirstChild("UIStroker");
W[623] = G2L["1"]:FindFirstChild("EmotePicker");
W[624] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("NAWindowBackground"):FindFirstChild("UICorner");
W[625] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("NAWindowBackground"):FindFirstChild("NAWindowShade"):FindFirstChild("UICorner");
W[626] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Search");
W[627] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Search"):FindFirstChild("Corner");
W[628] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("SearchButton");
W[629] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("SearchButton"):FindFirstChild("Corner");
W[630] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Previous");
W[631] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Previous"):FindFirstChild("Corner");
W[632] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Next");
W[633] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Next"):FindFirstChild("Corner");
W[634] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Source");
W[635] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Source"):FindFirstChild("Corner");
W[636] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sale");
W[637] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sale"):FindFirstChild("Corner");
W[638] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sort");
W[639] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sort"):FindFirstChild("Corner");
W[640] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Cost");
W[641] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Cost"):FindFirstChild("Corner");
W[642] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Results");
W[643] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls");
W[644] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice1");
W[645] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice1"):FindFirstChild("Corner");
W[646] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice2");
W[647] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice2"):FindFirstChild("Corner");
W[648] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice3");
W[649] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice3"):FindFirstChild("Corner");
W[650] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice4");
W[651] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice4"):FindFirstChild("Corner");
W[652] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice5");
W[653] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice5"):FindFirstChild("Corner");
W[654] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice6");
W[655] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice6"):FindFirstChild("Corner");
W[656] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice7");
W[657] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice7"):FindFirstChild("Corner");
W[658] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice8");
W[659] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice8"):FindFirstChild("Corner");
W[660] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action1");
W[661] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action1"):FindFirstChild("Corner");
W[662] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action2");
W[663] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action2"):FindFirstChild("Corner");
W[664] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action3");
W[665] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action3"):FindFirstChild("Corner");
W[666] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action4");
W[667] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action4"):FindFirstChild("Corner");
W[668] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action5");
W[669] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action5"):FindFirstChild("Corner");
W[670] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action6");
W[671] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action6"):FindFirstChild("Corner");
W[672] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Favorite");
W[673] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Favorite"):FindFirstChild("Corner");
W[674] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("SavedSets");
W[675] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("SavedSets"):FindFirstChild("Corner");
W[676] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Density");
W[677] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Density"):FindFirstChild("Corner");
W[678] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Preview");
W[679] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Preview"):FindFirstChild("Corner");
W[680] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved");
W[681] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Corner");
W[682] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Header"):FindFirstChild("Close");
W[683] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Header"):FindFirstChild("Close"):FindFirstChild("Corner");
W[684] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("SetName");
W[685] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("SetName"):FindFirstChild("Corner");
W[686] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("List");
W[687] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Template");
W[688] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Template"):FindFirstChild("Corner");
W[689] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Save");
W[690] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Save"):FindFirstChild("Corner");
W[691] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Apply");
W[692] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Apply"):FindFirstChild("Corner");
W[693] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Delete");
W[694] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Delete"):FindFirstChild("Corner");
W[695] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo1");
W[696] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo1"):FindFirstChild("Corner");
W[697] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo2");
W[698] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo2"):FindFirstChild("Corner");
W[699] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo3");
W[700] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo3"):FindFirstChild("Corner");
W[701] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Auto");
W[702] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Auto"):FindFirstChild("Corner");
W[703] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Speed");
W[704] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Speed"):FindFirstChild("Corner");
W[705] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar");
W[706] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[707] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[708] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[709] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[710] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[711] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[712] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[713] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[714] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[715] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[716] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[717] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[718] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[719] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[720] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[721] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("UICorner");
W[722] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("UIGradient");
W[723] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("UIStroke");
W[724] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Templates"):FindFirstChild("Card");
W[725] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Corner");
W[726] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Favorite");
W[727] = G2L["1"]:FindFirstChild("EmotePicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Favorite"):FindFirstChild("Corner");
W[728] = G2L["1"]:FindFirstChild("EmotePreview");
W[729] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("NAWindowBackground"):FindFirstChild("UICorner");
W[730] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("NAWindowBackground"):FindFirstChild("NAWindowShade"):FindFirstChild("UICorner");
W[731] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Clip");
W[732] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Clip"):FindFirstChild("Corner");
W[733] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Left");
W[734] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Left"):FindFirstChild("Corner");
W[735] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Front");
W[736] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Front"):FindFirstChild("Corner");
W[737] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Right");
W[738] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Right"):FindFirstChild("Corner");
W[739] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Spin");
W[740] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Spin"):FindFirstChild("Corner");
W[741] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Speed");
W[742] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Speed"):FindFirstChild("Corner");
W[743] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Pause");
W[744] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Container"):FindFirstChild("Pause"):FindFirstChild("Corner");
W[745] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar");
W[746] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[747] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[748] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[749] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[750] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[751] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[752] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[753] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[754] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[755] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("UICorner");
W[756] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("UIGradient");
W[757] = G2L["1"]:FindFirstChild("EmotePreview"):FindFirstChild("UIStroke");
W[758] = G2L["1"]:FindFirstChild("AnimationPicker");
W[759] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("NAWindowBackground"):FindFirstChild("UICorner");
W[760] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("NAWindowBackground"):FindFirstChild("NAWindowShade"):FindFirstChild("UICorner");
W[761] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Search");
W[762] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Search"):FindFirstChild("Corner");
W[763] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("SearchButton");
W[764] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("SearchButton"):FindFirstChild("Corner");
W[765] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Mode");
W[766] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Mode"):FindFirstChild("Corner");
W[767] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Previous");
W[768] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Previous"):FindFirstChild("Corner");
W[769] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Next");
W[770] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Next"):FindFirstChild("Corner");
W[771] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Source");
W[772] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Source"):FindFirstChild("Corner");
W[773] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sale");
W[774] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sale"):FindFirstChild("Corner");
W[775] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sort");
W[776] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Sort"):FindFirstChild("Corner");
W[777] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Cost");
W[778] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Filters"):FindFirstChild("Cost"):FindFirstChild("Corner");
W[779] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Results");
W[780] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls");
W[781] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice1");
W[782] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice1"):FindFirstChild("Corner");
W[783] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice2");
W[784] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice2"):FindFirstChild("Corner");
W[785] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice3");
W[786] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice3"):FindFirstChild("Corner");
W[787] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice4");
W[788] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice4"):FindFirstChild("Corner");
W[789] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice5");
W[790] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice5"):FindFirstChild("Corner");
W[791] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice6");
W[792] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice6"):FindFirstChild("Corner");
W[793] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice7");
W[794] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice7"):FindFirstChild("Corner");
W[795] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice8");
W[796] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice8"):FindFirstChild("Corner");
W[797] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice9");
W[798] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice9"):FindFirstChild("Corner");
W[799] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice10");
W[800] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice10"):FindFirstChild("Corner");
W[801] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice11");
W[802] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Selectors"):FindFirstChild("Choice11"):FindFirstChild("Corner");
W[803] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action1");
W[804] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action1"):FindFirstChild("Corner");
W[805] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action2");
W[806] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action2"):FindFirstChild("Corner");
W[807] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action3");
W[808] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action3"):FindFirstChild("Corner");
W[809] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action4");
W[810] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action4"):FindFirstChild("Corner");
W[811] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action5");
W[812] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action5"):FindFirstChild("Corner");
W[813] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action6");
W[814] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Action6"):FindFirstChild("Corner");
W[815] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Favorite");
W[816] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Favorite"):FindFirstChild("Corner");
W[817] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("SavedSets");
W[818] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("SavedSets"):FindFirstChild("Corner");
W[819] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Density");
W[820] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Controls"):FindFirstChild("Density"):FindFirstChild("Corner");
W[821] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved");
W[822] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Corner");
W[823] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Header"):FindFirstChild("Close");
W[824] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Header"):FindFirstChild("Close"):FindFirstChild("Corner");
W[825] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("SetName");
W[826] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("SetName"):FindFirstChild("Corner");
W[827] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("List");
W[828] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Template");
W[829] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Template"):FindFirstChild("Corner");
W[830] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Save");
W[831] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Save"):FindFirstChild("Corner");
W[832] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Apply");
W[833] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Apply"):FindFirstChild("Corner");
W[834] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Delete");
W[835] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Actions"):FindFirstChild("Delete"):FindFirstChild("Corner");
W[836] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo1");
W[837] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo1"):FindFirstChild("Corner");
W[838] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo2");
W[839] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo2"):FindFirstChild("Corner");
W[840] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo3");
W[841] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Combos"):FindFirstChild("Combo3"):FindFirstChild("Corner");
W[842] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Auto");
W[843] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Auto"):FindFirstChild("Corner");
W[844] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Speed");
W[845] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Container"):FindFirstChild("Saved"):FindFirstChild("Prefs"):FindFirstChild("Speed"):FindFirstChild("Corner");
W[846] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar");
W[847] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[848] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[849] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[850] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[851] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[852] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[853] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize");
W[854] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UICorner");
W[855] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Minimize"):FindFirstChild("UIStroke");
W[856] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize");
W[857] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UICorner");
W[858] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Maximize"):FindFirstChild("UIStroker");
W[859] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[860] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[861] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[862] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("UICorner");
W[863] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("UIGradient");
W[864] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("UIStroke");
W[865] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Templates"):FindFirstChild("Card");
W[866] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Corner");
W[867] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Favorite");
W[868] = G2L["1"]:FindFirstChild("AnimationPicker"):FindFirstChild("Templates"):FindFirstChild("Card"):FindFirstChild("Favorite"):FindFirstChild("Corner");
W[869] = G2L["1"]:FindFirstChild("AnimationPreview");
W[870] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("NAWindowBackground"):FindFirstChild("UICorner");
W[871] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("NAWindowBackground"):FindFirstChild("NAWindowShade"):FindFirstChild("UICorner");
W[872] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Clip");
W[873] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Clip"):FindFirstChild("Corner");
W[874] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Left");
W[875] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Left"):FindFirstChild("Corner");
W[876] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Front");
W[877] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Front"):FindFirstChild("Corner");
W[878] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Right");
W[879] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Right"):FindFirstChild("Corner");
W[880] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Spin");
W[881] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Spin"):FindFirstChild("Corner");
W[882] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Speed");
W[883] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Speed"):FindFirstChild("Corner");
W[884] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Pause");
W[885] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Container"):FindFirstChild("Pause"):FindFirstChild("Corner");
W[886] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar");
W[887] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("HeaderAccent");
W[888] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("HeaderDivider");
W[889] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("TopbarGradient");
W[890] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("Exit");
W[891] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UICorner");
W[892] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("Exit"):FindFirstChild("UIStroke");
W[893] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("Title");
W[894] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("UICorner");
W[895] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("Topbar"):FindFirstChild("UIStroke");
W[896] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("UICorner");
W[897] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("UIGradient");
W[898] = G2L["1"]:FindFirstChild("AnimationPreview"):FindFirstChild("UIStroke");
G2L["1"]:SetAttribute("NAUILayoutRevision","Places-Browser-10b")
G2L["2"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["4"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["6"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["6"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["workshop_1"] = Instance.new("UIPadding",G2L["6"]);
do local o = G2L["workshop_1"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["c"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["e"].Transparency = 0.75;
G2L["f"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["f"].BackgroundTransparency = 0.04;
G2L["f"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["11"].Transparency = 0.42;
G2L["12"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["14"].Transparency = 0.75;
G2L["8"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["chat_header_accent"].Visible = false;
G2L["chat_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["9"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["9"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["a"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["15"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["15"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["17"].Transparency = 1;
G2L["18"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["18"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["1a"].Transparency = 1;
G2L["chat_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["chat_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["chat_maximize_stroke"].Transparency = 1;
G2L["1b"].Transparency = 0.92;
G2L["workshop_2"] = Instance.new("TextLabel",G2L["8"]);
G2L["workshop_2"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_2"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_2"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_2"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "we-chat";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_2"]:SetAttribute("NAIcon","messages-square");
G2L["workshop_3"] = Instance.new("UICorner",G2L["workshop_2"]);
do local o = G2L["workshop_3"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["1d"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["1e"].Transparency = 0.24;
G2L["1f"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["20"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["20"]:SetAttribute("NAWorkshopCommands",true)
G2L["21"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["23"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["23"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["workshop_4"] = Instance.new("UIPadding",G2L["23"]);
do local o = G2L["workshop_4"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["25"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["25"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["27"].Transparency = 0.42;
G2L["commands_category_filter"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["commands_category_arrow"].Visible = false;
G2L["commands_category_menu"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["commands_category_menu"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["commands_category_menu"]:SetAttribute("NACommandRail",true)
G2L["commands_category_all"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_all_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_movement"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_movement_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_teleport"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_teleport_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_character"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_character_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_combat"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_combat_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_visuals"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_visuals_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_camera"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_camera_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_world"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_world_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_tools"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_tools_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_audio"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_audio_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_chat"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_chat_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_players"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_players_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_scripting"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_scripting_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_utility"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_utility_pad"].PaddingRight = UDim.new(0,9);
G2L["commands_category_plugins"].BackgroundColor3 = Color3.fromRGB(64,58,91);
G2L["commands_category_plugins_pad"].PaddingRight = UDim.new(0,9);
G2L["29"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["2a"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["commands_header_accent"].Visible = false;
G2L["commands_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["commands_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["2b"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["2b"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["2d"].Transparency = 1;
G2L["2e"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["2e"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["30"].Transparency = 1;
G2L["commands_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["commands_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["commands_maximize_stroke"].Transparency = 1;
G2L["31"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["31"].TextTruncate = Enum.TextTruncate.AtEnd;
G2L["33"].Transparency = 0.92;
G2L["workshop_5"] = Instance.new("TextLabel",G2L["2a"]);
G2L["workshop_5"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_5"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_5"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_5"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "list-bulleted";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_5"]:SetAttribute("NAIcon","list");
G2L["workshop_6"] = Instance.new("UICorner",G2L["workshop_5"]);
do local o = G2L["workshop_6"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["35"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["36"].Transparency = 0.24;
G2L["37"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["38"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["39"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["3b"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["workshop_7"] = Instance.new("UIPadding",G2L["3b"]);
do local o = G2L["workshop_7"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["3e"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["3f"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["3f"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["41"].Transparency = 0.42;
G2L["42"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["console_header_accent"].Visible = false;
G2L["console_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["console_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["43"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["43"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["45"].Transparency = 1;
G2L["46"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["46"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["48"].Transparency = 1;
G2L["console_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["console_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["console_maximize_stroke"].Transparency = 1;
G2L["49"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["4b"].Transparency = 0.75;
G2L["4c"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["4e"].Transparency = 0.92;
G2L["50"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["51"].Transparency = 0.24;
G2L["54"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["56"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["cmdbar_outline"].Transparency = 0.28;
G2L["cmdbar_prompt"].TextColor3 = Color3.fromRGB(183,172,255);
G2L["75"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["76"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["settings_sidebar_surface"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["settings_sidebar_surface_stroke"].Transparency = 0.8;
G2L["78"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["7b"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["7f"].Transparency = 1;
G2L["80"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["80"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["82"].Transparency = 0.45;
G2L["85"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["settings_pages_stroke"].Transparency = 0.8;
G2L["86"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["88"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["89"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["8b"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["90"].Transparency = 0.82;
G2L["92"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["94"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["9d"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["9e"].TextColor3 = Color3.fromRGB(183,172,255);
G2L["9e"].FontFace = Font.new("rbxasset://fonts/families/Roboto.json",Enum.FontWeight.Bold,Enum.FontStyle.Normal);
G2L["9f"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["a1"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["a2"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["a3"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["a5"].Transparency = 0.82;
G2L["a6"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["a8"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["a9"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["aa"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["ac"].Transparency = 0.82;
G2L["ad"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["b7"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["b9"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["bb"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["workshop_8"] = Instance.new("UIPadding",G2L["bb"]);
do local o = G2L["workshop_8"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["bc"].Transparency = 0.82;
G2L["c3"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["c6"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["c8"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["workshop_9"] = Instance.new("UIPadding",G2L["c8"]);
do local o = G2L["workshop_9"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["c9"].Transparency = 0.82;
G2L["ca"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["cc"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["workshop_10"] = Instance.new("UIPadding",G2L["cc"]);
do local o = G2L["workshop_10"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["cd"].Transparency = 0.82;
G2L["ce"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["d0"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["workshop_11"] = Instance.new("UIPadding",G2L["d0"]);
do local o = G2L["workshop_11"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
G2L["d1"].Transparency = 0.82;
G2L["d2"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["d4"].Transparency = 0.82;
G2L["d7"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["d9"].Transparency = 0.82;
G2L["dd"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["df"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["125"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["127"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["127"].TextSize = 13;
G2L["12c"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["130"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["e3"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["e4"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["settings_header_accent"].Visible = false;
G2L["settings_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["settings_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["e5"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["e5"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["e7"].Transparency = 1;
G2L["e8"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["e8"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["ea"].Transparency = 1;
G2L["settings_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["settings_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["settings_maximize_stroke"].Transparency = 1;
G2L["eb"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["e4t"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["e4t"].BackgroundTransparency = 0.04;
G2L["e4t"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["e4v"].Transparency = 0.42;
G2L["e4w"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["e4y"].Transparency = 0.75;
G2L["ed"].Transparency = 0.92;
G2L["workshop_12"] = Instance.new("TextLabel",G2L["e4"]);
G2L["workshop_12"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_12"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_12"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_12"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "gear";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_12"]:SetAttribute("NAIcon","settings");
G2L["workshop_13"] = Instance.new("UICorner",G2L["workshop_12"]);
do local o = G2L["workshop_13"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["ef"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["f0"].Transparency = 0.24;
G2L["f1"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["f3"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["f4"].Transparency = 0.24;
G2L["f5"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["waypoint_header_accent"].Visible = false;
G2L["waypoint_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["waypoint_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["f7"].Transparency = 0.92;
G2L["f8"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["f8"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["fa"].Transparency = 1;
G2L["fb"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["fb"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["fd"].Transparency = 1;
G2L["waypoint_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["waypoint_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["waypoint_maximize_stroke"].Transparency = 1;
G2L["fe"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["workshop_14"] = Instance.new("TextLabel",G2L["f5"]);
G2L["workshop_14"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_14"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_14"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_14"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "xbox-a";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_14"]:SetAttribute("NAIcon","keyboard");
G2L["workshop_15"] = Instance.new("UICorner",G2L["workshop_14"]);
do local o = G2L["workshop_15"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["ff"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["101"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["102"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["102"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["104"].Transparency = 0.42;
G2L["waypoint_name_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["waypoint_name_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["waypoint_name_input_stroke"].Transparency = 0.42;
G2L["waypoint_coord_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["waypoint_coord_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["waypoint_coord_input_stroke"].Transparency = 0.42;
G2L["waypoint_current_btn"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["waypoint_current_btn_stroke"].Transparency = 0.75;
G2L["waypoint_set_btn"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["waypoint_set_btn_stroke"].Transparency = 0.75;
G2L["107"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["10c"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["10c"].BackgroundTransparency = 0.06;
G2L["waypoint_edit_btn"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["waypoint_edit_btn"].BackgroundTransparency = 0.06;
G2L["10e"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["10e"].BackgroundTransparency = 0.06;
G2L["waypoint_rename_btn"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["waypoint_rename_btn"].BackgroundTransparency = 0.06;
G2L["waypoint_path_btn"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["waypoint_path_btn"].BackgroundTransparency = 0.06;
G2L["110"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["110"].BackgroundTransparency = 0.06;
G2L["112"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["113"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["117"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["118"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["binders_header_accent"].Visible = false;
G2L["binders_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["binders_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["119"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["119"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["11b"].Transparency = 1;
G2L["11c"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["11c"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["11e"].Transparency = 1;
G2L["binders_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["binders_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["binders_maximize_stroke"].Transparency = 1;
G2L["11f"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["121"].Transparency = 0.92;
G2L["workshop_16"] = Instance.new("TextLabel",G2L["118"]);
G2L["workshop_16"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_16"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_16"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_16"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "list-bulleted";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_16"]:SetAttribute("NAIcon","list");
G2L["workshop_17"] = Instance.new("UICorner",G2L["workshop_16"]);
do local o = G2L["workshop_17"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["123"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["124"].Transparency = 0.24;
G2L["executor_frame"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["executor_container"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["executor_container_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["executor_topbar"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["executor_header_accent"].Visible = false;
G2L["executor_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["executor_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["executor_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["executor_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["executor_exit_stroke"].Transparency = 1;
G2L["executor_minimize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["executor_minimize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["executor_minimize_stroke"].Transparency = 1;
G2L["executor_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["executor_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["executor_maximize_stroke"].Transparency = 1;
G2L["executor_settings"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["executor_settings_stroke"].Transparency = 0.75;
G2L["executor_title"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["workshop_18"] = Instance.new("TextLabel",G2L["executor_topbar"]);
G2L["workshop_18"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_18"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_18"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_18"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "hammer-code";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_18"]:SetAttribute("NAIcon","code");
G2L["workshop_19"] = Instance.new("UICorner",G2L["workshop_18"]);
do local o = G2L["workshop_19"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["executor_stroke"].Transparency = 0.24;
G2L["executor_frame_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["command_keybinds_frame"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["command_keybinds_container"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["command_keybinds_container_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["command_keybinds_topbar"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["keybinds_header_accent"].Visible = false;
G2L["keybinds_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["command_keybinds_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["command_keybinds_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["command_keybinds_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["command_keybinds_exit_stroke"].Transparency = 1;
G2L["command_keybinds_minimize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["command_keybinds_minimize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["command_keybinds_minimize_stroke"].Transparency = 1;
G2L["command_keybinds_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["command_keybinds_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["command_keybinds_maximize_stroke"].Transparency = 1;
G2L["command_keybinds_title"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["command_keybinds_topbar_stroke"].Transparency = 0.92;
G2L["workshop_20"] = Instance.new("TextLabel",G2L["command_keybinds_topbar"]);
G2L["workshop_20"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_20"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_20"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_20"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "xbox-a";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_20"]:SetAttribute("NAIcon","keyboard");
G2L["workshop_21"] = Instance.new("UICorner",G2L["workshop_20"]);
do local o = G2L["workshop_21"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["command_keybinds_frame_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["command_keybinds_frame_stroke"].Transparency = 0.24;
G2L["notepad_frame"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["notepad_container"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["notepad_container_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["notepad_topbar"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["notepad_header_accent"].Visible = false;
G2L["notepad_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["notepad_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["notepad_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["notepad_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["notepad_exit_stroke"].Transparency = 1;
G2L["notepad_minimize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["notepad_minimize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["notepad_minimize_stroke"].Transparency = 1;
G2L["notepad_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["notepad_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["notepad_maximize_stroke"].Transparency = 1;
G2L["notepad_title"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["notepad_topbar_stroke"].Transparency = 0.92;
G2L["workshop_22"] = Instance.new("TextLabel",G2L["notepad_topbar"]);
G2L["workshop_22"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_22"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_22"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_22"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "three-ring-note";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_22"]:SetAttribute("NAIcon","notebook-pen");
G2L["workshop_23"] = Instance.new("UICorner",G2L["workshop_22"]);
do local o = G2L["workshop_23"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["notepad_frame_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["notepad_frame_stroke"].Transparency = 0.24;
G2L["plugins_frame"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["plugins_container"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["plugins_container_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["plugins_filter"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["plugins_filter"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["plugins_filter_stroke"].Transparency = 0.42;
G2L["plugins_list"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["plugins_topbar"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["plugins_header_accent"].Visible = false;
G2L["plugins_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["plugins_topbar_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["plugins_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["plugins_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["plugins_exit_stroke"].Transparency = 1;
G2L["plugins_minimize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["plugins_minimize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["plugins_minimize_stroke"].Transparency = 1;
G2L["plugins_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["plugins_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["plugins_maximize_stroke"].Transparency = 1;
G2L["plugins_title"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["plugins_topbar_stroke"].Transparency = 0.92;
G2L["workshop_24"] = Instance.new("TextLabel",G2L["plugins_topbar"]);
G2L["workshop_24"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_24"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_24"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_24"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "nebula";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_24"]:SetAttribute("NAIcon","puzzle");
G2L["workshop_25"] = Instance.new("UICorner",G2L["workshop_24"]);
do local o = G2L["workshop_25"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["plugins_frame_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["plugins_frame_stroke"].Transparency = 0.24;
G2L["music_frame"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_container"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["music_container_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["music_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_input_stroke"].Transparency = 0.42;
G2L["music_load"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_load_stroke"].Transparency = 0.75;
G2L["music_play"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_play_stroke"].Transparency = 0.75;
G2L["music_pause"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_pause_stroke"].Transparency = 0.75;
G2L["music_resume"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_resume_stroke"].Transparency = 0.75;
G2L["music_stop"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_stop_stroke"].Transparency = 0.75;
G2L["music_prev"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_prev_stroke"].Transparency = 0.75;
G2L["music_next"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_next_stroke"].Transparency = 0.75;
G2L["music_loop"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_loop_stroke"].Transparency = 0.75;
G2L["music_mode"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_mode_stroke"].Transparency = 0.75;
G2L["music_refresh"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_refresh_stroke"].Transparency = 0.75;
G2L["music_vol_box"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_vol_box"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_speed_box"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_speed_box"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_start"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_start"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_start_stroke"].Transparency = 0.42;
G2L["music_end"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_end"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_end_stroke"].Transparency = 0.42;
G2L["music_start_here"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_start_here_stroke"].Transparency = 0.75;
G2L["music_end_here"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_end_here_stroke"].Transparency = 0.75;
G2L["music_clear_loop"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_clear_loop_stroke"].Transparency = 0.75;
G2L["music_name"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_name"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_name_stroke"].Transparency = 0.42;
G2L["music_rename"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_rename_stroke"].Transparency = 0.75;
G2L["music_search"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_search"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_search_stroke"].Transparency = 0.42;
G2L["music_seek_box"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["music_seek_box"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["music_seek_box_stroke"].Transparency = 0.42;
G2L["music_seek"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["music_seek_stroke"].Transparency = 0.75;
G2L["music_list"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["music_topbar"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["music_header_accent"].Visible = false;
G2L["music_header_divider"].BackgroundColor3 = Color3.fromRGB(100,111,131);
G2L["commands_topbar_gradient0"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["music_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["music_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["music_exit_stroke"].Transparency = 1;
G2L["music_minimize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["music_minimize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["music_minimize_stroke"].Transparency = 1;
G2L["music_maximize"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["music_maximize"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["music_maximize_stroke"].Transparency = 1;
G2L["music_title"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["music_topbar_stroke"].Transparency = 0.92;
G2L["workshop_26"] = Instance.new("TextLabel",G2L["music_topbar"]);
G2L["workshop_26"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_26"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_26"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_26"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "music-note";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_26"]:SetAttribute("NAIcon","music");
G2L["workshop_27"] = Instance.new("UICorner",G2L["workshop_26"]);
do local o = G2L["workshop_27"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
G2L["music_frame_gradient"].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["music_frame_stroke"].Transparency = 0.24;
W[1].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[1].BackgroundTransparency = 0.02;
G2L["hub_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["hub_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[2].CornerRadius = UDim.new(0,6);
do local o = W[3];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[4].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[5].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[5].BackgroundTransparency = 0;
W[6].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[7].CornerRadius = UDim.new(0,0);
do local o = W[8];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
do local o = W[9];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[10].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[10].BackgroundTransparency = 0.06;
W[11].CornerRadius = UDim.new(0,6);
do local o = W[12];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[13].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[13].BackgroundTransparency = 0.06;
W[14].CornerRadius = UDim.new(0,6);
do local o = W[15];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[16].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[16].BackgroundTransparency = 0.06;
W[17].CornerRadius = UDim.new(0,6);
do local o = W[18];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
do local o = W[19];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
o.AnchorPoint = Vector2.new(0,0.5);
end
W[19].TextColor3 = Color3.fromRGB(237,240,247);
W[20].Visible = false;
W[21].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[21];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-68,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[21].TextColor3 = Color3.fromRGB(237,240,247);
W[22].CornerRadius = UDim.new(0,6);
do local o = W[23];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[24].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[24];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[24].TextColor3 = Color3.fromRGB(237,240,247);
W[25].CornerRadius = UDim.new(0,6);
do local o = W[26];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[27].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[27];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[27].TextColor3 = Color3.fromRGB(237,240,247);
W[28].CornerRadius = UDim.new(0,6);
do local o = W[29];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
G2L["workshop_28"] = Instance.new("TextLabel",W[5]);
G2L["workshop_28"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_28"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_28"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_28"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "hammer-code";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_28"]:SetAttribute("NAIcon","code");
G2L["workshop_29"] = Instance.new("UICorner",G2L["workshop_28"]);
do local o = G2L["workshop_29"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[30].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[30].BackgroundTransparency = 0;
W[31].CornerRadius = UDim.new(0,6);
W[32].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[33].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[34].CornerRadius = UDim.new(0,6);
W[35].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["workshop_30"] = Instance.new("UIPadding",W[35]);
do local o = G2L["workshop_30"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
do local o = W[36];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[37].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[38].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[38].BackgroundTransparency = 0.06;
W[39].CornerRadius = UDim.new(0,6);
do local o = W[40];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[41].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[41].BackgroundTransparency = 0.06;
W[42].CornerRadius = UDim.new(0,6);
do local o = W[43];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[44].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[44].BackgroundTransparency = 0.06;
W[45].CornerRadius = UDim.new(0,6);
do local o = W[46];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[47].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[47].BackgroundTransparency = 0.06;
W[48].CornerRadius = UDim.new(0,6);
do local o = W[49];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[50].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[50].BackgroundTransparency = 0.06;
W[51].CornerRadius = UDim.new(0,6);
do local o = W[52];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[53].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[53].BackgroundTransparency = 0.02;
G2L["place_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["place_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[54].CornerRadius = UDim.new(0,6);
do local o = W[55];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[56].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[57].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[57].BackgroundTransparency = 0;
W[58].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[59].CornerRadius = UDim.new(0,0);
do local o = W[60];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
do local o = W[61];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
o.AnchorPoint = Vector2.new(0,0.5);
end
W[61].TextColor3 = Color3.fromRGB(237,240,247);
W[62].Visible = false;
do local o = W[63];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[64].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[64];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-68,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[64].TextColor3 = Color3.fromRGB(237,240,247);
W[65].CornerRadius = UDim.new(0,6);
do local o = W[66];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[67].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[67];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[67].TextColor3 = Color3.fromRGB(237,240,247);
W[68].CornerRadius = UDim.new(0,6);
do local o = W[69];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[70].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[70];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[70].TextColor3 = Color3.fromRGB(237,240,247);
W[71].CornerRadius = UDim.new(0,6);
do local o = W[72];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
G2L["workshop_31"] = Instance.new("TextLabel",W[57]);
G2L["workshop_31"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_31"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_31"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_31"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "location-pin";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_31"]:SetAttribute("NAIcon","map-pin");
G2L["workshop_32"] = Instance.new("UICorner",G2L["workshop_31"]);
do local o = G2L["workshop_32"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[73].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[73].BackgroundTransparency = 0;
W[74].CornerRadius = UDim.new(0,6);
W[75].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[76].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[76].BackgroundTransparency = 0.04;
W[76].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[77].CornerRadius = UDim.new(0,6);
do local o = W[78];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.42;
end
G2L["workshop_33"] = Instance.new("UIPadding",W[76]);
do local o = G2L["workshop_33"];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
o.Name = "UIPadding";
end
W[79].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[79].BackgroundTransparency = 0.06;
W[80].CornerRadius = UDim.new(0,6);
do local o = W[81];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[82].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[82].BackgroundTransparency = 0.06;
W[83].CornerRadius = UDim.new(0,6);
do local o = W[84];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[85].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[85].BackgroundTransparency = 0.06;
W[86].CornerRadius = UDim.new(0,6);
do local o = W[87];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[88].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[88].BackgroundTransparency = 0.02;
G2L["server_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["server_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[89].CornerRadius = UDim.new(0,6);
do local o = W[90];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[91].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[92].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[92].BackgroundTransparency = 0;
W[93].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[94].CornerRadius = UDim.new(0,0);
do local o = W[95];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
do local o = W[96];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-355,1,0);
o.AnchorPoint = Vector2.new(0,0.5);
end
W[96].TextColor3 = Color3.fromRGB(237,240,247);
W[97].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[97];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-68,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[97].TextColor3 = Color3.fromRGB(237,240,247);
W[98].CornerRadius = UDim.new(0,6);
do local o = W[99];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 1;
end
W[100].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[100];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[100].TextColor3 = Color3.fromRGB(237,240,247);
W[101].CornerRadius = UDim.new(0,6);
do local o = W[102];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 1;
end
W[103].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[103];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[103].TextColor3 = Color3.fromRGB(237,240,247);
W[104].CornerRadius = UDim.new(0,6);
do local o = W[105];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 1;
end
W[106].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[106].BackgroundTransparency = 0.04;
W[106].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[107].CornerRadius = UDim.new(0,6);
do local o = W[108];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.42;
end
do local o = W[109];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
do local o = W[110];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
do local o = W[111];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
G2L["workshop_34"] = Instance.new("TextLabel",W[92]);
G2L["workshop_34"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_34"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_34"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_34"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "server";
o.ZIndex = 2;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_34"]:SetAttribute("NAIcon","server");
G2L["workshop_35"] = Instance.new("UICorner",G2L["workshop_34"]);
do local o = G2L["workshop_35"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[112].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[112].BackgroundTransparency = 0;
W[113].CornerRadius = UDim.new(0,6);
W[114].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[115];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
do local o = W[116];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[117].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[117].BackgroundTransparency = 0.06;
W[118].CornerRadius = UDim.new(0,6);
do local o = W[119];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
W[120].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[120].BackgroundTransparency = 0.06;
W[121].CornerRadius = UDim.new(0,6);
do local o = W[122];
o.Color = Color3.fromRGB(100,111,131);
o.Thickness = 1;
o.Transparency = 0.75;
end
G2L["nachat"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_stroke"].Transparency = 0.24;
G2L["nachat_top"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["nachat_top_stroke"].Transparency = 0.92;
G2L["nachat_title"].TextColor3 = Color3.fromRGB(237,240,247);
do local o = G2L["nachat_title"];
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
end
G2L["nachat_lang"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_lang"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_lang_stroke"].Transparency = 0.42;
G2L["nachat_translate"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_translate_stroke"].Transparency = 0.75;
G2L["nachat_min"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["nachat_min"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["nachat_min_stroke"].Transparency = 1;
G2L["nachat_max"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["nachat_max"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["nachat_max_stroke"].Transparency = 1;
G2L["nachat_exit"].BackgroundColor3 = Color3.fromRGB(34,39,50);
G2L["nachat_exit"].TextColor3 = Color3.fromRGB(237,240,247);
G2L["nachat_exit_stroke"].Transparency = 1;
G2L["nachat_tabs"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_tabs"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_tabs_stroke"].Transparency = 0.82;
G2L["nachat_tab_chat_stroke"].Transparency = 0.72;
G2L["nachat_tab_users"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_tab_users_stroke"].Transparency = 0.75;
G2L["nachat_tab_admin"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_tab_admin_stroke"].Transparency = 0.75;
G2L["nachat_tab_settings"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_tab_settings_stroke"].Transparency = 0.75;
G2L["nachat_body"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_body_stroke"].Transparency = 0.8;
G2L["nachat_group"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_group_stroke"].Transparency = 0.75;
G2L["nachat_clear"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_clear_stroke"].Transparency = 0.75;
G2L["nachat_messages"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_search"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_search"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_search_stroke"].Transparency = 0.42;
G2L["nachat_users"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_msgbar"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_msgbar_stroke"].Transparency = 0.82;
G2L["nachat_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_input_stroke"].Transparency = 0.42;
G2L["nachat_send_stroke"].Transparency = 0.72;
G2L["nachat_settings"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_reconnect"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_reconnect_stroke"].Transparency = 0.75;
G2L["nachat_disconnect"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_disconnect_stroke"].Transparency = 0.75;
G2L["nachat_visibility"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_visibility_stroke"].Transparency = 0.75;
G2L["nachat_activity"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_activity_stroke"].Transparency = 0.75;
G2L["nachat_dmnotifs"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_dmnotifs_stroke"].Transparency = 0.75;
G2L["nachat_color"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_color"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_color_stroke"].Transparency = 0.42;
G2L["nachat_gradient"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_gradient"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_gradient_stroke"].Transparency = 0.42;
G2L["nachat_preview_stroke"].Transparency = 0.72;
G2L["nachat_reset"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_timestamps"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_compact"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_system"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_fontsize"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_admin"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_admin"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_admin_stroke"].Transparency = 0.82;
G2L["nachat_admin_user"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_admin_user"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_admin_user_stroke"].Transparency = 0.42;
G2L["nachat_admin_dur"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_admin_dur"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_admin_dur_stroke"].Transparency = 0.42;
G2L["nachat_admin_reason"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_admin_reason"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_admin_reason_stroke"].Transparency = 0.42;
G2L["nachat_admin_mute_stroke"].Transparency = 0.72;
G2L["nachat_admin_ban_stroke"].Transparency = 0.72;
G2L["nachat_admin_unmute_stroke"].Transparency = 0.72;
G2L["nachat_admin_unban_stroke"].Transparency = 0.72;
G2L["nachat_admin_hwban_stroke"].Transparency = 0.72;
G2L["nachat_admin_hwunban_stroke"].Transparency = 0.72;
G2L["nachat_admin_count"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_admin_count"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_admin_count_stroke"].Transparency = 0.42;
G2L["nachat_admin_purge_stroke"].Transparency = 0.72;
G2L["nachat_admin_tag_stroke"].Transparency = 0.72;
G2L["nachat_admin_rgb_stroke"].Transparency = 0.72;
G2L["nachat_group_page"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_group_page"].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_group_page_stroke"].Transparency = 0.82;
G2L["nachat_group_create_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_group_create_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_group_create_input_stroke"].Transparency = 0.42;
G2L["nachat_group_create_button"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_group_create_button_stroke"].Transparency = 0.75;
G2L["nachat_group_invite_input"].BackgroundColor3 = Color3.fromRGB(20,23,30);
G2L["nachat_group_invite_input"].PlaceholderColor3 = Color3.fromRGB(166,177,194);
G2L["nachat_group_invite_input_stroke"].Transparency = 0.42;
G2L["nachat_group_invite_button"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_group_invite_button_stroke"].Transparency = 0.75;
G2L["nachat_group_leave"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_group_leave_stroke"].Transparency = 0.75;
G2L["nachat_invite"].BackgroundColor3 = Color3.fromRGB(27,31,40);
G2L["nachat_invite_stroke"].Transparency = 0.82;
G2L["nachat_invite_accept_stroke"].Transparency = 0.72;
G2L["nachat_invite_decline"].BackgroundColor3 = Color3.fromRGB(43,49,61);
G2L["nachat_invite_decline_stroke"].Transparency = 0.75;
W[123].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[123].BackgroundTransparency = 0.02;
W[124].CornerRadius = UDim.new(0,6);
do local o = W[125];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[126].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
G2L["buy_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["buy_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[127].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[127].BackgroundTransparency = 0;
W[128].CornerRadius = UDim.new(0,0);
do local o = W[129];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
W[130].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[131].Visible = false;
W[132].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[132];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
do local o = W[133];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
o.AnchorPoint = Vector2.new(0,0.5);
end
W[133].TextColor3 = Color3.fromRGB(237,240,247);
W[134].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[134];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[134].TextColor3 = Color3.fromRGB(237,240,247);
W[135].CornerRadius = UDim.new(0,6);
do local o = W[136];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[137].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[137];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[137].TextColor3 = Color3.fromRGB(237,240,247);
W[138].CornerRadius = UDim.new(0,6);
do local o = W[139];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[140].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[140];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[140].TextColor3 = Color3.fromRGB(237,240,247);
W[141].CornerRadius = UDim.new(0,6);
do local o = W[142];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
G2L["workshop_36"] = Instance.new("TextLabel",W[127]);
G2L["workshop_36"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_36"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_36"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_36"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "shopping-cart";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_36"]:SetAttribute("NAIcon","shopping-cart");
G2L["workshop_37"] = Instance.new("UICorner",G2L["workshop_36"]);
do local o = G2L["workshop_37"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[143].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[143].BackgroundTransparency = 0;
W[144].CornerRadius = UDim.new(0,6);
W[145].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[146];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[147].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[147].BackgroundTransparency = 0.06;
W[148].CornerRadius = UDim.new(0,6);
do local o = W[149];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[150].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[151].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[151].BackgroundTransparency = 0.04;
W[151].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[152].CornerRadius = UDim.new(0,6);
do local o = W[153];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[154].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[154].BackgroundTransparency = 0.06;
W[155].CornerRadius = UDim.new(0,6);
do local o = W[156];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
do local o = W[157];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
do local o = W[158];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[159].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[159].BackgroundTransparency = 0.06;
W[160].CornerRadius = UDim.new(0,6);
do local o = W[161];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[162].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[162].BackgroundTransparency = 0.04;
W[162].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[163].CornerRadius = UDim.new(0,6);
do local o = W[164];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[165].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[165].BackgroundTransparency = 0.06;
W[166].CornerRadius = UDim.new(0,6);
do local o = W[167];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[168].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[168].BackgroundTransparency = 0.04;
W[168].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[169].CornerRadius = UDim.new(0,6);
do local o = W[170];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[171].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[172].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[173].CornerRadius = UDim.new(0,6);
do local o = W[174];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.82;
end
do local o = W[175];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[176].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[176].BackgroundTransparency = 0.06;
W[177].CornerRadius = UDim.new(0,6);
do local o = W[178];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[179].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[179].BackgroundTransparency = 0.06;
W[180].CornerRadius = UDim.new(0,6);
do local o = W[181];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[182].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[183].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[183].BackgroundTransparency = 0.04;
W[183].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[184].CornerRadius = UDim.new(0,6);
do local o = W[185];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[186].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[186].BackgroundTransparency = 0.06;
W[187].CornerRadius = UDim.new(0,6);
do local o = W[188];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
do local o = W[189];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
do local o = W[190];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[191].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[191].BackgroundTransparency = 0.06;
W[192].CornerRadius = UDim.new(0,6);
do local o = W[193];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[194].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[194].BackgroundTransparency = 0.04;
W[194].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[195].CornerRadius = UDim.new(0,6);
do local o = W[196];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[197].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[197].BackgroundTransparency = 0.06;
W[198].CornerRadius = UDim.new(0,6);
do local o = W[199];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[200].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[200].BackgroundTransparency = 0.04;
W[200].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[201].CornerRadius = UDim.new(0,6);
do local o = W[202];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[203].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[204].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[205].CornerRadius = UDim.new(0,6);
do local o = W[206];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.82;
end
do local o = W[207];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.72;
end
W[208].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[208].BackgroundTransparency = 0.06;
W[209].CornerRadius = UDim.new(0,6);
do local o = W[210];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[211].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[211].BackgroundTransparency = 0.06;
W[212].CornerRadius = UDim.new(0,6);
do local o = W[213];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[214].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[214].BackgroundTransparency = 0.02;
W[215].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[215].BackgroundTransparency = 0;
W[216].CornerRadius = UDim.new(0,6);
W[217].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[218].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[218].BackgroundTransparency = 0.04;
W[218].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[219].CornerRadius = UDim.new(0,6);
do local o = W[220];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[221];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[222].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[222].BackgroundTransparency = 0.06;
W[223].CornerRadius = UDim.new(0,6);
do local o = W[224];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[225].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[225].BackgroundTransparency = 0.06;
W[226].CornerRadius = UDim.new(0,6);
do local o = W[227];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[228].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[228].BackgroundTransparency = 0.06;
W[229].CornerRadius = UDim.new(0,6);
do local o = W[230];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[231].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[231].BackgroundTransparency = 0.06;
W[232].CornerRadius = UDim.new(0,6);
do local o = W[233];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[234].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[234].BackgroundTransparency = 0.06;
W[235].CornerRadius = UDim.new(0,6);
do local o = W[236];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[237].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[237].BackgroundTransparency = 0.04;
W[237].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[238].CornerRadius = UDim.new(0,6);
do local o = W[239];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[240];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[241].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[241].BackgroundTransparency = 0.06;
W[242].CornerRadius = UDim.new(0,6);
do local o = W[243];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[244].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[244].BackgroundTransparency = 0.06;
W[245].CornerRadius = UDim.new(0,6);
do local o = W[246];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[247].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[247].BackgroundTransparency = 0.06;
W[248].CornerRadius = UDim.new(0,6);
do local o = W[249];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[250].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[250].BackgroundTransparency = 0.06;
W[251].CornerRadius = UDim.new(0,6);
do local o = W[252];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[253].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[253].BackgroundTransparency = 0.06;
W[254].CornerRadius = UDim.new(0,6);
do local o = W[255];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[256].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[256].BackgroundTransparency = 0.06;
W[257].CornerRadius = UDim.new(0,6);
do local o = W[258];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[259].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[259].BackgroundTransparency = 0.06;
W[260].CornerRadius = UDim.new(0,6);
do local o = W[261];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[262].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[262].BackgroundTransparency = 0.06;
W[263].CornerRadius = UDim.new(0,6);
do local o = W[264];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[265].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[265].BackgroundTransparency = 0.04;
W[265].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[266].CornerRadius = UDim.new(0,6);
do local o = W[267];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[268];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[269].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[269].BackgroundTransparency = 0.04;
W[269].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[270].CornerRadius = UDim.new(0,6);
do local o = W[271];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[272];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[273].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[273].BackgroundTransparency = 0.06;
W[274].CornerRadius = UDim.new(0,6);
do local o = W[275];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[276].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[276].BackgroundTransparency = 0.06;
W[277].CornerRadius = UDim.new(0,6);
do local o = W[278];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[279].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[279].BackgroundTransparency = 0.06;
W[280].CornerRadius = UDim.new(0,6);
do local o = W[281];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[282].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[282].BackgroundTransparency = 0.06;
W[283].CornerRadius = UDim.new(0,6);
do local o = W[284];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[285].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[285].BackgroundTransparency = 0.04;
W[285].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[286].CornerRadius = UDim.new(0,6);
do local o = W[287];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[288].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[288].BackgroundTransparency = 0.04;
W[288].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[289].CornerRadius = UDim.new(0,6);
do local o = W[290];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[291];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[292].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[292].BackgroundTransparency = 0.04;
W[292].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[293].CornerRadius = UDim.new(0,6);
do local o = W[294];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[295];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[296].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[296].BackgroundTransparency = 0.06;
W[297].CornerRadius = UDim.new(0,6);
do local o = W[298];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[299].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[299].BackgroundTransparency = 0.06;
W[300].CornerRadius = UDim.new(0,6);
do local o = W[301];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[302].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[302].BackgroundTransparency = 0.06;
W[303].CornerRadius = UDim.new(0,6);
do local o = W[304];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[305].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[305].BackgroundTransparency = 0.06;
W[306].CornerRadius = UDim.new(0,6);
do local o = W[307];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[308].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[308].BackgroundTransparency = 0.06;
W[309].CornerRadius = UDim.new(0,6);
do local o = W[310];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[311].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[312].CornerRadius = UDim.new(0,6);
W[313].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[313].BackgroundTransparency = 0.04;
W[313].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[314].CornerRadius = UDim.new(0,6);
do local o = W[315];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[316].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[316].BackgroundTransparency = 0.06;
W[317].CornerRadius = UDim.new(0,6);
do local o = W[318];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[319].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[319].BackgroundTransparency = 0.06;
W[320].CornerRadius = UDim.new(0,6);
do local o = W[321];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[322].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[322].BackgroundTransparency = 0;
W[323].Visible = false;
W[324].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[324];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[325].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[326].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[326];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[326].TextColor3 = Color3.fromRGB(237,240,247);
W[327].CornerRadius = UDim.new(0,6);
do local o = W[328];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[329].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[329];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[329].TextColor3 = Color3.fromRGB(237,240,247);
W[330].CornerRadius = UDim.new(0,6);
do local o = W[331];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[332].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[332];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[332].TextColor3 = Color3.fromRGB(237,240,247);
W[333].CornerRadius = UDim.new(0,6);
do local o = W[334];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[335];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[335].TextColor3 = Color3.fromRGB(237,240,247);
W[336].CornerRadius = UDim.new(0,0);
do local o = W[337];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_38"] = Instance.new("TextLabel",W[322]);
G2L["workshop_38"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_38"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_38"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_38"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "frame-record";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_38"]:SetAttribute("NAIcon","scan-line");
G2L["workshop_39"] = Instance.new("UICorner",G2L["workshop_38"]);
do local o = G2L["workshop_39"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[338].CornerRadius = UDim.new(0,6);
W[339].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[340];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[341].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[341].BackgroundTransparency = 0.06;
W[342].CornerRadius = UDim.new(0,6);
do local o = W[343];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
G2L["rec_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["rec_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[344].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[344].BackgroundTransparency = 0.02;
W[345].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[345].BackgroundTransparency = 0;
W[346].CornerRadius = UDim.new(0,6);
W[347].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[348].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[348].BackgroundTransparency = 0.04;
W[348].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[349].CornerRadius = UDim.new(0,6);
do local o = W[350];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[351];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[352].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[352].BackgroundTransparency = 0.06;
W[353].CornerRadius = UDim.new(0,6);
do local o = W[354];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[355].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[355].BackgroundTransparency = 0.06;
W[356].CornerRadius = UDim.new(0,6);
do local o = W[357];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[358].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[358].BackgroundTransparency = 0.06;
W[359].CornerRadius = UDim.new(0,6);
do local o = W[360];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[361].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[361].BackgroundTransparency = 0.06;
W[362].CornerRadius = UDim.new(0,6);
do local o = W[363];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[364].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[364].BackgroundTransparency = 0.06;
W[365].CornerRadius = UDim.new(0,6);
do local o = W[366];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[367].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[367].BackgroundTransparency = 0.04;
W[367].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[368].CornerRadius = UDim.new(0,6);
do local o = W[369];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[370].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[370].BackgroundTransparency = 0.04;
W[370].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[371].CornerRadius = UDim.new(0,6);
do local o = W[372];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[373];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[374].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[374].BackgroundTransparency = 0.06;
W[375].CornerRadius = UDim.new(0,6);
do local o = W[376];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[377].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[377].BackgroundTransparency = 0.06;
W[378].CornerRadius = UDim.new(0,6);
do local o = W[379];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[380].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[380].BackgroundTransparency = 0.06;
W[381].CornerRadius = UDim.new(0,6);
do local o = W[382];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[383].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[383].BackgroundTransparency = 0.04;
W[383].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[384].CornerRadius = UDim.new(0,6);
do local o = W[385];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[386];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[387].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[387].BackgroundTransparency = 0.06;
W[388].CornerRadius = UDim.new(0,6);
do local o = W[389];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[390].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[390].BackgroundTransparency = 0.06;
W[391].CornerRadius = UDim.new(0,6);
do local o = W[392];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[393].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[393].BackgroundTransparency = 0.06;
W[394].CornerRadius = UDim.new(0,6);
do local o = W[395];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[396].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[396].BackgroundTransparency = 0.06;
W[397].CornerRadius = UDim.new(0,6);
do local o = W[398];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[399].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[400].CornerRadius = UDim.new(0,6);
W[401].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[401].BackgroundTransparency = 0.04;
W[401].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[402].CornerRadius = UDim.new(0,6);
do local o = W[403];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[404].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[404].BackgroundTransparency = 0.06;
W[405].CornerRadius = UDim.new(0,6);
do local o = W[406];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[407].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[407].BackgroundTransparency = 0.06;
W[408].CornerRadius = UDim.new(0,6);
do local o = W[409];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[410].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[410].BackgroundTransparency = 0;
W[411].Visible = false;
W[412].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[412];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[413].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[414].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[414];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[414].TextColor3 = Color3.fromRGB(237,240,247);
W[415].CornerRadius = UDim.new(0,6);
do local o = W[416];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[417].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[417];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[417].TextColor3 = Color3.fromRGB(237,240,247);
W[418].CornerRadius = UDim.new(0,6);
do local o = W[419];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[420].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[420];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[420].TextColor3 = Color3.fromRGB(237,240,247);
W[421].CornerRadius = UDim.new(0,6);
do local o = W[422];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[423];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[423].TextColor3 = Color3.fromRGB(237,240,247);
W[424].CornerRadius = UDim.new(0,0);
do local o = W[425];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_40"] = Instance.new("TextLabel",W[410]);
G2L["workshop_40"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_40"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_40"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_40"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "mouse-pointer-2";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_40"]:SetAttribute("NAIcon","mouse-pointer-2");
G2L["workshop_41"] = Instance.new("UICorner",G2L["workshop_40"]);
do local o = G2L["workshop_41"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[426].CornerRadius = UDim.new(0,6);
W[427].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[428];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[429].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[429].BackgroundTransparency = 0.06;
W[430].CornerRadius = UDim.new(0,6);
do local o = W[431];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
G2L["inter_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["inter_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[432].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[432].BackgroundTransparency = 0.02;
W[433].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[433].BackgroundTransparency = 0;
W[434].CornerRadius = UDim.new(0,6);
W[435].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[436].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[436].BackgroundTransparency = 0.04;
W[436].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[437].CornerRadius = UDim.new(0,6);
do local o = W[438];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[439];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[440].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[440].BackgroundTransparency = 0.06;
W[441].CornerRadius = UDim.new(0,6);
do local o = W[442];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[443].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[443].BackgroundTransparency = 0.06;
W[444].CornerRadius = UDim.new(0,6);
do local o = W[445];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[446].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[446].BackgroundTransparency = 0.06;
W[447].CornerRadius = UDim.new(0,6);
do local o = W[448];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[449].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[449].BackgroundTransparency = 0.06;
W[450].CornerRadius = UDim.new(0,6);
do local o = W[451];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[452].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[452].BackgroundTransparency = 0.06;
W[453].CornerRadius = UDim.new(0,6);
do local o = W[454];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[455].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[455].BackgroundTransparency = 0.04;
W[455].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[456].CornerRadius = UDim.new(0,6);
do local o = W[457];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[458];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[459].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[459].BackgroundTransparency = 0.06;
W[460].CornerRadius = UDim.new(0,6);
do local o = W[461];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[462].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[462].BackgroundTransparency = 0.06;
W[463].CornerRadius = UDim.new(0,6);
do local o = W[464];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[465].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[465].BackgroundTransparency = 0.06;
W[466].CornerRadius = UDim.new(0,6);
do local o = W[467];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[468].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[468].BackgroundTransparency = 0.06;
W[469].CornerRadius = UDim.new(0,6);
do local o = W[470];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[471].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[471].BackgroundTransparency = 0.06;
W[472].CornerRadius = UDim.new(0,6);
do local o = W[473];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[474].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[474].BackgroundTransparency = 0.06;
W[475].CornerRadius = UDim.new(0,6);
do local o = W[476];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[477].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[477].BackgroundTransparency = 0.04;
W[477].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[478].CornerRadius = UDim.new(0,6);
do local o = W[479];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[480].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[480].BackgroundTransparency = 0.06;
W[481].CornerRadius = UDim.new(0,6);
do local o = W[482];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[483].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[483].BackgroundTransparency = 0.06;
W[484].CornerRadius = UDim.new(0,6);
do local o = W[485];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[486].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[486].BackgroundTransparency = 0.06;
W[487].CornerRadius = UDim.new(0,6);
do local o = W[488];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[489].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[489].BackgroundTransparency = 0.06;
W[490].CornerRadius = UDim.new(0,6);
do local o = W[491];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[492].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[492].BackgroundTransparency = 0.06;
W[493].CornerRadius = UDim.new(0,6);
do local o = W[494];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[495].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[495].BackgroundTransparency = 0.06;
W[496].CornerRadius = UDim.new(0,6);
do local o = W[497];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[498].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[498].BackgroundTransparency = 0.06;
W[499].CornerRadius = UDim.new(0,6);
do local o = W[500];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[501].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[501].BackgroundTransparency = 0.06;
W[502].CornerRadius = UDim.new(0,6);
do local o = W[503];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[504].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[504].BackgroundTransparency = 0.06;
W[505].CornerRadius = UDim.new(0,6);
do local o = W[506];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[507].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[508].CornerRadius = UDim.new(0,6);
W[509].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[509].BackgroundTransparency = 0.04;
W[509].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[510].CornerRadius = UDim.new(0,6);
do local o = W[511];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[512].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[512].BackgroundTransparency = 0.06;
W[513].CornerRadius = UDim.new(0,6);
do local o = W[514];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[515].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[515].BackgroundTransparency = 0.06;
W[516].CornerRadius = UDim.new(0,6);
do local o = W[517];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[518].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[518].BackgroundTransparency = 0;
W[519].Visible = false;
W[520].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[520];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[521].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[522].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[522];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[522].TextColor3 = Color3.fromRGB(237,240,247);
W[523].CornerRadius = UDim.new(0,6);
do local o = W[524];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[525].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[525];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[525].TextColor3 = Color3.fromRGB(237,240,247);
W[526].CornerRadius = UDim.new(0,6);
do local o = W[527];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[528].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[528];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[528].TextColor3 = Color3.fromRGB(237,240,247);
W[529].CornerRadius = UDim.new(0,6);
do local o = W[530];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[531];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[531].TextColor3 = Color3.fromRGB(237,240,247);
W[532].CornerRadius = UDim.new(0,0);
do local o = W[533];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_42"] = Instance.new("TextLabel",W[518]);
G2L["workshop_42"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_42"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_42"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_42"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "gamepad-2";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_42"]:SetAttribute("NAIcon","gamepad-2");
G2L["workshop_43"] = Instance.new("UICorner",G2L["workshop_42"]);
do local o = G2L["workshop_43"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[534].CornerRadius = UDim.new(0,6);
W[535].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[536];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[537].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[537].BackgroundTransparency = 0.06;
W[538].CornerRadius = UDim.new(0,6);
do local o = W[539];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
G2L["prof_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["prof_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[540].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[540].BackgroundTransparency = 0.02;
W[541].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[541].BackgroundTransparency = 0;
W[542].CornerRadius = UDim.new(0,6);
W[543].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[544].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[544].BackgroundTransparency = 0.04;
W[544].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[545].CornerRadius = UDim.new(0,6);
do local o = W[546];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
do local o = W[547];
o.PaddingLeft = UDim.new(0,10);
o.PaddingRight = UDim.new(0,10);
end
W[548].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[548].BackgroundTransparency = 0.06;
W[549].CornerRadius = UDim.new(0,6);
do local o = W[550];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[551].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[551].BackgroundTransparency = 0.06;
W[552].CornerRadius = UDim.new(0,6);
do local o = W[553];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[554].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[554].BackgroundTransparency = 0.06;
W[555].CornerRadius = UDim.new(0,6);
do local o = W[556];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[557].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[557].BackgroundTransparency = 0.06;
W[558].CornerRadius = UDim.new(0,6);
do local o = W[559];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[560].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[560].BackgroundTransparency = 0.06;
W[561].CornerRadius = UDim.new(0,6);
do local o = W[562];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[563].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[563].BackgroundTransparency = 0.04;
W[563].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[564].CornerRadius = UDim.new(0,6);
do local o = W[565];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[566].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[566].BackgroundTransparency = 0.04;
W[566].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[567].CornerRadius = UDim.new(0,6);
do local o = W[568];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[569].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[569].BackgroundTransparency = 0.06;
W[570].CornerRadius = UDim.new(0,6);
do local o = W[571];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[572].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[572].BackgroundTransparency = 0.06;
W[573].CornerRadius = UDim.new(0,6);
do local o = W[574];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[575].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[575].BackgroundTransparency = 0.06;
W[576].CornerRadius = UDim.new(0,6);
do local o = W[577];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[578].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[578].BackgroundTransparency = 0.06;
W[579].CornerRadius = UDim.new(0,6);
do local o = W[580];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[581].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[581].BackgroundTransparency = 0.06;
W[582].CornerRadius = UDim.new(0,6);
do local o = W[583];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[584].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[584].BackgroundTransparency = 0.06;
W[585].CornerRadius = UDim.new(0,6);
do local o = W[586];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[587].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[587].BackgroundTransparency = 0.06;
W[588].CornerRadius = UDim.new(0,6);
do local o = W[589];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[590].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[591].CornerRadius = UDim.new(0,6);
W[592].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[592].BackgroundTransparency = 0.04;
W[592].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[593].CornerRadius = UDim.new(0,6);
do local o = W[594];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.42;
end
W[595].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[595].BackgroundTransparency = 0.06;
W[596].CornerRadius = UDim.new(0,6);
do local o = W[597];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[598].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[598].BackgroundTransparency = 0.06;
W[599].CornerRadius = UDim.new(0,6);
do local o = W[600];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
W[601].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[601].BackgroundTransparency = 0;
W[602].Visible = false;
W[603].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[603];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[604].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[605].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[605];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[605].TextColor3 = Color3.fromRGB(237,240,247);
W[606].CornerRadius = UDim.new(0,6);
do local o = W[607];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[608].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[608];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[608].TextColor3 = Color3.fromRGB(237,240,247);
W[609].CornerRadius = UDim.new(0,6);
do local o = W[610];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[611].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[611];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[611].TextColor3 = Color3.fromRGB(237,240,247);
W[612].CornerRadius = UDim.new(0,6);
do local o = W[613];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[614];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[614].TextColor3 = Color3.fromRGB(237,240,247);
W[615].CornerRadius = UDim.new(0,0);
do local o = W[616];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_44"] = Instance.new("TextLabel",W[601]);
G2L["workshop_44"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_44"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_44"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_44"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "image-stacked";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_44"]:SetAttribute("NAIcon","images");
G2L["workshop_45"] = Instance.new("UICorner",G2L["workshop_44"]);
do local o = G2L["workshop_45"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[617].CornerRadius = UDim.new(0,6);
W[618].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[619];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[620].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[620].BackgroundTransparency = 0.06;
W[621].CornerRadius = UDim.new(0,6);
do local o = W[622];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.75;
end
G2L["asset_bg_edge"].CornerRadius = UDim.new(0,6);
G2L["asset_bg_dim_edge"].CornerRadius = UDim.new(0,6);
W[623].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[623].BackgroundTransparency = 0.02;
W[624].CornerRadius = UDim.new(0,6);
W[625].CornerRadius = UDim.new(0,6);
W[626].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[626].BackgroundTransparency = 0.04;
W[626].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[627].CornerRadius = UDim.new(0,6);
W[628].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[628].BackgroundTransparency = 0.06;
W[629].CornerRadius = UDim.new(0,6);
W[630].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[630].BackgroundTransparency = 0.06;
W[631].CornerRadius = UDim.new(0,6);
W[632].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[632].BackgroundTransparency = 0.06;
W[633].CornerRadius = UDim.new(0,6);
W[634].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[634].BackgroundTransparency = 0.06;
W[635].CornerRadius = UDim.new(0,6);
W[636].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[636].BackgroundTransparency = 0.06;
W[637].CornerRadius = UDim.new(0,6);
W[638].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[638].BackgroundTransparency = 0.06;
W[639].CornerRadius = UDim.new(0,6);
W[640].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[640].BackgroundTransparency = 0.06;
W[641].CornerRadius = UDim.new(0,6);
W[642].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[643].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[644].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[644].BackgroundTransparency = 0.06;
W[645].CornerRadius = UDim.new(0,6);
W[646].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[646].BackgroundTransparency = 0.06;
W[647].CornerRadius = UDim.new(0,6);
W[648].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[648].BackgroundTransparency = 0.06;
W[649].CornerRadius = UDim.new(0,6);
W[650].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[650].BackgroundTransparency = 0.06;
W[651].CornerRadius = UDim.new(0,6);
W[652].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[652].BackgroundTransparency = 0.06;
W[653].CornerRadius = UDim.new(0,6);
W[654].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[654].BackgroundTransparency = 0.06;
W[655].CornerRadius = UDim.new(0,6);
W[656].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[656].BackgroundTransparency = 0.06;
W[657].CornerRadius = UDim.new(0,6);
W[658].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[658].BackgroundTransparency = 0.06;
W[659].CornerRadius = UDim.new(0,6);
W[660].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[660].BackgroundTransparency = 0.06;
W[661].CornerRadius = UDim.new(0,6);
W[662].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[662].BackgroundTransparency = 0.06;
W[663].CornerRadius = UDim.new(0,6);
W[664].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[664].BackgroundTransparency = 0.06;
W[665].CornerRadius = UDim.new(0,6);
W[666].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[666].BackgroundTransparency = 0.06;
W[667].CornerRadius = UDim.new(0,6);
W[668].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[668].BackgroundTransparency = 0.06;
W[669].CornerRadius = UDim.new(0,6);
W[670].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[670].BackgroundTransparency = 0.06;
W[671].CornerRadius = UDim.new(0,6);
W[672].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[672].BackgroundTransparency = 0.06;
W[673].CornerRadius = UDim.new(0,6);
W[674].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[674].BackgroundTransparency = 0.06;
W[675].CornerRadius = UDim.new(0,6);
W[676].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[676].BackgroundTransparency = 0.06;
W[677].CornerRadius = UDim.new(0,6);
W[678].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[678].BackgroundTransparency = 0.06;
W[679].CornerRadius = UDim.new(0,6);
W[680].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[680].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[681].CornerRadius = UDim.new(0,6);
W[682].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[682].BackgroundTransparency = 0.06;
W[683].CornerRadius = UDim.new(0,6);
W[684].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[684].BackgroundTransparency = 0.04;
W[684].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[685].CornerRadius = UDim.new(0,6);
W[686].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[687].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[687].BackgroundTransparency = 0.06;
W[688].CornerRadius = UDim.new(0,6);
W[689].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[689].BackgroundTransparency = 0.06;
W[690].CornerRadius = UDim.new(0,6);
W[691].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[691].BackgroundTransparency = 0.06;
W[692].CornerRadius = UDim.new(0,6);
W[693].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[693].BackgroundTransparency = 0.06;
W[694].CornerRadius = UDim.new(0,6);
W[695].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[695].BackgroundTransparency = 0.06;
W[696].CornerRadius = UDim.new(0,6);
W[697].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[697].BackgroundTransparency = 0.06;
W[698].CornerRadius = UDim.new(0,6);
W[699].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[699].BackgroundTransparency = 0.06;
W[700].CornerRadius = UDim.new(0,6);
W[701].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[701].BackgroundTransparency = 0.06;
W[702].CornerRadius = UDim.new(0,6);
W[703].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[703].BackgroundTransparency = 0.06;
W[704].CornerRadius = UDim.new(0,6);
W[705].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[705].BackgroundTransparency = 0;
W[706].Visible = false;
W[707].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[707];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[708].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[709].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[709];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[709].TextColor3 = Color3.fromRGB(237,240,247);
W[710].CornerRadius = UDim.new(0,6);
do local o = W[711];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[712].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[712];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[712].TextColor3 = Color3.fromRGB(237,240,247);
W[713].CornerRadius = UDim.new(0,6);
do local o = W[714];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[715].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[715];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[715].TextColor3 = Color3.fromRGB(237,240,247);
W[716].CornerRadius = UDim.new(0,6);
do local o = W[717];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[718];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[718].TextColor3 = Color3.fromRGB(237,240,247);
W[719].CornerRadius = UDim.new(0,0);
do local o = W[720];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_46"] = Instance.new("TextLabel",W[705]);
G2L["workshop_46"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_46"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_46"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_46"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "square-face-waving-hand";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_46"]:SetAttribute("NAIcon","hand");
G2L["workshop_47"] = Instance.new("UICorner",G2L["workshop_46"]);
do local o = G2L["workshop_47"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[721].CornerRadius = UDim.new(0,6);
W[722].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[723];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[724].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[724].BackgroundTransparency = 0.06;
W[725].CornerRadius = UDim.new(0,6);
W[726].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[726].BackgroundTransparency = 0.06;
W[727].CornerRadius = UDim.new(0,6);
W[728].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[728].BackgroundTransparency = 0.02;
W[729].CornerRadius = UDim.new(0,6);
W[730].CornerRadius = UDim.new(0,6);
W[731].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[731].BackgroundTransparency = 0.06;
W[732].CornerRadius = UDim.new(0,6);
W[733].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[733].BackgroundTransparency = 0.06;
W[734].CornerRadius = UDim.new(0,6);
W[735].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[735].BackgroundTransparency = 0.06;
W[736].CornerRadius = UDim.new(0,6);
W[737].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[737].BackgroundTransparency = 0.06;
W[738].CornerRadius = UDim.new(0,6);
W[739].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[739].BackgroundTransparency = 0.06;
W[740].CornerRadius = UDim.new(0,6);
W[741].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[741].BackgroundTransparency = 0.06;
W[742].CornerRadius = UDim.new(0,6);
W[743].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[743].BackgroundTransparency = 0.06;
W[744].CornerRadius = UDim.new(0,6);
W[745].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[745].BackgroundTransparency = 0;
W[746].Visible = false;
W[747].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[747];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[748].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[749].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[749];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[749].TextColor3 = Color3.fromRGB(237,240,247);
W[750].CornerRadius = UDim.new(0,6);
do local o = W[751];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[752];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-86,1,0);
end
W[752].TextColor3 = Color3.fromRGB(237,240,247);
W[753].CornerRadius = UDim.new(0,0);
do local o = W[754];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_48"] = Instance.new("TextLabel",W[745]);
G2L["workshop_48"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_48"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_48"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_48"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "square-face-waving-hand";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_48"]:SetAttribute("NAIcon","hand");
G2L["workshop_49"] = Instance.new("UICorner",G2L["workshop_48"]);
do local o = G2L["workshop_49"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[755].CornerRadius = UDim.new(0,6);
W[756].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[757];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[758].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[758].BackgroundTransparency = 0.02;
W[759].CornerRadius = UDim.new(0,6);
W[760].CornerRadius = UDim.new(0,6);
W[761].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[761].BackgroundTransparency = 0.04;
W[761].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[762].CornerRadius = UDim.new(0,6);
W[763].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[763].BackgroundTransparency = 0.06;
W[764].CornerRadius = UDim.new(0,6);
W[765].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[765].BackgroundTransparency = 0.06;
W[766].CornerRadius = UDim.new(0,6);
W[767].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[767].BackgroundTransparency = 0.06;
W[768].CornerRadius = UDim.new(0,6);
W[769].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[769].BackgroundTransparency = 0.06;
W[770].CornerRadius = UDim.new(0,6);
W[771].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[771].BackgroundTransparency = 0.06;
W[772].CornerRadius = UDim.new(0,6);
W[773].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[773].BackgroundTransparency = 0.06;
W[774].CornerRadius = UDim.new(0,6);
W[775].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[775].BackgroundTransparency = 0.06;
W[776].CornerRadius = UDim.new(0,6);
W[777].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[777].BackgroundTransparency = 0.06;
W[778].CornerRadius = UDim.new(0,6);
W[779].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[780].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[781].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[781].BackgroundTransparency = 0.06;
W[782].CornerRadius = UDim.new(0,6);
W[783].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[783].BackgroundTransparency = 0.06;
W[784].CornerRadius = UDim.new(0,6);
W[785].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[785].BackgroundTransparency = 0.06;
W[786].CornerRadius = UDim.new(0,6);
W[787].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[787].BackgroundTransparency = 0.06;
W[788].CornerRadius = UDim.new(0,6);
W[789].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[789].BackgroundTransparency = 0.06;
W[790].CornerRadius = UDim.new(0,6);
W[791].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[791].BackgroundTransparency = 0.06;
W[792].CornerRadius = UDim.new(0,6);
W[793].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[793].BackgroundTransparency = 0.06;
W[794].CornerRadius = UDim.new(0,6);
W[795].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[795].BackgroundTransparency = 0.06;
W[796].CornerRadius = UDim.new(0,6);
W[797].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[797].BackgroundTransparency = 0.06;
W[798].CornerRadius = UDim.new(0,6);
W[799].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[799].BackgroundTransparency = 0.06;
W[800].CornerRadius = UDim.new(0,6);
W[801].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[801].BackgroundTransparency = 0.06;
W[802].CornerRadius = UDim.new(0,6);
W[803].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[803].BackgroundTransparency = 0.06;
W[804].CornerRadius = UDim.new(0,6);
W[805].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[805].BackgroundTransparency = 0.06;
W[806].CornerRadius = UDim.new(0,6);
W[807].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[807].BackgroundTransparency = 0.06;
W[808].CornerRadius = UDim.new(0,6);
W[809].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[809].BackgroundTransparency = 0.06;
W[810].CornerRadius = UDim.new(0,6);
W[811].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[811].BackgroundTransparency = 0.06;
W[812].CornerRadius = UDim.new(0,6);
W[813].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[813].BackgroundTransparency = 0.06;
W[814].CornerRadius = UDim.new(0,6);
W[815].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[815].BackgroundTransparency = 0.06;
W[816].CornerRadius = UDim.new(0,6);
W[817].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[817].BackgroundTransparency = 0.06;
W[818].CornerRadius = UDim.new(0,6);
W[819].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[819].BackgroundTransparency = 0.06;
W[820].CornerRadius = UDim.new(0,6);
W[821].BackgroundColor3 = Color3.fromRGB(27,31,40);
W[821].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[822].CornerRadius = UDim.new(0,6);
W[823].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[823].BackgroundTransparency = 0.06;
W[824].CornerRadius = UDim.new(0,6);
W[825].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[825].BackgroundTransparency = 0.04;
W[825].PlaceholderColor3 = Color3.fromRGB(166,177,194);
W[826].CornerRadius = UDim.new(0,6);
W[827].ScrollBarImageColor3 = Color3.fromRGB(166,177,194);
W[828].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[828].BackgroundTransparency = 0.06;
W[829].CornerRadius = UDim.new(0,6);
W[830].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[830].BackgroundTransparency = 0.06;
W[831].CornerRadius = UDim.new(0,6);
W[832].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[832].BackgroundTransparency = 0.06;
W[833].CornerRadius = UDim.new(0,6);
W[834].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[834].BackgroundTransparency = 0.06;
W[835].CornerRadius = UDim.new(0,6);
W[836].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[836].BackgroundTransparency = 0.06;
W[837].CornerRadius = UDim.new(0,6);
W[838].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[838].BackgroundTransparency = 0.06;
W[839].CornerRadius = UDim.new(0,6);
W[840].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[840].BackgroundTransparency = 0.06;
W[841].CornerRadius = UDim.new(0,6);
W[842].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[842].BackgroundTransparency = 0.06;
W[843].CornerRadius = UDim.new(0,6);
W[844].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[844].BackgroundTransparency = 0.06;
W[845].CornerRadius = UDim.new(0,6);
W[846].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[846].BackgroundTransparency = 0;
W[847].Visible = false;
W[848].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[848];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[849].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[850].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[850];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[850].TextColor3 = Color3.fromRGB(237,240,247);
W[851].CornerRadius = UDim.new(0,6);
do local o = W[852];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[853].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[853];
o.BackgroundTransparency = 1;
o.Size = UDim2.new(0,29,0,29);
end
W[853].TextColor3 = Color3.fromRGB(237,240,247);
W[854].CornerRadius = UDim.new(0,6);
do local o = W[855];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
W[856].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[856];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-36,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[856].TextColor3 = Color3.fromRGB(237,240,247);
W[857].CornerRadius = UDim.new(0,6);
do local o = W[858];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[859];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-150,1,0);
end
W[859].TextColor3 = Color3.fromRGB(237,240,247);
W[860].CornerRadius = UDim.new(0,0);
do local o = W[861];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_50"] = Instance.new("TextLabel",W[846]);
G2L["workshop_50"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_50"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_50"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_50"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "person-walking";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_50"]:SetAttribute("NAIcon","footprints");
G2L["workshop_51"] = Instance.new("UICorner",G2L["workshop_50"]);
do local o = G2L["workshop_51"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[862].CornerRadius = UDim.new(0,6);
W[863].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[864];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end
W[865].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[865].BackgroundTransparency = 0.06;
W[866].CornerRadius = UDim.new(0,6);
W[867].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[867].BackgroundTransparency = 0.06;
W[868].CornerRadius = UDim.new(0,6);
W[869].BackgroundColor3 = Color3.fromRGB(20,23,30);
W[869].BackgroundTransparency = 0.02;
W[870].CornerRadius = UDim.new(0,6);
W[871].CornerRadius = UDim.new(0,6);
W[872].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[872].BackgroundTransparency = 0.06;
W[873].CornerRadius = UDim.new(0,6);
W[874].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[874].BackgroundTransparency = 0.06;
W[875].CornerRadius = UDim.new(0,6);
W[876].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[876].BackgroundTransparency = 0.06;
W[877].CornerRadius = UDim.new(0,6);
W[878].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[878].BackgroundTransparency = 0.06;
W[879].CornerRadius = UDim.new(0,6);
W[880].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[880].BackgroundTransparency = 0.06;
W[881].CornerRadius = UDim.new(0,6);
W[882].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[882].BackgroundTransparency = 0.06;
W[883].CornerRadius = UDim.new(0,6);
W[884].BackgroundColor3 = Color3.fromRGB(43,49,61);
W[884].BackgroundTransparency = 0.06;
W[885].CornerRadius = UDim.new(0,6);
W[886].BackgroundColor3 = Color3.fromRGB(34,39,50);
W[886].BackgroundTransparency = 0;
W[887].Visible = false;
W[888].BackgroundColor3 = Color3.fromRGB(100,111,131);
do local o = W[888];
o.BackgroundTransparency = 0.4;
o.Position = UDim2.new(0,0,1,-1);
o.Size = UDim2.new(1,0,0,1);
end
W[889].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
W[890].BackgroundColor3 = Color3.fromRGB(34,39,50);
do local o = W[890];
o.BackgroundTransparency = 1;
o.Position = UDim2.new(1,-4,0.5,0);
o.Size = UDim2.new(0,29,0,29);
end
W[890].TextColor3 = Color3.fromRGB(237,240,247);
W[891].CornerRadius = UDim.new(0,6);
do local o = W[892];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 1;
end
do local o = W[893];
o.Position = UDim2.new(0,43,0.5,0);
o.Size = UDim2.new(1,-86,1,0);
end
W[893].TextColor3 = Color3.fromRGB(237,240,247);
W[894].CornerRadius = UDim.new(0,0);
do local o = W[895];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.92;
end
G2L["workshop_52"] = Instance.new("TextLabel",W[886]);
G2L["workshop_52"].BackgroundColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_52"];
o.BackgroundTransparency = 0.84;
o.Position = UDim2.new(0,11,0.5,-12);
o.Size = UDim2.new(0,24,0,24);
o.AnchorPoint = Vector2.new(0,0);
end
G2L["workshop_52"].TextColor3 = Color3.fromRGB(183,172,255);
do local o = G2L["workshop_52"];
o.TextSize = 15;
o.TextXAlignment = Enum.TextXAlignment.Center;
o.TextWrapped = false;
o.TextTruncate = Enum.TextTruncate.AtEnd;
o.Visible = true;
o.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal);
o.Text = "person-walking";
o.ZIndex = 5;
o.BorderSizePixel = 0;
o.Active = false;
o.Selectable = false;
o.Name = "NAWindowMark";
end
G2L["workshop_52"]:SetAttribute("NAIcon","footprints");
G2L["workshop_53"] = Instance.new("UICorner",G2L["workshop_52"]);
do local o = G2L["workshop_53"];
o.CornerRadius = UDim.new(0,6);
o.Name = "UICorner";
end
W[896].CornerRadius = UDim.new(0,6);
W[897].Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))});
do local o = W[898];
o.Color = Color3.fromRGB(100,111,131);
o.Transparency = 0.24;
end

do local window = G2L["1"]:FindFirstChild("ChatLogs");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "speech-bubble-align-center"; mark:SetAttribute("NAIcon","message-square-text"); mark:SetAttribute("NAIconFallback","speech-bubble-align-center");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("Commands");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "list-bulleted"; mark:SetAttribute("NAIcon","list-bulleted"); mark:SetAttribute("NAIconFallback","list-bulleted");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
window.Size = UDim2.fromOffset(610,435); body:SetAttribute("NAWorkshopCommands",true); body.CategoryMenu.BackgroundTransparency = .2; body.List.BackgroundTransparency = .12; body.Filter.Size = UDim2.new(1,-176,0,34); body.Filter.Position = UDim2.fromOffset(171,2); body.CategoryFilter.Text = "Categories"; body.CategoryFilter.Size = UDim2.fromOffset(160,34); body.CategoryFilter.Position = UDim2.fromOffset(2,2); body.CategoryMenu.Position = UDim2.fromOffset(2,42); body.CategoryMenu.Size = UDim2.new(0,160,1,-44); body.List.Position = UDim2.fromOffset(171,42); body.List.Size = UDim2.new(1,-173,1,-44); body.NoCommands.Position = body.List.Position; body.NoCommands.Size = body.List.Size;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("soRealConsole");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-218,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark = Instance.new("TextLabel",bar); mark.Name = "NAWindowMark"; mark.BorderSizePixel = 0; mark.Active = false; mark.Selectable = false; mark.ZIndex = bar.ZIndex+1;
local markCorner = Instance.new("UICorner",mark); markCorner.CornerRadius = UDim.new(0,6);
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "pencil-square"; mark:SetAttribute("NAIcon","terminal"); mark:SetAttribute("NAIconFallback","pencil-square");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.Clear.AnchorPoint = Vector2.new(1,.5); bar.Clear.Position = UDim2.new(1,-108,0,23); bar.Clear.Size = UDim2.fromOffset(62,28); body.Filter.AnchorPoint = Vector2.zero; body.Filter.Position = UDim2.fromOffset(2,2); body.Filter.Size = UDim2.new(1,-4,0,32); body.Logs.AnchorPoint = Vector2.zero; body.Logs.Position = UDim2.fromOffset(2,42); body.Logs.Size = UDim2.new(1,-4,1,-42);
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("setsettings");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-288,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "gear"; mark:SetAttribute("NAIcon","gear"); mark:SetAttribute("NAIconFallback","gear");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.TranslateInput.Position = UDim2.new(1,-184,0,23); bar.Translate.Position = UDim2.new(1,-106,0,23); local tab = body.TabContainer; tab.SidebarSurface.BackgroundTransparency = .2; tab.Pages.BackgroundTransparency = .35;
local tabTemplate = tab.TabList.TabButton;
tabTemplate.BackgroundTransparency = 1;
tabTemplate.BackgroundColor3 = Color3.fromRGB(66,72,91);
tabTemplate:SetAttribute("NAInactiveAlpha",1);
tabTemplate:SetAttribute("NAActiveAlpha",.28);
local tabEdge = tabTemplate:FindFirstChildOfClass("UICorner"); if tabEdge then tabEdge.CornerRadius = UDim.new(0,5) end;
local tabStroke = tabTemplate:FindFirstChildOfClass("UIStroke"); if tabStroke then tabStroke.Transparency = 1 end;

local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("SuchWaypoint");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "location-pin"; mark:SetAttribute("NAIcon","location-pin"); mark:SetAttribute("NAIconFallback","location-pin");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("binders");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "hammer-code"; mark:SetAttribute("NAIcon","link-2"); mark:SetAttribute("NAIconFallback","hammer-code");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("Executor");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-190,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "hammer-code"; mark:SetAttribute("NAIcon","code"); mark:SetAttribute("NAIconFallback","hammer-code");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.Settings.AnchorPoint = Vector2.new(1,.5); bar.Settings.Position = UDim2.new(1,-109,0,23); bar.Settings.Size = UDim2.fromOffset(30,30);
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("CommandKeybinds");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "xbox-a"; mark:SetAttribute("NAIcon","xbox-a"); mark:SetAttribute("NAIconFallback","xbox-a");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("Notepad");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "three-ring-note"; mark:SetAttribute("NAIcon","three-ring-note"); mark:SetAttribute("NAIconFallback","three-ring-note");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("Plugins");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "nebula"; mark:SetAttribute("NAIcon","nebula"); mark:SetAttribute("NAIconFallback","nebula");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("MusicPlayer");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "music-note"; mark:SetAttribute("NAIcon","music-note"); mark:SetAttribute("NAIconFallback","music-note");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
window.Size = UDim2.fromOffset(860,550); local libraryTitle = Instance.new("TextLabel",body); libraryTitle.Name = "LibraryTitle"; libraryTitle.BackgroundTransparency = 1; libraryTitle.Text = "Local library"; libraryTitle.TextColor3 = Color3.fromRGB(237,240,247); libraryTitle.TextSize = 15; libraryTitle.FontFace = fontBold; libraryTitle.TextXAlignment = Enum.TextXAlignment.Left; libraryTitle.Size = UDim2.fromOffset(100,24); libraryTitle.Position = UDim2.new(.54,12,0,2); libraryTitle.Visible = false; local divider = Instance.new("Frame",body); divider.Name = "LibraryDivider"; divider.BackgroundColor3 = Color3.fromRGB(100,111,131); divider.BackgroundTransparency = .7; divider.BorderSizePixel = 0; divider.Size = UDim2.new(0,1,1,-8); divider.Position = UDim2.new(.54,0,0,4); divider.Visible = false;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("ScriptHub");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,88);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "cloud"; mark:SetAttribute("NAIcon","folder-code"); mark:SetAttribute("NAIconFallback","cloud");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-108);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.PublicTab.Position = UDim2.new(0,8,0,66); bar.PublicTab.Size = UDim2.new(.21,-6,0,30); bar.SupportedTab.Position = UDim2.new(.21,6,0,66); bar.SupportedTab.Size = UDim2.new(.22,-6,0,30); bar.SavedTab.Position = UDim2.new(.43,6,0,66); bar.SavedTab.Size = UDim2.new(.24,-6,0,30); bar.Engine.Position = UDim2.new(.67,6,0,66); bar.Engine.Size = UDim2.new(.33,-14,0,30); body.SearchRow.Position = UDim2.fromOffset(2,0); body.SearchRow.Size = UDim2.new(1,-4,0,38); body.Controls.AnchorPoint = Vector2.new(0,1); body.Controls.Position = UDim2.new(0,2,1,-2); body.Controls.Size = UDim2.new(1,-4,0,32); body.Results.Position = UDim2.fromOffset(2,46); body.Results.Size = UDim2.new(1,-6,1,-84); local message = Instance.new("TextLabel",body); message.Name = "StatusTemplate"; message.Visible = false; message.BackgroundTransparency = 1; message.BorderSizePixel = 0; message.Size = UDim2.new(1,-4,0,48); message.Text = ""; message.TextWrapped = true; message.TextColor3 = Color3.fromRGB(223,230,242); message.TextSize = 14; message.FontFace = fontMed;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("SubplaceViewer");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,88);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "globe-detailed"; mark:SetAttribute("NAIcon","globe-detailed"); mark:SetAttribute("NAIconFallback","globe-detailed");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-108);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.Refresh.AnchorPoint = Vector2.new(0,.5); bar.Refresh.Position = UDim2.fromOffset(8,66); bar.Refresh.Size = UDim2.new(1,-16,0,30);
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("ServerList");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,88);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "grid"; mark:SetAttribute("NAIcon","server"); mark:SetAttribute("NAIconFallback","grid");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-108);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
bar.PlaceId.Position = UDim2.fromOffset(8,52); bar.PlaceId.Size = UDim2.new(1,-206,0,30); bar.Current.Position = UDim2.new(1,-194,0,52); bar.Current.Size = UDim2.fromOffset(90,30); bar.Refresh.Position = UDim2.new(1,-99,0,52); bar.Refresh.Size = UDim2.fromOffset(91,30);
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("NAChatUI");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(.73,-152,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark = Instance.new("TextLabel",bar); mark.Name = "NAWindowMark"; mark.BorderSizePixel = 0; mark.Active = false; mark.Selectable = false; mark.ZIndex = bar.ZIndex+1;
local markCorner = Instance.new("UICorner",mark); markCorner.CornerRadius = UDim.new(0,6);
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "we-chat"; mark:SetAttribute("NAIcon","we-chat"); mark:SetAttribute("NAIconFallback","we-chat");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.Position = UDim2.new(.09,54,0,58); body.Size = UDim2.new(.91,-62,1,-66); window.Tabs.Position = UDim2.fromOffset(8,58); window.Tabs.Size = UDim2.new(.09,38,1,-66); window.NAChatInvitePrompt.Position = UDim2.new(1,-8,0,58); bar.Translation.AnchorPoint = Vector2.new(1,.5); bar.Translation.Position = UDim2.new(1,-104,0,23); bar.Translation.Size = UDim2.new(.27,0,0,28);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("Purchases");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "shopping-cart"; mark:SetAttribute("NAIcon","shopping-cart"); mark:SetAttribute("NAIconFallback","shopping-cart");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("ActionRecorder");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "frame-record"; mark:SetAttribute("NAIcon","circle-dot"); mark:SetAttribute("NAIconFallback","frame-record");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("InteractionBrowser");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "cursor"; mark:SetAttribute("NAIcon","mouse-pointer-click"); mark:SetAttribute("NAIconFallback","cursor");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("GameProfiles");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "gear"; mark:SetAttribute("NAIcon","folder-cog"); mark:SetAttribute("NAIconFallback","gear");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("AssetBrowser");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "image-stacked"; mark:SetAttribute("NAIcon","package-search"); mark:SetAttribute("NAIconFallback","image-stacked");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.new(.5,1); body.Position = UDim2.new(.5,0,1,-8); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("EmotePicker");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "square-face-waving-hand"; mark:SetAttribute("NAIcon","smile"); mark:SetAttribute("NAIconFallback","square-face-waving-hand");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.zero; body.Position = UDim2.fromOffset(8,58); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("EmotePreview");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-94,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "square-face-waving-hand"; mark:SetAttribute("NAIcon","smile"); mark:SetAttribute("NAIconFallback","square-face-waving-hand");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.zero; body.Position = UDim2.fromOffset(8,58); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("AnimationPicker");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-153,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "person-walking"; mark:SetAttribute("NAIcon","clapperboard"); mark:SetAttribute("NAIconFallback","person-walking");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.zero; body.Position = UDim2.fromOffset(8,58); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
do local window = G2L["1"]:FindFirstChild("AnimationPreview");
local bar = window.Topbar; local body = window.Container;
window.BackgroundColor3 = Color3.fromRGB(15,18,24); window.BackgroundTransparency = .08;
local edge = window:FindFirstChildOfClass("UICorner"); if edge then edge.CornerRadius = UDim.new(0,10) end;
local outline = window:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = .5; outline.Thickness = 1 end;
bar.Size = UDim2.new(1,-16,0,46);
bar.AnchorPoint = Vector2.zero; bar.Position = UDim2.fromOffset(8,6); bar.BackgroundColor3 = Color3.fromRGB(36,43,55); bar.BackgroundTransparency = .12;
local curve = bar:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",bar); curve.CornerRadius = UDim.new(0,8);
local bevel = bar:FindFirstChildOfClass("UIGradient"); if bevel then bevel.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(218,227,243)); bevel.Rotation = 90 end;
local border = bar:FindFirstChildOfClass("UIStroke"); if border then border.Transparency = .85 end;
local title = bar.Title; title.AnchorPoint = Vector2.new(0,.5); title.Position = UDim2.fromOffset(47,23);
title.Size = UDim2.new(1,-94,0,40);
title.TextXAlignment = Enum.TextXAlignment.Left; title.TextSize = 17; title.TextTruncate = Enum.TextTruncate.AtEnd; title.TextWrapped = false;
local mark = bar:FindFirstChild("NAWindowMark");
mark.AnchorPoint = Vector2.new(0,.5); mark.Position = UDim2.fromOffset(8,23); mark.Size = UDim2.fromOffset(31,31);
mark.BackgroundColor3 = Color3.fromRGB(83,73,125); mark.BackgroundTransparency = .68; mark.TextColor3 = Color3.fromRGB(224,217,255); mark.TextSize = 18;
mark.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",Enum.FontWeight.Regular);
mark.Text = "person-walking"; mark:SetAttribute("NAIcon","clapperboard"); mark:SetAttribute("NAIconFallback","person-walking");
local markCorner = mark:FindFirstChildOfClass("UICorner"); if markCorner then markCorner.CornerRadius = UDim.new(0,6) end;
local exit = bar:FindFirstChild("Exit"); if exit then exit.AnchorPoint = Vector2.new(1,.5); exit.Position = UDim2.new(1,-5,0,23); exit.Size = UDim2.fromOffset(30,30); exit.BackgroundTransparency = .84; exit.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = exit:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local maximize = bar:FindFirstChild("Maximize"); if maximize then maximize.AnchorPoint = Vector2.new(1,.5); maximize.Position = UDim2.new(1,-38,0,23); maximize.Size = UDim2.fromOffset(30,30); maximize.BackgroundTransparency = .84; maximize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = maximize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local minimize = bar:FindFirstChild("Minimize"); if minimize then minimize.AnchorPoint = Vector2.new(1,.5); minimize.Position = UDim2.new(1,-71,0,23); minimize.Size = UDim2.fromOffset(30,30); minimize.BackgroundTransparency = .84; minimize.BackgroundColor3 = Color3.fromRGB(100,111,131); local rounding = minimize:FindFirstChildOfClass("UICorner"); if rounding then rounding.CornerRadius = UDim.new(0,5) end end;
local divider = bar:FindFirstChild("HeaderDivider"); if divider then divider.Visible = false end; local oldAccent = bar:FindFirstChild("HeaderAccent"); if oldAccent then oldAccent.Visible = false end;
body.AnchorPoint = Vector2.zero; body.Position = UDim2.fromOffset(8,58); body.Size = UDim2.new(1,-16,1,-66);
body.BackgroundTransparency = 1; local bodyEdge = body:FindFirstChildOfClass("UICorner"); if bodyEdge then bodyEdge.CornerRadius = UDim.new(0,5) end;
local bg = window:FindFirstChild("NAWindowBackground"); if bg then local e = bg:FindFirstChildOfClass("UICorner"); if e then e.CornerRadius = UDim.new(0,10) end; local sh = bg:FindFirstChild("NAWindowShade"); local inner = sh and sh:FindFirstChildOfClass("UICorner"); if inner then inner.CornerRadius = UDim.new(0,10) end end;
end;
G2L["1"]["MusicPlayer"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["MusicPlayer"]["Container"]["NowPlaying"].BackgroundTransparency = 1;
G2L["1"]["MusicPlayer"]["Container"]["Time"].BackgroundTransparency = 1;
G2L["1"]["ScriptHub"]["Container"]["Controls"]["PageInfo"].BackgroundTransparency = 1;
G2L["1"]["SubplaceViewer"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["ServerList"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["NAChatUI"]["Container"]["MessageBar"]["ChatStatus"].BackgroundTransparency = 1;
G2L["1"]["NAChatUI"]["Container"]["NAChatSettings"]["ChatStatus"].BackgroundTransparency = 1;
G2L["1"]["Purchases"]["Container"]["Pages"]["Products"]["Content"]["Status"].BackgroundTransparency = 1;
G2L["1"]["Purchases"]["Container"]["Pages"]["GamePasses"]["Content"]["Status"].BackgroundTransparency = 1;
G2L["1"]["ActionRecorder"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["InteractionBrowser"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["GameProfiles"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["AssetBrowser"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["EmotePicker"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["EmotePreview"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["AnimationPicker"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["1"]["AnimationPreview"]["Container"]["Status"].BackgroundTransparency = 1;
G2L["23"].Size = UDim2.new(1,-8,0,34); G2L["23"].TextSize = 14; G2L["23"].BackgroundTransparency = .24; G2L["24"].CornerRadius = UDim.new(0,4); G2L["8c"].CornerRadius = UDim.new(.5,0); G2L["8e"].CornerRadius = UDim.new(.5,0);

G2L["nachat"]:SetAttribute("NAChatConversationLayout",true);
G2L["nachat"].Size = UDim2.fromOffset(850,545);
G2L["nachat_tabs"].Position = UDim2.fromOffset(8,58);
G2L["nachat_tabs"].Size = UDim2.new(0,132,1,-66);
G2L["nachat_tabs"].BackgroundColor3 = Color3.fromRGB(25,29,39);
G2L["nachat_tabs"].BackgroundTransparency = .24;
G2L["nachat_tabs_stroke"].Transparency = 1;
G2L["nachat_tabs_list"].Padding = UDim.new(0,5);
G2L["nachat_body"].Position = UDim2.fromOffset(148,58);
G2L["nachat_body"].Size = UDim2.new(1,-156,1,-66);
G2L["nachat_body"].BackgroundTransparency = 1;
G2L["nachat_body_stroke"].Transparency = 1;
G2L["nachat_tools"].Position = UDim2.fromOffset(2,0);
G2L["nachat_tools"].Size = UDim2.new(1,-4,0,42);
G2L["nachat_group"].Size = UDim2.new(1,-67,1,0);
G2L["nachat_group"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_group"].TextSize = 16;
G2L["nachat_group"].BackgroundTransparency = 1;
G2L["nachat_group_stroke"].Transparency = 1;
G2L["nachat_clear"].Size = UDim2.fromOffset(62,30);
G2L["nachat_clear"].Position = UDim2.new(1,0,.5,0);
G2L["nachat_clear"].AnchorPoint = Vector2.new(1,.5);
G2L["nachat_clear"].BackgroundTransparency = .64;
G2L["nachat_clear_stroke"].Transparency = .85;
G2L["nachat_messages"].Position = UDim2.fromOffset(2,45);
G2L["nachat_messages"].Size = UDim2.new(1,-4,1,-122);
G2L["nachat_messages"].BackgroundColor3 = Color3.fromRGB(19,23,31);
G2L["nachat_messages"].BackgroundTransparency = .4;
G2L["nachat_message_list"].Padding = UDim.new(0,4);
G2L["nachat_msgbar"].Position = UDim2.new(0,2,1,-2);
G2L["nachat_msgbar"].Size = UDim2.new(1,-4,0,72);
G2L["nachat_msgbar"].BackgroundTransparency = 1;
G2L["nachat_msgbar_stroke"].Transparency = 1;
G2L["nachat_status"].Position = UDim2.fromOffset(8,5);
G2L["nachat_status"].TextSize = 12;
G2L["nachat_status"].BackgroundTransparency = 1;
G2L["nachat_input"].TextXAlignment = Enum.TextXAlignment.Left;
G2L["nachat_input"].Position = UDim2.new(0,2,1,-3);
G2L["nachat_input"].Size = UDim2.new(1,-83,0,42);
G2L["nachat_input"].TextSize = 14;
G2L["nachat_input"].BackgroundColor3 = Color3.fromRGB(39,44,57);
G2L["nachat_input"].BackgroundTransparency = .1;
G2L["nachat_input_corner"].CornerRadius = UDim.new(0,8);
G2L["nachat_send"].Size = UDim2.fromOffset(75,42);
G2L["nachat_send"].Position = UDim2.new(1,-2,1,-3);
G2L["nachat_send"].BackgroundColor3 = Color3.fromRGB(86,70,146);
G2L["nachat_send_corner"].CornerRadius = UDim.new(0,8);
G2L["nachat_search"].Size = UDim2.new(1,-4,0,38);
G2L["nachat_search"].Position = UDim2.fromOffset(2,0);
G2L["nachat_users"].Size = UDim2.new(1,-4,1,-45);
G2L["nachat_users"].Position = UDim2.fromOffset(2,45);
G2L["nachat_body"]:FindFirstChild("NAChatGroupPopup").Position = UDim2.fromOffset(2,45);

do local button = G2L["nachat_tab_chat"];
button:SetAttribute("NAChatNav",true); button.Text = ""; button.Size = UDim2.new(1,-2,0,42); button.BackgroundTransparency = .18; button.BackgroundColor3 = Color3.fromRGB(52,56,79);
local icon = Instance.new("TextLabel",button); icon.Name = "NavIcon"; icon.BackgroundTransparency = 1; icon.BorderSizePixel = 0; icon.Size = UDim2.fromOffset(24,24); icon.AnchorPoint = Vector2.new(0,.5); icon.Position = UDim2.new(0,8,.5,0); icon.TextSize = 17; icon.TextColor3 = Color3.fromRGB(209,215,232); icon.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"); icon.Text = "we-chat"; icon.Active = false; icon.Selectable = false; icon:SetAttribute("NAIcon","messages-square"); icon:SetAttribute("NAIconFallback","we-chat");
local caption = Instance.new("TextLabel",button); caption.Name = "NavLabel"; caption.BackgroundTransparency = 1; caption.BorderSizePixel = 0; caption.Position = UDim2.fromOffset(38,0); caption.Size = UDim2.new(1,-44,1,0); caption.FontFace = fontMed; caption.TextSize = 13; caption.TextXAlignment = Enum.TextXAlignment.Left; caption.TextTruncate = Enum.TextTruncate.AtEnd; caption.TextColor3 = Color3.fromRGB(221,226,239); caption.Text = "Chat"; caption.Active = false; caption.Selectable = false;
local outline = button:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = 1 end;
end;
do local button = G2L["nachat_tab_users"];
button:SetAttribute("NAChatNav",true); button.Text = ""; button.Size = UDim2.new(1,-2,0,42); button.BackgroundTransparency = 1; button.BackgroundColor3 = Color3.fromRGB(52,56,79);
local icon = Instance.new("TextLabel",button); icon.Name = "NavIcon"; icon.BackgroundTransparency = 1; icon.BorderSizePixel = 0; icon.Size = UDim2.fromOffset(24,24); icon.AnchorPoint = Vector2.new(0,.5); icon.Position = UDim2.new(0,8,.5,0); icon.TextSize = 17; icon.TextColor3 = Color3.fromRGB(209,215,232); icon.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"); icon.Text = "circle-person"; icon.Active = false; icon.Selectable = false; icon:SetAttribute("NAIcon","users"); icon:SetAttribute("NAIconFallback","circle-person");
local caption = Instance.new("TextLabel",button); caption.Name = "NavLabel"; caption.BackgroundTransparency = 1; caption.BorderSizePixel = 0; caption.Position = UDim2.fromOffset(38,0); caption.Size = UDim2.new(1,-44,1,0); caption.FontFace = fontMed; caption.TextSize = 13; caption.TextXAlignment = Enum.TextXAlignment.Left; caption.TextTruncate = Enum.TextTruncate.AtEnd; caption.TextColor3 = Color3.fromRGB(221,226,239); caption.Text = "Members"; caption.Active = false; caption.Selectable = false;
local outline = button:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = 1 end;
end;
do local button = G2L["nachat_tab_admin"];
button:SetAttribute("NAChatNav",true); button.Text = ""; button.Size = UDim2.new(1,-2,0,42); button.BackgroundTransparency = 1; button.BackgroundColor3 = Color3.fromRGB(52,56,79);
local icon = Instance.new("TextLabel",button); icon.Name = "NavIcon"; icon.BackgroundTransparency = 1; icon.BorderSizePixel = 0; icon.Size = UDim2.fromOffset(24,24); icon.AnchorPoint = Vector2.new(0,.5); icon.Position = UDim2.new(0,8,.5,0); icon.TextSize = 17; icon.TextColor3 = Color3.fromRGB(209,215,232); icon.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"); icon.Text = "gear"; icon.Active = false; icon.Selectable = false; icon:SetAttribute("NAIcon","shield-check"); icon:SetAttribute("NAIconFallback","gear");
local caption = Instance.new("TextLabel",button); caption.Name = "NavLabel"; caption.BackgroundTransparency = 1; caption.BorderSizePixel = 0; caption.Position = UDim2.fromOffset(38,0); caption.Size = UDim2.new(1,-44,1,0); caption.FontFace = fontMed; caption.TextSize = 13; caption.TextXAlignment = Enum.TextXAlignment.Left; caption.TextTruncate = Enum.TextTruncate.AtEnd; caption.TextColor3 = Color3.fromRGB(221,226,239); caption.Text = "Admin"; caption.Active = false; caption.Selectable = false;
local outline = button:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = 1 end;
end;
do local button = G2L["nachat_tab_settings"];
button:SetAttribute("NAChatNav",true); button.Text = ""; button.Size = UDim2.new(1,-2,0,42); button.BackgroundTransparency = 1; button.BackgroundColor3 = Color3.fromRGB(52,56,79);
local icon = Instance.new("TextLabel",button); icon.Name = "NavIcon"; icon.BackgroundTransparency = 1; icon.BorderSizePixel = 0; icon.Size = UDim2.fromOffset(24,24); icon.AnchorPoint = Vector2.new(0,.5); icon.Position = UDim2.new(0,8,.5,0); icon.TextSize = 17; icon.TextColor3 = Color3.fromRGB(209,215,232); icon.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"); icon.Text = "gear"; icon.Active = false; icon.Selectable = false; icon:SetAttribute("NAIcon","settings"); icon:SetAttribute("NAIconFallback","gear");
local caption = Instance.new("TextLabel",button); caption.Name = "NavLabel"; caption.BackgroundTransparency = 1; caption.BorderSizePixel = 0; caption.Position = UDim2.fromOffset(38,0); caption.Size = UDim2.new(1,-44,1,0); caption.FontFace = fontMed; caption.TextSize = 13; caption.TextXAlignment = Enum.TextXAlignment.Left; caption.TextTruncate = Enum.TextTruncate.AtEnd; caption.TextColor3 = Color3.fromRGB(221,226,239); caption.Text = "Settings"; caption.Active = false; caption.Selectable = false;
local outline = button:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency = 1 end;
end;
do local box = G2L["nachat_input"]; local pad = box:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding",box); pad.PaddingLeft = UDim.new(0,12); pad.PaddingRight = UDim.new(0,10); end;
do local button = G2L["nachat_group"]; local pad = button:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding",button); pad.PaddingLeft = UDim.new(0,8); pad.PaddingRight = UDim.new(0,36); end;
do local button = G2L["nachat_group"]; local icon = Instance.new("TextLabel",G2L["nachat_tools"]); icon.Name = "ChannelDropdownIcon"; icon.BackgroundTransparency = 1; icon.Size = UDim2.fromOffset(20,20); icon.AnchorPoint = Vector2.new(1,.5); icon.Position = UDim2.new(1,-80,.5,0); icon.FontFace = Font.new("rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"); icon.Text = "arrow-medium-down"; icon.TextSize = 14; icon.TextColor3 = Color3.fromRGB(181,189,207); icon.Active = false; icon.Selectable = false; icon:SetAttribute("NAIcon","chevron-down"); end;
do local row = Instance.new("TextButton",G2L["nachat"]); row.Name = "NAChatMessageTemplate"; row.Visible = false; row.Text = ""; row.BackgroundTransparency = 1; row.BorderSizePixel = 0; row.AutoButtonColor = false; row.ClipsDescendants = true; row.Size = UDim2.new(1,-6,0,46); row.FontFace = Font.new("rbxasset://fonts/families/Roboto.json"); row:SetAttribute("NAChatMessageRow",true);
local avatar = Instance.new("ImageLabel",row); avatar.Name = "Avatar"; avatar.BackgroundTransparency = 1; avatar.BorderSizePixel = 0; avatar.AnchorPoint = Vector2.zero; avatar.Position = UDim2.fromOffset(9,5); avatar.Size = UDim2.fromOffset(34,34); avatar.ScaleType = Enum.ScaleType.Crop; avatar.ZIndex = row.ZIndex+2; local corner = Instance.new("UICorner",avatar); corner.CornerRadius = UDim.new(1,0);
local text = Instance.new("TextLabel",row); text.Name = "MessageText"; text.BackgroundTransparency = 1; text.BorderSizePixel = 0; text.TextWrapped = true; text.RichText = true; text.Text = ""; text.TextXAlignment = Enum.TextXAlignment.Left; text.TextYAlignment = Enum.TextYAlignment.Top; text.Position = UDim2.fromOffset(54,4); text.Size = UDim2.new(1,-64,1,-8); text.ZIndex = row.ZIndex+1; text.FontFace = row.FontFace;
end;



do
	local root, body, tools = G2L["nachat"], G2L["nachat_body"], G2L["nachat_tools"]
	local bg = Color3.fromRGB(25,29,39)
	local surface = Color3.fromRGB(35,41,54)
	local primary = Color3.fromRGB(87,74,148)
	local ink = Color3.fromRGB(237,241,249)
	local muted = Color3.fromRGB(171,183,201)
	local function frame(parent,name,size,position,color,radius)
		local f = Instance.new("Frame",parent)
		f.Name=name; f.Size=size; f.Position=position or UDim2.new(); f.BorderSizePixel=0
		f.BackgroundColor3=color or bg; f.BackgroundTransparency=color and 0 or 1
		if radius then Instance.new("UICorner",f).CornerRadius=UDim.new(0,radius) end
		return f
	end
	local function text(parent,name,caption,size,position,font,point,color)
		local l=Instance.new("TextLabel",parent)
		l.Name=name; l.Text=caption; l.Size=size; l.Position=position or UDim2.new()
		l.BackgroundTransparency=1; l.BorderSizePixel=0; l.FontFace=font or fontMed; l.TextSize=point or 12
		l.TextColor3=color or ink; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd
		l.Active=false; l.Selectable=false
		return l
	end
	local function button(parent,name,caption,size,position,color)
		local b=Instance.new("TextButton",parent)
		b.Name=name; b.Text=caption; b.Size=size; b.Position=position or UDim2.new()
		b.BackgroundColor3=color or surface; b.BorderSizePixel=0; b.TextColor3=ink
		b.FontFace=fontMed; b.TextSize=12; b.TextTruncate=Enum.TextTruncate.AtEnd
		b.AutoButtonColor=true; Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
		return b
	end
	local function input(parent,name,placeholder,size,position)
		local t=Instance.new("TextBox",parent)
		t.Name=name; t.PlaceholderText=placeholder; t.Text=""; t.Size=size; t.Position=position
		t.FontFace=fontMed; t.TextSize=12; t.TextColor3=ink; t.PlaceholderColor3=muted
		t.ClearTextOnFocus=false; t.TextXAlignment=Enum.TextXAlignment.Left
		t.BackgroundColor3=surface; t.BorderSizePixel=0
		local pad=Instance.new("UIPadding",t); pad.PaddingLeft=UDim.new(0,9); pad.PaddingRight=UDim.new(0,5)
		Instance.new("UICorner",t).CornerRadius=UDim.new(0,6)
		return t
	end
	local function icon(parent,name,kind,size,position)
		local l=text(parent,name,"",size,position,fontMed,16,ink)
		l.TextXAlignment=Enum.TextXAlignment.Center; l:SetAttribute("NAIcon",kind)
		return l
	end
	local channel=G2L["nachat_group"]
	channel.Text=""; channel.BackgroundTransparency=1
	local pad=channel:FindFirstChildOfClass("UIPadding"); if pad then pad:Destroy() end
	local channelGlyph=frame(channel,"ChannelGlyph",UDim2.fromOffset(34,34),UDim2.fromOffset(4,4),surface,10)
	icon(channelGlyph,"ChannelIcon","hash",UDim2.fromScale(1,1))
	text(channel,"ChannelName","Public chat",UDim2.new(1,-80,0,22),UDim2.fromOffset(47,2),fontBold,15)
	text(channel,"ChannelDetail","Global conversation",UDim2.new(1,-80,0,16),UDim2.fromOffset(47,26),fontMed,11,muted)
	local clear=G2L["nachat_clear"]; clear.Text=""; clear.Size=UDim2.fromOffset(42,34)
	icon(clear,"ClearGlyph","eraser",UDim2.fromScale(1,1))
	channel.Size=UDim2.new(1,-48,1,0)
	local dropdown=tools:FindFirstChild("ChannelDropdownIcon"); if dropdown then dropdown.Position=UDim2.new(1,-54,.5,0) end
	G2L["nachat_tools"].Size=UDim2.new(1,-4,0,46)
	G2L["nachat_messages"].Position=UDim2.fromOffset(2,49)
	G2L["nachat_messages"].Size=UDim2.new(1,-4,1,-127)
	G2L["nachat_messages"].BackgroundColor3=Color3.fromRGB(23,28,37)
	G2L["nachat_messages"].BackgroundTransparency=.04
	G2L["nachat_msgbar"].BackgroundTransparency=1
	G2L["nachat_input"].BackgroundColor3=surface
	G2L["nachat_send"].Text=""; G2L["nachat_send"].Size=UDim2.fromOffset(48,42)
	G2L["nachat_input"].Size=UDim2.new(1,-55,0,42)
	icon(G2L["nachat_send"],"SendGlyph","send",UDim2.fromScale(1,1))
	local compose=text(G2L["nachat_msgbar"],"ComposeContext","",UDim2.new(1,-44,0,22),UDim2.fromOffset(8,24),fontMed,12,Color3.fromRGB(202,189,255))
	compose.Visible=false
	local cancel=button(G2L["nachat_msgbar"],"CancelCompose","",UDim2.fromOffset(29,23),UDim2.new(1,-31,0,24))
	icon(cancel,"CancelIcon","x",UDim2.fromScale(1,1)); cancel.Visible=false
	local popup=G2L["nachat_group_page"]
	popup.Position=UDim2.fromOffset(2,49); popup.Size=UDim2.new(1,-4,1,-53)
	G2L["nachat_group_limit"].MaxSize=Vector2.new(1400,600)
	G2L["nachat_group_title"].Text="Your conversations"; G2L["nachat_group_title"].TextSize=15
	G2L["nachat_group_create_row"].Size=UDim2.new(1,0,0,36)
	G2L["nachat_group_create_button"].Size=UDim2.fromOffset(66,36)
	G2L["nachat_group_invite_row"].Size=UDim2.new(1,0,0,36)
	G2L["nachat_group_invite_button"].Size=UDim2.fromOffset(66,36)
	G2L["nachat_group_leave"].LayoutOrder=9
	local row=button(root,"NAChatGroupRowTemplate","",UDim2.new(1,-4,0,52),UDim2.new(),surface)
	row.Visible=false
	local glyph=frame(row,"GroupGlyph",UDim2.fromOffset(36,36),UDim2.fromOffset(8,8),Color3.fromRGB(57,74,110),10)
	icon(glyph,"GroupIcon","users",UDim2.fromScale(1,1))
	text(row,"GroupTitle","Group",UDim2.new(1,-92,0,22),UDim2.fromOffset(54,5),fontBold,13)
	text(row,"GroupDetail","Members",UDim2.new(1,-92,0,18),UDim2.fromOffset(54,27),fontMed,11,muted)
	icon(row,"SelectedIcon","check",UDim2.fromOffset(28,28),UDim2.new(1,-32,.5,-14)).Visible=false
	local members=frame(popup,"GroupMembers",UDim2.new(1,0,0,0),nil,nil)
	members.LayoutOrder=7; members.Visible=false; members.AutomaticSize=Enum.AutomaticSize.Y
	local layout=Instance.new("UIListLayout",members); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,4)
	local member=frame(root,"NAChatGroupMemberTemplate",UDim2.new(1,0,0,34),nil,surface,5); member.Visible=false
	local face=Instance.new("ImageLabel",member); face.Name="Avatar"; face.Size=UDim2.fromOffset(24,24); face.Position=UDim2.fromOffset(5,5); face.BackgroundTransparency=1; Instance.new("UICorner",face).CornerRadius=UDim.new(1,0)
	text(member,"MemberName","Member",UDim2.new(1,-115,1,0),UDim2.fromOffset(37,0),fontMed,12)
	button(member,"RemoveMember","Remove",UDim2.fromOffset(68,26),UDim2.new(1,-73,.5,-13),Color3.fromRGB(83,46,57)).Visible=false
	local groupSettings=frame(popup,"GroupSettings",UDim2.new(1,0,0,151),nil,bg,8)
	groupSettings.LayoutOrder=8; groupSettings.Visible=false
	text(groupSettings,"Title","Group settings",UDim2.new(1,-20,0,24),UDim2.fromOffset(10,4),fontBold,13)
	input(groupSettings,"NameInput","Group name",UDim2.new(1,-20,0,34),UDim2.fromOffset(10,32))
	local iconButton=button(groupSettings,"IconPicker","",UDim2.new(.5,-13,0,34),UDim2.fromOffset(10,72))
	icon(iconButton,"Icon","users",UDim2.fromOffset(26,26),UDim2.fromOffset(4,4))
	text(iconButton,"Value","Change icon",UDim2.new(1,-33,1,0),UDim2.fromOffset(33,0),fontMed,11)
	local colorBox=input(groupSettings,"ColorInput","Hex color",UDim2.new(.5,-13,0,34),UDim2.new(.5,3,0,72))
	button(groupSettings,"Save","Save changes",UDim2.new(.5,-13,0,32),UDim2.new(.5,3,0,112),primary)
	text(groupSettings,"Hint","Owner only",UDim2.new(.5,-13,0,32),UDim2.fromOffset(10,112),fontMed,11,muted)
	local admin=G2L["nachat_admin"]
	admin.BackgroundTransparency=1; G2L["nachat_admin_stroke"].Transparency=1
	G2L["nachat_admin_title"].Text="Moderation"; G2L["nachat_admin_title"].TextSize=17
	G2L["nachat_admin_user"].Position=UDim2.fromOffset(10,36)
	G2L["nachat_admin_dur"].Text="5"; G2L["nachat_admin_dur"].PlaceholderText="Amount"
	G2L["nachat_admin_dur"].Size=UDim2.new(0.39,-12,0,34); G2L["nachat_admin_dur"].Position=UDim2.fromOffset(10,100)
	text(admin,"DurationLabel","Mute duration",UDim2.new(1,-20,0,22),UDim2.fromOffset(10,76),fontBold,13)
	local unit=frame(admin,"DurationUnits",UDim2.new(.61,-12,0,34),UDim2.new(.39,2,0,100))
	local presets=frame(admin,"DurationPresets",UDim2.new(1,-20,0,31),UDim2.fromOffset(10,140))
	for n, def in ipairs({{"Seconds","s"},{"Minutes","m"},{"Hours","h"},{"Days","d"}}) do
		button(unit,def[1],def[2],UDim2.new(.25,-3,1,0),UDim2.new((n-1)*.25,1,0,0),n==2 and primary or surface)
	end
	for n, def in ipairs({{"ThirtySeconds","30s"},{"FiveMinutes","5 min"},{"OneHour","1 hour"},{"OneDay","1 day"}}) do
		button(presets,def[1],def[2],UDim2.new(.25,-4,1,0),UDim2.new((n-1)*.25,2,0,0),surface)
	end
	text(admin,"DurationSummary","5 minutes",UDim2.new(1,-20,0,18),UDim2.fromOffset(10,175),fontMed,11,muted)
	G2L["nachat_admin_reason"].Size=UDim2.new(1,-20,0,34); G2L["nachat_admin_reason"].Position=UDim2.fromOffset(10,198)
	local reasonPresets=frame(admin,"ReasonPresets",UDim2.new(1,-20,0,31),UDim2.fromOffset(10,238))
	for n,reason in ipairs({"Spam","Harassment","Blocked words"}) do
		button(reasonPresets,"Reason"..n,reason,UDim2.new(1/3,-4,1,0),UDim2.new((n-1)/3,2,0,0),surface)
	end
	local function adminPos(name,x,offset,y,width)
		local child=G2L[name]; child.Position=UDim2.new(x,offset,0,y); child.Size=UDim2.new(width,-13,0,34)
	end
	adminPos("nachat_admin_mute",0,10,280,.5); adminPos("nachat_admin_unmute",.5,3,280,.5)
	button(admin,"AdminKickButton","Disconnect user",UDim2.new(1,-20,0,34),UDim2.fromOffset(10,320),surface)
	text(admin,"BanLabel","Account restrictions",UDim2.new(1,-20,0,22),UDim2.fromOffset(10,360),fontBold,13)
	adminPos("nachat_admin_ban",0,10,386,.5); adminPos("nachat_admin_unban",.5,3,386,.5)
	adminPos("nachat_admin_hwban",0,10,426,.5); adminPos("nachat_admin_hwunban",.5,3,426,.5)
	text(admin,"MessagesLabel","Chat maintenance",UDim2.new(1,-20,0,22),UDim2.fromOffset(10,468),fontBold,13)
	adminPos("nachat_admin_count",0,10,494,.5); adminPos("nachat_admin_purge",.5,3,494,.5)
	G2L["nachat_admin_tag"].Position=UDim2.fromOffset(10,534)
	G2L["nachat_admin_rgb"].Position=UDim2.fromOffset(10,574)
	G2L["nachat_admin_access"].Position=UDim2.fromOffset(10,616)
	G2L["nachat_admin_list"].Position=UDim2.fromOffset(10,644)

	local sidebar=frame(root,"ChannelSidebar",UDim2.new(0,198,1,-66),UDim2.fromOffset(64,58),Color3.fromRGB(28,32,41),8)
	sidebar.Visible=true
	local sideTitle=button(sidebar,"Header","",UDim2.new(1,-12,0,45),UDim2.fromOffset(6,5),Color3.fromRGB(38,43,54))
	text(sideTitle,"Title","Conversations",UDim2.new(1,-48,0,22),UDim2.fromOffset(10,4),fontBold,14)
	text(sideTitle,"Detail","Public and private chat",UDim2.new(1,-48,0,16),UDim2.fromOffset(10,25),fontMed,10,muted)
	icon(sideTitle,"Chevron","chevron-down",UDim2.fromOffset(28,28),UDim2.new(1,-32,.5,-14))
	input(sidebar,"Search","Find a conversation",UDim2.new(1,-16,0,31),UDim2.fromOffset(8,56))
	local list=Instance.new("ScrollingFrame",sidebar)
	list.Name="ChannelList";list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=3;list.ScrollBarImageColor3=muted;list.Size=UDim2.new(1,-12,1,-143);list.Position=UDim2.fromOffset(6,94);list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.ScrollingDirection=Enum.ScrollingDirection.Y
	local channelLayout=Instance.new("UIListLayout",list);channelLayout.Padding=UDim.new(0,3);channelLayout.SortOrder=Enum.SortOrder.LayoutOrder
	local footer=frame(sidebar,"Footer",UDim2.new(1,-12,0,40),UDim2.new(0,6,1,-44),Color3.fromRGB(23,27,35),6)
	button(footer,"Members","Members",UDim2.new(.5,-3,1,-8),UDim2.fromOffset(3,4),Color3.fromRGB(40,46,58))
	button(footer,"Settings","Settings",UDim2.new(.5,-3,1,-8),UDim2.new(.5,0,0,4),Color3.fromRGB(40,46,58))
	local navigation=button(tools,"ToggleChannels","",UDim2.fromOffset(34,34),UDim2.fromOffset(0,6),surface);icon(navigation,"NavigationIcon","menu",UDim2.fromScale(1,1))
	navigation.Visible=false
	local utility=button(tools,"ChatUtility","",UDim2.fromOffset(34,34),UDim2.new(1,-126,.5,-17),surface);icon(utility,"UtilityIcon","search",UDim2.fromScale(1,1))
	utility.Visible=false
	local memberToggle=button(tools,"ToggleMembers","",UDim2.fromOffset(38,34),UDim2.new(1,-88,.5,-17),surface);icon(memberToggle,"MembersIcon","users",UDim2.fromScale(1,1))
	memberToggle.Visible=false
	local rail=G2L["nachat_tabs"]
	rail.Size=UDim2.new(0,50,1,-66);rail.BackgroundColor3=Color3.fromRGB(19,22,29);rail.BackgroundTransparency=0;rail.ScrollBarThickness=0
	for _,key in ipairs({"nachat_tab_chat","nachat_tab_users","nachat_tab_admin","nachat_tab_settings"}) do
		local item=G2L[key];item.Size=UDim2.new(1,-2,0,42);item.LayoutOrder=key=="nachat_tab_chat" and 1 or (key=="nachat_tab_users" and 10000 or (key=="nachat_tab_admin" and 10001 or 10002))
		local g=item:FindFirstChild("NavIcon");local c=item:FindFirstChild("NavLabel")
		if g then g.AnchorPoint=Vector2.new(.5,.5);g.Position=UDim2.fromScale(.5,.5)end
		if c then c.Visible=false end
	end
	local direct=button(rail,"DirectMessages","",UDim2.new(1,-2,0,42),nil,surface);direct.LayoutOrder=2
	icon(direct,"RailGlyph","message-circle",UDim2.fromScale(1,1))
	local newGroup=button(rail,"NewGroup","",UDim2.new(1,-2,0,42),nil,Color3.fromRGB(38,61,57));newGroup.LayoutOrder=9999
	icon(newGroup,"RailGlyph","plus",UDim2.fromScale(1,1))
	local separator=frame(rail,"RailDivider",UDim2.new(1,-4,0,2),nil,Color3.fromRGB(53,59,71));separator.LayoutOrder=3
	local serverTemplate=button(root,"NAChatServerRailTemplate","",UDim2.new(1,-2,0,42),nil,surface)
	serverTemplate.Visible=false
	local serverGlyph=frame(serverTemplate,"ServerGlyph",UDim2.fromOffset(36,36),UDim2.new(.5,-18,.5,-18),Color3.fromRGB(57,74,110),11)
	icon(serverGlyph,"ServerIcon","users",UDim2.fromScale(1,1))
	local rowTemplate=button(root,"NAChatChannelRowTemplate","",UDim2.new(1,-2,0,34),nil,surface)
	rowTemplate.Visible=false
	icon(rowTemplate,"ChannelIcon","hash",UDim2.fromOffset(25,25),UDim2.fromOffset(5,4))
	text(rowTemplate,"ChannelTitle","general",UDim2.new(1,-64,1,0),UDim2.fromOffset(34,0),fontMed,13)
	icon(rowTemplate,"LockIcon","lock",UDim2.fromOffset(22,22),UDim2.new(1,-26,.5,-11)).Visible=false
	local dateTemplate=frame(root,"NAChatDateTemplate",UDim2.new(1,-12,0,20),UDim2.fromOffset(6,0))
	dateTemplate.Visible=false;dateTemplate.BackgroundTransparency=1
	frame(dateTemplate,"Left",UDim2.new(.5,-70,0,1),UDim2.new(0,0,.5,0),Color3.fromRGB(66,72,86))
	frame(dateTemplate,"Right",UDim2.new(.5,-70,0,1),UDim2.new(.5,70,.5,0),Color3.fromRGB(66,72,86))
	local dateCaption=text(dateTemplate,"Caption","Today",UDim2.fromOffset(140,20),UDim2.new(.5,-70,0,0),fontBold,11,muted)
	dateCaption.TextXAlignment=Enum.TextXAlignment.Center
	local categoryTemplate=text(root,"NAChatCategoryTemplate","TEXT CHANNELS",UDim2.new(1,-2,0,24),nil,fontBold,11,muted); categoryTemplate.Visible=false
	local drawer=frame(body,"MemberDrawer",UDim2.new(0,174,1,-54),UDim2.new(1,-174,0,49),Color3.fromRGB(27,31,40),7);drawer.Visible=false
	text(drawer,"Title","Members",UDim2.new(1,-16,0,30),UDim2.fromOffset(8,4),fontBold,14)
	local drawerList=Instance.new("ScrollingFrame",drawer);drawerList.Name="List";drawerList.BackgroundTransparency=1;drawerList.BorderSizePixel=0;drawerList.Position=UDim2.fromOffset(7,38);drawerList.Size=UDim2.new(1,-14,1,-44);drawerList.CanvasSize=UDim2.new();drawerList.AutomaticCanvasSize=Enum.AutomaticSize.Y;drawerList.ScrollBarThickness=2;drawerList.ScrollingDirection=Enum.ScrollingDirection.Y
	local dl=Instance.new("UIListLayout",drawerList);dl.Padding=UDim.new(0,3);dl.SortOrder=Enum.SortOrder.LayoutOrder
	local memberTile=button(root,"NAChatMemberTileTemplate","",UDim2.new(1,-2,0,40),nil,Color3.fromRGB(35,41,54));memberTile.Visible=false
	local avatar=Instance.new("ImageLabel",memberTile);avatar.Name="Avatar";avatar.Size=UDim2.fromOffset(30,30);avatar.Position=UDim2.fromOffset(5,5);avatar.BackgroundTransparency=1;Instance.new("UICorner",avatar).CornerRadius=UDim.new(1,0)
	text(memberTile,"MemberName","Name",UDim2.new(1,-43,0,21),UDim2.fromOffset(40,2),fontBold,12)
	text(memberTile,"Role","Member",UDim2.new(1,-43,0,16),UDim2.fromOffset(40,22),fontMed,10,muted)
	local menu=frame(root,"ServerActionsMenu",UDim2.fromOffset(230,0),UDim2.fromOffset(64,109),Color3.fromRGB(29,34,43),8)
	menu.Visible=false;menu.AutomaticSize=Enum.AutomaticSize.Y
	local menuPad=Instance.new("UIPadding",menu);menuPad.PaddingTop=UDim.new(0,5);menuPad.PaddingLeft=UDim.new(0,5);menuPad.PaddingRight=UDim.new(0,5);menuPad.PaddingBottom=UDim.new(0,5)
	local menuLayout=Instance.new("UIListLayout",menu);menuLayout.SortOrder=Enum.SortOrder.LayoutOrder;menuLayout.Padding=UDim.new(0,3)
	for i,def in ipairs({{"Invite","Invite people"},{"Settings","Server settings"},{"CreateChannel","Create channel"},{"Permissions","View permissions"},{"Leave","Leave server"}})do
		local b=button(menu,def[1],def[2],UDim2.new(1,0,0,34),nil,def[1]=="Leave" and Color3.fromRGB(83,46,57) or surface);b.LayoutOrder=i
	end
	local settingsView=frame(root,"ServerSettingsView",UDim2.new(1,-66,1,-66),UDim2.fromOffset(64,58),Color3.fromRGB(26,30,39),8);settingsView.Visible=false
	local back=button(settingsView,"Back","Back",UDim2.fromOffset(70,34),UDim2.fromOffset(8,8),surface)
	text(settingsView,"Header","Server settings",UDim2.new(1,-92,0,34),UDim2.fromOffset(87,8),fontBold,16)
	local nav=Instance.new("ScrollingFrame",settingsView);nav.Name="Sections";nav.BorderSizePixel=0;nav.BackgroundColor3=Color3.fromRGB(22,26,34);nav.Position=UDim2.fromOffset(8,50);nav.Size=UDim2.new(0,150,1,-58);nav.CanvasSize=UDim2.new();nav.AutomaticCanvasSize=Enum.AutomaticSize.Y;nav.ScrollingDirection=Enum.ScrollingDirection.Y;nav.ScrollBarThickness=2
	Instance.new("UICorner",nav).CornerRadius=UDim.new(0,6)
	local navLayout=Instance.new("UIListLayout",nav);navLayout.Padding=UDim.new(0,3);navLayout.SortOrder=Enum.SortOrder.LayoutOrder
	for i,def in ipairs({{"Profile","Server profile"},{"Channels","Channels"},{"Members","Members"},{"Roles","Roles"},{"Invites","Invites"},{"AutoMod","Safety / AutoMod"},{"Audit","Audit log"},{"Bans","Bans"}})do
		local b=button(nav,def[1],def[2],UDim2.new(1,-6,0,34),nil,surface);b.LayoutOrder=i
	end
	local editor=Instance.new("ScrollingFrame",settingsView);editor.Name="Editor";editor.BorderSizePixel=0;editor.BackgroundTransparency=1;editor.Position=UDim2.fromOffset(166,50);editor.Size=UDim2.new(1,-174,1,-58);editor.CanvasSize=UDim2.new();editor.AutomaticCanvasSize=Enum.AutomaticSize.Y;editor.ScrollingDirection=Enum.ScrollingDirection.Y;editor.ScrollBarThickness=3
	local editLayout=Instance.new("UIListLayout",editor);editLayout.Padding=UDim.new(0,5);editLayout.SortOrder=Enum.SortOrder.LayoutOrder
	local nameTemplate=frame(root,"NAChatSettingFieldTemplate",UDim2.new(1,-4,0,60),nil,nil);nameTemplate.Visible=false
	text(nameTemplate,"Caption","Field",UDim2.new(1,-14,0,22),UDim2.fromOffset(7,0),fontBold,12)
	input(nameTemplate,"Value","",UDim2.new(1,-14,0,34),UDim2.fromOffset(7,24))
	local textTemplate=text(root,"NAChatSettingTextTemplate","",UDim2.new(1,-14,0,29),nil,fontMed,12,muted);textTemplate.Visible=false;textTemplate.TextWrapped=true;textTemplate.TextTruncate=Enum.TextTruncate.None
	local titleTemplate=text(root,"NAChatSettingTitleTemplate","",UDim2.new(1,-14,0,32),nil,fontBold,17);titleTemplate.Visible=false
	local actionTemplate=button(root,"NAChatSettingActionTemplate","",UDim2.new(1,-14,0,35),nil,primary);actionTemplate.Visible=false
	local toggleTemplate=button(root,"NAChatSettingToggleTemplate","",UDim2.new(1,-14,0,37),nil,surface);toggleTemplate.Visible=false
	text(toggleTemplate,"Caption","Permission",UDim2.new(1,-71,1,0),UDim2.fromOffset(9,0),fontMed,12)
	local switch=frame(toggleTemplate,"Switch",UDim2.fromOffset(44,23),UDim2.new(1,-53,.5,-11.5),Color3.fromRGB(69,75,89),12)
	frame(switch,"Thumb",UDim2.fromOffset(17,17),UDim2.fromOffset(3,3),ink,9)
	local itemTemplate=button(root,"NAChatSettingItemTemplate","",UDim2.new(1,-14,0,44),nil,surface);itemTemplate.Visible=false
	text(itemTemplate,"Caption","Item",UDim2.new(1,-23,0,23),UDim2.fromOffset(10,2),fontBold,13)
	text(itemTemplate,"Detail","Detail",UDim2.new(1,-23,0,17),UDim2.fromOffset(10,24),fontMed,11,muted)
	local profile=frame(root,"NAChatServerProfileTemplate",UDim2.new(1,-14,0,115),nil,Color3.fromRGB(35,41,54),8);profile.Visible=false
	local banner=frame(profile,"Banner",UDim2.new(1,0,0,42),nil,Color3.fromRGB(76,62,125),8)
	local badge=frame(profile,"ProfileIcon",UDim2.fromOffset(48,48),UDim2.fromOffset(12,27),surface,11);icon(badge,"Icon","users",UDim2.fromScale(1,1))
	text(profile,"ServerName","Server",UDim2.new(1,-83,0,27),UDim2.fromOffset(72,47),fontBold,16)
	text(profile,"MemberCount","Members",UDim2.new(1,-83,0,18),UDim2.fromOffset(72,73),fontMed,11,muted)
	do
		local function portrait(parent,x,y,size)
			local img=Instance.new("ImageLabel",parent)
			img.Name="Avatar";img.Size=UDim2.fromOffset(size,size);img.Position=UDim2.fromOffset(x,y)
			img.BackgroundColor3=Color3.fromRGB(54,58,77);img.BorderSizePixel=0
			Instance.new("UICorner",img).CornerRadius=UDim.new(1,0)
			return img
		end
		local utilityOverlay=frame(root,"ChatUtilityOverlay",UDim2.fromScale(1,1));utilityOverlay.Visible=false
		local utilityDismiss=button(utilityOverlay,"Dismiss","",UDim2.fromScale(1,1),nil,Color3.new());utilityDismiss.BackgroundTransparency=.45
		local utilityCard=frame(utilityOverlay,"Card",UDim2.new(1,-18,1,-18),UDim2.fromScale(.5,.5),Color3.fromRGB(30,33,45),10)
		utilityCard.AnchorPoint=Vector2.new(.5,.5)
		local utilityBounds=Instance.new("UISizeConstraint",utilityCard);utilityBounds.MaxSize=Vector2.new(400,470)
		text(utilityCard,"Title","Chat tools",UDim2.new(1,-58,0,35),UDim2.fromOffset(12,6),fontBold,16)
		button(utilityCard,"Close","X",UDim2.fromOffset(32,32),UDim2.new(1,-39,0,8),surface)
		local utilityList=Instance.new("ScrollingFrame",utilityCard);utilityList.Name="List";utilityList.Size=UDim2.new(1,-14,1,-54);utilityList.Position=UDim2.fromOffset(7,48);utilityList.BackgroundTransparency=1;utilityList.BorderSizePixel=0;utilityList.ScrollBarThickness=3;utilityList.CanvasSize=UDim2.new();utilityList.AutomaticCanvasSize=Enum.AutomaticSize.Y;utilityList.ScrollingDirection=Enum.ScrollingDirection.Y
		local utilityLayout=Instance.new("UIListLayout",utilityList);utilityLayout.SortOrder=Enum.SortOrder.LayoutOrder;utilityLayout.Padding=UDim.new(0,5)
		local overlay=frame(root,"ProfileOverlay",UDim2.fromScale(1,1))
		overlay.Visible=false;overlay.ZIndex=95
		local dismiss=button(overlay,"Dismiss","",UDim2.fromScale(1,1),nil,Color3.new())
		dismiss.BackgroundTransparency=.45;dismiss.AutoButtonColor=false
		local card=Instance.new("ScrollingFrame",overlay)
		card.Name="Card";card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.5)
		card.BorderSizePixel=0;card.ScrollBarThickness=3;card.BackgroundColor3=Color3.fromRGB(30,33,45)
		card.ScrollingDirection=Enum.ScrollingDirection.Y;card.ZIndex=96
		Instance.new("UICorner",card).CornerRadius=UDim.new(0,10)
		Instance.new("UISizeConstraint",card).Name="Bounds"
		frame(card,"Stripe",UDim2.new(1,0,0,6),nil,primary,2)
		portrait(card,14,22,58)
		text(card,"Display","",UDim2.new(1,-123,0,24),UDim2.fromOffset(84,17),fontBold,17)
		text(card,"Handle","",UDim2.new(1,-97,0,19),UDim2.fromOffset(84,42),fontMed,13,muted)
		text(card,"Status","",UDim2.new(1,-97,0,20),UDim2.fromOffset(84,63),fontMed,12,muted)
		text(card,"Roles","",UDim2.new(1,-28,0,26),UDim2.fromOffset(14,90),fontBold,13)
		button(card,"Close","×",UDim2.fromOffset(32,32),UDim2.new(1,-38,0,11),surface).TextSize=21
		for _,v in {{"Message","Send message",126,primary},{"Manage","Roles and moderation",168,surface},{"Label","Executor unavailable",126,surface},{"Share","Sharing on / Turn off",168,primary},{"Alerts","Alerts",285,surface}} do
			button(card,v[1],v[2],UDim2.new(1,-28,0,36),UDim2.fromOffset(14,v[3]),v[4]).TextSize=14
		end
		button(card,"ProfileTools","Edit profile / privacy",UDim2.new(1,-28,0,36),UDim2.fromOffset(14,329),surface).TextSize=14
		local note=text(card,"Note","Your reported executor is shared by default while connected. Turn off anytime. Not verified.",UDim2.new(1,-28,0,65),UDim2.fromOffset(14,211),fontMed,12,muted)
		note.TextWrapped=true;note.TextTruncate=Enum.TextTruncate.None
		list.Size=UDim2.new(1,-12,1,-187)
		local mine=button(sidebar,"MyProfile","",UDim2.new(1,-12,0,40),UDim2.new(0,6,1,-87),Color3.fromRGB(35,38,53))
		portrait(mine,5,5,30)
		text(mine,"Handle","",UDim2.new(1,-46,0,19),UDim2.fromOffset(41,2),fontBold,12)
		text(mine,"Hint","Profile & privacy",UDim2.new(1,-46,0,16),UDim2.fromOffset(41,20),fontMed,11,muted)
		drawer.Title.Size=UDim2.new(1,-46,0,30)
		button(drawer,"Close","×",UDim2.fromOffset(30,30),UDim2.new(1,-34,0,4),surface).TextSize=19
		input(drawer,"Search","Find name or role",UDim2.new(1,-14,0,31),UDim2.fromOffset(7,39))
		drawerList.Position=UDim2.fromOffset(7,76);drawerList.Size=UDim2.new(1,-14,1,-82)
		frame(memberTile,"Dot",UDim2.fromOffset(10,10),UDim2.fromOffset(26,27),muted,6)
		local pip=frame(serverTemplate,"Unread",UDim2.fromOffset(5,18),UDim2.new(0,0,.5,-9),Color3.fromRGB(199,180,255),3)
		pip.Visible=false
		pip:Clone().Parent=rail.DirectMessages
		button(G2L["nachat_settings"],"Privacy","My profile and privacy",UDim2.new(1,-20,0,34),UDim2.fromOffset(10,234),primary)
		G2L["nachat_appearance"].Position=UDim2.fromOffset(0,276)
	end

end;

do
	local win = G2L["command_keybinds_frame"]
	local body = G2L["command_keybinds_container"]
	win.Size = UDim2.fromOffset(850,540)
	body:SetAttribute("NAMappingEditor",true)
	local ink = Color3.fromRGB(20,24,32)
	local paneColor = Color3.fromRGB(28,34,45)
	local field = Color3.fromRGB(40,47,61)
	local primary = Color3.fromRGB(87,74,148)
	local paper = Color3.fromRGB(237,241,249)
	local muted = Color3.fromRGB(167,178,197)
	local red = Color3.fromRGB(116,56,66)
	local function frame(parent,name,pos,size,color,alpha)
		local f=Instance.new("Frame",parent)
		f.Name=name f.Position=pos f.Size=size f.BackgroundColor3=color or paneColor f.BackgroundTransparency=alpha or 0 f.BorderSizePixel=0
		local c=Instance.new("UICorner",f) c.CornerRadius=UDim.new(0,7)
		return f
	end
	local function text(parent,name,value,pos,size,sz,color,bold)
		local t=Instance.new("TextLabel",parent)
		t.Name=name t.Position=pos t.Size=size t.Text=value t.TextSize=sz or 13 t.TextColor3=color or paper t.FontFace=bold and fontBold or fontMed
		t.BackgroundTransparency=1 t.BorderSizePixel=0 t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
		t.Active=false t.Selectable=false
		return t
	end
	local function box(parent,name,hint,pos,size)
		local t=Instance.new("TextBox",parent)
		t.Name=name t.Position=pos t.Size=size t.Text="" t.PlaceholderText=hint t.TextSize=14 t.TextColor3=paper t.PlaceholderColor3=muted t.FontFace=fontMed
		t.BackgroundColor3=ink t.BackgroundTransparency=.11 t.BorderSizePixel=0 t.ClearTextOnFocus=false t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
		local c=Instance.new("UICorner",t) c.CornerRadius=UDim.new(0,5)
		local st=Instance.new("UIStroke",t) st.Color=Color3.fromRGB(114,125,146) st.Transparency=.65 st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		local p=Instance.new("UIPadding",t) p.PaddingLeft=UDim.new(0,9) p.PaddingRight=UDim.new(0,9)
		return t
	end
	local function button(parent,name,value,pos,size,color)
		local b=Instance.new("TextButton",parent)
		b.Name=name b.Position=pos b.Size=size b.Text=value b.TextSize=13 b.FontFace=fontBold b.TextColor3=paper b.BackgroundColor3=color or field b.BackgroundTransparency=.1
		b.BorderSizePixel=0 b.TextTruncate=Enum.TextTruncate.AtEnd b.AutoButtonColor=true
		local c=Instance.new("UICorner",b) c.CornerRadius=UDim.new(0,5)
		return b
	end
	local left=frame(body,"MappingList",UDim2.fromOffset(0,0),UDim2.new(.44,-5,1,0),paneColor,.25)
	local right=frame(body,"MappingEditor",UDim2.new(.44,5,0,0),UDim2.new(.56,-5,1,0),paneColor,.25)
	text(left,"Heading","Mappings",UDim2.fromOffset(10,6),UDim2.new(1,-110,0,23),17,paper,true)
	text(left,"Count","0 mappings",UDim2.fromOffset(11,29),UDim2.new(1,-100,0,15),11,muted,false)
	button(left,"NewBtn","+ New",UDim2.new(1,-83,0,10),UDim2.fromOffset(73,32),primary)
	box(left,"Search","Search mappings",UDim2.fromOffset(10,52),UDim2.new(1,-20,0,34))
	local list=Instance.new("ScrollingFrame",left)
	list.Name="List" list.Position=UDim2.fromOffset(6,94) list.Size=UDim2.new(1,-12,1,-100)
	list.BackgroundTransparency=1 list.BorderSizePixel=0 list.ScrollBarThickness=0 list.ScrollBarImageTransparency=1 list.ScrollingDirection=Enum.ScrollingDirection.Y list.CanvasSize=UDim2.new()
	local layout=Instance.new("UIListLayout",list) layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Padding=UDim.new(0,5) layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
	local empty=text(left,"Empty","No matching mappings",UDim2.fromOffset(10,100),UDim2.new(1,-20,0,40),13,muted,false) empty.Visible=false
	text(right,"Heading","New mapping",UDim2.fromOffset(12,8),UDim2.new(1,-24,0,26),17,paper,true)
	local back=button(right,"Back", "< Back",UDim2.fromOffset(10,9),UDim2.fromOffset(76,28),field) back.Visible=false
	local edit=Instance.new("ScrollingFrame",right)
	edit.Name="EditorScroll" edit.Position=UDim2.fromOffset(7,44) edit.Size=UDim2.new(1,-14,1,-101) edit.BackgroundTransparency=1 edit.BorderSizePixel=0
	edit.CanvasSize=UDim2.fromOffset(0,320) edit.ScrollBarThickness=3 edit.ScrollBarImageColor3=muted edit.ScrollingDirection=Enum.ScrollingDirection.Y
	text(edit,"KeyLabel","Shortcut",UDim2.fromOffset(5,2),UDim2.new(1,-10,0,18),13,paper,true)
	local key=box(edit,"KeyBox","Choose a key or combo",UDim2.fromOffset(5,24),UDim2.new(1,-113,0,34)) key.TextEditable=false
	button(edit,"SetKeyBtn","Capture",UDim2.new(1,-104,0,24),UDim2.fromOffset(99,34),field)
	text(edit,"CommandLabel","Command",UDim2.fromOffset(5,69),UDim2.new(1,-10,0,18),13,paper,true)
	box(edit,"CmdBox","Command name",UDim2.fromOffset(5,91),UDim2.new(1,-10,0,34))
	text(edit,"ArgsLabel","Arguments",UDim2.fromOffset(5,135),UDim2.new(1,-10,0,18),13,paper,true)
	box(edit,"ArgsBox","Optional arguments",UDim2.fromOffset(5,157),UDim2.new(1,-10,0,34))
	text(edit,"ModeLabel","Activation",UDim2.fromOffset(5,202),UDim2.new(1,-10,0,18),13,paper,true)
	button(edit,"PressBtn","Press once",UDim2.fromOffset(5,224),UDim2.new(1/3,-7,0,32),primary)
	button(edit,"ToggleBtn","Toggle",UDim2.new(1/3,3,0,224),UDim2.new(1/3,-7,0,32))
	button(edit,"SpamBtn","Repeat",UDim2.new(2/3,1,0,224),UDim2.new(1/3,-6,0,32))
	button(edit,"HoldBtn","Hold: Off",UDim2.fromOffset(5,264),UDim2.fromOffset(105,30))
	text(edit,"HoldHint","Run while the shortcut is held",UDim2.fromOffset(118,264),UDim2.new(1,-124,0,30),11,muted,false)
	local secondary=frame(edit,"ToggleFields",UDim2.fromOffset(5,306),UDim2.new(1,-10,0,138),paneColor,1)
	secondary.Visible=false
	text(secondary,"ToggleCommandLabel","Second command",UDim2.fromOffset(0,0),UDim2.new(1,0,0,18),13,paper,true)
	box(secondary,"ToggleCmdBox","Optional: command for the next press",UDim2.fromOffset(0,22),UDim2.new(1,0,0,34))
	text(secondary,"ToggleArgsLabel","Second command arguments",UDim2.fromOffset(0,67),UDim2.new(1,0,0,18),13,paper,true)
	box(secondary,"ToggleArgsBox","Optional arguments",UDim2.fromOffset(0,89),UDim2.new(1,0,0,34))
	local footer=frame(right,"Footer",UDim2.new(0,7,1,-51),UDim2.new(1,-14,0,44),ink,.35)
	local del=button(footer,"DelBtn","Delete",UDim2.fromOffset(5,6),UDim2.fromOffset(76,32),red) del.Visible=false
	button(footer,"SaveBtn","Add mapping",UDim2.new(1,-153,0,6),UDim2.fromOffset(148,32),primary)
	local row=frame(body,"MappingRowTemplate",UDim2.new(),UDim2.new(1,-4,0,58),field,.35)
	row.Visible=false
	local keycap=text(row,"Key","Key",UDim2.fromOffset(8,5),UDim2.new(1,-128,0,22),14,paper,true)
	keycap.BackgroundColor3=ink keycap.BackgroundTransparency=.3
	local kc=Instance.new("UICorner",keycap) kc.CornerRadius=UDim.new(0,4)
	local kp=Instance.new("UIPadding",keycap) kp.PaddingLeft=UDim.new(0,6)
	text(row,"Command","Command",UDim2.fromOffset(9,31),UDim2.new(1,-18,0,21),12,muted,false)
	text(row,"Mode","Press",UDim2.new(1,-116,0,5),UDim2.fromOffset(58,22),11,muted,false)
	local select=button(row,"Select","",UDim2.fromOffset(0,0),UDim2.new(1,-60,1,0),field)
	select.BackgroundTransparency=1 select.ZIndex=4
	local enabled=button(row,"Enable","On",UDim2.new(1,-54,0,5),UDim2.fromOffset(48,24),field)
	enabled.ZIndex=5
	local remove=button(row,"Delete","Delete",UDim2.new(),UDim2.fromOffset(1,1),red)
	remove.Visible=false
end

do
	local win = G2L["plugins_frame"]
	local body = G2L["plugins_container"]
	win.Size = UDim2.fromOffset(715,510)
	body:SetAttribute("NAPluginsDesk",true)
	local panel=Color3.fromRGB(28,34,44)
	local field=Color3.fromRGB(40,47,61)
	local accent=Color3.fromRGB(85,71,146)
	local ink=Color3.fromRGB(20,25,33)
	local textColor=Color3.fromRGB(236,240,249)
	local muted=Color3.fromRGB(167,178,197)
	local function frame(parent,name,pos,size,color,alpha)
		local f=Instance.new("Frame",parent)
		f.Name=name f.Position=pos f.Size=size f.BackgroundColor3=color or panel f.BackgroundTransparency=alpha or .15 f.BorderSizePixel=0
		local c=Instance.new("UICorner",f) c.CornerRadius=UDim.new(0,6)
		return f
	end
	local function text(parent,name,content,pos,size,textSize,color,bold)
		local t=Instance.new("TextLabel",parent)
		t.Name=name t.Position=pos t.Size=size t.Text=content t.TextSize=textSize or 13 t.TextColor3=color or textColor t.FontFace=bold and fontBold or fontMed
		t.BackgroundTransparency=1 t.BorderSizePixel=0 t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
		t.Active=false t.Selectable=false
		return t
	end
	local function button(parent,name,content,pos,size,color)
		local t=Instance.new("TextButton",parent)
		t.Name=name t.Position=pos t.Size=size t.Text=content t.TextSize=13 t.TextColor3=textColor t.FontFace=fontBold
		t.BackgroundColor3=color or field t.BackgroundTransparency=.13 t.BorderSizePixel=0 t.AutoButtonColor=true
		t.TextTruncate=Enum.TextTruncate.AtEnd
		local c=Instance.new("UICorner",t) c.CornerRadius=UDim.new(0,6)
		return t
	end
	local function box(parent,name,pos,size)
		local b=Instance.new("TextBox",parent)
		b.Name=name b.Position=pos b.Size=size b.Text="" b.TextSize=14 b.TextColor3=textColor b.PlaceholderColor3=muted b.FontFace=fontMed
		b.BackgroundColor3=ink b.BackgroundTransparency=.1 b.BorderSizePixel=0 b.ClearTextOnFocus=false b.TextXAlignment=Enum.TextXAlignment.Left
		local c=Instance.new("UICorner",b) c.CornerRadius=UDim.new(0,5)
		local p=Instance.new("UIPadding",b) p.PaddingLeft=UDim.new(0,9) p.PaddingRight=UDim.new(0,9)
		local st=Instance.new("UIStroke",b) st.Color=Color3.fromRGB(99,113,137) st.Transparency=.65 st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		return b
	end
	local tabs=frame(body,"PluginTabs",UDim2.fromOffset(0,0),UDim2.new(1,0,0,44),panel,.5)
	for i,entry in {{"Installed","Installed"},{"Workspace","Workspace"},{"Controls","Controls"},{"Manager","Manager"}} do
		local b=button(tabs,entry[1],entry[2],UDim2.new((i-1)/4,3,0,2),UDim2.new(.25,-6,1,-4),i==1 and accent or field)
		b.BackgroundTransparency=i==1 and .18 or 1
	end
	local filter=G2L["plugins_filter"]
	filter.Position=UDim2.fromOffset(2,50)
	filter.Size=UDim2.new(1,-4,0,38)
	filter.PlaceholderText="Search installed plugins"
	filter.TextSize=14
	local info=text(body,"PluginSummary","Installed plugins",UDim2.fromOffset(7,94),UDim2.new(1,-14,0,18),12,muted,false)
	local list=G2L["plugins_list"]
	list.Position=UDim2.fromOffset(2,116)
	list.Size=UDim2.new(1,-4,1,-118)
	list.BackgroundTransparency=1
	list.ScrollBarThickness=0
	list.ScrollingDirection=Enum.ScrollingDirection.Y
	local empty=text(body,"PluginEmpty","No plugins match your search",UDim2.fromOffset(7,123),UDim2.new(1,-14,0,42),14,muted,false)
	empty.Visible=false
	local templates=Instance.new("Folder",win)
	templates.Name="PluginTemplates"
	local function row(name,height)
		local r=frame(templates,name,UDim2.new(),UDim2.new(1,-6,0,height),panel,.17); r.Visible=false r.ClipsDescendants=true
		return r
	end
	local heading=row("Heading",26); heading.BackgroundTransparency=1
	text(heading,"Title","",UDim2.fromOffset(8,0),UDim2.new(1,-16,1,0),14,muted,true)
	local explanation=row("Info",52); explanation.BackgroundTransparency=1
	local inf=text(explanation,"Label","",UDim2.fromOffset(10,4),UDim2.new(1,-20,1,-8),13,muted,false)
	inf.TextWrapped=true inf.TextTruncate=Enum.TextTruncate.None
	local action=row("Action",48)
	local act=text(action,"Label","",UDim2.fromOffset(12,4),UDim2.new(1,-128,1,-8),14,textColor,false); act.TextWrapped=true act.TextTruncate=Enum.TextTruncate.None
	button(action,"Action","Run",UDim2.new(1,-108,.5,-18),UDim2.fromOffset(100,36),field)
	local toggle=row("Toggle",48)
	local tl=text(toggle,"Label","",UDim2.fromOffset(12,4),UDim2.new(1,-112,1,-8),14,textColor,false); tl.TextWrapped=true tl.TextTruncate=Enum.TextTruncate.None
	button(toggle,"Toggle","Off",UDim2.new(1,-84,.5,-18),UDim2.fromOffset(76,36),field)
	local input=row("Input",54)
	local it=text(input,"Label","",UDim2.fromOffset(10,4),UDim2.new(.39,-14,1,-8),14,textColor,false); it.TextWrapped=true it.TextTruncate=Enum.TextTruncate.None
	box(input,"Input",UDim2.new(.39,2,.5,-18),UDim2.new(.61,-91,0,36))
	button(input,"Apply","Apply",UDim2.new(1,-82,.5,-18),UDim2.fromOffset(74,36),accent)
	local installed=row("Installed",104)
	text(installed,"Title","Plugin",UDim2.fromOffset(11,7),UDim2.new(1,-117,0,22),16,textColor,true)
	text(installed,"Meta","",UDim2.fromOffset(12,31),UDim2.new(1,-124,0,17),12,muted,false)
	text(installed,"Detail","",UDim2.fromOffset(12,54),UDim2.new(1,-24,0,18),12,muted,false)
	button(installed,"Toggle","Enabled",UDim2.new(1,-100,0,9),UDim2.fromOffset(90,36),field)
	button(installed,"Reload","Reload",UDim2.fromOffset(12,76),UDim2.fromOffset(87,24),field)
	button(installed,"Uninstall","Uninstall",UDim2.fromOffset(106,76),UDim2.fromOffset(100,24),field)
	local workspace=row("Workspace",76)
	text(workspace,"Title","Plugin",UDim2.fromOffset(12,8),UDim2.new(1,-126,0,22),16,textColor,true)
	text(workspace,"Detail","",UDim2.fromOffset(12,34),UDim2.new(1,-126,0,31),12,muted,false)
	button(workspace,"Install","Install",UDim2.new(1,-108,.5,-20),UDim2.fromOffset(100,40),accent)
end


do
	local window=G2L["1"].SubplaceViewer
	local bar,body=window.Topbar,window.Container
	local ink=Color3.fromRGB(238,240,247)
	local muted=Color3.fromRGB(170,178,195)
	local surface=Color3.fromRGB(33,38,51)
	local field=Color3.fromRGB(48,55,72)
	local accent=Color3.fromRGB(93,78,158)
	local function edge(o,r)
		Instance.new("UICorner",o).CornerRadius=UDim.new(0,r)
	end
	local function text(parent,name,caption,pos,size,pt,color,font)
		local t=Instance.new("TextLabel",parent)
		t.Name=name t.BackgroundTransparency=1 t.BorderSizePixel=0 t.Position=pos t.Size=size t.Text=caption t.TextSize=pt t.TextColor3=color t.FontFace=font t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
		return t
	end
	local function button(parent,name,caption,color)
		local b=Instance.new("TextButton",parent)
		b.Name=name b.Text=caption b.Size=UDim2.fromOffset(100,34) b.BorderSizePixel=0 b.BackgroundColor3=color b.BackgroundTransparency=.11 b.FontFace=fontMed b.TextSize=12 b.TextColor3=ink b.TextTruncate=Enum.TextTruncate.AtEnd
		edge(b,5)
		return b
	end
	bar.Refresh.Position=UDim2.new(1,-116,0,66) bar.Refresh.Size=UDim2.fromOffset(108,32)
	text(bar,"BrowseHint","Explore places in this universe",UDim2.fromOffset(10,48),UDim2.new(1,-130,0,33),12,muted,fontMed)
	body.Search.Position=UDim2.fromOffset(2,2) body.Search.Size=UDim2.new(.49,-6,0,38)
	body.Filter.Position=UDim2.new(.49,0,0,2) body.Filter.Size=UDim2.new(.17,-4,0,38)
	body.Sort.Position=UDim2.new(.66,0,0,2) body.Sort.Size=UDim2.new(.17,-4,0,38)
	body.Current.Position=UDim2.new(.83,0,0,2) body.Current.Size=UDim2.new(.17,-2,0,38)
	body.Status.Position=UDim2.fromOffset(5,46) body.Status.Size=UDim2.new(1,-10,0,22) body.Status.TextTruncate=Enum.TextTruncate.AtEnd
	body.List.Position=UDim2.fromOffset(2,74) body.List.Size=UDim2.new(1,-4,1,-76)
	body.List.Layout.Padding=UDim.new(0,8)
	local pad=Instance.new("UIPadding",body.Search) pad.PaddingLeft=UDim.new(0,10) pad.PaddingRight=UDim.new(0,8)
	local templates=Instance.new("Folder",window) templates.Name="PlaceTemplates"
	local row=Instance.new("Frame",templates) row.Name="Place" row.Visible=false row.BorderSizePixel=0 row.BackgroundColor3=surface row.BackgroundTransparency=.1 row.Size=UDim2.new(1,-4,0,132) edge(row,8)
	local icon=Instance.new("ImageLabel",row) icon.Name="Icon" icon.BackgroundColor3=field icon.BorderSizePixel=0 icon.Position=UDim2.fromOffset(10,10) icon.Size=UDim2.fromOffset(60,60) icon.ScaleType=Enum.ScaleType.Crop edge(icon,7)
	text(row,"PlaceTitle","Place",UDim2.fromOffset(82,9),UDim2.new(1,-143,0,23),16,ink,fontBold)
	text(row,"PlaceMeta","",UDim2.fromOffset(82,32),UDim2.new(1,-143,0,18),12,muted,fontMed)
	local access=text(row,"AccessStatus","",UDim2.fromOffset(82,51),UDim2.new(1,-143,0,36),11,muted,fontMed)
	access.TextWrapped=true access.TextTruncate=Enum.TextTruncate.None
	local fav=button(row,"Favorite","",field) fav.Position=UDim2.new(1,-48,0,10) fav.Size=UDim2.fromOffset(38,38) fav.TextSize=18
	local primary=Instance.new("Frame",row) primary.Name="Primary" primary.BackgroundTransparency=1 primary.Position=UDim2.fromOffset(10,90) primary.Size=UDim2.new(1,-20,0,34)
	for i,entry in {{"Join","Join",accent},{"Servers","Servers",field},{"Copy","Copy ID",field},{"More","More",field}} do
		local b=button(primary,entry[1],entry[2],entry[3]) b.Position=UDim2.new((i-1)/4,0,0,0) b.Size=UDim2.new(.25,-5,1,0)
	end
	local more=Instance.new("Frame",row) more.Name="MoreActions" more.BackgroundTransparency=1 more.Position=UDim2.fromOffset(10,132) more.Size=UDim2.new(1,-20,0,76)
	local grid=Instance.new("UIGridLayout",more) grid.CellPadding=UDim2.fromOffset(5,5) grid.CellSize=UDim2.new(.25,-4,0,32) grid.FillDirectionMaxCells=4 grid.SortOrder=Enum.SortOrder.LayoutOrder
	for i,entry in {{"Rejoin","Rejoin"},{"Advanced","Best Latency"},{"Smallest","Smallest"},{"Fullest","Fullest"},{"Oldest","Oldest"},{"Newest","Newest"},{"OldVersion","Old Version"}} do
		local b=button(more,entry[1],entry[2],field) b.LayoutOrder=i
	end
	more.Visible=false
end

return G2L["1"];
