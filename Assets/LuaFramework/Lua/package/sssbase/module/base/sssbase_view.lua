function NewSSSBaseView()


local SSSBaseView = {}
local DOTween = DG.Tweening.DOTween
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"

local sssTableAtlasPath = "sssbase/module/table/sssbase_table.atlas"


local SSS_Static_Data = require("package.sssbase.model.sss_static_data")
local AnimationController = require("package.public.model.TheAnimationController")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local publicAtlasPath = "public/module/public/public_public.atlas"

local GameSDKInterface = ModuleCache.GameSDKInterface
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local json = require("cjson")

local string = string

function SSSBaseView:Init(module,viewroot)


    self.module=module
    self.root=viewroot.root
    self.CachedComponents=viewroot.CachedComponents
    self.modelData=viewroot.modelData
    self.viewroot=viewroot

    self.bResetPlayer=false
    self.roomIDText = GetComponentWithPath(self.root, "top_left/RoomInfo/num", ComponentTypeName.Text)
    self.roundText = GetComponentWithPath(self.root, "top_left/RoomInfo/round", ComponentTypeName.Text)
    self.timeText = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.batteryImage = GetComponentWithPath(self.root, "top_right/HardwareInfoBG/Battery/value", ComponentTypeName.Image)
    self.exitButton = self.CachedComponents["exitBtn"]
    self.readyButon = GetComponentWithPath(self.root, "down_center/readyBtn", ComponentTypeName.Transform).gameObject
    self.settingButon = GetComponentWithPath(self.root, "top_right/settingBtn", ComponentTypeName.Transform).gameObject

    self.countdownPanel = self.CachedComponents["Public_Clock"]
    self.countdownText = self.CachedComponents["clocktxt"]

    self.startGameButton = GetComponentWithPath(self.root, "down_center/startBtn", ComponentTypeName.Transform).gameObject

    self.showtableinfobtn = GetComponentWithPath(self.root, "top_left/RoomInfo/btn_more", ComponentTypeName.Transform).gameObject
    self.tableinforoot = GetComponentWithPath(self.root, "more", ComponentTypeName.Transform).gameObject
    self.tableinfotxt = GetComponentWithPath(self.root, "more/bg1/name", ComponentTypeName.Text)
    self.closetableinfobtn = GetComponentWithPath(self.root, "more/close", ComponentTypeName.Transform).gameObject
    self.startgameanimation = GetComponentWithPath(self.root, "down_center/StartGame", ComponentTypeName.Transform).gameObject

    self.goldanicenter = GetComponentWithPath(self.root, "GoldRoot/Center", ComponentTypeName.Transform).gameObject
    self.goldanicopy = GetComponentWithPath(self.root, "GoldRoot/goldcopy", ComponentTypeName.Transform).gameObject

    self.bqBtn = GetComponentWithPath(self.root, "down_right/bqBtn", ComponentTypeName.Transform).gameObject
    self.bqPanel = GetComponentWithPath(self.root, "bqPannel", ComponentTypeName.Transform).gameObject
    self.voicePannel = GetComponentWithPath(self.root, "voicePannel", ComponentTypeName.Transform).gameObject
    self.bqParent = GetComponentWithPath(self.root, "bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent = GetComponentWithPath(self.root, "bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)

    self.addFont = ModuleCache.ViewUtil.GetFontFromAssetBundle("sssbase/module/table/font/add_unit_score.fontsettings", "add_unit_score")
    self.delFont = ModuleCache.ViewUtil.GetFontFromAssetBundle("sssbase/module/table/font/del_unit_score.fontsettings", "del_unit_score")

    self.goldaniWinFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.goldaniLoseFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")

    self.WaitToNext = GetComponentWithPath(self.root, "WaitToNext", ComponentTypeName.Transform).gameObject

    self.lockobj = self.CachedComponents["lockobj"]
    self.xinhaoimg = self.CachedComponents["4gimg"]
    self.wifiimg = self.CachedComponents["wifiimg"]
    self.powerimg = self.CachedComponents["powerimg"]
    self.xinhaoms = self.CachedComponents["xihaoms"]
    -- self.playercopy = self.CachedComponents["playercopy"]
    self.voicebtn = self.CachedComponents["voicebtn"]

    self.LookBtnRoot = self.CachedComponents["LookBtnRoot"]
    self.sitdownbtn = self.CachedComponents["sitdownbtn"]
    self.difen = self.CachedComponents["difen"]

    self.wuxinhao = self.CachedComponents["wuxinhao"]
    self.goldAniItemList = {}

    --玩家
    self:InitPlayers()
    self:ClearDesk()

    self:ShowCountDOwnTime()
    self:InitYYContent()
    --快捷语初始化
    self:BqToggleValueChanged()
    self.lastUpdateTime = 0

    --整体缩小 背景图放大
    if ScreenAdaptat.OpenTag then
        ScreenAdaptat.SetTranXScale(self.root)
        local bg = GetComponentWithPath(self.root, "main_bg", ComponentTypeName.Transform)
        bg.localScale = UnityEngine.Vector3(1.2, 1, 1)

        local bgclose = GetComponentWithPath(self.root, "voicePannel/close", ComponentTypeName.Transform)
        bgclose.localScale = UnityEngine.Vector3(1.2, 1, 1)
    end
