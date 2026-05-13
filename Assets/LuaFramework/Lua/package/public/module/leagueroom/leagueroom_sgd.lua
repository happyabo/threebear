local class = require("lib.middleclass")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class SGDCreateRoom : View
local SGDCreateRoom = class("SGDCreateRoom")
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local stringutil = require("util.string_util")

-- 初始化
function SGDCreateRoom:Init()
    if self.inited then
        return
    end

    -- 从ab包中加载资源 只加载一次   
    local module = ModuleCache.ModuleManager.get_module("public", "leagueroom")
    self.module = module
    local objRoot = ModuleCache.ViewUtil.InitGameObject("public/module/leagueroom/sgd.prefab", "SGD",
                        self.module.view.BG)
    -- 位置得重置下
    local rTran = objRoot.transform:GetComponent("RectTransform")
    rTran.anchoredPosition = UnityEngine.Vector2(99.2, 13.2)
    rTran.anchorMax = UnityEngine.Vector2(0.5, 0.5) -- 设置中心锚点
    rTran.anchorMin = UnityEngine.Vector2(0.5, 0.5)
    rTran.sizeDelta = UnityEngine.Vector2(968.6, 467.4)
    rTran.transform:SetSiblingIndex(8)

    self.root = objRoot

    self.gameid = Game_Data.GameID.SGD
    -- self.subGameId = 2000001
    -- 人数
    self.SGDPlayerCountToggle = {}
    self.SGDPlayerCount = {4, 8, 10}
    for i = 1, 3 do
        self.SGDPlayerCountToggle[i] = GetComponentWithPath(self.root,
                                           string.format("ScrollRect/V/C/RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 桌子数量
    self.SGDDeskCountToggle = {}
    self.SGDDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.SGDDeskCountToggle[i] = GetComponentWithPath(self.root,
                                         string.format("ScrollRect/V/C/deskNum/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 局数
    self.SGDMaxCountToggle = {}
    self.SGDMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.SGDMaxCountToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/JuShu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end

    -- 发牌设定
    self.SGDFapaiToggle = {}
    for i = 1, 3 do
        self.SGDFapaiToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/fapai/Toggle_%d", i),
                                     ComponentTypeName.Toggle)
    end

    -- 加分设置
    self.SGDJiafenToggle = GetComponentWithPath(self.root, "ScrollRect/V/C/jiafen/Toggle_1", ComponentTypeName.Toggle)

    -- 语音设置
    self.SGDVoiceToggle = GetComponentWithPath(self.root, "ScrollRect/V/C/Yuyin/Toggle_1", ComponentTypeName.Toggle)

    self.SGDZuidiInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/input/zuidi/shuru/input",
                                  ComponentTypeName.InputField) -- 最低下注
    self.SGDFengdingInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/input/fengding/shuru/input",
                                     ComponentTypeName.InputField) -- 下注封顶
    self.SGDJoinFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/input/zhunru/shuru/input",
                                    ComponentTypeName.InputField) -- 牌桌进入分
    self.SGDOutFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/input/tichu/shuru/input",
                                   ComponentTypeName.InputField) -- 踢出

    self.SGDOutFenInputField.onEndEdit:RemoveAllListeners() -- 踢出分事件
    self.SGDOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_SGDOutScoreChange(value)
        Util.SetFieldInputWrap(self.SGDOutFenInputField)
    end)

    self.SGDJoinFenInputField.onEndEdit:RemoveAllListeners() -- 准入分变动事件
    self.SGDJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_SGDJoinScoreChange(value)
        Util.SetFieldInputWrap(self.SGDOutFenInputField)
        Util.SetFieldInputWrap(self.SGDJoinFenInputField)
    end)

    self.SGDZuidiInputField.onEndEdit:RemoveAllListeners() -- 最低下注事件
    self.SGDZuidiInputField.onEndEdit:AddListener(function(value)
        self:On_SGDBetChange(value)
        Util.SetFieldInputWrap(self.SGDZuidiInputField)
    end)


    self.SGDFengdingInputField.onEndEdit:RemoveAllListeners() -- 封顶出分事件
    self.SGDFengdingInputField.onEndEdit:AddListener(function(value)
        self:On_SGDFengdingScoreChange(value)
        Util.SetFieldInputWrap(self.SGDFengdingInputField)
    end)


    -- 子游戏类型
    self.SGDChildGameList = {}
    self.SGDChildGameTypeParent = GetComponentWithPath(self.root, "childGameType", ComponentTypeName.Transform)
    self.SGDChildGameItem =
        GetComponentWithPath(self.root, "childGameType/Item", ComponentTypeName.Transform).gameObject
    self.childGameTileImage = GetComponentWithPath(self.root, "TypeTitle", ComponentTypeName.Image)

    self.inited = true
