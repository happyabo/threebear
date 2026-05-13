local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local json = require("cjson")
local stringutil = require('util.string_util')
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local PDKTotalSummaryView = class('PDKTotalSummaryView', View)
local Manager = require("manager.function_manager")
local IconAtlasPath = "pdk/module/totalsummary/pdk_totalsummary.atlas"
local string = string
local HelpFun = HelpFun
local effectPath='pdk/sound/'

function PDKTotalSummaryView:initialize(...)
    View.initialize(self, "pdk/module/totalsummary/pdk_totalsummary.prefab", "PDK_Totalsummary", 2)
    self.bgMask = GetComponentWithPath(self.root, "mask", ComponentTypeName.Transform).gameObject
    self.addFont =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.delFont =  ModuleCache.ViewUtil.GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")
    self.selfAvatar=GetComponentWithPath(self.root, "bg/avatarBg/avatar", ComponentTypeName.Image)
    self.bgTrans = GetComponentWithPath(self.root, "bg", ComponentTypeName.Transform)
    self.winBg = GetComponentWithPath(self.root, "bg/winBg", ComponentTypeName.Transform).gameObject
    self.losBg = GetComponentWithPath(self.root, "bg/loseBg", ComponentTypeName.Transform).gameObject
    self.againButton = GetComponentWithPath(self.root, "conBtn", ComponentTypeName.Transform).gameObject
    self.timeText=GetComponentWithPath(self.root, "conBtn/text", ComponentTypeName.Text)
    self.btnSp=GetComponentWithPath(self.root, "conBtn/Button", ComponentTypeName.Image)
    self.difenText=GetComponentWithPath(self.root, "bg/difenSp/diFen", ComponentTypeName.Text)
    self.tSp={}
    for i = 1, 4 do -- 1:被全关  2：全光  3：失败  4：胜利
        self.tSp[i] = GetComponentWithPath(self.root, "bg/tSp" .. i, ComponentTypeName.Transform).gameObject
    end
    self.playerList = {} 
    for i = 1, 3 do
        local obj = GetComponentWithPath(self.root, "bg/items/" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPlayer(player,obj);
        self.playerList[i] = player
    end
    self.cg = GetComponentWithPath(self.root, "", ComponentTypeName.CanvasGroup)
    self.backbtn = GetComponentWithPath(self.root, "mask", ComponentTypeName.Button).gameObject

end

function PDKTotalSummaryView:InitPlayer(player,obj)
    player.root = obj
    player.headImage = GetComponentWithPath(obj, "avatarbg/avatar", ComponentTypeName.Image)
    player.nameText = GetComponentWithPath(obj, "nickname", ComponentTypeName.Text)
    player.paiSp=GetComponentWithPath(obj, "paiSp/sp", ComponentTypeName.Image)
    player.paiFen = GetComponentWithPath(obj, "paiFen", ComponentTypeName.Text)
    player.boomFen = GetComponentWithPath(obj, "boomFen", ComponentTypeName.Text)
    player.boomNumText = GetComponentWithPath(obj, "boomSp/boomNum", ComponentTypeName.Text)
    player.pointsChangeText = GetComponentWithPath(obj, "pointsChange", ComponentTypeName.Text)
    player.fbei = GetComponentWithPath(obj, "fbei", ComponentTypeName.Transform).gameObject
    player.pocan = GetComponentWithPath(obj, "pocan", ComponentTypeName.Transform).gameObject
    player.pointsChangeText = GetComponentWithPath(obj, "pointsChange", ComponentTypeName.Text)
    player.tSp={}
    for i = 1, 4 do -- 1:被全关  2：全光  3：失败  4：胜利
        player.tSp[i] = GetComponentWithPath(obj, "tSp" .. i, ComponentTypeName.Transform).gameObject
    end
    
end

function PDKTotalSummaryView:refresh_view(info,roomInfo,totalSummary)
    self.myInfo=info
    self.myIndex=info.pcode
    self.winnersIndexs=totalSummary.wpcs
    self.playersInfo=totalSummary.items
    self:SoundPlay()
    local str = roomInfo.rdn==roomInfo.rdl and 'jiesuan_btn_chakandajies' or 'jiesuan_btn_xiayiju'
    self.btnSp.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(IconAtlasPath,str)
    self.timeText.text=''
    if roomInfo.rdn==roomInfo.rdl then
        self:subscibe_time_event(10, false, 1):OnUpdate(function(t)
            t = t.surplusTimeRound
            self.timeText.text =t
            -- self:SoundCountdownF()
        end):OnComplete(function()
            ModuleCache.ModuleManager.hide_module("pdk", "pdk_totalsummary")
        end)
    end
    HelpFun.DownLoadAndSetImage(self:GetMyAvatarAdd(),self.selfAvatar)
    ModuleCache.ComponentUtil.SafeSetActive(self.winBg,self:IsWin(self.myIndex))
    ModuleCache.ComponentUtil.SafeSetActive(self.losBg,not self:IsWin(self.myIndex))
    local bg =self:IsWin(self.myIndex) and self.winBg or self.losBg
    local bg3= GetComponentWithPath(bg, "Image3", ComponentTypeName.Transform).gameObject
    local bg2= GetComponentWithPath(bg, "Image2", ComponentTypeName.Transform).gameObject
    if #self.playersInfo==3 then
        ModuleCache.ComponentUtil.SafeSetActive(bg3,true)
        ModuleCache.ComponentUtil.SafeSetActive(bg2,false)
    else
        ModuleCache.ComponentUtil.SafeSetActive(bg3,false)
        ModuleCache.ComponentUtil.SafeSetActive(bg2,true)
    end
    self.bgTrans.localPosition = #self.playersInfo==3 and Vector3.New(0,0,0) or Vector3.New(0,-51, 0)
    if not stringutil.IsNullOrEmpty(roomInfo.leagueinfo.leaguetableop) then
        local leaguetableop= json.decode(roomInfo.leagueinfo.leaguetableop)
        self.difenText.text ='底分:'..leaguetableop.basechip
    end
    for i = 1, 4 do 
        ModuleCache.ComponentUtil.SafeSetActive(self.tSp[i],false)
    end
    if  self:IsWin(self.myIndex) then
        if self:IsChunTian(self.myIndex) then
            ModuleCache.ComponentUtil.SafeSetActive(self.tSp[2],true)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.tSp[4],true)
        end
    else
        if self:IsChunTian(self.myIndex) then
            ModuleCache.ComponentUtil.SafeSetActive(self.tSp[1],true)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.tSp[3],true)
        end
    end
    for i=1,#self.playerList do
        ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].root, false)
    end
    local playerInfos=self.playersInfo
    for i=1,#playerInfos do
        if not stringutil.IsNullOrEmpty(playerInfos[i].uid) then
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].root, true)
            for j = 1, 4 do -- 1:被全关  2：全光  3：失败  4：胜利
                ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].tSp[j],false)
            end
            self.playerList[i].nameText.text = playerInfos[i].nickname
            self.playerList[i].boomNumText.transform.parent.gameObject:SetActive(playerInfos[i].PDKZhaDanCount>0)
            self.playerList[i].boomNumText.text = playerInfos[i].PDKZhaDanCount
            local fen= self:GetBombFen(playerInfos[i].pcode)
            self.playerList[i].boomFen.text= fen>=0 and '+'..fen or fen
            HelpFun.DownLoadAndSetImage(playerInfos[i].avatar, self.playerList[i].headImage)
            --self.playerList[i].paiFen.text = playerInfos[i].PDKCardCount
            self.playerList[i].pointsChangeText.font = playerInfos[i].pointsChange >= 0 and self.addFont or self.delFont
            self.playerList[i].pointsChangeText.text = playerInfos[i].pointsChange >= 0 and  '+'..playerInfos[i].pointsChange or playerInfos[i].pointsChange
            local str = self:IsWin(playerInfos[i].pcode) and 'jiesuan_zi_ying' or 'jiesuan_zi_yu'
            self.playerList[i].paiSp.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(IconAtlasPath,str)
            local count = 0
            if  self:IsWin(playerInfos[i].pcode) then
                if playerInfos[i].PDKisChunTian==1 then
                    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].tSp[2],true)
                else
                    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].tSp[4],true)
                end
                local fen=self:GetWinnerPaiFen()
                self.playerList[i].paiFen.text=fen>=0 and '+'..fen or fen
            else
                local fen=self:GetLoserPaiFen(playerInfos[i].pcode)
                self.playerList[i].paiFen.text =fen>=0 and '+'..fen or fen
                if playerInfos[i].PDKisChunTian==1 then
                    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].tSp[1],true)
                else
                    ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].tSp[3],true)
                end
            end
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].fbei,playerInfos[i].PDKisHaveHongTaoTen==1)
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].pocan,playerInfos[i].pointsRemain<=0)
        end  
    end