end



function SSSBaseView:InitPlayers()
    self.playerList = {}
    for i = 1, SSS_Static_Data.MaxPlayerCount do
        local obj = GetComponentWithPath(self.root, "Players/" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPlayer(player, obj, i)
        self.playerList[i] = player
    end
end



--重置玩家位置
function SSSBaseView:ResetPlayers(data)
    if self.bResetPlayer then
        return
    end
    local limitPlayer = data.lpc    --限制玩家数量
    local nCount = #self.playerList
    if #self.playerList == SSS_Static_Data.MaxPlayerCount and limitPlayer < nCount then  --需要空位
        --先隐藏所有节点
        for i=1, nCount do
            self.playerList[i].root:SetActive(false)
        end
        local temp = {} --缓存
        if limitPlayer == 2 then        --十三水有2人3人4人特殊处理
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[5]
        elseif limitPlayer == 3 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[3]
            temp[3] = self.playerList[6]
        elseif limitPlayer == 4 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[2]
            temp[3] = self.playerList[5]
            temp[4] = self.playerList[7]
        end
        for i=1, #temp do
            temp[i].root:SetActive(true)
        end
        self.playerList = temp
    end

    self.bResetPlayer = true
end

function SSSBaseView:InitPlayer(player, obj, index)


    -- player.copyroot = ModuleCache.ComponentUtil.InstantiateLocal(self.playercopy, obj)
    player.copyroot = GetComponentWithPath(obj, "player", ComponentTypeName.Transform).gameObject
    player.root = obj
    player.CachedComponents = {}
    player.ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(player.copyroot, "", "ComponentCache")
    if player.ComponentCache ~= nil then
        player.ComponentCache:SetCacheToLua(player.CachedComponents)
    end

    
    -- player.copyroot.transform.localPosition = Vector3.New(0, 0, 0)
    player.voiceani=player.CachedComponents["voiceAni"]
    player.lookobj = player.CachedComponents["lookobj"]
    player.headImage = player.CachedComponents["headimg"]
    player.nameText = player.CachedComponents["nametxt"]
    player.goldText = player.CachedComponents["goldtxt"]
    -- player.pointText = GetComponentWithPath(obj, "bg/point_change", ComponentTypeName.Text)
    player.readyObj = player.CachedComponents["readyobj"]
    player.offlineObj = player.CachedComponents["offlineobj"]
    player.zhuangObj = player.CachedComponents["zhuangobj"]
    player.specialObj = player.CachedComponents["specialobj"]
    player.clearCardObj = player.CachedComponents["clearcardobj"]
    player.bigIconImage = player.CachedComponents["bigimg"]
    player.cardroot = player.CachedComponents["cardroot"]
    player.daoScoreRoot = player.CachedComponents["daoroot"]
    player.daoScoreList = {}
    for i = 1, 4 do
        local temp = {}
        temp.root = GetComponentWithPath(player.copyroot, "CardRoot/DaoScore/dao_" .. i, ComponentTypeName.Transform).gameObject
        temp.bkImage = GetComponentWithPath(player.copyroot, "CardRoot/DaoScore/dao_" .. i, ComponentTypeName.Image)
        temp.iconImage = GetComponentWithPath(player.copyroot, "CardRoot/DaoScore/dao_" .. i .. "/icon", ComponentTypeName.Image)
        temp.scoreText = GetComponentWithPath(player.copyroot, "CardRoot/DaoScore/dao_" .. i .. "/score", ComponentTypeName.Text)
        temp.otherScoreText = GetComponentWithPath(player.copyroot, "CardRoot/DaoScore/dao_" .. i .. "/other_score", ComponentTypeName.Text)
        player.daoScoreList[i] = temp
        ModuleCache.ComponentUtil.SafeSetActive(temp.root, false)
    end

    player.shootRoot = player.CachedComponents["shootroot"]
    player.shootaniobj = player.CachedComponents["shootaniobj"]
    player.shootAni = player.shootaniobj
    player.daqiangtag = player.CachedComponents["daqiangtag"]
    player.shootMarkList = {}
    for i = 1, 3 do
        local temp = GetComponentWithPath(player.shootRoot, "mark_" .. i, ComponentTypeName.Transform).gameObject
        player.shootMarkList[i] = temp
        ModuleCache.ComponentUtil.SafeSetActive(player.shootMarkList[i], false)
    end

    player.goldRoot = GetComponentWithPath(player.copyroot, "bg/gold", ComponentTypeName.Transform).gameObject      --金币节点
    player.objNullSit = GetComponentWithPath(player.copyroot, "bg/NullSit", ComponentTypeName.Transform).gameObject --空位节点
    player.showcardroot=GetComponentWithPath(player.copyroot, "CardRoot/CardParent/cardroot", ComponentTypeName.Transform).gameObject
    player.cardParent = player.CachedComponents["cardparent"]
    player.cardList = {}
    player.cardList[1] = player.CachedComponents["carditemcopy"]
    player.startPos = player.cardList[1].transform.localPosition
    player.seqList = {}
    player.bqSp = player.CachedComponents["bqsp"]
    ----表情
    player.AnimationController = AnimationController:new(player.bqSp)
    player.yyBg = player.CachedComponents["yybg"]
    ----语音
    ModuleCache.ComponentUtil.SafeSetActive(player.specialObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.clearCardObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.readyObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.zhuangObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.bigIconImage.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.offlineObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.cardList[1], false)
    ModuleCache.ComponentUtil.SafeSetActive(player.shootAni.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(player.daqiangtag.gameObject, false)
    player.goldaniroot = player.CachedComponents["goldaniroot"]
    player.goldanitxt = player.CachedComponents["goldanitxt"]

    local piparent = GetComponentWithPath(self.root, "Players/infoPannel/" .. index.."/pi", ComponentTypeName.Transform).gameObject
    player.pi = ModuleCache.GamePlayerInfo.loadPlayerInfoPre("playerInfo", piparent)
    player.playerInfoBg = GetComponentWithPath(self.root, "Players/infoPannel/" .. index, ComponentTypeName.Transform).gameObject
    player.isnullplayer = false --是否是空的玩家

    ModuleCache.ComponentUtil.SafeSetActive(player.copyroot, false)
end

function SSSBaseView:InitEvent()
end

function SSSBaseView:BqToggleValueChanged()
    self.bqToggle.onValueChanged:AddListener(
        function(state)
            if state then
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, true)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, false)
            else
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, false)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, true)
            end
        end
    )
    self.bqToggle.isOn = true
