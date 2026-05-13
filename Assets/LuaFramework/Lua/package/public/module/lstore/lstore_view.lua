local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
local stringutil = require('util.string_util')
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')
local func_mgr = require('manager.function_manager')

local LStoreView = Class('LStoreView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local PB_Static_Data = require("package.public.model.pb_static_data")

local PanelType = {
    Recharge = 1,
    RechargeRecord = 2,
    GetMoney = 3,
    GetMoneyRecord = 4,
    VIP = 5
}


local TixianType = {

    jibi = 1,
    yongjin = 2
}

local QudaoType = {
    ali = 1,
    bank = 2,
    vip = 3
}

function LStoreView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/lstore/public_lstore.prefab", "Public_LStore", 1)

    self.Tixianlogdatalist = {}
    self.Chongzhilogdatalist = {}

    -- 顶部
    self.btnClose =
        GetComponentWithPath(self.root, "Background/hall_top/closeBtn", ComponentTypeName.Transform).gameObject -- 关闭按钮
        
    self.btnGold =
        GetComponentWithPath(self.root, "Background/hall_top/gold/bk", ComponentTypeName.Transform).gameObject -- 银行按钮
        
    self.txtGold = GetComponentWithPath(self.root, "Background/hall_top/gold/value", ComponentTypeName.Text) -- 当前金币
    self.btnBank =
        GetComponentWithPath(self.root, "Background/hall_top/bankBtn", ComponentTypeName.Transform).gameObject -- 自己的金币记录按钮
        
    self.RechargeToggle = GetComponentWithPath(self.root, "Background/hall_top/bg/Recharge", ComponentTypeName.Toggle) -- 充值的Toggle
    self.GetMoneyToggle = GetComponentWithPath(self.root, "Background/hall_top/bg/GetMoney", ComponentTypeName.Toggle) -- 提现的Toggle

    -- 面板
    self.Panel = {}
    self.Panel[PanelType.Recharge] = self.CachedComponents["rechargeobj"] -- 充值面板
    -- 充值面板
    self.Panel[PanelType.RechargeRecord] = self.CachedComponents["rechargelogobj"] -- 充值记录面板
    -- 充值记录面板
    self.Panel[PanelType.GetMoney] = self.CachedComponents["tixianobj"] -- 提现面板
    -- 提现面板
    self.Panel[PanelType.GetMoneyRecord] = self.CachedComponents["tixianlogobj"] -- 提现记录面板
    -- 提现记录面板
    self.RechargeRoot = self.CachedComponents["rechargerootobj"] -- 充值主节点
    -- 充值主节点
    self.GetMoneyRoot = self.CachedComponents["tixianrootobj"] -- 提现主节点
    --VIP面板
    self.Panel[PanelType.VIP] = self.CachedComponents["vipobj"] -- VIP面板
    -- 提现主节点
    self.RechargeRoot:SetActive(true)
    self.GetMoneyRoot:SetActive(false)

    -- 充值
    self.txtCurGoldText = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/Sum/xiedai/text",
                              ComponentTypeName.Text) -- 当前携带金币
    self.txtCurBankGold = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/Sum/bank/text",
                              ComponentTypeName.Text) -- 银行金币
    self.btnRecharge = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/chongzhiBtn",
                           ComponentTypeName.Transform).gameObject -- 充值按钮
    
    self.txtFiledRecharge = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/inputJinE",
                                ComponentTypeName.InputField) -- 充值金额
    self.tranBtnsParent = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/chongzhi/btns",
                              ComponentTypeName.Transform) -- 快速充值按钮的父节点
    self.objQuickRechargeBtnTemp = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/chongzhi/ButtonTemp",
                                       ComponentTypeName.Transform).gameObject -- 快速充值按钮的模板
    
    self.tixiantranBtnsParent = GetComponentWithPath(self.root, "GetMoney/tixian/chongzhi/btns",
                                    ComponentTypeName.Transform)

    -- 提现
    self.depositbagGoldText = GetComponentWithPath(self.root, "GetMoney/tixian/Sum/xiedai/text", ComponentTypeName.Text)
    self.depositbankGoldText = GetComponentWithPath(self.root, "GetMoney/tixian/Sum/bank/text", ComponentTypeName.Text)
    self.txtCommission = GetComponentWithPath(self.root, "GetMoney/tixian/SumYongJin/text", ComponentTypeName.Text)
    self.objComChange =
        GetComponentWithPath(self.root, "GetMoney/tixian/SumYongJin/text", ComponentTypeName.Transform).gameObject

    -- 客服
    self.btnCustomerService = self.CachedComponents["kefuBtn"]
    self.btnCustomerService1 = self.CachedComponents["kefuBtn1"]
    self.chongzhilogbtn = self.CachedComponents["chongzhilogbtn"]
    self.chongzhilogitemcopy = self.CachedComponents["chongzhilogitemcopy"]
    self.chongzhilogitemroot = self.CachedComponents["chongzhilogitemroot"]
    self.ChongzhilogLoopRect = GetComponentWithPath(self.root, "Recharge/chongzhijilu/List/S/Content",
                                   "UGUIWrapContent")
    self.TixianlogLoopRect = GetComponentWithPath(self.root, "GetMoney/tixianjilu/List/S/Content",
                                 "UGUIWrapContent")

    self.tixianlogitemcopy = self.CachedComponents["tixianlogitemcopy"]
    self.tixianlogitemroot = self.CachedComponents["tixianlogitemroot"]
    self.vipitemcopy = self.CachedComponents["vipitemcopy"]
    self.vipitemroot = self.CachedComponents["vipitemroot"]

    -- 标签
    self.tagBtnRoot =
        GetComponentWithPath(self.root, "Background/left/List/V/C", ComponentTypeName.Transform).gameObject
    self.tagToggleItem = GetComponentWithPath(self.root, "Background/left/item", ComponentTypeName.Transform).gameObject

    -- self.btnTags = {}
    -- self.btnTags[1] = GetComponentWithPath(self.tagBtnRoot, "1", ComponentTypeName.Button) -- 支付宝
    -- self.btnTags[2] = GetComponentWithPath(self.tagBtnRoot, "2", ComponentTypeName.Button) --
    -- self.btnTags[3] = GetComponentWithPath(self.tagBtnRoot, "3", ComponentTypeName.Button) -- 银行卡
    -- self.jilutext = GetComponentWithPath(self.tagBtnRoot, "2/Text", ComponentTypeName.Text)

    -- self.btnTags[1].onClick:AddListener(handler(self, self.OnClick_Alipay))
    -- self.btnTags[2].onClick:AddListener(handler(self, self.OnClick_Record))
    -- self.btnTags[3].onClick:AddListener(handler(self, self.OnClick_UnionPay))


    self:InitEvents()

    if ScreenAdaptat.OpenTag then
        local background = GetComponentWithPath(self.root, "Background", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(background)
    end
    -- self:GetQuickRechargeData()

    self.rechargeicon = GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/ico", ComponentTypeName.Image)
    self.tixianicon = GetComponentWithPath(self.root, "GetMoney/tixian/bg/ico", ComponentTypeName.Image)

    self.AliPaysprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                            "store_ico_zhifubao")
    self.AliBDsprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                           "store_zi_yibangdingzfb")
    self.AliWBDsprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                            "store_zi_weibangdingzfb")

    self.UnionPaysprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                              "store_ico_yinlian")
    self.UnionBDsprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                             "store_zi_yibangdingyhk")
    self.UnionWBDsprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/lstore/public_lstore.atlas",
                              "store_zi_weibangdingyhk")

    self.BDobj =
        GetComponentWithPath(self.root, "GetMoney/tixian/bangding/yibangding", ComponentTypeName.Transform).gameObject
    self.BDImg = GetComponentWithPath(self.root, "GetMoney/tixian/bangding/yibangding/zfb", ComponentTypeName.Image)
    self.WBDobj =
        GetComponentWithPath(self.root, "GetMoney/tixian/bangding/weibangding", ComponentTypeName.Transform).gameObject
    self.WBDImg = GetComponentWithPath(self.root, "GetMoney/tixian/bangding/weibangding/zfb", ComponentTypeName.Image)
    self.recharge_shouxufei_tip = 
        GetComponentWithPath(self.root, "Recharge/chongzhi/internetbank/chongzhiBtn/tip", ComponentTypeName.Text) 
    self.getmoney_shouxufei_tip = 
        GetComponentWithPath(self.root, "GetMoney/tixian/tixianBtn/tip", ComponentTypeName.Text) 

    self.RechargeType =Game_Data.RechargeType.AliPay

    self.bdBtn = self.CachedComponents["bdBtn"]
    self.wbdBtn = self.CachedComponents["wbdBtn"]

    self.tixianBtn = self.CachedComponents["tixianBtn"]

    self.xitianinput = self.CachedComponents["xitianinput"]
    self.tixianallBtn = self.CachedComponents["tixianallBtn"]
    self.click_qudao_btn = QudaoType.ali --左边的页签哪个是 显示状态
    -- self:OnClickCoinGetMoney()
    self.exchangemin = "1000" --最小提现金额
    self.rechagemin = "1000" --最小充值金额

