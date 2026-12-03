acJnttVoApi={
	
}

function acJnttVoApi:getAcVo()
	return activityVoApi:getActivityVo("jntt")
end

function acJnttVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJnttVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJnttVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJnttVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJnttVoApi:canReward()
	local hasReward = false
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		for i = 1, #vo.acCfg.taskList do
			hasReward = self:checkHasRewardByDay(i)
			if hasReward == true then
				break
			end
		end
	end
	if self:checkCanGetBoxReward() == true then
		hasReward = true
	end
	return hasReward
end

function acJnttVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acJnttVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 领奖时间的字符串
function acJnttVoApi:getRewardTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		local beginTime = G_getWeeTs(vo.st) + (vo.acCfg.taskDays * 86400)
		str = getlocal("activity_time",{G_getDataTimeStr(beginTime), G_getDataTimeStr(vo.acEt)})
	end

	return str
end

-- 宝箱领取时间倒计时
function acJnttVoApi:getLeftTime()
	local vo = self:getAcVo()
	local lefttime = 0
	if vo and vo.st and vo.acCfg then
		local getTime = G_getWeeTs(vo.st) + (vo.acCfg.taskDays * 86400) -- 领奖开始时间
		lefttime = math.max(getTime - base.serverTime, 0)
	end
	return lefttime
end

-- 判断到没到领奖期
function acJnttVoApi:checkGetRewardTime()
	local vo=self:getAcVo()
	local get = false
	local acDays = self:getAcDays() -- 当前是活动的第几天
	if acDays > vo.acCfg.taskDays then
		get = true
	end
	return get
end

-- 总积分值
function acJnttVoApi:getTotalScore()
	local score = 0
	local vo=self:getAcVo()
	if vo and vo.s then
		score = vo.s
	end
	return score
end

-- 每可以领取一个宝箱需要的积分值
function acJnttVoApi:getNeedScore()
	local vo=self:getAcVo()
	local need = {}
	if vo and vo.acCfg then
		need = vo.acCfg.boxNeedScore
	end
	return need
end

