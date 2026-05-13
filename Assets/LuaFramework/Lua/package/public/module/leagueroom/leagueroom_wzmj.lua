local class = require("lib.middleclass")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class MahjongCreateRoom : View
local MahjongCreateRoom = class("MahjongCreateRoom")
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local stringutil = require("util.string_util")

--初始化
function MahjongCreateRoom:Init()
    if self.inited then
        return
    end

    --从ab包中加载资源 只加载一次   
    local module = ModuleCache.ModuleManager.get_module("public", "leagueroom")
    self.module = module
    local objRoot = ModuleCache.ViewUtil.InitGameObject("public/module/leagueroom/wzmj.prefab", "WZMJ", self.module.view.BG)
    --位置得重置下
    local rTran = objRoot.transform:GetComponent("RectTransform")
    rTran.anchoredPosition = UnityEngine.Vector2(99.2, 13.2)
    rTran.anchorMax = UnityEngine.Vector2(0.5, 0.5)	--设置中心锚点
	rTran.anchorMin = UnityEngine.Vector2(0.5, 0.5)		
    rTran.sizeDelta = UnityEngine.Vector2(968.6, 467.4)
    rTran.transform:SetSiblingIndex(8)

    self.root = objRoot

    --玩法
    self.btnSubGame = {}
    for i=1, 2 do
        self.btnSubGame[i] = self.root.transform:Find("childGameType"):GetChild(i-1):GetComponent("Button")
        self.btnSubGame[i].onClick:AddListener(function()
            self:OnSelectSubGame(self.btnSubGame[i])
        end)
    end
    self.subGameId = 1001

    -- 人数
    self.PlayerCountToggle = {}
    for i = 1, 3 do
        self.PlayerCountToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 桌子数量
    self.DeskCountToggle = {}
    for i = 1, 3 do
        self.DeskCountToggle[i] = GetComponentWithPath(self.root, string.format("ScrollRect/V/C/deskNum/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 局数
    self.MaxCountToggle = {}
    for i = 1, 3 do
        self.MaxCountToggle[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/JuShu/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    --玩法选择
    self.btnMaiDingDi           = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d/Background", 1),ComponentTypeName.Button)   --买顶底加倍
    self.togRuleGangSuanFen     = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 2),ComponentTypeName.Toggle)   --杠算分
    self.togRuleGangShuangFan   = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 3),ComponentTypeName.Toggle)   --杠上花双翻
    self.togRuleWuZhongFa       = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 4),ComponentTypeName.Toggle)   --无中发
    self.togRuleQueYiSe         = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 5),ComponentTypeName.Toggle)   --缺一色
    self.togRuleGenFeng         = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 6),ComponentTypeName.Toggle)   --跟风结算
    self.togRuleQingYiSe        = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 7),ComponentTypeName.Toggle)   --清一色(乱序)
    self.togRuleBanQiing        = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 8),ComponentTypeName.Toggle)   --半清
    self.togRuleSanBei          = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Grid/Toggle_%d", 9),ComponentTypeName.Toggle)   --三背

    self.btnMaiDingDi.onClick:RemoveAllListeners()
    self.btnMaiDingDi.onClick:AddListener(function()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
    end)

    self.PlayerCountToggle[3].onValueChanged:AddListener(function(isCheck)
        self.togRuleQueYiSe.gameObject:SetActive(not isCheck)
        self.togRuleGenFeng.gameObject:SetActive(isCheck)
        self.togRuleSanBei.gameObject:SetActive(isCheck)
    end)

    self.setInfo = self.module.view:GetRoomScore(Game_Data.GameID.WZMJ)
    
    self.DiFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/difen/input",ComponentTypeName.InputField)-- 牌桌底分
    self.JoinFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/joinfen/input",ComponentTypeName.InputField)-- 准入分
    self.OutFenInputField = GetComponentWithPath(self.root, "ScrollRect/V/C/DiFen/out/input",ComponentTypeName.InputField)-- 踢出分
    local value = tonumber(self.DiFenInputField.text)
    self:On_DifenChange(value)

    self.DiFenInputField.onEndEdit:RemoveAllListeners()
    self.DiFenInputField.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:On_DifenChange(value)
        Util.SetFieldInputWrap(self.DiFenInputField)
        Util.SetFieldInputWrap(self.OutFenInputField)
        Util.SetFieldInputWrap(self.JoinFenInputField)
    end)

    self.JoinFenInputField.onEndEdit:RemoveAllListeners()
    self.JoinFenInputField.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:On_InfenChange(value)
        Util.SetFieldInputWrap(self.OutFenInputField)
        Util.SetFieldInputWrap(self.JoinFenInputField)
    end)

    self.OutFenInputField.onEndEdit:RemoveAllListeners()
    self.OutFenInputField.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:On_OutfenChange(value)
        Util.SetFieldInputWrap(self.OutFenInputField)
    end)
    
    self.VoiceToggle = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/Yuyin/Toggle_%d", 1),ComponentTypeName.Toggle)   --禁止语音聊天
    self.togForbidIP = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/YinSi/Toggle_%d", 1),ComponentTypeName.Toggle)   --禁止同IP

    --庄家方式的按钮
    for i=1,2 do
        local objTemp = GetComponentWithPath(self.root, "ScrollRect/V/C/Gaoji/Toggle_".. tostring(i) .."/Background", ComponentTypeName.Button)
        objTemp.onClick:RemoveAllListeners()
        objTemp.onClick:AddListener(function()
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
        end)
    end

    

    self.inited = true
