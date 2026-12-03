acSzrhVoApi = {

}

function acSzrhVoApi:getAcVo()
	return activityVoApi:getActivityVo("szrh")
end

function acSzrhVoApi:getCfg()
	require "luascript/script/config/gameconfig/szrhCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return szrhCfg.cfg1
	end
end

function acSzrhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acSzrhVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSzrhVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSzrhVoApi:canReward()
	return false
end

function acSzrhVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acSzrhVoApi:showDialog(layerNum,refreshCallFunc)
    local acTitle = "activity_szrh_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acSzrhDialog")
    local openDialog = acSzrhDialog:new(refreshCallFunc)
	local tabTb = {getlocal("ac_szrh_tab1"),getlocal("ac_szrh_tab2")}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end