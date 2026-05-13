
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require('package.public.module.game_base.game_base_model')
local RedEnvelopesSendCLRedModel = class('RedEnvelopesSendCLRedModel', Model)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local json = require("cjson")

function RedEnvelopesSendCLRedModel:initialize(...)
    Model.initialize(self, ...)

end



return  RedEnvelopesSendCLRedModel