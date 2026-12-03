acJjsjsVoApi = {

}

function acJjsjsVoApi:getAcVo()
	return activityVoApi:getActivityVo("jjsjs")
end

function acJjsjsVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJjsjsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJjsjsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJjsjsVoApi:canReward()
    return false
end

function acJjsjsVoApi:getCfg()
	require "luascript/script/config/gameconfig/jjsjsCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return jjsjsCfg.cfg1
	end
end

function acJjsjsVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="ac_jjsjs_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acJjsjsDialog")
	local openDialog=acJjsjsDialog:new(closeCallFunc)
	self.opendl = openDialog
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end