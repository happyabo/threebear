




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local PJTableView = class('PJTableView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "pj/module/table/pj_tablecard.atlas"
local pjTableAtlasPath = "pj/module/table/pj_table.atlas"
local GameSDKInterface = ModuleCache.GameSDKInterface

local string = string

function PJTableView:initialize(...)
   
    View.initialize(self, "pj/prefabs/pjtable.bytes", "PJTable", 0)

    self.roomIDText = GetComponentWithPath(self.root, "MenuCanvas/bg/RoomNum/roominfo", ComponentTypeName.Text) --房号
    self.timeText = GetComponentWithPath(self.root, "MenuCanvas/bg/HardwareInfo", ComponentTypeName.Text)   --时间
    self.batteryImage = GetComponentWithPath(self.root, "MenuCanvas/bg/HardwareInfo/Battery/Percent", ComponentTypeName.Image)  --电量图片

    --房间按钮
    self.exitButton = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_exit", ComponentTypeName.Button) --退出按钮
    self.settingButon = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_set", ComponentTypeName.Button)    --设置按钮
    self.ruleButon = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_roomInfo", ComponentTypeName.Button)    --玩法按钮

    --游戏按钮
    self.btnReady = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_ready", ComponentTypeName.Button)    --准备按钮
    self.btnStart = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_start", ComponentTypeName.Button)    --开始按钮
    self.btnShare = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_share", ComponentTypeName.Button)    --分享按钮
    self.btnCopyRoom = GetComponentWithPath(self.root, "MenuCanvas/bg/btn_copy", ComponentTypeName.Button)    --复制房间信息按钮

    --庄家列表
    self.objZhuangListParent = GetComponentWithPath(self.root, "MenuCanvas/bg/BankListPart/quickgrid/content", ComponentTypeName.Transform).gameObject    --庄家列表父节点
    self.objZhuangInfoItem = GetComponentWithPath(self.root, "MenuCanvas/bg/BankListPart/item", ComponentTypeName.Transform).gameObject    --庄家信息
    self.btnShangZhuang = GetComponentWithPath(self.root, "MenuCanvas/bg/BankListPart/btn_shangzhuang", ComponentTypeName.Button)    --上庄
    self.btnXiaZhuang = GetComponentWithPath(self.root, "MenuCanvas/bg/BankListPart/btn_xiazhuang", ComponentTypeName.Button)    --下庄

    --抢庄与下注
    self.OperationParent = GetComponentWithPath(self.root, "MenuCanvas/bg/OperationBtnsParent", ComponentTypeName.Transform).gameObject    --控制面板Root
    self.btnQiangZhuang = GetComponentWithPath(self.OperationParent, "btn_qiangzhuang", ComponentTypeName.Button)    --抢庄按钮
    self.btnBuQiang = GetComponentWithPath(self.OperationParent, "btn_buqiang", ComponentTypeName.Button)    --抢庄按钮
    self.btnCancleChip = GetComponentWithPath(self.OperationParent, "btn_chongxinxiazhu", ComponentTypeName.Button)    --撤销下注

    self.objBtnChipParent = GetComponentWithPath(self.root, "MenuCanvas/bg/MultiParent", ComponentTypeName.Transform).gameObject    --下注筹码Root
    self.btnChipType = {}
    for i=1,4 do
        self.btnChipType[i] = GetComponentWithPath(self.objBtnChipParent, "layout/btn_beishu" .. i, ComponentTypeName.Transform).gameObject   --下注筹码1
    end    

    --CD
    self.objCDParent = GetComponentWithPath(self.root, "MenuCanvas/bg/CD", ComponentTypeName.Transform).gameObject
    self.txtCD = GetComponentWithPath(self.root, "MenuCanvas/bg/CD/txt_Cd", ComponentTypeName.Text)
    self.objCDImgs = {}
    for i=1,5 do
        self.objCDImgs[i] = GetComponentWithPath(self.root, "MenuCanvas/bg/CD/type_Cd" .. i, ComponentTypeName.Transform).gameObject
    end

    --玩家
    self.playerList = {} 
    for i = 1, 8 do
        local obj = GetComponentWithPath(self.root, "bg/Players/" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPlayer(player, obj)
        self.playerList[i] = player
    end
    local objZhuang = GetComponentWithPath(self.root, "bg/ZhuangPlayer", ComponentTypeName.Transform).gameObject
    self.zhuangPlayer = {}
    self:InitPlayer(self.zhuangPlayer, objZhuang)

    --下注轮次
    self.objSummaryRoot = GetComponentWithPath(self.root, "MenuCanvas/bg/CurSummary", ComponentTypeName.Transform).gameObject  --轮次主obj
    self.txtSummaryRound = GetComponentWithPath(self.objSummaryRoot, "curRound", ComponentTypeName.Text)  --轮次
    self.txtSummaryChips = GetComponentWithPath(self.objSummaryRoot, "totalChips", ComponentTypeName.Text)  --总下注
    self.txtSummaryCurChips = GetComponentWithPath(self.objSummaryRoot, "curChips", ComponentTypeName.Text)  --玩家下注

    --筹码桌
    self.GameView = require("package.pj.module.pj_table.pj_table_GameView")
    self.GameView:Init(self.root, self)

    --骰子
    self.objDicesParent = GetComponentWithPath(self.root, "MenuCanvas/bg/DiceParent", ComponentTypeName.Transform).gameObject  --骰子的Root
    self.imgDices1 = GetComponentWithPath(self.objDicesParent, "dice2", ComponentTypeName.Image) 
    self.imgDices2 = GetComponentWithPath(self.objDicesParent, "dice1", ComponentTypeName.Image) 

    --输赢走势
    self.WinChart = {}
    self.WinChart[1] = {}
    self.WinChart[2] = {}
    self.WinChart[3] = {}
    for i=1,8 do
        self.WinChart[1][i] = GetComponentWithPath(self.root, "MenuCanvas/bg/RunChartPart/SM/" .. i, ComponentTypeName.Image)  --顺门
        self.WinChart[2][i] = GetComponentWithPath(self.root, "MenuCanvas/bg/RunChartPart/TM/" .. i, ComponentTypeName.Image)  --天门
        self.WinChart[3][i] = GetComponentWithPath(self.root, "MenuCanvas/bg/RunChartPart/DM/" .. i, ComponentTypeName.Image)  --倒门
    end

    self.imgBriefSummaryTag = GetComponentWithPath(self.root, "MenuCanvas/bg/BriefSummaryTag", ComponentTypeName.Image) --结果展示
end

function PJTableView:InitPlayer(player, obj)
    player.root = obj
    player.headImage = GetComponentWithPath(obj, "content/avatar", ComponentTypeName.Image)     --头像
    player.nameText = GetComponentWithPath(obj, "content/nickname", ComponentTypeName.Text)     --名字
    player.goldText = GetComponentWithPath(obj, "content/socre", ComponentTypeName.Text)        --金币
    player.pointText = GetComponentWithPath(obj, "content/avatar/mix_socre", ComponentTypeName.Text)    --当前盘输赢金币
    player.readyObj =  GetComponentWithPath(obj, "content/avatar/ready_icon", ComponentTypeName.Transform).gameObject   --准备状态
    player.offlineObj =  GetComponentWithPath(obj, "content/avatar/offline_icon", ComponentTypeName.Transform).gameObject   --离线状态

    
end

function PJTableView:ShowRoomInfo(roomInfo)
    self.roomIDText.text = "房号:" .. roomInfo.rn
end

--显示按钮状态
function PJTableView:ShowButtnState( data)
    ModuleCache.ComponentUtil.SafeSetActive(self.btnStart.gameObject, data.ss)
    ModuleCache.ComponentUtil.SafeSetActive(self.btnShare.gameObject, data.ssf)
    ModuleCache.ComponentUtil.SafeSetActive(self.btnCopyRoom.gameObject, data.ssf)
end

--显示CD状态
-- 0:下注时间 1:开牌时间 2:休闲时间 3:抢庄时间
function PJTableView:ShowCDState(data)
    local nCD = tonumber(data.cd)
    if nCD ~= nil  then
        self.objCDParent:SetActive(true)
        self.txtCD.text = data.cd
        self.objCDImgs[1]:SetActive(data.cp == 0)
        self.objCDImgs[2]:SetActive(data.cp == 1)
        self.objCDImgs[3]:SetActive(data.cp == 2)
        self.objCDImgs[4]:SetActive(data.cp == 3)
        self.objCDImgs[5]:SetActive(data.cp == 5)
    else 
        self.txtCD.text = '0'
        self.objCDParent:SetActive(false)
    end
end

--查找玩家
function PJTableView:GetPlayer(pcode)
    if self.zhuangPlayer.PositionStatus ~= nil and self.zhuangPlayer.PositionStatus.pcode == pcode then
        return self.zhuangPlayer
    end
    for i = 1, #self.playerList do
        if self.playerList[i].pcode == pcode then
            return self.playerList[i]
        end
    end
    return nil
end

--显示玩家
function PJTableView:ShowPlayer(player)

    --如果之前位置有数据 则先隐藏（庄家冲突）
    for i=1,#self.playerList do
        if self.playerList.PositionStatus ~= nil and self.playerList.PositionStatus.pcode == player.pcode then
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].root, false)
            break
        end
    end
    
    local playerUI = self:GetPlayer(player.pcode)
    if playerUI ~= nil then
        playerUI.PositionStatus = player
        if player.uid == nil or player.uid == "" then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, false)
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
            playerUI.nameText.text = player.un
            playerUI.goldText.text = player.pr
            HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)
        end  
    end
