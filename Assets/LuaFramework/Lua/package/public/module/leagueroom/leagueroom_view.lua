local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")
local json = require("cjson")

--- @class LeagueRoomView : View
local LeagueRoomView = class("LeagueRoomView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local atlasPath = "public/module/hall/public_hall.atlas"
local gameIconAtlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local stringutil = require("util.string_util")

-- LeagueRoomView.SSSMPRoomSet = require("package.public.module.leagueroom.sss_mproomset")()

-- LeagueRoomView.AdaptScreen = true
function LeagueRoomView:initialize(...)
    View.initialize(self, "public/module/leagueroom/public_leagueroom.prefab", "Public_LeagueRoom")

    self.BG = GetComponentWithPath(self.root, "BG", ComponentTypeName.Transform).gameObject
    -- 返回
    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.chaShuiTxt = GetComponentWithPath(self.root, "BG/ChaShuiPart/ChaShui/content", ComponentTypeName.Text)
    self.CreateRoomBtn =
        GetComponentWithPath(self.root, "BG/Bottom/CreateRoomBtn", ComponentTypeName.Transform).gameObject
    self.CreateSRoomBtn =
        GetComponentWithPath(self.root, "BG/Bottom/CreateSRoomBtn", ComponentTypeName.Transform).gameObject
    self.chaShuiPrompt = GetComponentWithPath(self.root, "BG/ChaShuiPart/prompt", ComponentTypeName.Text)

    -- 游戏类型父对像
    self.gameListParent = GetComponentWithPath(self.root, "BG/GameList/V/C", ComponentTypeName.Transform).gameObject
    self.gameList = {}
    self.gameItem = GetComponentWithPath(self.root, "BG/GameList/V/C/1", ComponentTypeName.Transform).gameObject
    self.gameListParentRec = GetComponentWithPath(self.root, "BG/GameList/V/C", ComponentTypeName.RectTransform)

    -- 游戏
    self.gameInfoList = {}

    ModuleCache.ComponentUtil.SafeSetActive(self.gameItem, false)

    self.bgobj = GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject

    self.setteaBtn = GetComponentWithPath(self.root, "BG/ChaShuiPart/SetBtn", ComponentTypeName.Transform).gameObject

    -- self.SSSMPRoomSet:Init(self)
    -- self.SSSMPRoomSet:InitSSS_MPUI()

    self:InitSSSUI()
    self:InitDouNiuUI()
    self:InitZJHUI()
    self:InitPDKUI()
    -- UpdateBeat:Add(self.OnInputDiFenChange, self)

    self:ReadPrefs()

    -- 创建房间的规则列表
    self.gameRules = {}
    self.gameRules[Game_Data.GameID.DGN] = require("package.public.module.leagueroom.leagueroom_bullfight") -- 斗公牛的 --预制在类里面加载
	self.gameRules[Game_Data.GameID.WZMJ] = require("package.public.module.leagueroom.leagueroom_wzmj")     -- 温州麻将 --预制在类里面加载
    self.gameRules[Game_Data.GameID.YQMJ] = require("package.public.module.leagueroom.leagueroom_yqmj")     -- 乐清麻将 --预制在类里面加载
    self.gameRules[Game_Data.GameID.SCMJ] = require("package.public.module.leagueroom.leagueroom_scmj")     -- 四川麻将 --预制在类里面加载
    self.gameRules[Game_Data.GameID.SGD] = require("package.public.module.leagueroom.leagueroom_sgd")
    self.gameRules[Game_Data.GameID.MPQZ] = require("package.public.module.leagueroom.leagueroom_mpqz")

end

function LeagueRoomView:OnInputDiFenChange()
end

function LeagueRoomView:InitSSSUI()
    self.gameInfoList[Game_Data.GameID.SSS] =
        GetComponentWithPath(self.root, "BG/SSS", ComponentTypeName.Transform).gameObject

    -- 人数
    self.SSSPlayerCountToggle = {}
    self.SSSPlayerCount = {2, 3, 4, 7}
    for i = 1, 4 do
        self.SSSPlayerCountToggle[i] = GetComponentWithPath(self.root,
                                           string.format("BG/SSS/ScrollRect/V/C/RenShu/Toggle_%d", i),
                                           ComponentTypeName.Toggle)
        self.SSSPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.SSSPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self:SetRoomScore(Game_Data.GameID.SSS)
            end)
    end
    self.SSSPlayerCountRoot = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/RenShu",
                                  ComponentTypeName.Transform).gameObject

    -- 马牌人数
    self.SSS_MPPlayerCountToggle = {}
    self.SSS_MPPlayerCount = {2, 4, 6, 8}
    for i = 1, 4 do
        self.SSS_MPPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format(
                                              "BG/SSS/ScrollRect/V/C/MP_RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
        self.SSS_MPPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.SSS_MPPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self:SetRoomScore(Game_Data.GameID.SSS)
            end)
    end
    self.SSS_MPPlayerCountRoot = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/MP_RenShu",
                                     ComponentTypeName.Transform).gameObject

    -- 局数
    self.SSSMaxCountToggle = {}
    self.SSSMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.SSSMaxCountToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/SSS/ScrollRect/V/C/JuShu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end

    -- 选牌时间
    self.SSSChooseTimeToggle = {}
    self.SSSChooseTime = {0, 1, 2}
    for i = 1, 3 do
        self.SSSChooseTimeToggle[i] = self.CachedComponents["sss_xuanpai_" .. i]
    end

    -- 马牌玩法
    self.SSS_MPWanfaToggle = {}
    self.SSS_MPWanfa = {0, 1, 2}
    for i = 1, 3 do
        self.SSS_MPWanfaToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/SSS/ScrollRect/V/C/MP_wanfa/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
        self.SSS_MPWanfaToggle[i].onValueChanged:AddListener(
            function(b)
                self:SetRoomScore(Game_Data.GameID.SSS)
            end)
    end
    self.SSS_MPWanfaRoot =
        GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/MP_wanfa", ComponentTypeName.Transform).gameObject

    -- 马牌选择
    self.SSS_MPMPChooseToggle = {}
    for i = 1, 3 do
        self.SSS_MPMPChooseToggle[i] = GetComponentWithPath(self.root, string.format(
                                           "BG/SSS/ScrollRect/V/C/MP_mapai/Toggle_%d", i), ComponentTypeName.Toggle)
    end
    self.SSS_MPMPChooseRoot = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/MP_mapai",
                                  ComponentTypeName.Transform).gameObject

    -- 马牌多一色选择
    self.SSS_MPDuoyiseToggle = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/MP_duoyise/Toggle_1",
                                   ComponentTypeName.Toggle)
    self.SSS_MPDuoyiseRoot = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/MP_duoyise",
                                 ComponentTypeName.Transform).gameObject

    -- 子游戏类型
    self.SSSChildGameList = {}
    self.SSSChildGameTypeParent = GetComponentWithPath(self.root, "BG/SSS/childGameType", ComponentTypeName.Transform)
    self.SSSChildGameItem =
        GetComponentWithPath(self.root, "BG/SSS/childGameType/Item", ComponentTypeName.Transform).gameObject

    -- 猫代
    self.SSSMaoDaiToggle = {}
    for i = 1, 3 do
        self.SSSMaoDaiToggle[i] = GetComponentWithPath(self.root,
                                      string.format("BG/SSS/ScrollRect/V/C/maodai/Toggle_%d", i),
                                      ComponentTypeName.Toggle)
    end
    self.SSSMaoDaiRoot =
        GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/maodai", ComponentTypeName.Transform).gameObject

    -- 特殊牌型
    self.SSSSpecialToggle = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/GameRule/Toggle_1",
                                ComponentTypeName.Toggle)
    self.SSSSpecialRoot =
        GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/GameRule", ComponentTypeName.Transform).gameObject

    -- 桌子数量
    self.SSSDeskCountToggle = {}
    self.SSSDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.SSSDeskCountToggle[i] = GetComponentWithPath(self.root,
                                         string.format("BG/SSS/ScrollRect/V/C/deskNum/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end

    -- 牌桌底分
    self.SSSDiFenInputField = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/input/DiFen/shuru/input",
                                  ComponentTypeName.InputField)
    -- 牌桌进入分
    self.SSSJoinFenInputField = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/input/ZhunRu/shuru/input",
                                    ComponentTypeName.InputField)
    -- 踢出
    self.SSSOutFenInputField = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/input/out/shuru/input",
                                   ComponentTypeName.InputField)
    local value = tonumber(self.SSSDiFenInputField.text)
    self.SSSJoinFenInputField.text = "" .. value * 120
    self.SSSOutFenInputField.text = "" .. value * 30
    self.SSSDiFenInputField.onEndEdit:RemoveAllListeners()
    self.SSSDiFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSSDifenChange(value)
        Util.SetFieldInputWrap(self.SSSDiFenInputField)
        Util.SetFieldInputWrap(self.SSSJoinFenInputField)
        Util.SetFieldInputWrap(self.SSSOutFenInputField)
    end)
    self.SSSOutFenInputField.onEndEdit:RemoveAllListeners()
    self.SSSOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSSOutScoreChange(value)
        Util.SetFieldInputWrap(self.SSSOutFenInputField)
    end)
    self.SSSJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.SSSJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_SSSJoinScoreChange(value)
        Util.SetFieldInputWrap(self.SSSJoinFenInputField)
        Util.SetFieldInputWrap(self.SSSOutFenInputField)
    end)

    -- 语音设置
    self.SSSVoiceToggle = GetComponentWithPath(self.root, "BG/SSS/ScrollRect/V/C/Yuyin/Toggle_1",
                              ComponentTypeName.Toggle)

end

function LeagueRoomView:RefreshSSSToggleRoot()
    ModuleCache.ComponentUtil.SafeSetActive(self.SSSSpecialRoot, self.SSSChildGameType <= SSS_Define.SubGame.Shoot_16)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSSMaoDaiRoot, self.SSSChildGameType <= SSS_Define.SubGame.Shoot_16)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSS_MPDuoyiseRoot, self.SSSChildGameType == SSS_Define.SubGame.MP)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSS_MPMPChooseRoot, self.SSSChildGameType == SSS_Define.SubGame.MP)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSS_MPWanfaRoot, self.SSSChildGameType == SSS_Define.SubGame.MP)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSS_MPPlayerCountRoot, self.SSSChildGameType == SSS_Define.SubGame.MP)
    ModuleCache.ComponentUtil.SafeSetActive(self.SSSPlayerCountRoot,
        self.SSSChildGameType <= SSS_Define.SubGame.Shoot_16)

end

function LeagueRoomView:InitSSSChildGame(modelData)
    self:HideSSSChildGame()
    self.SSSChildList = modelData.GetChildList(Room_Request_Data.GameType.SSS)
    if self.SSSChildList then
        for i = 1, #self.SSSChildList do
            local item = self.SSSChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.SSSChildGameItem,
                           self.SSSChildGameTypeParent.gameObject)
                self.SSSChildGameList[i] = item
            end
            item.name = tostring(self.SSSChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.SSSChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.SSSChildList[i].status == 0)
        end
        if self.SSSChildGameType then
            self:ShowSSSChildGameIcon(self.SSSChildGameType)
        else
            self:ShowSSSChildGameIcon(self.SSSChildList[1].subgameid)
        end
    end
end

-- 十三水底分改变
-- value -底分值
function LeagueRoomView:On_SSSDifenChange(value)
    self:SetRoomScore(Game_Data.GameID.SSS)
end

-- 十三水准入分改动
function LeagueRoomView:On_SSSJoinScoreChange(value)

    value = tonumber(value)

    if value==nil then
        self:SetRoomScore(Game_Data.GameID.SSS)
        return
    end



    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.SSS)

    if value and zhunru then
        if value < zhunru then
            self.SSSJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end


end

-- 十三水踢出分改动
function LeagueRoomView:On_SSSOutScoreChange(value)
    -- 获取当前准入分
    value = tonumber(value)

    if value==nil then
        self:SetRoomScore(Game_Data.GameID.SSS)
        return
    end


    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.SSS)

    if value and tichu then
        if value < tichu then
            self.SSSOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end
end

