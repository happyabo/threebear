local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local dn_chipAtlas = "douniu/module/table/douniu_tablechip.atlas"
local dn_coinsAtlas = "douniu/module/table/douniu_tablecoins.atlas"
local CardMessageManager = require("manager.cardmessage_manager")
local DOTween = DG.Tweening.DOTween
local ComponentManager = ModuleCache.ComponentManager
local GetComponent = ModuleCache.ComponentManager.GetComponent
local bull_static_data = require('package.bullfight.model.bull_static_data')
local chuocardAtlasPaht = "publictable/module/poker2/publictable_poker2chuocards.atlas"
local json = require("cjson")
local class = require("lib.middleclass")
local bull_menuscript = class("bull_menuscript")
local cuocard = require("package.public.model.poker.cuocard")

function bull_menuscript:initialize( _obj, _IsReviewMode )
     if _IsReviewMode == nil then
          _IsReviewMode = false
     end

	self.gameObject = _obj --这个obj是DN_TABLE的gameobject
	self.IsReviewMode = _IsReviewMode
     self.mRoomInfo = nil
     self.isForbbidenShuffCard = false
     self.mTotalChips = {}
     self.BankerType = 
     {
        NNBanker = 1,
        ConstBanker = 2,
        FreeBanker = 3,
        ShowCardBanker = 4,
        NoBanker = 5
     }
     self.flycoin_randomnum = 30
     self:local_init()
end