end

--显示按钮状态
function SSSBaseView:ShowButtnState(data)
    ModuleCache.ComponentUtil.SafeSetActive(self.startGameButton, data.ss)
end

function SSSBaseView:ShowRoomInfo(roomInfo)
    self.roomIDText.text = roomInfo.rn
    self.roundText.text = roomInfo.rdn .. "-" .. roomInfo.rdl
    ModuleCache.ComponentUtil.SafeSetActive(self.lockobj, roomInfo.leagueinfo["ipr"])
    local op = json.decode(roomInfo.leagueinfo["leaguetableop"])
    self.difen.text="x" .. op.basechip
    local str = ""
    str = str .. "底分: " .. op.basechip .. "  "
    str = str .. "准入: " .. op.inchip .. "  "
    str = str .. "踢出: " .. op.outchip .. "\n"
    if #op.playingmethod >= 4 then
        str = str .. "玩法: " .. self.modelData.GetChildGameName(roomInfo.leagueinfo["sgi"]) .. "\n"
        str = str .. "坐庄规则: "
        local ZhuangType = string.sub(op.playingmethod, 4, 4)
        if ZhuangType == "0" then
            str = str .. "无庄家        "
        elseif ZhuangType == "1" then
            str = str .. "轮流做庄       "
        elseif ZhuangType == "2" then
            str = str .. "随机做庄       "
        end

        local maiDai = string.sub(op.playingmethod, 3, 3)
        str = str .. "猫代选项: "
        if maiDai == "1" then
            str = str .. "两猫\n"
        elseif maiDai == "2" then
            str = str .. "四猫\n"
        elseif maiDai == "0" then
            str = str .. "无猫\n"
        end
        str = str .. "选牌时间: "
        local xuanpaishijian = string.sub(op.playingmethod, 5, 5)
        if xuanpaishijian=="0" then
           str = str .. "30秒  "
        elseif xuanpaishijian=="1" then 
            str = str .. "1分钟  "
        elseif xuanpaishijian=="2" then
            str = str .. "2分钟  "
        end
        local special = string.sub(op.playingmethod, 2, 2)
        if special == "1" then
            str = str .. "玩法选择: 特殊牌型"
        else
            str = str .. "玩法选择: 无特殊牌型"
        end
    end

    str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "


    self.tableinfotxt.text = str

    -- for i = roomInfo.mpc + 1, SSS_Static_Data.MaxPlayerCount do
    --     if self.playerList[i] ~= nil then
    --         self.playerList[i].isnullplayer = true
    --         ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].copyroot, false)
    --     end
    -- end
end

--显示玩家
function SSSBaseView:ShowPlayer(player)
    local playerUI = self:GetPlayer(player.pcode)
    if playerUI ~= nil then
        playerUI.PositionStatus = player
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.copyroot, true)

        if player.uid == nil or player.uid == "" then
            self:ShowNullSit(playerUI)
            self:ClearPlayerUI(player.pcode)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, false)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.lookobj, false)
        else
            playerUI.goldRoot:SetActive(true)
            playerUI.objNullSit:SetActive(false)
            playerUI.nameText.text = player.un
            playerUI.goldText.text = player.pr
            HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)
            ----详细信息面板
            GamePlayerInfo.setPlayerInfo( playerUI.pi, player )
        end
    end
end

--显示空位置
function SSSBaseView:ShowNullSit(playerUI)
    playerUI.nameText.text = ""
    playerUI.goldRoot:SetActive(false)
    if not playerUI.isnullplayer then
        playerUI.objNullSit:SetActive(true)
    end
end