function LeagueRoomView:SetRoomScore(gameid)
    if gameid == Game_Data.GameID.SSS then
        local di, zhunru, tichu = self:GetRoomScore(gameid)
        if di and zhunru and tichu then
            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            if self.SSSDiFenInputField.text ~= di then
                self.SSSDiFenInputField.text = di
            end

            if self.SSSJoinFenInputField.text ~= zhunru then
                self.SSSJoinFenInputField.text = zhunru
            end

            if self.SSSOutFenInputField.text ~= tichu then
                self.SSSOutFenInputField.text = tichu
            end
        end

    elseif gameid == Game_Data.GameID.DouNiu then

        if self.douNiuChildGameType == nil then
            return
        end

        local subgametype = self.douNiuChildGameType % 100000
        if subgametype == DouNiu_Define.NNBanker_TYPE.DCX then
            local zuidi, fengding, zhunru, tichu = self:GetRoomScore(gameid)
            if zuidi and fengding and zhunru and tichu then
                zuidi = tostring(zuidi)
                fengding = tostring(fengding)
                zhunru = tostring(zhunru)
                tichu = tostring(tichu)

                if self.DouNiuZuidiInputFieldList[1].text ~= zuidi then
                    self.DouNiuZuidiInputFieldList[1].text = zuidi
                end

                if self.DouNiuZuidiInputFieldList[2].text ~= fengding then
                    self.DouNiuZuidiInputFieldList[2].text = fengding
                end

                if self.DouNiuZuidiInputFieldList[3].text ~= zhunru then
                    self.DouNiuZuidiInputFieldList[3].text = zhunru
                end

                if self.DouNiuZuidiInputFieldList[4].text ~= tichu then
                    self.DouNiuZuidiInputFieldList[4].text = tichu
                end
            end

        else
            local di, zhunru, tichu = self:GetRoomScore(gameid)
            if di and zhunru and tichu then
                di = tostring(di)
                zhunru = tostring(zhunru)
                tichu = tostring(tichu)
                if self.DouNiuDiFenInputField.text ~= di then
                    self.DouNiuDiFenInputField.text = di
                end
                if self.DouNiuJoinFenInputField.text ~= zhunru then
                    self.DouNiuJoinFenInputField.text = zhunru
                end
                if self.DouNiuOutFenInputField.text ~= tichu then
                    self.DouNiuOutFenInputField.text = tichu
                end
            end
        end

    elseif gameid == Game_Data.GameID.ZJH then
        local di, zhunru, tichu = self:GetRoomScore(gameid)
        if di and zhunru and tichu then
            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            if self.ZJHDenFenInputField.text ~= di then
                self.ZJHDenFenInputField.text = di
            end
            if self.ZJHJoinFenInputField.text ~= zhunru then
                self.ZJHJoinFenInputField.text = zhunru
            end
            if self.ZJHOutFenInputField.text ~= tichu then
                self.ZJHOutFenInputField.text = tichu
            end
        end

    elseif gameid == Game_Data.GameID.PDK then
        local di, zhunru, tichu = self:GetRoomScore(gameid)
        if di and zhunru and tichu then
            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            if self.PDKDiFenInputField.text ~= di then
                self.PDKDiFenInputField.text = di
            end
            if self.PDKJoinFenInputField.text ~= zhunru then
                self.PDKJoinFenInputField.text = zhunru
            end
            if self.PDKOutFenInputField.text ~= tichu then
                self.PDKOutFenInputField.text = tichu
            end
        end

    elseif gameid == Game_Data.GameID.SSSMP then
        if true then
            return
        end
        local di, zhunru, tichu = self:GetRoomScore(gameid)
        if di and zhunru and tichu then
            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            if self.SSSMPRoomSet.SSS_MPDiFenInputField.text ~= di then
                self.SSSMPRoomSet.SSS_MPDiFenInputField.text = di
            end

            if self.SSSMPRoomSet.SSS_MPJoinFenInputField.text ~= zhunru then
                self.SSSMPRoomSet.SSS_MPJoinFenInputField.text = zhunru
            end

            if self.SSSMPRoomSet.SSS_MPOutFenInputField.text ~= tichu then
                self.SSSMPRoomSet.SSS_MPOutFenInputField.text = tichu
            end
        end
    elseif gameid == Game_Data.GameID.DGN then
        local di, zhunru, tichu, zuidiguodi, zuidixiazhu, shemen = self:GetRoomScore(gameid)
        if di and zhunru and tichu and zuidiguodi and zuidixiazhu and shemen then
            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            zuidiguodi = tostring(zuidiguodi)
            zuidixiazhu = tostring(zuidixiazhu)
            shemen = tostring(shemen)

            local gamerule = self.gameRules[Game_Data.GameID.DGN]

            if gamerule.DouNiuDiFenInputField.text ~= di then
                gamerule.DouNiuDiFenInputField.text = di
            end

            if gamerule.DouNiuJoinFenInputField.text ~= zhunru then
                gamerule.DouNiuJoinFenInputField.text = zhunru
            end

            if gamerule.DouNiuOutFenInputField.text ~= tichu then
                gamerule.DouNiuOutFenInputField.text = tichu
            end

            if gamerule.DouNiuDiFenLowInputField.text ~= zuidiguodi then
                gamerule.DouNiuDiFenLowInputField.text = zuidiguodi
            end

            if gamerule.DouNiuBetInputField.text ~= zuidixiazhu then
                gamerule.DouNiuBetInputField.text = zuidixiazhu
            end

            if gamerule.DouNiuShotScoreInputField.text ~= shemen then
                gamerule.DouNiuShotScoreInputField.text = shemen
            end
        end

    elseif gameid == Game_Data.GameID.SGD then
        local zuidi, fengding, zhunru, tichu = self:GetRoomScore(gameid)
        if zuidi and fengding and zhunru and tichu then
            zuidi = tostring(zuidi)
            fengding = tostring(fengding)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)

            local gamerule = self.gameRules[Game_Data.GameID.SGD]

            if gamerule.SGDZuidiInputField.text ~= zuidi then
                gamerule.SGDZuidiInputField.text = zuidi
            end

            if gamerule.SGDFengdingInputField.text ~= fengding then
                gamerule.SGDFengdingInputField.text = fengding
            end

            if gamerule.SGDJoinFenInputField.text ~= zhunru then
                gamerule.SGDJoinFenInputField.text = zhunru
            end

            if gamerule.SGDOutFenInputField.text ~= tichu then
                gamerule.SGDOutFenInputField.text = tichu
            end
        end

    elseif gameid == Game_Data.GameID.MPQZ then

        local gamerule = self.gameRules[Game_Data.GameID.MPQZ]

        if gamerule.MPQZChildGameType == nil then
            return
        end

        local di, zhunru, tichu = self:GetRoomScore(gameid)
        if di and zhunru and tichu then


            di = tostring(di)
            zhunru = tostring(zhunru)
            tichu = tostring(tichu)
            if gamerule.MPQZDiFenInputField.text ~= di then
                gamerule.MPQZDiFenInputField.text = di
            end
            if gamerule.MPQZJoinFenInputField.text ~= zhunru then
                gamerule.MPQZJoinFenInputField.text = zhunru
            end
            if gamerule.MPQZOutFenInputField.text ~= tichu then
                gamerule.MPQZOutFenInputField.text = tichu
            end
        end


    end

end

function LeagueRoomView:GetRoomScore(gameid)

    if gameid == Game_Data.GameID.SSS then
        if self.SSSChildGameType == nil then
            return
        end
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.SSS]
        if roomscoredata then
            local subgametype = self.SSSChildGameType
            local renshu, beishudata
            if subgametype < SSS_Define.SubGame.MP then
                renshu = self.SSSPlayerCount[self:GetToggleKey(self.SSSPlayerCountToggle)]
                beishudata = roomscoredata[tostring(subgametype)][renshu]
            else
                renshu = self.SSS_MPPlayerCount[self:GetToggleKey(self.SSS_MPPlayerCountToggle)]
                beishudata = roomscoredata[tostring(subgametype)][self:GetToggleKey(self.SSS_MPWanfaToggle)][renshu]
            end
            if beishudata then
                local zhunrubeishu = beishudata[1]
                local tichubeishu = beishudata[2]
                local di = tonumber(self.SSSDiFenInputField.text)
                di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                local zhunru = di * zhunrubeishu
                local tichu = di * tichubeishu
                return di, zhunru, tichu
            end
        end

    elseif gameid == Game_Data.GameID.DouNiu then
        if self.douNiuChildGameType == nil then
            return
        end
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.DouNiu]
        if roomscoredata then
            local subgametype = self.douNiuChildGameType % 100000

            if subgametype == DouNiu_Define.NNBanker_TYPE.DCX then
                local niutype = self.DouNiuFanBeiToggle[3].isOn and 2 or 1
                local beishudata = roomscoredata[tostring(subgametype)][niutype]
                if beishudata and beishudata ~= json.null then
                    local fengdingbeishu = beishudata["1"]
                    local zhunrubeishu = beishudata["2"]
                    local tichubeishu = beishudata["3"]

                    local zuidi = tonumber(self.DouNiuZuidiInputFieldList[1].text)

                    zuidi = self:GetRoomScoreDi(zuidi, beishudata.RoomBaseChipType)

                    local fengding = zuidi * fengdingbeishu
                    local zhunru = fengding * zhunrubeishu
                    local tichu = zuidi * tichubeishu
                    return zuidi, fengding, zhunru, tichu
                end

            else

                local niutype = self.DouNiuFanBeiToggle[3].isOn and 2 or 1
                local renshu = self:GetToggleKey(self.DouNiuPlayerCountToggle)
                local beishudata = roomscoredata[tostring(subgametype)][niutype][renshu]
                if beishudata and beishudata ~= json.null then
                    local zhunrubeishu = beishudata[1]
                    local tichubeishu = beishudata[2]
                    if subgametype == DouNiu_Define.NNBanker_TYPE.ShowCardBanker then
                        if self.DouNiuLaiziToggle[1].isOn or self.DouNiuLaiziToggle[2].isOn then
                            zhunrubeishu = beishudata[3]
                            tichubeishu = beishudata[4]
                        end
                    end

                    local di = tonumber(self.DouNiuDiFenInputField.text)
                    di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                    local zhunru = di * zhunrubeishu
                    local tichu = di * tichubeishu
                    return di, zhunru, tichu
                end

            end

        end
    elseif gameid == Game_Data.GameID.ZJH then
        if self.ZJHChildGameType == nil then
            return
        end

        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.ZJH]
        if roomscoredata then
            local subgametype = self.ZJHChildGameType % 100000
            local renshu = self.ZJHPlayerCount[self:GetToggleKey(self.ZJHPlayerCountToggle)]
            local beishudata = roomscoredata[tostring(subgametype)][renshu]
            if beishudata then
                local zhunrubeishu = beishudata[1]
                local tichubeishu = beishudata[2]
                local di = tonumber(self.ZJHDenFenInputField.text)
                di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                local xifen = 0
                if self.ZJHWanfaToggle[1].isOn then
                    xifen = xifen + roomscoredata.TonghuashunXifen * di
                end
                if self.ZJHWanfaToggle[2].isOn then
                    xifen = xifen + roomscoredata.BaoziXifen * di
                end

                local zhunru = di * zhunrubeishu + xifen
                local tichu = di * tichubeishu
                return di, zhunru, tichu
            end

        end

    elseif gameid == Game_Data.GameID.PDK then
        if self.PDKChildGameType == nil then
            return
        end
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.PDK]
        if roomscoredata then
            local beishudata = roomscoredata.RoomScore
            if beishudata then
                local zhunrubeishu = beishudata[1]
                local tichubeishu = beishudata[2]
                local di = tonumber(self.PDKDiFenInputField.text)
                di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                local zhunru = di * zhunrubeishu
                local tichu = di * tichubeishu
                return di, zhunru, tichu

            end

        end

    elseif gameid == Game_Data.GameID.SSSMP then
        if true then

            return
        end
        local roomscoredata = Game_Data.RoomScore[Game_Data.GameID.SSSMP]
        if roomscoredata then
            local subgametype = self.SSS_MPChildGameType % 100000
            local renshu = self.SSSMPRoomSet.SSS_MPPlayerCount[self:GetToggleKey(
                               self.SSSMPRoomSet.SSS_MPPlayerCountToggle)]
            local beishudata = roomscoredata[subgametype][renshu]
            if beishudata then
                local zhunrubeishu = beishudata[1]
                local tichubeishu = beishudata[2]
                local di = tonumber(self.SSSMPRoomSet.SSS_MPDiFenInputField.text)
                di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                local zhunru = di * zhunrubeishu
                local tichu = di * tichubeishu
                return di, zhunru, tichu
            end
        end
    elseif gameid == Game_Data.GameID.DGN then
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.DGN]
        local gamerule = self.gameRules[Game_Data.GameID.DGN]
        if roomscoredata and gamerule then
            local isdianziniu = gamerule.DouNiuFanBeiToggle[3].isOn

            local beishudata = isdianziniu and roomscoredata[DGN_Define.NiuType.DianziNiu] or
                                   roomscoredata[DGN_Define.NiuType.JingdianNiu]
            if beishudata then
                local zuidiguodibeishu = beishudata["1"]
                local zhunrubeishu = beishudata["2"]
                local tichubeishu = beishudata["3"]
                local zuidixiazhubeishu = beishudata["4"]
                local shemenbeishu = beishudata["5"]

                local di = tonumber(gamerule.DouNiuDiFenInputField.text)

                di = self:GetRoomScoreDi(di, beishudata.RoomBaseChipType)

                local zhunru = di * zhunrubeishu
                local tichu = di * tichubeishu
                local zuidiguodi = di * zuidiguodibeishu
                local zuidixiazhu = di * zuidixiazhubeishu
                local shemen = shemenbeishu * 100
                return di, zhunru, tichu, zuidiguodi, zuidixiazhu, shemen
            end
        end

    elseif gameid == Game_Data.GameID.SGD then
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.SGD]
        local gamerule = self.gameRules[Game_Data.GameID.SGD]
        if roomscoredata and gamerule then
            local beishudata = roomscoredata.RoomScore
            if beishudata then
                local fengdingbeishu = beishudata[1]
                local zhunrubeishu = beishudata[2]
                local tichubeishu = beishudata[3]

                local zuidi = tonumber(gamerule.SGDZuidiInputField.text)

                zuidi = self:GetRoomScoreDi(zuidi, roomscoredata.RoomBaseChipType)

                local fengding = zuidi * fengdingbeishu
                local zhunru = zuidi * zhunrubeishu
                local tichu = zuidi * tichubeishu
                return zuidi, fengding, zhunru, tichu

            end
        end
    elseif gameid == Game_Data.GameID.WZMJ then
        return self.modelData.GameScoreConfig[Game_Data.GameID.WZMJ]
    elseif gameid == Game_Data.GameID.YQMJ then
        return self.modelData.GameScoreConfig[Game_Data.GameID.YQMJ]
    elseif gameid == Game_Data.GameID.SCMJ then
        return self.modelData.GameScoreConfig[Game_Data.GameID.SCMJ]
    elseif gameid == Game_Data.GameID.MPQZ then

        local gamerule = self.gameRules[Game_Data.GameID.MPQZ]
        if gamerule.MPQZChildGameType == nil then
            return
        end
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.MPQZ]
        if roomscoredata then
            local niutype = gamerule.MPQZFanBeiToggle[3].isOn and "2" or "1"
            local renshu = self:GetToggleKey(gamerule.MPQZPlayerCountToggle)
            local beishudata = roomscoredata[niutype][renshu]
            if beishudata and beishudata ~= json.null then
                local zhunrubeishu = beishudata[1]
                local tichubeishu = beishudata[2]
                if gamerule.MPQZLaiziToggle[1].isOn or gamerule.MPQZLaiziToggle[2].isOn then
                    zhunrubeishu = beishudata[3]
                    tichubeishu = beishudata[4]
                end

                local di = tonumber(gamerule.MPQZDiFenInputField.text)
                di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                local zhunru = di * zhunrubeishu
                local tichu = di * tichubeishu
                return di, zhunru, tichu
            end

        end
    
    
    end
