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
    local objRoot = ModuleCache.ViewUtil.InitGameObject("public/module/leagueroom/yqmj.prefab", "YQMJ", self.module.view.BG)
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
    for i=1, 4 do
        self.btnSubGame[i] = self.root.transform:Find("childGameType"):GetChild(i-1):GetComponent("Button")
        self.btnSubGame[i].onClick:AddListener(function()
            self:OnSelectSubGame(self.btnSubGame[i])
        end)
    end
    self.subGameId = 2001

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

    --平方花
    self.objPingFang = GetComponentWithPath(self.root,"ScrollRect/V/C/PingFangRule",ComponentTypeName.Transform).gameObject
    self.PingFangRuleTogs = {}
    for i = 1, 4 do
        self.PingFangRuleTogs[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/PingFangRule/Toggle_%d", i),ComponentTypeName.Toggle)
    end

    --虫草花
    self.objCongCao = GetComponentWithPath(self.root,"ScrollRect/V/C/CongCaoRule",ComponentTypeName.Transform).gameObject
    self.CongCaoRuleTogs = {}
    for i = 1, 3 do
        self.CongCaoRuleTogs[i] = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/CongCaoRule/Toggle_%d", i),ComponentTypeName.Toggle)
    end
    
    --尾牌
    self.togShengBaZhang = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/WeiPai/Toggle_%d", 1),ComponentTypeName.Toggle)

    --交子
    self.sliderJiaoZi = GetComponentWithPath(self.root, "ScrollRect/V/C/Jiaozi/Slider", ComponentTypeName.Slider)
    self.txtJiaoZi = GetComponentWithPath(self.root, "ScrollRect/V/C/Jiaozi/txtValue", ComponentTypeName.Text)
    self.nIndexJiaoZi = 0

    self.sliderJiaoZi.onValueChanged:AddListener(function(value)
        self:On_JiaoZiChange(value)
    end)

    --玩法选择
    self.togZhiPengBuChi   = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Toggle_%d", 1),ComponentTypeName.Toggle)   --只碰不吃
    self.togHuanSanZhang       = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Toggle_%d", 2),ComponentTypeName.Toggle)   --换三张
    self.togSiCaiShenGang         = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Toggle_%d", 3),ComponentTypeName.Toggle)   --四财神
    self.togFengDing         = GetComponentWithPath(self.root,string.format("ScrollRect/V/C/TeShu/Toggle_%d", 4),ComponentTypeName.Toggle)   --封顶

    self.inputFengDing = GetComponentWithPath(self.root,"ScrollRect/V/C/TeShu/inputFengDing",ComponentTypeName.InputField)   --封顶数值
    self.inputFengDing.onEndEdit:RemoveAllListeners()
    self.inputFengDing.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:On_FengDingChange(value)
        Util.SetFieldInputWrap(self.inputFengDing)
    end)

    self.togFengDing.onValueChanged:AddListener(function(isCheck)
        self.inputFengDing.gameObject:SetActive(isCheck)
    end)

    self.setInfo = self.module.view:GetRoomScore(Game_Data.GameID.YQMJ)
    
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
    local index = 0
    for i=1,4 do
        local img = self.btnSubGame[i].transform:Find("Checkmark")
        local txt = self.btnSubGame[i].transform:Find("Label"):GetComponent("Text")
        if self.btnSubGame[i].gameObject == obj.gameObject then
            img.gameObject:SetActive(true)
            txtTitle.text = txt.text
            txt.color = UnityEngine.Color(0, 78/255, 123/255, 1)
            self.subGameId = tonumber(obj.name)
            index = i
        else
            txt.color = UnityEngine.Color(196/255, 245/255, 255/255, 1)
            img.gameObject:SetActive(false)
        end
    end

    self.objPingFang:SetActive(false)
    self.objCongCao:SetActive(false)
    if index == 3 then  --平方花
        self.objPingFang:SetActive(true)
    elseif index == 4 then --从草花
        self.objCongCao:SetActive(true)
    end
end

--获取规则
function MahjongCreateRoom:GetRuleDes()
    local rule = {}
    rule.maxinning = self:GetMaxCount()
    if rule.maxinning == nil then
        rule.scoreupperlimit = 300      --300条
    end
    rule.gametype = Game_Data.GameID.YQMJ
    rule.maxnum = self:GetPlayerCount()
    rule.playingmethod = self:GetPlayingMethod()
    rule.ext = self:GetExt()
    rule.forbidip = (self.togForbidIP.isOn and 1 or 0)
    rule.basechip = tonumber(self.DiFenInputField.text)
    rule.inchip = tonumber(self.JoinFenInputField.text)
    rule.outchip = tonumber(self.OutFenInputField.text)
    rule.chashui = tonumber(self.module.view.chaShuiTxt.text)
    rule.voicesetting = self.VoiceToggle.isOn and 0 or 1
    return rule
end

