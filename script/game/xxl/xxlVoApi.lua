xxlVoApi=commonDialog:new()

function xxlVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function xxlVoApi:getTime()
	require "luascript/script/game/xxl/sxrpgCfg"
	local cfg=sxrpgCfg.openWeek
	local str=""
	for k,v in pairs(cfg) do
		local dayNum=v
		if dayNum==0 then
			dayNum=7
		end
		str=str..getlocal("week_day_"..dayNum)
		if k<#cfg then
			str=str..","
		end
	end
	return getlocal("xxl_fight_lb32", {str})
end

function xxlVoApi:dispose()
end




