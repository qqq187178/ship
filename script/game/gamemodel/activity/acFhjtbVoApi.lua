acFhjtbVoApi={
	
}

function acFhjtbVoApi:getAcVo()
	return activityVoApi:getActivityVo("fhjtb")
end

function acFhjtbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFhjtbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFhjtbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFhjtbVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo == nil or (vo and activityVoApi:isStart(vo) == false) then
		do return canReward end
	end
	if self:canLoginReward() == true then -- 累计登录任务奖励
		canReward = true
	elseif self:getScheduleRewardNum() > 0 then -- 蛋的奖励
		canReward = true
	else
		local drawItemCfg = self:getAcCfg("acProp1")
		local itemInfo = FormatItem(drawItemCfg)
		local hasItemNum = 0
		for k, v in pairs(itemInfo) do
			if self:getAcItemNum(v.type, v.key) > 0 then -- 有骰子
				canReward = true
				do break end
			end
		end
	end

	return canReward
end

function acFhjtbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acFhjtbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acFhjtbVoApi:getAcCfg(key)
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
function acFhjtbVoApi:getAcItemNum(itemType, key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo.itemData and vo.itemData[itemType.."_"..key] then
		itemNum = vo.itemData[itemType.."_"..key]
	end
	return itemNum
end

function acFhjtbVoApi:addAcItem(itemType, key, num)
	local vo=self:getAcVo()
	local oldNum = self:getAcItemNum(itemType, key)
	if vo.itemData[itemType.."_"..key] then
		vo.itemData[itemType.."_"..key] = oldNum + num
	else
		vo.itemData[itemType.."_"..key] = num
	end
end

-- 格子信息
function acFhjtbVoApi:getCellList(cellIndex)
	local vo=self:getAcVo()
	local retData
	if vo.cellList then
		if cellIndex then
			retData = vo.cellList[cellIndex]
		else
			retData = vo.cellList
		end
	end

	return retData
end

-- 当前生效中的buff
function acFhjtbVoApi:getCurBuff()
	local vo=self:getAcVo()
	return vo.buff
end

-- 获取当前的百合花进度值
function acFhjtbVoApi:getScheduleValue()
	local itemCfg = self:getAcCfg("acProp2")
	local itemFormat = FormatItem(itemCfg)[1]
	local itemNum = self:getAcItemNum(itemFormat.type, itemFormat.key)
	return itemNum
end

-- 可领取的进度奖励的个数
function acFhjtbVoApi:getScheduleRewardNum()
	local rewardBoxNum = 0
	local nextScheduleRInex = 0
	local nextScheduleNum = 0 -- 达到下一阶段奖励条件的目标进度
	local isReachMax = false

	local vo=self:getAcVo()
	if vo == nil then
		do return rewardBoxNum end
	end
	local itemNum = acFhjtbVoApi:getScheduleValue()

	local scheduleCfg = self:getAcCfg("rewardList")

	local scheduleRewardInfo = vo.rewardList or {}
	local scheduleRewardNum = SizeOfTable(scheduleCfg)
	local maxSceduleValue = scheduleCfg[scheduleRewardNum].need
	for k ,v in pairs(scheduleCfg) do
		local needValue = v.need
		if itemNum >= needValue and scheduleRewardInfo[k] and scheduleRewardInfo[k] == 0 then
			rewardBoxNum = rewardBoxNum + 1
		end

		if nextScheduleNum == 0 then
			if itemNum < needValue then
				nextScheduleRInex = k
				nextScheduleNum = needValue
			end
		end
	end

	if itemNum >= maxSceduleValue then -- 当前达到最大进度了
		nextScheduleRInex = scheduleRewardNum
		nextScheduleNum = maxSceduleValue
		isReachMax = true
	end

	return rewardBoxNum, nextScheduleRInex, nextScheduleNum, isReachMax
end

-- 登录任务配置
function acFhjtbVoApi:getLogintaskCfg(taskIndex)
	local cfgInfo
	if taskIndex then
		cfgInfo = acFhjtbVoApi:getAcCfg("loginReward")[taskIndex]
	else
		cfgInfo = acFhjtbVoApi:getAcCfg("loginReward")
	end
	return cfgInfo
end

-- 获取下一阶段即将领取的进度奖励阶段
function acFhjtbVoApi:getNextScheduleR()
	local rewardCfg = self:getAcCfg("rewardList")

	local rIndex = 1

	return rIndex
end

-- 判断某个登录任务是不是有奖励可以领取
function acFhjtbVoApi:canLoginReward(taskIndex)
	local acVo = acFhjtbVoApi:getAcVo()
	local canReward = false
	if acVo and activityVoApi:isStart(acVo) then
		local taskAllData = acVo.loginReward or {}
		local taskCfg = acFhjtbVoApi:getLogintaskCfg(taskIndex)
		local isUnlock
		if G_curPlatName() == "0" then
			isUnlock = (acVo.record and acVo.record ~= 0)
		else
			if G_isGermony() == true then
				isUnlock = acVo.record and (tonumber(acVo.record) == self:getAcCfg("rechargeGEM"))
			else
				isUnlock = acVo.record and (tonumber(acVo.record) == self:getAcCfg("rechargeCN"))
			end
		end

		if taskIndex and taskIndex > 0 then
			local taskData = taskAllData[taskIndex]
			local curNum = taskData and taskData[1] or 0 -- 当前进度 1的话就是已经完成
			local needNum = taskCfg.days -- 目标值
			local getRewardFlag = taskData and taskData[2] or 0 -- 领奖状态
			canReward = (curNum == 1 and getRewardFlag == 0 and isUnlock == true)
		else
			for k, v in pairs(taskCfg) do
				local taskData = taskAllData[k]
				local curNum = taskData and taskData[1] or 0 -- 当前进度 1的话就是已经完成
				local needNum = v.days -- 目标值
				local getRewardFlag = taskData and taskData[2] or 0 -- 领奖状态
				if (curNum == 1 and getRewardFlag == 0 and isUnlock == true) then
					canReward = true
					do break end
				end
			end
		end
	end
	return canReward
end

function acFhjtbVoApi:getNextStageRIndex()
	local acVo = acFhjtbVoApi:getAcVo()
	local stageList = acVo.rewardList
	local rIndex
	for k, v in pairs(stageList) do
		if v == 0 then
			rIndex = k
			do break end
		end
	end
	return rIndex
end

-- 跳过动画的勾选状态
function acFhjtbVoApi:getJumpEffFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acFhjtb_jumpEffFlag"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acFhjtbVoApi:setJumpEffFlag(flagValue)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acFhjtb_jumpEffFlag"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

-- 成就任务
function acFhjtbVoApi:getTaskData()
	local tData = {}
	local vo = self:getAcVo()
	local taskCfg = self:getAcCfg("taskList")
	for i = 1, 5, 1 do
		local typeKey = "fhjtb"..i
		local taskList = taskCfg[typeKey]
		local taskNum = #taskList
		if vo and vo.task and vo.task[typeKey] then
			for k, v in pairs(taskList) do
				local singleCfg = taskList[k]
				local sData = vo.task[typeKey][k] or {0, 0}
				local data = {cfg=singleCfg, tData=sData}
				if sData[2] <= 0 or (sData[2] > 0 and k == taskNum) then
					table.insert(tData, data)
					do break end
				end
			end
		end
	end

	return tData
end
-- 总的成就点数
function acFhjtbVoApi:getAchiPoint()
	local vo = self:getAcVo()
	local pNum = 0
	if vo and vo.task then
		for k, v in pairs(vo.task) do
			for kk, vv in pairs(v) do
				if vv[2] > 0 then
					pNum = pNum + 1
				end
			end
		end
	end
	return pNum
end

function acFhjtbVoApi:checkHasAchiR()
	local acVo = acFhjtbVoApi:getAcVo()
	local hasR = false
	local dataArr = self:getTaskData()
	for k, v in pairs(dataArr) do
		local tCfg = v.cfg
		local sData = v.tData
		if sData[2] <= 0 and sData[1] >= tCfg.value1 then
			hasR = true
			do break end
		end
	end
	return hasR
end
---------------------------------------------------------------------------------

-- 刷新接口
function acFhjtbVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.fhjtb then
			acFhjtbVoApi:updateData(sData.data.fhjtb)
			if callback then
				callback()
			end
		end
	end
	socketHelper:fhjtb_refresh(realSwitchSubTab)
end

-- 领登录任务奖励
function acFhjtbVoApi:getTaskReward(taskIndex, callback, getAll)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)	
			end
			self:updateData(sData.data.fhjtb)
			if callback then
				callback()
			end		
			-- 打点
			if taskIndex then
				G_dadian2("ac_fhjtb_taskLogin_"..taskIndex, 1)
			end
			if getAll then		-- 一键领取打点 rnum列表里 key代表任务索引 value == 1 代表本次领取了它
				if sData.data.rnum then
					for key, value in pairs(sData.data.rnum) do
						if value == 1 then
							G_dadian2("ac_fhjtb_taskLogin_"..key, 1)
						end
					end
				end
			end
		end
	end
	-- 领任务奖励
	socketHelper:fhjtb_task(taskIndex, requestCallBack, getAll)
