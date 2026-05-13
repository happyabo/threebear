local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local pbData = require('package.public.model.net.mallMessage_pb')
local Store_Request_Data = require('package.public.model.Store_Request_Data')


---@class StoreModel
local StoreModel = Class("storeModel", Model)

local HelpFun = HelpFun


function StoreModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
        Store_Request_Data.CMD_RECEIVE_PURCHASE,-- 接收
        function (data)
            --HelpFun.LogMain('收到服务器购买反馈消息')
            local mallItemPurchaseSm = pbData.MallItemPurchaseSm()-- 创建具体PB对象
            mallItemPurchaseSm:ParseFromString(data)-- 解析PB数据

            -- 触发module层监听
            self:dispatch_event("StoreEvent_Purchase_Msg", mallItemPurchaseSm)
        end
    )

end

function StoreModel:send_purchase_msg(product)
    --HelpFun.LogMain('向服务器发送购买消息')
    self.msgProduct = pbData.MallItemPurchaseCm()
    self.msgProduct.id = product.index
    ModuleCache.client:send_msg(self.msgProduct, Store_Request_Data.CMD_REQUEST_PURCHASE)-- 发送
end


return StoreModel
