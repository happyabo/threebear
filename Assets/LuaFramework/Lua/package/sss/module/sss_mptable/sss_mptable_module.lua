local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local DOTween = DG.Tweening.DOTween
local Vector3=UnityEngine.Vector3


local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local sss_mp_table_module = class('sss_mp_table_module', ModuleBase)

local json = require("cjson")
local SSS_MP_Static_Data = require('package.sss.module.sss_mp_static_data')
local SSS_Static_Data = require('package.sssbase.model.sss_static_data')

local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"



local sssTableAtlasPath = "sssbase/module/table/sssbase_table.atlas"
local SSSBaseModule=require("package.sssbase.module.base.sssbase_module")()
local SSSBaseView=require("package.sssbase.module.base.sssbase_view")()




function sss_mp_table_module:initialize(...)
	ModuleBase.initialize(self, "sss_mptable_view", "sss_mptable_model", ...)

	SSSBaseView.InitPlayers=function(self)
		self.playerList = {}
		for i = 1, SSS_MP_Static_Data.MaxPlayerCount do
			local obj = GetComponentWithPath(self.root, "Players/" .. i, ComponentTypeName.Transform).gameObject
			local player = {}
			self:InitPlayer(player, obj, i)
			self.playerList[i] = player
		end
	end


	SSSBaseModule:Init(self,SSSBaseView,self.view)
	self:OverRideSSSBase()

	self.mapaicolor=SSS_MP_Static_Data.mapaicolor
	self.baibiancolor=SSS_MP_Static_Data.baibiancolor

end

function sss_mp_table_module:on_show()
	SSSBaseModule:on_show()
end