end

function LeagueRoomView:GetRoomScoreDi(di, ditype)

    local result = di
    local settype=ditype[1]
    local setdefault=ditype[2]
    local setbeishu=ditype[3]


    if settype==1 then
        if result == nil then
            result = setdefault
        end
        if result > setdefault then
            local yu = result % setbeishu
            result = result - yu
            if yu > 0 then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    string.format('亲~分数只能设置为%s的整数倍~',setbeishu))
            end
        end
    elseif settype==2 then
        if result == nil then
            result = setdefault
        end
        if result > setdefault then
            local yu = result % setbeishu
            result = result - yu
            if yu > 0 then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    string.format('亲~分数只能设置为%s的整数倍~',setbeishu))
            end
        elseif result ~= setdefault then
            result = setdefault
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                string.format('亲~分数最低只能设置为%s',setdefault))
        end

    end

    return result






end

function LeagueRoomView:GetBeishuData(gameid)

    if gameid == Game_Data.GameID.DouNiu then
        if self.douNiuChildGameType == nil then
            return
        end
        local roomscoredata = self.modelData.GameScoreConfig[Game_Data.GameID.DouNiu]
        if roomscoredata then
            local subgametype = self.douNiuChildGameType % 100000

            if subgametype == DouNiu_Define.NNBanker_TYPE.DCX then
                local niutype = self.DouNiuFanBeiToggle[3].isOn and 2 or 1
                local beishudata = roomscoredata[tostring(subgametype)][niutype]
                if beishudata and beishudata ~= json.null then
                    local fengdingbeishu = beishudata["1"]
                    local zhunrubeishu = beishudata["2"]
                    local tichubeishu = beishudata["3"]

                    local zuidi = tonumber(self.DouNiuZuidiInputFieldList[1].text)

                    zuidi = self:GetRoomScoreDi(zuidi, beishudata.RoomBaseChipType)

                    local fengding = zuidi * fengdingbeishu
                    local zhunru = fengding * zhunrubeishu
                    local tichu = zuidi * tichubeishu
                    return zuidi, fengding, zhunru, tichu
                end

            else

                local niutype = self.DouNiuFanBeiToggle[3].isOn and 2 or 1
                local renshu = self:GetToggleKey(self.DouNiuPlayerCountToggle)
                local beishudata = roomscoredata[tostring(subgametype)][niutype][renshu]
                if beishudata and beishudata ~= json.null then
                    local zhunrubeishu = beishudata[1]
                    local tichubeishu = beishudata[2]
                    local di = tonumber(self.DouNiuDiFenInputField.text)
                    di = self:GetRoomScoreDi(di, roomscoredata.RoomBaseChipType)

                    local zhunru = di * zhunrubeishu
                    local tichu = di * tichubeishu
                    return di, zhunru, tichu
                end

            end

        end
    end

end


function LeagueRoomView:GameScoreConfig(gameid)
    return self.modelData.GameScoreConfig[gameid]
end



function LeagueRoomView:HideSSSChildGame()
    for i = 1, #self.SSSChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.SSSChildGameList[i], false)
    end
end

