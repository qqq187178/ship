acZzftVoApi={
	
}

function acZzftVoApi:getAcVo()
	return activityVoApi:getActivityVo("zzft")
end

function acZzftVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZzftVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZzftVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acZzftVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	-- 拼图奖励
	local hasAreaR = self:checkHasAreaR()
	if hasAreaR == true then
		do return true end
	end

	-- 任务奖励
	local hasTaskR = self:checkHasTaskR()
	if hasTaskR == true then
		do return true end
	end
	-- 累充奖励
	local hasChargeR = self:checkHasChargeR()
	if hasChargeR == true then
		do return true end
	end
	return canReward
end

-- 活动时间的字符串
function acZzftVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acZzftVoApi:getAcCfg(key)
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
function acZzftVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

function acZzftVoApi:addAcItem(key, addValue)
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

-- 当前选择的飞艇类型
function acZzftVoApi:getSelectType()
	local aType
	local vo=self:getAcVo()
	if vo and vo.aid then
		aType = vo.aid
	end
	return aType
end

-- 抽奖道具的信息
function acZzftVoApi:getDrawPropInfo()
	local proCfg = self:getAcCfg("drawProp")
	return FormatItem(proCfg)[1]
end

-- 积分道具的信息
function acZzftVoApi:getShopPropInfo()
	local proCfg = self:getAcCfg("shopProp")
	return FormatItem(proCfg)[1]
end

-- 图片上剩余的需要拼图的块数
function acZzftVoApi:getLeftNeedPropNum()
	local leftNum = 0
	local finishNum = 0
	local maxNum = self:getFragmentTotalNum()
	local vo=self:getAcVo()
	if vo and vo.pl then
		finishNum = #vo.pl
	end
	leftNum = maxNum - finishNum
	return leftNum
end

function acZzftVoApi:addAcItem(key, num)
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

-- 累计充值的进度
function acZzftVoApi:getTotalChargeValue()
	local sumGems = 0
	local vo=self:getAcVo()
	if vo then
		sumGems = vo.totalC
	end
	return sumGems
end

-- 累充任务的数据
function acZzftVoApi:getChargeInfo()
	local vo = self:getAcVo()
	local chargeInfo = {}
	local chargeTaskCfg = self:getChargeTaskCfg()
	local rInfo = {}
	local sData = {}
	if vo and vo.task and vo.task.gba then
		sData = vo.task.gba[2]
	end
	for k, v in pairs(chargeTaskCfg) do
		rInfo[k] = 0
	end
	for i = 1, #sData, 1 do
		rInfo[sData[i]] = 1
	end
	return rInfo
end

-- 累计充值任务的配置信息
function acZzftVoApi:getChargeTaskCfg(tIdx)
	local taskCfgTb = self:getAcCfg("taskList")["gba"]
	if tIdx then
		return taskCfgTb[tIdx]
	else
		return taskCfgTb
	end
end

-- 判断是不是有充值任务的奖励可以领取
function acZzftVoApi:checkHasChargeR()
	local hasChargeR = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local chargeCfg = self:getChargeTaskCfg()
		local chargeInfo = self:getChargeInfo()
		local rechargeValue = self:getTotalChargeValue()
		for k, v in pairs(chargeInfo) do
			local singleCfg = chargeCfg[k]
			if v <= 0 and rechargeValue >= singleCfg.value then
				hasChargeR = true
				do break end
			end
		end
	end	
	return hasChargeR
end

-- 所有任务的配置
function acZzftVoApi:getAllTaskCfg(tid)
	local tCfg = self:getAcCfg("taskList")
	local taskTb = {}
	for k, v in pairs(tCfg) do
		for kk, vv in pairs(v) do
			table.insert(taskTb, vv)
		end
	end

	local function sortFunc(a,b)
		if a and b and a.index and b.index then
			return tonumber(a.index)<tonumber(b.index)
		end
	end
	table.sort(taskTb, sortFunc)

	if tid then
		return taskTb[tid]
	else
		return taskTb
	end

	return taskTb
end

-- 把充值之外的任务配置过滤出来
function acZzftVoApi:getTaskCfg(tid)
	local otherTaskCfgTb = {}
	local tCfg = self:getAcCfg("taskList")
	for k, v in pairs(tCfg) do
		if k ~= "gba" then
			for kk, vv in pairs(v) do
				table.insert(otherTaskCfgTb, vv)
			end
		end
	end

	local function sortFunc(a,b)
		if a and b and a.index and b.index then
			return tonumber(a.index)<tonumber(b.index)
		end
	end
	table.sort(otherTaskCfgTb, sortFunc)

	if tid then
		return otherTaskCfgTb[tid]
	else
		return otherTaskCfgTb
	end
end

-- 根据原始的任务index获取对应的配置信息
function acZzftVoApi:getTaskCfgByOriginIndex(tIndex)
	local allTaskCfg = self:getAllTaskCfg()
	local cfgInfo
	for k, v in pairs(allTaskCfg) do
		if v.index == tIndex then
			cfgInfo = v
			do break end
		end
	end
	return cfgInfo
