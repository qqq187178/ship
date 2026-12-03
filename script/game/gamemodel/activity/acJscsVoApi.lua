acJscsVoApi={
	
}

function acJscsVoApi:getAcVo()
	return activityVoApi:getActivityVo("jscs")
end

function acJscsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJscsVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.l then
		isToday=G_isToday(vo.l)
	end
	return isToday
end

function acJscsVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJscsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJscsVoApi:canReward()
	local hasReward = false
	if self:hasFreeTime() or self:canReward_tab2() == true then
		hasReward = true
	end
	return hasReward
end

function acJscsVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acJscsVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 抽奖道具的配置
function acJscsVoApi:getDrawPropCfg()
	local vo=self:getAcVo()
	local propCfg = FormatItem(vo.acCfg.drawProp)[1]
	return propCfg
end

-- 暴击道具的配置（金丝）
function acJscsVoApi:getCritPropCfg()
	local vo=self:getAcVo()
	local propCfg = FormatItem(vo.acCfg.critProp)[1]
	return propCfg
end

-- 某个任务的配置
function acJscsVoApi:getTaskCfg(k)
	local vo=self:getAcVo()
	local cfg = {}
	if vo and vo.acCfg and vo.acCfg.taskList then
		cfg = vo.acCfg.taskList[k]
	end
	return cfg
end

-- 当前的积分进度
function acJscsVoApi:getCurScore()
	local vo=self:getAcVo()
	local score = vo.p or 0
	return math.min(score, vo.acCfg.maxValue)
end

-- 某个任务的服务器数据
function acJscsVoApi:getTaskSData(k)
	local sData = {0, 0}
	local vo=self:getAcVo()
	if vo.task and vo.task[k] then
		sData = vo.task[k]
	end
	return sData
end

-- 获取任务数据
function acJscsVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=self:getTaskSData(k)
		local sortIdx=cfg.index
		local originIndex=k
		local taskAwardState = self:getTaskAwardState(k)
		if taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+10000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		elseif cfg.type == "zz2" then -- 循环抽奖任务置顶
			sortIdx=cfg.index+100
		else -- 其他的
			sortIdx=cfg.index+1000
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acJscsVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	local taskData = self:getTaskSData(k)
	local taskCfg = self:getTaskCfg(k)

	local taskSchedual = taskData[1]%taskCfg.value -- 进度
	local taskFinishNum = math.floor(taskData[1]/taskCfg.value) -- 任务完成次数
	local canGet = taskData[2] < taskFinishNum -- 领取状态
	if taskCfg.limit then
		canGet = taskData[2] < math.min(taskFinishNum, taskCfg.limit)
	end

	if taskCfg.limit and taskFinishNum >= taskCfg.limit then -- 完成次数达到最大
		if canGet then -- 奖励没领
			state = 1
		else
			state = 2
		end
	else -- 没完成呢
		if canGet then
			state = 1
		else
			state = 0
		end
	end
	return state
end

-- 已经抽过的免费次数
function acJscsVoApi:freeUsedTime()
	local usedFreeTime = 0
	local vo=self:getAcVo()
	if vo and vo.f then
		usedFreeTime = vo.f
	end
	return usedFreeTime
end

-- 剩余的免费次数
function acJscsVoApi:hasFreeTime()
	local hasFree = false
	local vo=self:getAcVo()
	local leftTime = 0
	if vo and vo.acCfg then
		local totalFreeTimes = vo.acCfg.dailyFree or 0-- 每天可以免费抽奖的总次数
		local hasDrawTime = self:freeUsedTime() -- 已经抽过的免费次数
		leftTime = totalFreeTimes - hasDrawTime
		hasFree = (leftTime > 0)
	end
	return hasFree, leftTime
end

-- 已经领取过的橙装的件数
function acJscsVoApi:getTimes()
	local num = 0
	local vo=self:getAcVo()
	if vo and vo.b and vo.b[2] then
		num = vo.b[2]
	end
	return num
end

-- 可领取的橙色军装数量
function acJscsVoApi:getCanGetTimes()
	local num = 0
	local vo=self:getAcVo()
	if vo and vo.b and vo.b[1] then
		num = vo.b[1]
	end
	return num
end

