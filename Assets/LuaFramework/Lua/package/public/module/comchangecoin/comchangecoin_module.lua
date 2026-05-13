local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local ComChangeCoinModule = class("ComChangeCoinModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function ComChangeCoinModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "comchangecoin_view", "comchangecoin_model", ...)
end


function ComChangeCoinModule:on_show(data)
    DOTweenTool.UIOpenShake(self.view.root.transform, function()
    end, self.view.bgobj)
    self.view.ComCount = data.commission
    self.view:Init()
end

function ComChangeCoinModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self:hide()
    elseif obj == self.view.bgobj then
        self:hide()
    elseif obj == self.view.btnChange then
        self:ChangeCoin()
    elseif obj == self.view.btnRecord then
        ModuleCache.ModuleManager.show_module("public", "lgoldlog")
    end
end

--交换金币
function ComChangeCoinModule:ChangeCoin( )
    local str = self.view.inputChangeCount.text
    if str == nil or str == "" then
        return
    end
    if tonumber(str) <= 0 then
        return
    end

    local param = string.format('value=%d', tonumber(str))
    Util.PostRestResult("bank/exchangecommission", param, 3000, function(ret)
        local data = ModuleCache.Json.decode(ret)

        if data.error_info == nil then
            self.view.txtMyCom.text = tostring(data.commission)
            self.view.sliderPoint.value = 0
            self.view.inputChangeCount.text = "0"
            --重置商城的金币
            local store_module = ModuleCache.ModuleManager.get_module("public", "lstore")
            store_module.bagGold = tonumber(data.bag)
            store_module.bankGold = tonumber(data.bank)
            store_module.commission = tonumber(data.commission)
            store_module.view.txtGold.text = Util.filterPlayerGoldNumWan(tonumber(data.bag))
            store_module.view:SetMoney()
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("兑换成功")
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.error_info.message)
        end
    end)
end

return ComChangeCoinModule
