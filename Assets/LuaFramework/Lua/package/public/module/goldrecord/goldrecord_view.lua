local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local goldrecord_view = class("goldrecord_view", View)
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local PB_Static_Data = require('package.public.model.pb_static_data')

function goldrecord_view:initialize(...)
    View.initialize(self, "public/module/goldrecord/public_goldrecord.prefab", "Public_GoldRecord", 0)
    self.closeBtn = self.CachedComponents["closeBtn"]
    self.bgobj = self.CachedComponents["bgobj"]
    self.LeagueDropdown = self.CachedComponents["LeagueDropdown"]
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List/S/Content", "UGUIWrapContent")
    self.playercopy = self.CachedComponents["playercopy"]
    self.playerroot = self.CachedComponents["playerroot"]
    self.yongjinyuetxt = self.CachedComponents["yjye"]
    self.zongjushutxt = self.CachedComponents["zongjushu"]
    self.zongxiaohaotxt = self.CachedComponents["zongxiaohao"]
    self.zongyongjintxt = self.CachedComponents["zongyj"]
    self.dianshutxt = self.CachedComponents["dianshu"]
    self.nullobj = self.CachedComponents["nullobj"]
end

function goldrecord_view:initLeagueDropdown(LeagueList)
    self.LeagueDropdown.options:Clear()

    self.chooselmlist = LeagueList
    local default = 1
    for i = 1, #LeagueList do
        local optionData = UnityEngine.UI.Dropdown.OptionData(LeagueList[i].name)
        self.LeagueDropdown.options:Add(optionData)
    end

    self.LeagueDropdown.captionText.text = LeagueList[1].name
    self.LeagueDropdown.value = 0


    self.chooselm=LeagueList[1]
    self.ChooseLeagueID = LeagueList[1].leagueid
    self.lmname = LeagueList[1].name


end

function goldrecord_view:LeagueTotalCommissionListS2C_Get(data)

    local oldcount=#self.playerlist
    if data then
        local totalCommissionRemain = math.floor((data.TotalCommissionRemain * 100)+0.5)*0.01   
        self.yongjinyuetxt.text = stringutil.change(totalCommissionRemain)
        self.zongjushutxt.text = data.TotalGameNum .. "j"
        self.zongxiaohaotxt.text = stringutil.change(data.TotalConsume)
        self.zongyongjintxt.text =  stringutil.change(data.TotalCommision)
        self.dianshutxt.text=self.chooselm.point .."%"
    end
    for i = 1, #data.item do
        self.playerlist[((data.start - 1) * PB_Static_Data.LeagueTotalCommissionPageMaxCount + 1) + i - 1] =
            data.item[i]
    end
    if oldcount==0  then
        self.LoopVerticalScrollRect:SetAmount(#self.playerlist)
    else  
        self.LoopVerticalScrollRect:AddCount(#self.playerlist-oldcount) 

    end

end

function goldrecord_view:ShowLeagueTotalCommissionPlayer(index,item)
    local data = self.playerlist[index + 1]
    if data then
        if item then
            item.name = tostring(index + 1)

            local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
            nameText.text = data.name

            local idText = GetComponentWithPath(item, "id", ComponentTypeName.Text)
            idText.text = "ID:" .. data.pid

            local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
            headImage.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
            local copy= ModuleCache.ComponentUtil.InstantiateLocal(headImage.gameObject, headImage.gameObject.transform.parent.gameObject)
            Manager.DestroyObject(headImage.gameObject)
            copy.name="headSprite"
            headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)

            HelpFun.DownLoadAndSetImage(data.head, headImage)

            local jushuText = GetComponentWithPath(item, "jushu", ComponentTypeName.Text)
            jushuText.text = data.gamenum .. "局"

            local xiaohaoText = GetComponentWithPath(item, "xiaohao", ComponentTypeName.Text)
            xiaohaoText.text = "+" .. data.consume .. "金币"

            local yongjinext = GetComponentWithPath(item, "yongjin", ComponentTypeName.Text)
            yongjinext.text = "q" .. data.commission

            local tagimg = GetComponentWithPath(item, "tag", ComponentTypeName.Image)
            local spname = ""
            if data.role == 1 then
                spname = "lmchengyuan_ico_hehuoren"
            else
                spname = "lmchengyuan_ico_zhishuwanjia"
            end
            tagimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                                "public/module/leaguememberlist/public_leaguememberlist.atlas", spname)
            tagimg:SetNativeSize()
            ModuleCache.ComponentManager.SafeSetActive(item, true)
        end
    else
        ModuleCache.ComponentManager.SafeSetActive(item, false)
        
    end

end

return goldrecord_view