function sss_mp_table_module:on_model_event_bind()

    EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_RECEIVE_CardsStatusList,
		function(data)
			local CardsStatusList = json.decode(data)
			if CardsStatusList.baibianCard~=json.null then
				self.baibian=CardsStatusList.baibianCard
			else
				self.baibian=nil	
			end
			if CardsStatusList.baibianCard~=nil and CardsStatusList.baibianCard~="" and CardsStatusList.baibianCard ~=json.null then
				self.view.baibianimg.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, CardsStatusList.baibianCard)
				ModuleCache.ComponentUtil.SafeSetActive(self.view.baibianobj, true)
			end
			SSSBaseModule:CardsStatusList_Cast(CardsStatusList)
		end
	)

	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_ThirteenSingleRoadChoices,
		function(data)
			--HelpFun.LogMain('发牌')
			local ThirteenSingleRoadChoices = json.decode(data)
			SSSBaseModule:ThirteenSingleRoadChoices_Cast(ThirteenSingleRoadChoices)
		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_RoadsPrepare,
		function(data)
			--HelpFun.LogMain('选牌完成')
			local RoadsPrepare = json.decode(data)
			SSSBaseModule:RoadsPrepare_Cast(RoadsPrepare)
		end
	)

	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_RoadPoints,
		function(data)
			local RoadPoints = json.decode(data)
            SSSBaseModule:RoadPoints_Cast(RoadPoints)
		end
	)

	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_BigAnimation,
		function(data)
			--HelpFun.LogMain('特殊牌型动画')
			local BigAnimation = json.decode(data)
			SSSBaseModule:BigAnimation_Cast(BigAnimation)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_ThirteenSpecialChoice,
		function(data)
			--HelpFun.LogMain('特殊牌型')
			local ThirteenSpecialChoice = json.decode(data)
			SSSBaseModule:ThirteenSpecialChoice_Cast(ThirteenSpecialChoice)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_Static_Data.Message_ID.CMS_CAST_BankerPlayer,
		function(data)
			--HelpFun.LogMain('庄家位置')
			local BankerPlayer = json.decode(data)
			SSSBaseModule:BankerPlayer_Cast(BankerPlayer)

		end
	)

	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_Shot,
		function(data)
			--HelpFun.LogMain('打枪')
			local Shot = json.decode(data)
			SSSBaseModule:Shot_Cast(Shot)

		end
	)
	
	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_ShowRoad,
		function(data)
			--HelpFun.LogMain('显示牌')
			local ShowRoad = json.decode(data)
            SSSBaseModule:ShowRoad_Cast(ShowRoad)
		end
	)


	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_CAST_PointResult,
		function(data)
			--HelpFun.LogMain('牌局分数结果')
			local ShowRoad = json.decode(data)
            SSSBaseModule:PointResult_Cast(ShowRoad)
		end
	)


	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_MapaiStartround,
		function(data)
			local ShowRoad = json.decode(data)

			if ShowRoad.isHavebaibian  then
				self.view.wp.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, ShowRoad.baibianCard)
				self.view.wp_0.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, ShowRoad.baibianCard)
				self.view.wp_1.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, ShowRoad.baibianCard)
				self.view.baibianimg.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, ShowRoad.baibianCard)
				ModuleCache.ComponentUtil.SafeSetActive(self.view.wp.gameObject, false)
				ModuleCache.ComponentUtil.SafeSetActive(self.view.wp_0.gameObject, false)
				ModuleCache.ComponentUtil.SafeSetActive(self.view.wp_1.gameObject, false)
				ModuleCache.ComponentUtil.SafeSetActive(self.view.baibianimg.gameObject, false)
				self.view.baibianimg.transform.localScale=Vector3.one
				self.view.baibianimg.transform.localPosition=Vector3.zero
				local oldp=self.view.baibianimg.transform.position
				
				ModuleCache.ComponentUtil.SafeSetActive(self.view.baibianobj, true)
				coroutine.start(function()
					SSSBaseView:ShowStartGame()
					coroutine.wait(1.5)
					ModuleCache.ComponentUtil.SafeSetActive(self.view.wangpaiani, true)
					self.view.baibianimg.transform.position=self.view.wp_1.transform.position
					self.view.baibianimg.transform.localScale=Vector3.New(2.45,2.45,1)
					ModuleCache.SoundManager.play_sound("sss", 'sss/sound/baibianmusic.bytes', 'baibianmusic')
					coroutine.wait(1.5)
					ModuleCache.ComponentUtil.SafeSetActive(self.view.wangpaiani, false)
					ModuleCache.ComponentUtil.SafeSetActive(self.view.baibianimg.gameObject, true)
					self.view.baibianimg.transform:DOMove(oldp, 0.5)
					self.view.baibianimg.transform:DOScale(Vector3.one, 0.5)
				end)
			else
				ModuleCache.ComponentUtil.SafeSetActive(self.view.baibianobj, false)
				SSSBaseView:ShowStartGame()
			end
			if ShowRoad.baibianCard~=json.null then
				self.baibian=ShowRoad.baibianCard
			else
				self.baibian=nil	
			end
		end
	)


end



function sss_mp_table_module:on_module_event_bind()
	SSSBaseModule:on_module_event_bind()

end

