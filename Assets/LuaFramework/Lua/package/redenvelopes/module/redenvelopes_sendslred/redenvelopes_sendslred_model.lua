
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require('package.public.module.game_base.game_base_model')
local RedEnvelopesSendSLRedModel = class('RedEnvelopesSendSLRedModel', Model)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local json = require("cjson")

function RedEnvelopesSendSLRedModel:initialize(...)
    Model.initialize(self, ...)

end



return  RedEnvelopesSendSLRedModel