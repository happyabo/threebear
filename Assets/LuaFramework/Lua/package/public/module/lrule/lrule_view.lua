
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class LRuleView
local LRuleView = Class('LRuleView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local atlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local stringutil = require('util.string_util')
local Manager = require("manager.function_manager")


function LRuleView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/lrule/public_lrule.prefab", "Public_LRule", 1)
    
    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.ToggleItemList = {}
    self.Item = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Toggle)
    self.ToggleItemParent =  GetComponentWithPath(self.root, "BG/GameList/V/C", ComponentTypeName.Transform).gameObject
    self.ToggleItemScrollRect = GetComponentWithPath(self.root, "BG/GameList", ComponentTypeName.LoopVerticalScrollRect)
    ModuleCache.ComponentUtil.SafeSetActive(self.Item.gameObject, false)



    self.uiCamera      = GetComponentWithPath(UnityEngine.GameObject.Find("GameRoot"), "Game/UIRoot/UICamera", "UnityEngine.Camera")
    -- self.btnClose      = GetComponentWithPath(self.root, "Top/TitlePanel/closeBtn", ComponentTypeName.Button)
    -- self.btnRefresh    = GetComponentWithPath(self.root, "Top/TitlePanel/refreshBtn", ComponentTypeName.Button)
    self.webviewObj    = GetComponentWithPath(self.root, "BG/bg/SSS/Center/WebView", ComponentTypeName.Transform).gameObject
    self.goLeftTop     = GetComponentWithPath(self.root, "BG/bg/SSS/Center/LeftTop", ComponentTypeName.Transform).gameObject
    self.goRightBottom = GetComponentWithPath(self.root, "BG/bg/SSS/Center/RightBottom", ComponentTypeName.Transform).gameObject
    
    self.webviewObjRectTransform    = GetComponentWithPath(self.root, "BG/bg/SSS/Center/WebView", ComponentTypeName.RectTransform)
    
    -- self.title         = GetComponentWithPath(self.root, "Top/TitlePanel/Text", ComponentTypeName.Text)
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject

end

function LRuleView:InitWebView( ... )
    if self.webview == nil then
        local oldrecttrans = ModuleCache.ComponentManager.GetComponent(self.webviewObj,ComponentTypeName.RectTransform)

        local webviewObj_temp = ModuleCache.ComponentUtil.InstantiateLocal(self.webviewObj, self.webviewObj.transform.parent.gameObject)


        -- local webviewObj_temp = 
        --     ModuleCache.ComponentUtil.InstantiateLocal(
        --         self.webviewObj, self.webviewObj)
        local newrecttrans = ModuleCache.ComponentManager.GetComponent(webviewObj_temp,ComponentTypeName.RectTransform)
        newrecttrans.offsetMax = Vector2(oldrecttrans.offsetMax.x,oldrecttrans.offsetMax.y)
        newrecttrans.offsetMin = Vector2(oldrecttrans.offsetMin.x,oldrecttrans.offsetMin.y)
        newrecttrans.sizeDelta = Vector2(oldrecttrans.sizeDelta.x,oldrecttrans.sizeDelta.y)

        self.webview       = ModuleCache.ComponentManager.AddComponent(webviewObj_temp, "UniWebViewEx")
        -- local img = ModuleCache.ComponentManager.AddComponent(webviewObj_temp, ComponentTypeName.Image)
        -- img.color = Color(1,0,0,0.5)
    end
end


function LRuleView:ShowItemInfo(data, index)
    self:InitWebView()
    local item = ModuleCache.ComponentUtil.InstantiateLocal(self.Item.gameObject, self.ToggleItemParent)
    if item then
        item.name = tostring(index)
        self.ToggleItemList[index] =  ModuleCache.ComponentManager.GetComponent(item,ComponentTypeName.Toggle)
        self:ItemInfo(item, data, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        if index == 1 then
            self.ToggleItemList[index].isOn = true
            local url = string.format( BasicSettings.gamerule_url.."%s.html",data)
            local info = {
                link = url,
                hide = true
            }
            self:OpenWebView(info)
        else
            self.ToggleItemList[index].isOn = false
        end
    
        self.ToggleItemList[index].onValueChanged:AddListener(function(state)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            if state then
                local url = string.format( BasicSettings.gamerule_url.."%s.html",data)
                local info = {
                    link = url,
                    hide = true
                }
                self:OpenWebView(info) 
            end
        end)


        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LRuleView:ItemInfo(item, data, index)
    
    local Background = GetComponentWithPath(item, "Background", ComponentTypeName.Image)
    Background.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "gameIcon".. data.."_1")
    local Checkmark = GetComponentWithPath(item, "Background/Checkmark", ComponentTypeName.Image)
    Checkmark.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "gameIcon".. data.."_2")

end




function LRuleView:initUniWebView()
    self.webview:Init(true)
    self.webview.uniWebView.ReferenceRectTransform = self.webviewObjRectTransform
    -- self.webview:SetEdgeInsets(self.uiCamera, self.goLeftTop, self.goRightBottom)
    -- --HelpFun.LogMain("self.goLeftTop="..tostring(self.goLeftTop.transform.position.x)..","..tostring(self.goLeftTop.transform.position.y))
end

function LRuleView:OpenWebView(data)
    if data then
		-- ModuleCache.ModuleManager.show_public_module("netprompt")
		print("打开链接" .. data.link)

		self:initUniWebView()
		self.webview:Load(data.link)
		self.webview.onLoadComplete = function( ... )
			print("加载完成")
			-- ModuleCache.ModuleManager.hide_public_module("netprompt")
            self.webview.uniWebView.ReferenceRectTransform = self.webviewObjRectTransform
            -- self.webview:SetEdgeInsets(self.uiCamera, self.goLeftTop, self.goRightBottom)
			self.webview:Show()
		end
	end
end







return LRuleView