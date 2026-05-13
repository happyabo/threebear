local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local BigWinNewsView = Class('BigWinNewsView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local stringutil = require('util.string_util')


local function local_init( BigWinNewsView )
    local _textGrouparr = {}
    for i=1,2 do
        local path = "BG/mask/text_"..tostring(i)
        local _go = GetComponentWithPath(
            BigWinNewsView.root, 
                path, 
                ComponentTypeName.Transform
            ).gameObject
        local _Desc = GetComponentWithPath(
            BigWinNewsView.root, 
                path.."/desc", 
                ComponentTypeName.Text
            )
        local _Score = GetComponentWithPath(
            BigWinNewsView.root, 
                path.."/score", 
                ComponentTypeName.Text
            )
        local _textGroup = require("package.public.model.tipflow.tipflowtextgroup")(_go, _Desc, _Score)
        _textGrouparr[i] = _textGroup
    end
    BigWinNewsView._textGrouparr = _textGrouparr



end



function BigWinNewsView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/bigwinnews/public_bigwinnews.prefab", "Public_BigWinNews", 2)
    self.ParObj = GetComponentWithPath(self.root, "BG", ComponentTypeName.Transform).gameObject

    self.paoMaDengtextTr = GetComponentWithPath(self.root, "BG/mask", ComponentTypeName.Transform).gameObject
     --跑马灯
     self.paoMaDengText = GetComponentWithPath(self.root, "BG/mask/code", ComponentTypeName.TextWithEmojiSupport)

    self.bg_1 =  self.CachedComponents["bg_back"] 
    self.bg_2 = self.CachedComponents["bg_back1"] 

    local_init(self)

    self.tipflow = require("package.public.model.tipflow.tipflow")()
    self.tipflow:Init( self._textGrouparr )
    
    self.tipflow:Start(self.ParObj)


end




return BigWinNewsView
