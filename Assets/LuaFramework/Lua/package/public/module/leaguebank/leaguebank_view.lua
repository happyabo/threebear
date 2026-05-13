local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')
local stringutil = require('util.string_util')

local LeagueBankView = Class('LeagueBankView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguebank/public_leaguebank.atlas"

function LeagueBankView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguebank/public_leaguebank.prefab", "Public_LeagueBank", 1)

    self.closeButton = GetComponentWithPath(self.root, "hall_top/hall_top/closeBtn", ComponentTypeName.Transform).gameObject
    
    
    self.ToggleItemList = {}
    self.Item = GetComponentWithPath(self.root, "left/left/Item", ComponentTypeName.Toggle)
    self.ToggleItemParent =  GetComponentWithPath(self.root, "left/left/List/V/C", ComponentTypeName.Transform).gameObject
    self.ToggleItemScrollRect = GetComponentWithPath(self.root, "left/left/List", ComponentTypeName.ScrollRect)
    ModuleCache.ComponentUtil.SafeSetActive(self.Item.gameObject, false)

    self.panelViewList = {}
    self.panelViewList[1] = GetComponentWithPath(self.root, "cunqukuan", ComponentTypeName.Transform).gameObject
    self.panelViewList[2] = GetComponentWithPath(self.root, "jilu", ComponentTypeName.Transform).gameObject
    self.panelViewList[3] = GetComponentWithPath(self.root, "xiugaimima", ComponentTypeName.Transform).gameObject
    self.panelViewList[4] = GetComponentWithPath(self.root, "zengsong", ComponentTypeName.Transform).gameObject
    
    self.goldText = GetComponentWithPath(self.root, "hall_top/hall_top/gold/value", ComponentTypeName.Text)
    self.depositButton = GetComponentWithPath(self.root, "cunqukuan/cunru/cunruBtn", ComponentTypeName.Transform).gameObject
    self.fetchbankButton = GetComponentWithPath(self.root, "cunqukuan/quchu/quchuBtn", ComponentTypeName.Transform).gameObject
    self.depositText = GetComponentWithPath(self.root, "cunqukuan/cunru/Text", ComponentTypeName.Text)
    self.fetchbankText = GetComponentWithPath(self.root, "cunqukuan/quchu/Text", ComponentTypeName.Text)
    

    self.zengsongBtn = GetComponentWithPath(self.root, "zengsong/zengsongBtn", ComponentTypeName.Transform).gameObject
    
    self:initToggleGroud()


    self.oldpassInput = GetComponentWithPath(self.root, "xiugaimima/oldcode/InputField_account", ComponentTypeName.InputField)
    self.newpassInput = GetComponentWithPath(self.root, "xiugaimima/newcode/InputField_account", ComponentTypeName.InputField)
    self.snewpassInput = GetComponentWithPath(self.root, "xiugaimima/snewcode/InputField_account", ComponentTypeName.InputField)
    self.surePassButton = GetComponentWithPath(self.root, "xiugaimima/sureBtn", ComponentTypeName.Transform).gameObject
    self.fcodeBtn = GetComponentWithPath(self.root, "xiugaimima/fcodeBtn", ComponentTypeName.Transform).gameObject

    self.bankrecordList = {}
    self.bankrecordItme = GetComponentWithPath(self.root, "jilu/Item", ComponentTypeName.Transform).gameObject
    --self.bankrecordParent =  GetComponentWithPath(self.root, "jilu/List/S/Content", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "jilu/List", ComponentTypeName.LoopScrollerController)
    self.iconObj = self.CachedComponents["icon"]

    self.zsrecordList = {}
    self.zsrecordItme = GetComponentWithPath(self.root, "zengsong/Item", ComponentTypeName.Transform).gameObject
    --self.zsrecordParent =  GetComponentWithPath(self.root, "zengsong/List/S/Content", ComponentTypeName.Transform).gameObject
    self.zsLoopVerticalScrollRect = GetComponentWithPath(self.root, "zengsong/List", ComponentTypeName.LoopScrollerController)
    self.zsiconObj = GetComponentWithPath(self.root, "zengsong/icon", ComponentTypeName.Transform).gameObject
    self.zs_baggold = GetComponentWithPath(self.root, "zengsong/baggold/text", ComponentTypeName.Text)
    self.zs_bankgold = GetComponentWithPath(self.root, "zengsong/bankgold/text", ComponentTypeName.Text)

    self.goldButton = GetComponentWithPath(self.root, "hall_top/hall_top/gold/bk", ComponentTypeName.Transform).gameObject

    if ScreenAdaptat.OpenTag then
        local left = GetComponentWithPath(self.root, "left", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(left, 0.955)
        local hall_top = GetComponentWithPath(self.root, "hall_top/hall_top", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(hall_top)
    end

end

function LeagueBankView:ShowPlayerInfo(userInfo)
    self.goldText.text = Util.filterPlayerGoldNumWan(tonumber(userInfo.goldyb)) 
    self.depositText.text = stringutil.thousands(tonumber(userInfo.goldyb)).."金币"
    self.fetchbankText.text = ""

    self.zs_baggold.text = stringutil.thousands(tonumber(userInfo.goldyb))
    self.zs_bankgold.text = ""
end


function LeagueBankView:initToggleGroud()
    
    local selected = "bank_selected_"
    local notselected = "bank_notselected_"

    for i=1,4 do
        local item = ModuleCache.ComponentUtil.InstantiateLocal(self.Item.gameObject, self.ToggleItemParent)
        if item then
            item.name = tostring(i)
            self.ToggleItemList[i] =  ModuleCache.ComponentManager.GetComponent(item,ComponentTypeName.Toggle)
            local Background = GetComponentWithPath(item, "Background", ComponentTypeName.Image)
            Background.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, notselected..i)
            local Checkmark = GetComponentWithPath(item, "Background/Checkmark", ComponentTypeName.Image)
            Checkmark.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, selected..i)
            local itemToggle =  ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Toggle)
            if i == 1 then
                itemToggle.isOn = true
                self:ShowListPanel(i)
            else
                itemToggle.isOn = false
            end
            ModuleCache.ComponentManager.SafeSetActive(item.gameObject, true)
        end
    end
    
