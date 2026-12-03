acSyktVoApi = {

}
function acSyktVoApi:getAcVo()
	return activityVoApi:getActivityVo("sykt")
end

function acSyktVoApi:getCfg()
	require "luascript/script/config/gameconfig/syktCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return syktCfg.cfg1
	end
end

function acSyktVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acSyktVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSyktVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSyktVoApi:canReward()
	return false
end

function acSyktVoApi:showDialog(layerNum,refreshCallFunc)
    local acTitle = "activity_sykt_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acSyktDialog")
    local openDialog = acSyktDialog:new(refreshCallFunc)
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end