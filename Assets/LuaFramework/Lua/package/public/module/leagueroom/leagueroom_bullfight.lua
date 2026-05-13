local class = require("lib.middleclass")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class BuffFightCreateRoom : View
local BuffFightCreateRoom = class("BuffFightCreateRoom")
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local stringutil = require("util.string_util")

--初始化
function BuffFightCreateRoom:Init()
    if self.inited then
        return
    end

    --从ab包中加载资源 只加载一次   
    local module = ModuleCache.ModuleManager.get_module("public", "leagueroom")
    self.module = module
    local objRoot = ModuleCache.ViewUtil.InitGameObject("public/module/leagueroom/bullfight.prefab", "BullFight", self.module.view.BG)
    --位置得重置下
    local rTran = objRoot.transform:GetComponent("RectTransform")
    rTran.anchoredPosition = UnityEngine.Vector2(99.2, 13.2)
    rTran.anchorMax = UnityEngine.Vector2(0.5, 0.5)	--设置中心锚点
	rTran.anchorMin = UnityEngine.Vector2(0.5, 0.5)		
    rTran.sizeDelta = UnityEngine.Vector2(968.6, 467.4)
    rTran.transform:SetSiblingIndex(8)

    self.root = objRoot

    self.gameid = 500
    self.subGameId = 500001
    -- 人数
    self.DouNiuPlayerCountToggle = {}
    self.DouNiuPlayerCount = {2, 4, 6}
    for i = 1, 3 do
        self.DouNiuPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 桌子数量
    self.DouNiuDeskCountToggle = {}
    self.DouNiuDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.DouNiuDeskCountToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/deskNum/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 局数
    self.DouNiuMaxCountToggle = {}
    self.DouNiuMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.DouNiuMaxCountToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/JuShu/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    -- 翻倍规则
    self.DouNiuFanBeiToggle = {}
    for i = 1, 3 do
        self.DouNiuFanBeiToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/FanBei/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    --下注方式
    self.DouNiuBetTypeToggle = {}
    for i = 1, 2 do
        self.DouNiuBetTypeToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/BetType/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    -- 特殊牌型
    self.DouNiuSpecialTileToggle = {}
    self.DouNiuSpecialTileText = {}
    for i = 1, 7 do
        self.DouNiuSpecialTileToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/TeShu/Toggle_%d", i), ComponentTypeName.Toggle)
        self.DouNiuSpecialTileText[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/TeShu/Toggle_%d/Label", i), ComponentTypeName.Text)
    end

    --语音设置
    self.DouNiuVoiceToggle = GetComponentWithPath(self.root, "ScrollRect/V/C/Yuyin/Toggle_1", ComponentTypeName.Toggle)


    self.DouNiuDiFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen1/PotLimitScore/input",ComponentTypeName.InputField)-- 牌桌底分
    self.DouNiuDiFenLowInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen1/PotLowestScore/input",ComponentTypeName.InputField)    --最低的锅底
    self.DouNiuJoinFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen2/InScore/input",ComponentTypeName.InputField)-- 牌桌进入分
    self.DouNiuOutFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen2/OutScore/input",ComponentTypeName.InputField)-- 踢出
    self.DouNiuBetInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen3/InScore/input",ComponentTypeName.InputField)-- 最低下注
    self.DouNiuShotScoreInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen3/OutScore/input",ComponentTypeName.InputField)-- 射门分数

    local value = tonumber(self.DouNiuDiFenInputField.text)
    self:On_DouNiuDifenChange(value)

    self.DouNiuDiFenInputField.onEndEdit:RemoveAllListeners()
    self.DouNiuDiFenInputField.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:On_DouNiuDifenChange(value)
        Util.SetFieldInputWrap(self.DouNiuDiFenInputField)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
        Util.SetFieldInputWrap(self.DouNiuJoinFenInputField)
        Util.SetFieldInputWrap(self.DouNiuDiFenLowInputField)
        Util.SetFieldInputWrap(self.DouNiuBetInputField)
    end)

    self.DouNiuOutFenInputField.onEndEdit:RemoveAllListeners()          --踢出分事件
    self.DouNiuOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuOutScoreChange(value)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
    end)

    self.DouNiuJoinFenInputField.onEndEdit:RemoveAllListeners()         --准入分变动事件
    self.DouNiuJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuJoinScoreChange(value)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
        Util.SetFieldInputWrap(self.DouNiuJoinFenInputField)
    end)

    self.DouNiuBetInputField.onEndEdit:RemoveAllListeners()         --最低下注事件
    self.DouNiuBetInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuBetChange(value)
        Util.SetFieldInputWrap(self.DouNiuBetInputField)
    end)

    self.DouNiuDiFenLowInputField.onEndEdit:RemoveAllListeners()         --锅底最低事件
    self.DouNiuDiFenLowInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuPotLowestChange(value)
        Util.SetFieldInputWrap(self.DouNiuDiFenLowInputField)
    end)

    self.DouNiuShotScoreInputField.onEndEdit:RemoveAllListeners()         --射门改动
    self.DouNiuShotScoreInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuShotPointChange(value)
        Util.SetFieldInputWrap(self.DouNiuShotScoreInputField)
    end)
    -- 牌副
    self.DouNiuPaiFuToggle = {}
    for i = 1, 2 do
        self.DouNiuPaiFuToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/PaiFu/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    -- 上庄分数
    self.DouNiuShangZhuangScoreToggle = {}
    for i = 1, 4 do
        self.DouNiuShangZhuangScoreToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/ShangZhuang/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    -- 抢庄倍数
    self.DouNiuQiangZhuangMultipleToggle = {}
    for i = 1, 4 do
        self.DouNiuQiangZhuangMultipleToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/QiangZhuangBeiShu/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    self.DouNiuFanBeiToggle[3].onValueChanged:AddListener(function(b)
        self:ShowDounNiuFanBeiRule(b)
    end)

    self:ShowDounNiuFanBeiRule(false)

    -- 子游戏类型
    self.DouNiuChildGameList = {}
    self.DouNiuChildGameTypeParent = GetComponentWithPath(self.root, "childGameType",ComponentTypeName.Transform)
    self.DouNiuChildGameItem = GetComponentWithPath(self.root, "childGameType/item", ComponentTypeName.Transform).gameObject
    self.childGameTileImage = GetComponentWithPath(self.root, "TypeTitle", ComponentTypeName.Image)

    local DouNiuPrefs = ModuleCache.PlayerPrefsManager.GetString("DouNiuPrefs", "")
    if not (DouNiuPrefs == "") then
        local list = string.split(DouNiuPrefs, ",")
        for i = 1, #list do
            if i == 1 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuPlayerCountToggle do
                    self.DouNiuPlayerCountToggle[j].isOn = (j == num)
                end
            elseif i == 2 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuDeskCountToggle do
                    self.DouNiuDeskCountToggle[j].isOn = (j == num)
                end
            elseif i == 3 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuMaxCountToggle do
                    self.DouNiuMaxCountToggle[j].isOn = (j == num)
                end
            elseif i == 4 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuFanBeiToggle do
                    self.DouNiuFanBeiToggle[j].isOn = (j == num)
                end
            elseif i == 5 then
                local Special = string.split(list[i], "|")
                for j = 1, #Special do
                    if self.DouNiuSpecialTileToggle[j] then
                        self.DouNiuSpecialTileToggle[j].isOn = (Special[j] == "1")
                    end
                end
            elseif i == 6 then
                self.DouNiuDiFenInputField.text = list[i]
            elseif i == 7 then
                self.DouNiuJoinFenInputField.text = list[i]
            elseif i == 8 then
                self.DouNiuOutFenInputField.text = list[i]
            elseif i == 9 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuPaiFuToggle do
                    self.DouNiuPaiFuToggle[j].isOn = (j == num)
                end
            elseif i == 10 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuShangZhuangScoreToggle do
                   self.DouNiuShangZhuangScoreToggle[j].isOn = (j == num)
                end
            elseif i == 11 then
                local num = tonumber(list[i])
                for j = 1, #self.DouNiuQiangZhuangMultipleToggle do
                    self.DouNiuQiangZhuangMultipleToggle[j].isOn = (j == num)
                end
            end

        end

    end




    local gametype = ModuleCache.PlayerPrefsManager.GetInt("douNiuChildGameType", 0)
    if gametype == 0 then
    else
        self.douNiuChildGameType = gametype
    end

    --庄家方式的按钮
    for i=1,6 do
        local objTemp = GetComponentWithPath(self.root, "ScrollRect/V/C/DingZhuang/Toggle_".. tostring(i) .."/Background", ComponentTypeName.Button)
        objTemp.onClick:AddListener(function()
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
        end)
    end
    
    -- 续庄翻倍选项
    self.XuzhuangFanbeiToggle = {}
    for i = 1, 2 do
        self.XuzhuangFanbeiToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/XuzhuangFanbei/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    self.inited = true
