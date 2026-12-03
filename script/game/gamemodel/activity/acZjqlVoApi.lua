acZjqlVoApi={
	
}

function acZjqlVoApi:getAcVo()
	return activityVoApi:getActivityVo("zjql")
end

function acZjqlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZjqlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZjqlVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		-- 有完成进度奖励
		local r1Flag = self:checkHasSchReward()
		if r1Flag == true then
			canReward = true
		else
			-- 有任务奖励
			canReward = self:checkHasTaskR()
		end
	end
	return canReward
end

-- 活动时间的字符串
function acZjqlVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acZjqlVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前是第几轮进度
function acZjqlVoApi:getCurTurn()
	local turnIdx = 1
	local sIdx = 0
	local vo=self:getAcVo()
	local allSch = self:getSchduleCfg()
	if vo and vo.l then
		local temp
		for k, v in pairs(vo.l) do
			if temp == nil or (temp and v[1] < temp) then
				temp = v[1]
				sIdx = v[1]
			end
		end

		turnIdx = math.min(#allSch, temp+1)
	end
	return turnIdx, sIdx
end

-- 进度配置
function acZjqlVoApi:getSchduleCfg(turnIdx)
	if turnIdx then
		return self:getAcCfg("reward")[turnIdx]
	else
		return self:getAcCfg("reward")
	end
end

-- 每种船的清理进度
function acZjqlVoApi:getShipSchedule()
	local schValue = {0, 0, 0, 0}
	local turnIndex, sIdx = self:getCurTurn()	-- 当前轮数
	local allTurnCfg = self:getSchduleCfg()
	local max = #allTurnCfg
	local turnCfg = self:getSchduleCfg(turnIndex)
	local needValue = allTurnCfg[1].progress
	local maxProgress = allTurnCfg[max].progress
	local vo=self:getAcVo()
	local totalFinishNum = 0 -- 总计完成的清理轮数
	local curGetNum = vo.v or 0

	-- 展示用的当前进度和需要的进度
	if vo and vo.l then
		if sIdx >= max then -- 最后一档至少完成了一次
			if sIdx == max then -- 最后一档完成一次
				totalFinishNum = sIdx
				for k, v in pairs(vo.l) do
					schValue[k] = v[2]
				end
			else
				local minFinishNum -- 最后一档除去第一次外循环完成的次数
				for k, v in pairs(vo.l) do
					local count = math.floor(v[2]/maxProgress)
					if minFinishNum == nil or (minFinishNum and count < minFinishNum) then
						minFinishNum = count
					end
				end
				if minFinishNum == nil then
					minFinishNum = 0
				end
				for k, v in pairs(vo.l) do
					schValue[k] = v[2] - (minFinishNum*maxProgress)
				end

				totalFinishNum = sIdx+minFinishNum - 1
			end
			needValue = maxProgress
		else
			totalFinishNum = sIdx
			needValue = allTurnCfg[math.min(max, curGetNum+1)].progress
			for i = 1, 4, 1 do
				if vo.l[i] and vo.l[i][1] and vo.l[i][2] then
					if vo.l[i][1] > totalFinishNum then
						for ii = turnIndex, math.min(vo.l[i][1], max), 1 do
							schValue[i] = schValue[i] + allTurnCfg[ii].progress
						end
						schValue[i] = schValue[i] + vo.l[i][2]
					else
						schValue[i] = vo.l[i][2]
					end
				end
			end
		end
	end

	if totalFinishNum > curGetNum then
		for k, v in pairs(schValue) do
			for i = curGetNum + 1, totalFinishNum, 1 do
				schValue[k] = schValue[k] + allTurnCfg[math.min(i, max)].progress
			end
		end
	end

	return schValue, needValue, totalFinishNum
end

-- 抽奖次数
function acZjqlVoApi:getDrawTime()
	return {1, 10}
end

-- 抽奖消耗
function acZjqlVoApi:getDrawCost(drawTime)
	local costOne = self:getAcCfg("cost")
	local vo=self:getAcVo()

	local costNum
	local freeDrawTime = 1

	if vo and vo.t and self:isToday() == true then
		freeDrawTime = 0
	end

	if drawTime <= 1 then
		costNum = freeDrawTime > 0 and 0 or costOne
	else
		costNum = self:getAcCfg("tcost")
	end
	return FormatItem({u={gems=costNum}})[1], freeDrawTime
end

-- function acZjqlVoApi:checkHasSchReward()
-- 	local hasR = false
-- 	local vo=self:getAcVo()
-- 	local curTurnIdx = self:getCurTurn()
-- 	if vo and vo.l then
-- 		local schValue, needValue, num = self:getShipSchedule() -- num 一共可以领几轮奖励
-- 		local curGetRNum = 0
-- 		if vo.v and num > vo.v then
-- 			hasR = true
-- 		end
-- 	end
-- 	return hasR
-- end

-- 获取任务的配置
function acZjqlVoApi:getAcTaskCfg(taskIndex)
	if taskIndex then
		return self:getAcCfg("task")[taskIndex]
	else
		return self:getAcCfg("task")
	end
end

-- 跨天重置任务进度
function acZjqlVoApi:resetTask()
	local vo = self:getAcVo()
	local acTask = self:getAcTaskCfg()
	for k, v in pairs(acTask) do
		if v.reset == 1 and vo.task then
			vo.c = base.serverTime
			if vo.task["t"..k] then
				vo.task["t"..k] = 0
			end
			if vo.tr["t"..k] then
				vo.tr["t"..k] = 0
			end
		end
	end
end

-- 判断某个成就任务可以领奖的状态 0  可领奖  1  未完成   2  已领取
function acZjqlVoApi:getTaskAwardState(taskIndex)
	local vo = self:getAcVo()
	local status = 1
	local taskSch = 0
	local taskRGetNum = 0
	if vo and vo.task and vo.task["t"..taskIndex] then
		taskSch = vo.task["t"..taskIndex]
	end
	if vo and vo.tr and vo.tr and vo.tr["t"..taskIndex] then
		taskRGetNum = vo.tr["t"..taskIndex]
	end

	local tCfg = self:getAcTaskCfg(taskIndex)
	local needValue = tCfg.para1
	local lim = tCfg.lim

	if lim and lim > 0 then -- 有次数限制的
		if taskRGetNum >= lim then
			status = 2
		elseif (taskSch - taskRGetNum*needValue) >= needValue then
			status = 0
		end 
	else
		if (taskSch - taskRGetNum*needValue) >= needValue then
			status = 0
		end
	end

	return status, {taskSch, taskRGetNum}
end

-- 判断是不是有任务的奖励可以领取
function acZjqlVoApi:checkHasTaskR()
	local hasReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		if G_isToday(vo.c) == false then
			self:resetTask()
		end
		local taskData, hasR = self:getAllTaskInfo()
		if hasR == true then
			hasReward = true
		end
	end
	return hasReward
end

-- 任务的数据
function acZjqlVoApi:getAllTaskInfo()
	local allTaskCfg = self:getAcTaskCfg()
	local taskData = {}
	local hasR = false -- 是不是有没领的奖励
	for k, v in pairs(allTaskCfg) do
		local taskIndex = v.index
		local tStatus, taskInfo = self:getTaskAwardState(taskIndex)
		local sortIndex = tStatus*1000 + taskIndex -- 排序用的
		table.insert(taskData, {cfg=v, tIndex=taskIndex, sortIndex=sortIndex, tStatus=tStatus, info=taskInfo})
		if tStatus == 0 then
			hasR = true
		end
	end

	local function sortFun(a,b)
		return a.sortIndex < b.sortIndex
	end
	table.sort(taskData, sortFun)

	return taskData, hasR
end

function acZjqlVoApi:checkHasSchReward()
	local vo = self:getAcVo()
	local hasR = false
	if vo and vo.l then
		local allSchCfg = self:getSchduleCfg()
		local totalRNum=vo.v or 0 -- 能够领奖的总次数
		local oldGetRNum=totalRNum -- 已经领奖的次数

		local len=#allSchCfg
		for i=1,100 do
			local flag=true
			if vo.l[1][1]>len and allSchCfg[totalRNum+1]==nil then
				local progress=allSchCfg[len].progress
				for k,v in pairs(vo.l) do
					if (totalRNum+1-len)*progress > v[2] then
						flag=false
						break
					end
				end
			else
				for k,v in pairs(vo.l) do
					if v[1]<totalRNum+1 then
						flag=false
						break
					end
				end
			end
			if flag==false then
				break
			end
			totalRNum=totalRNum+1
		end

		hasR = totalRNum > oldGetRNum
	end
	return hasR
end

-- 抽奖
function acZjqlVoApi:draw(free, num, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zjql then
			self:updateData(sData.data.zjql)
			if callback then
				callback(sData.data.zjql)
			end

			if num > 1 then -- 十连次数
				G_dadian2("ac_zjql_draw_ten", 1)
			else -- 单抽次数
				G_dadian2("ac_zjql_draw_one", 1)
			end
		end
	end
	socketHelper:zjql_draw(free, num, reqCallBack)
end

-- 抽奖记录
function acZjqlVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:zjql_drawLog(reqCallBack)
end

-- 领进度奖励
function acZjqlVoApi:getSchReward(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zjql then

			if sData.data.zjql.reward then
				FormatItem2(sData.data.zjql.reward, true, false)
			end

			if sData.data.zjql then
				if callback then
					callback(sData.data.zjql)
				end
				self:updateData(sData.data.zjql)
			end
			-- G_dadian2("ac_zjql_schReward", 1)
		end
	end
	socketHelper:zjql_schReward(reqCallBack)
end

-- 领任务奖励
function acZjqlVoApi:task(idx, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.zjql then
				if sData.data.zjql.rindex then
					local addTb = sData.data.zjql.rindex
					local rewardCfg = {zjql={}}
					for i = 1, #addTb, 1 do
						if addTb[i] > 0 then
							local tempData = {}
							tempData["r"..(i+2)] = addTb[i]
							table.insert(rewardCfg.zjql, tempData)
						end
					end

					local rTb = FormatItem(rewardCfg, nil, true)

					if sData.data.zjql.reward then
						local tempTb = FormatItem(sData.data.zjql.reward, nil, true)
						for k, v in pairs(tempTb) do
							table.insert(rTb, v)
						end
					end

					FormatItem2(rTb, true, true, nil, nil, nil, true)
				end
				self:updateData(sData.data.zjql)

				if callback then
					callback()
				end
			end
			G_dadian2("ac_zjql_task"..idx, 1)
		end
	end
	socketHelper:zjql_taskReward(idx, reqCallBack)
end

-- 活动主界面
function acZjqlVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjDialog"
	local openDialog=acZjqlDialog:new()
	local tabTb ={}
	local titleStr = getlocal("activity_zjql_title")
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, titleStr, true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 抽奖记录
function acZjqlVoApi:showDrawLog(layerNum)
	local function reqCallFunc(log)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acZjqlDrawLogSD"
		local td = acZjqlDrawLogSD:new(log)
		local titleStr = getlocal("ac_lpbx_record_title")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
		td:init(params)
	end

	self:getLog(reqCallFunc)
end

-- 奖励预览弹板
function acZjqlVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjRewardSD"
    local td = acDxwjRewardSD:new()
	local curTurnIdx = self:getCurTurn()
	local rewardList = {
		self:getAcCfg("reward")[curTurnIdx].reward,
		self:getAcCfg("p1"),
	}
	local titleTb = {
		getlocal("ac_zjql_lb_rTitle1"),
		getlocal("ac_zjql_lb_rTitle2"),
	}
	local addDescTb = {
		getlocal("ac_zjql_lb_addDesc1"),
		getlocal("ac_zjql_lb_addDesc2"),
	}
    local initData = {
		type="zjql",
        layerNum = layerNum,
		width = 540,
		height = 564,
        titleStr = getlocal("super_weapon_challenge_reward_preview"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
		addDescTb = addDescTb
    }
    td:init(initData)
end