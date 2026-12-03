acChunjiepanshengVoApi={
}

function acChunjiepanshengVoApi:getAcVo()
	return activityVoApi:getActivityVo("chunjiepansheng")
end

function acChunjiepanshengVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1 --默认
end
function acChunjiepanshengVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acChunjiepanshengVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acChunjiepanshengVoApi:canReward()
	local vo = self:getAcVo()
	if vo==nil then
		return false
	end

	if vo.taskPoint then
		local taskPoint=vo.taskPoint
		local numberCell = SizeOfTable(taskPoint)
		-- 任务点是否有领取的奖励
		for i=1,numberCell do
			local flag = self:taskPointState(i,taskPoint)
			if flag==2 then
				return true
			end
		end
	end

	if vo.day and vo.taskList then
		for k,v in pairs(vo.taskList) do
			for kk,vv in pairs(v) do
				local flag=self:getTaskState(k,kk,vv[1][1],vv[1][2])
				if flag==2 then
					return true
				end
			end

		end
	end
	
	
	return false
end

function acChunjiepanshengVoApi:getDayOfTaskTb( ... )
	local vo = self:getAcVo()
	if vo and vo.taskList then
		return vo.taskList
	end
	return {}
end

-- 得到某一天的任务列表
function acChunjiepanshengVoApi:getDayOfTask(idx)
	local vo = self:getAcVo()
	if vo and vo.taskList then
		return vo.taskList[idx]
	end
	return {}
end

-- 得到某一天的任务列表
function acChunjiepanshengVoApi:getTaskPoint()
	local vo = self:getAcVo()
	if vo and vo.taskPoint then
		return vo.taskPoint
	end
	return {}
end

----活动活跃点道具名（前端用）
function acChunjiepanshengVoApi:getPropId()
	local vo = self:getAcVo()
	if vo and vo.acProp then
		return vo.acProp
	end
	return nil
end

----领取每日宝箱所需完成任务个数（前端用）
function acChunjiepanshengVoApi:getDailyFinishNum()
	local vo = self:getAcVo()
	if vo and vo.dailyFinishNum then
		return vo.dailyFinishNum
	end
	return nil
end

-- 完成某一天的任务所得奖励
function acChunjiepanshengVoApi:getDayOfTaskReward(idx)
	local vo = self:getAcVo()
	if vo and vo.taskAllFinReward then
		return vo.taskAllFinReward[idx]
	end
	return {}
end

-- 任务点所得奖励
function acChunjiepanshengVoApi:getTaskPointReward(idx)
	local vo = self:getAcVo()
	if vo and vo.taskPointReward then
		return vo.taskPointReward[idx]
	end
	return {}
end

-- 现在活动是第几天
function acChunjiepanshengVoApi:getNumDayOfActive()
	local vo = self:getAcVo()
	local st = vo.st
	-- local weeTs = G_getWeeTs(base.serverTime)
	local weeTs = G_getWeeTs(st)

	-- local currDay = math.floor(math.abs(weeTs-st)/(24*3600)) + 1
	local currDay = math.floor(math.abs(base.serverTime-weeTs)/(24*3600)) + 1

	return currDay
end

-- 某一天的任务完成进度
function acChunjiepanshengVoApi:getTaskProgress(day)
	local vo = self:getAcVo()
	local dayTb = vo.day or {}
	local numDayTb = dayTb["d" .. day] or {}
	local tkTb = numDayTb.tk or {}
	local taskList=self:getDayOfTask(day)
	local alreadyNum=0
	for k,v in pairs(taskList) do
		local num=tkTb[v[1][1]] or 0
		if tonumber(num)>=tonumber(v[1][2]) then
			alreadyNum=alreadyNum+1
		end
		-- print("+++++++num,v[1][2]",num,v[1][2])
	end
	-- print("+++++++++++day",day,alreadyNum)

	return alreadyNum
end

-- 某一天某一个的任务完成进度
function acChunjiepanshengVoApi:getTypeTaskProgress(day,type)
	local vo = self:getAcVo()
	local dayTb = vo.day or {}
	local numDayTb = dayTb["d" .. day] or {}
	local tkTb = numDayTb.tk or {}
	local tkNum = tkTb[type] or 0
	return tkNum
end

-- 得到任务状态
-- day 第几天
-- idx 第几个任务
-- type 任务类型
-- num 一个任务需要完成的次数
-- return 1:已结束 2:能领取 3:已领取 4:前往 5:未开启（时间还没到）
function acChunjiepanshengVoApi:getTaskState(day,idx,type,num)
	local vo = self:getAcVo()
	local dayTb = vo.day or {}
	local numDayTb = dayTb["d" .. day] or {}
	local tkTb = numDayTb.tk or {}
	local finTb = numDayTb.fin or {}
	local gf = numDayTb.gf or 0
	local nowDay = self:getNumDayOfActive()

	local tkNum = tkTb[type] or 0
	local finFlag = finTb["t" .. idx] or 0

	if day>nowDay then
		return 5
	end

	if finFlag==1 then
		return 3
	end

	-- 过去或者当天
	if nowDay>=day then
		if type=="au" then
			if accessoryVoApi:strengIsFull() then
				return 2,"au"
			end
		end
		-- if type=="wp" then
		-- 	if superWeaponVoApi:isCanPlunder() then
		-- 		return 2,"wp"
		-- 	end
		-- end

		if type=="hu" then
			if heroEquipVoApi:isCanStreng() then
				return 2,"hu"
			end
		end

		if type=="rc" then
			if alienTechVoApi:isCanUpdate() then
				return 2,"rc"
			end
		end
	end

	-- 任务没完成，过去
	if tkNum<num and nowDay>day then
		return 1
	end

	-- 任务没完成，未来或者当天
	if tkNum<num and nowDay<=day then
		return 4
	end

	-- 任务完成，没领取
	if tkNum>=num and finFlag==0 then
		return 2
	end

	-- 任务完成，已领取
	-- if finFlag==1 and nowDay<=day then
	-- 	return 3
	-- end
	
	return 3
	-- if finFlag==1 and nowDay>day then
	-- 	return 1
	-- end