end

function PDKTotalSummaryView:IsWin(index)
    local isWin = false
    for k,v in pairs(self.winnersIndexs) do
		if v ~= nil then
            if v==index then
                isWin=true
                break
            end
		end
    end
    return isWin
end

function PDKTotalSummaryView:GetWinnerPaiFen()
    local playerInfos=self.playersInfo
    local fen =0 
    local isFb=false
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            if not self:IsWin(playerInfos[i].pcode) then
                local count=0
                count=playerInfos[i].PDKCardCount
                if playerInfos[i].PDKCardCount==1 then
                    count=0
                end
                if  playerInfos[i].PDKisChunTian==1 then
                    count=count*2
                end
                -- if  playerInfos[i].PDKisHaveHongTaoTen==1 then
                --     count=count*2
                -- end
                fen=fen+count
            else 
                if playerInfos[i].PDKisHaveHongTaoTen==1 then
                    --isFb=true
                end
            end
        end  
    end
    if isFb then
        fen=fen*2
    end
    return fen
end

function PDKTotalSummaryView:GetLoserPaiFen(index)
    local playerInfos=self.playersInfo
    local count =0 
    local isFb=false
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            if playerInfos[i].pcode == index  then
                count=playerInfos[i].PDKCardCount
                if count==1 then
                    count=0
                end
                if playerInfos[i].PDKisChunTian==1 then
                    count=count*2
                end
                -- if playerInfos[i].PDKisHaveHongTaoTen==1 then
                --     count=count*2
                -- end
            end
            if self:IsWin(playerInfos[i].pcode) then
                if playerInfos[i].PDKisHaveHongTaoTen==1 then
                    --isFb=true
                end
            end
        end 
    end
    if isFb then
        count=count*2
    end
    count=0-count
    return count
