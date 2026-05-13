




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesPlayerNumberView = class('RedEnvelopesPlayerNumberView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesPlayerNumberView:initialize(...)
    View.initialize(self, "redenvelopes/module/playernumber/redenvelopes_playernumber.prefab", "RedEnvelopes_PlayerNumber", 1)

    self.closeButon = GetComponentWithPath(self.root, "root/top/btn_back", ComponentTypeName.Transform).gameObject
    self.gameNameText = GetComponentWithPath(self.root, "root/game_info/game_name", ComponentTypeName.Text)
    self.playerCountText = GetComponentWithPath(self.root, "root/game_info/count", ComponentTypeName.Text)

    self.itemList = {}
    self.itemParent = GetComponentWithPath(self.root, "root/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.itemList[1] =  GetComponentWithPath(self.root, "root/ScrollView/Viewport/Content/ItemPrefab", ComponentTypeName.Transform).gameObject
end

function RedEnvelopesPlayerNumberView:ShowPanel(HBPlayerInfos)

    if HBPlayerInfos.f == 1 then
        self:HideItemList()
        self.gameNameText.text = HBPlayerInfos.rt
        self.playerCountText.text = HBPlayerInfos.oi
        self.currentCount = 1
    else

        for i = 1, #HBPlayerInfos.items do
            local temp = nil
            if self.currentCount > #self.itemList then
                temp = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
                self.itemList[self.currentCount] = temp
            else
                temp = self.itemList[self.currentCount]
            end
            self.currentCount = self.currentCount + 1
            self:ShowSingel(temp, HBPlayerInfos.items[i])
        end

    end
end


function RedEnvelopesPlayerNumberView:ShowSingel(obj,  HBPlayerInfo)
    ModuleCache.ComponentUtil.SafeSetActive(obj, true)
    local nameText = GetComponentWithPath(obj, "nickname", ComponentTypeName.Text)
    nameText.text = HBPlayerInfo.un

    local headImage = GetComponentWithPath(obj, "head", ComponentTypeName.Image)
    HelpFun.DownLoadAndSetImage(HBPlayerInfo.a, headImage)
end

function RedEnvelopesPlayerNumberView:HideItemList(  )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i], false)
    end
end

return  RedEnvelopesPlayerNumberView