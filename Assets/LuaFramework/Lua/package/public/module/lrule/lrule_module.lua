local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

---@class LRuleModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView

local LRuleModule = class("LRuleModule", Module)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function LRuleModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    Module.initialize(self, 'lrule_view', 'lrule_model', ...)


end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function LRuleModule:on_module_inited()
  
end

-- 绑定module层的交互事件
function LRuleModule:on_module_event_bind()

  --   self.view.ToggleItemScrollRect.onEventCreateFn = function( index )
		-- return self:CreateMesageUI(index)		
  --   end
    
end

-- 绑定loginModel层事件，模块内交互
function LRuleModule:on_model_event_bind()

end

function LRuleModule:on_show(gametype)

    self.gameList = {}
    local count = #self.gameList
    for i=1,#self.modelData.gameList.game do
        if self.modelData.gameList.game[i].status  == 0 then
            self.gameList[#self.gameList + 1] = self.modelData.gameList.game[i].gameid
        end
    end

    -- self.view:initToggleGroud(self.gameList)


    self.view.ToggleItemScrollRect.totalCount = #self.gameList
    self.view.ToggleItemScrollRect:RefillCells()

    self.view.ToggleItemScrollRect.onEventCreateFn = function( index )
		return self:CreateMesageUI(index)		
    end

    -- DOTweenTool.UIOpenShake(self.view.root.transform,function()
    -- end,self.view.bgobj)
end


function LRuleModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton   then --
        -- DOTweenTool.UICloseShake(self.view.root.transform,function()
        --     UnityEngine.GameObject.Destroy(self.view.webview.gameObject)
        --     self.view.webview = nil
        --     ModuleCache.ModuleManager.hide_module("public", "lrule")
        -- end,self.view.bgobj)
        UnityEngine.GameObject.Destroy(self.view.webview.gameObject)
        self.view.webview = nil
        ModuleCache.ModuleManager.hide_module("public", "lrule")
    end

end


--通知创建UI
function LRuleModule:CreateMesageUI(index)

	return self.view:ShowItemInfo(self.gameList[index + 1 ], index + 1)
end


return LRuleModule