end

function PJTableView:ShowPlayerCardStatus(PlayerStatus)
    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj,  not PlayerStatus.ol)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.rd and not PlayerStatus.rp)
    end
end

function PJTableView:ShowReadyButton(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.btnReady.gameObject, isShow)
end

function PJTableView:ShowBatteryAndTimeInfo()

    self.timeText.text = os.date("%H:%M", os.time())

    local batteryValue = GameSDKInterface:GetCurBatteryLevel()
    batteryValue = batteryValue / 100
    self.batteryImage.fillAmount = batteryValue    
end

--清理桌子
function PJTableView:ClearTable()
    self.objSummaryRoot:SetActive(false)
    self.GameView:ClearTable()
end

--清理玩家状态
function PJTableView:ClearPlayerState(players)
    for i=1,#players.items do
        local player = self:GetPlayer(players.items[i].pcode)
        if self.zhuangPlayer.pcode ~= nil and self.zhuangPlayer.pcode == players.items[i].pcode then
            player = self.zhuangPlayer
        end
        player.readyObj:SetActive(false)
    end
    
end

--庄家位置
function PJTableView:ShowBanker(data)
    local player = self:GetPlayer(data.pcode)
    ModuleCache.ComponentUtil.SafeSetActive(player.root, false)
    self.zhuangPlayer.PositionStatus = player.PositionStatus
    local playerUI = self.zhuangPlayer
    if player.PositionStatus.uid == nil or player.PositionStatus.uid == "" then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, false)
    else
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
        playerUI.nameText.text = player.PositionStatus.un
        playerUI.goldText.text = player.PositionStatus.pr
        HelpFun.DownLoadAndSetImage(player.PositionStatus.ua, playerUI.headImage)
    end  
