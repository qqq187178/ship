acYlcVoApi={}

function acYlcVoApi:getAcVo()
	return activityVoApi:getActivityVo("ylc")
end

function acYlcVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYlcVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acYlcVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYlcVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local bossFlag = false
	--有任务可以领奖
	for k, v in pairs(self:getTaskTb()) do
		local taskCfg = cfg.taskList[v[2][2]]
		if v[3] ~= 0 then
		elseif v[1] >= (type(taskCfg.value) == "number" and taskCfg.value or 1) then
			return true
		end
		if v[2][1] == 4 then
			bossFlag = true
		end
	end
	--boss可以召唤
	if bossFlag == false then
		local summonItem = FormatItem(cfg.pieceNeed)[1]
		if vo.p3 >= summonItem.num then
			return true
		end
	end
	return false
end

function acYlcVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYlcVoApi:showDialog(layerNum)
	local vo=self:getAcVo()
	local acTitle="acYlc_title_v"..vo.version
	local openDialog=acYlcDialog:new()
	local tabTb = {getlocal("acYlc_title_v"..vo.version),getlocal("market")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acYlcVoApi:getTaskTb()
	local vo=self:getAcVo()
	local cfg = self:getCfg()
	
	return vo.taskInfo
end

-- 距离下次刷新时间
function acYlcVoApi:getNextRefreshTime()
	local cfg=self:getCfg().resetting
	local nextTime=0
	local zeroNum=G_getWeeTs(base.serverTime)
	if base.serverTime>zeroNum+3600*cfg[#cfg] then
		zeroNum=zeroNum+3600*24
	end
	for k,v in pairs(cfg) do
		local nt=zeroNum+v*3600

		if nt>base.serverTime then
			return GetTimeStr(nt-base.serverTime)
		end
	end
	return "00:00"
end

function acYlcVoApi:getMapNpcName(type)
	if type == G_landType_acYlc_t1 then
		return getlocal("acYlc_lb13")
	elseif type == G_landType_acYlc_t3 then
		return getlocal("acYlc_lb4")
	end
end