-- 封顶分改变
function MahjongCreateRoom:On_FengDingChange(value)
    if stringutil.IsNullOrEmpty(value) then
        return
    end
    value = tonumber(value)

    if value <= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~封顶分必须高于0~')
        value = tonumber(self.setInfo.RoomBaseChipType) * tonumber(self.setInfo.RoomInScore)
    end
    
    if value % 10 ~= 0 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~封顶分数只能设置为10的整数倍~')
        value = value - (value % 10)
    end

    self.inputFengDing.text = tostring(value)
end

--交子数值改变
function MahjongCreateRoom:On_JiaoZiChange(value)
    local arr = {0, 50, 200, 500, 1000}
    local index = 0
    if value < 0.2 then
        index = 0
    elseif value < 0.45 then
        index = 1
    elseif value < 0.70 then
        index = 2
    elseif value < 0.95 then
        index = 3
    else
        index = 4
    end
    self.nIndexJiaoZi = index
    self.txtJiaoZi.text = arr[index + 1]
    self.sliderJiaoZi.value = index * 0.25
end

-- 底分改变
-- value -底分值
function MahjongCreateRoom:On_DifenChange(value)
    if stringutil.IsNullOrEmpty(value) then
        return
    end
    value = tonumber(value)

    if value < self.setInfo.RoomBaseChipType then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~底分不能低于" .. tostring(self.setInfo.RoomBaseChipType) ..  "分~")
        value = self.setInfo.RoomBaseChipType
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

    if self.subGameId == 2001 then
        str = str .. "/大花"
    elseif self.subGameId == 2002 then 
        str = str .. "/小花"
    elseif self.subGameId == 2003 then 
        str = str .. "/平方花"
    elseif self.subGameId == 2004 then 
        str = str .. "/虫草花"
    end

    return str
end

-- 局数
function MahjongCreateRoom:GetMaxCount()
    local roundCount = {4, 8, 16}
    for i=1, 3 do
        if self.MaxCountToggle[i].isOn then
            if i == 1 then
                return nil
            else
                return roundCount[i]
            end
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

    if self.subGameId == 2001 then  --大花
        playingmethod = "0"
    elseif self.subGameId == 2002 then --小花
        playingmethod = "1"
    elseif self.subGameId == 2003 then --平方花
        local index = self:GetToggleKey(self.PingFangRuleTogs)
        local arr = {2,3,5,6}
        playingmethod = tostring(arr[index])
    elseif self.subGameId == 2004 then --虫草花
        local index = self:GetToggleKey(self.CongCaoRuleTogs)
        local arr = {4,7,8}
        playingmethod = tostring(arr[index])
    end
    
    return playingmethod
end


function MahjongCreateRoom:GetExt()
    local ext = ""
    ext = ext .. (self.togZhiPengBuChi.isOn and "1" or "0")
    ext = ext .. (self.togHuanSanZhang.isOn and "1" or "0")
    ext = ext .. tostring(self.nIndexJiaoZi)
    ext = ext .. (self.togShengBaZhang.isOn and "1" or "2")
    ext = ext .. (self.togSiCaiShenGang.isOn and "1" or "0")

    if self.togFengDing.isOn then   --如果有封顶
        ext = ext .. "." .. self.inputFengDing.text
    end

    return ext
end