end

--显示
function BuffFightCreateRoom:Show()
    if self.inited == nil or not self.inited then
        self:Init()
    end
    

    self.root:SetActive(true)
end

--隐藏
function BuffFightCreateRoom:Hide()
    if self.inited and self.root then
        self.root:SetActive(false)
    end
end

--获取规则
function BuffFightCreateRoom:GetRuleDes()
    local rule = {}
    rule.maxinning = self:GetDouNiuMaxCount()
    rule.autostartplayer = self:GetAutoStartCount()
    rule.gametype = Game_Data.GameID.DGN
    local playingmethod, ext = self:GetDouNiuPlayingMethod()
    rule.maxnum = self:GetDouNiuPlayerCount()
    rule.playingmethod = playingmethod
    rule.ext = ext
    rule.basechip = 1
    rule.potchip = tonumber(self.DouNiuDiFenInputField.text)
    rule.potlowestchip = tonumber(self.DouNiuDiFenLowInputField.text)
    rule.inchip = tonumber(self.DouNiuJoinFenInputField.text)
    rule.outchip = tonumber(self.DouNiuOutFenInputField.text)
    rule.chashui = tonumber(self.module.view.chaShuiTxt.text)
    rule.betchip = tonumber(self.DouNiuBetInputField.text)
    rule.shotpoint = tonumber(self.DouNiuShotScoreInputField.text)
    rule.voicesetting = self.DouNiuVoiceToggle.isOn and 0 or 1
    
    return rule
