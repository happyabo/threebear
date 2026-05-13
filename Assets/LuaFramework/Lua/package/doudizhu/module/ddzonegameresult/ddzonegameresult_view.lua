




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local DDZOneGameResultView = class('DDZOneGameResultView', View)

function DDZOneGameResultView:initialize(...)
    View.initialize(self, "doudizhu/module/onegameresult/doudizhu_onegameresult.prefab", "DouDiZhu_OneGameResult", 1)
    self.buttonShare = GetComponentWithPath(self.root, "Bottom/BtnShare", ComponentTypeName.Button)
    self.buttonReady = GetComponentWithPath(self.root, "Bottom/BtnReady", ComponentTypeName.Button)
    self.buttonResult = GetComponentWithPath(self.root, "Bottom/BtnResult", ComponentTypeName.Button)
    self.goWin = GetComponentWithPath(self.root, "Center/Frame/Win", ComponentTypeName.Transform).gameObject
    self.goLose = GetComponentWithPath(self.root, "Center/Frame/Lose", ComponentTypeName.Transform).gameObject
    self.goWin1 = GetComponentWithPath(self.root, "Center/top/winbk", ComponentTypeName.Transform).gameObject
    self.goLose1 = GetComponentWithPath(self.root, "Center/top/losebk", ComponentTypeName.Transform).gameObject
    self.nonMinObj = GetComponentWithPath(self.root, "Center/top/nonming", ComponentTypeName.Transform).gameObject
    self.diZhuObj = GetComponentWithPath(self.root, "Center/top/dizhuflag", ComponentTypeName.Transform).gameObject
    self.roundInfoText = GetComponentWithPath(self.root, "Bottom/roundInfo", ComponentTypeName.Text)
    self.diFenText = GetComponentWithPath(self.root, "Center/top/difeng", ComponentTypeName.Text)
    self.beiShuText = GetComponentWithPath(self.root, "Center/top/beiShu/value", ComponentTypeName.Text)

    --地主和农民玩家的背景
    self.diZhuWinObj = GetComponentWithPath(self.root, "Center/player/diZhuPart/winBk", ComponentTypeName.Transform).gameObject
    self.diZhuLoseObj = GetComponentWithPath(self.root, "Center/player/diZhuPart/loseBk", ComponentTypeName.Transform).gameObject
    self.noMingWinObj = GetComponentWithPath(self.root, "Center/player/nonMingPart/winBk", ComponentTypeName.Transform).gameObject
    self.noMingLoseObj = GetComponentWithPath(self.root, "Center/player/nonMingPart/loseBk", ComponentTypeName.Transform).gameObject

    --multipleStr = string.format('<color=#fff047>%d</color>', player.multiple)
end

function DDZOneGameResultView:ShowPanel(data, myPlayer)

    self.roundInfoText.text = "第 " .. data.round .. "/" .. data.totalRound .. " 局"
    self.diFenText.text = "底分：" .. data.diFen
    self.beiShuText.text = myPlayer.beiShu .. "倍"
 
    if myPlayer == nil then
        print("数据错误")
        return
    end

    self:ShowDiZhuOrNonMing(myPlayer)
    self:ShowWinOrLose(myPlayer)
    self:ShowPlayerInfo(data)

    if data.isDaJieSuan ~= nil and data.isDaJieSuan == true then
        ModuleCache.ComponentUtil.SafeSetActive(self.buttonReady.gameObject, false) 
        ModuleCache.ComponentUtil.SafeSetActive(self.buttonResult.gameObject, true) 
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.buttonReady.gameObject, true) 
        ModuleCache.ComponentUtil.SafeSetActive(self.buttonResult.gameObject, false) 
    end
end