--清理玩家小局信息
function SSSBaseView:ClearPlayerUI(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        -- playerUI.pointText.text = ""

        local imgs = ModuleCache.ComponentUtil.GetComponentsInChildren(playerUI.daoScoreRoot, ComponentTypeName.Image)
        local len = imgs.Length
        for i = 0, len - 1 do
            local img = imgs[i]
            if img.color ~= Color.white then
                img.color = Color.white
            end
        end

        local texts = ModuleCache.ComponentUtil.GetComponentsInChildren(playerUI.daoScoreRoot, ComponentTypeName.Text)
        len = texts.Length
        for i = 0, len - 1 do
            local txt = texts[i]
            if txt.color ~= Color.white then
                txt.color = Color.white
            end
        end

        for i = 1, #playerUI.daoScoreList do
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.daoScoreList[i].root, false)
        end

        ModuleCache.ComponentUtil.SafeSetActive(playerUI.specialObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.zhuangObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.clearCardObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.bigIconImage.gameObject, false)
        self:HideShot(pcode)
        self:HideHandCardAni(pcode)
        self:HideHandCardList(pcode)
    end
end

--显示玩家
function SSSBaseView:ShowPlayerState(PlayerStatus)
    local playerUI = self:GetPlayer(PlayerStatus.pcode)
    if playerUI ~= nil then
        self:ClearPlayerUI(PlayerStatus.pcode)
        self:ShowSendHandCard(PlayerStatus.pcode, PlayerStatus.hcc)
        if string.tostring(PlayerStatus.sc) == "" then
            if PlayerStatus.icp then --已经选好牌
                self:ShowReadyCardPos(PlayerStatus.pcode)
            else
                --self:ShowHandCardReadyAni(PlayerStatus.pcode)
            end

            for i = 1, #PlayerStatus.sr do
                self:ShowRoadCard(PlayerStatus.sr[i], false)
            end
        else
            --直接显示牌
            self:ShowSpecialCard(PlayerStatus.pcode, PlayerStatus.sc.cards, PlayerStatus.sc.srt)
        end

        if string.tostring(PlayerStatus.rps) ~= "" then
            for i = 1, #PlayerStatus.rps do
                self:SetDaoScoreColumn(PlayerStatus.rps[i])
            end
        end

        if string.tostring(PlayerStatus.pc) ~= "" then
            self:SetAllScoreColumn(PlayerStatus.pc)
        end
    end
end

--显示准备好的牌组
function SSSBaseView:ShowReadyCardPos(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        self:HideHandCardAni(pcode)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.clearCardObj, false)
        for i = 1, #playerUI.cardList do
            local indexY = 0
            local indexX = i - 1
            if i >= 4 and i <= 8 then
                indexY = 1
                indexX = i - 5
            elseif i >= 9 then
                indexY = 2
                indexX = i - 10
            end

            local x = playerUI.startPos.x + (indexX * 45)
            local y = playerUI.startPos.y - (indexY * 85)

            --playerUI.cardList[i].transform.localPosition = Vector3.New(x, y, 0)

            playerUI.cardList[i].transform:DOLocalMove(Vector3.New(x, y, 0), 0.2)
        end
    end
end

function SSSBaseView:ShowRoadCard(ShowRoad, ani)
    if ShowRoad.ro == 1 then
        self:ShowDaoCard(ShowRoad.pcode, ShowRoad.ro, 0, ShowRoad.c, ShowRoad.rt, ani)
    elseif ShowRoad.ro == 2 then
        self:ShowDaoCard(ShowRoad.pcode, ShowRoad.ro, 3, ShowRoad.c, ShowRoad.rt, ani)
    elseif ShowRoad.ro == 3 then
        self:ShowDaoCard(ShowRoad.pcode, ShowRoad.ro, 8, ShowRoad.c, ShowRoad.rt, ani)
    end
end

function SSSBaseView:SetDaoScoreColumn(RoadPoints, ani)
    local playerUI = self:GetPlayer(RoadPoints.pcode)
    if playerUI ~= nil then
        playerUI.daoScoreList[RoadPoints.ro].bkImage.sprite = self:GetDaoBkSprite(RoadPoints.rt)
        playerUI.daoScoreList[RoadPoints.ro].iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "mix_" .. RoadPoints.rt)
        playerUI.daoScoreList[RoadPoints.ro].iconImage:SetNativeSize()

        playerUI.daoScoreList[RoadPoints.ro].scoreText.text = (RoadPoints.pt < 0 and "" or "+") .. tostring(RoadPoints.pt)
        playerUI.daoScoreList[RoadPoints.ro].scoreText.font = RoadPoints.pt < 0 and self.delFont or self.addFont

        ModuleCache.ComponentUtil.SafeSetActive(playerUI.daoScoreList[RoadPoints.ro].otherScoreText.gameObject, RoadPoints.apt > 0)

        playerUI.daoScoreList[RoadPoints.ro].otherScoreText.text = "(" .. (RoadPoints.apt < 0 and "" or "+") .. tostring(RoadPoints.apt) .. ")"
        playerUI.daoScoreList[RoadPoints.ro].otherScoreText.font = RoadPoints.pt < 0 and self.delFont or self.addFont

        if RoadPoints.apt > 0 then
            playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-95, 0, 0)
            playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-15, 0, 0)
            playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(65, 0, 0)
        else
            playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-71, 0, 0)
            playerUI.daoScoreList[RoadPoints.ro].scoreText.transform.localPosition = Vector3.New(23, 0, 0)
        end

        local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.daoScoreList[RoadPoints.ro].root, ComponentTypeName.CanvasGroup)
        canvas.alpha = 0
        if ani then
            local rootTransforom = playerUI.daoScoreList[RoadPoints.ro].root.transform
            local postion = rootTransforom.localPosition
            rootTransforom.localPosition = Vector3.New(rootTransforom.localPosition.x + 100, rootTransforom.localPosition.y, 0)
            rootTransforom:DOLocalMove(postion, 0.2)
            DoTweenBridge.DOFade(canvas, 1, 0.2)
        else
            canvas.alpha = 1
        end

        ModuleCache.ComponentUtil.SafeSetActive(playerUI.daoScoreList[RoadPoints.ro].root, true)
    end
