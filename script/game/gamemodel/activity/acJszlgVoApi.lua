acJszlgVoApi={
	
}

function acJszlgVoApi:getAcVo()
	return activityVoApi:getActivityVo("jszlg")
end

function acJszlgVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJszlgVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJszlgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJszlgVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	local todayShowFlag = self:getTodayShowFlag()
	if todayShowFlag == true then -- 新的每日任务
		do return true end
	end

	local hasDailyReward = self:getTodayTaskRewardCanGet()
	if hasDailyReward == true then -- 有每日任务奖励
		do return true end
	end

	local hasR = self:checkHasAchievementR()
	if hasR == true then -- 成就任务奖励
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acJszlgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acJszlgVoApi:getAcCfg(key)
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
function acJszlgVoApi:getAppear()
	local appearValue = 1
	local vo=self:getAcVo()
	if vo and vo.appear then
		appearValue = vo.appear
	end
	return appearValue
end

-- 活动道具数量
function acJszlgVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

function acJszlgVoApi:addAcItem(key, num)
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

-- 获取某个武器对应的配置
function acJszlgVoApi:getWeaponCfg(weaponId)
	local weaponCfgInfo
	local allWeaponCfg = self:getAcCfg("atlasList")
	for k, v in pairs(allWeaponCfg) do
		local groupInfo = v
		local isFound = false
		for kk, vv in pairs(groupInfo) do
			if kk == weaponId then
				weaponCfgInfo = vv
				isFound = true
				do break end
			end
		end
		if isFound == true then
			do break end
		end
	end
	return weaponCfgInfo
end

-- 每天展示的红点上次展示的时间
function acJszlgVoApi:setTodayShowFlag()
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end
	local key=base.curZoneID.."@"..playerVoApi:getUid().."@jszlg.todayShowInfo"
    local valueStr=tostring(G_getWeeTs(base.serverTime))
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function acJszlgVoApi:getTodayShowFlag()
	local vo = self:getAcVo()
	if vo == nil or (vo ~= nil and activityVoApi:isStart(vo) == false) then
		do return false end
	end
	local today0clock=G_getWeeTs(base.serverTime)
	local todayShow = true

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@jszlg.todayShowInfo"
	local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
	if valueStr and valueStr~="" then
		if G_checkIsSameString(G_getWeeTs(base.serverTime), valueStr) == true then
			todayShow = false
		end
	end
	local todayTaskInfo = self:getTodayTaskInfo()
	if todayTaskInfo then
		local curWeaponIndex = todayTaskInfo[2] -- 当前需要组装的是哪一个
		local boxRewardGetStatus = todayTaskInfo[4] -- 宝箱奖励领取状态
	
		-- 委托任务奖励都领取了
		if curWeaponIndex == 3 and todayTaskInfo[3] == 1 and boxRewardGetStatus == 1 then
			todayShow = false
		end
	end

	return todayShow
end

-- 当天的委托任务信息
function acJszlgVoApi:getTodayTaskInfo()
	local vo = self:getAcVo()
	return vo.dailytask
end

-- 判断每日任务宝箱是不是可以领取
function acJszlgVoApi:getTodayTaskRewardCanGet()
	local canGet = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local todayTaskInfo = self:getTodayTaskInfo()
		if todayTaskInfo then
			local curWeaponIndex = todayTaskInfo[2] -- 当前需要组装的是哪一个
			local boxRewardGetStatus = todayTaskInfo[4] -- 宝箱奖励领取状态
		
			if curWeaponIndex == 3 and todayTaskInfo[3] == 1 and boxRewardGetStatus == 0 then
				canGet = true
			end
		end
	end
	return canGet
end

-- 获取成就任务的配置
function acJszlgVoApi:getAchTaskCfg(taskType, taskIndex)
	if taskType and taskIndex then
		return self:getAcCfg("taskList")[taskType][taskIndex]
	elseif taskType then
		return self:getAcCfg("taskList")[taskType]
	end
end

-- 判断某个成就任务可以领奖的状态 0  可领奖  1  未完成   2  已领取
function acJszlgVoApi:getAchTaskStatus(taskType, taskIndex)
	local vo = self:getAcVo()
	local status = 1
	local finishNum -- 任务进度
	local taskSInfo
	if vo and vo.achTask and vo.achTask[taskType] and vo.achTask[taskType][taskIndex] then
		taskSInfo = vo.achTask[taskType][taskIndex]
	end
	if taskSInfo then
		local tCfg = self:getAchTaskCfg(taskType, taskIndex)
		local needFinishNum = tCfg.value
		finishNum = taskSInfo[1]
		local getRFlag = taskSInfo[2]
		if getRFlag == 1 then -- 领完奖了
			status = 2
		elseif getRFlag == 0 and finishNum >= needFinishNum then -- 达成成就没领奖
			status = 0
		end
	end
	return status, finishNum
end

-- 判断是不是有成就任务的奖励可以领取
function acJszlgVoApi:checkHasAchievementR()
	local hasReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		for i = 1, 2, 1 do
			local taskData, hasR = self:getAchTaskInfo(i)
			if hasR == true then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 成就任务的数据