end

-- 斗牛底分改变
-- value -底分值
function BuffFightCreateRoom:On_DouNiuDifenChange(value)

    self.module.view:SetRoomScore(Game_Data.GameID.DGN)



    if stringutil.IsNullOrEmpty(value) or true then
        return
    end

    local score = tonumber(value)
    if score < 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('锅底1000分起，且只能为1000的整数倍')
        self.DouNiuDiFenInputField.text = "1000" -- 
        score = 1000
    end

    if score % 1000 ~= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('锅底1000分起，且只能为1000的整数倍')
        score = score - (score % 1000)
        if score < 1000 then
            self.DouNiuDiFenInputField.text = "1000" -- 
        else
            self.DouNiuDiFenInputField.text = tostring(score) -- 
        end
    end

    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local scoreTimes = bDianZiNiu and 1.5 or 1.2
    local baseJoinPoint = score * scoreTimes
    local outRatio = bDianZiNiu and 0.3 or 0.2
    local lowestBetRatio = bDianZiNiu and 0.05 or 0.1
    local lowestPotRatio = bDianZiNiu and 0.2 or 0.1

    -- 准入踢出分设置
    self.DouNiuJoinFenInputField.text = tostring(baseJoinPoint)
    self.DouNiuOutFenInputField.text = tostring(score * outRatio)
    self.DouNiuDiFenLowInputField.text = tostring(score * lowestPotRatio)
    self.DouNiuBetInputField.text = tostring(score * lowestBetRatio)
