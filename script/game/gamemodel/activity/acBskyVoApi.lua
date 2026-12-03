acBskyVoApi={
	
}

function acBskyVoApi:getAcVo()
	return activityVoApi:getActivityVo("bsky")
end

function acBskyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBskyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBskyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acBskyVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()


	return canReward
end

-- 活动时间的字符串
function acBskyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acBskyVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acBskyVoApi:showCCDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBskyCCDialog"
    local td = acBskyCCDialog:new()
    local dataTb={rdList=rdList}
    local params = {width = 580, height = 800, titleStr = getlocal("ac_bsky_get_cc_title"), layerNum = layerNum, parent = self, dataTb=dataTb}
    td:init(params)
end