end

function LStoreView:RefreshToggle()
    func_mgr.DestroyChildren(self.tagBtnRoot)
    self.btnTags = {}

    if self.Bankresult == nil then
        return
    end

    local setting = nil
    local logtext = ""
    if self.RechargeToggle.isOn then
        setting = self.Bankresult.rechargeresult
        logtext = "充值记录"
    else
        setting = self.Bankresult.exchangeresult
        logtext = "提现记录"
    end

    if setting.enableVip == 1 then
        local item = {}
        item.toggle = GetComponentWithPath(ModuleCache.ComponentUtil.InstantiateLocal(self.tagToggleItem,
                                               self.tagBtnRoot), "", ComponentTypeName.Toggle)
        item.toggletxt = GetComponentWithPath(item.toggle.gameObject, "Text", ComponentTypeName.Text)
        item.toggletxt.text = "VIP专享"
        item.toggle.onValueChanged:AddListener(function(b)
            self:OnClick_VIP(b)
            self:ShowTextColor(item.toggle)
        end)
        item.toggle.gameObject:SetActive(true)
        table.insert(self.btnTags, item)
        self:ShowTextColor(item.toggle)
    end

    if setting.enableAli == 1 then
        local item = {}
        item.toggle = GetComponentWithPath(ModuleCache.ComponentUtil.InstantiateLocal(self.tagToggleItem,
                                               self.tagBtnRoot), "", ComponentTypeName.Toggle)
        item.toggletxt = GetComponentWithPath(item.toggle.gameObject, "Text", ComponentTypeName.Text)
        item.toggletxt.text = "支付宝"
        item.toggle.onValueChanged:AddListener(function(b)
            self:OnClick_Alipay(b)
            self:ShowTextColor(item.toggle)
        end)
        item.toggle.gameObject:SetActive(true)
        table.insert(self.btnTags, item)
        self:ShowTextColor(item.toggle)
    end

    if setting.enableBank == 1 then
        local item = {}
        item.toggle = GetComponentWithPath(ModuleCache.ComponentUtil.InstantiateLocal(self.tagToggleItem,
                                               self.tagBtnRoot), "", ComponentTypeName.Toggle)
        item.toggletxt = GetComponentWithPath(item.toggle.gameObject, "Text", ComponentTypeName.Text)
        item.toggletxt.text = "银行卡"
        item.toggle.onValueChanged:AddListener(function(b)
            self:OnClick_UnionPay(b)
            self:ShowTextColor(item.toggle)
        end)
        item.toggle.gameObject:SetActive(true)
        table.insert(self.btnTags, item)
        self:ShowTextColor(item.toggle)
    end

    local item = {}
    item.toggle = GetComponentWithPath(ModuleCache.ComponentUtil.InstantiateLocal(self.tagToggleItem, self.tagBtnRoot),
                      "", ComponentTypeName.Toggle)
    item.toggletxt = GetComponentWithPath(item.toggle.gameObject, "Text", ComponentTypeName.Text)
    item.toggletxt.text = logtext
    self.jilutext = item.toggletxt
    self.jilutoggle = item.toggle
    item.toggle.onValueChanged:AddListener(function(b)
        self:OnClick_Record(b)
        self:ShowTextColor(item.toggle)
    end)
    item.toggle.gameObject:SetActive(true)
    self:ShowTextColor(item.toggle)
    table.insert(self.btnTags, item)
    self.btnTags[1].toggle.isOn = true