function acJszlgVoApi:getAchTaskInfo(tabIndex)
	local achtaskCfg = self:getAchTaskCfg(tabIndex)
	local taskData = {}
	local hasR = false -- 是不是有没领的奖励
	for k, v in pairs(achtaskCfg) do
		local taskIndex = v.index
		local tStatus, finishNum = self:getAchTaskStatus(tabIndex, taskIndex)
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

-- 当前是活动的第几天
function acJszlgVoApi:getAcCurDays()
	local vo=self:getAcVo()
	local days = 1
	if vo then
		local acSt = vo.st
		local duringTime = base.serverTime - acSt
		days = math.ceil(duringTime/86400)
	end
	return days
end

-- 获取对应id的武器图片名称
function acJszlgVoApi:getWeaponIconStr(weaponId)
	return "ac_jszlg_weapon_"..weaponId..".png"
end

-- 武器名字
function acJszlgVoApi:getWeaponName(weaponId)
	return getlocal("ac_jszlg_weaponName_"..weaponId)
end

-- 武器图鉴信息
function acJszlgVoApi:getWeaponInfo(tabIndex)
	local range = self:getAcCfg("weaponIdxRange")
	local minValue = range[tabIndex][1]
	local maxValue = range[tabIndex][2]
	local retInfo = {}
	for i = minValue, maxValue, 1 do
		local weaponID = "e"..i
		local weaponCfg = self:getWeaponCfg(weaponID)
		local unlock = self:checkWeaponFinish(weaponID)
		table.insert(retInfo, {id=weaponID, cfg=weaponCfg, unlock=unlock})
	end
	return retInfo
end

-- 组装成功后获得的奖励信息
function acJszlgVoApi:getWeaponRewardInfo(weaponID, isFirst)
	local weaponCfg = self:getWeaponCfg(weaponID)
	local rewardFirst = FormatItem(weaponCfg.firstR, nil, true)
	local rewardCommon = FormatItem(weaponCfg.r, nil, true)
	local rTb = {}
	if isFirst == true then
		for k, v in pairs(rewardFirst) do
			table.insert(rTb, v)
		end
	end

	for k, v in pairs(rewardCommon) do
		table.insert(rTb, v)
	end
	return rTb
end

-- 判断某图纸是不是获得过
function acJszlgVoApi:checkPropHasGot(propID)
	local propUnlock = {}
	local hasGot = false
	local vo = self:getAcVo()
	if vo and vo.propUnlock then
		propUnlock = vo.propUnlock
	end

	if propUnlock[propID] and propUnlock[propID] > 0 then
		hasGot = true
	end

	return hasGot
end

-- 判断某武器是否已经组装成功过
function acJszlgVoApi:checkWeaponFinish(weaponID)
	local unlockInfo = {}
	local vo = self:getAcVo()
	if vo and vo.unlock then
		unlockInfo = vo.unlock
	end

	local isUnlock = false
	for k, v in pairs(unlockInfo) do
		if k == weaponID then
			isUnlock = true
			do break end
		end
	end
	return isUnlock
end

-- 刷新接口
function acJszlgVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jszlg then
			self:updateData(sData.data.jszlg)
			if callback then
				callback()
			end
		end
	end
	socketHelper:jszlg_refresh(realSwitchSubTab)
end

