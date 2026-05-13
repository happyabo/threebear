




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSSpecialCardView = class('SSSSpecialCardView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"
local sssTableAtlasPath = "sssbase/module/table/sssbase_table.atlas"

local string = string

function SSSSpecialCardView:initialize(...)
    View.initialize(self, "sssbase/module/specialcard/sss_specialcard.prefab", "SSS_SpecialCard", 1)

    
	self.itemList = {}
	self.itemParent = GetComponentWithPath(self.root, "Root/CardBg/bg", ComponentTypeName.Transform).gameObject
    self.itemList[1] = GetComponentWithPath(self.root, "Root/CardBg/bg/1", ComponentTypeName.Transform).gameObject
    
    self.cartTypeImage = GetComponentWithPath(self.root, "Root/SpecialAnim/icon", ComponentTypeName.Image)
    self.nameText = GetComponentWithPath(self.root, "Root/CardBg/avatar_bg/nickName", ComponentTypeName.Text)
	self.headImage = GetComponentWithPath(self.root, "Root/CardBg/avatar_bg/head", ComponentTypeName.Image)
end

function SSSSpecialCardView:refresh_view(bigAnimation, player)
	
    
	local list = string.split(bigAnimation.c, ",")
    for i = 1, #list do
        local item = nil
        if i > #self.itemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
            self.itemList[i] = item
            item.name = tostring(i)
        else
            item = self.itemList[i]
        end
      
        local cardImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
        cardImage.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, list[i])
        ModuleCache.ComponentUtil.SafeSetActive(item, true)
    end

    if bigAnimation.code > 0 and bigAnimation.code < 14 then
        self.cartTypeImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(sssTableAtlasPath, "type_" .. bigAnimation.code)
        self.cartTypeImage:SetNativeSize()
        ModuleCache.ComponentUtil.SafeSetActive(self.cartTypeImage.gameObject, true) 
    end 



    local sex = player.sex
    local path = sex == 2 and "sssbase/sound/table/woman/" or "sssbase/sound/table/man/"
    local soundName = "special_"..tostring(bigAnimation.code)
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('sssbase', path, soundName)
    ModuleCache.SoundManager.play_sound('sssbase', "sssbase/sound/table/specialbg.bytes", "specialbg")


    self.nameText.text = player.un
    HelpFun.DownLoadAndSetImage(player.ua, self.headImage)

end



return  SSSSpecialCardView