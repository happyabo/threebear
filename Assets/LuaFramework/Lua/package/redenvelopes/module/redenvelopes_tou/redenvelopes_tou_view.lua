




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesTouView = class('RedEnvelopesTouView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesTouView:initialize(...)
    View.initialize(self, "redenvelopes/module/tou/redenvelopes_tou.prefab", "RedEnvelopes_Tou", 1)

    self.closeButon = GetComponentWithPath(self.root, "tou_bottom_bg/btn_close", ComponentTypeName.Transform).gameObject
    self.touText = GetComponentWithPath(self.root, "tou_bottom_bg/edit/Text", ComponentTypeName.Text)
    self.xiaZhuToggle =  GetComponentWithPath(self.root, "tou_bottom_bg/bg/t_xianZhu", ComponentTypeName.Toggle)
    self.keyBoardParent = GetComponentWithPath(self.root, "tou_bottom_bg/bg", ComponentTypeName.Transform).gameObject
    
    self.xiaZhuToggle.onValueChanged:AddListener(
        function(state)
            self:ShowTouText()
        end)
    

end

function RedEnvelopesTouView:ShowPanel(count)
    self.touText.text = ""
    self.touStr = ""
    self.mStatus = false
    self.maxGoldMax = count
end

function RedEnvelopesTouView:GetBetType( )
    if self.xiaZhuToggle.isOn then
        return 0
    end
    return 1
end

function RedEnvelopesTouView:Clear( )
    self.touText.text = ""
    self.touStr = ""
end

function RedEnvelopesTouView:KeyBoard(str)
    if self.mStatus == false then
        self.mStatus = true
        self.touStr = ""
    end
    self.touStr =  self.touStr .. str
    self:ShowTouText()
end

function RedEnvelopesTouView:FastKey(str)
    self.mStatus = false
    self.touStr = str
    self:ShowTouText()
end

function RedEnvelopesTouView:ShowTouText( )
    local betType = self:GetBetType()
    
    self.touText.text = (betType == 0 and "下注" or "单倍") .. self.touStr
end

return  RedEnvelopesTouView