end

--显示
function MahjongCreateRoom:Show()
    if self.inited == nil or not self.inited then
        self:Init()
    end
    

    self.root:SetActive(true)
end

--隐藏
function MahjongCreateRoom:Hide()
    if self.inited and self.root then
        self.root:SetActive(false)
    end
end

--点击玩法
function MahjongCreateRoom:OnSelectSubGame(obj)
    local txtTitle = GetComponentWithPath(self.root, "txtSubGame", ComponentTypeName.Text)
    for i=1,2 do
        local img = self.btnSubGame[i].transform:Find("Checkmark")
        local txt = self.btnSubGame[i].transform:Find("Label"):GetComponent("Text")
        if self.btnSubGame[i].gameObject == obj.gameObject then
            img.gameObject:SetActive(true)
            txtTitle.text = txt.text
            txt.color = UnityEngine.Color(0, 78/255, 123/255, 1)
            self.subGameId = tonumber(obj.name)
        else
            txt.color = UnityEngine.Color(196/255, 245/255, 255/255, 1)
            img.gameObject:SetActive(false)
        end
    end
end

--获取规则
function MahjongCreateRoom:GetRuleDes()
    local rule = {}
    rule.maxinning = self:GetMaxCount()
    rule.gametype = Game_Data.GameID.WZMJ
    local playingmethod = self:GetPlayingMethod()
    rule.maxnum = self:GetPlayerCount()
    rule.playingmethod = playingmethod
    rule.ext = ""
    rule.forbidip = (self.togForbidIP.isOn and 1 or 0)
    rule.basechip = tonumber(self.DiFenInputField.text)
    rule.inchip = tonumber(self.JoinFenInputField.text)
    rule.outchip = tonumber(self.OutFenInputField.text)
    rule.chashui = tonumber(self.module.view.chaShuiTxt.text)
    rule.voicesetting = self.VoiceToggle.isOn and 0 or 1
    return rule
end

-- 底分改变
-- value -底分值
function MahjongCreateRoom:On_DifenChange(value)
    if stringutil.IsNullOrEmpty(value) then
        return
    end
    value = tonumber(value)

    if value < self.setInfo.RoomBaseChipType then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~底分不能低于10分~')
        value = self.setInfo.RoomBaseChipType
    end
    
    if value % 10 ~= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~分数只能设置为10的整数倍~')
        value = value - (value % 10)
    end
    
    self.DiFenInputField.text = tostring(value)
    
    local nJoinScore = value * tonumber(self.setInfo.RoomInScore)
    self.JoinFenInputField.text = tostring(nJoinScore)

    local nOutScore = value * tonumber(self.setInfo.RoomOutMinScore)  --最小踢出分
    self.OutFenInputField.text = tostring(nOutScore)
end

-- 准入分改变
function MahjongCreateRoom:On_InfenChange(value)
    if stringutil.IsNullOrEmpty(value) then
        return
    end
    value = tonumber(value)
    local difen = tonumber(self.DiFenInputField.text)
    local minValue = difen * self.setInfo.RoomInScore
    if value < minValue then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~准入分不能低于" .. minValue .."分(" .. self.setInfo.RoomInScore .. "倍底分)")
        value = minValue
    end
    
    
    if value % difen ~= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~分数只能设置为底分的整数倍~')
        value = value - (value % difen)
    end

    self.JoinFenInputField.text = tostring(value)

    local nOutScore = difen * tonumber(self.setInfo.RoomOutMinScore)  --最小踢出分
    self.OutFenInputField.text = tostring(nOutScore)
end