end


function LStoreView:CheckComChange()
    local hall_module = ModuleCache.ModuleManager.get_module("public", "hall")
    self.LeagueData = hall_module.modelData.leagueManger.leagueList

    local obj =
        GetComponentWithPath(self.Panel[PanelType.GetMoney], "labs/lab_2", ComponentTypeName.Transform).gameObject
    obj:SetActive(false)

    if self.LeagueData == nil then
        return
    end
    for i = 1, #self.LeagueData do
        if self.LeagueData[i].role ~= 0 then
            obj:SetActive(true)
        end
    end

end

function LStoreView:InitEvents()
    -- 充值面板
    self.RechargeToggle.onValueChanged:AddListener(function(choose)
        self:RefreshRechargeAndGetMoneyToggle(choose)
    end)

    self.GetMoneyToggle.onValueChanged:AddListener(function(choose)
        self:RefreshRechargeAndGetMoneyToggle(choose)
    end)
end

function LStoreView:RefreshRechargeAndGetMoneyToggle(choose)
    if not choose then
        return
    end

    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    self.RechargeRoot.gameObject:SetActive(self.RechargeToggle.isOn)
    self.GetMoneyRoot.gameObject:SetActive(self.GetMoneyToggle.isOn)

    self:RefreshToggle()

    if self.RechargeToggle.isOn then
        if self.jilutoggle and self.jilutoggle.isOn then
            self:FreshChongzhi()
        end
    elseif self.GetMoneyToggle.isOn then
        if self.jilutoggle and self.jilutoggle.isOn then
            self:FreshTixian()
        end
    end
