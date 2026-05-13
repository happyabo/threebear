local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local RoomTypeConfig = require("package.public.config.roomTypeConfig")

local LeagueSafeBoxView = Class("LeagueSafeBoxView", View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
        local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeagueSafeBoxView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguesafebox/public_leaguesafebox.prefab", "Public_LeagueSafeBox", 1)

    self.closeButton = GetComponentWithPath(self.root, "bg/ImageBack", ComponentTypeName.Transform).gameObject

    self.panelViewList = {}
    self.panelViewList[1] = GetComponentWithPath(self.root, "bg/cunru", ComponentTypeName.Transform).gameObject
    self.panelViewList[2] = GetComponentWithPath(self.root, "bg/quchu", ComponentTypeName.Transform).gameObject

    --存入
    self.depositbankgoldText = GetComponentWithPath(self.root, "bg/cunru/bank/text", ComponentTypeName.Text)
    self.depositcarrygoldText = GetComponentWithPath(self.root, "bg/cunru/xiedai/text", ComponentTypeName.Text)
    self.depositSlider = GetComponentWithPath(self.root, "bg/cunru/jilu/Slider", ComponentTypeName.Slider)
    self.depositInput = GetComponentWithPath(self.root, "bg/cunru/input", ComponentTypeName.InputField)
    self.depositCunrnButton = GetComponentWithPath(self.root, "bg/cunru/cunruBtn", ComponentTypeName.Transform).gameObject

    --取出
    self.fetchbankgoldText = GetComponentWithPath(self.root, "bg/quchu/bank/text", ComponentTypeName.Text)
    self.fetchcarrygoldText = GetComponentWithPath(self.root, "bg/quchu/xiedai/text", ComponentTypeName.Text)
    self.fetchSlider = GetComponentWithPath(self.root, "bg/quchu/jilu/Slider", ComponentTypeName.Slider)
    self.fetchInput = GetComponentWithPath(self.root, "bg/quchu/input", ComponentTypeName.InputField)
    self.fetchCunrnButton = GetComponentWithPath(self.root, "bg/quchu/cunruBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

end

function LeagueSafeBoxView:ShowListPanel(index)
    for i = 1, #self.panelViewList do
        if i == index then
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], true)
        else
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], false)
        end
    end
end

function LeagueSafeBoxView:ShowGold(bag, bank,index)
    if index  == 1 then
        self.depositcarrygoldText.text = Util.formatnumberthousands(tonumber(bag))
        self.depositbankgoldText.text = Util.formatnumberthousands(tonumber(bank))
    else
        self.fetchcarrygoldText.text = Util.formatnumberthousands(tonumber(bag))
        self.fetchbankgoldText.text = Util.formatnumberthousands(tonumber(bank))
    end

end

function LeagueSafeBoxView:Clear(index)
    if index == 1 then
        self.depositInput.text = ""
        self.depositSlider.value = 0
    else
        self.fetchInput.text = ""
        self.fetchSlider.value = 0
    end
end

return LeagueSafeBoxView
