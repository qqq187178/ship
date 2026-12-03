acQmqgVoApi = {

}

function acQmqgVoApi:getAcVo()
	return activityVoApi:getActivityVo("qmqg")
end

function acQmqgVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQmqgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQmqgVoApi:canReward()
    return self:canReward1() or self:canReward2()
end

function acQmqgVoApi:canReward1()
	local vo = self:getAcVo()
	local bagCount = vo.bagCount
	if vo.bagCount then
		for i=1,#bagCount,1 do
			if bagCount[i] > 0 then
				return true
			end
		end
		return false
	else
		return false
	end
end

function acQmqgVoApi:canReward2()
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	if vo.acCfg and vo.taskList then
		for i=1,#cfg.taskList,1 do
			if vo.taskList[i][1] >= cfg.taskList[i].buyNum and vo.taskList[i][2] <= 0 then
				return true
			end
		end
		return false
	else
		return false
	end
end

function acQmqgVoApi:getCfg()
	require "luascript/script/config/gameconfig/qmqgCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return qmqgCfg.cfg1
	end
end

function acQmqgVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="ac_qmqg_title"
	local vo=self:getAcVo()
	if vo and vo.acCfg.version == 2 then
		acTitle = "activity_qmqg_v2_title"
	end
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQmqgDialog")
	local openDialog=acQmqgDialog:new(closeCallFunc)
	self.opendl = openDialog
	local tabTb = {getlocal("ac_qmqg_tab1"),getlocal("ac_qmqg_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end