end

-- 任务数据
function acZzftVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	if vo then
		local commonTaskCfg = self:getTaskCfg()
		for k,v in pairs(commonTaskCfg) do
			local cfg=v
			local info=self:getTaskSData(v.index)
			local sortIdx=cfg.index
			local originIndex=cfg.index
			local taskAwardState = self:getTaskAwardState(v.index)
			if taskAwardState == 2 then  -- 完成的
				sortIdx=cfg.index+10000
			elseif taskAwardState == 1 then -- 可领奖的
				sortIdx=cfg.index+10
			else -- 没完成的
				sortIdx=cfg.index+1000
			end
			table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
		end
	
		local function sortFun(a,b)
			return a.sortIdx<b.sortIdx
		end
		table.sort(tb, sortFun)
	end
	return tb
end

-- 判断任务奖励是否可领取  k == 配置里面的index  （0 未完成 1 可领取但是没领取 2 完成了）
function acZzftVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local canGetRTime = 0 -- 可领取奖励的次数
	local taskData = self:getTaskSData(k)
	local acTaskCfg = self:getTaskCfgByOriginIndex(k)

	local resetType = acTaskCfg.reset -- （-1=循环任务，无限重置；0=每日重置，每天可完成1次；1=活动期间限完成1次）

	local sch = taskData[1] -- 任务进度
	local getRNum = taskData[2] -- 领取奖励次数
	local needSch = acTaskCfg.value
	if resetType == -1 then -- 判断奖励的领取次数
		local canGetNum = math.floor(sch/needSch)
		if canGetNum <= 0 then -- 没有可领取的奖励
			state = 0
		else
			state = 1
			canGetRTime = canGetNum
		end
	else
		if getRNum == 1 then -- 领过奖励了
			state = 2
		else
			if sch >= needSch then -- 可领奖
				state = 1
				canGetRTime = 1
			else -- 没完成
				state = 0
			end
		end
	end

	return state, canGetRTime
end

-- 某个任务的服务器数据
function acZzftVoApi:getTaskSData(k)
	local retData = {0, 0}
	local vo=self:getAcVo()
	local sOriginInfo -- 从服务拿过来的原始的任务数据
	local acTaskCfg = self:getTaskCfgByOriginIndex(k)
	if vo and vo.task and vo.task[acTaskCfg.type] then
		sOriginInfo = vo.task[acTaskCfg.type]
	end
	local groupTask = self:getAcCfg("taskList")[acTaskCfg.type] -- 对应这个类型的一组任务信息的配置
	if vo and vo.task and vo.task[acTaskCfg.type] then
		local groupSInfo = vo.task[acTaskCfg.type]
		-- 每个奖励的领取数据
		if acTaskCfg.reset == -1 then
			retData[1] = groupSInfo[1] - (groupSInfo[2]*acTaskCfg.value)
			retData[2] = groupSInfo[2] or 0
		else
			retData[1] = groupSInfo[1] or 0 -- 进度
			local getData = sOriginInfo[2] or {}

			for i = 1, #getData, 1 do -- getData[i] 对应该组任务里面某个已经领过奖励的任务的索引
				if groupTask[getData[i]].index == k then
					retData[2] = 1
					do break end
				end
			end
		end
	end

	return retData
end

-- 是不是有可以领取的任务奖励
function acZzftVoApi:checkHasTaskR()
	local hasReward = false
	local vo=self:getAcVo()
	if vo then
		local allTaskCfg = self:getAllTaskCfg()
		for k,v in pairs(allTaskCfg) do
			local taskAwardState = self:getTaskAwardState(v.index)
			if taskAwardState == 1 then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 是不是有可以领取的区域奖励
function acZzftVoApi:checkHasAreaR()
	local hasReward = false
	local allAreaCfg = self:getAreaCfgByKey()
	if allAreaCfg then
		for k,v in pairs(allAreaCfg) do
			local rStatus = self:getAreaRewardStatus(v.areaID)
			if rStatus == 0 then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 某个商品的配置
function acZzftVoApi:getShopItemCfg(itemId, isAll)
	local curType = self:getSelectType()
	if curType then
		if itemId ~= nil then
			return self:getAcCfg("shopList")[curType][itemId]
		elseif isAll == true then
			return self:getAcCfg("shopList")[curType]
		end
	end
end

-- 获取某种飞艇对应的可获得的所有奖励
function acZzftVoApi:getRTbByType(aType)
	local rTb = {}
	if aType then
		local rCfg = self:getAcCfg("showList")[aType][1]
		rTb = FormatItem(rCfg, nil, true)
	end
	return rTb
end

-- 拼图数据
function acZzftVoApi:getFragmentData()
	local rData = {}
	local vo=self:getAcVo()
	local picNum = self:getFragmentTotalNum()
	for i = 1, picNum, 1 do
		rData["A"..i] = 0 --默认没点亮
	end

	local vo=self:getAcVo()
	if vo and vo.pl then
		for k, v in pairs(vo.pl) do
			rData[v] = 1
		end
	end

	return rData