function bull_menuscript:local_init()
     self.BgParent = GetComponentWithPath(self.gameObject, "btnbg", ComponentTypeName.Transform).gameObject
     self.RoomInfoPanel = GetComponentWithPath(self.gameObject, "btnbg/RoomInfo", ComponentTypeName.Transform).gameObject
     self.roomInfo = GetComponentWithPath(self.gameObject, "btnbg/RoomInfo/roominfo", ComponentTypeName.Text)
     self.wanfa = GetComponentWithPath(self.gameObject, "btnbg/roomInfoDialog/bg/wanfabg/wanfa", ComponentTypeName.Text)
     self.difen = GetComponentWithPath(self.gameObject, "btnbg/roomInfoDialog/bg/difen/difen", ComponentTypeName.Text)
     self.fpgz = GetComponentWithPath(self.gameObject, "btnbg/roomInfoDialog/bg/fpgz/fpgz", ComponentTypeName.Text)
     self.fjgz = GetComponentWithPath(self.gameObject, "btnbg/roomInfoDialog/bg/fjgz/fjgz", ComponentTypeName.Text)
     self.tswf = GetComponentWithPath(self.gameObject, "btnbg/roomInfoDialog/bg/tswf/tswf", ComponentTypeName.Text)
     self.ToggleNotice = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget/InteractionPanel/BtnChoose/ToggleNoice", ComponentTypeName.Toggle)
     self.ToggleExpression = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget/InteractionPanel/BtnChoose/ToggleExpression", ComponentTypeName.Toggle)
     self.MaleNoiceScroll = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget/InteractionPanel/MaleNoiceScroll", ComponentTypeName.Transform).gameObject
     self.FemaleNoiceScroll = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget/InteractionPanel/FemaleNoiceScroll", ComponentTypeName.Transform).gameObject
     self.ExpressionScroll = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget/InteractionPanel/ExpressionScroll", ComponentTypeName.Transform).gameObject
     self.InteractionPanel = GetComponentWithPath(self.gameObject, "btnbg/btn_msg/InteractionWidget", ComponentTypeName.Transform).gameObject
     self.BtnReady = GetComponentWithPath(self.gameObject, "btnbg/Buttons/btn_ready", ComponentTypeName.Transform).gameObject
     self.BtnStart = GetComponentWithPath(self.gameObject, "btnbg/Buttons/btn_start", ComponentTypeName.Transform).gameObject
     self.HideCardOptParent = GetComponentWithPath(self.gameObject, "btnbg/HideCardParent", ComponentTypeName.Transform).gameObject
     self.ShowCardOptParent = GetComponentWithPath(self.gameObject, "btnbg/ShowCardParent", ComponentTypeName.Transform).gameObject
     self.BeiShuParent = GetComponentWithPath(self.gameObject, "btnbg/MultiParent", ComponentTypeName.Transform).gameObject
     self.Font_Rate = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/rate/rate.fontsettings", "rate")
     self.btn_DifenMultis = {}
     for i=1,6 do
          self.btn_DifenMultis[i] = GetComponentWithPath(self.gameObject, "btnbg/MultiParent/layout/btn_beishu"..tostring(i), ComponentTypeName.Transform).gameObject
          GetComponentWithPath(self.gameObject, "btnbg/MultiParent/layout/btn_beishu"..tostring(i).."/Text", ComponentTypeName.Text).font = bull_menuscript.Font_Rate
     end
     self.go_CD = GetComponentWithPath(self.gameObject, "btnbg/CD", ComponentTypeName.Transform).gameObject
     self.GrabBankerParent = GetComponentWithPath(self.gameObject, "btnbg/bankergrabParent", ComponentTypeName.Transform).gameObject
     self.btn_GrabBankerMultis = {}
     for i=1,4 do
          self.btn_GrabBankerMultis[i] = GetComponentWithPath(self.gameObject, "btnbg/bankergrabParent/layout/btn_xuanxiang"..tostring(i), ComponentTypeName.Transform).gameObject
     end

     self.btn_GrabBanker = GetComponentWithPath(self.gameObject, "btnbg/bankergrabParent/layout/btn_qiangzhuang", ComponentTypeName.Transform).gameObject
     self.btn_DropGrabBanker = GetComponentWithPath(self.gameObject, "btnbg/bankergrabParent/layout/btn_buqiang", ComponentTypeName.Transform).gameObject
     self.btn_ShufflingCard = GetComponentWithPath(self.gameObject, "btnbg/HideCardParent/btn_cuo_card", ComponentTypeName.Transform).gameObject
     self.btn_FanCard = GetComponentWithPath(self.gameObject, "btnbg/HideCardParent/btn_fan_card", ComponentTypeName.Transform).gameObject
     self.btn_TipCard = GetComponentWithPath(self.gameObject, "btnbg/ShowCardParent/btn_tips", ComponentTypeName.Transform).gameObject
     self.btn_showCard = GetComponentWithPath(self.gameObject, "btnbg/ShowCardParent/btn_show", ComponentTypeName.Transform).gameObject
     self.CoinsParent = GetComponentWithPath(self.gameObject, "coinsParent", ComponentTypeName.Transform)
     self.isFlip = true
     self.GoFlipCardMask = GetComponentWithPath(self.gameObject, "btnbg/NewFlipCardMask", ComponentTypeName.Transform).gameObject
     self.coinPrefab = GetComponentWithPath(self.gameObject, "btnbg/CoinsEffect/Coin", ComponentTypeName.Transform).gameObject
     self.coinsEffects = {}
     for i=1,bull_static_data.MAX_PLAYERNUM do
          self.coinsEffects[i] = GetComponentWithPath(self.gameObject, "btnbg/CoinsEffect/"..i, ComponentTypeName.Transform).gameObject
     end
     self.coinSprites = {}
     for i=1,6 do
          self.coinSprites[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(dn_coinsAtlas, "coin_0" .. tostring(i))
     end
     self.infoText = GetComponentWithPath( self.gameObject, "btnbg/roomInfoPannel/bg/info", ComponentTypeName.Text)
     self.roomIDText = GetComponentWithPath( self.gameObject, "btnbg/roomInfoBg/roomID", ComponentTypeName.Text)
     self.roundText = GetComponentWithPath( self.gameObject, "btnbg/roomInfoBg/roundNum", ComponentTypeName.Text)
     self.LookBtnRoot=GetComponentWithPath( self.gameObject, "btnbg/LookBtnRoot", ComponentTypeName.Transform).gameObject
     self.LookBtnRoot=GetComponentWithPath( self.gameObject, "btnbg/LookBtnRoot", ComponentTypeName.Transform).gameObject
     self.startAni = GetComponentWithPath(self.gameObject, "btnbg/DNGameState/startContent/startAni", 'UnityEngine.Animator')
     self.startAniUI = {}
     for i=1,bull_static_data.MAX_PLAYERNUM do
          self.startAniUI[i] = GetComponentWithPath(self.gameObject, "btnbg/DNGameState/startContent/"..i, ComponentTypeName.Transform)
     end
     self.btn_KanCard = GetComponentWithPath(self.gameObject, "btnbg/HideCardParent/btn_kan_card", ComponentTypeName.Transform).gameObject
     
end

function bull_menuscript:init( _douniu_gamecontroller )
     self.mGameController = _douniu_gamecontroller
     local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
     self.module = module
end

function bull_menuscript:ForbiddenShufflingCardBtn( ... )
     self.isForbbidenShuffCard = true
end
function bull_menuscript:GetDouNiuDes(sgi,pld,lext, ruleData)
     local op = {
          subgameid=sgi,
          playingmethod=pld,
          ext=lext
     }
     local str = ""
     --str = str .. "玩法: " .. self.modelData.GetChildGameName(op.subgameid) .. "\n"

     local zhuangType = string.sub(op.playingmethod, 1, 1)
     str = str ..  "无限斗  "

     local opData = json.decode(ruleData)

     local autoStartPlayer = opData.autostartplayer
     if autoStartPlayer == 2 then
          str = str .. "满2人开桌  "
     elseif autoStartPlayer == 3 then
          str = str .. "满3人开桌  "
     end

     
     str = str .. "锅底" .. tostring(opData.potchip) .. "分  "
     str = str .. "最低下注" .. tostring(opData.betchip) .. "分  "
     str = str .. "准入分" .. tostring(opData.inchip) .. "  "
     str = str .. "踢出分" .. tostring(opData.outchip) .. "  "
     str = str .. "射门分数: " .. tostring(opData.shotpoint) .. "%     "
     str = str .. "下庄分" .. tostring(opData.potlowestchip) .. "\n"

     str = str .. "牌副数量: "
     local Paifushuliang = string.sub(op.playingmethod, 3, 3)
     if Paifushuliang == "1" then
          str = str .. "1副牌"
     elseif Paifushuliang == "2" then
          str = str .. "2副牌"
     end

     str = str .. "  续庄翻倍: "
     local xuzhuangfanbei = string.sub(op.playingmethod, 6, 6)
     if xuzhuangfanbei == "1" then
          str = str .. "2倍，3倍\n"
     elseif xuzhuangfanbei == "2" then
          str = str .. "2倍，4倍\n"
     end
     
     str = str .. "翻倍规则: "
     local Fanbeiguize = string.sub(op.playingmethod, 1, 1)
     if Fanbeiguize == "1" then
          str = str .. "牛七牛八x2/牛九x3/牛牛x4"
     elseif Fanbeiguize == "2" then
          str = str .. "牛八,牛九x2/牛牛x3"
     elseif Fanbeiguize == "3" then
          str = str .. "点子牛（是牛几就翻几倍"
     end
     
     str = str .. "  押注选择: "
     local yazhuxuanze = string.sub(op.playingmethod, 5, 5)
     if yazhuxuanze == "1" then
         str = str .. "明牌押注\n"
     elseif yazhuxuanze == "2" then
         str = str .. "暗牌押注\n"
     end


     str = str .. "特殊牌型: "
     local Teshupaixing = string.sub(op.playingmethod, 2, 2)
     Teshupaixing = stringutil.ToString(tonumber(Teshupaixing), 2)
     local len = string.len(Teshupaixing)
     if len <= 3 then
          if len == 2 then
               Teshupaixing = "0" .. Teshupaixing
          elseif len == 1 then
               Teshupaixing = "00" .. Teshupaixing
          end
     end
     local paixing = string.sub(Teshupaixing, 1, 1)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "五花牛(12倍)  "
          else
               str = str .. "五花牛(5倍)  "
          end
     end
     paixing = string.sub(Teshupaixing, 2, 2)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "炸弹牛(14倍)  "
          else
               str = str .. "炸弹牛(6倍)  "
          end
     end
     paixing = string.sub(Teshupaixing, 3, 3)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "五小牛(16倍)  "
          else
               str = str .. "五小牛(8倍)  "
          end
     end
     
     Teshupaixing = op.ext
     Teshupaixing = stringutil.ToString(stringutil.ToInt32(Teshupaixing, 16), 2)
     len = string.len(Teshupaixing)
     if len <= 4 then
          if len == 2 then
               Teshupaixing = "0" .. Teshupaixing
          elseif len == 1 then
               Teshupaixing = "00" .. Teshupaixing
          elseif len == 3 then
               Teshupaixing = "000" .. Teshupaixing
          end
     end
     paixing = string.sub(Teshupaixing, 1, 1)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "顺子牛(12倍)  "
          else
               str = str .. "顺子牛(5倍)  "
          end
     end
     paixing = string.sub(Teshupaixing, 2, 2)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "同花牛(12倍)  "
          else
               str = str .. "同花牛(6倍)  "
          end
     end
     paixing = string.sub(Teshupaixing, 3, 3)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "葫芦牛(12倍)  "
          else
               str = str .. "葫芦牛(6倍)  "
          end
     end
     paixing = string.sub(Teshupaixing, 4, 4)
     if paixing == "1" then
          if Fanbeiguize == "3" then
               str = str .. "同花顺(16倍)  "
          else
               str = str .. "同花顺(10倍)  "
          end
     end
     str = str .. "无限局 自动轮庄 庄家三局可下庄 闲家三局可离房 手动下庄 超时不续庄"
     str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "
     return str
end

function bull_menuscript:setRoomInfo( data )
     ----HelpFun.LogMain('--------------setRoomInfo'..stringutil.table2string (data))
     self.mRoomInfo = data
     if self.mRoomInfo ~= nil then
          self.roomIDText.text = '房号:'..data.roomnum
          self.roundText.text = "无限斗"
          local leaguetableop = json.decode(data.leagueinfo.leaguetableop)
          local playingmethod = leaguetableop.playingmethod
          local ext = leaguetableop.ext
          local sgi=data.leagueinfo.sgi
          self.infoText.text = self:GetDouNiuDes(sgi,playingmethod,ext, data.leagueinfo.leaguetableop)
          if data.canShuff == 0 then
               self:ForbiddenShufflingCardBtn()
          end
          if data.roomtype == 1 then
               --self.RoomInfoPanel:SetActive(false)
          else
               local isempty = (data.roomdesc == nil or data.roomdesc == "")
               --self.RoomInfoPanel:SetActive(not isempty)
          end

          --设置玩家数量
          local maxplayercount = data.maxplayercount
          for i = maxplayercount + 1, bull_static_data.MAX_PLAYERNUM do
               local player = self.mGameController.Players[i]
               if player ~= nil then
                    player:SetNullPlayer()
               end
          end
     end
end

function bull_menuscript:Start()
     self.ToggleNotice.onValueChanged:AddListener(
          function( isOn )
               self:InteractionPanelValueChange(
                    isOn, self.ToggleNotice.gameObject
               )
          end
     )

     self.ToggleExpression.onValueChanged:AddListener(
          function( isOn )
               self:InteractionPanelValueChange(
                    isOn, self.ToggleExpression.gameObject
               )
          end
     )

     self.lastRealTime = Time.realtimeSinceStartup

     self:GetTimeCD("")
end

function bull_menuscript:GetTimeCD(cdString)
     if self.cdtxt==nil then
          self.cdtxt=ModuleCache.ComponentManager.GetComponentInChildren(self.go_CD, ComponentTypeName.Text)
          self.cdtxt2=ModuleCache.ComponentManager.GetComponentWithPath(self.go_CD, "clock/Text", ComponentTypeName.Text)
     end
     local num=tonumber(cdString)
     if num then
          cdString="开始倒计时:"..cdString
     end
     self.cdtxt.text=cdString
     self.cdtxt2.text=cdString
     if string.find( cdString,":",1 )==nil then --时钟显示0
     self.cdtxt2.text="0"
     end
     local isempty = (cdString == nil or cdString == "")
     self.go_CD:SetActive(not isempty)
end

function bull_menuscript:InteractionPanelValueChange( ison, go)
     if go.name == "ToggleNoice" then
          local isman = (self.mGameController.Players[1].mPositionStatus.sex == 2 and false or true)
          self.MaleNoiceScroll:SetActive(
               (isman) and ison
          )
          self.FemaleNoiceScroll:SetActive(
               (not isfeman) and ison
          )               
     elseif go.name == "ToggleExpression" then
          self.ExpressionScroll:SetActive(ison)
     end
end

function bull_menuscript:OpenHelpPanel( ... )
     local data = {
          link = Const.WanfaUrl + "qiangzhuangniuniu.html",
          showType = 1,
          hide = true
     }
     if ModuleCache.GameManager.isEditor then
          data.hide = false
     end
     ModuleCache.ModuleManager.destroy_module("public", "webview")
     ApplicationEvent.subscibe_app_focus_event(PayManager.onAppFocusCallback)
     ModuleCache.ModuleManager.show_module("public", "webview", data)
end

function bull_menuscript:ExitGame( ... )
     if self.IsReviewMode then
          ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(string.format("是否确定退出回放？"), function()
                    ModuleCache.ModuleManager.destroy_package("douniu")
                    -- ModuleCache.ModuleManager.show_module_only("public", "hall")
                    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
               end , nil)
     else
          local BeforeExit = {}
          BeforeExit.exittype = 0
          CardMessageManager.BeforeExit_Request(BeforeExit)
     end
end

function bull_menuscript:RequestDissRoom( )
     ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("是否确定申请解散房间？", function()
          local CardExitApply = {}
          CardExitApply.status = false
          CardMessageManager.CardExitApply_Request(CardExitApply)
          end , nil)
end

function bull_menuscript:OnClickReadyEvent( ... )
     local ready = {}
     ready.status = true
     CardMessageManager.CardReady_Request(ready)

     self.BtnReady:SetActive(false)
end

function bull_menuscript:ClickSitDown( ... )
     local sd = {}
     sd.status = 1
     CardMessageManager.CardSitDown_Request(sd)
end

function bull_menuscript:OnClickStart( ... )
     local ready = {}
     ready.status = true
     ready.start = true
     CardMessageManager.CardReady_Request(ready)
end

function bull_menuscript:OnClickCancelBanker( ... )
     ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(string.format("下庄之后，将以当前战绩进行结算并解散房间，是否确定下庄？"), function()
                    local xz = {}
                    xz.status = 1
                    CardMessageManager.CardXiaZhuang_Request(xz)
               end , nil)
end

function bull_menuscript:PlayerClickCuoCardEvent( ... )
     -- body
end

function bull_menuscript:PlayerClickShowCardEvent( ... )
     self.mGameController:CardShowNiu_Request()
end

function bull_menuscript:PlayerClickTipsEvent( ... )
     self.mGameController:CardValidNiu_Request()
end

function bull_menuscript:HideGrabBtn( ... )
     self.btn_GrabBanker:SetActive(false)
     self.btn_DropGrabBanker:SetActive(false)
     for i=1,#self.btn_GrabBankerMultis do
          self.btn_GrabBankerMultis[i]:SetActive(false)
     end
end

function bull_menuscript:OnClickGrabBtn( _cmd )
     local str = string.gsub(_cmd, "btn_xuanxiang", "")
     local xuanxiang = tonumber(str)
     self.mGameController:CardQiangZhuang_Request(xuanxiang)
     self:HideGrabBtn()
end

function bull_menuscript:MiltiBtns( _cmd )
     -- --HelpFun.LogMain("bull_menuscript MiltiBtns SetActive false _cmd=".._cmd)
     local beishustr = string.gsub(_cmd, "btn_beishu", "")
     local beishu = tonumber(beishustr)
     if beishu > 4 then
          --beishu = 4
     end

     self.mGameController:CardMilti_Request(beishu)
     self.BeiShuParent:SetActive(false)
     local len = #self.btn_DifenMultis
     for i=1,len do
          self.btn_DifenMultis[i]:SetActive(false)
     end

     -- --HelpFun.LogMain("bull_menuscript:MiltiBtn OnOptParent=".._cmd)
     -- self:OnOptParent(false)
end

function bull_menuscript:ShowInteraction( show )
     if self.mGameController.Players[1].PositionCode == nil then
          return
     end

     if show then
          self.MaleNoiceScroll.SetActive(
               self.mGameController.Players[1].mPositionStatus.sex == 2 and false or true
          )
          self.FemaleNoiceScroll.SetActive(
               self.mGameController.Players[1].mPositionStatus.sex == 2 and true or false
          )
          self.ExpressionScroll.SetActive(false)

          self.ToggleNotice.isOn = true
          self.ToggleExpression.isOn = false
     end

     self.InteractionPanel:SetActive(show)
end

function bull_menuscript:NoiceButtonClickEvent( _cmd )
     local index = string.gsub(_cmd, "NoiceScroll", "")
     self.InteractionPanel:SetActive(false)

     local noice = {}
     noice.noiceid = index
     -- noice.pcode = self.mGameController.Players[1].PositionCode
     noice.pcode = self.mGameController:getMyPosition( )
     CardMessageManager.CardNoice_Request(noice)
end

function bull_menuscript:ExpressionButtonClickEvent( _cmd )
     local index = string.gsub(_cmd, "expression_", "")
     self.InteractionPanel:SetActive(false)
     local expression = {}
     expression.expressionID = index
     -- expression.pcode = self.mGameController.Players[1].PositionCode
     expression.pcode = self.mGameController:getMyPosition( )
     CardMessageManager.CardExpressNoice_Request(expression)
end

function bull_menuscript:ShowMultiBtns(isShow)
     --HelpFun.LogMain("bull_menuscript MiltiBtns SetActive "..tostring(isShow))
     self.BeiShuParent:SetActive(isShow)
     local len = #self.btn_DifenMultis
     for i=1,len do
          self.btn_DifenMultis[i]:SetActive(false)
     end
end

function bull_menuscript:Countdown_Cast( data )
     if stringutil.IsNullOrEmpty(data.CdDesc) and data.cdtype==4 then
          self:ShowMultiBtns(false)
     end
     self:GetTimeCD(data.CdDesc)
end

function bull_menuscript:ShowMultiBtns(isShow)
     --HelpFun.LogMain("bull_menuscript MiltiBtns SetActive "..tostring(isShow))
     self.BeiShuParent:SetActive(isShow)
     local len = #self.btn_DifenMultis
     for i=1,len do
          self.btn_DifenMultis[i]:SetActive(false)
     end
end

function bull_menuscript:ShowButtons_Cast( data )
          self.BtnStart:SetActive(data.showStart)
end

function bull_menuscript:Clear( ... )
     self.mTotalChips = {}
     self:ShowMultiBtns(false)
     self:HideGrabBtn()
end



--抢庄
function bull_menuscript:SetGrabBankerBtns( multiCountList, canQiang)
     self.btn_DropGrabBanker:SetActive(true)
     local len = #multiCountList
     if multiCountList ~= nil and len > 0 then
          for i=1,len do
               self.btn_GrabBankerMultis[i]:SetActive(true)
               local text = ComponentManager.GetComponentInChildren(self.btn_GrabBankerMultis[i], ComponentTypeName.Text)
               text.text = tostring(multiCountList[i])
               local btn = GetComponentWithPath(self.btn_GrabBankerMultis[i], "", ComponentTypeName.Button)
               if canQiang[i] == 0 then --变灰
                    btn.interactable = false
                    text.color = UnityEngine.Color(156/255, 150/255, 145/255, 1)
               else --能抢 变亮
                    text.color = UnityEngine.Color(1,1,1,1)
                    btn.interactable = true
               end
          end
     else
          self.btn_GrabBanker:SetActive(true)
     end
end

function bull_menuscript:OpenTotalSummaryPanel( data )
     
end

function bull_menuscript:OpenExitConfigPanel( msg )
     
end

function bull_menuscript:SetAllBtnOff( ... )
     self.btn_TipCard:SetActive(false)
     self.btn_showCard:SetActive(false)
     self.btn_FanCard:SetActive(false)
     self.btn_KanCard:SetActive(false)
     self:ShowCuopai( false )
end

function bull_menuscript:DoExitGame( ... )
     if self.mRoomInfo ~= nil and self.mRoomInfo.roundnum > 0 and self.mRoomInfo.roomtype == 1 then 
          ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(string.format("是否确定申请解散房间？"), function()
               local CardExitApply = {}
               CardExitApply.status = false
               CardMessageManager.CardExitApply_Request(CardExitApply)
               end , nil)
     else
          
     end
end

function bull_menuscript:ChipsToBanker( data )
     --一个庄家
     if #data.pcodelist <= 1 then
          local banker = self.mGameController:FindPlayerByPCode(data.pcodelist[1])
          local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
          local pot = module.view.objPotCoins
          local seq = DOTween.Sequence()
          local totalchiplen = #self.mTotalChips
          for i=1,totalchiplen do
               local a = i
               local go = self.mTotalChips[a]
               seq:Insert(
                    0.002 * (i - 1), 
                    go.transform:DOMove(
                         pot.transform.position, 
                         0.25
                    ):SetEase(DG.Tweening.Ease.Linear)
               )
               
          end

          seq:AppendCallback(
               function( ... )
                    self:Clear()
               end
          )
     else
          self:Clear()
     end
end

function bull_menuscript:FlyChips( data )
     if data.points==0 then
          return
     end
     local banker = self.mGameController:FindPlayerByPCode(data.pcodelist[1])
     local player = self.mGameController:FindPlayerByPCode(data.pcode)
     --如果是输了钱,移动方向反一下
     if data.points < 0 then
          local temp = nil
          temp = banker
          banker = player
          player = temp
     end

     local bankerIndex = self.mGameController:FindPlayerIndex(banker)
     local playerIndex = self.mGameController:FindPlayerIndex(player) 

     local chips = {}
     local seq = DOTween.Sequence()
     for i=1,30 do
          local go = ModuleCache.ComponentUtil
               .InstantiateLocal(self.coinPrefab, bull_menuscript.coinsEffects[bankerIndex])--banker.gameObject
          local rand = math.random(0, 6) + 1
          if rand > 7 then --不确定random的范围
               rand = 7
          end
          go.transform:SetAsLastSibling()
          local go_image = GetComponent(go, ComponentTypeName.Image)
          local offsetX = math.random(0, 100) - 50
          local offsetY = math.random(0, 100) - 50
          go.transform.localPosition = Vector3.New(offsetX, offsetY)
          
               local fly_target_obj =  GetComponentWithPath(
                                        player.gameObject, 
                                        "content/avatar", 
                                        ComponentTypeName.Transform
                                   ).gameObject
               local v2 = Vector2.New(
               fly_target_obj.transform.position.x ,
               fly_target_obj.transform.position.y 
               )

          seq:Insert(
               0.3 + 0.005 * (i - 1), 
               go.transform:DOMove(v2, 1.1)
                    :SetEase(DG.Tweening.Ease.InOutSine)
                    :OnComplete(
                         function( ... )
                         end
                    )
                    :OnStart(
                         function( ... )
                              go:SetActive(true)
                         end
                    )
          )
          chips[i] = go
     end

     self.module:start_lua_coroutine(
               function()
                    coroutine.wait(2)
                    for i = 1, #chips do
                         ModuleCache.ComponentUtil.SafeSetActive(chips[i], false)
                         UnityEngine.Object.Destroy(chips[i])
                    end
               end
          )
end

--单个玩家飞金币
function bull_menuscript:FlyChipsOnePlayer(bankerPcode, playerPcode, points)
     if points==0 then
          return
     end
     local banker = self.mGameController:FindPlayerByPCode(bankerPcode)
     local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
     local bankerPos = module.view.objPotCoins
     local player = self.mGameController:FindPlayerByPCode(playerPcode)

     --如果是输了钱,移动方向反一下
     local from_obj = nil
     if points >= 0 then
          from_obj =  GetComponentWithPath(bankerPos.gameObject, "", ComponentTypeName.Transform).gameObject  
     else
          local temp = nil
          from_obj =  GetComponentWithPath(player.gameObject, "content/avatar",  ComponentTypeName.Transform).gameObject  
          temp = banker
          banker = player
          player = temp
     end

     

     local bankerIndex = self.mGameController:FindPlayerIndex(banker)
     local playerIndex = self.mGameController:FindPlayerIndex(player) 

     local chips = {}
     local seq = DOTween.Sequence()
     for i=1,30 do
          local go = ModuleCache.ComponentUtil
               .InstantiateLocal(self.coinPrefab, self.coinsEffects[bankerIndex])--banker.gameObject
          local rand = math.random(0, 6) + 1
          if rand > 7 then --不确定random的范围
               rand = 7
          end
          go.transform:SetAsLastSibling()
          local go_image = GetComponent(go, ComponentTypeName.Image)
          
          -- go_image.sprite 
          --      = self.coinSprites[rand]
          local offsetX = math.random(0, 100) - 50
          local offsetY = math.random(0, 100) - 50
          go.transform.position = from_obj.transform.position
          go.transform.localPosition = Vector3.New(go.transform.localPosition.x+offsetX,go.transform.localPosition.y+offsetY)
          
          local fly_target_obj =  GetComponentWithPath(player.gameObject, "content/avatar", ComponentTypeName.Transform).gameObject
          if points < 0 then
               fly_target_obj = bankerPos.gameObject
          end
          local v2 = Vector2.New(fly_target_obj.transform.position.x, fly_target_obj.transform.position.y )

          seq:Insert(
               0.3 + 0.005 * (i - 1), 
               go.transform:DOMove(v2, math.random(5, 15) / 10.0)
                    :SetEase(DG.Tweening.Ease.InOutSine)
                    :OnComplete(
                         function( ... )
                              
                         end
                    )
                    :OnStart(
                         function( ... )
                              go:SetActive(true)
                         end
                    )
          )
          chips[i] = go
     end

     module:start_lua_coroutine(
               function()
                    coroutine.wait(2)
                    for i = 1, #chips do
                         ModuleCache.ComponentUtil.SafeSetActive(chips[i], false)
                         UnityEngine.Object.Destroy(chips[i])
                    end
               end
          )
end

function bull_menuscript:Finish_Cast( data )

end

function bull_menuscript:StartMoveZhuang(index)
     ----HelpFun.LogMain('----------indexindexindexindex:----'..index)
     local pos = self.startAniUI[index].localPosition 
     local seq = DOTween.Sequence()
     seq:Append(self.startAni.transform:DOScale(0, 0.5))
     seq:Join(self.startAni.transform:DOLocalMove(pos, 0.5, false))
     seq:OnComplete(function ()
          ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuangchenggong.bytes', 'qiangzhuangchenggong')
          self.startAni.transform.localScale= Vector3.New(1, 1, 1)
          self.startAni.gameObject:SetActive(false)
          
          self:CheckShowTangPai()
     end)
end


     --[[
     检查是否需要显示摊牌/看牌按钮 通比
     ]]
function bull_menuscript:CheckShowTangPai_NoBanker( player, isshowfanpai )
     local showcuopai = true
     --显示按钮时牌桌人数要2人或以上
     self.btn_KanCard:SetActive(false)
     self.btn_FanCard:SetActive(true)

     if self.BtnReady.activeSelf then
          self.btn_FanCard:SetActive(false)
          showcuopai = false
     end

     local userInfo = self.mGameController.userInfo
     local nCount = 0
     if userInfo then
          for i=1, #userInfo.items do
               if userInfo.items[i].uid ~= nil and userInfo.items[i].uid ~= "" then
                    nCount = nCount + 1
               end
          end
     end
     if nCount < 2 then
          self.btn_FanCard:SetActive(false)
          showcuopai = false
     end
     self:ShowCuopai( showcuopai )
end

--[[
     检查是否需要显示摊牌/看牌按钮
]]
function bull_menuscript:CheckShowTangPai( player, isshowfanpai )
     local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
     -- --HelpFun.LogMain("dnmodule.watchstatus="..tostring(dnmodule.watchstatus))
     if dnmodule.watchstatus then
          --是观战的人
          self.btn_FanCard:SetActive(false)
          self.btn_KanCard:SetActive(false)
          self:ShowCuopai( false )
          return
     end

     -- --HelpFun.LogMain("self.mRoomInfo.bankertype="..self.mRoomInfo.bankertype)
     if player == nil then
          player = self.mGameController.Players[1]
     end
     if player.IsCardPrepare then
          --已经点过摊牌了
          self.btn_FanCard:SetActive(false)
          self.btn_KanCard:SetActive(false)
          self:ShowCuopai( false )
          return
     end
     if #player.HandCards <= 4 then
          --有5张牌才显示
          self.btn_FanCard:SetActive(false)
          self.btn_KanCard:SetActive(false)
          self:ShowCuopai( false )
          return
     end

     self:CheckShowTangPai_NoBanker( player, isshowfanpai )
end

--[[
返回现在的玩法中的押注选择  字符串 1 表示明牌  2表示暗牌

]]
function bull_menuscript:GetYazhuXuanze( ... )
     if self.mRoomInfo ~= nil then
          local leaguetableop = json.decode(self.mRoomInfo.leagueinfo.leaguetableop)
          local playingmethod = leaguetableop.playingmethod
          local yazhuxuanze = string.sub(playingmethod, 5, 5)
          return yazhuxuanze
     end
     return "2"
end

function bull_menuscript:ShowCuopai( isshow )
     local player = self.mGameController.Players[1]
     local showcuopai = isshow
     local lastcards = ''
     if showcuopai then
          --如果要显示 先检查是不是牌都到手了
          local hasallcard = player:CheckHasAllCard()
          if not hasallcard  then
               showcuopai = false
          else
               lastcards = player:GetLastCard()
          end
     end

     local showcuopaicard = showcuopai
     local yazhuxuanze = self:GetYazhuXuanze()
     if yazhuxuanze ~= "1" then
          --只有明牌下注才显示
          showcuopaicard = false
     end

     if showcuopaicard then
          local card_sp = ViewUtil.GetTexture2DFromeAssetBundle(chuocardAtlasPaht, lastcards)
          local card_back = ViewUtil.GetTexture2DFromeAssetBundle(chuocardAtlasPaht, "back")
          cuocard:show( card_back, card_sp, function( ... )
               player:ShowLastCard(
                    function( ... )
                         coroutine.start(
                              function()
                                   coroutine.wait(0.1)
                                   if self.btn_FanCard.activeSelf then
                                        --亮牌
                                        self:PlayerClickShowCardEvent()
                                   end
                              end
                         )
                    end
                    )
               
          end, false)
     else
          cuocard:hide() 
     end
end

return bull_menuscript