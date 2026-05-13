local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local bankbind_view = class("bankbind_view", View)
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local Model = require("core.mvvm.model_base")
local staticdata=require("package.public.module.bankbind.bankbind_static_data")





local WndType = {
    UnionPay = 1,
    AliPay = 2,
}

function bankbind_view:initialize(...)
    View.initialize(self, "public/module/bankbind/public_bankbind.prefab", "Public_BankBind", 1)
    self.UnionPayobj = self.CachedComponents["UnionPayobj"]
    self.AliPayobj = self.CachedComponents["AliPayobj"]
    self.closebtn = self.CachedComponents["closebtn"]
    self.qudingbtn = self.CachedComponents["qudingbtn"]
    self.unionname = self.CachedComponents["unionname"]
    self.unionbanknum = self.CachedComponents["unionbanknum"]
    self.unionbanknum_read = self.CachedComponents["unionbanknum_read"] --只读的 因为IOS没办法修改属性所以新做一个
    self.unionbanknum_read.gameObject:SetActive(false)
    --self.unionbankname = self.CachedComponents["unionbankname"]
    self.unionshengdropdown = self.CachedComponents["unionshengdropdown"]
    self.unioncitydropdown = self.CachedComponents["unioncitydropdown"]
    self.kaihuhang = self.CachedComponents["kaihuhang"]
    self.alizhanghao = self.CachedComponents["alizhanghao"]
    self.aliname = self.CachedComponents["aliname"]
    self.unionbankdropdown = self.CachedComponents["unionbankdropdown"]
    self.btn_alter = self.CachedComponents["btn_alter"]
    self.btn_alter:SetActive(false)

    self:Refreshunionshengdropdown()

end

function bankbind_view:RefreshWnd(wndtype)
    self.WndType = wndtype
    ModuleCache.ComponentManager.SafeSetActive(self.AliPayobj, wndtype == WndType.AliPay)
    ModuleCache.ComponentManager.SafeSetActive(self.UnionPayobj, wndtype == WndType.UnionPay)
    if self.WndType == WndType.AliPay then
        self:RefreshWnd_AliPay()
    elseif self.WndType == WndType.UnionPay then
        self:GetBankList(function(ret)
            local count = #ret.list
            self.unionbankdropdown.options:Clear()
            self.bankList = {}
            for i = 1, count do
                self.bankList[i] = ret.list[i]
                local optionData = UnityEngine.UI.Dropdown.OptionData(self.bankList[i])
                self.unionbankdropdown.options:Add(optionData)
            end
            self.unionbankdropdown.value = 0
            self.unionbankdropdown:RefreshShownValue()

            self.unionbankdropdown.onValueChanged:RemoveAllListeners()
            self.unionbankdropdown.onValueChanged:AddListener(
                function(idx)
                   -- self.unionbankname.text = self.bankList[idx + 1]
                end)
            --初始化界面
            self:RefreshWnd_UnionPay()
        end)
    end

end

function bankbind_view:RefreshWnd_AliPay( ... )
    if Game_Data.BindAli ~= nil and not stringutil.IsNullOrEmpty(Game_Data.BindAli.realname) then
        local len  = stringutil.utf8len(Game_Data.BindAli.realname)
        self.aliname.text = realname
        --只显示第一位
        self.aliname.text = stringutil.replace(Game_Data.BindAli.realname, "*", 1, len - 1)
        self.aliname.readOnly = true

        len = stringutil.utf8len(Game_Data.BindAli.account)
        --前3位后4位
        self.alizhanghao.text = stringutil.replace(Game_Data.BindAli.account,'*', 3, len - 3 - 4)
        self.alizhanghao.readOnly = true
        self.qudingbtn:SetActive(false)
        self.btn_alter:SetActive(true)
    else
        self.aliname.readOnly = false
        self.alizhanghao.readOnly = false
        self.qudingbtn:SetActive(true)
        self.btn_alter:SetActive(false)
    end
end

