acQyhdVoApi={}

function acQyhdVoApi:getAcVo()
	return activityVoApi:getActivityVo("qyhd")
end
function acQyhdVoApi:getCfg()
	require "luascript/script/config/gameconfig/qyhdCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return qyhdCfg.cfg1
	end
end
function acQyhdVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acQyhdVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs = base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

function acQyhdVoApi:canReward()
	return false
end

function acQyhdVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acQyhdVoApi:getPermitLevel()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.levelLimit
	end
	return nil
end

function acQyhdVoApi:showMainDialog(layerNum, closeCallFunc)
	local acTitle="activity_qyhd_title"
	-- local vo=self:getAcVo()
	-- if vo and vo.acCfg.version == 2 then
	-- 	acTitle = "activity_qyhd_v2_title"
	-- end
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQyhdDialog")
	local openDialog=acQyhdDialog:new(closeCallFunc)
	self.opendl = openDialog
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end