end

function SSSBaseView:SetAllScoreColumn(PointsChange)
    local playerUI = self:GetPlayer(PointsChange.pcode)
    if playerUI ~= nil then
        playerUI.daoScoreList[4].scoreText.text = (PointsChange.pt < 0 and "" or "+") .. tostring(PointsChange.pt)
        playerUI.daoScoreList[4].scoreText.font = PointsChange.pt < 0 and self.delFont or self.addFont
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.daoScoreList[4].root, true)
    end
end

--显示牌的结果
function SSSBaseView:ShowDaoCard(pcode, dao, startPos, cards, resultType, ani)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        playerUI.daoScoreList[dao].bkImage.sprite = self:GetDaoBkSprite(resultType)
        playerUI.daoScoreList[dao].iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "mix_" .. resultType)
        playerUI.daoScoreList[dao].iconImage:SetNativeSize()
        local cardList = string.split(cards, ",")

        for i = 1, #cardList do
            local item = playerUI.cardList[i + startPos]
            if item ~= nil then
                ModuleCache.ComponentUtil.SafeSetActive(item, true)
                local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
                if ani then
                    local rect = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
                    -- local b_index = rect:GetSiblingIndex()

                    local seq = DOTween.Sequence()

                    local rotate_1 = rect:DORotate(Vector3.New(0, -90, 0), 0.1)
                    local rotate_2 = rect:DORotate(Vector3.New(0, 0, 0), 0.1)
                    seq:Append(rotate_1)
                    seq:AppendCallback(
                        function()
                            cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, cardList[i])
                            rect:SetAsLastSibling()
                        end
                    )
                    seq:Append(rotate_2)
                    seq:AppendInterval(0.6)
                    seq:AppendCallback(
                        function()
                            -- rect:SetSiblingIndex(b_index)
                        end
                    )
                else
                    cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, cardList[i])
                end
            end
        end

        if ani then
            local soundNamePath = "sssbase/sound/table/" .. (playerUI.PositionStatus.sex == 2 and "woman" or "man") .. "/" .. tostring(resultType) .. ".bytes"
            ModuleCache.SoundManager.play_sound("sssbase", soundNamePath, tostring(resultType))
        end
    end
end

--得到背景
function SSSBaseView:GetDaoBkSprite(resultType)
    if resultType == 1 or resultType == 2 or resultType == 3 or resultType == 5 or resultType == 9 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "dao_bg_2")
    else
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "dao_bg_1")
    end
end

--查找玩家
function SSSBaseView:GetPlayer(pcode)
    for i = 1, #self.playerList do
        if self.playerList[i].pcode == pcode then
            return self.playerList[i]
        end
    end
    return nil
end

function SSSBaseView:ShowPlayerCardStatus(PlayerStatus)
    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, not PlayerStatus.ol)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.rd and not PlayerStatus.rp)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.lookobj, PlayerStatus.watchstatus)
    end
end

function SSSBaseView:ClearDesk()
end

function SSSBaseView:ShowPlayerReadyState(pcode, isShow)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, isShow)
    end
end

function SSSBaseView:ShowReadyButton(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, isShow)
end

function SSSBaseView:ShowLookObjRoot(isShow, isNeedSitDown)
    ModuleCache.ComponentUtil.SafeSetActive(self.LookBtnRoot, isShow)
    if not isShow  then	--已经坐下 等待下一局
        self.WaitToNext:SetActive(isNeedSitDown)
    end
end

function SSSBaseView:ShowCountDOwnTime(cd)
    if string.tostring(cd) == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    else
        local str = string.split(cd, ":")
        if #str == 2 then
            self.countdownText.text = str[2]
        else
            self.countdownText.text = cd
        end
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, true)
    end
    if self.startgameanimation.activeSelf then
        ModuleCache.ComponentUtil.SafeSetActive(self.startgameanimation, false)
    end
end

--发牌
function SSSBaseView:ShowSendHandCard(pcode, cardsCount)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil and cardsCount > 0 then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.clearCardObj, true)
        for i = 1, cardsCount do
            local item = nil
            if i > #playerUI.cardList then
                item = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.cardList[1], playerUI.cardParent)
                playerUI.cardList[i] = item
                item.name = tostring(i)
            else
                item = playerUI.cardList[i]
            end
            item.transform.localPosition = Vector3.New(0 + (i - 1) * 15, 0, 0)
            local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
            cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, "back")
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
        end
    end
