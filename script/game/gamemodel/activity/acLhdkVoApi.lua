acLhdkVoApi={
	helpLogTb = {},
	lastRequireT = nil,
	lastShotTotalNum = nil
}

function acLhdkVoApi:getAcVo()
	return activityVoApi:getActivityVo("lhdk")
end

function acLhdkVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLhdkVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLhdkVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

-- 活动时间的字符串
function acLhdkVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acLhdkVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime > vo.st and base.serverTime<(vo.et - 86400) then -- 最后一天是领奖期
		return false
	end
	return true
end

function acLhdkVoApi:canReward()
	local vo=self:getAcVo()
	if vo == nil or activityVoApi:isStart(vo) == false then
		return false
	end

	local hasTaskR1 = acLhdkVoApi:checkHasTab2R1() -- 有累计任务奖励
	if hasTaskR1 == true then
		do return true end
	end

    local hasTaskR2 = acLhdkVoApi:checkHasTab2R2() -- 有每日任务奖励
	if hasTaskR2 == true then
		do return true end
	end
	return false
end

-- 累计任务奖励
function acLhdkVoApi:checkHasTab2R1()
	local r1Flag = false
	local taskAllCfg = self:getAcCfg("sTaskList")
    local stageNum = #taskAllCfg
	local taskAllInfo = self:getTotalTaskData()

    for i=1, stageNum do -- 关键进度节点
        local singleCfg = taskAllCfg[i]
        local need = singleCfg.value
        local taskInfo = taskAllInfo and taskAllInfo[i] or {0, 0}
        if need > taskInfo[1] or (taskInfo[2] > 0) then -- 没完成或者领过奖励的
        else
			local selfGoal = self:getSelfTotalShotNum() -- 个人进球次数的限制
			if selfGoal >= taskAllCfg[i].pLimit then
				r1Flag = true
				do break end
			end
        end
    end

	return r1Flag
end

-- 每日任务奖励
function acLhdkVoApi:checkHasTab2R2()
	local r2Flag = false
	local vo=self:getAcVo()
	if vo and vo.taskList and vo.taskids then
		for k, v in pairs(vo.taskids) do
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 1 then -- 可领奖的
				r2Flag = true
				do break end
			end
		end
	end
	return r2Flag
end

function acLhdkVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动配置
function acLhdkVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 活动道具数量
function acLhdkVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

function acLhdkVoApi:addAcItem(key, addValue)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getAcItemNum(key)
	if vo[key] then
		vo[key] = oldNum + addValue
	else
		vo[key] = addValue
	end
end

-- 两个服的比赛信息
function acLhdkVoApi:getPKInfo()
	local vo=self:getAcVo()
	if vo and vo.sl and vo.sr then
		return vo.sl, vo.sr
	end
end

-- 累计进球任务信息
function acLhdkVoApi:getTotalTaskData()
	local tData = {}
	local vo=self:getAcVo()
	if vo and vo.sTaskList then
		tData = vo.sTaskList
	end
	return tData
end

-- 个人当前进球次数
-- function acLhdkVoApi:getSelfGoal()
-- 	local goalNum = 0
-- 	local vo=self:getAcVo()
-- 	if vo and vo.personalGoal then
-- 		goalNum = vo.personalGoal
-- 	end
-- 	return goalNum
-- end

-- 当前时间是活动第几天
function acLhdkVoApi:getCurrentDay()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400) + 1
		return day
	end
	return 0
end

-- 获取某天的射门次数
function acLhdkVoApi:getCurGoalNum(day)
	local curDay = self:getCurrentDay()
	local shotNum = 0
	local dayKey
	if day then
		dayKey = tostring(day)
	elseif curDay > 0 then
		dayKey = tostring(curDay)
	end
	local acVo = self:getAcVo()
	if dayKey and acVo and acVo.personalGoal and acVo.personalGoal[dayKey] then
		shotNum = acVo.personalGoal[dayKey]
	end
	return shotNum
end

-- 获取当前全服的累计进球数
function acLhdkVoApi:getTotalShotNum()
	local numAll = 0
	local taskInfo=self:getTotalTaskData()
	for k, v in pairs(taskInfo) do
		if numAll < v[1] then
			numAll = v[1]
		end
	end
	return numAll
end

-- 随机出来的每日任务数据
function acLhdkVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local taskInfo = {}
	local allTaskCfg = self:getAcCfg("taskList")
	if vo and vo.taskList and vo.taskids then
		for k, v in pairs(vo.taskids) do
			local cfg = allTaskCfg[v]

			local info=vo.taskList[k]
			local sortIdx=cfg.index
			local originIndex=k
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 2 then  -- 完成的
				sortIdx=cfg.index+1000
			elseif taskAwardState == 1 then -- 可领奖的
				sortIdx=cfg.index+10
			else -- 其他的
				sortIdx=cfg.index+100
			end
			table.insert(taskInfo, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex, sIndex=k})
		end
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(taskInfo, sortFun)

	return taskInfo
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acLhdkVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	local allTaskCfg = self:getAcCfg("taskList")
	if vo and vo.taskList and vo.taskList[k] and vo.taskids[k] then
		local tid = vo.taskids[k]
		local taskData = vo.taskList[k]

		local taskCfg = allTaskCfg[tid]

		if taskData[1] >= taskCfg.value then --已经完成的
			if taskData[2] > 0 then -- 奖励已领取
				state = 2
			else
				state = 1
			end
		else -- 进度不够
			state = 0
		end
	end
	return state
end

-- 自己已经助力过的求助信息
function acLhdkVoApi:getHelpFlagByKey(key)
	return self.helpLogTb[key]
