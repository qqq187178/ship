acAiyfVoApi={
	
}

function acAiyfVoApi:getAcVo()
	return activityVoApi:getActivityVo("aiyf")
end

function acAiyfVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAiyfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAiyfVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAiyfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAiyfVoApi:canReward()
	local vo = self:getAcVo()
	local taskRewardList = self:getTaskRewardList()
	if vo then
		for i=1,#taskRewardList do
			local state = self:tashFinishState(i)
			if state == 2 then
				return true
			end 
		end
	end
	return false
end

function acAiyfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

--任务奖励（任务每天重置）：index=排序，type=任务类型（sa=生产AI部队x次（倒计时结束后计次），as=AI部队升级x次，az=携带AI部队参与世界地图战斗x次，xf=累计消费钻石数），value=任务参数，limit=每天最多可完成次数（若不填，表示不限次），counts=每个任务总计奖励档数（包括免费奖励），needRecharge=每档奖励需要充值钻石数（0表示免费领取），r1-rn=每档奖励内容
function acAiyfVoApi:getTaskRewardList(  )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.taskRewardList then
		return vo.acCfg.taskRewardList
	end
	return {}
end

--每档奖励需要充值钻石数（0表示免费领取）
function acAiyfVoApi:getNeedRechargeTb(  )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.needRecharge then
		return vo.acCfg.needRecharge
	end
	return {}
end

function acAiyfVoApi:getTaskTb( ... )
	local vo = self:getAcVo()
	if vo and vo.taskTb then
		return vo.taskTb
	end
	return {}
end

function acAiyfVoApi:getGemsNum( ... )
	local vo = self:getAcVo()
	if vo and vo.gemsNum then
		return vo.gemsNum
	end
	return 0
end

--上边进度条文字位置
function acAiyfVoApi:desLbPercent(  )
	local needRechargeTb = self:getNeedRechargeTb()
	local gemsNum = self:getGemsNum()
	local eachPer = 100/(#needRechargeTb-1)
	local numLine = 1
	for k,v in pairs(needRechargeTb) do
		if gemsNum>=v then
			numLine = k
		end
	end
	local per
	if numLine==#needRechargeTb then
		per = 100
	else
		per = ((gemsNum-needRechargeTb[numLine])/(needRechargeTb[numLine+1]-needRechargeTb[numLine]))/(#needRechargeTb-1)*100 + eachPer*(numLine-1)
	end

	return per,numLine
end

--该任务展示第几档
function acAiyfVoApi:showOrder( index )
	local per,numLine = self:desLbPercent(  )
    local taskTb = (self:getTaskTb())[index]
    local needRechargeTb = self:getNeedRechargeTb()
    if self:tashFinishState(index)==4 then
    	return math.min(numLine+1,#needRechargeTb)
    elseif self:tashFinishState(index)==3 then
    	return #needRechargeTb-1
    end
    return math.min(numLine,taskTb[2]+1)
end

--任务完成状态  1:未完成  2:可领取  3:已完成  4:去解锁
function acAiyfVoApi:tashFinishState(index)
	local per,numLine = self:desLbPercent()
	local needRechargeTb = self:getNeedRechargeTb()
	local taskTb = (self:getTaskTb())[index]
	local value = (self:getTaskRewardList())[index].value1
	local state = 1
	local schedule
	
	if taskTb then
		schedule = taskTb[1]  --进度
		if schedule>value then
			schedule = value
		end
		if taskTb[2]==(#needRechargeTb) then
			state = 3
		elseif taskTb[1]>=value then
			if numLine >=(taskTb[2]+1) then
				state = 2
			else
				state = 4
			end
		end
	end
	return state,schedule
end

--完成任务
function acAiyfVoApi:taskSocket( i,callback )
    local function rewardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.aiyf then
                self:updateData(sData.data.aiyf)
                FormatItem2(sData.data.aiyf.reward,true,true)
                -- G_dadian2("ac_aiyf_task_"..i,1)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:aiyf_task(i,rewardCallback)
end