end

--显示牌
function SSSBaseView:ShowSpecialCard(pcode, cards, specialType)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        self:HideHandCardAni(pcode)

        local list = string.split(cards, ",")
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.specialObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.clearCardObj, false)
        for i = 1, #list do
            local item = nil
            if i > #playerUI.cardList then
                item = ModuleCache.ComponentUtil.InstantiateLocal(playerUI.cardList[1], playerUI.cardParent)
                playerUI.cardList[i] = item
                item.name = tostring(i)
            else
                item = playerUI.cardList[i]
            end
            item.transform.localPosition = Vector3.New(0 + (i - 1) * 25, 0, 0)
            local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
            cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
        end

        if specialType > 0 and specialType < 14 then
            playerUI.bigIconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "type_" .. specialType)
            playerUI.bigIconImage:SetNativeSize()
            playerUI.bigIconImage.transform.localScale = Vector3.New(0.4, 0.4, 0.4)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.bigIconImage.gameObject, true)
        end
    end
end

--特殊牌的标志显示
function SSSBaseView:ShowSpecialCardFlag(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        self:HideHandCardAni(pcode)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.specialObj, true)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.clearCardObj, false)
    end
end

--隐藏手牌
function SSSBaseView:HideHandCardList(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        for i = 1, #playerUI.cardList do
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardList[i], false)
            local img = ModuleCache.ComponentManager.GetComponentWithPath(playerUI.cardList[i], "", ComponentTypeName.Image)
            if img.color ~= Color.white then
                img.color = Color.white
            end
        end
    end
end

--显示庄家位置
function SSSBaseView:ShowBankerPos(BankerPlayer)
    local playerUI = self:GetPlayer(BankerPlayer.pcode)
    if playerUI ~= nil then
        if BankerPlayer.as == 1 then
            local pos = playerUI.zhuangObj.transform.position
            playerUI.zhuangObj.transform.position = Vector3.New(0, 0, 0)
            playerUI.zhuangObj.transform.localScale = Vector3.New(0.5, 0.5, 0.5)
            playerUI.zhuangObj.transform:DOMove(pos, 1)
            playerUI.zhuangObj.transform:DOScale(Vector3.New(1, 1, 1), 1)
        end
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.zhuangObj, true)
    end
end

--打枪
function SSSBaseView:ShotAni(shot)
    local formPlayerUI = self:GetPlayer(shot.pf)
    local toPlayerUI = self:GetPlayer(shot.pt)

    if formPlayerUI ~= nil and toPlayerUI ~= nil then
        self:HideShot(shot.pf)
        self:HideShot(shot.pt)
        self:ToGray(toPlayerUI)

        ModuleCache.ComponentUtil.SafeSetActive(formPlayerUI.shootAni.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(formPlayerUI.daqiangtag.gameObject, true)

        local angel = HelpFun.GetAngle(toPlayerUI.shootAni.transform.position, formPlayerUI.shootAni.transform.position)
        formPlayerUI.shootAni.transform.localEulerAngles = Vector3.New(0, 0, angel)
        --formPlayerUI.shootAni.enabled = true
        --formPlayerUI.shootAni:Play(0)
        ModuleCache.SoundManager.play_sound("sssbase", "sssbase/sound/table/da_qiang.bytes", "da_qiang")
        local index = 1
        local alltime = shot.sm / 1000
        local pertime = alltime / 3
        local played=false
        local timeEvent =
            self:subscibe_time_event(alltime, false, 0):SetIntervalTime(
            pertime,
            function(t)
                ModuleCache.ComponentUtil.SafeSetActive(toPlayerUI.shootMarkList[index], true)
                index = index + 1
                if not played then
                ModuleCache.SoundManager.play_sound("sssbase", "sssbase/sound/table/bullet_boom.bytes", "bullet_boom")
                played=true
                end
            end
        ):OnComplete(
            function(t)
            end
        )
    end
end


function SSSBaseView:subscibe_time_event(t,b, n)

  return  self.viewroot:subscibe_time_event(t,b,n)
end



function SSSBaseView:ToGray(player)
    local imgs = ModuleCache.ComponentUtil.GetComponentsInChildren(player.daoScoreRoot, ComponentTypeName.Image)
    local len = imgs.Length
    for i = 0, len - 1 do
        local img = imgs[i]
        if img.color ~= Color.gray then
            img.color = Color.gray
        end
    end

    local texts = ModuleCache.ComponentUtil.GetComponentsInChildren(player.daoScoreRoot, ComponentTypeName.Text)
    len = texts.Length
    for i = 0, len - 1 do
        local txt = texts[i]
        if txt.color ~= Color.gray then
            txt.color = Color.gray
        end
    end

    if player ~= nil then
        for i = 1, #player.cardList do
            local img = ModuleCache.ComponentManager.GetComponentWithPath(player.cardList[i], "", ComponentTypeName.Image)
            if img.color ~= Color.gray then
                img.color = Color.gray
            end
        end
    end
end

function SSSBaseView:HideShot(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.shootAni.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.daqiangtag.gameObject, false)

        for i = 1, #playerUI.shootMarkList do
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.shootMarkList[i], false)
        end
    end
