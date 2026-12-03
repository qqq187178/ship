acGdxyVoApi={
	log = {}, -- 税
	log2 = {} -- 道具回收的收入
}

function acGdxyVoApi:getAcVo()
	return activityVoApi:getActivityVo("gdxy")
end

function acGdxyVoApi:clearAll()
end

function acGdxyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGdxyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGdxyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		return false
	end
	return true
end

function acGdxyVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	local hasR = self:checkHasTaskR()
	if hasR == true then -- 任务奖励
		do return true end
	end

	local schR = self:checkHasSchReward() -- 进度奖励
	if schR == true then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acGdxyVoApi:getTimeStr()
	local str="" -- 活动时间
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acGdxyVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前配置的外观版本
function acGdxyVoApi:getAppear()
	local appearValue = 1
	local vo=self:getAcVo()
	if vo and vo.appear then
		appearValue = vo.appear
	end
	return appearValue
end


-- 当前是活动开启的第几天
function acGdxyVoApi:getCurDay()
	local vo=self:getAcVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end

function acGdxyVoApi:addPropNum(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getAcItemNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 活动道具数量
function acGdxyVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

-- 积分值
function acGdxyVoApi:getCurScore()
	local prop = FormatItem(self:getAcCfg("pp"))[1]
	local num = self:getAcItemNum(prop.key)
	return num
end

-- 获取任务的配置
function acGdxyVoApi:getAcTaskCfg(dayIdx)
	if dayIdx then
		return self:getAcCfg("taskList")[dayIdx]
	else
		return self:getAcCfg("taskList")
	end
end

-- 判断某个成就任务可以领奖的状态 0  可领奖  1  未完成   2  已领取
function acGdxyVoApi:getTaskStatus(dayIdx, taskIndex)
	local vo = self:getAcVo()
	local status = 1
	local finishNum -- 任务进度
	local taskSInfo
	if vo and vo.task and vo.task and vo.task[dayIdx] and vo.task[dayIdx][taskIndex] then
		taskSInfo = vo.task[dayIdx][taskIndex]
	end
	if taskSInfo then
		local tCfg = self:getAcTaskCfg(dayIdx)[taskIndex]
		local needFinishNum = tCfg.p
		finishNum = taskSInfo[1]
		local getRFlag = taskSInfo[2]
		if getRFlag == 1 then -- 领完奖了
			status = 2
		elseif getRFlag == 0 and finishNum >= needFinishNum then -- 完成任务没领奖
			status = 0
		end
	end
	return status, finishNum
end

-- 判断是不是有任务的奖励可以领取
function acGdxyVoApi:checkHasTaskR()
	local hasReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true and vo.acCfg then
		local dayMax = #vo.acCfg.taskList
		for i = 1, dayMax, 1 do
			local taskData, hasR = self:getAcTaskInfo(i)
			if hasR then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 任务的数据
function acGdxyVoApi:getAcTaskInfo(dayIdx)
	local allTaskCfg = self:getAcTaskCfg(dayIdx)
	local taskData = {}
	local hasR = false -- 是不是有没领的奖励
	for k, v in pairs(allTaskCfg) do
		local taskIndex = k
		local tStatus, finishNum = self:getTaskStatus(dayIdx, taskIndex)
		local sortIndex = tStatus*1000 + taskIndex -- 排序用的
		table.insert(taskData, {tCfg=v, tIndex=taskIndex, sortIndex=sortIndex, tStatus=tStatus, finishNum=finishNum})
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

-- 某天的任务解锁了没
function acGdxyVoApi:checkTaskUnlock(dayIdx)
	local isUnlock = false
	local curDay = acGdxyVoApi:getCurDay()
	return dayIdx <= curDay
end

function acGdxyVoApi:checkHasSchReward()
	local vo=self:getAcVo()
	local flag = false
	if vo and activityVoApi:isStart(vo) == true and vo.acCfg then
		local schCfg = self:getAcCfg("progList")
		for i = 1, #schCfg, 1 do
			local status = self:getSchRewardStatus(i)
			if status == 1 then
				flag = true
				do break end
			end
		end
	end
	return flag
end

-- 进度奖励 0 进度不够 1 可领取 2 已领取
function acGdxyVoApi:getSchRewardStatus(i)
	local vo=self:getAcVo()

	local status = 0
	local boxCfg = self:getAcCfg("progList")[i]
	local curScore = self:getCurScore()
	
	local idx = vo.c or 0 -- 当前领到第几个奖励
	if curScore >= boxCfg.n then
		if idx < i then
			status = 1
		else
			status = 2
		end
	end

	return status
end

-- 抽奖道具
function acGdxyVoApi:getCostProp()
	local vo = self:getAcVo()
	return FormatItem(self:getAcCfg("dp"))[1]
end

function acGdxyVoApi:getCostPropOwnNum()
	local prop = self:getCostProp()
	local num = self:getAcItemNum(prop.key)
	return num
end

-- 奖励选择信息
function acGdxyVoApi:getChooseR()
	local vo = self:getAcVo()
	local rInfo = nil
	if vo and vo.l and vo.l[1] then
		rInfo = vo.l
	end
	return rInfo
end

function acGdxyVoApi:getCostPropNum(idx)
	local cfg = self:getAcCfg(cost)
	-- 当前选的是哪种奖励
	local chooseIdx = 1
	local selectInfo = self:getChooseR()
	if selectInfo then
		chooseIdx = selectInfo[1]
	end
	return cfg.cost[chooseIdx][idx]
end

-- 跳过动画
function acGdxyVoApi:getJumpEffFlag()
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acGdxy_jumpEffFlag".."_"..vo.st
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acGdxyVoApi:setJumpEffFlag(flagValue)
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acGdxy_jumpEffFlag".."_"..vo.st

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

function acGdxyVoApi:getLotteryPercentList()
	local bRet = {}
	local function produceHandler(prop, percent, titltId)
		local list = FormatItem(prop, nil, true)
		for k, v in pairs(list) do
			if percent[k] then
				local vo = {v, percent[k]}
				if k == 1 then
					vo[3] = "gdxy_title"..titltId
				end
				table.insert(bRet, vo)
			end
		end
	end
	-- 每个奖池 第一行 有一个小标题, 按idx取文字
	produceHandler(self:getAcCfg("p1"), self:getAcCfg("p1Rate"), 1)
	return bRet
end

function acGdxyVoApi:formatActionData(data)
	local bRet = {}
	local rwdCfg = FormatItem(self:getAcCfg("p1"), nil, true)
	local mapCfg = {}
	for k, v in pairs(rwdCfg) do
		mapCfg[v.type.."_"..v.key] = k
	end
	for k, v in pairs(data) do
		local item = FormatItem(v, nil, true)[1]
		local index = mapCfg[item.type.."_"..item.key]
		if index then
			table.insert(bRet, {mapCfg[item.type.."_"..item.key], v})
		else
			table.insert(bRet, {1, v})
		end
	end
	return bRet
end

-- 抽奖记录
function acGdxyVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.log then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:gdxy_rLog(requestCallBack)
end

-- 选择奖励
function acGdxyVoApi:choose(gIdx, rIdx, callBack)
    local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.gdxy then
            self:updateData(sData.data.gdxy)
        end
		if callBack then
            callBack()
        end
	end
    socketHelper:gdxy_choose(gIdx, rIdx, requestCallBack)
end

-- 抽奖
function acGdxyVoApi:lottery(num, callBack)
    local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		-- if sData.data.reward then
        --     FormatItem2(sData.data.reward, true, true)
		-- end
		if sData.data.reward then
			actionData = self:formatActionData(sData.data.reward)
		end
		if sData.data.gdxy then
            self:updateData(sData.data.gdxy)
        end
		if callBack then
            callBack(actionData, sData.data)
        end
	end
    socketHelper:gdxy_lottery(num,requestCallBack)
end

-- 任务奖励
function acGdxyVoApi:getTaskReward(dayIdx, tIndex, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.gdxy then

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.gdxy)

			if callback then
				callback()
			end

			eventDispatcher:dispatchEvent("gdxy.uiRefresh",{})
		end
	end
	socketHelper:gdxy_task(realSwitchSubTab)
end

-- 领积分进度奖励
function acGdxyVoApi:scoreReward(rIdx, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.gdxy then
				self:updateData(sData.data.gdxy)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:gdxy_receive(rIdx, reqCallBack)
end

-- 抽奖记录
function acGdxyVoApi:showLogSD(data, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acGdxyLogSD"
    local td = acGdxyLogSD:new(data)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_log"), width = 540, height = 610}
    td:init(params)
end

-- 选择奖励弹板
function acGdxyVoApi:showSelectRewardSD(layerNum,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acGdxySelectRewardSD"
    local td = acGdxySelectRewardSD:new()
    local titleStr = getlocal("ac_concharge_lab2")
    local params = {width = 540, height = 830, layerNum = layerNum, titleStr = titleStr, selectCallBack=callBack}
    td:init(params)
end