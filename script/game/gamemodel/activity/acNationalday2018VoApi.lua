acNationalday2018VoApi={
}

function acNationalday2018VoApi:getAcVo()
	return activityVoApi:getActivityVo("nationalday2018")
end

function acNationalday2018VoApi:update(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNationalday2018VoApi:getAppear()
	local vo=self:getAcVo()
	if vo and vo.appear then
		return vo.appear
	end
	return 1
end

function acNationalday2018VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acNationalday2018VoApi:canReward()
	local vo = self:getAcVo()
	if vo==nil then
		return false
	end

	if vo.stepList then
		local numberCell = SizeOfTable(vo.stepList)
		-- 任务点是否有领取的奖励
		for i=1,numberCell do
			local flag = self:taskPointState(i)
			if flag==2 then
				return true
			end
		end
	end

	if vo.tk and vo.taskList then
		for k,v in pairs(vo.taskList) do
			for kk,vv in pairs(v) do
				local flag=self:getTaskState(k,kk,vv.type,vv.limit)
				if flag==2 then
					return true
				end
			end

		end
	end
	
	
	return false
end

-- 得到某一天的任务列表
function acNationalday2018VoApi:getDayOfTask(idx)
	local vo = self:getAcVo()
	if vo and vo.taskList then
		return vo.taskList[idx]
	end
	return {}
end

-- 得到某一天某个任务信息
function acNationalday2018VoApi:getDayOfTk(day,idx)
	local vo = self:getAcVo()
	if vo and vo.tk then
		return vo.tk["d"..day][1][idx]
	end
	return {}
end

-- 完成某一天的任务所得奖励
function acNationalday2018VoApi:getDayOfTaskReward(idx)
	local vo = self:getAcVo()
	if vo and vo.rateList then
		return vo.rateList[idx]
	end
	return {}
end

-- 任务点所得奖励
function acNationalday2018VoApi:getTaskPointReward(idx)
	local vo = self:getAcVo()
	if vo and vo.stepList then
		return vo.stepList[idx].r
	end
	return {}
end

-- 现在活动是第几天
function acNationalday2018VoApi:getNumDayOfActive()
	local vo = self:getAcVo()
	local st = vo.st
	-- local weeTs = G_getWeeTs(base.serverTime)
	local weeTs = G_getWeeTs(st)

	-- local currDay = math.floor(math.abs(weeTs-st)/(24*3600)) + 1
	local currDay = math.floor(math.abs(base.serverTime-weeTs)/(24*3600)) + 1
	local currDay2=currDay
	if currDay>7 then
		currDay=7
	end
	return currDay,currDay2
end

-- 某一天的任务完成进度
function acNationalday2018VoApi:getTaskProgress(day)
	local vo = self:getAcVo()
	local dayTb = vo.tk or {}
	local numDayTb = dayTb["d" .. day] or {}
	return numDayTb[3]
end

-- 得到任务状态
-- day 第几天
-- idx 第几个任务
-- type 任务类型
-- num 一个任务需要完成的次数
-- return 1:已结束 2:能领取 3:已领取 4:前往 5:未开启（时间还没到）
function acNationalday2018VoApi:getTaskState(day,idx,type,limit)
	local vo = self:getAcVo()
	local dayTb = vo.tk or {}
	local numDayTb = dayTb["d" .. day] or {}
	local tkTb = numDayTb[1]or {}
	local nowDay,nowDay2 = self:getNumDayOfActive()
	if nowDay2>7 then
		return 1
	end

	local tkNum = tkTb[idx][2] or 0

	if day>nowDay then
		return 5
	end

	if tkTb[idx][3]>=limit then
		return 3
	end

	-- 任务完成，没领取
	if tkNum>0 then
		return 2
	else
		-- 任务没完成，过去
		if nowDay>day then
			return 1
		end

		-- 任务没完成，未来或者当天
		if nowDay<=day then
			return 4
		end
	end
	return 3
end

-- 是否能领取当天大礼包
-- 1：不能领取 2：能领取 3:已领取 4:已结束
function acNationalday2018VoApi:isCanGetCurReward(day,cellNum)
	local vo = self:getAcVo()
	local dayTb = vo.tk or {}
	local nowDay,nowDay2 = self:getNumDayOfActive()
	local numDayTb = dayTb["d" .. day] or {}
	local numTask=self:getTaskProgress(day)
	if nowDay2>7 then
		return 4
	end
	
	if nowDay>day then
		return 4
	elseif numDayTb[2]==1 then
		return 3
	else
		if numTask<cellNum then
			return 1
		else
			return 2
		end
	end


end

-- flag 1 未达成 2 可领取 3 已领取
function acNationalday2018VoApi:getLuckState(index)
	local vo=self:getAcVo()
	local flag=vo.zf[index] or 0
	if flag==1 then
		return 3
	end

	if vo.groupList[index].num<=vo.score1 then
		return 2
	end
	return 1
end

-- 自己当前的任务点
function acNationalday2018VoApi:getMyPoint()
	local vo=self:getAcVo()
	if vo and vo.nd_a1 then
		return vo.nd_a1
	end
	return 0
end

-- 1:已领取 2：可领取 3：未达到条件
function acNationalday2018VoApi:taskPointState(index)
	local vo=self:getAcVo()
	local tbox=vo.gx or {}
	local flag=tbox[index] or 0
	if flag==1 then
		return 1
	end

	local myPoint = self:getMyPoint()
	if vo.stepList[index].num<=myPoint then
		return 2
	end
	return 3
end

function acNationalday2018VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateSpecialData(data)
	activityVoApi:updateShowState(vo)
end

function acNationalday2018VoApi:getNumOfDay()
	local vo=self:getAcVo()
	if vo and vo.taskList then
		return SizeOfTable(vo.taskList)
	end
	return 2
end

function acNationalday2018VoApi:getPercentage()
	local vo=self:getAcVo()
	local alreadyCost = self:getMyPoint()
	local cost = vo.stepList
	local numDuan = SizeOfTable(cost)
	local per = 0
	if numDuan==0 then
		numDuan=5
	end
	local everyPer = 100/numDuan

	local diDuan=0 
	for i=1,numDuan do
		if alreadyCost<=cost[i].num then
			diDuan=i
			break
		end
	end

	if alreadyCost>=cost[numDuan].num then
		per=100
	elseif diDuan==1 then
		per=alreadyCost/cost[1].num/numDuan*100*0.5
	else
		per = (diDuan-1)*everyPer+(alreadyCost-cost[diDuan-1].num)/(cost[diDuan].num-cost[diDuan-1].num)/numDuan*100-(100/numDuan*0.5)
	end
	return per
end

function acNationalday2018VoApi:getPercentageByAppear(appear)
	if appear == 2 then
		local vo=self:getAcVo()
		local alreadyCost = self:getMyPoint()
		local cost = vo.stepList
		local numDuan = SizeOfTable(cost)
		if numDuan==0 then
			numDuan=5
		end
		
		if alreadyCost>=cost[numDuan].num then
			return 100
		elseif alreadyCost <= 0 then
			return 0
		end

		local diDuan=0 
		for i=1,numDuan do
			if alreadyCost<=cost[i].num then
				diDuan=i
				break
			end
		end

		local sTb = {0,64,150,267,391}--进度开始的位置
		local wTb = {57,79,108,116,124}--进度条的宽度
		local lastCost = 0
		if diDuan > 1 then
			lastCost = cost[diDuan-1].num
		end
		local nowW = math.floor(wTb[diDuan]*((alreadyCost - lastCost)/(cost[diDuan].num - lastCost)))
		return ((sTb[diDuan]+nowW)/512)*100
	end
	return self:getPercentage()
end

function acNationalday2018VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNationalday2018VoApi:canPlay()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.acEt-24*3600 then
		return true
	end
	return false
end

function acNationalday2018VoApi:showSmallDialog(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi)
	local sd = acNationalday2018SmallDialog:new()
	sd:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi)
end


function acNationalday2018VoApi:clearAll()
end