end

-- 斗牛准入分改动
function BuffFightCreateRoom:On_DouNiuJoinScoreChange(value)


    value = tonumber(value)


    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.DGN)
        return
    end

    local di, zhunru, tichu,zuidiguodi,zuidixiazhu,shemen = self.module.view:GetRoomScore(Game_Data.GameID.DGN)

    if value and zhunru then
        if value < zhunru then
            self.DouniuJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

    if true then
    return
    end




    -- 获取底分
    value = tonumber(value)
    local baseScore = tonumber(self.DouNiuDiFenInputField.text)
    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local scoreTimes = bDianZiNiu and 1.5 or 1.2
    local baseJoinPoint = baseScore * scoreTimes
    local outRatio = bDianZiNiu and 0.3 or 0.2
    -- 低于最低分 则强制最低分 并弹出提示
    if value < baseJoinPoint then
        value = baseJoinPoint
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
            "准入分不能低于最小准入分（" .. tostring(scoreTimes) .. "倍锅底分)(" .. baseJoinPoint ..
                "分)")
    end
    self.DouNiuJoinFenInputField.text = tostring(value)

    -- 设置踢出分
    local curOutScore = tonumber(self.DouNiuOutFenInputField.text)
    self.DouNiuOutFenInputField.text = tostring(math.ceil(value * outRatio))
end

-- 斗牛踢出分改动
function BuffFightCreateRoom:On_DouNiuOutScoreChange(value)


    value = tonumber(value)

    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.DGN)
        return
    end

    local di, zhunru, tichu,zuidiguodi,zuidixiazhu,shemen = self.module.view:GetRoomScore(Game_Data.GameID.DGN)

    if value and tichu then
        if value < tichu then
            self.DouNiuOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

    if true then
    return
    end









    -- 获取当前准入分
    value = tonumber(value)
    local baseScore = tonumber(self.DouNiuDiFenInputField.text)
    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local scoreTimes = bDianZiNiu and 1.5 or 1.2
    local curJoinPoint = tonumber(self.DouNiuJoinFenInputField.text)
    local outRatio = bDianZiNiu and 0.3 or 0.2
    local baseOutScore = math.ceil(baseScore * outRatio)
    if value < baseOutScore then
        value = baseOutScore
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
            "踢出分不能低于锅底分" .. tostring(outRatio * 100) .. "%(" .. baseOutScore .. "分)")
    end
    if value > baseScore * 0.5 then
        value = math.ceil(baseScore * 0.5)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
            "踢出分不能高于锅底分50%(" .. value .. "分)")
    end
    self.DouNiuOutFenInputField.text = tostring(math.ceil(value))
end

-- 最低下注
function BuffFightCreateRoom:On_DouNiuBetChange(value)

    value = tonumber(value)

    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.DGN)
        return
    end

    local di, zhunru, tichu,zuidiguodi,zuidixiazhu,shemen = self.module.view:GetRoomScore(Game_Data.GameID.DGN)

    if value and zuidixiazhu then
        if value < zuidixiazhu then
            self.DouNiuBetInputField.text = zuidixiazhu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

    if true then
    return
    end




    -- 获取当前准入分
    value = tonumber(value)
    local baseScore = tonumber(self.DouNiuDiFenInputField.text)
    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local scoreTimes = bDianZiNiu and 1.5 or 1.2
    local curJoinPoint = tonumber(self.DouNiuJoinFenInputField.text)
    local betRatio = bDianZiNiu and 0.05 or 0.1
    local baseBetScore = math.ceil(baseScore * betRatio)
    if value < baseBetScore then
        value = baseBetScore
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
            "最低下注不能低于锅底" .. tostring(betRatio * 100) .. "%(" .. baseBetScore .. "分)")
    end
    if value % 10 ~= 0 then
        value = value - (value % 10)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("最低押注必须为10的整数倍")
    end
    self.DouNiuBetInputField.text = tostring(math.ceil(value))
