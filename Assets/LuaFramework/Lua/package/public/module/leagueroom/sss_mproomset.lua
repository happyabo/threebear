function NewSSSMPRoomSet()

local Room_Request_Data = require("package.public.model.Room_Request_Data")
local ModuleCache = ModuleCache
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName






local SSSMPRoomSet = {}





function SSSMPRoomSet:Init(viewroot)

    self.viewroot=viewroot
    self.gameInfoList=viewroot.gameInfoList
    self.root=viewroot.root

end



function SSSMPRoomSet:InitSSS_MPUI()
    self.gameInfoList[Room_Request_Data.GameType.SSSMP] = GetComponentWithPath(self.root, "BG/SSSMP",ComponentTypeName.Transform).gameObject

    -- 人数
    self.SSS_MPPlayerCountToggle = {}
    self.SSS_MPPlayerCount = {2, 4, 6, 8}
    for i = 1, 4 do
        self.SSS_MPPlayerCountToggle[i] = GetComponentWithPath(self.root,
                                           string.format("BG/SSSMP/ScrollRect/V/C/RenShu/Toggle_%d", i),
                                           ComponentTypeName.Toggle)
        self.SSS_MPPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.SSS_MPPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self.viewroot:SetRoomScore(Game_Data.GameID.SSSMP)
            end)
    end

    -- 局数
    self.SSS_MPMaxCountToggle = {}
    self.SSS_MPMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.SSS_MPMaxCountToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/SSSMP/ScrollRect/V/C/JuShu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end

    -- 选牌时间
    self.SSS_MPChooseTimeToggle = {}
    self.SSS_MPChooseTime = {0, 1, 2}
    for i = 1, 3 do
        self.SSS_MPChooseTimeToggle[i] = GetComponentWithPath(self.root,
        string.format("BG/SSSMP/ScrollRect/V/C/xuanpaishijian/Toggle_%d", i),
        ComponentTypeName.Toggle)
    end


    -- 子游戏类型
    self.SSS_MPChildGameList = {}
    self.SSS_MPChildGameTypeParent = GetComponentWithPath(self.root, "BG/SSSMP/childGameType", ComponentTypeName.Transform)
    self.SSS_MPChildGameItem =
        GetComponentWithPath(self.root, "BG/SSSMP/childGameType/Item", ComponentTypeName.Transform).gameObject



    -- 桌子数量
    self.SSS_MPDeskCountToggle = {}
    self.SSS_MPDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.SSS_MPDeskCountToggle[i] = GetComponentWithPath(self.root,
                                         string.format("BG/SSSMP/ScrollRect/V/C/deskNum/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end

    -- 马牌选择
    self.SSS_MPMPChooseToggle = {}
    for i = 1, 3 do
        self.SSS_MPMPChooseToggle[i] = GetComponentWithPath(self.root,
        string.format("BG/SSSMP/ScrollRect/V/C/mapai/Toggle_%d", i),
        ComponentTypeName.Toggle)
    end


    --多一色选择
    self.SSS_MPDuoyiseToggle = GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/duoyise/Toggle_1",
    ComponentTypeName.Toggle)

    GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/GameRule/Toggle_1/Background", ComponentTypeName.Button).onClick:AddListener(function()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
    end)

    self.SSS_MPVoiceToggle = GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/Yuyin/Toggle_1", ComponentTypeName.Toggle)

    -- 牌桌底分
    self.SSS_MPDiFenInputField = GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/input/DiFen/shuru/input",
                                  ComponentTypeName.InputField)
    -- 牌桌进入分
    self.SSS_MPJoinFenInputField = GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/input/ZhunRu/shuru/input",
                                    ComponentTypeName.InputField)
    -- 踢出
    self.SSS_MPOutFenInputField = GetComponentWithPath(self.root, "BG/SSSMP/ScrollRect/V/C/input/out/shuru/input",
                                   ComponentTypeName.InputField)
    local value = tonumber(self.SSS_MPDiFenInputField.text)
    self.SSS_MPJoinFenInputField.text = "" .. value * 120
    self.SSS_MPOutFenInputField.text = "" .. value * 30
    self.SSS_MPDiFenInputField.onEndEdit:RemoveAllListeners()
    self.SSS_MPDiFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSS_MPDifenChange(value)
        Util.SetFieldInputWrap(self.SSS_MPDiFenInputField)
        Util.SetFieldInputWrap(self.SSS_MPJoinFenInputField)
        Util.SetFieldInputWrap(self.SSS_MPOutFenInputField)
    end)
    self.SSS_MPOutFenInputField.onEndEdit:RemoveAllListeners()
    self.SSS_MPOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSS_MPOutScoreChange(value)
        Util.SetFieldInputWrap(self.SSS_MPOutFenInputField)
    end)
    self.SSS_MPJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.SSS_MPJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSS_MPJoinScoreChange(value)
        Util.SetFieldInputWrap(self.SSS_MPJoinFenInputField)
        Util.SetFieldInputWrap(self.SSS_MPOutFenInputField)
    end)

end

function SSSMPRoomSet:InitSSS_MPChildGame(modelData)
    self:HideSSS_MPChildGame()
    self.SSS_MPChildList = modelData.GetChildList(Room_Request_Data.GameType.SSSMP)
    if self.SSS_MPChildList then
        for i = 1, #self.SSS_MPChildList do
            local item = self.SSS_MPChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.SSS_MPChildGameItem,
                           self.SSS_MPChildGameTypeParent.gameObject)
                self.SSS_MPChildGameList[i] = item
            end
            item.name = tostring(self.SSS_MPChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.SSS_MPChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.SSS_MPChildList[i].status == 0)
        end
        if self.viewroot.SSS_MPChildGameType then
            self:ShowSSS_MPChildGameIcon(self.viewroot.SSS_MPChildGameType)
        else
            self:ShowSSS_MPChildGameIcon(self.SSS_MPChildList[1].subgameid)
        end
    end