end

-- 显示
function SGDCreateRoom:Show(data)
    if self.inited == nil or not self.inited then
        self:Init()
        self:InitSGDChildGame(data)
    end

    self.root:SetActive(true)
end

-- 隐藏
function SGDCreateRoom:Hide()
    if self.inited and self.root then
        self.root:SetActive(false)
    end
end

function SGDCreateRoom:InitSGDChildGame(modelData)
    self:HideSGDChildGame()
    self.SGDChildList = modelData.GetChildList(Game_Data.GameID.SGD)
    if self.SGDChildList then
        for i = 1, #self.SGDChildList do
            local item = self.SGDChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.SGDChildGameItem,
                           self.SGDChildGameTypeParent.gameObject)
                self.SGDChildGameList[i] = item
            end
            item.name = tostring(self.SGDChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.SGDChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.SGDChildList[i].status == 0)
        end
        if self.subGameId then
            self:ShowSGDChildGameIconv(self.subGameId)
        else
            self:ShowSGDChildGameIcon(self.SGDChildList[1].subgameid)
        end
    end
end

function SGDCreateRoom:ShowSGDChildGameIcon(childGameType)
    self.subGameId = childGameType
    for i = 1, #self.SGDChildGameList do
        local showObj =
            GetComponentWithPath(self.SGDChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.SGDChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.SGDChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.SGDChildIndex = i
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end
    self.module.view:SetRoomScore(Game_Data.GameID.SGD)

    -- 重置底分
    -- local value = self.SGDDiFenInputField.text
    -- self:On_SGDDifenChange(value)
end

function SGDCreateRoom:HideSGDChildGame()
    for i = 1, #self.SGDChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.SGDChildGameList[i], false)
    end
end

-- 获取规则
function SGDCreateRoom:GetRuleDes()
    local rule = {}
    rule.maxinning = self:GetSGDMaxCount()
    rule.autostartplayer = self:GetAutoStartCount()
    rule.gametype = Game_Data.GameID.SGD
    rule.maxnum = self:GetSGDPlayerCount()
    rule.playingmethod = self:GetSGDPlayingMethod()
    rule.basechip = 1
    rule.potchip = tonumber(self.SGDFengdingInputField.text)
    rule.inchip = tonumber(self.SGDJoinFenInputField.text)
    rule.outchip = tonumber(self.SGDOutFenInputField.text)
    rule.chashui = tonumber(self.module.view.chaShuiTxt.text)
    rule.betchip = tonumber(self.SGDZuidiInputField.text)
    rule.voicesetting = self.SGDVoiceToggle.isOn and 0 or 1

    return rule
end

-- 斗牛底分改变
-- value -底分值
function SGDCreateRoom:On_SGDDifenChange(value)

    self.module.view:SetRoomScore(Game_Data.GameID.SGD)

    if stringutil.IsNullOrEmpty(value) or true then
        return
    end

end

-- 斗牛准入分改动
function SGDCreateRoom:On_SGDJoinScoreChange(value)

    value = tonumber(value)
    if value==nil then
        self:SetRoomScore(Game_Data.GameID.SGD)
        return
    end
    local zuidi, fengding,zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.SGD)

    if value and zhunru then
        if value < zhunru then
            self.SGDJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end
end

-- 斗牛踢出分改动
function SGDCreateRoom:On_SGDOutScoreChange(value)

    value = tonumber(value)
    if value==nil then
        self:SetRoomScore(Game_Data.GameID.SGD)
        return
    end
    local zuidi, fengding,zhunru, tichu  = self.module.view:GetRoomScore(Game_Data.GameID.SGD)

    if value and tichu then
        if value < tichu then
            self.SGDOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

end

-- 最低下注
function SGDCreateRoom:On_SGDBetChange(value)

    self.module.view:SetRoomScore(Game_Data.GameID.SGD)
end