end

function PDKTotalSummaryView:GetBombFen(index)
    local playerInfos=self.playersInfo
    local fen =0
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            if playerInfos[i].pcode ~= index  then
                local count =0
                count=playerInfos[i].PDKZhaDanCount*10*(#playerInfos-1)
                -- if playerInfos[i].PDKisHaveHongTaoTen==1 then
                --     count=count*2 
                -- end
                fen=fen-count
            else
                local count =0
                count=playerInfos[i].PDKZhaDanCount*10
                -- if playerInfos[i].PDKisHaveHongTaoTen==1 then
                --     count=count*2 
                -- end
                fen=fen+count
            end
        end  
    end
    return fen
end

function PDKTotalSummaryView:IsChunTian(index)
    local playerInfos=self.playersInfo
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            if index==playerInfos[i].pcode and  playerInfos[i].PDKisChunTian==1 then
                return true
            end
        end  
    end
    return false
end

function PDKTotalSummaryView:GetMyAvatarAdd()
    local playerInfos=self.playersInfo
    for i=1,#playerInfos do
        if  not stringutil.IsNullOrEmpty(playerInfos[i].uid)  then
            if self.myIndex==playerInfos[i].pcode  then
                return  playerInfos[i].avatar
            end
        end  
    end
    return ''
end

function PDKTotalSummaryView:ShowCountDownTime(cd)
    self.timeText.text=cd
    if  not stringutil.IsNullOrEmpty(cd) and tonumber(cd)<=0 then
        ModuleCache.ModuleManager.hide_module("pdk", "pdk_totalsummary")
    else
        -- self:SoundCountdownF()
    end
end

function PDKTotalSummaryView:SoundPlay()
    if self:IsWin(self.myIndex) then
        self:SoundWin()
        local soundName=self.myInfo.sex==2 and 'winforwoman' or 'winforman' 
        self:PlaySound(effectPath .. soundName, soundName)
    else
        self:SoundFail()
    end
end

function PDKTotalSummaryView:PlaySound(fullpath, soundName)
	ModuleCache.SoundManager.play_sound('pdk', fullpath .. ".bytes", soundName)
end

function PDKTotalSummaryView:SoundFail()
	local soundName = 'fail'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTotalSummaryView:SoundWin()
	local soundName = 'win'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTotalSummaryView:SoundwinForMan()
	local soundName = 'winforman'
	self:PlaySound(effectPath .. soundName, soundName)
end

function PDKTotalSummaryView:SoundwinForWoman()
	local soundName = 'winforwoman'
	self:PlaySound(effectPath .. soundName, soundName)
end

-- function PDKTotalSummaryView:SoundCountdownF()--倒计时
-- 	local soundName = 'countdownf'
-- 	self:PlaySound(effectPath .. soundName, soundName)
-- end



function PDKTotalSummaryView:HideWnd()
    self.cg.alpha = 0
end

function PDKTotalSummaryView:ShowWnd()
    self.cg.alpha = 1
end



return  PDKTotalSummaryView