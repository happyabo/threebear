




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local PJGameView = class('PJGameView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "pj/module/table/pj_tablecard.atlas"
local pjTableAtlasPath = "pj/module/table/pj_table.atlas"
local GameSDKInterface = ModuleCache.GameSDKInterface

local string = string

function PJGameView:Init(objRoot, view)
   self.root = objRoot
   self.view = view

    --筹码区域
    self.FanWeiList = {}
    for i=1,6 do
        local objFanWei = GetComponentWithPath(self.root, "bg/FangWeiParent/Fanwei" .. (i-1), ComponentTypeName.Transform).gameObject
        self.FanWeiList[i] = {}
        self:InitFanWei(self.FanWeiList[i], objFanWei, i)
    end

    self.objChipTemp = GetComponentWithPath(self.root, "bg/ChipItem", ComponentTypeName.Transform).gameObject

    self.dealCard = GetComponentWithPath(self.root, "MenuCanvas/bg/dealCard", ComponentTypeName.Transform)

    --筹码管理
    self.tabChips = {}
    self.posFanwei = {}
    self.posFanwei[1] = {x = 200, y = 40}
    self.posFanwei[2] = {x = 130, y = 60}
    self.posFanwei[3] = {x = 200, y = 120}
    self.posFanwei[4] = {x = 60, y = 130}
    self.posFanwei[5] = {x = 50, y = 50}
    self.posFanwei[6] = {x = 50, y = 50}
    
end

--清理桌子
function PJGameView:ClearTable( )
    
end

--初始化范围区域
function PJGameView:InitFanWei(fanwei, objRoot, nIndex)
    fanwei.root= objRoot
    if nIndex <= 4 then --前四个有牌
        fanwei.Card1 = GetComponentWithPath(objRoot, "CardParent/Card1", ComponentTypeName.Image)
        fanwei.Card2 = GetComponentWithPath(objRoot, "CardParent/Card2", ComponentTypeName.Image)
        fanwei.point = GetComponentWithPath(objRoot, "ResultTypeText", ComponentTypeName.Text)
        fanwei.pos1 = fanwei.Card1.transform.position
        fanwei.pos2 = fanwei.Card2.transform.position
    end
    fanwei.img = GetComponentWithPath(objRoot, "", ComponentTypeName.Image)
    fanwei.objMyNum = GetComponentWithPath(objRoot, "MyBg", ComponentTypeName.Transform).gameObject
    fanwei.myNum = GetComponentWithPath(objRoot, "MyBg/MyNum", ComponentTypeName.Text)
    fanwei.totalNum = GetComponentWithPath(objRoot, "TotalNum", ComponentTypeName.Text)
    
end

--设置范围推注
function PJGameView:SetFanWeiTuiZhu(data)
    self.FanWeiList[data.fangwei+1].totalNum.text = tostring(data.fd)
end

--增加一个筹码
function PJGameView:AddChip(data)
    local fanwei = self.FanWeiList[data.fangwei + 1]
    if data.pcode == self.view.myPCode then
        fanwei.objMyNum:SetActive(true)
        fanwei.myNum.text = tostring(data.pd)
    end

    --创建
    local objItem = UnityEngine.GameObject.Instantiate(self.objChipTemp)
    objItem.transform.parent = fanwei.root.transform
    objItem.transform.localPosition = UnityEngine.Vector3.zero
    objItem.transform.localRotation = UnityEngine.Quaternion.identity
    objItem.transform.localScale = UnityEngine.Vector3.one

    local chipItem = {}
    chipItem.obj = objItem
    chipItem.fanwei = data.fangwei
    chipItem.count = data.difen
    chipItem.pcode = data.pcode
    --设置图片 及文字
    if self.view.socreList ~= nil then
        for i=1, #self.view.socreList do
            if tostring(data.difen) == self.view.socreList[i] then
                local img = GetComponentWithPath(chipItem.obj, "", ComponentTypeName.Image)
                local txt = GetComponentWithPath(chipItem.obj, "Text", ComponentTypeName.Text)
                img.sprite = GetComponentWithPath(self.view.btnChipType[i], "", ComponentTypeName.Image).sprite
                txt.text = self.view.socreList[i]
                break
            end
        end
    end
    table.insert(self.tabChips, chipItem)

    --播放动画
    math.randomseed(os.clock())
    local posX =  math.random(self.posFanwei[data.fangwei+1].x * -1, self.posFanwei[data.fangwei+1].x)
    local posY =  math.random(self.posFanwei[data.fangwei+1].y * -1, self.posFanwei[data.fangwei+1].y)
    local rTran = chipItem.obj:GetComponent("RectTransform")
    rTran.localScale = Vector3.New(0.8, 0.8, 0.8)
    rTran.transform:SetAsFirstSibling()
    local player = self.view:GetPlayer(data.pcode)
    chipItem.obj.transform.position = player.root.transform.position
    chipItem.obj:SetActive(true)
    DoTweenBridge.DOAnchorPos(rTran, UnityEngine.Vector2(posX, posY), 0.3)
    rTran.transform:DOLocalRotate(Vector3.New(0,0, math.random(-360, 360)), 0.3, DG.Tweening.RotateMode.Fast)
    --播放声音
    ModuleCache.SoundManager.play_sound('pj', 'pj/sounds/difen.bytes', 'difen')
end

--发牌
function PJGameView:SendCard(data)
    local card1 = self.FanWeiList[data.fwc+1].Card1
    local card2 = self.FanWeiList[data.fwc+1].Card2
    if card1.gameObject.activeSelf then
        card2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/cards/back.bytes", "back")
        --发牌动画
        card2.transform.localScale = UnityEngine.Vector3.zero
        card2.transform.position = self.dealCard.transform.position
        local sequence = self.view:create_sequence()
        sequence:Append(card2.transform:DOScale(UnityEngine.Vector3.one, 0.2))   --大小缩放
        sequence:Join(card2.transform:DOMove(self.FanWeiList[data.fwc+1].pos2, 0.2))   --移动
        card2.gameObject:SetActive(true)
    else
        card1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/cards/back.bytes", "back")
        --发牌动画
        card1.transform.localScale = UnityEngine.Vector3.zero
        card1.transform.position = self.dealCard.transform.position
        local sequence = self.view:create_sequence()
        sequence:Append(card1.transform:DOScale(UnityEngine.Vector3.one, 0.2))   --大小缩放
        sequence:Join(card1.transform:DOLocalMove(self.FanWeiList[data.fwc+1].pos1, 0.2))   --移动
        card1.gameObject:SetActive(true)
    end
    ModuleCache.SoundManager.play_sound('pj', "pj/sounds/pjsound/deal_card1.bytes", "deal_card1")
end

--秀牌
function PJGameView:ShowPaiResult(data)
    local card1 = self.FanWeiList[data.fwc+1].Card1
    local card2 = self.FanWeiList[data.fwc+1].Card2
    local string_util = require "util.string_util"
    local strCards = string_util.split(data.nr.cs, ',')

    local sequence = self.view:create_sequence()
    sequence:Append(card1.transform:DORotate(Vector3.New(0, -90, 0), 0.1))
    sequence:AppendCallback(function()
        card1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/cards/" .. string.lower(strCards[1]) ..".bytes", strCards[1])
    end)
    sequence:Append(card1.transform:DORotate(Vector3.New(0, 0, 0), 0.1))

    local sequence2 = self.view:create_sequence()
    sequence2:Append(card2.transform:DORotate(Vector3.New(0, -90, 0), 0.1))
    sequence2:AppendCallback(function()
        card2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("pj/texture/cards/" .. string.lower(strCards[2]) ..".bytes", strCards[2])
    end)
    sequence2:Append(card2.transform:DORotate(Vector3.New(0, 0, 0), 0.1))
    
    

    --点数
    if data.nr.pi ~= 10 then
        self.FanWeiList[data.fwc+1].point.text = tostring(data.nr.pi) .. 'y'
    else
        self.FanWeiList[data.fwc+1].point.text = 'x'
    end
    self.FanWeiList[data.fwc+1].point.transform.localScale = Vector3.New(1.2, 1.2, 1.2)
    self.FanWeiList[data.fwc+1].point.gameObject:SetActive(true)
    local sequence3 = self.view:create_sequence()
    sequence3:AppendInterval(0.6)
    sequence3:Append(self.FanWeiList[data.fwc+1].point.transform:DOScale(Vector3(0.9, 0.9, 0.9), 0.3))
    
end

--撤销下注
function PJGameView:CancleChips()
    local nCount = #self.tabChips
    for i=1,nCount do
        if self.tabChips[i].obj ~= nil then
            local player = self.view:GetPlayer(self.view.myPCode)
            self.tabChips[i].obj.transform:DOMove(player.root.transform.position, 0.5):OnComplete(function()
                UnityEngine.GameObject.DestroyImmediate(self.tabChips[i].obj)
                self.tabChips[i].obj = nil
                   self.tabChips[i].removed = true
            end)
        end
    end
    self.view.bCanTuiZhu = false
    for i=1, #self.FanWeiList do
        self.FanWeiList[i].objMyNum:SetActive(false)
    end
    coroutine.wait(0.6)
    self.view.bCanTuiZhu = true
    self.tabChips = {}
end

--隐藏下注和筹码
function PJGameView:HideChips()
    for i=1,#self.FanWeiList do
        self.FanWeiList[i].objMyNum:SetActive(false)
        self.FanWeiList[i].totalNum.text = ""
        if self.FanWeiList[i].Card1 ~= nil then
            self.FanWeiList[i].Card1.gameObject:SetActive(false)
            self.FanWeiList[i].Card2.gameObject:SetActive(false)
            self.FanWeiList[i].point.text = ""
        end
    end
end

--飞筹码
function PJGameView:PlayChipsMoveAnima(data)
    coroutine.wait(0)
    --赢得区域亮
    if data.wfw ~= nil then
        for i=1,#data.wfw do
            if self.FanWeiList[data.wfw[i]+1] ~= nil then
                local img = self.FanWeiList[data.wfw[i]+1].img
                DoTweenBridge.DOFade(img,1, 0.2):From():SetLoops(5)
            end
        end
    end

    coroutine.wait(0.5)
    
    --赢得筹码
    local nChipCount = #self.tabChips
    if data.wfw ~= nil then
        for i=1,#data.wfw do
            for n=1, nChipCount do
                if data.wfw[i] == self.tabChips[n].fanwei then  --范围相同 该筹码 移动到玩家面前
                    local player = self.view:GetPlayer(self.tabChips[n].pcode)
                    self.tabChips[n].obj.transform:DOMove(player.root.transform.position, 0.5):OnComplete(function()
                        UnityEngine.GameObject.DestroyImmediate(self.tabChips[n].obj)
                        self.tabChips[n].obj = nil
                        self.tabChips[n].removed = true
                    end)
                end
            end
        end
    end
    ModuleCache.SoundManager.play_sound('pj', "pj/sounds/pjsound/recyclecchips.bytes", "RecyclecChips")
    coroutine.wait(0.5)

    --输的筹码
    for i=1,nChipCount do
        if self.tabChips[i].obj ~= nil and self.tabChips[i].removed == nil then
            local player = self.view.zhuangPlayer
            self.tabChips[i].obj.transform:DOMove(player.root.transform.position, 0.5):OnComplete(function()
                UnityEngine.GameObject.DestroyImmediate(self.tabChips[i].obj)
                self.tabChips[i].obj = nil
                   self.tabChips[i].removed = true
            end)
        end
    end
    ModuleCache.SoundManager.play_sound('pj', "pj/sounds/pjsound/recyclecchips.bytes", "RecyclecChips")
    coroutine.wait(0.6)
    --清空所有筹码
    for i=1,nChipCount do
        if self.tabChips[i].obj ~= nil then
            UnityEngine.GameObject.DestroyImmediate(self.tabChips[n].obj)
        end
    end
    self.tabChips = {}
end

return  PJGameView