function bankbind_view:RefreshWnd_UnionPay( ... )
    if Game_Data.BindBank ~= nil and not stringutil.IsNullOrEmpty(Game_Data.BindBank.realname) then
        -- print("Game_Data.BindBank.realname="..tostring(Game_Data.BindBank.realname))
        local len  = stringutil.utf8len(Game_Data.BindBank.realname)
        --只显示第一位
        self.unionname.text = stringutil.replace(Game_Data.BindBank.realname, "*", 1, len - 1)
        self.unionname.readOnly = true

        len = stringutil.utf8len(Game_Data.BindBank.cardnumber)
        --前4位后4位
        self.unionbanknum_read.text = stringutil.replace(Game_Data.BindBank.cardnumber,'*', 4, len - 4 - 4)
        self.unionbanknum.text = Game_Data.BindBank.cardnumber
        
        self.kaihuhang.text = Game_Data.BindBank.branch
        self.kaihuhang.readOnly = true
        local count = #self.bankList
        for i = 1, count do
            if self.bankList[i] == Game_Data.BindBank.bankname then
                self.unionbankdropdown.value = i - 1
                self.unionbankdropdown:RefreshShownValue()
            end
        end

        for i=1,#staticdata.Province do
            local province = staticdata.Province[i][2]
            if province == Game_Data.BindBank.province then
                self.unionshengdropdown.value = i - 1
                self.unionshengdropdown:RefreshShownValue()
            end
        end

        for i=1,#staticdata.City[self.unionshengdropdown.value+1] do
            local city = staticdata.City[self.unionshengdropdown.value+1][i][1]
            if city == Game_Data.BindBank.city then
                self.unioncitydropdown.value = i - 1
                self.unioncitydropdown:RefreshShownValue()
            end
        end


        self.unionshengdropdown.enabled=false
        self.unioncitydropdown.enabled=false
        self.unionbankdropdown.enabled=false

        self.qudingbtn:SetActive(false)
        self.btn_alter:SetActive(true)
        self.unionbanknum_read.gameObject:SetActive(true)
        self.unionbanknum.gameObject:SetActive(false)
    else

        self.unionshengdropdown.enabled=true
        self.unioncitydropdown.enabled=true
        self.unionbankdropdown.enabled=true

        self.kaihuhang.readOnly = false
        self.unionname.readOnly = false
        self.qudingbtn:SetActive(true)
        self.btn_alter:SetActive(false)
        self.unionbanknum_read.gameObject:SetActive(false)
        self.unionbanknum.gameObject:SetActive(true)
    end
end

function bankbind_view:ClickAlter( ... )
    if self.WndType == WndType.AliPay then
        self.aliname.text = Game_Data.BindAli.realname
        self.alizhanghao.text = Game_Data.BindAli.account
        self.aliname.readOnly = false
        self.alizhanghao.readOnly = false
        self.qudingbtn:SetActive(true)
        self.btn_alter:SetActive(false)
    elseif self.WndType == WndType.UnionPay then
        self.unionname.text = Game_Data.BindBank.realname
        self.unionname.readOnly = false
        self.kaihuhang.readOnly = false
        self.qudingbtn:SetActive(true)
        self.btn_alter:SetActive(false)
        self.unionbanknum_read.gameObject:SetActive(false)
        self.unionbanknum.gameObject:SetActive(true)
        self.unionshengdropdown.enabled=true
        self.unioncitydropdown.enabled=true
        self.unionbankdropdown.enabled=true
    end
end


function bankbind_view:Refreshunionshengdropdown()
    local count = #staticdata.Province
    self.unionshengdropdown.options:Clear()
    for i = 1, count do
        local optionData = UnityEngine.UI.Dropdown.OptionData(staticdata.Province[i][2])
        self.unionshengdropdown.options:Add(optionData)
    end
    self.unionshengdropdown.onValueChanged:RemoveAllListeners()
    self.unionshengdropdown.onValueChanged:AddListener(
        function(idx)
            local index=idx+1
            count=#staticdata.City[index]
            self.unioncitydropdown.options:Clear()
            for i = 1, count do
                local optionData = UnityEngine.UI.Dropdown.OptionData(staticdata.City[index][i][1])
                self.unioncitydropdown.options:Add(optionData)
            end
            self.unioncitydropdown.value = 0
            self.unioncitydropdown:RefreshShownValue()
        end)

    self.unionshengdropdown.value = 0
    self.unionshengdropdown:RefreshShownValue()