--重写SSSBase的方法
function sss_mp_table_module:OverRideSSSBase()
	
	SSSBaseModule.CardSucExit_Cast=function ()
	ModuleCache.ModuleManager.destroy_package("sss")
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
	end

	SSSBaseModule.ThirteenSingleRoadChoices_Cast=function(self,data)

		local wnddata={}
		wnddata.singleChoices=data
		wnddata.haveSpecial=self.haveSpecial
		wnddata.mapai=self.moduleroot.mapai
		wnddata.baibian=self.moduleroot.baibian

		ModuleCache.ModuleManager.show_module("sss", "sss_mpcardtypechoose", wnddata)
	end

	SSSBaseModule.Countdown_Cast=function (self,data)
		if data.cp == 2 then
			self.view:ShowCountDOwnTime(data.cd)
		else
			self.view:ShowCountDOwnTime(data.cd)
		end
		self:dispatch_package_event("Event_CardTypeChosse_UpdateCountDownTime", data)
	end


	SSSBaseModule.view.ShowRoomInfo=function(self,roomInfo)

		self.roomIDText.text = roomInfo.rn
		self.roundText.text = roomInfo.rdn .. "-" .. roomInfo.rdl
		ModuleCache.ComponentUtil.SafeSetActive(self.lockobj, roomInfo.leagueinfo["ipr"])
		local op = json.decode(roomInfo.leagueinfo["leaguetableop"])
		self.difen.text="x" .. op.basechip
		local str = ""
		str = str .. "底分: " .. op.basechip .. "  "
		str = str .. "准入: " .. op.inchip .. "  "
		str = str .. "踢出: " .. op.outchip .. "\n"

		local manum=  string.sub(op.playingmethod, 5, 5)

		if manum=="0" then
			self.module.moduleroot.mapai="B05"
		elseif	manum=="1" then
			self.module.moduleroot.mapai="B10"
		elseif	manum=="2" then
			self.module.moduleroot.mapai="B13"
		end

		str = str .. "玩法: " .. self.modelData.GetChildGameName(roomInfo.leagueinfo["sgi"]) .. "   "
		str = str .. "局数: " .. op.maxinning .. "局   \n"
		str = str .. "马牌选择: "

		local MapaiType = string.sub(op.playingmethod, 5, 5)
		if MapaiType=="0" then
		   str = str .. "红桃5  "
		elseif MapaiType=="1" then 
			str = str .. "红桃10  "
		elseif MapaiType=="2" then
			str = str .. "红桃K  "
		end
		str = str .. "玩法选择: "

		local baibian = string.sub(op.playingmethod, 2, 2)
		if baibian=="0" then
		   str = str .. "无王  "
		elseif baibian=="1" then
			str = str .. "有王  "
		elseif baibian=="2" then
			str = str .. "百变  "
		end


		local Duoyise = string.sub(op.playingmethod, 4, 4)
		if Duoyise=="0" then
		   str = str .. "无多色  "
		elseif Duoyise=="1" then
			str = str .. "多一色  "
		end

		str = str .. "\n选牌时间: "
		local xuanpaishijian = string.sub(op.playingmethod, 3, 3)
		if xuanpaishijian=="0" then
		   str = str .. "30秒  "
		elseif xuanpaishijian=="1" then 
			str = str .. "1分钟  "
		elseif xuanpaishijian=="2" then
			str = str .. "2分钟  "
		end
	
		str = str .. "\n高级选项: 特殊牌型自行展示"
		str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "


        ModuleCache.ComponentUtil.SafeSetActive(self.module.moduleroot.view.mapaiobj, true)
		self.module.moduleroot.view.mapaiimg.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.module.moduleroot.mapai)


		self.tableinfotxt.text = str
	end


	SSSBaseModule.view.SetDaoScoreColumn=function(self,RoadPoints, ani)

		local playerUI = self:GetPlayer(RoadPoints.pcode)
		if playerUI ~= nil then
			--playerUI.daoScoreList[RoadPoints.ro].bkImage.sprite = self:GetDaoBkSprite(RoadPoints.rt)
			playerUI.daoScoreList[RoadPoints.ro].iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
				"sss/module/table/sss_table.atlas", "mix_" .. RoadPoints.rt)
			playerUI.daoScoreList[RoadPoints.ro].iconImage:SetNativeSize()
	
			local fenshu=RoadPoints.pt+RoadPoints.apt
			playerUI.daoScoreList[RoadPoints.ro].scoreText.text = (fenshu < 0 and "" or "+") .. tostring(fenshu)
			playerUI.daoScoreList[RoadPoints.ro].scoreText.font = fenshu < 0 and self.delFont or self.addFont
	
			ModuleCache.ComponentUtil.SafeSetActive(playerUI.daoScoreList[RoadPoints.ro].otherScoreText.gameObject, false)
	
			--playerUI.daoScoreList[RoadPoints.ro].otherScoreText.text = "(" .. (RoadPoints.apt < 0 and "" or "+") .. tostring(RoadPoints.apt) .. ")"
			--playerUI.daoScoreList[RoadPoints.ro].otherScoreText.font = RoadPoints.pt < 0 and self.delFont or self.addFont
	
			if RoadPoints.apt > 0 then
				--playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-95, 0, 0)
				--playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-15, 0, 0)
				--playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(65, 0, 0)
			else
				--playerUI.daoScoreList[RoadPoints.ro].iconImage.transform.localPosition = Vector3.New(-71, 0, 0)
				--playerUI.daoScoreList[RoadPoints.ro].scoreText.transform.localPosition = Vector3.New(23, 0, 0)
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



	SSSBaseModule.view.ShowSendHandCard=function(self,pcode, cardsCount)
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
				item.transform:SetParent(playerUI.showcardroot.transform)
				item.transform.localPosition = Vector3.New(0 + (i - 1) * 15, 0, 0)
				local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
				cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, "back")
				ModuleCache.ComponentUtil.SafeSetActive(item, true)
			end
		end
	end


	SSSBaseModule.view.ShowReadyCardPos=function(self,pcode)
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
	
				local x = 32 + (indexX * 32)
				local y = 144 - (indexY * 72)
				playerUI.cardList[i].transform:SetParent(playerUI.cardParent.transform)
				--playerUI.cardList[i].transform.localPosition = Vector3.New(x, y, 0)
				playerUI.cardList[i].transform:DOLocalMove(Vector3.New(x, y, 0), 0.2)
			end
		end
	end


	SSSBaseModule.view.ShowSpecialCard=function(self,pcode, cards, specialType)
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
				item.transform:SetParent(playerUI.showcardroot.transform)
				item.transform.localPosition = Vector3.New(0 + (i - 1) * 15, 0, 0)
				local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
				cardImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
				ModuleCache.ComponentUtil.SafeSetActive(item, true)
			end
	
			if specialType > 0 and specialType < 14 then
				if specialType==4 then
					specialType=5
				elseif specialType==5 then
					specialType=9
				elseif specialType==6 then
					specialType=10
				elseif specialType==7 then
					specialType=12
				elseif specialType==8 then
					specialType=13
				end
				playerUI.bigIconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "type_" .. specialType)
				playerUI.bigIconImage:SetNativeSize()
				playerUI.bigIconImage.transform.localScale = Vector3.New(0.3, 0.3, 0.3)
				ModuleCache.ComponentUtil.SafeSetActive(playerUI.bigIconImage.gameObject, true)
			end
		end

	end


	SSSBaseModule.view.ShowDaoCard=function(self,pcode, dao, startPos, cards, resultType, ani)

		local playerUI = self:GetPlayer(pcode)
		if playerUI ~= nil then
			--playerUI.daoScoreList[dao].bkImage.sprite = self:GetDaoBkSprite(resultType)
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

					if cardList[i]==self.module.moduleroot.mapai then
						if playerUI.mapainum==nil then
							playerUI.mapainum=0
						end
						playerUI.mapainum=playerUI.mapainum+1
						cardImage.color=self.module.moduleroot.mapaicolor
					end

					if self.module.moduleroot.baibian~=nil and self.module.moduleroot.baibian~=json.null then
						local baibianstr = string.sub(self.module.moduleroot.baibian, 2, 3)
						if string.find(cardList[i],baibianstr,1) ~=nil then
							if playerUI.baibiannum==nil then
								playerUI.baibiannum=0
							end
							playerUI.baibiannum=playerUI.baibiannum+1
							cardImage.color=self.module.moduleroot.baibiancolor
						end
					end
				end

			end
	
			if ani then
				local soundname=tostring(resultType)
				if soundname=="5" then
					soundname="1"
				elseif soundname=="6" then
					soundname="2"	
				elseif soundname=="7" then
					soundname="3"	
				elseif soundname=="8" then
					soundname="5"	
				elseif soundname=="9" then
					soundname="6"	
				elseif soundname=="10" then
					soundname="7"	
				elseif soundname=="11" then
					soundname="8"	
				elseif soundname=="12" then
					soundname="9"	
				elseif soundname=="13" then
					soundname="10"	
				elseif soundname=="14" then
					soundname="11"	
				elseif soundname=="15" then
					soundname="12"	
				end

				local soundNamePath = "sssbase/sound/table/" .. (playerUI.PositionStatus.sex == 2 and "woman" or "man") .. "/" .. tostring(soundname) .. ".bytes"
				ModuleCache.SoundManager.play_sound("sssbase", soundNamePath, tostring(soundname))
			end


			if dao==3 then
				if playerUI.mapainumimg==nil then
					playerUI.mapainumimg=GetComponentWithPath(playerUI.copyroot, "CardRoot/DaoScore/ma", ComponentTypeName.Image)
				end
				if playerUI.mapainum==1 then
					playerUI.mapainumimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("sss/module/table/sss_table.atlas","ico_mapaix2")
					ModuleCache.ComponentUtil.SafeSetActive(playerUI.mapainumimg.gameObject, true)
					playerUI.mapainumimg.color=Color.white
				elseif playerUI.mapainum==2 then
					playerUI.mapainumimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("sss/module/table/sss_table.atlas","ico_mapaix4")
					ModuleCache.ComponentUtil.SafeSetActive(playerUI.mapainumimg.gameObject, true)
					playerUI.mapainumimg.color=Color.white
				end
			end


		end

	end


	SSSBaseModule.view.ShowPlayer=function(self,player)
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
				if player.pcode==self.module.myPCode then
				local mydi=GetComponentWithPath(playerUI.copyroot, "mydi", ComponentTypeName.Transform).gameObject
				ModuleCache.ComponentUtil.SafeSetActive(mydi, true)
				local sp=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("sss/module/table/sss_table.atlas","bg_coin_2")
				local daoimg=GetComponentWithPath(playerUI.copyroot, "CardRoot/DaoScore/dao_1", ComponentTypeName.Image)
				daoimg.sprite =sp
				daoimg=GetComponentWithPath(playerUI.copyroot, "CardRoot/DaoScore/dao_2", ComponentTypeName.Image)
				daoimg.sprite = sp
				daoimg=GetComponentWithPath(playerUI.copyroot, "CardRoot/DaoScore/dao_3", ComponentTypeName.Image)
				daoimg.sprite = sp
				daoimg=GetComponentWithPath(playerUI.copyroot, "CardRoot/DaoScore/dao_4", ComponentTypeName.Image)
				daoimg.sprite = sp

				end
				playerUI.goldRoot:SetActive(true)
				playerUI.objNullSit:SetActive(false)
				if playerUI.seeIcon ~= nil then
					playerUI.seeIcon:SetActive(false)
				end
				playerUI.nameText.text = player.un
				playerUI.goldText.text = player.pr
				HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)
				----详细信息面板
				GamePlayerInfo.setPlayerInfo( playerUI.pi, player )
			end
		end

	end

	SSSBaseModule.view.ResetPlayers=function(self,data)
		if self.bResetPlayer then
			return
		end
		local limitPlayer = data.lpc    --限制玩家数量
		local nCount = #self.playerList
		if #self.playerList == SSS_MP_Static_Data.MaxPlayerCount and limitPlayer < nCount then  --需要空位
			--先隐藏所有节点
			for i=1, nCount do
				self.playerList[i].root:SetActive(false)
			end
			local temp = {} --缓存
			if limitPlayer == 2 then        
				temp[1] = self.playerList[1]
				temp[2] = self.playerList[5]
			elseif limitPlayer == 6 then
				temp[1] = self.playerList[1]
				temp[2] = self.playerList[3]
				temp[3] = self.playerList[4]
				temp[4] = self.playerList[5]
				temp[5] = self.playerList[6]
				temp[6] = self.playerList[7]

			elseif limitPlayer == 4 then
				temp[1] = self.playerList[1]
				temp[2] = self.playerList[3]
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


	SSSBaseModule.view.ClearPlayerUI=function(self,pcode)
		local playerUI = self:GetPlayer(pcode)
		if playerUI ~= nil then
			-- playerUI.pointText.text = ""
			playerUI.mapainum=0
			playerUI.baibiannum=0
			if playerUI.mapainumimg~=nil then
				ModuleCache.ComponentUtil.SafeSetActive(playerUI.mapainumimg.gameObject, false)
			end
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


	SSSBaseModule.BigAnimation_Cast=function(self,data)
		local msg = {}
		msg.bigAnimation = data
		msg.player = self:GetPlayerForCode(data.pcode)
		if data.code == 100 then --全
			ModuleCache.ModuleManager.show_module("sssbase", "sss_homerun",msg)
		else
			if data.code==4 then
				data.code=5
			elseif data.code==5 then
				data.code=9
			elseif data.code==6 then
				data.code=10
			elseif data.code==7 then
				data.code=12
			elseif data.code==8 then
				data.code=13
			end
			ModuleCache.ModuleManager.hide_module("sssbase", "sss_specialcard", msg)
			ModuleCache.ModuleManager.show_module("sssbase", "sss_specialcard", msg) --特殊动画
	
			self.view:ShowSpecialCard(data.pcode, data.c, data.code)
		end
	end



