local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local leaguegivegold_view = class("leaguegivegold_view", View)
local Manager = require("manager.function_manager")


function leaguegivegold_view:initialize(...)
    View.initialize(self, "public/module/leaguegivegold/public_leaguegivegold.prefab", "Public_LeagueGiveGold", 1)

    self.Slider=self.CachedComponents["Slider"]

    self.sendgold=self.CachedComponents["sendgold"]

    self.sendtips=self.CachedComponents["sendtips"]

    self.senduserid=self.CachedComponents["senduserid"]


    self.zsBtn=self.CachedComponents["zsBtn"]

    self.sureBtn= self.CachedComponents["sureBtn"]

    self.back  =self.CachedComponents["back"]

    self.passwd=  self.CachedComponents["passwd"]

    self.havemoney=self.CachedComponents["havemoney"]

    self.bankmoney=self.CachedComponents["bankmoney"]
end





return leaguegivegold_view