end


-- 设置金币数量
function LStoreView:SetMoney()
    -- 设置自己身上的金币和银行金币
    self.txtCurGoldText.text = self.moudle.bagGold
    self.txtCurBankGold.text = self.moudle.bankGold
    self.depositbagGoldText.text = self.moudle.bagGold
    self.depositbankGoldText.text = self.moudle.bankGold
    self.txtCommission.text = tostring(self.module.commission)
end

-- 清空快速充值的按钮
function LStoreView:ClearQuickRecharge()
    func_mgr.DestroyChildren(self.tranBtnsParent)
    func_mgr.DestroyChildren(self.tixiantranBtnsParent)
end

--VIP快速充值按钮
function LStoreView:GetQuickVIPRechargeData()
    func_mgr.DestroyChildren(self.vipitemroot.transform)
    
    local setting = self.Bankresult.rechargeresult
    local vipinfo = ModuleCache.Json.decode(setting.vipinfo)
    print("vipinfo="..tostring(vipinfo))
    -- 生成快速充值的按钮
    local nCount = #vipinfo
    print("nCount="..tostring(nCount))
    for i = 1, nCount do
        -- self.vipitemroot
        -- self.vipitemcopy
        local objItem = UnityEngine.GameObject.Instantiate(self.vipitemcopy)
        objItem.transform.parent = self.vipitemroot.transform
        objItem.transform.localPosition = UnityEngine.Vector3.zero
        objItem.transform.localRotation = UnityEngine.Quaternion.identity
        objItem.transform.localScale = UnityEngine.Vector3.one

        print("vipinfo[i].jurge="..vipinfo[i].jurge)
        local text = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "haoping", ComponentTypeName.Text)
        text.text = "单月好评："..tostring(vipinfo[i].jurge)

        local textname = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "tx/name", ComponentTypeName.Text)
        textname.text = tostring(vipinfo[i].name)

        local textstars = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "stars/point", ComponentTypeName.Text)
        textstars.text = tostring(vipinfo[i].star)

        local headImage = GetComponentWithPath(objItem, "tx/headSprite", ComponentTypeName.Image)
        local iconurl = BasicSettings.kf_url_imghome .. tostring(vipinfo[i].img)
        HelpFun.DownLoadAndSetImage(iconurl, headImage)

        -- 设置按钮方法
        local btn = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "GameBg", ComponentTypeName.Button)
        btn.onClick:AddListener(function( ... )
            local module = ModuleCache.ModuleManager.get_module("public", "hall")
            module:ShowCustomerService(vipinfo[i].id)
        end)
        objItem:SetActive(true)
    end
end

