




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesJingView = class('RedEnvelopesJingView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesJingView:initialize(...)
    View.initialize(self, "redenvelopes/module/jing/redenvelopes_jing.prefab", "RedEnvelopes_Jing", 1)

    self.closeButon = GetComponentWithPath(self.root, "tou_bottom_bg/btn_close", ComponentTypeName.Transform).gameObject
    self.jingText = GetComponentWithPath(self.root, "tou_bottom_bg/edit/Text", ComponentTypeName.Text)
    self.keyBoardParent = GetComponentWithPath(self.root, "tou_bottom_bg/bg", ComponentTypeName.Transform).gameObject
    self.minText =  GetComponentWithPath(self.root, "tou_bottom_bg/btn_min/Text", ComponentTypeName.Text)
    self.maxText =  GetComponentWithPath(self.root, "tou_bottom_bg/btn_max/Text", ComponentTypeName.Text)

    self.min = 0.1
    self.max = 0.3
    self.adddelta = 0.05
    self.lastJingZ = 0
end

function RedEnvelopesJingView:ShowPanel(module)
    self.jingText.text = ""
    self.jingStr = ""
    self.mStatus = false
    self.redModule = module
    self.maxGold = HelpFun.GetNumberByString(module.HBPointsRemain.p)

    self.minText.text = module.roomInfo.mad * self.min
    self.maxText.text = module.roomInfo.mad * self.max

    self:ShowDefautGold()
end

function RedEnvelopesJingView:ShowDefautGold( )
    local curent = self.redModule.HBShowButtons.ag
    if curent < self.lastJingZ then
        curent = self.lastJingZ
    end

    curent = curent + self.redModule.roomInfo.mad * self.adddelta
    if curent > self.maxGold then
        curent = self.maxGold
    end
    self.jingStr = tostring(curent)
    self:ShowjingText()
end

function RedEnvelopesJingView:Clear( )
    self.jingText.text = ""
    self.jingStr = ""
end

function RedEnvelopesJingView:Double( )
    if self.jingStr ~= "" then
        local current = tonumber(self.jingStr)
        if current ~= nil then
            self.mStatus = false
            self.jingStr = tostring(current * 2)
            self:ShowjingText()
        end
    end
end

function RedEnvelopesJingView:KeyBoard(str)
    if self.mStatus == false then
        self.mStatus = true
        self.jingStr = ""
    end
    self.jingStr =  self.jingStr .. str
    self:ShowjingText()
end

function RedEnvelopesJingView:FastKey(minOrMax)
    local current = tonumber(self.jingStr)
    if minOrMax == 1 then
        current = current ~= nil and current + tonumber(self.minText.text) or tonumber(self.minText.text)
    else
        current = current ~= nil and current + tonumber(self.maxText.text)  or tonumber(self.maxText.text)
    end
   
    self.mStatus = false
    self.jingStr = tostring(current)
    self:ShowjingText()
end

function RedEnvelopesJingView:ShowjingText()
    
    local val = tonumber(self.jingStr)
    if val ~= nil then
        val = math.floor(val)
        self.jingStr = tostring(val)
        if val > self.maxGold then
            self.jingStr = tostring(self.maxGold)
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("金额不能超过你的余额")
        end
    end
    
    self.jingText.text = "竞庄" .. self.jingStr
end

return  RedEnvelopesJingView