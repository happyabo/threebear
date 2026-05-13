local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local goldrecord_module = class('goldrecord_module', ModuleBase)
local DOTweenTool = require("package.public.model.DOTweenTool")
local PB_Static_Data = require('package.public.model.pb_static_data')

function goldrecord_module:initialize(...)
    ModuleBase.initialize(self, "goldrecord_view", "goldrecord_model", ...)
end

function goldrecord_module:on_module_inited()
    self.isonshow = false
    self.view.LeagueDropdown.onValueChanged:AddListener(function(index)
        if index >= 0 then
            self.findpuid = 0
            self.page = 1
            self.view.playerlist = {}
            self.view.LoopVerticalScrollRect:SetAmount(0)
			self.view.chooselm=self.view.chooselmlist[index + 1]
            self.view.ChooseLeagueID = self.view.chooselmlist[index + 1].leagueid
            self.view.lmname = self.view.chooselmlist[index + 1].name

            if not self.isonshow then
                self:LeagueTotalCommissionLogC2S_Request(self.page)
            end
        end
    end)

    self.view.LoopVerticalScrollRect.updateChildrenCallback = function(index,obj)
         self:CreateMesageUI(index,obj)
    end



end

function goldrecord_module:on_show(chooselmlist)
    DOTweenTool.UIOpenShake(self.view.root.transform, function()
    end, self.view.bgobj)

    self.isonshow = true

    self.findpuid = 0
    self.page = 1
    self.view.playerlist = {}
    self.view.LoopVerticalScrollRect.enabled=true
    self.view.LoopVerticalScrollRect:SetAmount(0)


    self.view:initLeagueDropdown(chooselmlist)
    self.view.playerlist = {}
    self:LeagueTotalCommissionLogC2S_Request(self.page)

    self.isonshow = false
    self.view.LoopVerticalScrollRect.enabled=true
    self.view.LoopVerticalScrollRect:SetAmount(0)
end

function goldrecord_module:on_model_event_bind()

end

function goldrecord_module:on_module_event_bind()

    PB_Message_Manager.LeagueTotalCommissionListS2C = function(data)
        self:LeagueTotalCommissionListS2C_Get(data)
    end

end

function goldrecord_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    -- print("点击:" .. obj.name)
    if obj == self.view.closeBtn then
        DOTweenTool.UICloseShake(self.view.root.transform, function()
            ModuleCache.ModuleManager.hide_module("public", "goldrecord")
        end, self.view.bgobj)
    elseif obj.transform.parent.gameObject == self.view.playerroot then
        local data = {}
        data.leagueid = self.view.ChooseLeagueID
        data.fid = self.modelData.userInfo.id
        data.lmname = self.view.lmname
        data.playerdata = self.view.playerlist[tonumber(obj.name)]

        ModuleCache.ModuleManager.show_module("public", "goldrecordlog", data)
    end

end

function goldrecord_module:LeagueTotalCommissionLogC2S_Request(start)
    PB_Message_Manager.LeagueTotalCommissionLogC2S_Request(self.view.ChooseLeagueID, start,
        PB_Static_Data.LeagueTotalCommissionPageMaxCount, self.findpuid)

end

function goldrecord_module:CreateMesageUI(index,obj)
    if index + 1 == #self.view.playerlist then
        if (#self.view.playerlist) == PB_Static_Data.LeagueTotalCommissionPageMaxCount*self.page then
            self:LeagueTotalCommissionLogC2S_Request(self.page + 1)
        end
    end
    self.view:ShowLeagueTotalCommissionPlayer(index,obj)
end

function goldrecord_module:LeagueTotalCommissionListS2C_Get(data)

    if #data.item > 0 then
        self.page = data.start
    end
    self.view:LeagueTotalCommissionListS2C_Get(data)
    ModuleCache.ComponentUtil.SafeSetActive(self.view.nullobj, #self.view.playerlist <= 0)

end

return goldrecord_module