end

--手牌准备动画效果
function SSSBaseView:ShowHandCardReadyAni(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        self:HideHandCardAni(pcode)
        local setPosEnd = function()
            for i = 1, #playerUI.cardList do
                local rect = ModuleCache.ComponentManager.GetComponent(playerUI.cardList[i], ComponentTypeName.RectTransform)
                local seq = DOTween.Sequence()
                local jump_up = DoTweenBridge.DOAnchorPos(rect, Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y + 40), 0.1, false)
                local jump_down = DoTweenBridge.DOAnchorPos(rect, Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y), 0.1, false)

                seq:Append(jump_up)
                seq:Append(jump_down)
                -- seq:AppendInterval(0.4):SetLoops(1)
                -- playerUI.seqList[i] = seq
                WaitForSeconds(0.02)
            end
        end
        --HelpFun.LogMain("手牌动画")
        coroutine.start(setPosEnd)
    end
end

--结束牌的动画
function SSSBaseView:HideHandCardAni(pcode)
    local playerUI = self:GetPlayer(pcode)
    if playerUI ~= nil then
        --for i = 1, #playerUI.seqList do
        --    playerUI.seqList[i]:Kill()
        --end
        playerUI.seqList = {}
    end
end

function SSSBaseView:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())

    local batteryValue = GameSDKInterface:GetCurBatteryLevel()
    batteryValue = batteryValue / 100
    self.batteryImage.fillAmount = batteryValue
end

function SSSBaseView:ShowTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, true)
end

function SSSBaseView:CloseTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, false)
end

function SSSBaseView:ShowStartGame()
    if not self.startgameanimation.activeSelf then
        ModuleCache.ComponentUtil.SafeSetActive(self.startgameanimation, true)
        ModuleCache.SoundManager.play_sound("sssbase", "sssbase/sound/table/startgame.bytes", "startgame")
        ModuleCache.ComponentUtil.SafeSetActive(self.countdownPanel, false)
    --self:HideGoldAni()
    end
end

local randomnum = 30
function SSSBaseView:AddGoldAni(startp, num)
    for i = 1, num do
        local item = nil
        if #self.goldAniItemList > 0 then
            item = self.goldAniItemList[1]
            table.remove(self.goldAniItemList, 1)
            item.transform:SetParent(self.goldanicenter.transform)
        else
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldanicopy, self.goldanicenter)
        end
        item.transform.localPosition = Vector3.New(startp.x + math.random(-randomnum, randomnum), startp.y + math.random(-randomnum, randomnum), 0)
    end
end

--小局结算动画效果
function SSSBaseView:ShowPointResult(ResultData)
    self.WinPlayerList = {}
    self.totoalWinnum = 0
    for i = 1, #ResultData.items do
        local playerUI = self:GetPlayer(ResultData.items[i].pcode)
        if playerUI ~= nil then
            local point = ResultData.items[i].points < 0 and tostring(ResultData.items[i].points) or "+" .. tostring(ResultData.items[i].points)
            if ResultData.items[i].points < 0 then
                self:AddGoldAni(playerUI.root.transform.localPosition, 20)
                playerUI.goldanitxt.font = self.goldaniLoseFont
                playerUI.goldanitxt.text = point
            else
                local winplayer = {}
                winplayer.winnum = ResultData.items[i].points
                self.totoalWinnum = self.totoalWinnum + ResultData.items[i].points
                winplayer.pos = playerUI.root.transform.localPosition
                table.insert(self.WinPlayerList, winplayer)
                playerUI.goldanitxt.font = self.goldaniWinFont
                playerUI.goldanitxt.text = point
            end
        end
    end

    local goldnum = self.goldanicenter.transform.childCount
    local curindex = 0

    ModuleCache.SoundManager.play_sound("sssbase", "sssbase/sound/table/sound_gold.bytes", "sound_gold")

    for i = 1, #self.WinPlayerList do
        local num = math.floor(self.WinPlayerList[i].winnum / self.totoalWinnum * goldnum)
        for j = 1, num do
            if curindex < goldnum then
                local item = self.goldanicenter.transform:GetChild(curindex)
                item.transform:DOLocalMove(
                    Vector3.New(self.WinPlayerList[i].pos.x + math.random(-randomnum, randomnum), self.WinPlayerList[i].pos.y + math.random(-randomnum, randomnum), 0),
                    math.random(5, 15) / 10.0
                )
                ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, true)
            end
            curindex = curindex + 1
        end
    end

    if curindex < goldnum then
        for i = 1, goldnum - curindex do
            local item = self.goldanicenter.transform:GetChild(curindex)
            ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, false)
            curindex = curindex + 1
        end
    end

    coroutine.start(
        function(items)
            coroutine.wait(1.1)
            self:HideGoldAni()
            for i = 1, #ResultData.items do
                local playerUI = self:GetPlayer(ResultData.items[i].pcode)
                if playerUI ~= nil then
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, true)
                end
            end
            coroutine.wait(2)
            for i = 1, #ResultData.items do
                local playerUI = self:GetPlayer(ResultData.items[i].pcode)
                if playerUI ~= nil then
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, false)
                end
            end
            for i = 0, #self.playerList - 1 do
                self:ClearPlayerUI(i)
            end
        end
    )