-- 生成快速充值的按钮
function LStoreView:GetQuickRechargeData()
    self:ClearQuickRecharge()
    if self.Bankresult == nil then
        return
    end

    -- 快速充值的数据
    local setting = nil
    local parent = self.tranBtnsParent
    local clickcallback = nil
    if self.RechargeToggle.isOn then
        setting = self.Bankresult.rechargeresult
        parent = self.tranBtnsParent
        clickcallback = function(objItem)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            self.txtFiledRecharge.text = objItem.gameObject.name
            self.module:ShowRechargeWeb()
        end
    else
        setting = self.Bankresult.exchangeresult
        parent = self.tixiantranBtnsParent
        clickcallback = function(objItem)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            self.xitianinput.text = objItem.gameObject.name
        end
    end

    if self.RechargeToggle.isOn  and  self.RechargeType == Game_Data.RechargeType.VIP then
        return self:GetQuickVIPRechargeData()
    end

    local quickrechargedata = nil
    if self.click_qudao_btn == QudaoType.ali then
        quickrechargedata = setting.alipayvalue
    else
        quickrechargedata = setting.cardvalue
    end

    local shouxufei_tip = nil
    local shouxufei = 0
    if self.RechargeToggle.isOn then
        if self.click_qudao_btn == QudaoType.ali then
            shouxufei = setting.alipayservicecharge
        else
            shouxufei = setting.bankservicecharge
        end
        shouxufei_tip = self.recharge_shouxufei_tip
    else
        shouxufei = setting.exchangeservicecharge
        shouxufei_tip = self.getmoney_shouxufei_tip
    end
    shouxufei_tip.text = "手续费"..tostring(shouxufei/10).."%"

    local quickContent = stringutil.split(quickrechargedata, ',')
    if self.RechargeToggle.isOn then
        self.rechagemin = quickContent[1]
    else
        self.exchangemin = quickContent[1]
    end
    -- 生成快速充值的按钮
    local nCount = #quickContent
    for i = 1, nCount do
        local objItem = UnityEngine.GameObject.Instantiate(self.objQuickRechargeBtnTemp)
        objItem.transform.parent = parent
        objItem.transform.localPosition = UnityEngine.Vector3.zero
        objItem.transform.localRotation = UnityEngine.Quaternion.identity
        objItem.transform.localScale = UnityEngine.Vector3.one
        local text = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "Text", ComponentTypeName.Text)
        text.text = quickContent[i]
        -- 设置按钮方法
        objItem.gameObject.name = tostring(quickContent[i])
        local btn = ModuleCache.ComponentUtil.GetComponentWithPath(objItem, "", ComponentTypeName.Button)
        btn.onClick:AddListener(function( ... )
            clickcallback(objItem)
        end)
        objItem:SetActive(true)
    end
end

-- 显示某个Tag按钮
function LStoreView:ShowTag(index)
    for i = 1, #self.btnTags do
        local light = GetComponentWithPath(self.btnTags[i].gameObject, "icon", ComponentTypeName.Transform).gameObject
        local txt = GetComponentWithPath(self.btnTags[i].gameObject, "Text", ComponentTypeName.Text)
        light:SetActive(i == index)
        if i == index then
            txt.color = UnityEngine.Color(95 / 255, 7 / 255, 7 / 255)
        else
            txt.color = UnityEngine.Color.white
        end
    end
end

-- 显示某个Tag按钮
function LStoreView:ShowTextColor(toggle)
    local txt = GetComponentWithPath(toggle.gameObject, "Text", ComponentTypeName.Text)
    if toggle.isOn then
        txt.color = UnityEngine.Color(95 / 255, 7 / 255, 7 / 255)
    else
        txt.color = UnityEngine.Color.white
    end
end


function LStoreView:ShowPanel( panelTypes )
    for k,v in pairs(self.Panel) do
        local isshow = false
        for _,panelType in pairs(panelTypes) do
            if k == panelType then
                isshow = true
            end
        end
        if isshow then
            v.gameObject:SetActive(true)
        else
            v.gameObject:SetActive(false)
        end
    end
end

-- 点击支付宝按钮
function LStoreView:OnClick_Alipay(b)

    if not b then
        return
    end
    
    -- 显示充值和提现的面板
    self:ShowPanel({PanelType.Recharge, PanelType.GetMoney})
    self.RechargeType = Game_Data.RechargeType.AliPay
    self.rechargeicon.sprite = self.AliPaysprite
    self.tixianicon.sprite = self.AliPaysprite
    self.BDImg.sprite = self.AliBDsprite
    self.WBDImg.sprite = self.AliWBDsprite
    self.BDobj:SetActive(Game_Data.BindAli ~= nil and Game_Data.BindAli.realname ~= "")
    self.WBDobj:SetActive(Game_Data.BindAli == nil or Game_Data.BindAli.realname == "")

    Util.GetRestResult("user.alipayinfo", nil, "", "", function(ret)
        local BankListInfo = ModuleCache.Json.decode(ret)

        if BankListInfo.error_info == nil then
            Game_Data.BindAli = BankListInfo
        else
            Game_Data.BindAli = nil
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankListInfo.error_info.message)
        end
        self.BDobj:SetActive(Game_Data.BindAli ~= nil and Game_Data.BindAli.realname ~= "")
        self.WBDobj:SetActive(Game_Data.BindAli == nil or Game_Data.BindAli.realname == "")
    end)

    self.click_qudao_btn = QudaoType.ali
    self:GetQuickRechargeData()