function LeagueRoomView:ShowSSSChildGameIcon(childGameType)
    self.SSSChildGameType = childGameType
    self:RefreshSSSToggleRoot()
    for i = 1, #self.SSSChildGameList do
        local showObj =
            GetComponentWithPath(self.SSSChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.SSSChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.SSSChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.SSSChildIndex = i
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end

    -- 重置底分
    local value = self.SSSDiFenInputField.text
    self:On_SSSDifenChange(value)
end

function LeagueRoomView:GetSSSDeskCount()
    for i = 1, #self.SSSDeskCountToggle do
        if self.SSSDeskCountToggle[i].isOn then
            return self.SSSDeskCount[i]
        end
    end
    return 1
end

function LeagueRoomView:GetSSSRuleDes()
    local rule = {}
    rule.maxinning = self:GetSSSMaxCount()
    rule.gametype = 200
    rule.playingmethod = self:GetSSSPlayingMethod()
    rule.maxnum = self:GetSSSPlayerCount()
    rule.ext = "0"
    rule.basechip = tonumber(self.SSSDiFenInputField.text)
    rule.inchip = tonumber(self.SSSJoinFenInputField.text)
    rule.chashui = tonumber(self.chaShuiTxt.text)
    rule.outchip = tonumber(self.SSSOutFenInputField.text)
    rule.rundtime = self:GetSSSChooseTime()
    rule.voicesetting = self.SSSVoiceToggle.isOn and 0 or 1
    ----HelpFun.LogMain('--------------GetSSSRuleDes'..stringutil.table2string (rule))
    return rule
end

-- 游戏桌子描述
function LeagueRoomView:GetSSSDeskDes()

    local str = ""

    if self.SSSChildGameType == SSS_Define.SubGame.MP then

        str = str .. self.SSSDiFenInputField.text .. "分/"

        local mpwanfa = self:GetToggleKey(self.SSS_MPWanfaToggle)

        if mpwanfa == 1 then
            str = str .. "无王/"
        elseif mpwanfa == 2 then
            str = str .. "有王/"
        elseif mpwanfa == 3 then
            str = str .. "百变/"
        end

        if self.SSS_MPDuoyiseToggle.isOn then
            str = str .. "多一色"
        else
            str = str .. "无多色"
        end

    else

        local sssMaoDai = 0
        if self:GetSSSMaoDaiModel() == 1 then
            sssMaoDai = 2
        elseif self:GetSSSMaoDaiModel() == 2 then
            sssMaoDai = 4
        end
        str = str .. self.SSSDiFenInputField.text .. "分/" .. "打枪" ..
                  Room_Request_Data.DaQiangMultiple[self:GetDaQiangKey(self.SSSChildGameList)] .. "倍/" .. sssMaoDai ..
                  "猫"

    end

    return str
end

-- 得到十三水游戏选项
function LeagueRoomView:GetSSSPlayingMethod()
    local playingmethod = ""
    if self.SSSChildGameType == SSS_Define.SubGame.MP then
        local mpwanfa = self:GetToggleKey(self.SSS_MPWanfaToggle) - 1

        playingmethod = playingmethod .. "1" .. mpwanfa .. self:GetSSSChooseTime() ..
                            (self.SSS_MPDuoyiseToggle.isOn and "1" or "0") ..
                            (self:GetToggleKey(self.SSS_MPMPChooseToggle) - 1)
    else
        playingmethod = playingmethod .. self.SSSChildIndex .. (self.SSSSpecialToggle.isOn and "1" or "2") ..
                            self:GetSSSMaoDaiModel() .. "0" .. self:GetSSSChooseTime()
    end

    -- UnityLogError("十三水playingmethod::" .. playingmethod)
    return playingmethod
end

-- 得到当前表的Key
function LeagueRoomView:GetToggleKey(list)
    for i = 1, #list do
        if list[i].isOn then
            return i
        end
    end
    return 1
end

-- 得到打枪的key
function LeagueRoomView:GetDaQiangKey(list)
    for i = 1, #list do
        local showObj = GetComponentWithPath(list[i], "Checkmark", ComponentTypeName.Transform).gameObject
        if showObj.activeSelf then
            return i
        end
    end
    return 1
end

-- 猫代模式
function LeagueRoomView:GetSSSMaoDaiModel()
    for i = 1, #self.SSSMaoDaiToggle do
        if self.SSSMaoDaiToggle[i].isOn then
            if i == 3 then
                return 0
            else
                return i
            end
        end
    end
    return 0
end

-- 人数
function LeagueRoomView:GetSSSPlayerCount()

    if self.SSSChildGameType == SSS_Define.SubGame.MP then
        for i = 1, #self.SSS_MPPlayerCountToggle do
            if self.SSS_MPPlayerCountToggle[i].isOn then
                return self.SSS_MPPlayerCount[i]
            end
        end
    else
        for i = 1, #self.SSSPlayerCountToggle do
            if self.SSSPlayerCountToggle[i].isOn then
                return self.SSSPlayerCount[i]
            end
        end
    end
    return 2
end

-- 局数
function LeagueRoomView:GetSSSMaxCount()
    for i = 1, #self.SSSMaxCountToggle do
        if self.SSSMaxCountToggle[i].isOn then
            return self.SSSMaxCount[i]
        end
    end
    return 4
end

-- 选牌时间
function LeagueRoomView:GetSSSChooseTime()
    for i = 1, #self.SSSChooseTimeToggle do
        if self.SSSChooseTimeToggle[i].isOn then
            return self.SSSChooseTime[i]
        end
    end
    return 0
end

function LeagueRoomView:InitDouNiuUI()
    self.gameInfoList[Room_Request_Data.GameType.DouNiu] = GetComponentWithPath(self.root, "BG/HLNN",
                                                               ComponentTypeName.Transform).gameObject

    -- 人数
    self.DouNiuPlayerCountRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/RenShu",
                                     ComponentTypeName.RectTransform)

    self.DouNiuPlayerCountToggle = {}
    self.DouNiuPlayerCount = {4, 8, 10}
    for i = 1, 3 do
        self.DouNiuPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format(
                                              "BG/HLNN/ScrollRect/V/C/RenShu/Toggle_%d", i), ComponentTypeName.Toggle)
        self.DouNiuPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.DouNiuPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self:SetRoomScore(Game_Data.GameID.DouNiu)
            end)

    end

    -- 桌子数量
    self.DouNiuDeskCountRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/deskNum",
                                   ComponentTypeName.RectTransform)

    self.DouNiuDeskCountToggle = {}
    self.DouNiuDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.DouNiuDeskCountToggle[i] = GetComponentWithPath(self.root, string.format(
                                            "BG/HLNN/ScrollRect/V/C/deskNum/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 局数
    self.DouNiuMaxCountRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/JuShu",
                                  ComponentTypeName.RectTransform)

    self.DouNiuMaxCountToggle = {}
    self.DouNiuMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.DouNiuMaxCountToggle[i] = GetComponentWithPath(self.root,
                                           string.format("BG/HLNN/ScrollRect/V/C/JuShu/Toggle_%d", i),
                                           ComponentTypeName.Toggle)
    end

    -- 翻倍规则

    self.DouNiuFanBeiRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/FanBei",
                                ComponentTypeName.RectTransform)
    self.DouNiuFanBeiToggle = {}
    for i = 1, 4 do
        self.DouNiuFanBeiToggle[i] = GetComponentWithPath(self.root,
                                         string.format("BG/HLNN/ScrollRect/V/C/FanBei/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end

    -- 特殊牌型
    self.DouNiuSpecialTileRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/TeShu",
                                     ComponentTypeName.RectTransform)

    self.DouNiuSpecialTileToggle = {}
    self.DouNiuSpecialTileText = {}
    for i = 1, 11 do
        self.DouNiuSpecialTileToggle[i] = GetComponentWithPath(self.root, string.format(
                                              "BG/HLNN/ScrollRect/V/C/TeShu/grid/%d/Toggle", i),
                                              ComponentTypeName.Toggle)
        self.DouNiuSpecialTileText[i] = GetComponentWithPath(self.root, string.format(
                                            "BG/HLNN/ScrollRect/V/C/TeShu/grid/%d/Toggle/Label", i),
                                            ComponentTypeName.Text)
    end

    self.DouInputFenRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/DiFen",
                               ComponentTypeName.RectTransform)
    -- 牌桌底分
    self.DouNiuDiFenInputField = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/DiFen/difen/input",
                                     ComponentTypeName.InputField)
    -- 牌桌进入分
    self.DouNiuJoinFenInputField = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/DiFen/joinfen/input",
                                       ComponentTypeName.InputField)
    -- 踢出
    self.DouNiuOutFenInputField = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/DiFen/out/input",
                                      ComponentTypeName.InputField)
    local value = tonumber(self.DouNiuDiFenInputField.text)
    self:On_DouNiuDifenChange(value)
    self.DouNiuDiFenInputField.onEndEdit:RemoveAllListeners()
    self.DouNiuDiFenInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuDifenChange(value)
        Util.SetFieldInputWrap(self.DouNiuDiFenInputField)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
        Util.SetFieldInputWrap(self.DouNiuJoinFenInputField)
    end)
    self.DouNiuOutFenInputField.onEndEdit:RemoveAllListeners()
    self.DouNiuOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuOutScoreChange(value)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
    end)
    self.DouNiuJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.DouNiuJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_DouNiuJoinScoreChange(value)
        Util.SetFieldInputWrap(self.DouNiuOutFenInputField)
        Util.SetFieldInputWrap(self.DouNiuJoinFenInputField)
    end)
    -- 牌副

    self.DouNiuPaiFuRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/PaiFu",
                               ComponentTypeName.RectTransform)

    self.DouNiuPaiFuToggle = {}
    for i = 1, 2 do
        self.DouNiuPaiFuToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/HLNN/ScrollRect/V/C/PaiFu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end



    -- 上庄分数

    self.DouNiuShangZhuangScoreRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/ShangZhuang",
                                          ComponentTypeName.RectTransform)

    self.DouNiuShangZhuangScoreToggle = {}
    for i = 1, 4 do
        self.DouNiuShangZhuangScoreToggle[i] = GetComponentWithPath(self.root, string.format(
                                                   "BG/HLNN/ScrollRect/V/C/ShangZhuang/Toggle_%d", i),
                                                   ComponentTypeName.Toggle)
    end

    -- 抢庄倍数

    self.DouNiuQiangZhuangMultipleRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/QiangZhuangBeiShu",
                                             ComponentTypeName.RectTransform)
    self.DouNiuQiangZhuangMultipleToggle = {}
    for i = 1, 4 do
        self.DouNiuQiangZhuangMultipleToggle[i] = GetComponentWithPath(self.root, string.format(
                                                      "BG/HLNN/ScrollRect/V/C/QiangZhuangBeiShu/Toggle_%d", i),
                                                      ComponentTypeName.Toggle)
    end

    self.DouNiuFanBeiToggle[3].onValueChanged:AddListener(function(b)
        self:ShowDounNiuFanBeiRule(b)
    end)

    self.DouNiuFanBeiToggle[4].onValueChanged:AddListener(function(b)
        if b then
            if self.douNiuChildGameType ~= Room_Request_Data.ChildGameType.DOUNIU_DCX then
                self.DouNiuFanBeiToggle[1].isOn=true
                return
            end
        end

        self:RefreshDouNiuToggle()

    end)

    self:ShowDounNiuFanBeiRule()

    -- 子游戏类型
    self.DouNiuChildGameList = {}
    self.DouNiuChildGameTypeParent = GetComponentWithPath(self.root, "BG/HLNN/childGameType/V/C",
                                         ComponentTypeName.Transform)
    self.DouNiuChildGameItem = GetComponentWithPath(self.root, "BG/HLNN/item", ComponentTypeName.Transform).gameObject
    self.childGameTileImage = GetComponentWithPath(self.root, "BG/HLNN/TypeTitle", ComponentTypeName.Image)

    -- 语音设置
    self.DouNiuVoiceRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/Yuyin",
                               ComponentTypeName.RectTransform)

    self.DouNiuVoiceToggle = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/Yuyin/Toggle_1",
                                 ComponentTypeName.Toggle)

    -- 最低下注
    self.DouNiuZuidiRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/Zuidi",
                               ComponentTypeName.RectTransform)
    self.DouNiuZuidiInputFieldList = {}
    for i = 1, 4 do
        self.DouNiuZuidiInputFieldList[i] = GetComponentWithPath(self.root, string.format(
                                                "BG/HLNN/ScrollRect/V/C/Zuidi/%d/shuru/input", i),
                                                ComponentTypeName.InputField)
    end

    self.DouNiuZuidiInputFieldList[1].onEndEdit:RemoveAllListeners()
    self.DouNiuZuidiInputFieldList[1].onEndEdit:AddListener(function(value)
        self:SetRoomScore(Game_Data.GameID.DouNiu)
    end)

    self.DouNiuZuidiInputFieldList[2].onEndEdit:RemoveAllListeners()
    self.DouNiuZuidiInputFieldList[2].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self:SetRoomScore(Game_Data.GameID.DouNiu)
            return
        end

        local zuidi, fengding, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.DouNiu)

        if value and fengding then
            if value < fengding then
                self.DouNiuZuidiInputFieldList[2].text = fengding
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            elseif value > fengding then
                self.DouNiuZuidiInputFieldList[3].text = value * zhunru / fengding

            end
        end
    end)

    self.DouNiuZuidiInputFieldList[3].onEndEdit:RemoveAllListeners()
    self.DouNiuZuidiInputFieldList[3].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self:SetRoomScore(Game_Data.GameID.DouNiu)
            return
        end

        local zuidi, fengding, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.DouNiu)

        local curfengding = tonumber(self.DouNiuZuidiInputFieldList[2].text)

        if value and zhunru and curfengding and fengding then
            local zr = curfengding * zhunru / fengding
            if value < zr then
                self.DouNiuZuidiInputFieldList[3].text = zr
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            end
        end
    end)

    self.DouNiuZuidiInputFieldList[4].onEndEdit:RemoveAllListeners()
    self.DouNiuZuidiInputFieldList[4].onEndEdit:AddListener(function(value)
        value = tonumber(value)

        if value==nil then
            self:SetRoomScore(Game_Data.GameID.DouNiu)
            return
        end

        local zuidi, fengding, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.DouNiu)

        if value and tichu then
            if value < tichu then
                sself.DouNiuZuidiInputFieldList[4].text = tichu
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')
            end
        end
    end)

    -- 癞子设定
    self.DouNiuLaiziRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/Laizi",
                               ComponentTypeName.RectTransform)
    self.DouNiuLaiziToggle = {}
    for i = 1, 2 do
        self.DouNiuLaiziToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/HLNN/ScrollRect/V/C/Laizi/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
        self.DouNiuLaiziToggle[i].onValueChanged:AddListener(
            function(b)
                self:RefrshTeshupaixingShow()
            end)

    end

    -- 暗牌
    self.DouNiuAnpaiRoot = GetComponentWithPath(self.root, "BG/HLNN/ScrollRect/V/C/Anpai",
                               ComponentTypeName.RectTransform)
    self.DouNiuAnpaiToggle = {}
    for i = 1, 2 do
        self.DouNiuAnpaiToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/HLNN/ScrollRect/V/C/Anpai/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end



    self.DouNiuPaiFuToggle[2].onValueChanged:AddListener(function(b)
        if b then
            if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX 
            or self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ then
                if self.DouNiuLaiziToggle[2].isOn then
                    self.DouNiuPaiFuToggle[1].isOn=true
                    self.DouNiuPaiFuToggle[2].isOn=false
                    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                        '亲~癞子玩法只能选择一副牌喔~')
                end
            end

        end
    end)

    self.DouNiuLaiziToggle[2].onValueChanged:AddListener(function(b)
        if b then
            if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX 
            or self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ then
                if self.DouNiuPaiFuToggle[2].isOn then
                    self.DouNiuPaiFuToggle[1].isOn=true
                    self.DouNiuPaiFuToggle[2].isOn=false
                end
            end

        end
        self:SetRoomScore(Game_Data.GameID.DouNiu)
    end)


    self.DouNiuLaiziToggle[1].onValueChanged:AddListener(function(b)
        self:SetRoomScore(Game_Data.GameID.DouNiu)
    end)


end

function LeagueRoomView:RefreshDouNiuToggle()
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuPlayerCountRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuMaxCountRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuDeskCountRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouInputFenRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuPaiFuRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuFanBeiRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuVoiceRoot.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuQiangZhuangMultipleRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuZuidiRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuLaiziRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuAnpaiRoot.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuFanBeiToggle[4].gameObject, self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX)

    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ then
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuQiangZhuangMultipleRoot.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuLaiziRoot.gameObject, true)
        if self.DouNiuLaiziToggle[2].isOn then
            if self.DouNiuPaiFuToggle[2].isOn then
                self.DouNiuPaiFuToggle[1].isOn=true
                self.DouNiuPaiFuToggle[2].isOn=false

            end
        end

    elseif self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX then
        ModuleCache.ComponentUtil.SafeSetActive(self.DouInputFenRoot.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuZuidiRoot.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuLaiziRoot.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuAnpaiRoot.gameObject, true)

        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileRoot.gameObject, not self.DouNiuFanBeiToggle[4].isOn)

        if self.DouNiuLaiziToggle[2].isOn then
            if self.DouNiuPaiFuToggle[2].isOn then
                self.DouNiuPaiFuToggle[1].isOn=true
                self.DouNiuPaiFuToggle[2].isOn=false

            end
        end

    end

end

-- 斗牛底分改变
-- value -底分值
function LeagueRoomView:On_DouNiuDifenChange(value)
    self:SetRoomScore(Game_Data.GameID.DouNiu)
end

-- 斗牛准入分改动
function LeagueRoomView:On_DouNiuJoinScoreChange(value)
    value = tonumber(value)

    if value==nil then
        self:SetRoomScore(Game_Data.GameID.DouNiu)
        return
    end

    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.DouNiu)

    if value and zhunru then
        if value < zhunru then
            self.DouNiuJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')
        end
    end
end

-- 斗牛踢出分改动
function LeagueRoomView:On_DouNiuOutScoreChange(value)
    value = tonumber(value)

    if value==nil then
        self:SetRoomScore(Game_Data.GameID.DouNiu)
        return
    end


    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.DouNiu)

    if value and tichu then
        if value < tichu then
            self.DouNiuOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')

        end
    end
end

function LeagueRoomView:InitDouNiuChildGame(modelData)
    self:HideDouNiuChildGame()
    self.DouNiuChildList = modelData.GetChildList(Room_Request_Data.GameType.DouNiu)
    if self.DouNiuChildList then
        for i = 1, #self.DouNiuChildList do
            local item = self.DouNiuChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.DouNiuChildGameItem,
                           self.DouNiuChildGameTypeParent.gameObject)
                self.DouNiuChildGameList[i] = item
            end
            item.name = tostring(self.DouNiuChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.DouNiuChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.DouNiuChildList[i].status == 0)
        end
        if self.douNiuChildGameType then
            self:ShowNouNiuChildGameIcon(self.douNiuChildGameType)
        else
            self:ShowNouNiuChildGameIcon(self.DouNiuChildList[1].subgameid)
        end
    end
end

function LeagueRoomView:HideDouNiuChildGame()
    for i = 1, #self.DouNiuChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuChildGameList[i], false)
    end
end

function LeagueRoomView:ShowNouNiuChildGameIcon(childGameType)
    self.douNiuChildGameType = childGameType
    for i = 1, #self.DouNiuChildGameList do
        local showObj =
            GetComponentWithPath(self.DouNiuChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.DouNiuChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.DouNiuChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.DouNiuChildIndex = i
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end
    self.childGameTileImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconAtlasPath,
                                         "createlmzz_title" .. childGameType)

    self:SetRoomScore(Game_Data.GameID.DouNiu)
    self:RefreshDouNiuToggle()
    self:RefrshTeshupaixingShow()
    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX then
        self.DouNiuFanBeiToggle[4].isOn=true
    else
        if self.DouNiuFanBeiToggle[4].isOn then
            self.DouNiuFanBeiToggle[1].isOn=true
            self.DouNiuFanBeiToggle[4].isOn=false
        end
    end