end

-- 扔骰子 throwType == 1 普通投掷 2 精准投掷  targetNum -- 精准投掷的目标点数
function acFhjtbVoApi:throwDice(throwType, callback, targetNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			-- if sData.data.reward then
			-- 	FormatItem2(sData.data.reward, true, true)
			-- end
			self:updateData(sData.data.fhjtb)
			if callback then
				callback(sData)
			end		
			-- 打点
			G_dadian2("ac_fhjtb_throwDice_"..throwType, 1)
		end
	end
	socketHelper:fhjtb_throwDice(throwType, targetNum, requestCallBack)
end

-- 领取进度奖励
function acFhjtbVoApi:getScheduleReward(callback, stageNum)
	local rewardCfg = self:getAcCfg("rewardList")[stageNum]
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			FormatItem2(rewardCfg.r, true, true)
			self:updateData(sData.data.fhjtb)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_fhjtb_scheduleReward"..stageNum, 1)
		end
	end
	socketHelper:fhjtb_scheduleReward(requestCallBack, stageNum)
end

-- 直购测试
function acFhjtbVoApi:chargeTest(price, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end

	socketHelper:fhjtb_testCharge(requestCallBack, price)
end

-- 领成就任务奖励
function acFhjtbVoApi:getAchTaskR(taskType, idx, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.fhjtb)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_fhjtb_achiReward_"..taskType.."_"..idx, 1)
		end
	end
	socketHelper:fhjtb_getTaskR(requestCallBack, taskType, idx)
end

-- 领成就大奖
function acFhjtbVoApi:getAchBigR(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.fhjtb)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_fhjtb_achiBigReward", 1)
		end
	end
	socketHelper:fhjtb_getAchiBigR(requestCallBack)
end

-- 打开主界面
function acFhjtbVoApi:showDialog(layerNum, closeCallback)
	local function refreshCallFunc()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbDialog"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbTab1"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbTab2"
		local acTitle = "activity_fhjtb_title_v6"
		local vo = self:getAcVo()
		if vo and vo.appear == 4 then
			acTitle = "activity_fhjtb_title"
		end
		local openDialog=acFhjtbDialog:new(nil, closeCallback)
		local tabTb ={getlocal('ac_fhjtb_tab1'),getlocal('ac_fhjtb_tab2')}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
		sceneGame:addChild(vd,layerNum + 1)
	end
	self:requestInitData(refreshCallFunc)
end

-- 奖励预览弹板
function acFhjtbVoApi:showRewardPreviewSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbRewardPreviewSD"
	local td = acFhjtbRewardPreviewSD:new()
	local titleStr = getlocal("super_weapon_challenge_reward_preview")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 510}
	td:init(params)
end

-- 骰子获取途径的弹板
function acFhjtbVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb}}
	td:init(params)
end

-- 成就任务弹板
function acFhjtbVoApi:showAchiTaskSD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbAchiTaskSD"
	local td = acFhjtbAchiTaskSD:new()
	local titleStr = getlocal("ac_yjxd_task_tab_2")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, closeCallBack=closeCallFunc, noTouch=true}
	td:init(params)
end