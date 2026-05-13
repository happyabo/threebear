--[[吃碰杠的控制台]]


local ModuleCache = ModuleCache
local GameObject = UnityEngine.GameObject
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameSDKInterface = ModuleCache.GameSDKInterface
local ComponentUtil = ModuleCache.ComponentUtil
local class = require("lib.middleclass")
local OperatControl = class('OperatControl')
local Manager = require("package.public.module.function_manager")
local TableCard = require("package.majiang.module.tablebase.tablebase_card")
local card_altlas = "majiang/module/table/majiang_tablemahjong1.atlas"

function OperatControl:Init(objRoot)
    self.root = objRoot
    self.btnGuo = GetComponentWithPath(self.root, "controlList/guo/Image", ComponentTypeName.Button)
    self.btnHu = GetComponentWithPath(self.root, "controlList/hu/Image", ComponentTypeName.Button)
    self.btnTianHu = GetComponentWithPath(self.root, "controlList/tianhu/Image", ComponentTypeName.Button)
    self.btnGang = GetComponentWithPath(self.root, "controlList/gang/Image", ComponentTypeName.Button)
    self.btnPeng = GetComponentWithPath(self.root, "controlList/peng/Image", ComponentTypeName.Button)
    self.btnChi = GetComponentWithPath(self.root, "controlList/chi/Image", ComponentTypeName.Button)
    self.panleGang = GetComponentWithPath(self.root, "controlList/gang/Panel", ComponentTypeName.Transform).gameObject      --杠面板
    self.panleChi = GetComponentWithPath(self.root, "controlList/chi/Panel", ComponentTypeName.Transform).gameObject        --吃面板
    self.objChiArr = GetComponentWithPath(self.root, "controlList/chi/tag", ComponentTypeName.Transform).gameObject        --吃多重的标记
    self.objGangArr = GetComponentWithPath(self.root, "controlList/gang/tag", ComponentTypeName.Transform).gameObject        --杠多重的标记

    --吃的选项
    self.ChiSelect = {}
    for i=1, 3 do
        self.ChiSelect[i] = {}
        self.ChiSelect[i].root = GetComponentWithPath(self.panleChi, "List/" .. i, ComponentTypeName.Transform).gameObject
        self.ChiSelect[i].cards = {}
        self.ChiSelect[i].button = GetComponentWithPath(self.ChiSelect[i].root, "" , ComponentTypeName.Button)
        for n=1, 3 do
            self.ChiSelect[i].cards[n] = TableCard:new()
            local objCard = GetComponentWithPath(self.ChiSelect[i].root, tostring(n), ComponentTypeName.Transform).gameObject
            self.ChiSelect[i].cards[n]:Init(objCard, 0)
        end
    end

    --杠的选项
    self.GangSelect = {}
    for i=1, 4 do
        self.GangSelect[i] = {}
        self.GangSelect[i].root = GetComponentWithPath(self.panleGang, "List/" .. i, ComponentTypeName.Transform).gameObject
        self.GangSelect[i].button = GetComponentWithPath(self.GangSelect[i].root, "" , ComponentTypeName.Button)
        self.GangSelect[i].card = TableCard:new()
        local objCard = GetComponentWithPath(self.GangSelect[i].root, "card", ComponentTypeName.Transform).gameObject
        self.GangSelect[i].card:Init(objCard, 0)
    end

    self:BindEvent()
end

