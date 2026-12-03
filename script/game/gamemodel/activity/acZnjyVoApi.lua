acZnjyVoApi={
	
}

function acZnjyVoApi:getAcVo()
	return activityVoApi:getActivityVo("znjy")
end

function acZnjyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZnjyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZnjyVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZnjyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZnjyVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo and vo.p and vo.p.p and vo.task then
		if acZnjyVoApi:checkCanDraw() == true and vo.p.p > 0 then -- 开奖期并且红包数量大于0
			canReward = true
		end
		for k,v in pairs(vo.acCfg.taskList) do -- 任务奖励
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 1 then -- 可领奖的
				canReward = true
				break
			end
		end
	end
	return canReward
end

function acZnjyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 跨天刷新
-- function acZnjyVoApi:refresh()
-- 	local acVo = self:getAcVo()
-- 	if acVo ~= nil then
-- 		local function updateRefreshTs( )
-- 			acVo.refreshTs = base.serverTime + 86400
-- 		end
-- 		self:requestInitData(updateRefreshTs)		
-- 	end
-- end

-- 活动时间的字符串
function acZnjyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 抽奖时间的字符串
function acZnjyVoApi:getTimeStr1()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st + vo.acCfg.taskDays * 86400, vo.et)
	end
	return str
end

-- 是否到了能抽奖的时间
function acZnjyVoApi:checkCanDraw()
	local canDraw = false
	local vo = self:getAcVo()
	if base.serverTime >= vo.st + vo.acCfg.taskDays * 86400 then
		canDraw = true
	end
	return canDraw
end

-- 1-5的字图数量
function acZnjyVoApi:getWordNumTb(word)
	local tb = {0, 0, 0, 0, 0}
	local vo = self:getAcVo()
	if vo and vo.p then
		for i=1, 5 do
			if vo.appear == 1 or vo.appear == 2 then -- appear1 : 1 - 5; appear2 : 7 - 11
				local wordIndex = (vo.appear - 1) * 6 + i
				tb[i] = vo.p["znjy_p"..wordIndex]
			end
		end
	end
	if word then
		return tb[word]
	else
		return tb
	end

end

function acZnjyVoApi:getWordNumTb3(word)
	local tb = {0, 0, 0, 0, 0,0}
	local vo = self:getAcVo()
	if vo and vo.p then
		for i=1, 6 do
			 local wordIndex = (vo.appear - 1) * 6 + i
			 tb[i] = vo.p["znjy_p"..wordIndex]
		end
	end
	if word then
		return tb[word]
	else
		return tb
	end

end

function acZnjyVoApi:getWordNumTb4(word)
	local tb = {0, 0, 0, 0, 0,0}
	local vo = self:getAcVo()
	if vo and vo.p then
		for i=1, 6 do
			 local wordIndex = 19 + i
			 tb[i] = vo.p["znjy_p"..wordIndex]
		end
	end
	if word then
		return tb[word]
	else
		return tb
	end

end

function acZnjyVoApi:getWordNumTb5(word)
	local tb = {0, 0, 0, 0, 0}
	local vo = self:getAcVo()
	if vo and vo.p then
		for i=1, 5 do
			 local wordIndex = 26 + i
			 tb[i] = vo.p["znjy_p"..wordIndex] or 0
		end
	end
	if word then
		return tb[word]
	else
		return tb
	end

end

function acZnjyVoApi:getWordNumTb6(word)
	local tb = {0, 0, 0, 0, 0}
	local vo = self:getAcVo()
	if vo and vo.p then
		for i=1, 5 do
			 local wordIndex = 32 + i
			 tb[i] = vo.p["znjy_p"..wordIndex] or 0
		end
	end
	if word then
		return tb[word]
	else
		return tb
	end

end

-- 获取任务数据
function acZnjyVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[k]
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
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acZnjyVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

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
	end
	return state
end

-- 是否有任务奖励可领取
function acZnjyVoApi:canReward_tab2()
	local vo=self:getAcVo()
	for k,v in pairs(vo.acCfg.taskList) do
		local taskCfg = vo.acCfg.taskList[k]
		if self:getTaskAwardState(taskCfg.index) == 1 and self:checkCanDraw() == false then
			return true
		end
	end
	return false
end

-- 刷新接口
function acZnjyVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.znjy then
			acZnjyVoApi:updateData(sData.data.znjy)
			if callback then
				callback()
			end
		end
	end
	socketHelper:znjy_refresh(realSwitchSubTab)
end

