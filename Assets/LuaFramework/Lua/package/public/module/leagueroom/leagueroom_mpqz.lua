local class = require("lib.middleclass")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class MPQZCreateRoom : View
local MPQZCreateRoom = class("MPQZCreateRoom")
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local stringutil = require("util.string_util")

local gameIconAtlasPath = "public/module/leagueroom/public_leagueroom.atlas"


-- 初始化
function MPQZCreateRoom:Init()



    if self.inited then
        return
    end

    -- 从ab包中加载资源 只加载一次   
    local module = ModuleCache.ModuleManager.get_module("public", "leagueroom")
    self.module = module
    local objRoot = ModuleCache.ViewUtil.InitGameObject("public/module/leagueroom/mpqz.prefab", "MPQZ",
                        self.module.view.BG)
    -- 位置得重置下
    local rTran = objRoot.transform:GetComponent("RectTransform")
    rTran.anchoredPosition = UnityEngine.Vector2(99.2, 13.2)
    rTran.anchorMax = UnityEngine.Vector2(0.5, 0.5) -- 设置中心锚点
    rTran.anchorMin = UnityEngine.Vector2(0.5, 0.5)
    rTran.sizeDelta = UnityEngine.Vector2(968.6, 467.4)
    rTran.transform:SetSiblingIndex(8)

    self.root = objRoot

    self.gameid = Game_Data.GameID.MPQZ




   
    -- 人数
    self.MPQZPlayerCountRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/RenShu",
                                     ComponentTypeName.RectTransform)

    self.MPQZPlayerCountToggle = {}
    self.MPQZPlayerCount = {4, 8, 10}
    for i = 1, 3 do
        self.MPQZPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format(
                                              "ScrollRect/V/C/RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
        self.MPQZPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.MPQZPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
            end)

    end

    -- 桌子数量
    self.MPQZDeskCountRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/deskNum",
                                   ComponentTypeName.RectTransform)

    self.MPQZDeskCountToggle = {}
    self.MPQZDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.MPQZDeskCountToggle[i] = GetComponentWithPath(self.root, string.format(
                                            "ScrollRect/V/C/deskNum/Toggle_%d", i), ComponentTypeName.Toggle)
    end



    -- 翻倍规则

    self.MPQZFanBeiRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/FanBei",
                                ComponentTypeName.RectTransform)
    self.MPQZFanBeiToggle = {}
    for i = 1, 3 do
        self.MPQZFanBeiToggle[i] = GetComponentWithPath(self.root,
                                         string.format("ScrollRect/V/C/FanBei/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end

    -- 特殊牌型
    self.MPQZSpecialTileRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/TeShu",
                                     ComponentTypeName.RectTransform)

    self.MPQZSpecialTileToggle = {}
    self.MPQZSpecialTileText = {}
    for i = 1, 11 do
        self.MPQZSpecialTileToggle[i] = GetComponentWithPath(self.root, string.format(
                                              "ScrollRect/V/C/TeShu/grid/%d/Toggle", i),
                                              ComponentTypeName.Toggle)
        self.MPQZSpecialTileText[i] = GetComponentWithPath(self.root, string.format(
                                            "ScrollRect/V/C/TeShu/grid/%d/Toggle/Label", i),
                                            ComponentTypeName.Text)
    end

    self.DouInputFenRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen",
                               ComponentTypeName.RectTransform)
    -- 牌桌底分
    self.MPQZDiFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/difen/input",
                                     ComponentTypeName.InputField)
    -- 牌桌进入分
    self.MPQZJoinFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/joinfen/input",
                                       ComponentTypeName.InputField)
    -- 踢出
    self.MPQZOutFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/out/input",
                                      ComponentTypeName.InputField)
    local value = tonumber(self.MPQZDiFenInputField.text)
    self:On_MPQZDifenChange(value)
    self.MPQZDiFenInputField.onEndEdit:RemoveAllListeners()
    self.MPQZDiFenInputField.onEndEdit:AddListener(function(value)
        self:On_MPQZDifenChange(value)
        Util.SetFieldInputWrap(self.MPQZDiFenInputField)
        Util.SetFieldInputWrap(self.MPQZOutFenInputField)
        Util.SetFieldInputWrap(self.MPQZJoinFenInputField)
    end)
    self.MPQZOutFenInputField.onEndEdit:RemoveAllListeners()
    self.MPQZOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_MPQZOutScoreChange(value)
        Util.SetFieldInputWrap(self.MPQZOutFenInputField)
    end)
    self.MPQZJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.MPQZJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_MPQZJoinScoreChange(value)
        Util.SetFieldInputWrap(self.MPQZOutFenInputField)
        Util.SetFieldInputWrap(self.MPQZJoinFenInputField)
    end)
    -- 牌副

    self.MPQZPaiFuRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/PaiFu",
                               ComponentTypeName.RectTransform)

    self.MPQZPaiFuToggle = {}
    for i = 1, 2 do
        self.MPQZPaiFuToggle[i] = GetComponentWithPath(self.root,
                                        string.format("ScrollRect/V/C/PaiFu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end



    -- 上庄分数

    self.MPQZShangZhuangScoreRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/ShangZhuang",
                                          ComponentTypeName.RectTransform)

    self.MPQZShangZhuangScoreToggle = {}
    for i = 1, 4 do
        self.MPQZShangZhuangScoreToggle[i] = GetComponentWithPath(self.root, string.format(
                                                   "ScrollRect/V/C/ShangZhuang/Toggle_%d", i),
                                                   ComponentTypeName.Toggle)
    end

    -- 抢庄倍数

    self.MPQZQiangZhuangMultipleRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/QiangZhuangBeiShu",
                                             ComponentTypeName.RectTransform)
    self.MPQZQiangZhuangMultipleToggle = {}
    for i = 1, 4 do
        self.MPQZQiangZhuangMultipleToggle[i] = GetComponentWithPath(self.root, string.format(
                                                      "ScrollRect/V/C/QiangZhuangBeiShu/Toggle_%d", i),
                                                      ComponentTypeName.Toggle)
    end

    self.MPQZFanBeiToggle[3].onValueChanged:AddListener(function(b)
        self:ShowDounNiuFanBeiRule(b)
    end)


    --self:ShowDounNiuFanBeiRule()

    -- 子游戏类型
    self.MPQZChildGameList = {}
    self.MPQZChildGameTypeParent = GetComponentWithPath(self.root, "childGameType/V/C",
                                         ComponentTypeName.Transform)
    self.MPQZChildGameItem = GetComponentWithPath(self.root, "item", ComponentTypeName.Transform).gameObject
    self.childGameTileImage = GetComponentWithPath(self.root, "TypeTitle", ComponentTypeName.Image)

    -- 语音设置
    self.MPQZVoiceRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/Yuyin",
                               ComponentTypeName.RectTransform)

    self.MPQZVoiceToggle = GetComponentWithPath(self.root, "ScrollRect/V/C/Yuyin/Toggle_1",
                                 ComponentTypeName.Toggle)

    -- 最低下注
    self.MPQZZuidiRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/Zuidi",
                               ComponentTypeName.RectTransform)
    self.MPQZZuidiInputFieldList = {}
    for i = 1, 4 do
        self.MPQZZuidiInputFieldList[i] = GetComponentWithPath(self.root, string.format(
                                                "ScrollRect/V/C/Zuidi/%d/shuru/input", i),
                                                ComponentTypeName.InputField)
    end

    self.MPQZZuidiInputFieldList[1].onEndEdit:RemoveAllListeners()
    self.MPQZZuidiInputFieldList[1].onEndEdit:AddListener(function(value)
        self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
    end)

    self.MPQZZuidiInputFieldList[2].onEndEdit:RemoveAllListeners()
    self.MPQZZuidiInputFieldList[2].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
            return
        end

        local zuidi, fengding, zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.MPQZ)

        if value and fengding then
            if value < fengding then
                self.MPQZZuidiInputFieldList[2].text = fengding
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            elseif value > fengding then
                self.MPQZZuidiInputFieldList[3].text = value * zhunru / fengding

            end
        end
    end)

    self.MPQZZuidiInputFieldList[3].onEndEdit:RemoveAllListeners()
    self.MPQZZuidiInputFieldList[3].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
            return
        end

        local zuidi, fengding, zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.MPQZ)

        local curfengding = tonumber(self.MPQZZuidiInputFieldList[2].text)

        if value and zhunru and curfengding and fengding then
            local zr = curfengding * zhunru / fengding
            if value < zr then
                self.MPQZZuidiInputFieldList[3].text = zr
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            end
        end
    end)

    self.MPQZZuidiInputFieldList[4].onEndEdit:RemoveAllListeners()
    self.MPQZZuidiInputFieldList[4].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
            return
        end

        local zuidi, fengding, zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.MPQZ)

        if value and tichu then
            if value < tichu then
                sself.MPQZZuidiInputFieldList[4].text = tichu
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            end
        end
    end)

    -- 癞子设定
    self.MPQZLaiziRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/Laizi",
                               ComponentTypeName.RectTransform)
    self.MPQZLaiziToggle = {}
    for i = 1, 2 do
        self.MPQZLaiziToggle[i] = GetComponentWithPath(self.root,
                                        string.format("ScrollRect/V/C/Laizi/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
        self.MPQZLaiziToggle[i].onValueChanged:AddListener(
            function(b)
                self:RefrshTeshupaixingShow()
            end)

    end

    -- 暗牌
    self.MPQZAnpaiRoot = GetComponentWithPath(self.root, "ScrollRect/V/C/Anpai",
                               ComponentTypeName.RectTransform)
    self.MPQZAnpaiToggle = {}
    for i = 1, 2 do
        self.MPQZAnpaiToggle[i] = GetComponentWithPath(self.root,
                                        string.format("ScrollRect/V/C/Anpai/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end



    self.MPQZPaiFuToggle[2].onValueChanged:AddListener(function(b)
        if b then
            if self.MPQZLaiziToggle[2].isOn then
                self.MPQZPaiFuToggle[1].isOn=true
                self.MPQZPaiFuToggle[2].isOn=false
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~癞子玩法只能选择一副牌喔~')
            end
        end
    end)

    self.MPQZLaiziToggle[2].onValueChanged:AddListener(function(b)
        if b then
            if self.MPQZPaiFuToggle[2].isOn then
                self.MPQZPaiFuToggle[1].isOn=true
                self.MPQZPaiFuToggle[2].isOn=false
            end
        end
        self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
    end)


    self.MPQZLaiziToggle[1].onValueChanged:AddListener(function(b)
        self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
    end)




    self.inited = true
end

-- 显示
function MPQZCreateRoom:Show(data)
    if self.inited == nil or not self.inited then
        self:Init()
        self:InitMPQZChildGame(data)
    end

    self.root:SetActive(true)
end

-- 隐藏
function MPQZCreateRoom:Hide()
    if self.inited and self.root then
        self.root:SetActive(false)
    end
end


function MPQZCreateRoom:RefreshMPQZToggle()
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZPlayerCountRoot.gameObject, true)
    --ModuleCache.ComponentUtil.SafeSetActive(self.MPQZMaxCountRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZDeskCountRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouInputFenRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZPaiFuRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZFanBeiRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZVoiceRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZQiangZhuangMultipleRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZZuidiRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZLaiziRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZAnpaiRoot.gameObject, false)

    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZQiangZhuangMultipleRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.MPQZLaiziRoot.gameObject, true)
    if self.MPQZLaiziToggle[2].isOn then
        if self.MPQZPaiFuToggle[2].isOn then
            self.MPQZPaiFuToggle[1].isOn=true
            self.MPQZPaiFuToggle[2].isOn=false

        end
    end

end

-- 斗牛底分改变
-- value -底分值
function MPQZCreateRoom:On_MPQZDifenChange(value)
    self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
end

-- 斗牛准入分改动
function MPQZCreateRoom:On_MPQZJoinScoreChange(value)
    value = tonumber(value)

    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
        return
    end

    local di, zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.MPQZ)

    if value and zhunru then
        if value < zhunru then
            self.MPQZJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end
end

-- 斗牛踢出分改动
function MPQZCreateRoom:On_MPQZOutScoreChange(value)
    value = tonumber(value)

    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
        return
    end


    local di, zhunru, tichu = self.module.view:GetRoomScore(Game_Data.GameID.MPQZ)

    if value and tichu then
        if value < tichu then
            self.MPQZOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')

        end
    end
end

function MPQZCreateRoom:InitMPQZChildGame(modelData)
    self:HideMPQZChildGame()
    self.MPQZChildList = modelData.GetChildList(Game_Data.GameID.MPQZ)
    if self.MPQZChildList then
        for i = 1, #self.MPQZChildList do
            local item = self.MPQZChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.MPQZChildGameItem,
                           self.MPQZChildGameTypeParent.gameObject)
                self.MPQZChildGameList[i] = item
            end
            item.name = tostring(self.MPQZChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.MPQZChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.MPQZChildList[i].status == 0)
        end
        if self.MPQZChildGameType then
            self:ShowNouNiuChildGameIcon(self.MPQZChildGameType)
        else
            self:ShowNouNiuChildGameIcon(self.MPQZChildList[1].subgameid)
        end
    end