--点击事件
function OperatControl:BindEvent()

    --过事件
    self.btnGuo.onClick:RemoveAllListeners()
    self.btnGuo.onClick:AddListener(function()
        self:SendData("Pass", "")
    end)

    --胡
    self.btnHu.onClick:RemoveAllListeners()
    self.btnHu.onClick:AddListener(function()
        self:SendData("Hu", "")
    end)

    --天胡
    self.btnTianHu.onClick:RemoveAllListeners()
    self.btnTianHu.onClick:AddListener(function()
        self:SendData("Hu", "")
    end)

    --杠
    self.btnGang.onClick:RemoveAllListeners()
    self.btnGang.onClick:AddListener(function()
        if #self.gangParams > 1 then --不止一个
            self.panleGang:SetActive(true)
        else
            self:SendData("Bar", self.gangParams[1])
        end
    end)
    --杠的四个选项
    for i=1, 4 do
        self.GangSelect[i].button.onClick:RemoveAllListeners()
        self.GangSelect[i].button.onClick:AddListener(function()
            self:SendData("Bar", self.gangParams[i])
        end)
    end

    --碰
    self.btnPeng.onClick:RemoveAllListeners()
    self.btnPeng.onClick:AddListener(function()
        self:SendData("Touch", self.data.touchParams)
    end)

    --吃
    self.btnChi.onClick:RemoveAllListeners()
    self.btnChi.onClick:AddListener(function()
        if #self.eatParams > 1 then --不止一个
            self.panleChi:SetActive(true)
        else
            self:SendData("Eat", self.eatParams[1])
        end
    end)
    --吃的三个选项
    for i=1, 3 do
        self.ChiSelect[i].button.onClick:RemoveAllListeners()
        self.ChiSelect[i].button.onClick:AddListener(function()
            self:SendData("Eat", self.eatParams[i])
        end)
    end
end

--显示界面
function OperatControl:ShowInfo(data)
    self.data = data
    --是否显示界面
    local bShow = data.bar or data.eat or data.hu or data.startHu or data.touch or data.pass
    if bShow ~= true then
        self:Show(false)
        return
    end
    --显示按钮
    self.btnGuo.transform.parent.gameObject:SetActive(data.pass)
    self.btnHu.transform.parent.gameObject:SetActive(data.hu)
    self.btnTianHu.transform.parent.gameObject:SetActive(data.startHu)
    self.btnGang.transform.parent.gameObject:SetActive(data.bar)
    self.btnPeng.transform.parent.gameObject:SetActive(data.touch)
    self.btnChi.transform.parent.gameObject:SetActive(data.eat)
    self:Show(true)

    --吃的面板
    self.eatParams = {}
    self.panleChi:SetActive(false)
    self.objChiArr:SetActive(false)   --箭头
    if data.eat then
        self.eatParams = string.split(data.eatParams, "|")
        self.objChiArr:SetActive(#self.eatParams > 1)   --箭头
        local nCount = #self.eatParams
        for i=1, 3 do
            if i <= nCount then
                --设置牌的值
                local params = string.split(self.eatParams[i], ",")
                self.ChiSelect[i].cards[1]:SetData(params[1])
                self.ChiSelect[i].cards[2]:SetData(data.lastPlayCard)
                self.ChiSelect[i].cards[3]:SetData(params[2])
                self.ChiSelect[i].root:SetActive(true)
            else
                self.ChiSelect[i].root:SetActive(false)
            end
        end
    end

    --杠的面板
    self.gangParams = {}
    self.panleGang:SetActive(false)
    self.objGangArr:SetActive(false)
    if data.bar then
        self.gangParams = string.split(data.barParams, "|")
        self.objGangArr:SetActive(#self.gangParams > 1)   --箭头
        local nCount = #self.gangParams
        for i=1, 4 do
            if i <= nCount then
                --设置牌的值
                local params = string.split(self.gangParams[i], ",")
                self.GangSelect[i].card:SetData(params[1])
                self.GangSelect[i].root:SetActive(true)
            else
                self.GangSelect[i].root:SetActive(false)
            end
        end
    end

end

--显示
function OperatControl:Show(bShow)
    self.root:SetActive(bShow)
end

--发送操作事件
function OperatControl:SendData(opt, prams)
    local msg = {}
    msg.opt = opt
    msg.status = false
    msg.prams = prams
    CardMessageManager.SendMessage(2152, msg)
    self:Show(false)
end

return OperatControl