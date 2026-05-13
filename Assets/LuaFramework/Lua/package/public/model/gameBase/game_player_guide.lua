--功能引导
local PackageModuleEvent = require("core.package_module_event")
local stringutil = require('util.string_util')
local json = require "cjson"


local guide_date = {}
guide_date.guidevalue = ''

guide_date.guide_functionenum = {
	league_join = 1,
	league_createroom = 2
}


--不刷新了 因为服务器可能有延迟
-- PackageModuleEvent:subscibe_module_event(nil, nil, "Event_UpdateUsersInfo",
--         function(eventHead, eventData) --刷新玩家信息
--         	print("set guide_date.guidevalue="..eventData.functionguide)
--         	guide_date.guidevalue = eventData.functionguide
--         end)

--[[
检查是否有引导 true为需要新手引导 false为不需要
]]
function guide_date.CheckHasGuide( guide_function_id )
	print("CheckHasGuide guide_date.guidevalue =  "..tostring(guide_date.guidevalue))
	if stringutil.IsNullOrEmpty( guide_date.guidevalue ) then
		return true
	end
	if string.len(guide_date.guidevalue) < guide_function_id then
		return true
	end
	local hasguide = string.sub(guide_date.guidevalue, guide_function_id, guide_function_id)
	
	if hasguide == '1' then
		return false
	else
		return true
	end
end


--[[
设置使用过新手引导了
]]
function guide_date.SetHasGuide( guide_function_id, callback, failcallback )
	local addlen = 0
	if stringutil.IsNullOrEmpty( guide_date.guidevalue ) then
		addlen = guide_function_id
	elseif string.len(guide_date.guidevalue) < guide_function_id then
		addlen = guide_function_id  - string.len(guide_date.guidevalue)
	end
	
	if addlen > 0 then
		if guide_date.guidevalue  == nil then
			guide_date.guidevalue = ''
		end
		for i=1,addlen do
			guide_date.guidevalue = guide_date.guidevalue .. '0'
		end 
	end

	--对应的位置换成1
	local front = ''
	local back = ''

	if guide_function_id == 1 then 
		front = ''
	else
		front = string.sub(guide_date.guidevalue, 1, guide_function_id - 1)
	end

	if guide_function_id == string.len(guide_date.guidevalue) then
		back = ''
	else
		back = string.sub(guide_date.guidevalue, guide_function_id + 1)
	end
	guide_date.guidevalue = front..'1'..back

	local urlParams = string.format("functionguide=%s", guide_date.guidevalue)
    Util.PutRestResult("alteruser/setfunctionguide", urlParams, function(ret)
        local result = ModuleCache.Json.decode(ret)
        if result.error_info == nil then
        	--刷新玩家信息
        	PackageModuleEvent:dispatch_module_event(nil, nil, "Event_UpdatePlayer", "")
            if callback ~= nil then
            	callback()
            end
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(result.error_info.message, nil, nil, nil, "确 定")
            if failcallback ~= nil then
            	failcallback()
            end
        end
    end)
end


return guide_date