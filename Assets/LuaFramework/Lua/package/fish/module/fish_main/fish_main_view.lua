local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local fish_main_view = class("fish_main_view", View)
local Manager = require("manager.function_manager")

local GameStaticData = require('package.fish.model.fishgame_static_data')
local atlasPath = "fish/module/main/fish_main.atlas"
local DOTween = DG.Tweening.DOTween

function fish_main_view:initialize(...)
    View.initialize(self, "fish/module/main/fish_mainwnd.prefab", "Fish_MainWnd", 1)
    self.settingbtn = self.CachedComponents["settingbtn"]
    self.startbtn = self.CachedComponents["startbtn"]
    self.rulebtn = self.CachedComponents["rulebtn"]
    self.ruleobj = self.CachedComponents["ruleobj"]
    self.settingobj = self.CachedComponents["settingobj"]
    self.soundslider = self.CachedComponents["soundslider"]
    self.ruleclosebtn = self.CachedComponents["ruleclosebtn"]
    self.settingclosebtn = self.CachedComponents["settingclosebtn"]
    self.backbtn = self.CachedComponents["backbtn"]
    self.heartroot = self.CachedComponents["heartroot"]
    self.HeartList = {}
    for i = 1, 3 do
        self.HeartList[i] = GetComponentWithPath(self.heartroot, "heart" .. i, ComponentTypeName.Transform).gameObject
    end

    self.loginroot = self.CachedComponents["loginroot"]
    self.gameroot = self.CachedComponents["gameroot"]

    self.ItemBg = self.CachedComponents["ItemBg"]
    self.ItemGridRect = self.CachedComponents["ItemGridRect"]
    self.ItemGrid = Manager.GetGridLayout(self.ItemGridRect.gameObject, "")

    self.ItemCopy = self.CachedComponents["itemcopy"]
    self.ItemPoolRoot = self.CachedComponents["itempool"]
    self.GameLvTxt=self.CachedComponents["GameLvTxt"]



    self:InitGame()
    self:ToLoginWnd()
end

-- 初始化
function fish_main_view:InitGame()

    self.ItemBgSize = self.ItemBg.rect.size
    self.ItemGridXside = self.ItemGrid.cellSize.x + self.ItemGrid.spacing.x
    self.ItemGridYside = self.ItemGrid.cellSize.y + self.ItemGrid.spacing.y
    self.ItemPool = {}


    

    local music_Value = ModuleCache.SoundManager.get_music_volume()
    self.soundslider.value = music_Value
    self.soundslider.onValueChanged:AddListener(function(value)
        ModuleCache.SoundManager.set_sound_volume(value)
        ModuleCache.SoundManager.set_music_volume(value)
	end)

end