--玩法描述
function MahjongCreateRoom.ChangeRuleDesc(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "
    str = str .. "准入分" .. tostring(rule.inchip) .. "  "
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  \n"    

    str = str .. "玩法: "
    local wanfa = rule.playingmethod
    local strWanfa = {"大花", "小花", "平方花15台起翻", "平方花25台起翻", "虫草花25台起翻", "平方花35台起翻", "平方花50台起翻", "虫草花35台起翻", "虫草花50台起翻"}
    str = str .. strWanfa[tonumber(wanfa) + 1] .. "    "
    
    if rule.maxinning then
        str = str .. "局数: " .. rule.maxinning .. "局\n"
    else
        str = str .. "300条\n"
    end

    str = str .. "玩法选择: "
    if string.sub(rule.ext, 1, 1) == "1" then
        str = str .. "只碰不吃\t"
    end

    if string.sub(rule.ext, 2, 2) == "1" then
        str = str .. "换三张   "
    end

    local JiaoZi = string.sub(rule.ext, 3, 3)  --交子
    if JiaoZi == "0" then   
    elseif JiaoZi == "1" then
        str = str .. "交子50\t"
    elseif JiaoZi == "2" then
        str = str .. "交子200\t"
    elseif JiaoZi == "3" then
        str = str .. "交子500\t"
    elseif JiaoZi == "4" then
        str = str .. "交子1000\t"
    end

    if string.sub(rule.ext, 4, 4) == "1" then
        str = str .. "剩八张\t"
    else
        str = str .. "全摸完\t"
    end

    if string.sub(rule.ext, 5, 5) == "1" then
        str = str .. "四财神杠\t"
    end

    --封顶
    local arr = string.split(rule.ext, ".")
    if arr[2] ~= nil then
        --str = str .. "封顶" .. tostring(arr[2])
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
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  \n"    

    str = str .. "玩法: "
    local wanfa = rule.playingmethod
    local strWanfa = {"大花", "小花", "平方花15台起翻", "平方花25台起翻", "虫草花25台起翻", "平方花35台起翻", "平方花50台起翻", "虫草花35台起翻", "虫草花50台起翻"}
    str = str .. strWanfa[tonumber(wanfa) + 1] .. "    "
    
    if rule.maxinning then
        str = str .. "局数: " .. rule.maxinning .. "局\n"
    else
        str = str .. "300条\n"
    end

    str = str .. "玩法选择: "
    if string.sub(rule.ext, 1, 1) == "1" then
        str = str .. "只碰不吃\t"
    end

    if string.sub(rule.ext, 2, 2) == "1" then
        str = str .. "换三张   "
    end

    local JiaoZi = string.sub(rule.ext, 3, 3)  --交子
    if JiaoZi == "0" then   
    elseif JiaoZi == "1" then
        str = str .. "交子50\t"
    elseif JiaoZi == "2" then
        str = str .. "交子200\t"
    elseif JiaoZi == "3" then
        str = str .. "交子500\t"
    elseif JiaoZi == "4" then
        str = str .. "交子1000\t"
    end

    if string.sub(rule.ext, 4, 4) == "1" then
        str = str .. "剩八张\t"
    else
        str = str .. "全摸完\t"
    end

    if string.sub(rule.ext, 5, 5) == "1" then
        str = str .. "四财神杠\t"
    end

    --封顶
    local arr = string.split(rule.ext, ".")
    if arr[2] ~= nil then
        --str = str .. "封顶" .. tostring(arr[2])
    end
    return str
end

--玩法描述
function MahjongCreateRoom.ChangeRuleDescInTable(rule)
    local str = ""
    
    str = str .. "底分" .. tostring(rule.basechip) .. "分  "
    str = str .. "准入分" .. tostring(rule.inchip) .. "  "
    str = str .. "踢出分" .. tostring(rule.outchip) .. "  \n"    

    str = str .. "玩法: "
    local wanfa = rule.playingmethod
    local strWanfa = {"大花", "小花", "平方花15台起翻", "平方花25台起翻", "虫草花25台起翻", "平方花35台起翻", "平方花50台起翻", "虫草花35台起翻", "虫草花50台起翻"}
    str = str .. strWanfa[tonumber(wanfa) + 1] .. "    "

    str = str .. "玩法选择: "
    if string.sub(rule.ext, 1, 1) == "1" then
        str = str .. "只碰不吃\t"
    end

    if string.sub(rule.ext, 2, 2) == "1" then
        str = str .. "换三张   "
    end

    local JiaoZi = string.sub(rule.ext, 3, 3)  --交子
    if JiaoZi == "0" then   
    elseif JiaoZi == "1" then
        str = str .. "交子50\t"
    elseif JiaoZi == "2" then
        str = str .. "交子200\t"
    elseif JiaoZi == "3" then
        str = str .. "交子500\t"
    elseif JiaoZi == "4" then
        str = str .. "交子1000\t"
    end

    if string.sub(rule.ext, 4, 4) == "1" then
        str = str .. "剩八张\t"
    else
        str = str .. "全摸完\t"
    end

    if string.sub(rule.ext, 5, 5) == "1" then
        str = str .. "四财神杠\t"
    end

    --封顶
    local arr = string.split(rule.ext, ".")
    if arr[2] ~= nil then
        --str = str .. "封顶" .. tostring(arr[2])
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
    local wanfa = rule.playingmethod
    local strWanfa = {"大花", "小花", "平方花15台起翻", "平方花25台起翻", "虫草花25台起翻", "平方花35台起翻", "平方花50台起翻", "虫草花35台起翻", "虫草花50台起翻"}
    str = str .. strWanfa[tonumber(wanfa) + 1] .. "    "
    
    if rule.maxinning then
        str = str .. "局数: " .. rule.maxinning .. "局  "
    else
        str = str .. "300条  "
    end

    str = str .. "玩法选择: "
    if string.sub(rule.ext, 1, 1) == "1" then
        str = str .. "只碰不吃  "
    end

    if string.sub(rule.ext, 2, 2) == "1" then
        str = str .. "换三张   "
    end

    local JiaoZi = string.sub(rule.ext, 3, 3)  --交子
    if JiaoZi == "0" then   
    elseif JiaoZi == "1" then
        str = str .. "交子50  "
    elseif JiaoZi == "2" then
        str = str .. "交子200  "
    elseif JiaoZi == "3" then
        str = str .. "交子500  "
    elseif JiaoZi == "4" then
        str = str .. "交子1000  "
    end

    if string.sub(rule.ext, 4, 4) == "1" then
        str = str .. "剩八张  "
    else
        str = str .. "全摸完  "
    end

    if string.sub(rule.ext, 5, 5) == "1" then
        str = str .. "四财神杠  "
    end

    --封顶
    local arr = string.split(rule.ext, ".")
    if arr[2] ~= nil then
        --str = str .. "封顶" .. tostring(arr[2])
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

return MahjongCreateRoom