-- 踢出分改变
function MahjongCreateRoom:On_OutfenChange(value)
    if stringutil.IsNullOrEmpty(value) then
        return
    end
    value = tonumber(value)
    local difen = tonumber(self.DiFenInputField.text)
    local minValue = self.setInfo.RoomBaseChipType * self.setInfo.RoomOutMinScore
    if value < minValue then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~踢出分不能低于" .. minValue .."分(" .. self.setInfo.RoomOutMinScore .. "倍底分)")
        value = minValue
    end

    local maxValue = difen * self.setInfo.RoomOutMaxScore
    if value > maxValue then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~踢出分不能高于" .. maxValue .."分(" .. self.setInfo.RoomOutMaxScore .. "倍底分)")
        value = maxValue
    end
    
    if value % difen ~= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~分数只能设置为底分的整数倍~')
        value = value - (value % difen)
    end
    self.OutFenInputField.text = tostring(value)
end

function MahjongCreateRoom:GetDeskCount()
    local deskCount = {1, 2, 4}
    for i=1, 3 do
        if self.DeskCountToggle[i].isOn then
            return deskCount[i]
        end
    end
    return 1
end

function MahjongCreateRoom:GetDeskDes()
    local str = ""

    str = str .. self.DiFenInputField.text .. "分"

    if self.subGameId == 1001 then
        str = str .. "/普通分"
    else
        str = str .. "/进阶分"
    end

    return str
end

-- 局数
function MahjongCreateRoom:GetMaxCount()
    local roundCount = {4, 8, 16}
    for i=1, 3 do
        if self.MaxCountToggle[i].isOn then
            return roundCount[i]
        end
    end
    return 8
end

-- 人数
function MahjongCreateRoom:GetPlayerCount()
    for i=1,3 do
        if self.PlayerCountToggle[i].isOn then
            return i+1
        end
    end
    return 4
end

-- 得到当前表的Key
function MahjongCreateRoom:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end

function MahjongCreateRoom:GetPlayingMethod( )
    local playingmethod = ""
    local playerCount = self:GetPlayerCount()
    playingmethod = playingmethod .. (self.togRuleGangSuanFen.isOn and 2 or 1)
    playingmethod = playingmethod .. (self.togRuleGangShuangFan.isOn and 2 or 1)
    playingmethod = playingmethod .. (self.subGameId == 1001 and 1 or 2)
    playingmethod = playingmethod .. (self.togRuleWuZhongFa.isOn and 2 or 1)

    if playerCount == 4 then    --缺一色 4人才有
        playingmethod = playingmethod .. (self.togRuleQueYiSe.isOn and 1 or 2)
    else
        playingmethod = playingmethod .. "2"
    end

    playingmethod = playingmethod .. (self.togRuleQingYiSe.isOn and 1 or 2)
    playingmethod = playingmethod .. (self.togRuleBanQiing.isOn and 1 or 2)
    
    if playerCount == 4 then    --跟风 4人没有
        playingmethod = playingmethod .. "2"
    else
        playingmethod = playingmethod .. (self.togRuleGenFeng.isOn and 1 or 2)
    end

    if playerCount == 4 then    --三背 4人没有
        playingmethod = playingmethod .. "2"
    else
        playingmethod = playingmethod .. (self.togRuleSanBei.isOn and 1 or 2)
    end
    return playingmethod
end