end

function MPQZCreateRoom:HideMPQZChildGame()
    for i = 1, #self.MPQZChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.MPQZChildGameList[i], false)
    end
end

function MPQZCreateRoom:ShowNouNiuChildGameIcon(childGameType)
    self.MPQZChildGameType = childGameType
    self.subGameId = childGameType

    for i = 1, #self.MPQZChildGameList do
        local showObj =
            GetComponentWithPath(self.MPQZChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.MPQZChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.MPQZChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.MPQZChildIndex = i
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end

    self.module.view:SetRoomScore(Game_Data.GameID.MPQZ)
    self:RefreshMPQZToggle()
    self:RefrshTeshupaixingShow()
end

function MPQZCreateRoom:ShowDounNiuFanBeiRule(b)
    self:RefrshTeshupaixingShow()

    -- 底分设置
    local value = self.MPQZDiFenInputField.text
    self:On_MPQZDifenChange(value)
end

function MPQZCreateRoom:RefrshTeshupaixingShow()

    for i = 1, 11 do
        if i > 7 then
            ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileToggle[i].transform.parent.gameObject, false)
        end
    end

    if self.MPQZFanBeiToggle[3].isOn then
        self.MPQZSpecialTileText[1].text = "五花牛(12倍)"
        self.MPQZSpecialTileText[2].text = "炸弹牛(14倍)"
        self.MPQZSpecialTileText[3].text = "五小牛(16倍)"
        self.MPQZSpecialTileText[4].text = "顺子牛(12倍)"
        self.MPQZSpecialTileText[5].text = "同花牛(12倍)"
        self.MPQZSpecialTileText[6].text = "葫芦牛(12倍)"
        self.MPQZSpecialTileText[7].text = "同花顺(16倍)"
        self.MPQZSpecialTileText[8].text = "小王牛(12倍)"
        self.MPQZSpecialTileText[9].text = "大王牛(14倍)"
        self.MPQZSpecialTileText[10].text = "五炸牛(25倍)"
        self.MPQZSpecialTileText[11].text = "对王牛(30倍)"
    else
        self.MPQZSpecialTileText[1].text = "五花牛(5倍)"
        self.MPQZSpecialTileText[2].text = "炸弹牛(6倍)"
        self.MPQZSpecialTileText[3].text = "五小牛(8倍)"
        self.MPQZSpecialTileText[4].text = "顺子牛(5倍)"
        self.MPQZSpecialTileText[5].text = "同花牛(6倍)"
        self.MPQZSpecialTileText[6].text = "葫芦牛(6倍)"
        self.MPQZSpecialTileText[7].text = "同花顺(10倍)"
        self.MPQZSpecialTileText[8].text = "小王牛(6倍)"
        self.MPQZSpecialTileText[9].text = "大王牛(7倍)"
        self.MPQZSpecialTileText[10].text = "五炸牛(13倍)"
        self.MPQZSpecialTileText[11].text = "对王牛(15倍)"
    end

    if self.MPQZLaiziToggle[1].isOn then
        ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileToggle[8].transform.parent.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileToggle[9].transform.parent.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileToggle[11].transform.parent.gameObject, true)

    end

    if self.MPQZLaiziToggle[2].isOn then
        ModuleCache.ComponentUtil.SafeSetActive(self.MPQZSpecialTileToggle[10].transform.parent.gameObject, true)
    end