end

--庄家列表
function PJTableView:ShowBankerList(data)
    self.btnShangZhuang.gameObject:SetActive(data.status == 0)
    self.btnXiaZhuang.gameObject:SetActive(data.status == 1)

    --先删除原有的
    local nCount = self.objZhuangListParent.transform.childCount
    for i=1,nCount do
        UnityEngine.GameObject.DestroyImmediate(self.objZhuangListParent.transform:GetChild(0).gameObject)
    end

    --新增
    for i=1,#data.list do
        local item = UnityEngine.GameObject.Instantiate(self.objZhuangInfoItem)
        item.transform.parent = self.objZhuangListParent.transform
        item.transform.localScale = UnityEngine.Vector3.one
        local txtIndex = GetComponentWithPath(item, "Nov", ComponentTypeName.Text) 
        local txtName = GetComponentWithPath(item, "name", ComponentTypeName.Text) 
        txtIndex.text = tostring(i)
        txtName.text = data.list[i].username
        item:SetActive(true)
    end
end

--下注信息
function PJTableView:ShowChipInfo(data)
    self.objSummaryRoot:SetActive(true)
    self.txtSummaryRound.text = data.cnr
    self.txtSummaryCurChips.text = data.cc
    self.txtSummaryChips.text = data.tc
end

--操作按钮
function PJTableView:ShowOperation(data)
    self.OperationParent:SetActive(data.show)
    self.btnQiangZhuang.gameObject:SetActive(data.qz)
    self.btnBuQiang.gameObject:SetActive(data.qz)
    self.btnCancleChip.gameObject:SetActive(data.cx)
    --筹码按钮是否显示
    self.objBtnChipParent:SetActive(data.xz)
    if not data.xz then
        self.bCanTuiZhu = false
    end
end

--底分按钮设置
function PJTableView:SetScoreBtns(scoreList, curScore)
    self.socreList = scoreList or self.socreList
    if scoreList == nil then
        return
    end
    local nCount = #scoreList
    if nCount > 4 then
        nCount = 4
    end
    self.objBtnChipParent:SetActive(nCount > 0)
    for i=1, nCount do
        local img = GetComponentWithPath(self.btnChipType[i].gameObject, "Image", ComponentTypeName.Image)
        local txt = GetComponentWithPath(self.btnChipType[i].gameObject, "Text", ComponentTypeName.Text)
        img.gameObject:SetActive(scoreList[i] == tostring(curScore))
        txt.text = scoreList[i]
        local ret = scoreList[i] == tostring(curScore)
        if ret then
            self.curChip = curScore
        end
    end
    self.bCanTuiZhu = true
end

