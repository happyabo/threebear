




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local DDZTableResultView = class('DDZOneGameResultView', View)
local Manager = require("manager.function_manager")

function DDZTableResultView:initialize(...)
    View.initialize(self, "doudizhu/module/tableresult/doudizhu_tableresult.prefab", "DouDiZhu_TableResult", 1)
    self.buttonShare = GetComponentWithPath(self.root, "Bottom/ButtonShare", ComponentTypeName.Button)
    self.buttonBack = GetComponentWithPath(self.root, "Bottom/ButtonBack", ComponentTypeName.Button)
    self.winObj = GetComponentWithPath(self.root, "Center/top/win", ComponentTypeName.Transform).gameObject
    self.loseObj = GetComponentWithPath(self.root, "Center/top/lose", ComponentTypeName.Transform).gameObject
    self.infoText = GetComponentWithPath(self.root, "Center/top/info", ComponentTypeName.Text)
end

function DDZTableResultView:ShowPanel(data, myPlayer)

    local isWin = myPlayer.totalJiFen >= 0
    ModuleCache.ComponentUtil.SafeSetActive(self.winObj, isWin) 
    ModuleCache.ComponentUtil.SafeSetActive(self.loseObj, not isWin) 

    self.infoText.text = "房号：" .. data.roomId .. " 斗地主三人 " .. data.dateTime

    self:FindMaxWiner(data)

    for i = 1, #data.userInfo > 3 and 3 or #data.userInfo do
        local playerUI = GetComponentWithPath(self.root, "Center/Players/Player" .. i, ComponentTypeName.Transform).gameObject
        self:ShowSinglePlayer(playerUI, data.userInfo[i])
    end

end


--最大赢家
function DDZTableResultView:FindMaxWiner(data )
    self.maxScore = -1
    for i = 1, #data.userInfo do
        if data.userInfo[i].totalJiFen >= self.maxScore then
            self.maxScore = data.userInfo[i].totalJiFen
        end
    end
end

--显示单个玩家信息
function DDZTableResultView:ShowSinglePlayer(obj, player)
    local winBk = GetComponentWithPath(obj, "winBk", ComponentTypeName.Transform).gameObject
    local loseBk = GetComponentWithPath(obj, "loseBk", ComponentTypeName.Transform).gameObject
    local nameText =  GetComponentWithPath(obj, "Role/name", ComponentTypeName.Text)
    local idText =  GetComponentWithPath(obj, "Role/id", ComponentTypeName.Text)
    local maxWinFlag = GetComponentWithPath(obj, "Role/winFlag", ComponentTypeName.Transform).gameObject
    local roomMasterFlag = GetComponentWithPath(obj, "Role/roomMaster", ComponentTypeName.Transform).gameObject
    local totalScoreText =  GetComponentWithPath(obj, "TotalScore", ComponentTypeName.Text)
    local maxJiFenTitle = GetComponentWithPath(obj, "maxJiFen/title", ComponentTypeName.Text)
    local maxJiFenValue = GetComponentWithPath(obj, "maxJiFen/value", ComponentTypeName.Text)
    local zhaDanTitle = GetComponentWithPath(obj, "zhaDanCount/title", ComponentTypeName.Text)
    local zhaDanValue = GetComponentWithPath(obj, "zhaDanCount/value", ComponentTypeName.Text)
    local ChunTianTitle = GetComponentWithPath(obj, "ChunTian/title", ComponentTypeName.Text)
    local ChunTianValue = GetComponentWithPath(obj, "ChunTian/value", ComponentTypeName.Text)
    local winCountTitle = GetComponentWithPath(obj, "winCount/title", ComponentTypeName.Text)
    local winCountValue = GetComponentWithPath(obj, "winCount/value", ComponentTypeName.Text)

    local isWin = player.totalJiFen >= 0
    ModuleCache.ComponentUtil.SafeSetActive(winBk, isWin) 
    ModuleCache.ComponentUtil.SafeSetActive(loseBk, not isWin)
    
    nameText.text = player.userName
    idText.text = "ID：".. player.userId

    ModuleCache.ComponentUtil.SafeSetActive(maxWinFlag, player.totalJiFen == self.maxScore)
    ModuleCache.ComponentUtil.SafeSetActive(roomMasterFlag, player.seatId == 1)

    if isWin == true then
        totalScoreText.text = string.format('<color=#FFFF37>总积分: %d</color>', player.totalJiFen)
        maxJiFenTitle.text = string.format('<color=#FFFF37>%s</color>',  maxJiFenTitle.text)
        zhaDanTitle.text = string.format('<color=#FFFF37>%s</color>',  zhaDanTitle.text)
        ChunTianTitle.text = string.format('<color=#FFFF37>%s</color>',  ChunTianTitle.text)
        winCountTitle.text = string.format('<color=#FFFF37>%s</color>',  winCountTitle.text)
    else
        totalScoreText.text = string.format('<color=#ffffff>总积分: %d</color>', player.totalJiFen)
        maxJiFenTitle.text = string.format('<color=#81B0C7>%s</color>',  maxJiFenTitle.text)
        zhaDanTitle.text = string.format('<color=#81B0C7>%s</color>',  zhaDanTitle.text)
        ChunTianTitle.text = string.format('<color=#81B0C7>%s</color>',  ChunTianTitle.text)
        winCountTitle.text = string.format('<color=#81B0C7>%s</color>',  winCountTitle.text)
    end

    maxJiFenValue.text = player.maxJiFen .. "分"
    zhaDanValue.text = player.bombCount .. "次"
    ChunTianValue.text = "木有数据"
    winCountValue.text = player.winCount .. "胜" .. player.failCount .. "负"
end


return  DDZTableResultView