end

function SSSMPRoomSet:On_SSS_MPDifenChange(value)
    self.viewroot:SetRoomScore(Game_Data.GameID.SSSMP)
end

function SSSMPRoomSet:On_SSS_MPJoinScoreChange(value)

    value = tonumber(value)

    local di, zhunru, tichu = self.viewroot:GetRoomScore(Game_Data.GameID.SSSMP)

    if value and zhunru then
        if value < zhunru then
            self.SSS_MPJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end

end

function SSSMPRoomSet:On_SSS_MPOutScoreChange(value)
    -- 获取当前准入分
    value = tonumber(value)
    local di, zhunru, tichu = self.viewroot:GetRoomScore(Game_Data.GameID.SSSMP)

    if value and tichu then
        if value < tichu then
            self.SSS_MPOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end
end

function SSSMPRoomSet:HideSSS_MPChildGame()
    for i = 1, #self.SSS_MPChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.SSS_MPChildGameList[i], false)
    end
end

function SSSMPRoomSet:ShowSSS_MPChildGameIcon(childGameType)
    self.viewroot.SSS_MPChildGameType = childGameType
    for i = 1, #self.SSS_MPChildGameList do
        local showObj =
            GetComponentWithPath(self.SSS_MPChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.SSS_MPChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.SSS_MPChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.SSS_MPChildIndex = i-1
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end

    -- 重置底分
    local value = self.SSS_MPDiFenInputField.text
    self:On_SSS_MPDifenChange(value)
end

function SSSMPRoomSet:GetSSS_MPDeskCount()
    for i = 1, #self.SSS_MPDeskCountToggle do
        if self.SSS_MPDeskCountToggle[i].isOn then
            return self.SSS_MPDeskCount[i]
        end
    end
    return 1
end

function SSSMPRoomSet:GetSSS_MPRuleDes()
    local rule = {}
    rule.maxinning = self:GetSSS_MPMaxCount()
    rule.gametype = 200
    rule.playingmethod = self:GetSSS_MPPlayingMethod()
    rule.maxnum = self:GetSSS_MPPlayerCount()
    rule.ext = "0"
    rule.basechip = tonumber(self.SSS_MPDiFenInputField.text)
    rule.inchip = tonumber(self.SSS_MPJoinFenInputField.text)
    rule.chashui = tonumber(self.viewroot.chaShuiTxt.text)
    rule.outchip = tonumber(self.SSS_MPOutFenInputField.text)
    rule.rundtime = self:GetSSS_MPChooseTime()
    rule.voicesetting = self.SSS_MPVoiceToggle.isOn and 0 or 1
    ----HelpFun.LogMain('--------------GetSSSRuleDes'..stringutil.table2string (rule))
    return rule
end

-- 游戏桌子描述
function SSSMPRoomSet:GetSSS_MPDeskDes()
    local str = ""

    str = str .. self.SSS_MPDiFenInputField.text .. "分/" 

    if self.SSS_MPChildIndex==0 then
        str=  str .. "无王/" 
    elseif self.SSS_MPChildIndex==1 then
        str=  str .. "有王/" 
    elseif self.SSS_MPChildIndex==2 then
        str=  str .. "百变/"
    end
    if self.SSS_MPDuoyiseToggle.isOn then
        str=  str .. "多一色"
    else
        str=  str .. "无多色"
    end

    return str
end

local SSSMPMethod =
    {
    1, -- 特殊牌型  
    2, -- (0无王 1有王  2百变) 
    3, -- 配牌时间
    4, -- 多一色 
    5, -- 马牌 
    }


function SSSMPRoomSet:GetSSS_MPPlayingMethod()
    local playingmethod = ""
    -- playingmethod = playingmethod .. self.SSSChildIndex .. (self.SSSSpecialToggle.isOn and "1" or "2") .. self:GetSSSMaoDaiModel() .. (self:GetToggleKey(self.SSSZhuangTypeToggle) - 1)
    -- ..self:GetSSSChooseTime()
    playingmethod = playingmethod .. "1".. self.SSS_MPChildIndex .. self:GetSSS_MPChooseTime() ..
    (self.SSS_MPDuoyiseToggle.isOn and "1" or "0")..(self:GetToggleKey(self.SSS_MPMPChooseToggle) - 1)

    UnityLogBlue("马牌Method："..playingmethod)
    return playingmethod
end

function SSSMPRoomSet:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end

function SSSMPRoomSet:GetDaQiangKey(list)
    for i = 1, #list do
        local showObj = GetComponentWithPath(list[i], "Checkmark", ComponentTypeName.Transform).gameObject
        if showObj.activeSelf then
            return i
        end
    end
    return 1
end


function SSSMPRoomSet:GetSSS_MPPlayerCount()
    for i = 1, #self.SSS_MPPlayerCountToggle do
        if self.SSS_MPPlayerCountToggle[i].isOn then
            return self.SSS_MPPlayerCount[i]
        end
    end
    return 2
end

function SSSMPRoomSet:GetSSS_MPMaxCount()
    for i = 1, #self.SSS_MPMaxCountToggle do
        if self.SSS_MPMaxCountToggle[i].isOn then
            return self.SSS_MPMaxCount[i]
        end
    end
    return 4
end

function SSSMPRoomSet:GetSSS_MPChooseTime()
    for i = 1, #self.SSS_MPChooseTimeToggle do
        if self.SSS_MPChooseTimeToggle[i].isOn then
            return self.SSS_MPChooseTime[i]
        end
    end
    return 0
end


return SSSMPRoomSet

end

return NewSSSMPRoomSet