-- 领任务奖励
function acZnjyVoApi:getTaskReward(taskIndex, canGetNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acZnjyVoApi:updateData(sData.data.znjy) 
			FormatItem2(sData.data.znjy.reward, true, true)	
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_znjy_task_"..taskIndex, canGetNum)
		end
	end
	-- 领任务奖励
	socketHelper:znjy_task(taskIndex, requestCallBack)
end

-- 换红包
function acZnjyVoApi:recharge(callback, canGetNum)
	if acZnjyVoApi:checkCanDraw() == true then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb24"), 28)
		do return end
	end
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acZnjyVoApi:updateData(sData.data.znjy) 
			if callback then
				callback()
			end			
			-- 打点
			G_dadian2("ac_znjy_exchangeRedBag", canGetNum)
		end
	end
	socketHelper:znjy_recharge(requestCallBack)
end

-- 抽奖
function acZnjyVoApi:lottery(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acZnjyVoApi:updateData(sData.data.znjy) 
			FormatItem2(sData.data.znjy.reward, true, true)
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_znjy_lottery", 1)
		end
	end
	socketHelper:znjy_lottery(requestCallBack)
end

-- 赠送字图
function acZnjyVoApi:giveWord(i, uid, rid, callback)
	if acZnjyVoApi:checkCanDraw() == true then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb21"), 28)
		do return end
	end
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acZnjyVoApi:updateData(sData.data.znjy)
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_qgjz_lb21"), 28)
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_znjy_giveWord_"..i, 1)
		elseif sData.ret == -30601 then -- 聊天中的字图请求已经被赠送
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb27"), 28)
		end
	end
	if vo.p["znjy_p"..i] <= 0 then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb9"), 28)
	elseif vo.give >= vo.acCfg.sendLimit then -- 当日赠送次数达上限
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb19"), 28)
	else
		socketHelper:znjy_giveWord(i, uid, rid, requestCallBack)
	end
end

-- 请求字图
function acZnjyVoApi:requestWord(itemId, callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.id then
			if callback then
				callback(sData.data.id)
			end
		end
	end
	if vo.rec >= vo.acCfg.receiveLimit then -- 当日领取次数达上限
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb20"), 28)
	else
		socketHelper:znjy_requestWord(itemId, requestCallBack)
	end
end

-- 领取字图
function acZnjyVoApi:getWord(rid, itemKey, callback)
	if self:checkCanDraw() == true then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb22"), 28)
		do return end
	end
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acZnjyVoApi:updateData(sData.data.znjy)
			FormatItem2(sData.data.znjy.reward, true, true)
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_znjy_getWord_"..itemKey, 1)
		end
	end
	if vo.rec >= vo.acCfg.receiveLimit  then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb26"), 28)
	else
		socketHelper:znjy_getWord(rid, requestCallBack)
	end
end

-- 跑马灯数据请求
function acZnjyVoApi:lotteryLog(callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.list then
			local tmpList = {}
			for i = 1, #sData.data.list do
				if sData.data.list[i][3] >= vo.acCfg.broadcastGems then
					table.insert(tmpList, sData.data.list[i])
				end
			end

			-- 按时间排序
			local function sortfunction(a,b)
				return a[2]<b[2]
			end
			table.sort(tmpList, sortfunction)

			if callback then
				callback(tmpList)
				-- callback(sData.data.list)
			end
		end
	end
	socketHelper:znjy_lotteryLog(requestCallBack)
end

-- 请求赠送/收取记录
function acZnjyVoApi:log(callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local tmpTb = {rec = {}, give = {}} -- 1 收取  2 赠送

			-- 赠送记录
 			local function sortfunction(a,b) --按时间排序
				return a[1]>b[1]
			end
			table.sort(sData.data.give, sortfunction)
			tmpTb["give"] = sData.data.give

			-- 收取记录
			local recTb = {}
			for k,v in pairs(sData.data.rec) do
				v[8] = k
				table.insert(recTb, v)
			end

			local function sortfunction1(a, b)
				if a[4] == 0 and b[4] == 1 then
					return true
				elseif a[4] == 1 and b[4] == 0 then
					return false
				elseif a[4] == b[4] then
					return a[1] > b[1]
				end
			end

			table.sort(recTb, sortfunction1)
			tmpTb["rec"] = recTb

			if callback then
				callback(tmpTb)
			end
		end
	end
	socketHelper:znjy_getLog(requestCallBack)
end

-- 打开周年集运
function acZnjyVoApi:showDialog(layerNum, refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle = "activity_znjy_title"
	local openDialog=acZnjyDialog:new()
	local tabTb ={getlocal('ac_znjy_tab1'),getlocal('ac_znjy_tab2')}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end