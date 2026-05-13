local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

require("const.BasicSettings")

local ServerSelectModule = require('lib.middleclass')('BullFight.ServerSelectModule', ModuleBase)

local Manager = require("package.public.module.function_manager")

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local PlayModeUtil = ModuleCache.PlayModeUtil
local GameManager = ModuleCache.GameManager
local HelpFun = HelpFun
local CSmartTimer = ModuleCache.SmartTimer.instance

function ServerSelectModule:initialize(...)
    ModuleBase.initialize(self, 'serverselect_view', 'serverselect_model', ...)
    --self.view.root.gameObject:SetActive(false)
    if not ModuleCache.GameManager.isLandscapeOrientation then
        ModuleCache.GameManager.force_change_orientation_Landscape(false)
    end
end

function ServerSelectModule:on_show()
   self.serverList = {}
   self:GetServerList()
end


function ServerSelectModule:GetServerList()

    --HelpFun.LogMain("GetServerMsg ret = " .. ret);
    self:GetServerListRet(
        function ( sl )
            self.serverList = sl
            if self.serverList and #self.serverList>0 then
                for i = 1, #self.serverList do
                    self.view:ShowSingItem(self.serverList[i], i)
                end
            
                self.view:ShowCurrenSelset(1)
                self.currentSelect = 1

            else
                local errorInfo = "获取服务器失败，请联系客服"
                PackageManager.loadingAssetBundleData[curPackageName] = nil
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(
                    errorInfo,
                    function()
                    end
                )
            end
        end
        )

    



    --self:SureBt_Event()
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function ServerSelectModule:on_module_inited()

end


function ServerSelectModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.transform.parent == self.view.itemParent.transform then
        local number = tonumber(obj.name)
        if number ~= nil then
            self.currentSelect = number
            self.view:ShowCurrenSelset(tonumber(obj.name))
        end
        
    elseif  obj.name == "btn_login" then
        local Json = {
            maxWidth = 1280,
            maxHeight = 720,
            compressQuality = 60,
        }
       --ModuleCache.SDKInterface():open_pick(ModuleCache.Json.encode(Json))
       self:SureBt_Event()
    end
end

function ServerSelectModule:SureBt_Event()
    
   -- local currentServer = self.serverList[self.currentSelect]
   -- local ServerListInfo = ClientData.ServerListInfo()
   -- ServerListInfo.name = currentServer.name
   -- ServerListInfo.serverpath = currentServer.serverpath
   -- ServerListInfo.socketinfo = currentServer.socketinfo
   -- ServerListInfo.mj_proxy = currentServer.mj_proxy
   -- ServerListInfo.pk_proxy = currentServer.pk_proxy

   -- Const.currentServerListInfo = ServerListInfo
    
   -- for i = 1, Const.GetServerCount() do
   --     Const.SetServerInfo(i - 1, ServerListInfo.serverpath)
   -- end    

    --self:dispatch_package_event("Event_SelectFinish", "")
    --ModuleCache.ModuleManager.hide_module("public", "serverselect")

end


function ServerSelectModule:GetServerListRet(callback)

    ModuleCache.ServerListManager.LoadServerListData(
        function ( ... )
            local sl = ModuleCache.ServerListManager.GetServerList()
            if callback ~= nil then
                callback(sl)
            end
        end
        )

end


return ServerSelectModule