end

function SSSBaseView:HideGoldAni()
    local goldnum = self.goldanicenter.transform.childCount

    for i = 1, goldnum do
        local item = self.goldanicenter.transform:GetChild(0)
        ModuleCache.ComponentUtil.SafeSetActive(item.gameObject, false)
        table.insert(self.goldAniItemList, item.gameObject)
        item.transform:SetParent(self.goldanicopy.transform.parent)
    end
end

function SSSBaseView:ShowPlayerBq(index, bIndex) ---玩家表情显示
    local playerUI = self:GetPlayer(index) --self.playerList[1]
    local sps = {}
    local list = string.split(SSS_Static_Data.BqConfig[bIndex], ",")
    local count = list[2]
    for i = 1, count do
        local spName = "desk_bq" .. bIndex .. "_" .. i
        sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

    local sex = playerUI.PositionStatus.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(SSS_Static_Data.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random( 1, soundnum)
    local soundName = "biaoqing"..bIndex.."_"..randindex
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

function SSSBaseView:InitYYContent()
    local Str = SSS_Static_Data.KuaiJieYu
    local contents = TableUtil.get_all_child(self.yyParent)
    for i = 1, #contents do
        contents[i]:SetActive(false)
    end
    ----HelpFun.LogMain('--------------Str'..stringutil.table2string (Str))
    for i = 1, #Str do
        contents[i]:SetActive(true)
        local sText = ModuleCache.ComponentManager.GetComponentInChildren(contents[i], ComponentTypeName.Text)
        sText.text = Str[i]
    end
end

function SSSBaseView:ShowPlayerSaid(index, sIndex) ---玩家快捷语显示
    local playerUI = self:GetPlayer(index)
    local sex=playerUI.PositionStatus.sex
    local path = ""
    if sex == 2 then
        path="public/sound/biaoqing/female/" 
    else
        path="public/sound/biaoqing/male/" 
    end
    local soundName=tostring(sIndex)
    ModuleCache.SoundManager.play_sound('public', path..soundName .. ".bytes", soundName)
    local sText = ModuleCache.ComponentManager.GetComponentInChildren(playerUI.yyBg, ComponentTypeName.Text)
    sText.text = SSS_Static_Data.KuaiJieYu[sIndex]
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg, true)
    coroutine.start(
        function()
            coroutine.wait(2)
            local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.yyBg, ComponentTypeName.CanvasGroup)
            DoTweenBridge.DOFade(canvas, 0, 0.8):OnComplete(
                function()
                    playerUI.yyBg:SetActive(false)
                    canvas.alpha = 1
                end
            )
        end
    )
end

function SSSBaseView:on_update()
    for i = 1, #self.playerList do
        self.playerList[i].AnimationController:Update()
    end
    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
        self.lastUpdateTime = Time.realtimeSinceStartup
        self:RefreshPowerandXinhao()
    end
end

function SSSBaseView:RefreshPowerandXinhao()
    if not ModuleCache.GameManager.isEditor then
        local powernum = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
        self.powerimg.fillAmount = powernum / 100
        local xinhaotype = ModuleCache.GameSDKInterface:GetCurSignalType()
        ModuleCache.ComponentUtil.SafeSetActive(self.xinhaoimg.gameObject, xinhaotype ~= "wifi" and xinhaotype ~= "none")
        ModuleCache.ComponentUtil.SafeSetActive(self.wifiimg.gameObject, xinhaotype == "wifi")
        ModuleCache.ComponentUtil.SafeSetActive(self.wuxinhao.gameObject, xinhaotype == "none")
        if xinhaotype == "none" then
            self.xinhaoms.text =  "无信号"
            self.xinhaoms.color = Color.red
            return
        end
        
        local xinhaoqingdu = ModuleCache.GameSDKInterface:GetCurSignalStrenth()
        if xinhaotype ~= "wifi" and xinhaotype ~= "none" then
            --self.xinhaoimg.fillAmount = xinhaoqingdu / 4
            self.xinhaoimg.fillAmount = 1
        end
        if xinhaotype == "wifi" then
            if xinhaoqingdu > 3 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_1")
            elseif xinhaoqingdu > 1 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_2")
            else
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_3")
            end
        end

        if xinhaoqingdu > 3 then
            self.xinhaoms.text = tostring(math.random(30, 100)) .. "ms"
            self.xinhaoms.color = Color.green
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_1")
        elseif xinhaoqingdu > 1 then
            self.xinhaoms.text = tostring(math.random(150, 300)) .. "ms"
            self.xinhaoms.color = Color.yellow
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_2")
        else
            self.xinhaoms.text = tostring(math.random(300, 500)) .. "ms"
            self.xinhaoms.color = Color.red
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_3")
        end
    end
end

--播放语音
function SSSBaseView:Playvoice(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

function SSSBaseView:Onvoicestop(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end






return SSSBaseView
end


return NewSSSBaseView