end

function LeagueRoomView:ShowDounNiuFanBeiRule(b)
    self:RefrshTeshupaixingShow()

    -- 底分设置
    local value = self.DouNiuDiFenInputField.text
    self:On_DouNiuDifenChange(value)
end

function LeagueRoomView:RefrshTeshupaixingShow()

    for i = 1, 11 do
        if i > 7 then
            ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileToggle[i].transform.parent.gameObject, false)
        end
    end

    if self.DouNiuFanBeiToggle[3].isOn then
        self.DouNiuSpecialTileText[1].text = "五花牛(12倍)"
        self.DouNiuSpecialTileText[2].text = "炸弹牛(14倍)"
        self.DouNiuSpecialTileText[3].text = "五小牛(16倍)"
        self.DouNiuSpecialTileText[4].text = "顺子牛(12倍)"
        self.DouNiuSpecialTileText[5].text = "同花牛(12倍)"
        self.DouNiuSpecialTileText[6].text = "葫芦牛(12倍)"
        self.DouNiuSpecialTileText[7].text = "同花顺(16倍)"
        self.DouNiuSpecialTileText[8].text = "小王牛(12倍)"
        self.DouNiuSpecialTileText[9].text = "大王牛(14倍)"
        self.DouNiuSpecialTileText[10].text = "五炸牛(25倍)"
        self.DouNiuSpecialTileText[11].text = "对王牛(30倍)"
    else
        self.DouNiuSpecialTileText[1].text = "五花牛(5倍)"
        self.DouNiuSpecialTileText[2].text = "炸弹牛(6倍)"
        self.DouNiuSpecialTileText[3].text = "五小牛(8倍)"
        self.DouNiuSpecialTileText[4].text = "顺子牛(5倍)"
        self.DouNiuSpecialTileText[5].text = "同花牛(6倍)"
        self.DouNiuSpecialTileText[6].text = "葫芦牛(6倍)"
        self.DouNiuSpecialTileText[7].text = "同花顺(10倍)"
        self.DouNiuSpecialTileText[8].text = "小王牛(6倍)"
        self.DouNiuSpecialTileText[9].text = "大王牛(7倍)"
        self.DouNiuSpecialTileText[10].text = "五炸牛(13倍)"
        self.DouNiuSpecialTileText[11].text = "对王牛(15倍)"
    end

    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ or self.douNiuChildGameType ==
        Room_Request_Data.ChildGameType.DOUNIU_DCX then
        if self.DouNiuLaiziToggle[1].isOn then
            ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileToggle[8].transform.parent.gameObject, true)
            ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileToggle[9].transform.parent.gameObject, true)
            ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileToggle[11].transform.parent.gameObject, true)

        end

        if self.DouNiuLaiziToggle[2].isOn then
            ModuleCache.ComponentUtil.SafeSetActive(self.DouNiuSpecialTileToggle[10].transform.parent.gameObject, true)
        end

    end

end

function LeagueRoomView:GetDouNiuDeskCount()
    for i = 1, #self.DouNiuDeskCountToggle do
        if self.DouNiuDeskCountToggle[i].isOn then
            return self.DouNiuDeskCount[i]
        end
    end
    return 1
end

function LeagueRoomView:GetDouNiuDeskDes()
    local str = ""
    local childgamedes = "未知"
    local des = self.DouNiuChildList[self.DouNiuChildIndex].name
    if des == "牛牛上庄" then
        childgamedes = "牛上庄"
    elseif des == "固定庄家" then
        childgamedes = "固定庄"
    elseif des == "自由抢庄" then
        childgamedes = "自由庄"
    elseif des == "明牌抢庄" then
        childgamedes = "明牌庄"
    elseif des == "通比牛牛" then
        childgamedes = "通比牛"
    else
        childgamedes = des
    end

    str = str .. self.DouNiuDiFenInputField.text .. "分/" .. childgamedes .. "/" .. self:GetDouNiuNiuNiuDes()

    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX then
        str = "大吃小/" .. self.DouNiuZuidiInputFieldList[1].text .. "~" .. self.DouNiuZuidiInputFieldList[2].text
    end

    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX or self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ then
    str=str..(self.DouNiuLaiziToggle[1].isOn and ".王" or "").. (self.DouNiuLaiziToggle[2].isOn and ".癞" or "")
    end

    return str
end

function LeagueRoomView:GetDouNiuChildName()
    for i = 1, #self.DouNiuChildList do
        if self.DouNiuChildList[i].subgameid == self.douNiuChildGameType then
            return self.DouNiuChildList[i].name
        end
    end
end

function LeagueRoomView:GetDouNiuNiuNiuDes()
    local index = self:GetToggleKey(self.DouNiuFanBeiToggle)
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

function LeagueRoomView:GetDouNiu()
end

-- 局数
function LeagueRoomView:GetDouNiuMaxCount()
    local num = 0
    for i = 1, #self.DouNiuMaxCountToggle do
        if self.DouNiuMaxCountToggle[i].isOn then
            num = self.DouNiuMaxCount[i]
        end
    end
    return num
end

function LeagueRoomView:GetDouNiuRuleDes()
    local rule = {}
    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX then

        rule.maxinning = self:GetDouNiuMaxCount()
        rule.gametype = 100
        local playingmethod, ext = self:GetDouNiuPlayingMethod()
        rule.maxnum = self:GetDouNiuPlayerCount()
        rule.playingmethod = playingmethod
        rule.ext = ext
        rule.basechip = 1
        rule.potchip = tonumber(self.DouNiuZuidiInputFieldList[2].text)
        rule.inchip = tonumber(self.DouNiuZuidiInputFieldList[3].text)
        rule.chashui = tonumber(self.chaShuiTxt.text)
        rule.outchip = tonumber(self.DouNiuZuidiInputFieldList[4].text)
        rule.betchip = tonumber(self.DouNiuZuidiInputFieldList[1].text)

        rule.voicesetting = self.DouNiuVoiceToggle.isOn and 0 or 1

    else
        rule.maxinning = self:GetDouNiuMaxCount()
        rule.gametype = 100
        local playingmethod, ext = self:GetDouNiuPlayingMethod()
        rule.maxnum = self:GetDouNiuPlayerCount()
        rule.playingmethod = playingmethod
        rule.ext = ext
        rule.basechip = tonumber(self.DouNiuDiFenInputField.text)
        rule.inchip = tonumber(self.DouNiuJoinFenInputField.text)
        rule.chashui = tonumber(self.chaShuiTxt.text)
        rule.outchip = tonumber(self.DouNiuOutFenInputField.text)
        rule.voicesetting = self.DouNiuVoiceToggle.isOn and 0 or 1
    end

    return rule
end

local DouniuMethod = {1, -- 玩法 subgame
2, -- 翻倍
3, -- 抢庄
4, -- 牌数
5, -- 王牌 
6, -- 癞子
7 -- 暗牌
}

function LeagueRoomView:GetDouNiuPlayingMethod()
    local playingmethod = ""

    if self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_DCX then
        playingmethod = playingmethod .. self.douNiuChildGameType % 100000
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuFanBeiToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuQiangZhuangMultipleToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuPaiFuToggle)
        playingmethod = playingmethod .. (self.DouNiuLaiziToggle[1].isOn and 2 or 1)
        playingmethod = playingmethod .. (self.DouNiuLaiziToggle[2].isOn and 2 or 1)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuAnpaiToggle)
    elseif self.douNiuChildGameType == Room_Request_Data.ChildGameType.DOUNIU_MPQZ then
        playingmethod = playingmethod .. self.douNiuChildGameType % 100000
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuFanBeiToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuQiangZhuangMultipleToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuPaiFuToggle)
        playingmethod = playingmethod .. (self.DouNiuLaiziToggle[1].isOn and 2 or 1)
        playingmethod = playingmethod .. (self.DouNiuLaiziToggle[2].isOn and 2 or 1)
        playingmethod = playingmethod .. 0
    else

        playingmethod = playingmethod .. self.douNiuChildGameType % 100000
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuFanBeiToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuQiangZhuangMultipleToggle)
        playingmethod = playingmethod .. self:GetToggleKey(self.DouNiuPaiFuToggle)
        playingmethod = playingmethod .. 0
        playingmethod = playingmethod .. 0
        playingmethod = playingmethod .. 0
    end
    local ext = "1"

    for i = 1, 11 do
        ext = ext ..
                  ((self.DouNiuSpecialTileToggle[i].isOn and
                      self.DouNiuSpecialTileToggle[i].transform.parent.gameObject.activeSelf) and 1 or 0)
    end

    UnityLogError("斗牛创房playingmethod：" .. playingmethod .. "   ext:" .. ext)
    return playingmethod, ext
end

function LeagueRoomView:GetTogglesMultiSelectedGameObjectNameByArray(Togglearr, start_index, count)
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
function LeagueRoomView:GetDouNiuPlayerCount()
    for i = 1, #self.DouNiuPlayerCountToggle do
        if self.DouNiuPlayerCountToggle[i].isOn then
            return self.DouNiuPlayerCount[i]
        end
    end
    return 2
end