-- 成就任务奖励
function acJszlgVoApi:getAchReward(tType, tIndex, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jszlg then
			self:updateData(sData.data.jszlg)

			if sData.data.jszlg.reward then
				FormatItem2(sData.data.jszlg.reward, true, true)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:jszlg_getAchReward(tType, tIndex, realSwitchSubTab)
end

-- 组装武器
function acJszlgVoApi:useAcProp(callback, useNumTb)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.jszlg then
				self:updateData(sData.data.jszlg)

				local weaponId = sData.data.jszlg.equip
				local isFirst = false
				if sData.data.jszlg.firstReward and next(sData.data.jszlg.firstReward) ~=nil then
					isFirst = true
				end
				local rInfo = self:getWeaponRewardInfo(weaponId, isFirst)
				for k, v in pairs(rInfo) do
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
				end

				G_showRewardTip(rInfo,true)

				if callback then
					callback(weaponId, isFirst)
				end	
			end

			-- 打点
			G_dadian2("ac_jszlg_useItem", 1)
		end
	end
	socketHelper:jszlg_useItem(useNumTb, realSwitchSubTab)
end

-- 获取每日任务奖励
function acJszlgVoApi:getDailyReward(callback, layerNum)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jszlg then
			if sData.data.jszlg.reward then
				FormatItem2(sData.data.jszlg.reward, true, true)
			end

			if sData.data.jszlg.item then
				local itemKey = Split(sData.data.jszlg.item, "_")[2]
				if itemKey then
					self:showFormulaDialog(layerNum, itemKey)
				end
			end
			self:updateData(sData.data.jszlg)

			if callback then
				callback()
			end

			-- 打点
			G_dadian2("ac_jszlg_getDailyReward", 1)
		end
	end
	socketHelper:jszlg_getDailyReward(reqCallFunc)
end

-- 获取组装记录
function acJszlgVoApi:getMakeRecord(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jszlg then
			if callback and sData.data.jszlg.report then
				callback(sData.data.jszlg.report)
			end
		end
	end
	socketHelper:jszlg_getRecord(reqCallFunc)
end

-- 武器图鉴对应的组装记录
function acJszlgVoApi:getWeaponBookRecord(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.jszlg then
			self:updateData(sData.data.jszlg)
			if callback then
				callback()
			end
		end
	end
	socketHelper:jszlg_getWeaponMakeRecord(reqCallFunc)
end

-- 打开主界面
function acJszlgVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle = "activity_jszlg_title"
	local openDialog=acJszlgDialog:new(refreshCallFunc)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- 成就任务
function acJszlgVoApi:showAchievementSD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgAchievementSD"
	local td = acJszlgAchievementSD:new()
	local titleStr = getlocal("ac_jszlg_lb_btnAchiTask")
	local tabArr = {getlocal("ac_jszlg_lb_weaponCommon"), getlocal("ac_jszlg_lb_weaponSupper")}
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, closeCallBack=closeCallFunc, dataTb={tabArr=tabArr}, noTouch=true}
	td:init(params)
end

-- 武器图鉴
function acJszlgVoApi:showWeaponBookSD(layerNum)
	local function getCallBack()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgWeaponBookSD"
		local td = acJszlgWeaponBookSD:new()
		local titleStr = getlocal("ac_jszlg_lb_btnWeaponBook")
		local tabArr = {getlocal("ac_jszlg_lb_weaponCommon"), getlocal("ac_jszlg_lb_weaponSupper")}
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={tabArr=tabArr}, noTouch=true}
		td:init(params)
	
	end
	self:getWeaponBookRecord(getCallBack)
end

-- 武器图鉴对应的配方展示
function acJszlgVoApi:showWeaponFormulaSD(layerNum, weaponId)
	-- require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgBookRecordDialog"
	-- local openDialog=acJszlgBookRecordDialog:new(weaponId)
	-- local tabTb ={}
	-- local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
	-- sceneGame:addChild(vd,layerNum + 1)
	-- do return end
	local weaponCfg = self:getWeaponCfg(weaponId)
	local unlock = self:checkWeaponFinish(weaponId)
	local openDialog
	if weaponCfg.quality == 2 and unlock == false then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgBookRecordDialog"
		openDialog=acJszlgBookRecordDialog:new(weaponId)
	else
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgBookRecordNew"
		openDialog=acJszlgBookRecordNew:new(weaponId)
	end
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 组装记录
function acJszlgVoApi:showMakeRecordSD(layerNum)
	local function getCallBack(allRecord)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgMakeRecordSD"
		local td = acJszlgMakeRecordSD:new()
		local titleStr = getlocal("ac_jszlg_lb_record")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={recordList=allRecord}, noTouch=true}
		td:init(params)
	end
	self:getMakeRecord(getCallBack)
end

-- 获得武器的展示面板  isFirst 是否是首次合成
function acJszlgVoApi:showGetWeaponDialog(layerNum, weaponId, isFirst)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgWeaponGetDialog"
	local openDialog=acJszlgWeaponGetDialog:new(weaponId, isFirst)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 委托任务
function acJszlgVoApi:showTaskInfoDialog(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgTaskInfoDialog"
	local openDialog=acJszlgTaskInfoDialog:new(closeCallFunc)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 配方解锁的提示弹板
function acJszlgVoApi:showFormulaDialog(layerNum, propId)
	local acVo = self:getAcVo()
	-- 活动已经结束
	if (acVo and activityVoApi:isStart(acVo) == false) then
		do return end
	end

	-- -- 图纸重复获得
	-- if self:checkPropHasGot(propID) == true then
	-- 	do return end
	-- end

	-- -- 武器配方已经解锁了
	-- local pCfg = self:getAcCfg("propList")[propId]
	-- local unlockWeaponID = pCfg.eid
	-- if unlockWeaponID and self:checkWeaponFinish(unlockWeaponID) == true then
	-- 	do return end
	-- end

	local function getCallBack()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgWeaponFormulaInfoDialog"
		local openDialog=acJszlgWeaponFormulaInfoDialog:new(propId)
		local tabTb ={}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
		sceneGame:addChild(vd,layerNum + 1)
	end
	self:getWeaponBookRecord(getCallBack)
end

-- 奖励预览弹板
function acJszlgVoApi:showRewardPreviewSD(layerNum, rewardCfg, titleStr, descStr, btnStr, btnEnabled)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgRewardPreviewSD"
	local td = acJszlgRewardPreviewSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 360, dataTb={descStr=descStr, rewardCfg=rewardCfg, btnStr=btnStr, btnEnabled=btnEnabled}}
	td:init(params)
end

-- 道具获取途径的弹板
function acJszlgVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, noTouch=true}}
	td:init(params)
end