end

function MPQZCreateRoom:GetMPQZDeskCount()
    for i = 1, #self.MPQZDeskCountToggle do
        if self.MPQZDeskCountToggle[i].isOn then
            return self.MPQZDeskCount[i]
        end
    end
    return 1
end

function MPQZCreateRoom:GetDeskDes()
    local str = ""
    local childgamedes = "无限局"


    str = str .. self.MPQZDiFenInputField.text .. "分/" .. childgamedes .. "/" .. self:GetMPQZNiuNiuDes()

    str=str..(self.MPQZLaiziToggle[1].isOn and ".王" or "").. (self.MPQZLaiziToggle[2].isOn and ".癞" or "")


    return str
end

function MPQZCreateRoom:GetMPQZChildName()
    for i = 1, #self.MPQZChildList do
        if self.MPQZChildList[i].subgameid == self.MPQZChildGameType then
            return self.MPQZChildList[i].name
        end
    end
end

function MPQZCreateRoom:GetMPQZNiuNiuDes()
    local index = self:GetToggleKey(self.MPQZFanBeiToggle)
    if index == 1 then
        return "牛4倍"
    elseif index == 2 then
        return "牛3倍"
    elseif index == 3 then
        return "点子牛"
    elseif index == 4 then
        return "无翻倍"
    end