end

function acLhdkVoApi:setHelpFlagByKey(key)
	self.helpLogTb[key] = 1
end

-- 同一次踢球上次的请求助力时间
function acLhdkVoApi:getLastRequireTime()
	return self.lastRequireT
end

function acLhdkVoApi:setLastRequireTime()
	self.lastRequireT = base.serverTime
end

-- 自己踢球的总次数
function acLhdkVoApi:getSelfTotalShotNum()
	local num = 0
	local vo=self:getAcVo()
	if vo and vo.totalShootTimes then
		num = vo.totalShootTimes
	end
	return num
end

-- 上次踢球的总次数 （用于求助消息发送之前的判断）
function acLhdkVoApi:getLastTotalShotNum()
	return self.lastShotTotalNum
end

function acLhdkVoApi:setLastTotalShotNum()
	self.lastShotTotalNum = self:getSelfTotalShotNum()
end

-- 获取服务器列表
function acLhdkVoApi:getSList()
	local ztb = {}
	G_getServerCfgFromHttp(true)
	local allServers=serverCfg.allserver
	for c,allserver in pairs(allServers) do
		if allserver and SizeOfTable(allserver)>0 then
			for k,v in pairs(allserver) do
				if v.zoneid then
					table.insert(ztb, tonumber(v.zoneid))
				end
			end
		end
	end

	return ztb
end

-- 获取自己服的名字和对方服务器名字
function acLhdkVoApi:getServerNames()
	local selfName = ""
	local otherName = ""
	local zoneId=base.curZoneID -- 自己所在区服
	local vo = self:getAcVo()

	selfName = GetServerNameByID(zoneId)

	if vo and vo.other then
		otherName = GetServerNameByID(vo.other)
	end

	return selfName, otherName
end

-- 刷新数据
function acLhdkVoApi:requestInitData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.lhdk)

			if callback then
				callback()
			end
		end
	end
	-- local zlist = self:getSList()
	local zlist = {}
	socketHelper:lhdk_refresh(requestCallBack, zlist)
end

-- 射门
function acLhdkVoApi:shoot(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.lhdk and sData.data.lhdk.reward then
				FormatItem2(sData.data.lhdk.reward, true, true)
			end

			self:updateData(sData.data.lhdk)

			if sData.data.lhdk and sData.data.lhdk.win ~= nil and callback then
				callback(sData.data.lhdk.win)
			end
		end
	end
	socketHelper:lhdk_shoot(requestCallBack)
end

-- 助力
function acLhdkVoApi:help(callback, uid)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.lhdk.reward then
				FormatItem2(sData.data.lhdk.reward, true, true)
			end

			self:updateData(sData.data.lhdk)

			-- 打点
			G_dadian2("ac_lhdk_help", 1)

			if callback then
				callback()
			end
		end
	end
	socketHelper:lhdk_help(requestCallBack, uid)
end

-- 领任务奖励 taskType 1：随机任务  2：全服任务 
function acLhdkVoApi:getTReward(callback, taskType, tid)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.lhdk and sData.data.lhdk.reward then
				FormatItem2(sData.data.lhdk.reward, true, true)
			end

			self:updateData(sData.data.lhdk)

			-- 打点
			if taskType == 1 then
				G_dadian2("ac_lhdk_dailyTask_"..tid, 1)
			elseif taskType == 2 then
				G_dadian2("ac_lhdk_serverTask_"..tid, 1)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:lhdk_task(requestCallBack, taskType, tid)
end

function acLhdkVoApi:showMainDialog(layerNum, closeCallFunc)
	if self:acIsStop() == true then
		G_showTipsDialog(getlocal("acOver"))
		do return end
	end
	local function refreshFunc()
		local acTitle="activity_lhdk_title"
		require("luascript/script/game/scene/gamedialog/activityAndNote/acLhdkDialog")
		local openDialog=acLhdkDialog:new(closeCallFunc)
		local tabTb ={getlocal('ac_lhdk_tab1'),getlocal('ac_lhdk_tab2')}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
		sceneGame:addChild(vd,layerNum+1)
	end
	self:requestInitData(refreshFunc)
end

-- 连胜奖励展示
function acLhdkVoApi:showRewardSD(layerNum, rCfgData, titleStr, width, height, botDesc, bgPic, bgRect, cellH, closePic, titleY)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhkdRewardSD"
	local td = acLhkdRewardSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = width, height = height, dataTb={botDesc=botDesc, rCfg=rCfgData, bgPic=bgPic, bgRect=bgRect, cellH=cellH, closePic=closePic, titleY=titleY}}
	td:init(params)
end

-- 踢球的奖励展示
function acLhdkVoApi:showRewardArrSD(layerNum, titleStr, width, height, bgPic, bgRect, closePic, titleY)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhkdRewardArrSD"
	local td = acLhkdRewardArrSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = width, height = height, dataTb={bgPic=bgPic, bgRect=bgRect, closePic=closePic, titleY=titleY}}
	td:init(params)
end

-- 邀请助力弹板
function acLhdkVoApi:showRequireHelpSD(layerNum, titleStr, shareCallFunc, width, height, bgPic, bgRect, closePic, titleY)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhdkShareSD"
	local td = acLhdkShareSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = width, height = height, dataTb={bgPic=bgPic, bgRect=bgRect, closePic=closePic, titleY=titleY, shareCallFunc=shareCallFunc}}
	td:init(params)
end

function acLhdkVoApi:clearAll()
	self.helpLogTb = {}
	self.lastRequireT = nil
	self.lastShotTotalNum = nil
end