--玩法描述
function MahjongCreateRoom.ChangeRuleDesc(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "
    str = str .. "准入分" .. tostring(rule.inchip) .. "  "
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  \n"    

    str = str .. "玩法: "
    local wanfa = string.sub(rule.playingmethod, 3, 3)
    if wanfa == "1" then
        str = str .. "普通分1234    "
    elseif wanfa == "2" then
        str = str .. "进阶分2468    "
    end

    str = str .. "局数: " .. rule.maxinning .. "局\n"

    str = str .. "玩法选择: "
    str = str .. "买顶/底加倍\t"
    if string.sub(rule.playingmethod, 1, 1) == "2" then
        str = str .. "杠算分\t"
    end
    if string.sub(rule.playingmethod, 2, 2) == "2" then
        str = str .. "杠上花双翻\t"
    end

    if string.sub(rule.playingmethod, 4, 4) == "1" then
        str = str .. "无中发\t"
    end
    if string.sub(rule.playingmethod, 5, 5) == "1" then
        str = str .. "缺一色\t"
    end
    if string.sub(rule.playingmethod, 6, 6) == "1" then
        str = str .. "根风结算\t"
    end

    if string.sub(rule.playingmethod, 7, 7) == "1" then
        str = str .. "清一色(乱序)\t"
    end
    if string.sub(rule.playingmethod, 8, 8) == "1" then
        str = str .. "半清\t"
    end
    if string.sub(rule.playingmethod, 9, 9) == "1" then
        str = str .. "三背"
    end



    str = str .. "\n隐私设定: "
    if rule.forbidip == 1 then
        str = str .. "禁止同IP玩家\n"
    else
        str = str .. "允许同IP玩家\n"
    end
    
    str = str .. "高级选项: 禁止中途加入    禁止玩家旁观"
    return str
end

--玩法描述(计算用)
function MahjongCreateRoom.ChangeRuleDescToSummary(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "
    str = str .. "准入分" .. tostring(rule.inchip) .. "  "
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  "    

    str = str .. "玩法: "
    local wanfa = string.sub(rule.playingmethod, 3, 3)
    if wanfa == "1" then
        str = str .. "普通分1234\n"
    elseif wanfa == "2" then
        str = str .. "进阶分2468\n"
    end

    str = str .. "玩法选择: "
    str = str .. "买顶/底加倍\t"
    if string.sub(rule.playingmethod, 1, 1) == "2" then
        str = str .. "杠算分\t"
    end
    if string.sub(rule.playingmethod, 2, 2) == "2" then
        str = str .. "杠上花双翻\t"
    end

    if string.sub(rule.playingmethod, 4, 4) == "1" then
        str = str .. "无中发\t"
    end
    if string.sub(rule.playingmethod, 5, 5) == "1" then
        str = str .. "缺一色\t"
    end
    if string.sub(rule.playingmethod, 6, 6) == "1" then
        str = str .. "根风结算\t"
    end

    if string.sub(rule.playingmethod, 7, 7) == "1" then
        str = str .. "清一色(乱序)\t"
    end
    if string.sub(rule.playingmethod, 8, 8) == "1" then
        str = str .. "半清\t"
    end
    if string.sub(rule.playingmethod, 9, 9) == "1" then
        str = str .. "三背"
    end
    return str
end

--玩法描述
function MahjongCreateRoom.ChangeRuleDescInTable(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "

    str = str .. "玩法: "
    local wanfa = string.sub(rule.playingmethod, 3, 3)
    if wanfa == "1" then
        str = str .. "普通分1234    "
    elseif wanfa == "2" then
        str = str .. "进阶分2468    "
    end

    str = str .. "\n玩法选择: "
    str = str .. "买顶/底加倍 "
    if string.sub(rule.playingmethod, 1, 1) == "2" then
        str = str .. "杠算分 "
    end
    if string.sub(rule.playingmethod, 2, 2) == "2" then
        str = str .. "杠上花双翻 "
    end

    if string.sub(rule.playingmethod, 4, 4) == "1" then
        str = str .. "无中发 "
    end
    if string.sub(rule.playingmethod, 5, 5) == "1" then
        str = str .. "缺一色 "
    end
    if string.sub(rule.playingmethod, 6, 6) == "1" then
        str = str .. "根风结算 "
    end
    str = str .. "\n"

    if string.sub(rule.playingmethod, 7, 7) == "1" then
        str = str .. "清一色(乱序) "
    end
    if string.sub(rule.playingmethod, 8, 8) == "1" then
        str = str .. "半清 "
    end
    if string.sub(rule.playingmethod, 9, 9) == "1" then
        str = str .. "三背 "
    end

    return str
end


--玩法描述
function MahjongCreateRoom.ChangeRuleDescForRecord(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "
    str = str .. "准入分" .. tostring(rule.inchip) .. "  "
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  "    

    str = str .. "玩法: "
    local wanfa = string.sub(rule.playingmethod, 3, 3)
    if wanfa == "1" then
        str = str .. "普通分1234    "
    elseif wanfa == "2" then
        str = str .. "进阶分2468    "
    end

    str = str .. "局数: " .. rule.maxinning .. "局   "

    str = str .. "玩法选择: "
    str = str .. "买顶/底加倍  "
    if string.sub(rule.playingmethod, 1, 1) == "2" then
        str = str .. "杠算分  "
    end
    if string.sub(rule.playingmethod, 2, 2) == "2" then
        str = str .. "杠上花双翻  "
    end

    if string.sub(rule.playingmethod, 4, 4) == "1" then
        str = str .. "无中发  "
    end
    if string.sub(rule.playingmethod, 5, 5) == "1" then
        str = str .. "缺一色  "
    end
    if string.sub(rule.playingmethod, 6, 6) == "1" then
        str = str .. "根风结算  "
    end

    if string.sub(rule.playingmethod, 7, 7) == "1" then
        str = str .. "清一色(乱序)  "
    end
    if string.sub(rule.playingmethod, 8, 8) == "1" then
        str = str .. "半清  "
    end
    if string.sub(rule.playingmethod, 9, 9) == "1" then
        str = str .. "三背"
    end



    str = str .. "\n"
    if rule.forbidip == 1 then
        str = str .. "禁止同IP玩家  "
    else
        str = str .. "允许同IP玩家  "
    end
    
    str = str .. "禁止中途加入    禁止玩家旁观"
    return str
end

return MahjongCreateRoom