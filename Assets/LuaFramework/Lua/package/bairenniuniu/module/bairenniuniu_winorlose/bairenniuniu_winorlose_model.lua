
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class BaiRenNiuNiu_WinOrLoseModel
local BaiRenNiuNiu_WinOrLoseModel = Class("BaiRenNiuNiu_WinOrLoseModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function BaiRenNiuNiu_WinOrLoseModel:initialize(...)
    Model.initialize(self, ...)
end





return BaiRenNiuNiu_WinOrLoseModel