function LeagueRoomView:InitZJHUI()
    self.gameInfoList[Room_Request_Data.GameType.ZJH] = GetComponentWithPath(self.root, "BG/ZJH",
                                                            ComponentTypeName.Transform).gameObject

    -- 人数
    self.ZJHPlayerCountToggle = {}
    self.ZJHPlayerCount = {2, 4, 6}
    for i = 1, 3 do
        self.ZJHPlayerCountToggle[i] = GetComponentWithPath(self.root,
                                           string.format("BG/ZJH/ScrollRect/V/C/renshu/Toggle_%d", i),
                                           ComponentTypeName.Toggle)
        self.ZJHPlayerCountToggle[i].onValueChanged:RemoveAllListeners()
        self.ZJHPlayerCountToggle[i].onValueChanged:AddListener(
            function()
                self:SetRoomScore(Game_Data.GameID.ZJH)
            end)
    end

    -- 桌子数量
    self.ZJHDeskCountToggle = {}
    self.ZJHDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.ZJHDeskCountToggle[i] = GetComponentWithPath(self.root,
                                         string.format("BG/ZJH/ScrollRect/V/C/deskNum/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end

    -- 局数
    self.ZJHMaxCountToggle = {}
    self.ZJHMaxCount = {3, 6, 9}
    for i = 1, 3 do
        self.ZJHMaxCountToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/ZJH/ScrollRect/V/C/jushu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end

    -- 牌桌底分
    self.ZJHDenFenInputField = GetComponentWithPath(self.root, "BG/ZJH/ScrollRect/V/C/DiFen/difen/input",
                                   ComponentTypeName.InputField)
    -- 牌桌进入分
    self.ZJHJoinFenInputField = GetComponentWithPath(self.root, "BG/ZJH/ScrollRect/V/C/DiFen/joinfen/input",
                                    ComponentTypeName.InputField)
    -- 踢出
    self.ZJHOutFenInputField = GetComponentWithPath(self.root, "BG/ZJH/ScrollRect/V/C/DiFen/out/input",
                                   ComponentTypeName.InputField)
    local value = tonumber(self.ZJHDenFenInputField.text)
    self.ZJHDenFenInputField.onEndEdit:RemoveAllListeners()
    self.ZJHDenFenInputField.onEndEdit:AddListener(function(value)
        self:SetRoomScore(Game_Data.GameID.ZJH)
    end)
    self.ZJHOutFenInputField.onEndEdit:RemoveAllListeners()
    self.ZJHOutFenInputField.onEndEdit:AddListener(function(value)
        value = tonumber(value)
        if value==nil then
            self:SetRoomScore(Game_Data.GameID.ZJH)
            return
        end
        local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.ZJH)

        if value and tichu then
            if value < tichu then
                self.ZJHOutFenInputField.text = tichu
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')

            end
        end

    end)
    self.ZJHJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.ZJHJoinFenInputField.onEndEdit:AddListener(function(value)

        value = tonumber(value)
        if value==nil then
            self:SetRoomScore(Game_Data.GameID.ZJH)
            return
        end

        local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.ZJH)

        if value and zhunru then
            if value < zhunru then
                self.ZJHJoinFenInputField.text = zhunru
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                    '亲~分数设置只能加高，不能改低喔~')

            end
        end

    end)
    -- 玩法选择
    self.ZJHWanfaToggle = {}
    for i = 1, 2 do
        self.ZJHWanfaToggle[i] = GetComponentWithPath(self.root,
                                     string.format("BG/ZJH/ScrollRect/V/C/wanfa/Toggle_%d", i), ComponentTypeName.Toggle)
        self.ZJHWanfaToggle[i].onValueChanged:RemoveAllListeners()
        self.ZJHWanfaToggle[i].onValueChanged:AddListener(function()
            self:SetRoomScore(Game_Data.GameID.ZJH)
        end)
    end

    for i = 1, 2 do
        self.ZJHWanfaToggle[i + 2] = GetComponentWithPath(self.root, string.format(
                                         "BG/ZJH/ScrollRect/V/C/wanfa/235/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    for i = 1, 2 do
        self.ZJHWanfaToggle[i + 4] = GetComponentWithPath(self.root, string.format(
                                         "BG/ZJH/ScrollRect/V/C/wanfa/bipai/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 隐私选择
    self.ZJHYinsiToggle = {}

    for i = 1, 2 do
        self.ZJHYinsiToggle[i] = GetComponentWithPath(self.root,
                                     string.format("BG/ZJH/ScrollRect/V/C/yinsi/ip/Toggle_%d", i),
                                     ComponentTypeName.Toggle)
    end

    for i = 1, 2 do
        self.ZJHYinsiToggle[i + 2] = GetComponentWithPath(self.root, string.format(
                                         "BG/ZJH/ScrollRect/V/C/yinsi/touxiang/Toggle_%d", i), ComponentTypeName.Toggle)
    end

    -- 押注选项
    self.ZJHYazhuToggle = {}

    for i = 1, 3 do
        self.ZJHYazhuToggle[i] = GetComponentWithPath(self.root,
                                     string.format("BG/ZJH/ScrollRect/V/C/yazhu/yaman/Toggle_%d", i),
                                     ComponentTypeName.Toggle)
    end

    -- 跟注次数
    self.ZJHGenzhuToggle = {}
    for i = 1, 3 do
        self.ZJHGenzhuToggle[i] = GetComponentWithPath(self.root,
                                      string.format("BG/ZJH/ScrollRect/V/C/genzhu/Toggle_%d", i),
                                      ComponentTypeName.Toggle)
    end

    -- 高级设置
    self.ZJHGaojiToggleRoot =
        GetComponentWithPath(self.root, "BG/ZJH/ScrollRect/V/C/gaoji", ComponentTypeName.Transform).gameObject

    -- 子游戏类型
    self.ZJHChildGameList = {}
    self.ZJHChildGameTypeParent = GetComponentWithPath(self.root, "BG/ZJH/childGameType", ComponentTypeName.Transform)
    self.ZJHChildGameItem =
        GetComponentWithPath(self.root, "BG/ZJH/childGameType/item", ComponentTypeName.Transform).gameObject

    -- 语音设置
    self.ZJHVoiceToggle = GetComponentWithPath(self.root, "BG/ZJH/ScrollRect/V/C/Yuyin/Toggle_1",
                              ComponentTypeName.Toggle)

end

function LeagueRoomView:InitZJHChildGame(modelData)
    self:HideZJHChildGame()
    self.ZJHChildList = modelData.GetChildList(Room_Request_Data.GameType.ZJH)

    if self.ZJHChildList then
        for i = 1, #self.ZJHChildList do
            local item = self.ZJHChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.ZJHChildGameItem,
                           self.ZJHChildGameTypeParent.gameObject)
                self.ZJHChildGameList[i] = item
            end
            item.name = tostring(self.ZJHChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.ZJHChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.ZJHChildList[i].status == 0)
        end
        if self.ZJHChildGameType then
            self:ShowZJHChildGameIcon(self.ZJHChildGameType)
        else
            self:ShowZJHChildGameIcon(self.ZJHChildList[1].subgameid)
        end
    end
end

function LeagueRoomView:HideZJHChildGame()
    for i = 1, #self.ZJHChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.ZJHChildGameList[i], false)
    end
end

function LeagueRoomView:ShowZJHChildGameIcon(childGameType)
    self.ZJHChildGameType = childGameType
    for i = 1, #self.ZJHChildGameList do
        local showObj =
            GetComponentWithPath(self.ZJHChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.ZJHChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.ZJHChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.ZJHChildIndex = i - 1
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end
    self:SetRoomScore(Game_Data.GameID.ZJH)
end

function LeagueRoomView:GetZJHDeskCount()
    for i = 1, #self.ZJHDeskCountToggle do
        if self.ZJHDeskCountToggle[i].isOn then
            return self.ZJHDeskCount[i]
        end
    end
    return 1
end

function LeagueRoomView:GetZJHRuleDes()
    local rule = {}
    rule.maxinning = self:GetZJHMaxCount()
    rule.gametype = 200
    rule.playingmethod = self:GetZJHPlayingMethod()
    rule.maxnum = self:GetZJHPlayerCount()
    rule.ext = "0"
    rule.basechip = tonumber(self.ZJHDenFenInputField.text)
    rule.inchip = tonumber(self.ZJHJoinFenInputField.text)
    rule.chashui = tonumber(self.chaShuiTxt.text)
    rule.outchip = tonumber(self.ZJHOutFenInputField.text)
    rule.hidehead = self.ZJHYinsiToggle[3].isOn and 1 or 0
    rule.voicesetting = self.ZJHVoiceToggle.isOn and 0 or 1

    rule.forbidip = self.ZJHYinsiToggle[1].isOn and 1 or 0

    return rule
end

local ZJHMethod =
    {1, -- 1(压满=当前押注X剩余轮数)--2(压满=当前押注X所有轮数)--3(押注=双方玩家剩余金币数(较低一方))  
     2, -- 必闷几圈
    3, -- 是否开启同花顺加5分
    4, -- 是否开启豹子加10分
    5, -- 0(235小于所有豹子)--1(235大于AAA)--2(235大于所有豹子)  
    6, -- 跟注次数
    7 -- 是否双倍比牌
    }

-- 得到炸金花游戏选项
function LeagueRoomView:GetZJHPlayingMethod()
    local playingmethod = ""

    local yaman = 0

    if self.ZJHYazhuToggle[1].isOn then
        yaman = 1
    elseif self.ZJHYazhuToggle[2].isOn then
        yaman = 2
    elseif self.ZJHYazhuToggle[3].isOn then
        yaman = 3
    end

    local bimennum = self.ZJHChildIndex
    local tonghuaxi = self.ZJHWanfaToggle[1].isOn and 1 or 0
    local baozixi = self.ZJHWanfaToggle[2].isOn and 1 or 0

    local open235 = 0

    if self.ZJHWanfaToggle[3].isOn then
        open235 = 1
    elseif self.ZJHWanfaToggle[4].isOn then
        open235 = 2
    else
        open235 = 0
    end

    local genzhu = self:GetToggleKey(self.ZJHGenzhuToggle)

    -- local jinzhiip = self.ZJHYinsiToggle[1].isOn and 1 or 0

    local bipai = self.ZJHWanfaToggle[5].isOn and 0 or 1

    playingmethod = playingmethod .. yaman .. bimennum .. tonghuaxi .. baozixi .. open235 .. genzhu .. bipai

    return playingmethod
end

-- 人数
function LeagueRoomView:GetZJHPlayerCount()
    local num = 0
    for i = 1, #self.ZJHPlayerCountToggle do
        if self.ZJHPlayerCountToggle[i].isOn then
            num = self.ZJHPlayerCount[i]
        end
    end
    return num
end

-- 局数
function LeagueRoomView:GetZJHMaxCount()
    local num = 0
    for i = 1, #self.ZJHMaxCountToggle do
        if self.ZJHMaxCountToggle[i].isOn then
            num = self.ZJHMaxCount[i]
        end
    end
    return num
end

-- 游戏桌子描述
function LeagueRoomView:GetZJHDeskDes()
    local str = ""
    str = str .. self.ZJHDenFenInputField.text .. "分/"
    str = str .. tostring(self:GetZJHPlayerCount()) .. "人/"
    if self.ZJHChildIndex == 0 then
        str = str .. "无必闷"
    elseif self.ZJHChildIndex == 1 then
        str = str .. "闷一圈"
    elseif self.ZJHChildIndex == 2 then
        str = str .. "闷二圈"
    elseif self.ZJHChildIndex == 3 then
        str = str .. "闷三圈"
    end
    return str
end

function LeagueRoomView:on_view_init()
end

function LeagueRoomView:HideGameList()
    for k, v in pairs(self.gameList) do
        ModuleCache.ComponentUtil.SafeSetActive(v, false)
    end
end

function LeagueRoomView:ShowGameList(list)
    self.gameListType = {}
    for i = 1, #list do
        if list[i].status == 0 then -- 开放
            local item = self.gameList[list[i].gameid]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.gameItem, self.gameListParent)
                self.gameList[list[i].gameid] = item
                item.name = tostring(list[i].gameid)
            end

            local norImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
            norImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconAtlasPath,
                                  "gameIcon" .. list[i].gameid .. "_1")

            local showImage = GetComponentWithPath(item, "icon", ComponentTypeName.Image)
            showImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconAtlasPath,
                                   "gameIcon" .. list[i].gameid .. "_2")
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
        end
    end
end

function LeagueRoomView:ShowSelectIcon(gameType)
    for k, v in pairs(self.gameList) do
        if v then
            local showObj = GetComponentWithPath(v, "icon", ComponentTypeName.Transform).gameObject
            ModuleCache.ComponentUtil.SafeSetActive(showObj, k == gameType)
        end
    end
    -- if gameType == Game_Data.GameID.DGN then
    --     self.module.view.chaShuiTxt.text = "5"
    -- else
    --     self.module.view.chaShuiTxt.text = "5"
    -- end
end

function LeagueRoomView:ShowGameType(gameType)
    for k, v in pairs(self.gameInfoList) do
        if v then
            ModuleCache.ComponentUtil.SafeSetActive(v, k == gameType)
            if self.gameRules[k] and k ~= gameType then
                self.gameRules[gameType]:Hide()
            end
        end
    end

    for k, v in pairs(self.gameRules) do
        if k ~= gameType then
            v:Hide()
        end
    end

    if self.gameRules[gameType] then
        self.gameRules[gameType]:Show(self.modelData)
    end
end

-- 桌子数量
function LeagueRoomView:GetDeskNum(gameType)
    if gameType == Room_Request_Data.GameType.SSS then
        return self:GetSSSDeskCount()
    elseif gameType == Room_Request_Data.GameType.DouNiu then
        return self:GetDouNiuDeskCount()
    elseif gameType == Room_Request_Data.GameType.ZJH then
        return self:GetZJHDeskCount()
    elseif gameType == Room_Request_Data.GameType.PDK then
        return self:GetPDKDeskCount()
    else
        if self.gameRules[gameType]~= nil then
            return self.gameRules[gameType]:GetDeskCount()
        end
    end
    return 1
end

-- 子游戏类型
function LeagueRoomView:GetChildGameType(gameType)
    if gameType == Room_Request_Data.GameType.SSS then
        return self.SSSChildGameType
    elseif gameType == Room_Request_Data.GameType.DouNiu then
        return self.douNiuChildGameType
    elseif gameType == Room_Request_Data.GameType.ZJH then
        return self.ZJHChildGameType
    elseif gameType == Room_Request_Data.GameType.PDK then
        return self.PDKChildGameType
    elseif gameType == Room_Request_Data.GameType.SSSMP then
        return self.SSS_MPChildGameType
    end
    if self.gameRules[gameType] then
        return self.gameRules[gameType].subGameId
    end
end

-- 得到规则
function LeagueRoomView:GetGameRule(gameType)
    if gameType == Room_Request_Data.GameType.SSS then
        return self:GetSSSRuleDes()
    elseif gameType == Room_Request_Data.GameType.DouNiu then
        return self:GetDouNiuRuleDes()
    elseif gameType == Room_Request_Data.GameType.ZJH then
        return self:GetZJHRuleDes()
    elseif gameType == Room_Request_Data.GameType.PDK then
        return self:GetPDKRuleDes()
    else
        if self.gameRules[gameType] ~= nil then
            return self.gameRules[gameType]:GetRuleDes()
        end
    end
end

-- 得到描述
function LeagueRoomView:GetDeskDes(gameType)
    if gameType == Room_Request_Data.GameType.SSS then
        return self:GetSSSDeskDes()
    elseif gameType == Room_Request_Data.GameType.DouNiu then
        return self:GetDouNiuDeskDes()
    elseif gameType == Room_Request_Data.GameType.ZJH then
        return self:GetZJHDeskDes()
    elseif gameType == Room_Request_Data.GameType.PDK then
        return self:GetPDKDeskDes()
    end

    if self.gameRules[gameType] then
        return self.gameRules[gameType]:GetDeskDes()
    end
end

function LeagueRoomView:InitChildGame(modelData)
    self:InitSSSChildGame(modelData)
    self:InitDouNiuChildGame(modelData)
    self:InitZJHChildGame(modelData)
    self:InitPDKChildGame(modelData)
end

--------------------------------跑的快相关代码-----------------------------------
function LeagueRoomView:InitPDKUI()
    -- 子游戏类型
    self.PDKChildGameList = {}
    self.PDKChildGameTypeParent = GetComponentWithPath(self.root, "BG/PDK/childGameType", ComponentTypeName.Transform)
    self.PDKChildGameItem =
        GetComponentWithPath(self.root, "BG/PDK/childGameType/item", ComponentTypeName.Transform).gameObject
    self.gameInfoList[Room_Request_Data.GameType.PDK] = GetComponentWithPath(self.root, "BG/PDK",
                                                            ComponentTypeName.Transform).gameObject
    -- 局数
    self.PDKMaxCountToggle = {}
    self.PDKMaxCount = {4, 8, 16}
    for i = 1, 3 do
        self.PDKMaxCountToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/PDK/ScrollRect/V/C/jushu/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end
    -- 桌子数量
    self.PDKDeskCountToggle = {}
    self.PDKDeskCount = {1, 2, 4}
    for i = 1, 3 do
        self.PDKDeskCountToggle[i] = GetComponentWithPath(self.root,
                                         string.format("BG/PDK/ScrollRect/V/C/deskNum/Toggle_%d", i),
                                         ComponentTypeName.Toggle)
    end
    -- 出头设定--1：黑桃三必出  2：随机
    self.PDKChuTouToggle = {}
    self.PDKChuTou = {1, 2}
    for i = 1, 2 do
        self.PDKChuTouToggle[i] = GetComponentWithPath(self.root,
                                      string.format("BG/PDK/ScrollRect/V/C/chutou/Toggle_%d", i),
                                      ComponentTypeName.Toggle)
    end
    -- 炸弹可拆-------1:可拆  2：不可拆
    self.PDKBoomToggle = {}
    self.PDKBoom = {1, 2}
    for i = 1, 2 do
        self.PDKBoomToggle[i] = GetComponentWithPath(self.root,
                                    string.format("BG/PDK/ScrollRect/V/C/zhadan/Toggle_%d", i), ComponentTypeName.Toggle)
    end
    -- 四个带牌---------1：不能带  /  2:四个带牌
    self.PDKSiDaiToggle = {}
    self.PDKSiDai = {2, 1}
    for i = 1, 2 do
        self.PDKSiDaiToggle[i] = GetComponentWithPath(self.root,
                                     string.format("BG/PDK/ScrollRect/V/C/daipai/Toggle_%d", i),
                                     ComponentTypeName.Toggle)
    end
    ---特殊选项
    self.PDKTsChooseToggle = {} ------剩余手牌.红桃十鸟
    for i = 1, 2 do
        self.PDKTsChooseToggle[i] = GetComponentWithPath(self.root,
                                        string.format("BG/PDK/ScrollRect/V/C/tsChoose/Toggle_%d", i),
                                        ComponentTypeName.Toggle)
    end
    -- 牌桌底分
    self.PDKDiFenInputField = GetComponentWithPath(self.root, "BG/PDK/ScrollRect/V/C/DiFen/difen/input",
                                  ComponentTypeName.InputField)
    -- 牌桌进入分
    self.PDKJoinFenInputField = GetComponentWithPath(self.root, "BG/PDK/ScrollRect/V/C/DiFen/joinfen/input",
                                    ComponentTypeName.InputField)
    -- 踢出
    self.PDKOutFenInputField = GetComponentWithPath(self.root, "BG/PDK/ScrollRect/V/C/DiFen/out/input",
                                   ComponentTypeName.InputField)
    local value = tonumber(self.PDKDiFenInputField.text)
    self:On_PDKDifenChange(value)
    self.PDKDiFenInputField.onEndEdit:RemoveAllListeners()
    self.PDKDiFenInputField.onEndEdit:AddListener(function(value)
        self:On_PDKDifenChange(value)
        Util.SetFieldInputWrap(self.PDKDiFenInputField)
        Util.SetFieldInputWrap(self.PDKOutFenInputField)
        Util.SetFieldInputWrap(self.PDKJoinFenInputField)
    end)
    self.PDKOutFenInputField.onEndEdit:RemoveAllListeners()
    self.PDKOutFenInputField.onEndEdit:AddListener(function(value)
        self:On_PDKOutScoreChange(value)
        Util.SetFieldInputWrap(self.PDKOutFenInputField)
    end)
    self.PDKJoinFenInputField.onEndEdit:RemoveAllListeners()
    self.PDKJoinFenInputField.onEndEdit:AddListener(function(value)
        self:On_PDKJoinScoreChange(value)
        Util.SetFieldInputWrap(self.PDKJoinFenInputField)
        Util.SetFieldInputWrap(self.PDKOutFenInputField)
    end)

    -- 语音设置
    self.PDKVoiceToggle = GetComponentWithPath(self.root, "BG/PDK/ScrollRect/V/C/Yuyin/Toggle_1",
                              ComponentTypeName.Toggle)

end

function LeagueRoomView:InitPDKChildGame(modelData)
    self:HidePDKChildGame()
    self.PDKChildList = modelData.GetChildList(Room_Request_Data.GameType.PDK)
    if self.PDKChildList then
        for i = 1, #self.PDKChildList do
            local item = self.PDKChildGameList[i]
            if item == nil then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.PDKChildGameItem,
                           self.PDKChildGameTypeParent.gameObject)
                self.PDKChildGameList[i] = item
            end
            item.name = tostring(self.PDKChildList[i].subgameid)
            local text = GetComponentWithPath(item, "Label", ComponentTypeName.Text)
            text.text = self.PDKChildList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, self.PDKChildList[i].status == 0)
        end
        if self.PDKChildGameType then
            self:ShowPDKChildGameIcon(self.PDKChildGameType)
        else
            if #self.PDKChildList > 0 then
                self:ShowPDKChildGameIcon(self.PDKChildList[1].subgameid)
            end

        end
    end