end

-- 锅底最低事件
function BuffFightCreateRoom:On_DouNiuPotLowestChange(value)

    value = tonumber(value)
    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.DGN)
        return
    end

    local di, zhunru, tichu,zuidiguodi,zuidixiazhu,shemen = self.module.view:GetRoomScore(Game_Data.GameID.DGN)

    if value and zuidiguodi then
        if value < zuidiguodi then
            self.DouNiuDiFenLowInputField.text = zuidiguodi
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

    if true then
    return
    end





    value = tonumber(value)
    local baseScore = tonumber(self.DouNiuDiFenInputField.text)
    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local scoreTimes = bDianZiNiu and 1.5 or 1.2
    local curJoinPoint = tonumber(self.DouNiuJoinFenInputField.text)
    local potRatio = bDianZiNiu and 0.2 or 0.1
    local lowestPotScore = math.ceil(baseScore * potRatio)
    if value < lowestPotScore then
        value = lowestPotScore
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
            "锅底最低分不可低于锅底分的" .. tostring(potRatio * 100) .. "%(" .. lowestPotScore .. "分)")
    end
    self.DouNiuDiFenLowInputField.text = tostring(math.ceil(value))
end

-- 射门事件
function BuffFightCreateRoom:On_DouNiuShotPointChange(value)


    value = tonumber(value)

    if value==nil then
        self.module.view:SetRoomScore(Game_Data.GameID.DGN)
        return
    end


    local di, zhunru, tichu,zuidiguodi,zuidixiazhu,shemen = self.module.view:GetRoomScore(Game_Data.GameID.DGN)

    if value and shemen then
        if value < shemen then
            self.DouNiuShotScoreInputField.text = shemen
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

    if true then
    return
    end




    value = tonumber(value)
    local bDianZiNiu = self.DouNiuFanBeiToggle[3].isOn
    local ratio = bDianZiNiu and 10 or 33
    if value < ratio then
        value = ratio
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("射门分数不可低于锅底的" .. tostring(ratio) .."%")
    end
    self.DouNiuShotScoreInputField.text = tostring(math.ceil(value))
end

function BuffFightCreateRoom:ShowDounNiuFanBeiRule(b)
    if b then
        self.DouNiuSpecialTileText[1].text = "五花牛(12倍)"
        self.DouNiuSpecialTileText[2].text = "炸弹牛(14倍)"
        self.DouNiuSpecialTileText[3].text = "五小牛(16倍)"
        self.DouNiuSpecialTileText[4].text = "顺子牛(12倍)"
        self.DouNiuSpecialTileText[5].text = "同花牛(12倍)"
        self.DouNiuSpecialTileText[6].text = "葫芦牛(12倍)"
        self.DouNiuSpecialTileText[7].text = "同花顺(16倍)"
        local config=self.module.view:GameScoreConfig(Game_Data.GameID.DGN)
        self.DouNiuDiFenInputField.text=config[DGN_Define.NiuType.DianziNiu].RoomBaseChipType[2]
    else
        self.DouNiuSpecialTileText[1].text = "五花牛(5倍)"
        self.DouNiuSpecialTileText[2].text = "炸弹牛(6倍)"
        self.DouNiuSpecialTileText[3].text = "五小牛(8倍)"
        self.DouNiuSpecialTileText[4].text = "顺子牛(5倍)"
        self.DouNiuSpecialTileText[5].text = "同花牛(6倍)"
        self.DouNiuSpecialTileText[6].text = "葫芦牛(6倍)"
        self.DouNiuSpecialTileText[7].text = "同花顺(10倍)"
        local config=self.module.view:GameScoreConfig(Game_Data.GameID.DGN)
        self.DouNiuDiFenInputField.text=config[DGN_Define.NiuType.JingdianNiu].RoomBaseChipType[2]
    end

    local value = self.DouNiuDiFenInputField.text
    self:On_DouNiuDifenChange(value)