--
function fish_main_view:RefreshGame()
    self.GameLv = ModuleCache.PlayerPrefsManager.GetInt("FishGameLv", 1)

    if self.GameLv > #GameStaticData.LvConfig then
        self.GameLv = 1
    end

    self.GameLvTxt.text=""..self.GameLv

    self.HP = 3
    self.RightNum = 0
    self.IsStarting = false
    self.IsEnd=false
    self.IsWin=false
    self:CleanItem()

    self.GameLvData = GameStaticData.LvConfig[self.GameLv]
    self.ItemBg.sizeDelta = Vector2.New(self.ItemBgSize.x + self.GameLvData[1] * self.ItemGridXside,
                                self.ItemBgSize.y + self.GameLvData[2] * self.ItemGridYside)
    self.ItemGrid.constraintCount = self.GameLvData[1]

    local itemnum = self.GameLvData[1] * self.GameLvData[2]

    local indexs = {}
    for i = 1, itemnum do
        indexs[i] = i
    end
    math.randomseed(os.time())

    self.RightList = {}
    for i = 1, self.GameLvData[3] do
        local num = #indexs
        num = math.random(1, num)
        table.insert(self.RightList, indexs[num])
        table.remove(indexs, num)
    end

    self.ItemList = {}
    for i = 1, itemnum do
        local itemdata = {}
        itemdata.obj = self:GetOneItem()
        itemdata.img = GetComponentWithPath(itemdata.obj, "", ComponentTypeName.Image)
        itemdata.btn = GetComponentWithPath(itemdata.obj, "", ComponentTypeName.Button)
        itemdata.btn.enabled = true
        itemdata.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_1_back")
        itemdata.isRight = false
        itemdata.wrongobj=GetComponentWithPath(itemdata.obj, "wrong", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(itemdata.wrongobj, false)
        itemdata.obj.transform:SetParent(self.ItemGrid.transform)
        self.ItemList[i] = itemdata
        itemdata.obj.name = "" .. i
        ModuleCache.ComponentUtil.SafeSetActive(itemdata.obj, true)
    end

    local n = #self.RightList
    for i = 1, n do
        self.ItemList[self.RightList[i]].isRight = true
    end
    self:RefreshHP()
    self:StartGameAni()
end

function fish_main_view:StartGameAni()

    if self.startgamecoroutine then
        coroutine.stop(self.startgamecoroutine)
    end

  self.startgamecoroutine= coroutine.start(function()
        self.IsStarting = true
        self.ItemGridPos = self.ItemGrid.transform.position
        local oldp = self.ItemGridRect.anchoredPosition3D
        self.ItemGridRect.anchoredPosition3D = Vector3.New(oldp.x, oldp.y + self.ItemBg.sizeDelta.y, oldp.z)
        self.ItemGrid.transform:DOMove(self.ItemGridPos, 1)
        coroutine.wait(1)
        local n = #self.RightList
        for i = 1, n do
            local data = self.ItemList[self.RightList[i]]

            local seq = DOTween.Sequence()
            data.seq = seq
            local big = data.obj.transform:DOScale(Vector3.New(1.1, 1.1, 1), 0.125)
            local small = data.obj.transform:DOScale(Vector3.New(0.9, 0.9, 1), 0.125)
            seq:Append(big)
            seq:Append(small)
            seq:SetLoops(4)
            seq:OnComplete(function()
                data.obj.transform.localScale = Vector3.New(1, 1, 1)
            end)
        end
        coroutine.wait(0.2)

        for i = 1, n do
            local data = self.ItemList[self.RightList[i]]
            data.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_2_front")
        end
        coroutine.wait(0.6)
        for i = 1, n do
            local data = self.ItemList[self.RightList[i]]
            data.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_1_back")
        end
        self.IsStarting = false
    end)

end

function fish_main_view:GetOneItem()
    local item = nil
    if #self.ItemPool > 0 then
        item = self.ItemPool[1]
        table.remove(self.ItemPool, 1)
        return item
    end

    item = ModuleCache.ComponentUtil.InstantiateLocal(self.ItemCopy, self.ItemPoolRoot)

    return item

end

function fish_main_view:CleanItem()
    if self.ItemList then
        local num = #self.ItemList
        for i = 1, num do
            if self.ItemList[1].obj ~= nil then
                self.ItemList[1].obj.transform:SetParent(self.ItemPoolRoot.transform)
                ModuleCache.ComponentUtil.SafeSetActive(self.ItemList[1].obj, false)
                if self.ItemList[1].seq then
                    self.ItemList[1].seq:Complete()
                end
                self.ItemList[1].obj.transform.localScale = Vector3.New(1, 1, 1)
                table.insert(self.ItemPool, self.ItemList[1].obj)
                table.remove(self.ItemList, 1)
            end
        end

    end

end

function fish_main_view:ClickItem(obj)
    if self.IsStarting or self.IsEnd or self.IsWin then
        return
    end

    local index = tonumber(obj.name)
    if index then
        local itemdata = self.ItemList[index]
        if itemdata.isRight then
            itemdata.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_3_right")
            itemdata.btn.enabled = false
            self.RightNum = self.RightNum + 1
        else
            ModuleCache.ComponentUtil.SafeSetActive(itemdata.wrongobj, true)
            --itemdata.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_4_wrong")
            self.HP = self.HP - 1
            itemdata.btn.enabled = false
            coroutine.start(function()
                coroutine.wait(0.5)
                --itemdata.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "card_1_back")
                ModuleCache.ComponentUtil.SafeSetActive(itemdata.wrongobj, false)
                itemdata.btn.enabled = true
            end)
            self:RefreshHP()
        end

        self:RefreshWin()
    end

end

function fish_main_view:RefreshHP()

    local num = #self.HeartList

    for i = 1, num do
        if i <= self.HP then
            ModuleCache.ComponentUtil.SafeSetActive(self.HeartList[i], true)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.HeartList[i], false)
        end
    end
end


function fish_main_view:RefreshWin()
    if self.IsEnd or self.IsWin then
    return
    end

    if self.HP<1 then
        self.IsEnd=true
        coroutine.start(function()
            coroutine.wait(1)
            self:ToLoginWnd()
        end)
        return
    end

    if self.RightNum>=#self.RightList then
        ModuleCache.PlayerPrefsManager.SetInt("FishGameLv", self.GameLv+1)
        self.IsWin=true
        coroutine.start(function()
            coroutine.wait(1)
            self:RefreshGame()
        end)
    end



end




function fish_main_view:ToLoginWnd()
    ModuleCache.ComponentUtil.SafeSetActive(self.loginroot, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.gameroot, false)
end

function fish_main_view:ToGameWnd()
    ModuleCache.ComponentUtil.SafeSetActive(self.loginroot, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.gameroot, true)
    self:RefreshGame()
end

function fish_main_view:ShowSettingObj()
    ModuleCache.ComponentUtil.SafeSetActive(self.settingobj, true)
end

function fish_main_view:HideSettingObj()
    ModuleCache.ComponentUtil.SafeSetActive(self.settingobj, false)
end

function fish_main_view:ShowRuleObj()
    ModuleCache.ComponentUtil.SafeSetActive(self.ruleobj, true)
end

function fish_main_view:HideRuleObj()
    ModuleCache.ComponentUtil.SafeSetActive(self.ruleobj, false)
end

return fish_main_view