end

-- 是否能领取当天大礼包
-- 1：不能领取 2：能领取 3:已领取 4:已结束
function acChunjiepanshengVoApi:isCanGetCurReward(day,cellNum)
	local vo = self:getAcVo()
	local dayTb = vo.day or {}
	local nowDay = self:getNumDayOfActive()
	local numDayTb = dayTb["d" .. day] or {}
	local gf = numDayTb.gf or 0
	if gf==1 then
		return 3
	end
	local numTask=self:getTaskProgress(day)
	if numTask<cellNum then
		if nowDay>day then
			return 4
		end
		return 1
	end
	return 2

end

function acChunjiepanshengVoApi:getCanDrawTb()
	local vo=self:getAcVo()
	-- local cfg=vo.acCfg
	local canDraw=false
	local canDrawTb={}
	local taskList = self:getDayOfTaskTb()

	
	if taskList==nil then
		return
	end

	if taskList then
		for k,v in pairs(taskList) do
			canDrawTb[k]=0
			for kk,vv in pairs(v) do
				local flag=self:getTaskState(k,kk,vv[1][1],vv[1][2])
				if flag==2 then
					canDraw=true
					canDrawTb[k]=canDrawTb[k]+1
				end
			end

		end
	end
	return canDraw,canDrawTb
end

-- 自己当前的任务点
function acChunjiepanshengVoApi:getMyPoint()
	local vo=self:getAcVo()
	if vo and vo.myPoint then
		return vo.myPoint
	end
	return 0
end

-- 1:已领取 2：可领取 3：未达到条件
function acChunjiepanshengVoApi:taskPointState(index,taskPoint)
	local vo=self:getAcVo()
	local tbox=vo.tbox or {}
	local flag=tbox["tb" .. index] or 0
	if flag==1 then
		return 1
	end

	local myPoint = self:getMyPoint()
	if taskPoint[index]<=myPoint then
		return 2
	end
	return 3
end

function acChunjiepanshengVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateSpecialData(data)
	activityVoApi:updateShowState(vo)
end

function acChunjiepanshengVoApi:getNumOfDay()
	local vo=self:getAcVo()
	if vo and vo.taskList then
		return SizeOfTable(vo.taskList)
	end
	return 2
end

function acChunjiepanshengVoApi:getPercentage()
	local alreadyCost = self:getMyPoint()
	local cost = self:getTaskPoint()
	local numDuan = SizeOfTable(cost)
	local per = 0
	if numDuan==0 then
		numDuan=5
	end
	local everyPer = 100/numDuan

	local per = 0

	local diDuan=0 
	for i=1,numDuan do
		if alreadyCost<=cost[i] then
			diDuan=i
			break
		end
	end

	if alreadyCost>=cost[numDuan] then
		per=100
	elseif diDuan==1 then
		per=alreadyCost/cost[1]/numDuan*100
	else
		per = (diDuan-1)*everyPer+(alreadyCost-cost[diDuan-1])/(cost[diDuan]-cost[diDuan-1])/numDuan*100
	end
	-- print("+++++++++++")
	return per
end

function acChunjiepanshengVoApi:getPercentage2()
	local alreadyCost = self:getMyPoint()
	local cost = self:getTaskPoint()
	local numDuan = SizeOfTable(cost)
	local per = 0
	if numDuan==0 then
		numDuan=5
	end
	local everyPer = 100/(numDuan-1)
	-- local beginCost = alreadyCost-cost[1]
	local diDuan=0
	for i=1,numDuan do
		if alreadyCost<=cost[i] then
			diDuan=i
			break
		end
	end

	if alreadyCost>=cost[numDuan] then
		per=100
	elseif diDuan==1 then
		per=0
	else
		per = ((alreadyCost-cost[diDuan-1])/(cost[diDuan]-cost[diDuan-1]))/(numDuan-1)*100+everyPer*(diDuan-2)
	end
	return per
end


-- 领取每日任务奖励
function acChunjiepanshengVoApi:getSocketReward(action,day,tid,callback,type)
	local function rewardCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.chunjiepansheng then
				self:updateData(sData.data.chunjiepansheng)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:acChunjiepanshengTaskReward(action,day,tid,rewardCallback,type)
end

function acChunjiepanshengVoApi:showSmallDialog(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi)
	local sd = acChunjiepanshengSmallDialog:new()
	sd:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi)
end


function acChunjiepanshengVoApi:clearAll()
end


