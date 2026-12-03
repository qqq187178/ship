acJlxyVoApi = {

}

function acJlxyVoApi:getAcVo()
	return activityVoApi:getActivityVo("jlxy")
end

function acJlxyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJlxyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJlxyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJlxyVoApi:canReward()
    return false
end

function acJlxyVoApi:getCfg()
	require "luascript/script/config/gameconfig/jlxyCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return jlxyCfg.cfg1
	end
end

function acJlxyVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="ac_jlxy_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acJlxyDialog")
	local openDialog=acJlxyDialog:new(closeCallFunc)
	self.opendl = openDialog
	local tabTb = {getlocal("ac_jlxy_tab1"),getlocal("ac_jlxy_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end