-- 当前可领取宝箱的个数
function acJnttVoApi:getCurBoxNum()
	local vo=self:getAcVo()
	if vo == nil then
		return 0
	end
	local boxNum = 0
	local curScore = self:getTotalScore() or 0 -- 总积分值
	local leftScore = 0
	local needScore = 0
	local needScoreCfg = self:getNeedScore()
	local getBoxNum = vo.b or 0 -- 已经领过的宝箱的个数
	if #needScoreCfg == 1 then
		boxNum = math.floor(curScore/needScoreCfg[1])
		leftScore = curScore - boxNum * needScoreCfg[1]
		needScore = needScoreCfg[1]
	elseif #needScoreCfg > 1 then
		local tmpNeed = 0
		for i = 1, #needScoreCfg do
			tmpNeed = tmpNeed + needScoreCfg[i]
			needScore = needScoreCfg[i]
			if tmpNeed <= curScore then
				boxNum = boxNum + 1
				leftScore = curScore - needScoreCfg[i]
			end
		end

		if leftScore >= needScoreCfg[#needScoreCfg] then
			local leftNum = math.floor(leftScore/needScoreCfg[#needScoreCfg])
			boxNum = boxNum + leftNum
			leftScore = leftScore - needScoreCfg[#needScoreCfg] * leftNum
		end
	end

	return math.max(boxNum-getBoxNum, 0), needScore, leftScore
end

-- 当前是活动的第几天
function acJnttVoApi:getAcDays()
	local vo=self:getAcVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end

-- 某项任务的服务器数据
function acJnttVoApi:getTaskSData(day, groupIndex, taskIndex)
	local vo=self:getAcVo()
	local data = {0, 0}
	if vo.task and vo.task[day] and vo.task[day][groupIndex] then
		data = vo.task[day][groupIndex][taskIndex]
	end
	return data
end

function acJnttVoApi:getAcProp(isUp)
	local pCfg = {jntt={p1=1}}
	return FormatItem(pCfg)[1]
end

-- 所有的任务配置数据
function acJnttVoApi:getAllTaskCfg()
	local vo=self:getAcVo()
	local tasks = {}
	if vo and vo.acCfg and vo.acCfg.taskList then
		tasks = vo.acCfg.taskList
	end
	return tasks
end

-- 某项任务的配置数据
function acJnttVoApi:getTaskCfg(day, groupIndex, taskIndex)
	local allTask = self:getAllTaskCfg()
	local cfg
	if allTask[day] and allTask[day][groupIndex] then
		cfg = allTask[day] and allTask[day][groupIndex][taskIndex]
	end
	return cfg
end

-- 某天某一组的某个任务的奖励状态 0 未完成 1 可领取但是没领取 2 完成了
function acJnttVoApi:getTaskAwardState(day, groupIndex, k) -- 第几个任务
	local state = 0
	local sData = self:getTaskSData(day, groupIndex, k)
	if sData then
		local taskCfg = self:getTaskCfg(day, groupIndex, k)
		local taskSchedual = math.min(sData[1], taskCfg.value) -- 进度
		local taskFinishNum = math.floor(sData[1]/taskCfg.value) -- 任务完成次数
		local canGet = sData[2] < taskFinishNum -- 领取状态
		if sData[2] == 1 then
			state = 2
		else
			if canGet then
				state = 1
			else
				state = 0
			end
		end

	end
	return state
end

-- 获取任务数据
function acJnttVoApi:getAllTaskInfo(day, groupIndex)
	local vo=self:getAcVo()
	local tb={}
	local allTask = self:getAllTaskCfg()[day][groupIndex]
	for k,v in pairs(allTask) do
		local cfg=v
		local info=self:getTaskSData(day, groupIndex, k)
		local sortIdx=cfg.index
		local originIndex=k
		local taskAwardState = self:getTaskAwardState(day, groupIndex, k)
		if taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断某天某组是否有奖励可领取
function acJnttVoApi:checkHasRewardByDayAndGroup(day, groupIndex)
	local vo=self:getAcVo()
	local hasReward = false
	local tasks = self:getAllTaskCfg()
	for i = 1, #tasks[day][groupIndex] do
		local taskState = self:getTaskAwardState(day, groupIndex, i)
		if taskState == 1 then
			hasReward = true
			break
		end
	end
	return	hasReward
end

-- 判断某天是否有可领取的奖励
function acJnttVoApi:checkHasRewardByDay(day)
	local vo=self:getAcVo()
	local hasReward = false
	local tasks = self:getAllTaskCfg()
	for i = 1, #tasks[day] do
		if self:checkHasRewardByDayAndGroup(day, i) == true then
			hasReward = true
			break
		end
	end
	return	hasReward
end

-- 宝箱奖励配置
function acJnttVoApi:getBoxRewardCfg()
	local vo=self:getAcVo()
	local rdTb = {}
	if vo and vo.acCfg then
		rdTb = FormatItem(vo.acCfg.boxReward, nil, true)
		if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version == 10 or vo.acCfg.version >= 11) and vo.buyed and vo.buyed == true then
			rdTb = FormatItem(vo.acCfg.boxReward2, nil, true)
		end
	end
	return rdTb
end

-- 判断宝箱奖励是否可领取
function acJnttVoApi:checkCanGetBoxReward()
	local canGet = false
	local boxNum = self:getCurBoxNum()
	if boxNum > 0 and self:checkGetRewardTime() == true then -- 有可领取的宝箱并且到了领奖期
		canGet = true
	end
	return canGet
end

-- 刷新
function acJnttVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jntt then
			self:updateData(sData.data.jntt)
            if callBack then
            	callBack()
            end
        end
		if ret == true and sData.data.userairship then
			require("luascript/script/game/gamemodel/warAirShip/warAirShipVoApi")
			warAirShipVoApi:initData(sData.data.userairship)
		end
    end
	socketHelper:jntt_refresh(requestCallBack)
end

-- 领任务奖励
function acJnttVoApi:taskReward(day, groupIndex, taskIndex, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jntt then
			self:updateData(sData.data.jntt)
			G_dadian2("ac_jntt_taskReward_"..day.."_"..groupIndex.."_"..taskIndex, 1) -- 打点
			FormatItem2(sData.data.jntt.reward,true,true)
            if callBack then
            	callBack()
            end
        end
	end
	socketHelper:jntt_getTaskReward(day, groupIndex, taskIndex, requestCallBack)
end

-- 领宝箱奖励
function acJnttVoApi:boxReward(num, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jntt then
			self:updateData(sData.data.jntt)
			G_dadian2("ac_jntt_boxReward", num) -- 打点（宝箱数量）
			FormatItem2(sData.data.jntt.reward,true,true)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:jntt_getBoxReward(requestCallBack)
end

-- 金牛踏蹄主界面
function acJnttVoApi:showDialog(layerNum, refreshCallFunc)
	local vo = acJnttVoApi:getAcVo()
	local acTitle="activity_jntt_title"
	if vo and vo.acCfg and vo.acCfg.version == 2 then
		acTitle = "activity_jntt_title"
	elseif vo and vo.acCfg and vo.acCfg.version == 3 then
		acTitle = "activity_jntt_title_v3"
	elseif vo and vo.acCfg and vo.acCfg.version == 6 then
		acTitle = "activity_jntt_title_v6"
	elseif vo and vo.acCfg and vo.acCfg.version == 7 then
		acTitle = "activity_jntt_title_v7"
	elseif vo and vo.acCfg and vo.acCfg.version == 8 then
		acTitle = "activity_jntt_title_v8"
	elseif vo and vo.acCfg and vo.acCfg.version == 9 then
		acTitle = "activity_jntt_title_v9"
	elseif vo and vo.acCfg and vo.acCfg.version >= 10 then
		acTitle = "activity_jntt_title_v"..vo.acCfg.version
	end
	local hdzStr = zdyhdzVoApi:getAcNameByKey("jntt")
	if hdzStr and hdzStr ~= "" then
		acTitle = hdzStr
	end
	local openDialog=acJnttDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

--宝箱奖励展示小面板
function acJnttVoApi:showRewardSDialog(layerNum,clickCallBack)
	local showReward = self:getBoxRewardCfg()
	if showReward then
		local num = self:getCurBoxNum() -- 可领取的宝箱数量
		local btnStr,desStr
		local flag = self:checkCanGetBoxReward()
		local btnEnabled = true
        if flag == true then
			btnStr = getlocal("activity_fqdzz_get", {num})
		else
			btnStr = getlocal("confirm")
			if self:checkGetRewardTime() == false then
				btnStr = getlocal("ac_zcrw_btnStr1")
				btnEnabled = false
			end
		end
		desStr = " "
		local function getCallBack()
			if clickCallBack then
				clickCallBack()
			end
		end
		local function backFun()
			if self:checkCanGetBoxReward() == true then
				self:boxReward(num, getCallBack)
	        end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJnttRewardSDialog"
		local rewardS=acJnttRewardSDialog:new()
		local vo = self:getAcVo()
		if  vo and vo.version == 6 then 
			rewardS:init(getlocal("ac_jntt_v6_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		elseif  vo and vo.version == 7 then 
			rewardS:init(getlocal("ac_jntt_v7_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		elseif  vo and (vo.version == 8 or vo.version == 9)then 
			rewardS:init(getlocal("ac_jntt_v8_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		elseif  vo and (vo.version == 10 or vo.version == 11)then 
			rewardS:init(getlocal("ac_jntt_v9_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		elseif  vo and (vo.version == 12 or vo.version == 13)then 
			rewardS:init(getlocal("ac_jntt_v10_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		elseif vo and vo.acCfg and vo.acCfg.version and vo.acCfg.version >= 11 then
			rewardS:init(getlocal("ac_jntt_v13_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		else
			rewardS:init(getlocal("ac_jntt_lb2"),desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
		end
	end
end

-- 本地服模拟直购
function acJnttVoApi:zgTest(product_name, callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jntt then
			self:updateData(sData.data.jntt)
			if callBack then
				callBack(type, sData.data.jntt)
			end
		end
	end
	socketHelper:jntt_zgTest(product_name, requestCallBack)
end