end

function LeagueBankView:ShowListPanel(index)
    for i=1,#self.panelViewList do
        if i == index then
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], true)
        else
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], false)
        end
    end
end


function LeagueBankView:RestPassInput()
    self.oldpassInput.text = ""
    self.newpassInput.text = ""
    self.snewpassInput.text = ""
end

function LeagueBankView:ShowBankItemInfo(obj,List,index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.bankrecordList[index] = item
        self:ShowItemInfo(item, List, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeagueBankView:ShowItemInfo(item, list, index)
    if list == nil then
        return nil
    end
    local color_qc = Color.New(128.0 / 255, 34.0 / 255, 34.0 / 255) --red 802222
    local color_cr = Color.New(0.0 / 255, 86.0 / 255, 01.0 / 255) --green 005601
    local color_now = color_qc
    local num = tonumber(list.changevalue)
    if num > 0 then
        --"存入银行"
        color_now = color_cr
    end

    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = list.addtime
    timeText.color = color_now

    local moreText = GetComponentWithPath(item, "more", ComponentTypeName.Text)
    if num > 0 then
        moreText.text = "存入银行" .. num .. "金币"
    else
        moreText.text = "取出银行" .. num .. "金币"
    end
    moreText.color = color_now

    local laveText = GetComponentWithPath(item, "lave", ComponentTypeName.Text)
    laveText.text =  tonumber(list.remain) .. "金币"
    laveText.color = color_now

end

function LeagueBankView:ShowGold(bag, bank)
    self.goldText.text =  Util.filterPlayerGoldNumWan(tonumber(bag)) 
    self.depositText.text = stringutil.thousands(tonumber(bag)).."金币"
    self.fetchbankText.text = stringutil.thousands(tonumber(bank)).."金币"

    self.zs_baggold.text = stringutil.thousands(tonumber(bag))
    self.zs_bankgold.text = stringutil.thousands(tonumber(bank))
end

function LeagueBankView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end


function LeagueBankView:ShowZSItemInfo(item, list, index)
    

    local color_zs = Color.New(128.0 / 255, 34.0 / 255, 34.0 / 255) --red 802222
    local color_hz = Color.New(0.0 / 255, 86.0 / 255, 01.0 / 255) --green 005601
    local color_now = color_zs
    local num = tonumber(list.changescore)
    if num > 0 then
        --"获赠"
        color_now = color_hz
    end

    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = list.changetime
    timeText.color = color_now

    local caozuoText = GetComponentWithPath(item, "caozuo", ComponentTypeName.Text)
    if num > 0 then
        caozuoText.text = "获赠"
    else
        caozuoText.text = "赠送"
    end
    caozuoText.color = color_now

    local comment = list.comment
    local commentarr = stringutil.split( comment, ',' )
    local id = "0"
    local nickname = ""
    if #commentarr > 0 then
        id = commentarr[1]
        nickname = string.sub(comment,string.len(id) + 2,string.len(comment))
    end

    local idtext = GetComponentWithPath(item, "id", ComponentTypeName.Text)
    idtext.text = "ID:"..tostring(id)
    idtext.color = color_now
    local nametext = GetComponentWithPath(item, "name", ComponentTypeName.Text)
    nametext.text = nickname
    nametext.color = color_now
    
    local laveText = GetComponentWithPath(item, "lave", ComponentTypeName.Text)
    laveText.text =  stringutil.formatnumberthousands(num).. "金币"
    laveText.color = color_now
end

function LeagueBankView:ShowZSRecordInfo(obj,List,index)
    local item = obj
    if item then
        item.name = tostring(index)
        self.zsrecordList[index] = item
        self:ShowZSItemInfo(item, List, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeagueBankView:ZSIconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.zsiconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.zsLoopVerticalScrollRect.gameObject,not state)
end


return LeagueBankView