function SGDCreateRoom:On_SGDFengdingScoreChange(value)

    value = tonumber(value)
    if value==nil then
        self:SetRoomScore(Game_Data.GameID.SGD)
        return
    end
    local zuidi, fengding,zhunru, tichu  = self.module.view:GetRoomScore(Game_Data.GameID.SGD)

    if value and fengding then
        if value < fengding then
            self.SGDFengdingInputField.text = fengding
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

end




function SGDCreateRoom:ShowDounNiuFanBeiRule(b)
    if b then
        self.SGDSpecialTileText[1].text = "五花牛(12倍)"
        self.SGDSpecialTileText[2].text = "炸弹牛(14倍)"
        self.SGDSpecialTileText[3].text = "五小牛(16倍)"
        self.SGDSpecialTileText[4].text = "顺子牛(12倍)"
        self.SGDSpecialTileText[5].text = "同花牛(12倍)"
        self.SGDSpecialTileText[6].text = "葫芦牛(12倍)"
        self.SGDSpecialTileText[7].text = "同花顺(16倍)"
        self.SGDDiFenInputField.text = 2000
    else
        self.SGDSpecialTileText[1].text = "五花牛(5倍)"
        self.SGDSpecialTileText[2].text = "炸弹牛(6倍)"
        self.SGDSpecialTileText[3].text = "五小牛(8倍)"
        self.SGDSpecialTileText[4].text = "顺子牛(5倍)"
        self.SGDSpecialTileText[5].text = "同花牛(6倍)"
        self.SGDSpecialTileText[6].text = "葫芦牛(6倍)"
        self.SGDSpecialTileText[7].text = "同花顺(10倍)"
        self.SGDDiFenInputField.text = 1000
    end

    local value = self.SGDDiFenInputField.text
    self:On_SGDDifenChange(value)
end

function SGDCreateRoom:GetDeskCount()
    for i = 1, #self.SGDDeskCountToggle do
        if self.SGDDeskCountToggle[i].isOn then
            return self.SGDDeskCount[i]
        end
    end
    return 1
end

function SGDCreateRoom:GetSGDChildName()
    for i = 1, #self.SGDChildList do
        if self.SGDChildList[i].subgameid == self.subGameId then
            return self.SGDChildList[i].name
        end
    end
end

function SGDCreateRoom:GetSGDNiuNiuDes()
    local index = self:GetToggleKey(self.SGDFanBeiToggle)
    if index == 1 then
        return "牛4倍"
    elseif index == 2 then
        return "牛3倍"
    elseif index == 3 then
        return "点子牛"
    end
end

function SGDCreateRoom:GetDeskDes()

    local str = self.SGDChildList[self.SGDChildIndex].name .. "/" .. self.SGDZuidiInputField.text .. "~" ..
                    self.SGDFengdingInputField.text
    return str
end

-- 局数
function SGDCreateRoom:GetSGDMaxCount()
    local num = 0
    for i = 1, #self.SGDMaxCountToggle do
        if self.SGDMaxCountToggle[i].isOn then
            num = self.SGDMaxCount[i]
        end
    end
    return num
end

-- 几人开具
function SGDCreateRoom:GetAutoStartCount()
    local num = 2
    if self.SGDPlayerCountToggle[3].isOn then
        num = 3
    end
    return num
end

-- 明牌暗牌押注方式
function SGDCreateRoom:GetBetType()
    local num = 1
    if self.SGDBetTypeToggle[2].isOn then
        num = 2
    end
    return num
end

-- 人数
function SGDCreateRoom:GetSGDPlayerCount()
    for i = 1, #self.SGDPlayerCountToggle do
        if self.SGDPlayerCountToggle[i].isOn then
            return self.SGDPlayerCount[i]
        end
    end
    return 6
end

-- 得到当前表的Key
function SGDCreateRoom:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end

function SGDCreateRoom:GetSGDPlayingMethod()
    local playingmethod = ""

    playingmethod = playingmethod .. self:GetToggleKey(self.SGDFapaiToggle)

    local xifen = self.SGDJiafenToggle.isOn and 1 or 2

    playingmethod = playingmethod .. xifen

    return playingmethod
end

function SGDCreateRoom:GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
    if Togglearr == nil then
        return ""
    end
    local str = ""
    local size = #Togglearr
    for i = start_index + 1, size do
        if Togglearr[i].gameObject.activeSelf then
            str = str .. (Togglearr[i].isOn and "1" or "0")
        else
            str = str .. "0"
        end

        count = count - 1

        if count <= 0 then
            break
        end
    end

    return str
end

return SGDCreateRoom
