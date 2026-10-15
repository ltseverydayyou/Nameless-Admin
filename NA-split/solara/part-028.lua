flyVariables.uiSpeedBoxes = type(flyVariables.uiSpeedBoxes) == "table" and flyVariables.uiSpeedBoxes or {}

NAmanage._destroyMobileFlyUI=__NA_SPLIT_LAZY("part-028.lua", 140, 1320, 0, "NA-split/common/part-028.lua:3")

NAmanage._ensureMobileFlyUI=__NA_SPLIT_LAZY("part-028.lua", 1353, 7043, 0, "NA-split/common/part-028.lua:23")

local _modelESPPreviousSkipAutoSuffix = cmds._skipAutoSuffix
cmds._skipAutoSuffix = true

cmd.add({"modelesp","mesp"},{"modelesp {modelName}","Highlights matching models and keeps tracking future matches"},__NA_SPLIT_LAZY("part-028.lua", 7257, 9210, 0, "NA-split/common/part-028.lua:135"),true)

cmd.add({"modelespfind","mespfind","mfindesp","modelfindesp"},{"modelespfind {modelName}","Highlights models containing the name and keeps tracking future matches"},function(...)
	const rawInput = Concat({...}, " ")
	if rawInput == "" then return end
	NAmanage.ModelESP_AddRule(rawInput, "partial")
end,true)

cmd.add({"unmodelespfind","unmespfind","unmfindesp","unmodelfindesp"},{"unmodelespfind [modelName|All]","Stops partial-name model ESP tracking rules"},__NA_SPLIT_LAZY("part-028.lua", 9688, 10575, 0, "NA-split/common/part-028.lua:221"),true)

cmd.add({"unmodelesp","unmesp"},{"unmodelesp [modelName]","Stops a model ESP tracking rule or all rules"},__NA_SPLIT_LAZY("part-028.lua", 10692, 13060, 0, "NA-split/common/part-028.lua:244"),true)

cmds._skipAutoSuffix = _modelESPPreviousSkipAutoSuffix