--显示玩家信息
function DDZOneGameResultView:ShowPlayerInfo(data)
    --显示地主
    local diZhuPlayer = self:GetDiZhu(data)
    if diZhuPlayer ~= nil then
        local diZhuObj =  GetComponentWithPath(self.root, "Center/player/diZhuPart/1", ComponentTypeName.Transform).gameObject
        self:ShowSinglePlayer(diZhuObj, diZhuPlayer)
    end

    --显示农民
    local nonMingList = self:GetNonMinList(data)
    for i = 1, #nonMingList > 2 and 2 or #nonMingList do
        local nonMingObj =  GetComponentWithPath(self.root, "Center/player/nonMingPart/" .. i, ComponentTypeName.Transform).gameObject
        self:ShowSinglePlayer(nonMingObj, nonMingList[i])
    end

    local diZhuParent =  GetComponentWithPath(self.root, "Center/player/diZhuPart", ComponentTypeName.Transform)
    local nonMinParent = GetComponentWithPath(self.root, "Center/player/nonMingPart", ComponentTypeName.Transform)

    if self.isDiZhu == true then
        diZhuParent.localPosition = Vector3.New(0, -23, 0)
        nonMinParent.localPosition = Vector3.New(0, -188, 0)
    else
        diZhuParent.localPosition = Vector3.New(0, -226, 0)
        nonMinParent.localPosition = Vector3.New(0, -62, 0)
    end

end

--显示玩家信息
function DDZOneGameResultView:ShowSinglePlayer(obj, player)
    local nameText = GetComponentWithPath(obj, "name", ComponentTypeName.Text)
    local scoreText = GetComponentWithPath(obj, "score", ComponentTypeName.Text)    

     if player.jiFen > 0 then
        nameText.text = string.format('<color=#ffd800>%s</color>', player.userName)
        scoreText.text = string.format('<color=#ffd800>%d</color>', player.jiFen)
    else
        nameText.text = string.format('<color=#ffffff>%s</color>', player.userName)
        scoreText.text = string.format('<color=#ffffff>%d</color>', player.jiFen)
    end

end

--得到地主
function DDZOneGameResultView:GetDiZhu(data)
    for i = 1, #data.userInfo do
		if data.userInfo[i].isDiZhu ~= nil and data.userInfo[i].isDiZhu == true then
			return data.userInfo[i]
		end
	end
end

--得到农民
function DDZOneGameResultView:GetNonMinList(data)
    local nonMing = {}
    for i = 1, #data.userInfo do
		if data.userInfo[i].isDiZhu == nil or data.userInfo[i].isDiZhu == false then
			table.insert( nonMing, data.userInfo[i] )
		end
    end
    return nonMing
end

--显示地主或者农民的信息
function DDZOneGameResultView:ShowDiZhuOrNonMing(myPlayer)
    if myPlayer.isDiZhu ~= nil and myPlayer.isDiZhu == true then
        ModuleCache.ComponentUtil.SafeSetActive( self.diZhuObj, true) 
        ModuleCache.ComponentUtil.SafeSetActive( self.nonMinObj , false)  
        self.isDiZhu = true
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.diZhuObj, false) 
        ModuleCache.ComponentUtil.SafeSetActive(self.nonMinObj, true) 
        self.isDiZhu = false
    end

end

--显示输赢
function DDZOneGameResultView:ShowWinOrLose( myPlayer)
    if myPlayer.jiFen > 0  then
        self.isWinner = true
    else
        self.isWinner = false
    end

    ModuleCache.ComponentUtil.SafeSetActive(self.goWin, self.isWinner) 
    ModuleCache.ComponentUtil.SafeSetActive( self.goLose , not self.isWinner)
    ModuleCache.ComponentUtil.SafeSetActive(self.goWin1, self.isWinner) 
    ModuleCache.ComponentUtil.SafeSetActive( self.goLose1 , not self.isWinner)
    ModuleCache.ComponentUtil.SafeSetActive(self.diZhuWinObj, self.isWinner) 
    ModuleCache.ComponentUtil.SafeSetActive(self.diZhuLoseObj, not self.isWinner) 
    ModuleCache.ComponentUtil.SafeSetActive(self.noMingWinObj, self.isWinner) 
    ModuleCache.ComponentUtil.SafeSetActive(self.noMingLoseObj, not self.isWinner) 
end

return  DDZOneGameResultView