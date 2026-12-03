acHqwyVoApi={
}

function acHqwyVoApi:getAcVo()
	return activityVoApi:getActivityVo("hqwy")
end

function acHqwyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acHqwyVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHqwyVoApi:getNumOfDay()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	if vo and cfg.taskList then
		return SizeOfTable(cfg.taskList)
	end
	return 2
end

-- 现在活动是第几天
function acHqwyVoApi:getNumDayOfActive()
	local vo = self:getAcVo()
	local st = vo.st
	-- local weeTs = G_getWeeTs(base.serverTime)
	local weeTs = G_getWeeTs(st)

	-- local currDay = math.floor(math.abs(weeTs-st)/(24*3600)) + 1
	local currDay = math.floor(math.abs(base.serverTime-weeTs)/(24*3600)) + 1

	return math.min(currDay,#vo.acCfg.taskList)
end

function acHqwyVoApi:getCanDrawTb()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local canDraw=false
	local canDrawTb={}
	
	if vo.tasks==nil then
		return
	end

	for k,v in pairs(cfg.taskList) do
		canDrawTb[k]=0
		for m,n in pairs(v) do
			local taskInfo=vo.tasks[k][m]
			local taskCfg=cfg.taskList[k][m]
			local curNum=taskInfo[1] or 0
		    if m==1 then
		        if taskCfg.type=="xf" then
		            curNum=vo.gold
		        else
		            curNum=vo.gems
		        end
		    end

			if taskInfo[2]==0 and curNum>=taskCfg.num then
				canDraw=true
				canDrawTb[k]=canDrawTb[k]+1
			end
		end
	end
	return canDraw,canDrawTb
end

function acHqwyVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHqwyVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.acCfg and self:getNumDayOfActive() == vo.acCfg.dayLimit then
		if vo.score and vo.score>=vo.acCfg.specialAward[1][1].point and vo.exchange and vo.exchange<vo.acCfg.exchangeLimit then
			return true
		end
	end

	local canDraw,xx=acHqwyVoApi:getCanDrawTb()
	return canDraw
end