end

-- 点击银行卡按钮
function LStoreView:OnClick_UnionPay(b)

    if not b then
        return
    end

    
    -- 显示充值和提现的面板
    self:ShowPanel({PanelType.Recharge, PanelType.GetMoney})
    self.RechargeType = Game_Data.RechargeType.UnionPay
    self.rechargeicon.sprite = self.UnionPaysprite
    self.tixianicon.sprite = self.UnionPaysprite
    self.BDImg.sprite = self.UnionBDsprite
    self.WBDImg.sprite = self.UnionWBDsprite

    self.BDobj:SetActive(Game_Data.BindBank ~= nil and Game_Data.BindBank.realname ~= "")
    self.WBDobj:SetActive(Game_Data.BindBank == nil or Game_Data.BindBank.realname == "")

    Util.GetRestResult("user.bankinfo", nil, "", "", function(ret)
        local BankListInfo = ModuleCache.Json.decode(ret)

        if BankListInfo.error_info == nil then
            Game_Data.BindBank = BankListInfo
        else
            Game_Data.BindBank = nil
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(BankListInfo.error_info.message)
        end
        self.BDobj:SetActive(Game_Data.BindBank ~= nil and Game_Data.BindBank.realname ~= "")
        self.WBDobj:SetActive(Game_Data.BindBank == nil or Game_Data.BindBank.realname == "")
    end)

    self.click_qudao_btn = QudaoType.bank
    self:GetQuickRechargeData()
end

function LStoreView:OnClick_VIP( b )
    if not b then
        return
    end

    -- 显示VIP的面板
    self:ShowPanel({PanelType.VIP})

    self.RechargeType = Game_Data.RechargeType.VIP

    self.click_qudao_btn = QudaoType.bank
    self:GetQuickRechargeData()
end

-- 点击记录按钮
function LStoreView:OnClick_Record(b)
    if not b then
        return
    end

    self:ShowPanel({PanelType.RechargeRecord, PanelType.GetMoneyRecord})

    if self.RechargeToggle.isOn then
        self:FreshChongzhi()
    elseif self.GetMoneyToggle.isOn then
        self:FreshTixian()
    end
end

function LStoreView:RefreshBankBind()

    if self.RechargeType == Game_Data.RechargeType.AliPay then
        self.BDobj:SetActive(Game_Data.BindAli ~= nil and Game_Data.BindAli.realname ~= "")
        self.WBDobj:SetActive(Game_Data.BindAli == nil or Game_Data.BindAli.realname == "")
    elseif self.RechargeType == Game_Data.RechargeType.UnionPay then
        self.BDobj:SetActive(Game_Data.BindBank ~= nil and Game_Data.BindBank.realname ~= "")
        self.WBDobj:SetActive(Game_Data.BindBank == nil or Game_Data.BindBank.realname == "")
    end
end

------------------------------------------------------
-----------------充值记录-Start------------------------
------------------------------------------------------
function LStoreView:ShowChongzhilogitem(index,item)
    local data = self.Chongzhilogdatalist[index + 1]
    if data then
        if item then
            item.name = tostring(index + 1)

            local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
            timeText.text = data.applydate

            local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
            idText.text = data.orderid

            -- ModuleCache.Coroutine.StartCoroutine(
            --     function( ... )
                    -- ModuleCache.Coroutine.WaitForSeconds(0.1)
                    -- local line = GetComponentWithPath(item, "id/line", ComponentTypeName.RectTransform)
                    -- local linew = idText.preferredWidth
                    -- line.sizeDelta = Vector2.New(linew, line.sizeDelta.y)
            --     end
            -- )
            

            local typeText = GetComponentWithPath(item, "type", ComponentTypeName.Text)
            typeText.text = data.payment

            local moneyText = GetComponentWithPath(item, "money", ComponentTypeName.Text)
            moneyText.text = data.price .. "元"

            local stateText = GetComponentWithPath(item, "state", ComponentTypeName.Text)
            local statestr = "未知"
            if data.paystatus == 0 then
                statestr = "充值中"
            elseif data.paystatus == 1 then
                statestr = "已到账"
            end
            stateText.text = statestr

            ModuleCache.ComponentManager.SafeSetActive(item, true)
        end
    else
        ModuleCache.ComponentManager.SafeSetActive(item, false)
    end