end

function LeagueRoomView:HidePDKChildGame()
    for i = 1, #self.PDKChildGameList do
        ModuleCache.ComponentUtil.SafeSetActive(self.PDKChildGameList[i], false)
    end
end

-- 跑得快底分改变
-- value -底分值
function LeagueRoomView:On_PDKDifenChange(value)
    self:SetRoomScore(Game_Data.GameID.PDK)
end

-- 跑得快准入分改动
function LeagueRoomView:On_PDKJoinScoreChange(value)
    value = tonumber(value)
    if value==nil then
        self:SetRoomScore(Game_Data.GameID.PDK)
        return
    end
    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.PDK)

    if value and zhunru then
        if value < zhunru then
            self.PDKJoinFenInputField.text = zhunru
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')

        end
    end
end

-- 跑得快踢出分改动
function LeagueRoomView:On_PDKOutScoreChange(value)
    value = tonumber(value)
    if value==nil then
        self:SetRoomScore(Game_Data.GameID.PDK)
        return
    end

    local di, zhunru, tichu = self:GetRoomScore(Game_Data.GameID.PDK)

    if value and tichu then
        if value < tichu then
            self.PDKOutFenInputField.text = tichu
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                '亲~分数设置只能加高，不能改低喔~')

        end
    end
end

function LeagueRoomView:ShowPDKChildGameIcon(childGameType)
    self.PDKChildGameType = childGameType
    for i = 1, #self.PDKChildGameList do
        local showObj =
            GetComponentWithPath(self.PDKChildGameList[i], "Checkmark", ComponentTypeName.Transform).gameObject
        local text = GetComponentWithPath(self.PDKChildGameList[i], "Label", ComponentTypeName.Text)
        if tostring(childGameType) == self.PDKChildGameList[i].name then
            ModuleCache.ComponentUtil.SafeSetActive(showObj, true)
            text.color = Color.New(0, 78 / 255, 123 / 255, 1)
            self.PDKChildIndex = i
        else
            ModuleCache.ComponentUtil.SafeSetActive(showObj, false)
            text.color = Color.New(196 / 255, 245 / 255, 1, 1)
        end
    end
    self:SetRoomScore(Game_Data.GameID.PDK)
end

function LeagueRoomView:GetPDKRuleDes()
    local rule = {}
    rule.maxinning = self:GetPDKMaxCount()
    -- 局数
    rule.gametype = 700
    rule.playingmethod = self:GetPDKPlayingMethod()
    rule.maxnum = self:GetPDKPlayerCount()
    rule.ext = "0"
    rule.basechip = tonumber(self.PDKDiFenInputField.text)
    rule.inchip = tonumber(self.PDKJoinFenInputField.text)
    rule.chashui = tonumber(self.chaShuiTxt.text)
    rule.outchip = tonumber(self.PDKOutFenInputField.text)
    rule.voicesetting = self.PDKVoiceToggle.isOn and 0 or 1
    return rule
end

function LeagueRoomView:GetPDKPlayingMethod()
    local str = ""
    str = str .. tostring(self:GetPDKType())
    str = str .. tostring(self:GetPDKIsChuTou())
    str = str .. tostring(self:GetPDKIsBoom())
    str = str .. tostring(self:GetPDKIsSiDai())
    str = str .. stringutil.ToInt32(self:GetTogglesMultiSelectedGameObjectNameByArray(self.PDKTsChooseToggle, 0, 2), 2)
    return str
end

function LeagueRoomView:GetPDKDeskCount() ---创建联盟桌数
    for i = 1, #self.PDKDeskCountToggle do
        if self.PDKDeskCountToggle[i].isOn then
            return self.PDKDeskCount[i]
        end
    end
    return 1
end

function LeagueRoomView:GetPDKMaxCount() ---游戏局数
    for i = 1, #self.PDKMaxCountToggle do
        if self.PDKMaxCountToggle[i].isOn then
            return self.PDKMaxCount[i]
        end
    end
    return 4
end

function LeagueRoomView:GetPDKIsSiDai() -- 四张能否带牌参数
    for i = 1, #self.PDKSiDaiToggle do
        if self.PDKSiDaiToggle[i].isOn then
            return self.PDKSiDai[i]
        end
    end
    return 1
end

function LeagueRoomView:GetPDKIsBoom() -----炸弹能否可拆参数
    for i = 1, #self.PDKBoomToggle do
        if self.PDKBoomToggle[i].isOn then
            return self.PDKBoom[i]
        end
    end
    return 1
end

function LeagueRoomView:GetPDKIsChuTou() ---出头选择可拆参数
    for i = 1, #self.PDKChuTouToggle do
        if self.PDKChuTouToggle[i].isOn then
            return self.PDKChuTou[i]
        end
    end
    return 1
end

function LeagueRoomView:GetPDKPlayerCount() ------人数
    if self.PDKChildGameType == Room_Request_Data.ChildGameType.PDK_LRSWZ or self.PDKChildGameType ==
        Room_Request_Data.ChildGameType.PDK_LRSLZ then
        return 2
    else
        return 3
    end
    return 3
end

function LeagueRoomView:GetPDKTypeCount() -------牌张数
    if self.PDKChildGameType == Room_Request_Data.ChildGameType.PDK_LRSWZ or self.PDKChildGameType ==
        Room_Request_Data.ChildGameType.PDK_SRSWZ then
        return 15
    else
        return 16
    end
    return 16
end

function LeagueRoomView:GetPDKType() -------经典玩法 十五张玩法
    if self.PDKChildGameType == Room_Request_Data.ChildGameType.PDK_LRSWZ or self.PDKChildGameType ==
        Room_Request_Data.ChildGameType.PDK_SRSWZ then
        return 2
    else
        return 1
    end
    return 1
end

function LeagueRoomView:GetPDKDeskDes() -- 游戏桌子描述
    local str = ""
    str =
        str .. self.PDKDiFenInputField.text .. "分/" .. self:GetPDKPlayerCount() .. "人/" .. self:GetPDKTypeCount() ..
            "张"
    return str
end

function LeagueRoomView:on_hide()

    self:SavePrefs()

end