end

function BuffFightCreateRoom:GetDeskCount()
    for i = 1, #self.DouNiuDeskCountToggle do
        if self.DouNiuDeskCountToggle[i].isOn then
            return self.DouNiuDeskCount[i]
        end
    end
    return 1
end

function BuffFightCreateRoom:GetDouNiuChildName()
    for i = 1, #self.DouNiuChildList do
        if self.DouNiuChildList[i].subgameid == self.douNiuChildGameType then
            return self.DouNiuChildList[i].name
        end
    end
end

function BuffFightCreateRoom:GetDouNiuNiuNiuDes()
    local index = self:GetToggleKey(self.DouNiuFanBeiToggle)
    if index == 1 then
        return "牛4倍"
    elseif index == 2 then
        return "牛3倍"
    elseif index == 3 then
        return "点子牛"
    end
end

function BuffFightCreateRoom:GetDeskDes()

    local str = self.DouNiuDiFenInputField.text .. "分/" .. "无限斗" .. "/" .. self:GetDouNiuNiuNiuDes()
    return str
end

-- 局数
function BuffFightCreateRoom:GetDouNiuMaxCount()
    -- local num = 0
    -- for i = 1, #self.DouNiuMaxCountToggle do
    --     if self.DouNiuMaxCountToggle[i].isOn then
    --         num = self.DouNiuMaxCount[i]
    --     end
    -- end
    --return num
    return 0
end

-- 几人开具
function BuffFightCreateRoom:GetAutoStartCount()
    local num = 2
    if self.DouNiuPlayerCountToggle[3].isOn then
        num = 3
    end
    return num
end

--明牌暗牌押注方式
function BuffFightCreateRoom:GetBetType()
    local num = 1
    if self.DouNiuBetTypeToggle[2].isOn then
        num = 2
    end
    return num
end

-- 人数
function BuffFightCreateRoom:GetDouNiuPlayerCount()
    -- for i = 1, #self.DouNiuPlayerCountToggle do
    --     if self.DouNiuPlayerCountToggle[i].isOn then
    --         return self.DouNiuPlayerCount[i]
    --     end
    -- end
    -- return 2
    return 6
end

-- 得到当前表的Key
function BuffFightCreateRoom:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end



function BuffFightCreateRoom:GetDouNiuPlayingMethod()
    local playingmethod = ""
    playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuFanBeiToggle) --翻倍
    local str = self:GetTogglesMultiSelectedGameObjectNameByArray(self.DouNiuSpecialTileToggle, 0, 3)   --特殊牛
    playingmethod = playingmethod .. stringutil.ToInt32(str, 2)
    playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuPaiFuToggle)  --牌副
    playingmethod = playingmethod .. self:GetAutoStartCount()  --几人自动开始
    playingmethod = playingmethod .. self:GetBetType()  --下注方式
    playingmethod = playingmethod .. self:GetToggleKey(self.XuzhuangFanbeiToggle)  --续庄翻倍选项

    str = self:GetTogglesMultiSelectedGameObjectNameByArray(self.DouNiuSpecialTileToggle, 3, 4)
    local temp = stringutil.ToInt32(str, 2)
    local ext = "0"
    if temp >= 0 and temp < 16 then
        local str = {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F"}
        ext = str[temp + 1]
    else
        ext = stringutil.ToString(temp, 16)
    end

    return playingmethod, ext
end

function BuffFightCreateRoom:GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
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


return BuffFightCreateRoom