-- 判断能不能选择领取军装 0 积分不够 1 可以领
function acJscsVoApi:checkCanChooseAndGetReward()
	local state = 0
	local vo=self:getAcVo()
	local hasGotNum = self:getTimes() -- 已经领取过的橙装的件数
	local canGetNum = acJscsVoApi:getCanGetTimes() -- 可领取的橙色军装数量
	if hasGotNum < canGetNum then
		state = 1
	end
	return state
end

-- 是否有免费抽奖次数
function acJscsVoApi:canReward_tab1()
	return self:hasFreeTime()
end

-- 是否有任务奖励可领取
function acJscsVoApi:canReward_tab2()
	local hasReward = false
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		for k,v in pairs(vo.acCfg.taskList) do
			local taskCfg = vo.acCfg.taskList[k]
			if self:getTaskAwardState(taskCfg.index) == 1 then
				hasReward = true
				break
			end
		end
	end

	return hasReward
end

-- 勾没勾选使用金丝
function acJscsVoApi:getChecked()
	local vo=self:getAcVo()
	local cacheKey="ac_jscs_check"..playerVoApi:getUid()..vo.et
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acJscsVoApi:setCheckTb(checked)
	local vo=self:getAcVo()
	local cacheKey="ac_jscs_check"..playerVoApi:getUid()..vo.et
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey,checked==true and "true" or "false")
end

-- 刷新接口
function acJscsVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jscs then
			self:updateData(sData.data.jscs)
			if callback then
				callback()
			end
		end
	end
	socketHelper:jscs_refresh(realSwitchSubTab)
end

-- 抽奖
function acJscsVoApi:lottery(num, useProp, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jscs then
			self:updateData(sData.data.jscs)
			if callback then
				callback(sData)
			end
			-- 打点
			if num > 1 then
				G_dadian2("ac_jscs_lottery_ten", 1)
			elseif num == 1 and self:hasFreeTime() == false then
				G_dadian2("ac_jscs_lottery_one", 1)
			end
		end
	end
	socketHelper:jscs_lottery(num, useProp, realSwitchSubTab)
end

-- 领任务奖励
function acJscsVoApi:getTaskReward(taskIndex, canGetNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.jscs) 
			FormatItem2(sData.data.jscs.reward, true, true)	
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_jscs_task_"..taskIndex, canGetNum)
		end
	end
	socketHelper:jscs_task(taskIndex, requestCallBack)
end

-- 选择奖励
function acJscsVoApi:select(tag, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jscs then
			self:updateData(sData.data.jscs)
			if callback then
				callback(sData)
			end
			-- 打点
			if tag then
				G_dadian2("ac_jscs_lottery_select_"..tag, 1)
			end
		end
	end
	socketHelper:jscs_select(tag, realSwitchSubTab)
end

-- 抽奖记录弹板
function acJscsVoApi:showLog(layerNum, parent)
    local function showDialog(data)
        local td = acJscsLogDialog:new()
        td:init(layerNum, parent, data)
	end
	
	local function requestCallBack(fn, data)
		local log = {}
        local ret, sData = base:checkServerData(data)
		if ret == true then
			if sData.data.report then
				log = sData.data.report
			end
            showDialog(log)
        end
    end
    socketHelper:jscs_log(requestCallBack)
end

-- 军装 奖池预览弹板
function acJscsVoApi:showPreviewSD(layerNum, parent)
	local vo=self:getAcVo()
    local function showDialog()
		local td = acJscsDisplaySD:new()
		local rewardTb = FormatItem(vo.acCfg.pool, nil, true)
        td:init(layerNum, parent, rewardTb)
    end
    showDialog()
end

-- 选择奖励弹板
function acJscsVoApi:showSelectSD(layerNum, parent, callBack)
	local btnStr = getlocal("confirm")
	local state = self:checkCanChooseAndGetReward()
	if state == 0 then -- 积分不够
		btnStr = getlocal("confirm")
	elseif state == 1 then -- 没领过军装但是进度值够了
		btnStr = getlocal("daily_scene_get")
	end

    local function showDialog()
		local td = acJscsSelectSD:new()
        td:init(layerNum, parent, btnStr, callBack)
    end
    showDialog()
end