function LeagueRoomView:SavePrefs()

    local SSSRoomPrefs = {}

    SSSRoomPrefs.PlayerCount = self:GetToggleKey(self.SSSPlayerCountToggle)
    SSSRoomPrefs.MaxCount = self:GetSSSMaxCount()
    SSSRoomPrefs.ChooseTime = self:GetSSSChooseTime()
    SSSRoomPrefs.MaoDai = self:GetToggleKey(self.SSSMaoDaiToggle)
    SSSRoomPrefs.DeskCount = self:GetSSSDeskCount()
    SSSRoomPrefs.Special = self.SSSSpecialToggle.isOn
    SSSRoomPrefs.DiFen = self.SSSDiFenInputField.text
    SSSRoomPrefs.JoinFen = self.SSSJoinFenInputField.text
    SSSRoomPrefs.OutFen = self.SSSOutFenInputField.text
    SSSRoomPrefs.ChildGameType = self.SSSChildGameType

    SSSRoomPrefs = json.encode(SSSRoomPrefs)
    ModuleCache.PlayerPrefsManager.SetString("SSSRoomPrefs", SSSRoomPrefs)

    local DouNiuRoomPrefs = {}

    DouNiuRoomPrefs.PlayerCount = self:GetDouNiuPlayerCount()
    DouNiuRoomPrefs.DeskCount = self:GetDouNiuDeskCount()
    DouNiuRoomPrefs.MaxCount = self:GetDouNiuMaxCount()
    DouNiuRoomPrefs.FanBei = self:GetToggleKey(self.DouNiuFanBeiToggle)
    DouNiuRoomPrefs.DiFen = self.DouNiuDiFenInputField.text
    DouNiuRoomPrefs.JoinFen = self.DouNiuJoinFenInputField.text
    DouNiuRoomPrefs.OutFen = self.DouNiuOutFenInputField.text
    DouNiuRoomPrefs.PaiFu = self:GetToggleKey(self.DouNiuPaiFuToggle)
    DouNiuRoomPrefs.QiangZhuang = self:GetToggleKey(self.DouNiuQiangZhuangMultipleToggle)

    DouNiuRoomPrefs.ChildGameType = self.douNiuChildGameType
    DouNiuRoomPrefs = json.encode(DouNiuRoomPrefs)
    ModuleCache.PlayerPrefsManager.SetString("DouNiuRoomPrefs", DouNiuRoomPrefs)

    local PDKRoomPrefs = {}
    PDKRoomPrefs.MaxCount = self:GetToggleKey(self.PDKMaxCountToggle)
    PDKRoomPrefs.DeskCount = self:GetToggleKey(self.PDKDeskCountToggle)
    PDKRoomPrefs.ChuTou = self:GetToggleKey(self.PDKChuTouToggle)
    PDKRoomPrefs.Boom = self:GetToggleKey(self.PDKBoomToggle)
    PDKRoomPrefs.SiDai = self:GetToggleKey(self.PDKSiDaiToggle)
    local SpecialTile = ""
    for i = 1, #self.PDKTsChooseToggle do
        if self.PDKTsChooseToggle[i].isOn then
            SpecialTile = SpecialTile .. "1|"
        else
            SpecialTile = SpecialTile .. "0|"
        end
    end
    PDKRoomPrefs.TsChoose = SpecialTile
    PDKRoomPrefs.DiFen = self.PDKDiFenInputField.text
    PDKRoomPrefs.JoinFen = self.PDKJoinFenInputField.text
    PDKRoomPrefs.OutFen = self.PDKOutFenInputField.text

    PDKRoomPrefs.ChildGameType = self.PDKChildGameType
    PDKRoomPrefs = json.encode(PDKRoomPrefs)

    ModuleCache.PlayerPrefsManager.SetString("PDKRoomPrefs", PDKRoomPrefs)

    local ZJHRoomPrefs = {}
    ZJHRoomPrefs.PlayerCount = self:GetToggleKey(self.ZJHPlayerCountToggle)
    ZJHRoomPrefs.DeskCount = self:GetToggleKey(self.ZJHDeskCountToggle)
    ZJHRoomPrefs.MaxCount = self:GetToggleKey(self.ZJHMaxCountToggle)
    ZJHRoomPrefs.DenFen = self.ZJHDenFenInputField.text
    ZJHRoomPrefs.JoinFen = self.ZJHJoinFenInputField.text
    ZJHRoomPrefs.OutFen = self.ZJHOutFenInputField.text
    ZJHRoomPrefs.Tonghuaxi = self.ZJHWanfaToggle[1].isOn
    ZJHRoomPrefs.Baozixi = self.ZJHWanfaToggle[2].isOn
    ZJHRoomPrefs.Jinip = self.ZJHYinsiToggle[1].isOn
    ZJHRoomPrefs.Touxiang = self.ZJHYinsiToggle[3].isOn

    ZJHRoomPrefs.Bipai = self.ZJHWanfaToggle[5].isOn

    if self.ZJHWanfaToggle[3].isOn then
        ZJHRoomPrefs.Open235 = 1
    elseif self.ZJHWanfaToggle[4].isOn then
        ZJHRoomPrefs.Open235 = 2
    else
        ZJHRoomPrefs.Open235 = 0
    end

    if self.ZJHYazhuToggle[1].isOn then
        ZJHRoomPrefs.Yazhu = 1
    elseif self.ZJHYazhuToggle[2].isOn then
        ZJHRoomPrefs.Yazhu = 2
    elseif self.ZJHYazhuToggle[3].isOn then
        ZJHRoomPrefs.Yazhu = 3
    end

    ZJHRoomPrefs.Genzhu = self:GetToggleKey(self.ZJHGenzhuToggle)

    ZJHRoomPrefs.ChildGameType = self.ZJHChildGameType
    ZJHRoomPrefs = json.encode(ZJHRoomPrefs)

    ModuleCache.PlayerPrefsManager.SetString("ZJHRoomPrefs", ZJHRoomPrefs)

end

function LeagueRoomView:ReadPrefs()

    local SSSRoomPrefs = ModuleCache.PlayerPrefsManager.GetString("SSSRoomPrefs", "")
    if SSSRoomPrefs ~= "" then
        SSSRoomPrefs = json.decode(SSSRoomPrefs)

        for j = 1, #self.SSSPlayerCountToggle do
            self.SSSPlayerCountToggle[j].isOn = (j == SSSRoomPrefs.PlayerCount)
        end
        for j = 1, #self.SSSMaxCountToggle do
            self.SSSMaxCountToggle[j].isOn = (self.SSSMaxCount[j] == SSSRoomPrefs.MaxCount)
        end
        for j = 1, #self.SSSChooseTimeToggle do
            self.SSSChooseTimeToggle[j].isOn = (self.SSSChooseTime[j] == SSSRoomPrefs.ChooseTime)
        end
        for j = 1, #self.SSSMaoDaiToggle do
            self.SSSMaoDaiToggle[j].isOn = (j == SSSRoomPrefs.MaoDai)
        end
        for j = 1, #self.SSSDeskCountToggle do

            self.SSSDeskCountToggle[j].isOn = (self.SSSDeskCount[j] == SSSRoomPrefs.DeskCount)
        end
        self.SSSSpecialToggle.isOn = SSSRoomPrefs.Special
        self.SSSDiFenInputField.text = SSSRoomPrefs.DiFen
        self.SSSJoinFenInputField.text = SSSRoomPrefs.JoinFen
        self.SSSOutFenInputField.text = SSSRoomPrefs.OutFen
        self.SSSChildGameType = SSSRoomPrefs.ChildGameType
    end

    local DouNiuRoomPrefs = ModuleCache.PlayerPrefsManager.GetString("DouNiuRoomPrefs", "")
    if DouNiuRoomPrefs ~= "" then
        DouNiuRoomPrefs = json.decode(DouNiuRoomPrefs)

        for j = 1, #self.DouNiuPlayerCountToggle do
            self.DouNiuPlayerCountToggle[j].isOn = (self.DouNiuPlayerCount[j] == DouNiuRoomPrefs.PlayerCount)
        end
        for j = 1, #self.DouNiuDeskCountToggle do
            self.DouNiuDeskCountToggle[j].isOn = (self.DouNiuDeskCount[j] == DouNiuRoomPrefs.DeskCount)
        end
        for j = 1, #self.DouNiuMaxCountToggle do
            self.DouNiuMaxCountToggle[j].isOn = (self.DouNiuMaxCount[j] == DouNiuRoomPrefs.MaxCount)
        end
        for j = 1, #self.DouNiuFanBeiToggle do
            self.DouNiuFanBeiToggle[j].isOn = (j == DouNiuRoomPrefs.FanBei)
        end

        self.DouNiuDiFenInputField.text = DouNiuRoomPrefs.DiFen
        self.DouNiuJoinFenInputField.text = DouNiuRoomPrefs.JoinFen
        self.DouNiuOutFenInputField.text = DouNiuRoomPrefs.OutFen
        for j = 1, #self.DouNiuPaiFuToggle do
            self.DouNiuPaiFuToggle[j].isOn = (j == DouNiuRoomPrefs.PaiFu)
        end
        for j = 1, #self.DouNiuQiangZhuangMultipleToggle do
            self.DouNiuQiangZhuangMultipleToggle[j].isOn = (j == DouNiuRoomPrefs.QiangZhuang)
        end
        self.douNiuChildGameType = DouNiuRoomPrefs.ChildGameType

    end

    local PDKRoomPrefs = ModuleCache.PlayerPrefsManager.GetString("PDKRoomPrefs", "")
    if PDKRoomPrefs ~= "" then
        PDKRoomPrefs = json.decode(PDKRoomPrefs)

        for j = 1, #self.PDKMaxCountToggle do
            self.PDKMaxCountToggle[j].isOn = (j == PDKRoomPrefs.MaxCount)
        end

        for j = 1, #self.PDKDeskCountToggle do
            self.PDKDeskCountToggle[j].isOn = (j == PDKRoomPrefs.DeskCount)
        end

        for j = 1, #self.PDKChuTouToggle do
            self.PDKChuTouToggle[j].isOn = (j == PDKRoomPrefs.ChuTou)
        end

        for j = 1, #self.PDKBoomToggle do
            self.PDKBoomToggle[j].isOn = (j == PDKRoomPrefs.Boom)
        end

        for j = 1, #self.PDKSiDaiToggle do
            self.PDKSiDaiToggle[j].isOn = (j == PDKRoomPrefs.SiDai)
        end

        local Special = string.split(PDKRoomPrefs.TsChoose, "|")
        for j = 1, #Special do
            if self.PDKTsChooseToggle[j] then
                self.PDKTsChooseToggle[j].isOn = (Special[j] == "1")
            end
        end

        self.PDKDiFenInputField.text = PDKRoomPrefs.DiFen
        self.PDKJoinFenInputField.text = PDKRoomPrefs.JoinFen
        self.PDKOutFenInputField.text = PDKRoomPrefs.OutFen
        self.PDKChildGameType = PDKRoomPrefs.ChildGameType

    end

    local ZJHRoomPrefs = ModuleCache.PlayerPrefsManager.GetString("ZJHRoomPrefs", "")
    if ZJHRoomPrefs ~= "" then
        ZJHRoomPrefs = json.decode(ZJHRoomPrefs)
        for j = 1, #self.ZJHPlayerCountToggle do
            self.ZJHPlayerCountToggle[j].isOn = (j == ZJHRoomPrefs.PlayerCount)
        end

        for j = 1, #self.ZJHDeskCountToggle do
            self.ZJHDeskCountToggle[j].isOn = (j == ZJHRoomPrefs.DeskCount)
        end

        for j = 1, #self.ZJHMaxCountToggle do
            self.ZJHMaxCountToggle[j].isOn = (j == ZJHRoomPrefs.MaxCount)
        end

        self.ZJHWanfaToggle[1].isOn = ZJHRoomPrefs.Tonghuaxi
        self.ZJHWanfaToggle[2].isOn = ZJHRoomPrefs.Baozixi
        self.ZJHWanfaToggle[3].isOn = ZJHRoomPrefs.Open235 == 1
        self.ZJHWanfaToggle[4].isOn = ZJHRoomPrefs.Open235 == 2
        self.ZJHWanfaToggle[5].isOn = ZJHRoomPrefs.Bipai
        self.ZJHWanfaToggle[6].isOn = not ZJHRoomPrefs.Bipai

        for j = 1, #self.ZJHGenzhuToggle do
            self.ZJHGenzhuToggle[j].isOn = (j == ZJHRoomPrefs.Genzhu)
        end

        self.ZJHYinsiToggle[1].isOn = ZJHRoomPrefs.Jinip
        self.ZJHYinsiToggle[2].isOn = not ZJHRoomPrefs.Jinip
        self.ZJHYinsiToggle[3].isOn = ZJHRoomPrefs.Touxiang
        self.ZJHYinsiToggle[4].isOn = not ZJHRoomPrefs.Touxiang

        self.ZJHYazhuToggle[1].isOn = ZJHRoomPrefs.Yazhu == 1
        self.ZJHYazhuToggle[2].isOn = ZJHRoomPrefs.Yazhu == 2
        self.ZJHYazhuToggle[3].isOn = ZJHRoomPrefs.Yazhu == 3

        self.ZJHDenFenInputField.text = ZJHRoomPrefs.DenFen
        self.ZJHJoinFenInputField.text = ZJHRoomPrefs.JoinFen
        self.ZJHOutFenInputField.text = ZJHRoomPrefs.OutFen
        self.ZJHChildGameType = ZJHRoomPrefs.ChildGameType

    end

end

function LeagueRoomView:on_destroy()
    for k, v in pairs(self.gameRules) do
        v.inited = nil
    end
end

return LeagueRoomView