end

-- 拼图总块数
function acZzftVoApi:getFragmentTotalNum()
	local vo=self:getAcVo()
	local maxAreaNum = vo and vo.maxAreaNum or 25
	return maxAreaNum
end

-- 拼图区域的信息
function acZzftVoApi:getAreaCfgByKey(aKey)
    local curType = self:getSelectType()
    local areaCfg = self:getAcCfg("areaList")[curType]
	if aKey then
		return areaCfg[aKey]
	else
		return areaCfg
	end
end

-- 判断某个区域的奖励领取状态 0 -- 可领取   1 -- 已领取  2 没拼完
function acZzftVoApi:getAreaRewardStatus(aKey)
	local areaCfg = self:getAreaCfgByKey(aKey)
	local groupCfg = areaCfg.group
	local aid = areaCfg.areaID
	local status = 2
	local fragData = self:getFragmentData()
	local hasGotR = false
	local isFinish = true

	local vo=self:getAcVo()

	if vo and vo.ra then
		for k, v in pairs(vo.ra) do
			if v == aKey then
				hasGotR = true
				do break end
			end
		end
	end

	for k1, v1 in pairs(groupCfg) do
		if fragData["A"..v1] == 0 then
			isFinish = false
			do break end
		end
	end

	if hasGotR == true then
		status = 1
	else
		if isFinish == true then
			status = 0
		else
			status = 2
		end
	end

	return status
end

-- 刷新接口
function acZzftVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zzft then
			self:updateData(sData.data.zzft)
			if callback then
				callback()
			end
		end
	end
	socketHelper:zzft_refresh(realSwitchSubTab)
end

-- 选择飞艇类型
function acZzftVoApi:selectType(aType, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zzft)

			if callback then
				callback()
			end		
			-- 打点 选择飞艇
			G_dadian2("ac_zzft_selectType_"..aType, num)
		end
	end
	socketHelper:zzft_selectType(aType, requestCallBack)
end

-- 领区块奖励
function acZzftVoApi:getAReward(areaID, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zzft)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end		
			-- 打点 区域奖励
			G_dadian2("ac_zzft_aReward_"..areaID, num)
		end
	end
	socketHelper:zzft_getAReward(areaID, requestCallBack)
end

-- 购买道具
function acZzftVoApi:buyR(itemId, num, callback, totalCost)
	local shopItemCfg = self:getShopItemCfg(itemId)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zzft)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end		
			-- 打点 购买道具
			-- G_dadian2("ac_zzft_shop_"..itemId, num)
		end
	end
	socketHelper:zzft_shop(itemId, num, requestCallBack)
end

-- 拼图
function acZzftVoApi:lightPic(callback, useNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local shopPInfo = self:getShopPropInfo()
			local rData = {}
			rData[shopPInfo.type] = {}
			rData[shopPInfo.type][shopPInfo.key] = self:getAcCfg("point")*useNum
			FormatItem2(rData, false, true)
			self:updateData(sData.data.zzft)

			if callback then
				callback()
			end		
			-- 打点 放置拼图
			G_dadian2("ac_zzft_lightPic", useNum)
		end
	end
	socketHelper:zzft_lightPic(requestCallBack, useNum)
end

-- 领任务奖励 taskType == gba 累计充值任务
function acZzftVoApi:getTaskReward(taskId, taskType, callback, cfgIndex)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			self:updateData(sData.data.zzft)
			if callback then
				callback()
			end
			-- 打点 任务奖励
			G_dadian2("ac_zzft_taskReward_"..taskType.."_"..cfgIndex, 1)
		end
	end
	socketHelper:zzft_getTaskReward(requestCallBack, taskId, taskType)
end

-- 活动主界面
function acZzftVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZzftDialog"
	local openDialog=acZzftDialog:new()
	local tabTb ={getlocal("ac_zzft_tab1"), getlocal("ac_zzft_tab2"), getlocal("ac_zzft_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 选择飞艇的弹板
function acZzftVoApi:showSelectATypeSD(layerNum, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZzftSelectATypeSD"
	local td = acZzftSelectATypeSD:new()
	local titleStr = getlocal("ac_zzft_lb_selectAirship")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 630, noTouch=true, dataTb={confirmFun=confirmCallBack}}
	td:init(params)
end

-- 选择消耗数量的弹板
function acZzftVoApi:showSelectNumSD(maxUseNum, layerNum, closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZzftSelectNumSD"
	local td = acZzftSelectNumSD:new()
	local titleStr = getlocal("ac_zzft_lb_btnSet")
	local btnInfo = {str=getlocal("ac_zzft_lb_btnSet")}
	local drawItemInfo = self:getDrawPropInfo()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 300, noTouch=true, dataTb={selectMax=maxUseNum, selectMin=1, btn=btnInfo, drawItemInfo=drawItemInfo, confirmFunc=closeCallBack}}
	td:init(params)
end