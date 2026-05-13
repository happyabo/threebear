local class = require("lib.middleclass")
local TableBaseView = require('package.majiang.module.tablebase.tablebase_view')
local TableView = class("majiang.TableView", TableBaseView)
local Manager = require("package.public.module.function_manager")
local MJ_Config = require("package.majiang.module.tablebase.mjconfig")

function TableView:InitEx()
    local img1 = self.objSmallBG[1].transform:Find("left"):GetComponent("RectTransform")
    local img2 = self.objSmallBG[2].transform:Find("left"):GetComponent("RectTransform")
    img1.sizeDelta = UnityEngine.Vector2(247, 200)
    img2.sizeDelta = UnityEngine.Vector2(247, 200)
end

--出牌
function TableView:OutCard(index, bSend)
    --如果是财神牌 则不能打出  选中该牌就行
    local card = self.Players[1].HandCards[index]
    if card.value == MJ_Config.mammonCardCode then
        self:SelectCard(index)
    else
        TableBaseView.OutCard(self, index, bSend)
    end
end

function TableView:Hupai(data)
    self:PlaySound("showhand")
	self:ShowTurn(0)
end

--播放胡牌动画
function TableBaseView:PlayHuAni(data)
    self:start_lua_coroutine(function(  )
        --播放胡牌的声音
        local player = self.module:GetPlayerIndexByPcode(data.pcode)
        local sex = player.seatData.sex  
        local path = (sex == 2 and "majiang/sound/bighu/female/%s.bytes" or "majiang/sound/bighu/male/%s.bytes")
        path = string.format(path, data.code)
        ModuleCache.SoundManager.play_sound('majiang', path, tostring(data.code))

        --显示胡牌的动画
        local atlas = "majiang/module/table/majiang_tablehu_yueqing.atlas"
        self.imgHu1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, tostring(data.code) .. "-1")
        self.imgHu2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, tostring(data.code) .. "-2")

        self.imgHu1:SetNativeSize()
        self.imgHu2:SetNativeSize()
        self.objHu:SetActive(false)
        self.objHu:SetActive(true)
        coroutine.wait(1)
        self.objHu:SetActive(false) --1秒播放完 后隐藏
    end)
end

--操作牌 白板杠特殊处理
function TableView:OperatCard(data)
    if data.actionName == "H-Bar" and data.actionParams == "Z3" then    --白板杠
        data.actionName = "B-Bar"
    end
    TableBaseView.OperatCard(self, data)
end

--设置房间信息
function TableView:SetRoomInfo(data)
    TableBaseView.SetRoomInfo(self, data)

    --这里换成乐清的 再设置下玩法信息
    local roomInfo = self.module.roomInfo
    local ruleInfo = ModuleCache.Json.decode(roomInfo.leagueinfo.leaguetableop)
    
    local wanfaIndex = tostring(ruleInfo.playingmethod)
    local strWanfa = {"大花", "小花", "平方花15台起翻", "平方花25台起翻", "虫草花25台起翻", "平方花35台起翻", "平方花50台起翻", "虫草花35台起翻", "虫草花50台起翻"}
    self.txtLaoZhuang.text = strWanfa[wanfaIndex + 1]

    local nJiaozi = tonumber(string.sub(ruleInfo.ext, 3, 3))
    local strArrJiaozi = {"0", "50", "200", "500", "1000"}
    self.txtDiShu.text = "交子:" .. strArrJiaozi[nJiaozi + 1]
    self.txtDiShu.text = ""
    
    -- local arrExt = string.sub(ruleInfo.ext, 7, -1)
    -- if arrExt ~= nil and arrExt ~= "" then
    --     self.txtMaiDi.text = "封顶:" .. tostring(arrExt)
    -- else
    --     self.txtMaiDi.text = "不封顶"
    -- end

    local str = string.sub(ruleInfo.ext, 4, 4)
    if str == "1"  then
        self.txtMaiDi.text = "剩八张"
    else
        self.txtMaiDi.text = "全摸完"
    end
    
    self.txtDingDi.text = ""
    
    --设置中间的玩法描述
    local createRoom = require("package.public.module.leagueroom.leagueroom_yqmj")
    self.txtWanfa.text = createRoom.ChangeRuleDescInTable(self.module.roomRule)
	self.txtWanfaDetail.text = createRoom.ChangeRuleDesc(self.module.roomRule)
end


return TableView