--设置底分
function PJTableView:SetScoreBtnsIndex(index)
    if self.socreList == nil or self.socreList[index] == nil  then
        return
    end
    local score = tonumber(self.socreList[index])
    self:SetScoreBtns(self.socreList, score)
end

--输赢走势
function PJTableView:ShowWinLoseTrend(data)
    local wins = data.wtl
    local imgWin = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/zjh/gou.bytes", "gou")
    local imgLose = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/zjh/cha.bytes", "cha")
    for i=1,#wins do
        for n=1,3 do
            local state = {}
            local curStates = tonumber(wins[i])
            state[1] = math.floor(curStates / 100)
            state[2] = math.floor(curStates % 100 / 10)
            state[3] = curStates % 10
            self.WinChart[n][i].gameObject:SetActive(state[n] ~= 0)
            if state[n] == 1 then
                self.WinChart[n][i].sprite = imgWin
            else
                self.WinChart[n][i].sprite = imgLose
            end
            
        end
    end
end

--胜负结果展示
function PJTableView:ShowBriefSummary(data)
    --展示结果  data.pjrt  1-通杀 2-通赔, 如果<= 0,则判断自己是输还是赢还是和
    local type = 1
    if data.pjrt == 1 then  --通杀
        type = 1
    elseif data.pjrt == 2 then --通赔
        type = 2
    else
        type = 4    --先默认是输
        if data.wpcs ~= nil then
            for i=1,#data.wpcs do   --遍历胜列表
                if data.wpcs[i] == self.myPCode then
                    type = 3
                end
            end    
        end
        if data.items ~= nil then
            for i=1,#data.items do   --遍历平列表
                if data.items[i].pcode == self.myPCode then
                    type = 5
                end
            end
        end
    end
    --设置图片
    local picName = {"brc_tongsha", "brc_tongpei", "brc_ying", "brc_shu", "brc_ping"}
    self.imgBriefSummaryTag.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/module/texture/pj2/" .. picName[type] ..".bytes", picName[type])
    self.imgBriefSummaryTag:SetNativeSize()
    self.imgBriefSummaryTag.gameObject:SetActive(true)
    local sequence = self:create_sequence()
    sequence:Append(self.imgBriefSummaryTag.transform:DOScale(Vector3.New(0,0,0), 0.5):From()):OnComplete(function()
        self.imgBriefSummaryTag.gameObject:SetActive(false)
    end)
    

    --播放声音
    local soundName = {"tongsha", "tongpei", "win", "lose", "ping"}
    ModuleCache.SoundManager.play_sound('pj', "pj/sounds/pjsound/" .. soundName[type] .. ".bytes",  soundName[type])
    
    --移动筹码
    coroutine.start(function()
        self.GameView:PlayChipsMoveAnima(data)
    end)
end

--输赢数额展示
function PJTableView:ShowPointChange(data)
    local player = self:GetPlayer(data.pcode)
    if data.pt >= 0 then
        player.pointText.text = "+" .. tostring(data.pt) .. "元"
    else
        player.pointText.text = "" .. tostring(data.pt) .. "元"
    end
    local group = player.pointText.transform:GetComponent("CanvasGroup")
    group.alpha = 1
    player.pointText.transform.localPosition = UnityEngine.Vector3.zero
    player.pointText.gameObject:SetActive(true)
    local sequence = self:create_sequence()
    sequence:Append(player.pointText.transform:DOLocalMoveY(75, 1));
    sequence:Append(group:DOFade(0, 0.5):SetDelay(2));
    ModuleCache.SoundManager.play_sound("pj/sounds/scores.bytes", "scores")
end

--展示骰子
function PJTableView:ShowDicesStatus(data)
    if self.dicesScripts == nil then
        self.dicesScripts = {}
        for i=1,6 do
            self.dicesScripts[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/module/texture/pj2/dice_" .. i ..".bytes", "dice_" .. i)
        end
    end

    self.objDicesParent:SetActive(true)
    local sequence = self:create_sequence()
    math.randomseed(os.time())
    for i=1,10 do
        sequence:AppendCallback(function()
            local sp1 = math.random(6)
            local sp2 = math.random(6)
            self.imgDices1.sprite = self.dicesScripts[sp1]
            self.imgDices2.sprite = self.dicesScripts[sp2]    
        end)
        
        sequence:AppendInterval(data.sm / 20000)
    end

    sequence:AppendCallback(function()
        self.imgDices1.sprite = self.dicesScripts[data.dicPoint1]
        self.imgDices2.sprite = self.dicesScripts[data.dicPoint2]
    end)
    sequence:AppendInterval(data.sm / 2000)
    sequence:AppendCallback(function()
        self.objDicesParent:SetActive(false)
    end)
end



return  PJTableView