end







function bankbind_view:BindBankCard()
    print("self.WndType="..tostring(self.WndType))
    if self.WndType == WndType.AliPay then
        print("BindBankCard .AliPay="..tostring(self.aliname.text))
        if stringutil.IsNullOrEmpty(self.aliname.text) then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入真实姓名")
            return
        end
        if stringutil.IsNullOrEmpty(self.alizhanghao.text) then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入支付宝账号")
            return
        end

        local urlParams = string.format("realname=%s&account=%s", self.aliname.text,
        self.alizhanghao.text);
        Util.PostRestResult("user.alipayinfo", urlParams, 3000, function(ret)
            local BankBind = ModuleCache.Json.decode(ret)
            if BankBind.error_info == nil then
                Util.GetRestResult("user.alipayinfo", nil, "", "", function(ret)
                    local BankListInfo = ModuleCache.Json.decode(ret)
            
                    if BankListInfo.error_info == nil then
                        Game_Data.BindAli=BankListInfo
                        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("绑定成功")
                        local md=ModuleCache.ModuleManager.get_module("public", "lstore")
                        md:RefreshBankBind()
                        ModuleCache.ModuleManager.hide_module("public", "bankbind")
                    else
                        -- Game_Data.BindAli=nil
                        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankListInfo.error_info.message)
                    end
                end)
            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankBind.error_info.message)
            end
        end)

    elseif self.WndType == WndType.UnionPay then
        print("BindBankCard .UnionPay="..tostring(self.unionname.text))
        if stringutil.IsNullOrEmpty(self.unionname.text) then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入真实姓名")
            return
        end
        if stringutil.IsNullOrEmpty(self.unionbanknum.text) then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入银行卡号")
            return
        end
        
        if stringutil.IsNullOrEmpty(self.kaihuhang.text) then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入开户行")
            return
        end

        local bankname=self.bankList[self.unionbankdropdown.value+1]
        local province=staticdata.Province[self.unionshengdropdown.value+1][2]
        local city=staticdata.City[self.unionshengdropdown.value+1][self.unioncitydropdown.value+1][1]
        local urlParams = string.format("realname=%s&cardnumber=%s&bankname=%s&province=%s&city=%s&branch=%s", self.unionname.text,
        self.unionbanknum.text,bankname,province,city,self.kaihuhang.text);
        Util.PostRestResult("user.bankinfo", urlParams, 3000, function(ret)
            local BankBind = ModuleCache.Json.decode(ret)
    
            if BankBind.error_info == nil then
                Util.GetRestResult("user.bankinfo", nil, "", "", function(ret)
                    local BankListInfo = ModuleCache.Json.decode(ret)
            
                    if BankListInfo.error_info == nil then
                        Game_Data.BindBank=BankListInfo
                        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("绑定成功")
                        local md=ModuleCache.ModuleManager.get_module("public", "lstore")
                        md:RefreshBankBind()
                        ModuleCache.ModuleManager.hide_module("public", "bankbind")
                    else
                        -- Game_Data.BindBank=nil
                        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankListInfo.error_info.message)
                    end
                end)


            else
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankBind.error_info.message)
            end
        end)



    end

end

function bankbind_view:GetBankList(finish)
    Util.GetRestResult("yb.bankverify", nil, "", "", function(ret)
        local BankListInfo = ModuleCache.Json.decode(ret)

        if BankListInfo.error_info == nil then
            if finish then
                finish(BankListInfo)
            end
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankListInfo.error_info.message)
        end
    end)

end

function bankbind_view:GetBankInfoByCardNum()
    local urlParams = string.format("card=%s", "12154545454555");
    Util.PostRestResult("yb.bankverify", urlParams, 3000, function(ret)
        local Bankinfo = ModuleCache.Json.decode(ret)

        if Bankinfo.error_info == nil then
            UnityLogError("BankInfo：" .. tostring(ret))
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(Bankinfo.error_info.message)
        end
    end)

end

return bankbind_view
