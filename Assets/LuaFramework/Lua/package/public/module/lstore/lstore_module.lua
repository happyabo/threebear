local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LStoreModule = class("LStoreModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LStoreModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "lstore_view", "lstore_model", ...)
    self.view.moudle = self
    self.view:RefreshToggle()
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LStoreModule:on_module_inited()
    -- print("updateChildrenCallback============")
    self.view.ChongzhilogLoopRect.updateChildrenCallback = function(index,obj)
        return self:CreateChongzhilogitem(index,obj)
    end
    self.view.TixianlogLoopRect.updateChildrenCallback = function(index,obj)
        return self:CreateTixianlogitem(index,obj)
    end
end

-- 绑定module层的交互事件
function LStoreModule:on_module_event_bind()



end

function LStoreModule:on_show()
    self.bagGold = 0
    self.bankGold = 0
    self:GetBankInfo()


    -- 普通玩家隐藏佣金兑换功能
    self.view:CheckComChange()
    -- self.view:GetQuickRechargeData()
    --self.view:ShowRechagrgePanel()
    self.view:RefreshToggle()
    self.view:RefreshRechargeAndGetMoneyToggle(true)
    self.view:OnClickCoinGetMoney()


    Util.PostRestResult("yb.extract/orderconfig", "", 5000, function(ret)
        local result = ModuleCache.Json.decode(ret)
        if result.error_info == nil then
            -- UnityLogError("result:" .. tostring(ret))
            self.view.Bankresult=result

            self.view:RefreshToggle()
            self.view:RefreshRechargeAndGetMoneyToggle(true)
            self.view:GetQuickRechargeData()
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(extractinfo.error_info.message)
        end
    end)


end

function LStoreModule:on_click(obj)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.btnClose then
        ModuleCache.ModuleManager.hide_module("public", "lstore")
    elseif obj == self.view.btnGold then
        ModuleCache.ModuleManager.show_module("public", "lgoldlog")
    elseif obj == self.view.btnBank then
        ModuleCache.ModuleManager.show_module("public", "leaguebank")
        ModuleCache.ModuleManager.hide_module("public", "lstore")
    elseif obj == self.view.btnRecharge then
        self:ShowRechargeWeb()
    elseif obj == self.view.chongzhilogbtn then
        self.view:ShowPanleType(2, true)
    elseif obj.name == "lab_1" then
        self.view:OnClickCoinGetMoney()
    elseif obj.name == "lab_2" then
        self.view:OnClickComGetMoney()
    elseif obj.name == "changecom" then
        self.view:OnClickChangeCoin() 
    elseif obj.name == "copyczjl" then
        local text = GetComponentWithPath(obj.transform.parent.gameObject, "id", ComponentTypeName.Text).text
        ModuleCache.GameSDKInterface:CopyToClipboard(text)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('复制成功')
    elseif obj.name == "copytxjl" then
        local text = GetComponentWithPath(obj.transform.parent.gameObject, "more", ComponentTypeName.Text).text
        ModuleCache.GameSDKInterface:CopyToClipboard(text)
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('复制成功')
    elseif obj == self.view.bdBtn or obj == self.view.wbdBtn then
        local module = ModuleCache.ModuleManager.get_module("public", "hall")
        if module.userInfo.mobile == nil or module.userInfo.mobile == "" then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                "亲~绑定手机更安全喔~请您先关联手机", function()
                    ModuleCache.ModuleManager.show_module("public", "tiephone")
                end)
            return
        end
        local intentdata = {}
        intentdata.RechargeType = self.view.RechargeType

        ModuleCache.ModuleManager.show_module("public", "bankbind",intentdata)
    elseif obj == self.view.tixianBtn  then 
        self.view:Tixian()
    elseif obj == self.view.tixianallBtn  then 
        self.view:OnClickAlltixian()
    elseif self.view:IsKefu(obj) then
        self:OnClick_CustomerService()
    end
end

function LStoreModule:GetBankInfo()
    Util.GetRestResult("bank", nil, "", "", function(ret)
        local BankInfo = ModuleCache.Json.decode(ret)

        if BankInfo.error_info == nil then
            self.bagGold = tonumber(BankInfo.bag)
            if self.bagGold == nil then
                self.bagGold = 0
            end
            self.bankGold = tonumber(BankInfo.bank)
            if self.bankGold == nil then
                self.bankGold = 0
            end
            self.commission = tonumber(BankInfo.commission)
            self.view.txtGold.text = Util.filterPlayerGoldNumWan(tonumber(self.bagGold))
            self.view:SetMoney()
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankInfo.error_info.message)
        end
    end)
