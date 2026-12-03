acJtkcdVoApi={
	
}

function acJtkcdVoApi:getAcVo()
	return activityVoApi:getActivityVo("jtkcd")
end

function acJtkcdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJtkcdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJtkcdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJtkcdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et and base.serverTime <= vo.st + 86400 * vo.acCfg.TotalWeeks * vo.acCfg.daysPerWeek then
		return false
	end
	return true
end

function acJtkcdVoApi:canReward()
	return false
end

function acJtkcdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJtkcdVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acJtkcdVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() >= acVo.acCfg.levelLimit then
			acVo.refreshTs = base.serverTime + 86400
			self:requestInitData()
		end
	end
end

-- 任务状态 0 未完成 1 已完成
function acJtkcdVoApi:getTaskState(acStage, taskIndex)
	local taskState = 0
	local vo=self:getAcVo()
	if vo.task and vo.task[acStage] and vo.task[acStage][taskIndex] then
		local taskInfo = vo.task[acStage][taskIndex]
		local taskCfg = vo.acCfg.taskList[acStage][taskIndex]
		if taskInfo[2] and taskInfo[2] >= taskCfg.limit then
			taskState = 1
		end
	end
	return taskState
end

-- 获取全部能够领取的进阶奖励
function acJtkcdVoApi:getAllCanGetAward()
	local awardTb = {}
	local vo=self:getAcVo()
	if vo.acCfg and vo.acCfg.rewardList then
		for k, v in pairs(vo.acCfg.rewardList) do
			local awardState = self:getAwardState(2, v)
			if awardState == 0 then
				table.insert(awardTb, v.r2)
			end
		end
	end
	return awardTb
end

-- 判断积分奖励是否可领取 0 可领取 1 已经领取 2 个人积分不足 3 军团积分不足 4 两个积分都不足 5 高级奖励战令没解锁
function acJtkcdVoApi:getAwardState(awardType, awardCfg, checkUnlock)  -- awardType=1 普通奖励  awardType=2 高级奖励
	local awardState = 2
	local vo=self:getAcVo()
	local awardIndex = awardCfg.index
	if vo.r and vo.r[awardIndex] then
		local awardStateTb = vo.r[awardIndex]
		if awardStateTb[awardType] == 1 then -- 已经领取
			awardState = 1
		else
			if vo.s >= awardCfg.needPersonalScore and vo.ainfo[1] >= awardCfg.needAllianceScore then -- 可领取
				awardState = 0
			elseif vo.s < awardCfg.needPersonalScore and vo.ainfo[1] >= awardCfg.needAllianceScore then -- 个人积分不足
				awardState = 2
			elseif vo.s >= awardCfg.needPersonalScore and vo.ainfo[1] < awardCfg.needAllianceScore then -- 军团积分不足
				awardState = 3
			else -- 两种积分都不足
				awardState = 4
			end
		end
		if checkUnlock == true and awardType == 2 and vo.u == 0 then -- 高级奖励战令没解锁
			awardState = 5
		end
	end
	return awardState
end

--判断自己是否在军团排行榜上
function acJtkcdVoApi:getSelfRankNum(rankList)
	local rankNum = 0
	local uid = playerVoApi:getUid()
	if rankList then
		for k,v in pairs(rankList) do
			if v and tonumber(v[1]) == uid then
				rankNum = k
			end
		end
	end
	return rankNum
end

-- 判断现在是活动的第几周
function acJtkcdVoApi:getAcStage()
	local vo=self:getAcVo()
	local curAcDays = math.floor(math.abs(G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / (24 * 3600)) + 1;
	return math.ceil(curAcDays/vo.acCfg.daysPerWeek)
end

-- 获取任务数据
function acJtkcdVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local acStage = self:getAcStage()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList[acStage]) do
		local cfg=v
		local info=vo.task[acStage][cfg.index]
		local sortIdx=cfg.index
		local taskAwardState = self:getTaskState(acStage, cfg.index)
		if taskAwardState == 1 then  -- 已经完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 0 then -- 没完成的
			sortIdx=cfg.index+10
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 购买弹板
function acJtkcdVoApi:openBuyDialog(layerNum, confirmCallBack)
	local td=acJtkcdBuyDialog:new()
    td:init(layerNum, confirmCallBack)
end

-- 初始化活动数据
function acJtkcdVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jtkcd then
            self:updateData(sData.data.jtkcd)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:jtkcd_refresh(requestCallBack)
end

-- 领取积分奖励
function acJtkcdVoApi:getReward(awardType, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jtkcd then
			self:updateData(sData.data.jtkcd)
			if sData.data.jtkcd.reward then
				FormatItem2(sData.data.jtkcd.reward,false,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:jtkcd_getReward(awardType, requestCallBack)
end

-- 排行榜数据
function acJtkcdVoApi:getRankData(callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jtkcd and sData.data.jtkcd.rank then
			self:updateData(sData.data.jtkcd)
			if callBack then
				callBack(sData.data.jtkcd, sData.data.jtkcd.rank)
			end
		end
	end
	socketHelper:jtkcd_getRankData(requestCallBack)
end

-- 本地服模拟直购 todo
function acJtkcdVoApi:zgTest(product_name, callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jtkcd then
			-- G_dadian2("ac_jtkcd_zg", 1) -- 买礼包打点
			self:updateData(sData.data.jtkcd)
			if callBack then
				callBack(type, sData.data.jtkcd)
			end
		end
	end
	socketHelper:jtkcd_zgTest(product_name, requestCallBack)
end