end

function LStoreView:Chongzhilogdata_Get(data)
    local oldcount=#self.Chongzhilogdatalist

    for i = 1, #data.list do
        self.Chongzhilogdatalist[(data.pageno - 1) * PB_Static_Data.ChongzhilogMaxCount + i] = data.list[i]
    end

    if oldcount==0  then
        self.ChongzhilogLoopRect:SetAmount(#self.Chongzhilogdatalist)
    else  
        self.ChongzhilogLoopRect:AddCount(#self.Chongzhilogdatalist-oldcount) 

    end
end

function LStoreView:ShowTixianlogitem(index,item)
    -- print("LStoreView:ShowTixianlogitem index="..tostring(index))
    local data = self.Tixianlogdatalist[index + 1]
    if data then
        if item then
            item.name = tostring(index + 1)

            local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
            timeText.text = data.time

            local amountText = GetComponentWithPath(item, "amount", ComponentTypeName.Text)
            amountText.text = data.value

            local idText = GetComponentWithPath(item, "more", ComponentTypeName.Text)
            idText.text = data.orderid

            -- ModuleCache.Coroutine.StartCoroutine(
            --     function( ... )
            --         ModuleCache.Coroutine.WaitForSeconds(0.1)
                    -- local line = GetComponentWithPath(item, "more/line", ComponentTypeName.RectTransform)
                    -- local linew = idText.preferredWidth
                    -- line.sizeDelta = Vector2.New(linew, line.sizeDelta.y)
            --     end
            -- )

            local typeText = GetComponentWithPath(item, "type", ComponentTypeName.Text)
            if data.changetype == 0 then
                typeText.text = "金币提取"
            elseif data.changetype == 1 then
                typeText.text = "佣金提取"
            end

            local stateText = GetComponentWithPath(item, "state", ComponentTypeName.Text)
            stateText.text = data.status

            ModuleCache.ComponentManager.SafeSetActive(item, true)
        else
            -- print("LStoreView:ShowTixianlogitem item is nil=")
        end
    else
        -- print("LStoreView:ShowTixianlogitem data is nil=")
        ModuleCache.ComponentManager.SafeSetActive(item, false)
    end
end

function LStoreView:Tixianlogdata_Get(data)

    local oldcount=#self.Tixianlogdatalist

    for i = 1, #data.list do
        self.Tixianlogdatalist[(data.page - 1) * PB_Static_Data.ChongzhilogMaxCount + i] = data.list[i]
    end

    -- print("#self.Tixianlogdatalist="..tostring(#self.Tixianlogdatalist)..",oldcount="..tostring(oldcount))
    if oldcount==0  then
        self.TixianlogLoopRect:SetAmount(#self.Tixianlogdatalist)
    else  
        self.TixianlogLoopRect:AddCount(#self.Tixianlogdatalist-oldcount) 

    end
end

function LStoreView:FreshChongzhi( ... )
    self.module.chongzhilogpage = 1

    self.Chongzhilogdatalist = {}
    
    self.ChongzhilogLoopRect:SetAmount(0)

    if self.RechargeToggle.isOn then
        self.ChongzhilogLoopRect.enabled=true
        self.module:Chongzhilogdata_Request(self.module.chongzhilogpage)
    end
end


------------------------------------------------------
-----------------充值记录-End--------------------------
------------------------------------------------------

------------------------------------------------------
-----------------提现-Start---------------------------
------------------------------------------------------

-- 点击金币提现
function LStoreView:OnClickCoinGetMoney()
    local objLightCoin1 =
        GetComponentWithPath(self.root, "GetMoney/tixian/labs/lab_1/icon", ComponentTypeName.Transform).gameObject
    local objLightCoin2 =
        GetComponentWithPath(self.root, "GetMoney/tixian/labs/lab_2/icon", ComponentTypeName.Transform).gameObject
    objLightCoin1:SetActive(true)
    objLightCoin2:SetActive(false)

    local objSumCoin = GetComponentWithPath(self.root, "GetMoney/tixian/Sum", ComponentTypeName.Transform).gameObject
    local objSumCom =
        GetComponentWithPath(self.root, "GetMoney/tixian/SumYongJin", ComponentTypeName.Transform).gameObject
    objSumCoin:SetActive(true)
    objSumCom:SetActive(false)
    self.TixianType = TixianType.jibi
    self.xitianinput.text = ""
end

-- 点击佣金提现
function LStoreView:OnClickComGetMoney()
    local objLightCoin1 =
        GetComponentWithPath(self.root, "GetMoney/tixian/labs/lab_1/icon", ComponentTypeName.Transform).gameObject
    local objLightCoin2 =
        GetComponentWithPath(self.root, "GetMoney/tixian/labs/lab_2/icon", ComponentTypeName.Transform).gameObject
    objLightCoin1:SetActive(false)
    objLightCoin2:SetActive(true)

    local objSumCoin = GetComponentWithPath(self.root, "GetMoney/tixian/Sum", ComponentTypeName.Transform).gameObject
    local objSumCom =
        GetComponentWithPath(self.root, "GetMoney/tixian/SumYongJin", ComponentTypeName.Transform).gameObject
    objSumCoin:SetActive(false)
    objSumCom:SetActive(true)
    self.TixianType = TixianType.yongjin
    self.xitianinput.text = ""

end

-- 点击兑换金币
function LStoreView:OnClickChangeCoin()
    local data = {}
    data.commission = self.module.commission
    ModuleCache.ModuleManager.show_module("public", "comchangecoin", data)
end

function LStoreView:OnClickAlltixian()

    if self.TixianType == TixianType.jibi then

        local num = math.floor(self.moudle.bagGold / 10)
        self.xitianinput.text = tostring(num)

    elseif self.TixianType == TixianType.yongjin then
        local num = math.floor(self.module.commission / 10)
        self.xitianinput.text = tostring(num)
    end

end


function LStoreView:Tixian()

    local module = ModuleCache.ModuleManager.get_module("public", "hall")
    if module.userInfo.mobile == nil or module.userInfo.mobile == "" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
            "亲~绑定手机更安全喔~请您先关联手机", function()
                ModuleCache.ModuleManager.show_module("public", "tiephone")
            end)
        return
    end

    local tixianmodel = 0
    if self.RechargeType == Game_Data.RechargeType.AliPay then
        if Game_Data.BindAli == nil or Game_Data.BindAli.realname == "" then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先绑定支付宝")
            return
        end
        tixianmodel = 1
    elseif self.RechargeType == Game_Data.RechargeType.UnionPay then
        if Game_Data.BindBank == nil or Game_Data.BindBank.realname == "" then
            ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请先绑定银行卡")
            return
        end
        tixianmodel = 0
    end

    if stringutil.IsNullOrEmpty(self.xitianinput.text) then
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips("请输入提现金额")
        return
    end

    local num = tonumber(self.xitianinput.text)

    local min = tonumber(self.exchangemin)
    if num < min then
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(
            "提现金额不能低于" .. self.exchangemin .. "元")
        return
    end

    local url = ""
    if self.TixianType == TixianType.jibi then
        url = "yb.extract"
    elseif self.TixianType == TixianType.yongjin then
        url = "yb.extract/commission"
    end

    local urlParams = string.format("value=%s&type=%s", self.xitianinput.text, tixianmodel)
    Util.PostRestResult(url, urlParams, 3000, function(ret)
        local extractinfo = ModuleCache.Json.decode(ret)

        if extractinfo.error_info == nil then
            self.moudle:GetBankInfo()
            -- UnityLogError("BankInfo：" .. tostring(ret))
            self.xitianinput.text = ""
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(extractinfo.message, nil)

            -- self:FreshTixian()
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(extractinfo.error_info.message)
        end
    end)

end

function LStoreView:FreshTixian( ... )

    self.module.tixianlogpage = 1

    self.Tixianlogdatalist = {}
   
    self.TixianlogLoopRect:SetAmount(0)

    if self.GetMoneyToggle.isOn then

        self.TixianlogLoopRect.enabled=true

        self.module:Tixianlogdata_Request(self.module.tixianlogpage)
        
    end
end

------------------------------------------------------
-----------------提现-End-----------------------------
------------------------------------------------------

function LStoreView:IsKefu( obj )
    if obj == self.btnCustomerService or obj == self.btnCustomerService1 then
        return true
    end
    return false
end


return LStoreView
