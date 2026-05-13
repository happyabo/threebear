local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local DOTween = DG.Tweening.DOTween
local gameutil = require('util.game_util')
local GetComponent = ModuleCache.ComponentManager.GetComponent

local function local_init(douniu_gamestate)
    douniu_gamestate.GO_Wait =
        GetComponentWithPath(douniu_gamestate.gameObject, "Img_Wait", ComponentTypeName.Transform).gameObject
    douniu_gamestate.GO_Win = GetComponentWithPath(douniu_gamestate.gameObject, "qznn_win_eff_Prefab2",
                                  ComponentTypeName.Transform).gameObject
    douniu_gamestate.GO_Lose = GetComponentWithPath(douniu_gamestate.gameObject, "qznn_lose_eff_Prefab2",
                                   ComponentTypeName.Transform).gameObject
    douniu_gamestate.GO_Start = GetComponentWithPath(douniu_gamestate.gameObject, "QZNNStart_Prefab2",
                                    ComponentTypeName.Transform).gameObject
    douniu_gamestate.startAni = GetComponentWithPath(douniu_gamestate.gameObject, "startContent/startAni",
                                    'UnityEngine.Animator')
    douniu_gamestate.startAniRec=GetComponentWithPath(douniu_gamestate.gameObject, "startContent/startAni",
    ComponentTypeName.RectTransform)
end

return function(_obj)
    local douniu_gamestate = {}
    douniu_gamestate.gameObject = _obj
    douniu_gamestate.myroomInfo = nil
    local_init(douniu_gamestate)

    function douniu_gamestate:OnCountDown(eventData)
        local douniuModule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        local cdtype = eventData.cdtype
        local desc = eventData.CdDesc
        if cdtype == 0 then
            -- self.GO_Wait:SetActive(false)
        elseif cdtype == 5 then
            -- self.GO_Wait:SetActive(true)
        elseif cdtype == 6 then
            self.GO_Win.gameObject:SetActive(false)
            self.GO_Lose.gameObject:SetActive(false)

            if self.myroomInfo.leagueinfo.sgi == 100005 then
                local seq = DOTween.Sequence()
                seq:InsertCallback(0, function(...)
                    self.GO_Start.gameObject:SetActive(true)
                end)
                seq:InsertCallback(1.5, function(...)
                    self.GO_Start.gameObject:SetActive(false)
                end)
            else
                self.startAniRec.anchoredPosition3D=Vector3.New(0, 10, 0)
                self.startAni.gameObject:SetActive(true)
                self.startAni:Play('startgame', 0, 0)

                -- 隐藏手牌

                local gameCtrl = douniuModule.douniu_gamecontroller
                for i = 1, #gameCtrl.Players do
                    gameCtrl.Players[i]:ClearCards()
                    gameCtrl.Players[i].objNiuPoint:SetActive(false)
                end

            end

            local menu = douniuModule.douniu_gamecontroller.MenuObject
            -- 通比牛牛用特殊音效
            local kaishisound = 'kaishiyouxi'
            if menu.mRoomInfo.bankertype == menu.BankerType.NoBanker then
                kaishisound = 'game_start'
            end

            ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/' .. kaishisound .. '.bytes', kaishisound)

        end
    end

    function douniu_gamestate:OnStartround()
        local douniuModule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        self.GO_Win.gameObject:SetActive(false)
        self.GO_Lose.gameObject:SetActive(false)

        if self.myroomInfo.leagueinfo.sgi == 100005 then
            coroutine.start(function()
                ModuleCache.ComponentUtil.SafeSetActive(self.startAni.gameObject, true)
                coroutine.wait(1.5)

                ModuleCache.ComponentUtil.SafeSetActive(self.startAni.gameObject, false)                

            end)             

        else
            self.startAniRec.anchoredPosition3D=Vector3.New(0, 10, 0)
            self.startAni:Play('startgame', 0, 0)
            -- 隐藏手牌

            coroutine.start(function()
                ModuleCache.ComponentUtil.SafeSetActive(self.startAni.gameObject, true)
                coroutine.wait(1.5)

                if self.myroomInfo.leagueinfo.sgi ==100006  then
                    ModuleCache.ComponentUtil.SafeSetActive(self.startAni.gameObject, false)                
                end
            end)

            local gameCtrl = douniuModule.douniu_gamecontroller
            for i = 1, #gameCtrl.Players do
                gameCtrl.Players[i]:ClearCards()
                gameCtrl.Players[i].objNiuPoint:SetActive(false)
            end

        end

        local menu = douniuModule.douniu_gamecontroller.MenuObject
        -- 通比牛牛用特殊音效
        local kaishisound = 'kaishiyouxi'
        if menu.mRoomInfo.bankertype == menu.BankerType.NoBanker then
            kaishisound = 'game_start'
        end

        ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/' .. kaishisound .. '.bytes', kaishisound)
    end

    function douniu_gamestate:OnShowAnime(_type)
        local seq
        if _type == 1 then
            seq = DOTween.Sequence()
            seq:InsertCallback(0, function(...)
                self.GO_Win.gameObject:SetActive(true)
            end)
            seq:InsertCallback(2, function(...)
                self.GO_Win.gameObject:SetActive(false)
            end)
            ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/game_win.bytes', 'game_win')
        elseif _type == 2 then
            seq = DOTween.Sequence()
            seq:InsertCallback(0, function(...)
                self.GO_Lose.gameObject:SetActive(true)
            end)
            seq:InsertCallback(2, function(...)
                self.GO_Lose.gameObject:SetActive(false)
            end)
            ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/game_over.bytes', 'game_over')
        end
    end

    return douniu_gamestate
end