end



-- 局数
function MPQZCreateRoom:GetMPQZMaxCount()

    return 0
end

function MPQZCreateRoom:GetRuleDes()
    local rule = {}
    rule.maxinning = 0
    rule.gametype = 100
    local playingmethod, ext = self:GetMPQZPlayingMethod()
    rule.maxnum = self:GetMPQZPlayerCount()
    rule.playingmethod = playingmethod
    rule.ext = ext
    rule.basechip = tonumber(self.MPQZDiFenInputField.text)
    rule.inchip = tonumber(self.MPQZJoinFenInputField.text)
    rule.chashui = tonumber(self.module.view.chaShuiTxt.text)
    rule.outchip = tonumber(self.MPQZOutFenInputField.text)
    rule.voicesetting = self.MPQZVoiceToggle.isOn and 0 or 1

    return rule
end

local MPQZMethod = {1, -- 玩法 subgame
2, -- 翻倍
3, -- 抢庄
4, -- 牌数
5, -- 王牌 
6, -- 癞子
7 -- 暗牌
}

function MPQZCreateRoom:GetMPQZPlayingMethod()
    local playingmethod = ""

    playingmethod = playingmethod .. self.MPQZChildGameType % 1000
    playingmethod = playingmethod .. self:GetToggleKey(self.MPQZFanBeiToggle)
    playingmethod = playingmethod .. self:GetToggleKey(self.MPQZQiangZhuangMultipleToggle)
    playingmethod = playingmethod .. self:GetToggleKey(self.MPQZPaiFuToggle)
    playingmethod = playingmethod .. (self.MPQZLaiziToggle[1].isOn and 2 or 1)
    playingmethod = playingmethod .. (self.MPQZLaiziToggle[2].isOn and 2 or 1)
    playingmethod = playingmethod .. 0
    local ext = "1"

    for i = 1, 11 do
        ext = ext ..
                  ((self.MPQZSpecialTileToggle[i].isOn and
                      self.MPQZSpecialTileToggle[i].transform.parent.gameObject.activeSelf) and 1 or 0)
    end

    UnityLogError("名牌抢庄创房playingmethod：" .. playingmethod .. "   ext:" .. ext)
    return playingmethod, ext
end

function MPQZCreateRoom:GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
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

-- 人数
function MPQZCreateRoom:GetMPQZPlayerCount()
    for i = 1, #self.MPQZPlayerCountToggle do
        if self.MPQZPlayerCountToggle[i].isOn then
            return self.MPQZPlayerCount[i]
        end
    end
    return 2
end


function MPQZCreateRoom:GetDeskCount()
    for i = 1, #self.MPQZDeskCountToggle do
        if self.MPQZDeskCountToggle[i].isOn then
            return self.MPQZDeskCount[i]
        end
    end
    return 1
end

function MPQZCreateRoom:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end



return MPQZCreateRoom