end












function sss_mp_table_module:on_hide()
	SSSBaseModule:on_hide()
end


function sss_mp_table_module:on_destroy()
	SSSBaseModule:on_destroy()
	ModuleCache.ModuleManager.destroy_module("sss", "sss_mpcardtypechoose")
    ModuleCache.ModuleManager.destroy_module("sss", "sss_homerun")
end



function sss_mp_table_module:on_click(obj, arg)	

	if obj == SSSBaseModule.view.voicebtn.gameObject then
        --语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end

    print("on_click:"..obj.name)

    if obj == SSSBaseModule.view.exitButton then
        SSSBaseModule:ExitGameBT_Event()
    elseif obj == SSSBaseModule.view.readyButon then
        SSSBaseModule:CardReadyBT_Event()
    elseif obj == SSSBaseModule.view.settingButon then
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == SSSBaseModule.view.startGameButton then --开始游戏
        SSSBaseModule:StartGameBT_Event()
    elseif obj == SSSBaseModule.view.showtableinfobtn then
        SSSBaseModule.view:ShowTableInfo()
    elseif obj == SSSBaseModule.view.closetableinfobtn then
        SSSBaseModule.view:CloseTableInfo()
    elseif obj == SSSBaseModule.view.bqBtn then
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, true)
    elseif obj == SSSBaseModule.view.bqPanel then
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, false)
    elseif obj.transform.parent and obj.transform.parent.gameObject == SSSBaseModule.view.bqParent then ---发送表情
        if SSSBaseModule.bqDelta < SSSBaseModule.bqTime then
            local lTime = SSSBaseModule.bqTime - SSSBaseModule.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = SSSBaseModule.myPCode
        noice.eid = obj.name
        CardMessageManager.CardExpressNoice_Request(noice)
        SSSBaseModule.bqDelta = 0
    elseif obj.transform.parent and obj.transform.parent.gameObject == SSSBaseModule.view.yyParent then ---发送快捷文字
        if SSSBaseModule.bqDelta < SSSBaseModule.bqTime then
            local lTime = SSSBaseModule.bqTime - SSSBaseModule.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = SSSBaseModule.myPCode
        noice.noiceid = obj.name
        CardMessageManager.CardNoice_Request(noice)
        SSSBaseModule.bqDelta = 0
    elseif obj == SSSBaseModule.view.sitdownbtn.gameObject then
        SSSBaseModule:WatchSitdown_Event()
    elseif obj.name=='avatar' then
		local playobj=obj.transform.parent.parent.parent.gameObject
        for i=1,#SSSBaseModule.view.playerList do
            if playobj==SSSBaseModule.view.playerList[i].root then
                ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.playerList[i].playerInfoBg, true) 
                break
            end
        end
    elseif obj.transform.parent and  obj.transform.parent.gameObject.name=='infoPannel' then
        local index = tonumber(obj.name)
        for i=1,#SSSBaseModule.view.playerList do
            if SSSBaseModule.view.playerList[i].root.name==obj.name then
                ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.playerList[i].playerInfoBg, false) 
                break
            end
        end
    end
	

end



function sss_mp_table_module:on_update()
	SSSBaseModule:on_update()
end



function sss_mp_table_module:on_press(obj, arg)
    SSSBaseModule:on_press(obj, arg)
end


function sss_mp_table_module:on_press_up(obj, arg)
    SSSBaseModule:on_press_up(obj, arg)
end

function sss_mp_table_module:on_app_focus( state )
    SSSBaseModule:on_press_up(state)
end


return sss_mp_table_module 