end

-- WebView显示充值网页
function LStoreModule:ShowRechargeWeb()
    -- 未绑定手机 不允许充值
    local module = ModuleCache.ModuleManager.get_module("public", "hall")
    if module.userInfo.mobile == nil or module.userInfo.mobile == "" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
            "亲~绑定手机更安全喔~请您先关联手机", function()
                ModuleCache.ModuleManager.show_module("public", "tiephone")
            end)
        return
    end

    -- 目前只有支付宝充值渠道
    local hall_module = ModuleCache.ModuleManager.get_module("public", "hall")
    local id = hall_module.userInfo.name
    local nMoney = 0
    if self.view.txtFiledRecharge.text ~= nil and self.view.txtFiledRecharge.text ~= "" then
        nMoney = tonumber(self.view.txtFiledRecharge.text)
    end
     if nMoney < tonumber(self.view.rechagemin) then
         ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("最小充值额度为<color=#00fffc>"..self.view.rechagemin.."元</color>")
         return
     end

     local target=1
     if self.view.RechargeType == Game_Data.RechargeType.AliPay then
        target=1
     elseif self.view.RechargeType==Game_Data.RechargeType.UnionPay then
        target=2 
    end

    local url = BasicSettings.ybmod_pay_url .. string.format("?uname=%s&amount=%s&account=%s&target=%s", id, nMoney, "",target)
    local data = {
        link = url,
        showType = 1,
        style = 7,
        hide = false
    }
    ModuleCache.ModuleManager.destroy_module("public", "webgame");
    ModuleCache.ModuleManager.show_module("public", "webgame", data);

    -- self.view:FreshChongzhi()
end

-- 刷新充值的数据
function LStoreModule:UpdateRechargeData()

end

-- 联系客服按钮
function LStoreModule:OnClick_CustomerService()
    local module = ModuleCache.ModuleManager.get_module("public", "hall")
    module:ShowCustomerService()
end

function LStoreModule:Chongzhilogdata_Request(page)
    local urlParams = string.format("pageno=%s&pagesize=%s", page, PB_Static_Data.ChongzhilogMaxCount)
    Util.PutRestResult("payrecord", urlParams, function(ret)
        --UnityLogError("获得充值记录！！！！！！：" .. ret)
        local data = ModuleCache.Json.decode(ret)
        self:Chongzhilogdata_Get(data)

    end)

end

function LStoreModule:CreateChongzhilogitem(index,obj)

    if index + 1 == #self.view.Chongzhilogdatalist then
        if #self.view.Chongzhilogdatalist == PB_Static_Data.ChongzhilogMaxCount * self.chongzhilogpage then
            self:Chongzhilogdata_Request(self.chongzhilogpage + 1)
        end
    end
    self.view:ShowChongzhilogitem(index,obj)
end

function LStoreModule:Chongzhilogdata_Get(data)
    if data.list == nil then
        print("data.list="..tostring(data.list))
        return
    end
    if #data.list > 0 then
        self.chongzhilogpage = data.pageno
    end
    print("#data.list="..tostring(#data.list))
    self.view:Chongzhilogdata_Get(data)

end




function LStoreModule:Tixianlogdata_Request(page)
    local urlParams = string.format("pageindex=%s&pagesize=%s", page, PB_Static_Data.ChongzhilogMaxCount)
    Util.GetRestResult("yb.exchangerecord","", urlParams,"", function(ret)

        --UnityLogError("获得提现记录！！！！！！：" .. ret)

        local data = ModuleCache.Json.decode(ret)
        self:Tixianlogdata_Get(data)

    end)

end

function LStoreModule:CreateTixianlogitem(index,obj)
    -- print("LStoreModule:CreateTixianlogitem index="..tostring(index))
    if index + 1 == #self.view.Tixianlogdatalist then
        if #self.view.Tixianlogdatalist == PB_Static_Data.ChongzhilogMaxCount * self.tixianlogpage then
            self:Tixianlogdata_Request(self.tixianlogpage + 1)
        end
    end
    self.view:ShowTixianlogitem(index,obj)
end

function LStoreModule:Tixianlogdata_Get(data)
    if data.list == nil then
        print("data.list="..tostring(data.list))
        return
    end
    if #data.list > 0 then
        self.tixianlogpage = data.page
    end
    print("#data.list="..tostring(#data.list))
    self.view:Tixianlogdata_Get(data)

end



function LStoreModule:RefreshBankBind()
    self.view:RefreshBankBind()
end



return LStoreModule
