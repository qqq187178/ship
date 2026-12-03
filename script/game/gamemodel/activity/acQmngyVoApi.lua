acQmngyVoApi={
	rankList = nil,
}

function acQmngyVoApi:getAcVo()
	return activityVoApi:getActivityVo("qmngy")
end

function acQmngyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQmngyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acQmngyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQmngyVoApi:getVersion(isString)
	local vo = self:getAcVo()
	if vo and vo.version and (vo.version=="5" or vo.version==5) then
		return 3
	end
	if isString then
		if vo and vo.version > 1 then
			return vo.version
		end
		return ""
	end

	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acQmngyVoApi:getVersionSuffix(version)
	local ver = tonumber(version)
	if ver == nil then
		ver = tonumber(self:getVersion())
	end
	if ver == 2 then
		return "_v2"
	elseif ver == 3 then
		return "_v3"
	end
	return ""
end

function acQmngyVoApi:getVersionLocalKey(baseKey, version)
	if baseKey == nil then
		return baseKey
	end
	local suffix = self:getVersionSuffix(version)
	if suffix == "" then
		return baseKey
	end
	local versionKey = baseKey .. suffix
	if getlocal(versionKey) ~= versionKey then
		return versionKey
	end
	return baseKey
end

function acQmngyVoApi:getVersionLocal(baseKey, value, subValue, version)
	local localKey = self:getVersionLocalKey(baseKey, version)
	return getlocal(localKey, value, subValue)
end

function acQmngyVoApi:getVersionSprite(baseName,version)
	if baseName == nil then
		return baseName
	end
	local suffix = self:getVersionSuffix(version)
	if suffix == "" then
		return baseName
	end
	local verName = string.gsub(baseName,"%.png$",suffix..".png")
	if verName ~= baseName and CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(verName) then
		return verName
	end
	return baseName
end

function acQmngyVoApi:getMainBgPath(version)
	local ver = tonumber(version)
	if ver == nil then
		ver = tonumber(self:getVersion())
	end
	if ver ~= 2 and ver ~= 3 then
		ver = 1
	end
	return "public/acQmngy/acQmngy_bkg_"..ver..".jpg"
end

function acQmngyVoApi:canReward()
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

function acQmngyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acQmngyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end
	return str
end

-- 领奖时间的字符串
function acQmngyVoApi:getRwdTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(G_getWeeTs(vo.et-40000), vo.et)
	end
	return str
end

-- 活动配置
function acQmngyVoApi:getAcCfg(key)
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
function acQmngyVoApi:getAcItemNum(itemType, key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		itemNum = vo[key] or 0
	end
	return itemNum
end

function acQmngyVoApi:addAcItem(itemType, key, num)
	local vo=self:getAcVo()
	local oldNum = self:getAcItemNum(itemType, key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 格子信息
function acQmngyVoApi:getCellList(cellIndex)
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
function acQmngyVoApi:getCurBuff()
	local vo=self:getAcVo()
	return vo.buff
end

-- 获取当前的百合花进度值
function acQmngyVoApi:getScheduleValue()
	local itemCfg = self:getAcCfg("acProp2")
	local itemFormat = FormatItem(itemCfg)[1]
	local itemNum = self:getAcItemNum(itemFormat.type, itemFormat.key)
	return itemNum
end

-- 可领取的进度奖励的个数
function acQmngyVoApi:getScheduleRewardNum()
	local rewardBoxNum = 0
	local nextScheduleRInex = 0
	local nextScheduleNum = 0 -- 达到下一阶段奖励条件的目标进度
	local isReachMax = false

	local vo=self:getAcVo()
	if vo == nil then
		do return rewardBoxNum end
	end
	local itemNum = acQmngyVoApi:getScheduleValue()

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
function acQmngyVoApi:getLogintaskCfg(taskIndex)
	local cfgInfo
	if taskIndex then
		cfgInfo = acQmngyVoApi:getAcCfg("loginReward")[taskIndex]
	else
		cfgInfo = acQmngyVoApi:getAcCfg("loginReward")
	end
	return cfgInfo
end

-- 获取下一阶段即将领取的进度奖励阶段
function acQmngyVoApi:getNextScheduleR()
	local rewardCfg = self:getAcCfg("rewardList")

	local rIndex = 1

	return rIndex
end

-- 判断某个登录任务是不是有奖励可以领取
function acQmngyVoApi:canLoginReward(taskIndex)
	local acVo = acQmngyVoApi:getAcVo()
	local canReward = false
	if acVo and activityVoApi:isStart(acVo) then
		local taskAllData = acVo.loginReward or {}
		local taskCfg = acQmngyVoApi:getLogintaskCfg(taskIndex)
		local isUnlock = (acVo.record and acVo.record ~= 0)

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

function acQmngyVoApi:getNextStageRIndex()
	local acVo = acQmngyVoApi:getAcVo()
	local stageList = acVo.rewardList
	local rIndex = nil
	for k, v in pairs(stageList) do
		if v == 0 then
			rIndex = k
			do break end
		end
	end
	return rIndex
end

-- 跳过动画的勾选状态
function acQmngyVoApi:getJumpEffFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_jumpEffFlag"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acQmngyVoApi:setJumpEffFlag(flagValue)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_jumpEffFlag"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

---------------------------------------------------------------------------------

-- 刷新接口
function acQmngyVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.qmngy then
			acQmngyVoApi:updateData(sData.data.qmngy)
			if callback then
				callback()
			end
		end
	end

	socketHelper:sendReq("active.qmngy.refresh",{},realSwitchSubTab)
end

-- 领登录任务奖励
function acQmngyVoApi:getTaskReward(taskIndex, callback, getAll)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)	
			end
			self:updateData(sData.data.qmngy)
			if callback then
				callback()
			end		
			-- 打点 通行证任务领取情况  loginReward
			if taskIndex then
				G_dadian2("ac_qmngy_taskLogin_"..taskIndex, 1)
			end
		end
	end
	-- 领任务奖励
	socketHelper:sendReq("active.qmngy.getLoginReward",{idx=taskIndex, auto=getAll},requestCallBack)
end

-- 扔骰子 throwType == 1 普通投掷 2 精准投掷  targetNum -- 精准投掷的目标点数
function acQmngyVoApi:throwDice(throwType, callback, targetNum, diceForceFlag)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			self:updateData(sData.data.qmngy)
			if callback then
				callback(sData)
			end		
			-- 打点 普通骰子投掷数量 如意骰子投掷数量
			G_dadian2("ac_qmngy_throwDice_"..throwType, 1)
		end
	end

	socketHelper:sendReq("active.qmngy.randDice",{rand_type=throwType, dice_v=targetNum, issuper=diceForceFlag==true and 1 or nil},requestCallBack)
end

-- 直购测试
function acQmngyVoApi:chargeTest(price, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end

	socketHelper:sendReq("active.qmngy.testCharge",{idx=price},requestCallBack)
end

-- 国外金币购买
function acQmngyVoApi:buyrecord(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
			--直购解锁情况 
			G_dadian2("ac_qmngy_buyrecord", 1)
		end
	end
	socketHelper:sendReq("active.qmngy.buyrecord",{},requestCallBack)
end

function acQmngyVoApi:isOpen()
    local vo = self:getAcVo()
    local startTime = vo.st
    local endTime = vo.et
    if vo.acCfg and startTime and endTime and 
        base.serverTime >= startTime and 
        base.serverTime < endTime then

        local limitLv = vo.acCfg.levelLimit
        local level = playerVoApi:getPlayerLevel()
        if level >= limitLv then 
            return 0 --活动开启
        else --等级不够
            return 1, limitLv
        end
    end
    return 2
end

function acQmngyVoApi:main(layerNum)
    local status, limitLv = self:isOpen()
    if status == 1 then --等级不够
        local tipStr = getlocal("local_war_level_limit", {limitLv})
        --飘字
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                tipStr, 28)
        return
    elseif status == 2 then --活动没开
        local tipStr = getlocal("activity_notstart")
        --飘字
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                tipStr, 28)
        return
    end
	
	self:showDialog(layerNum)
end

-- 打开主界面
function acQmngyVoApi:showDialog(layerNum)
	local function refreshCallFunc()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyDialog"
		local acTitle = self:getVersionLocal("activity_qmngy_title")
		local openDialog=acQmngyDialog:new()
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, acTitle, true, layerNum, nil, nil, 1, true)
		sceneGame:addChild(vd,layerNum + 1)
	end
	self:requestInitData(refreshCallFunc)
end

-- 骰子获取途径的弹板
function acQmngyVoApi:showPropGetWaysSD(layerNum, acType, wayTb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local dialog = acFhjtbGetDiceSD:new()
	dialog:showGet(layerNum, acType, wayTb)
end

function acQmngyVoApi:getActivePropInfo(key, pid)
	local nameVer,descVer,iconVer = "","",""
	local ret = {
        name = getlocal("ac_"..key.."_name"..nameVer),
        desc = "ac_"..key.."_desc"..descVer,
        pic = "ac_"..key.."_icon"..iconVer..".png",
        iconbg = "equipBg_blue.png",
	}
	return ret
end
function acQmngyVoApi:getAcIconSp()
	local verString = self:getVersion(true)
	if verString and tonumber(verString) and tonumber(verString) > 1 then
		return CCSprite:createWithSpriteFrameName("ac_qmngy_icon"..verString..".png")
	end
	return CCSprite:createWithSpriteFrameName("ac_qmngy_icon.png")
end

function acQmngyVoApi:showRewardDialog(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyshowRewardDialog"
	local td = acQmngyshowRewardDialog:new()
	local titleStr = self:getVersionLocal("ac_qmngy_bossRwdTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 560, height = 480, operateCb = callback}
	td:init(params)
end

-- 总的成就点数
function acQmngyVoApi:getAchiPoint()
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

-- 领成就任务奖励
function acQmngyVoApi:getAchTaskR(taskType, idx, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.qmngy)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_qmngy_achiReward_"..taskType.."_"..idx, 1)
		end
	end
	socketHelper:qmngy_getTaskR(requestCallBack, taskType, idx)
end

-- 领成就大奖
function acQmngyVoApi:getAchBigR(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.qmngy)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_qmngy_achiBigReward", 1)
		end
	end
	socketHelper:qmngy_getAchiBigR(requestCallBack)
end

-- 成就任务
function acQmngyVoApi:getTaskData()
	local tData = {}
	local vo = self:getAcVo()
	local taskCfg = self:getAcCfg("taskList")
	for i = 1, 5, 1 do
		local typeKey = "qmngy"..i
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

function acQmngyVoApi:checkHasAchiR()
	local acVo = acQmngyVoApi:getAcVo()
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

-- 成就面板是否有可领奖励（任务奖励或成就大奖）
function acQmngyVoApi:checkHasAchiPanelR()
	local vo = self:getAcVo()
	if vo == nil or activityVoApi:isStart(vo) == false then
		return false
	end

	if self:checkHasAchiR() == true then
		return true
	end

	local needP = vo.acCfg and vo.acCfg.pointNeed
	local achiPoint = self:getAchiPoint()
	local bigRFlag = vo.bigr or 0
	if bigRFlag == 0 and needP and achiPoint >= needP then
		return true
	end
	return false
end

-- 成就任务弹板
function acQmngyVoApi:showAchiTaskSD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyAchiTaskSD"
	local td = acQmngyAchiTaskSD:new()
	local titleStr = getlocal("ac_yjxd_task_tab_2")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 535, height = 710, closeCallBack=closeCallFunc, noTouch=true}
	td:init(params)
end


function acQmngyVoApi:getAcPropNum(key)
	local num = 0
	local vo = self:getAcVo()
	if vo and key then
		num = vo[key] or 0
	end
    return num
end

function acQmngyVoApi:showPassportDialog(layerNum,cb)
    local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyPassportDialog"
		local openDialog=acQmngyPassportDialog:new(cb)
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, acQmngyVoApi:getVersionLocal("ac_qmngy_btnPassport"), true, layerNum, nil, nil, 1, true)
		sceneGame:addChild(vd, layerNum)
	end
	showDialog()
end

function acQmngyVoApi:getFireCostItemLeftNum()
	local fireCostItem = FormatItem(acQmngyVoApi:getAcCfg("acProp2"), nil, true)[1]
	return acQmngyVoApi:getAcPropNum(fireCostItem.key)
end

function acQmngyVoApi:getBossCurHp()
	local maxNum = self:getAcCfg("bossHp") or 0
	local leftNum = maxNum
	local vo = self:getAcVo()
	if vo and vo.attackinfo then
		leftNum = vo.attackinfo.blood or 0
	end
	return leftNum, maxNum
end

function acQmngyVoApi:requestFire(callback, num, manualReward)
	local function rCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.qmngy then
				acQmngyVoApi:updateData(sData.data.qmngy)
			end
			local rewardData = sData.data and sData.data.reward or nil
			if rewardData and manualReward ~= true then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback(rewardData, sData.data)
			end
		end
	end
	socketHelper:sendReq("active.qmngy.attack",{num=num}, rCallBack)
end

function acQmngyVoApi:requestRankList(callback)
	local function rCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self.rankList = sData.data.rlist
			if callback then
				callback()
			end
		end
	end
	socketHelper:sendReq("active.qmngy.getrank",{}, rCallBack)
end

function acQmngyVoApi:requestRankReward(callback)
	local function rCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.qmngy then
			acQmngyVoApi:updateData(sData.data.qmngy)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:sendReq("active.qmngy.rankreward",{}, rCallBack)
end

function acQmngyVoApi:requestBossInfo(callback)
	local function rCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.qmngy then
			acQmngyVoApi:updateData(sData.data.qmngy)
			if callback then
				callback()
			end
		end
	end
	socketHelper:sendReq("active.qmngy.getboss",{}, rCallBack)
end

function acQmngyVoApi:requestDmgReward(callback)
	local stageNum = self:getNextStageRIndex()
	if stageNum == nil then
		do return end
	end
	local function rCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.qmngy then
			acQmngyVoApi:updateData(sData.data.qmngy)
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			-- 打点 累积伤害奖励
			G_dadian2("ac_qmngy_scheduleReward"..stageNum, 1)
			if callback then
				callback()
			end
		end
	end
	socketHelper:sendReq("active.qmngy.getJinduReward",{idx=stageNum}, rCallBack)
end

function acQmngyVoApi:getBossTotalDmg()
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.bossDmgTotal then
		bRet = vo.bossDmgTotal
	end
	return bRet
end

function acQmngyVoApi:getBossDmgSchedule()
	local cur = self:getBossTotalDmg()
	local cfg = self:getAcCfg("rewardList")
	local need = cfg[#cfg].need
	local nextLv = self:getNextStageRIndex()
	if cfg and nextLv and cfg[nextLv] then
		need = cfg[nextLv].need
	end
	return cur, need
end

function acQmngyVoApi:checkBossDmgRwdIsComplete()
	return self:getNextStageRIndex() == nil
end

function acQmngyVoApi:checkBossDmgCanRwd()
	if self:checkBossDmgRwdIsComplete() == false then
		local cur, need = self:getBossDmgSchedule()
		return cur >= need
	end
	return false
end

function acQmngyVoApi:getBossDmgRwd()
	local cfg = self:getAcCfg("rewardList")
	local nextLv = self:getNextStageRIndex()
	if nextLv == nil then -- 已全部领取
		return cfg[#cfg].r
	else
		if cfg and cfg[nextLv] then
			return cfg[nextLv].r
		end
	end
end

function acQmngyVoApi:getRankList()
	return self.rankList or {}
end

function acQmngyVoApi:checkCanRankReward()
	local vo = self:getAcVo()
	if vo and vo.rankFlag == nil then
		return true
	end
	return false 
end

function acQmngyVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acQmngyVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acQmngyVoApi:getMyRank()
	local bRet = nil
	local list = self:getRankList()
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getUid()) then
				bRet = k
			end
		end
	end
	return bRet
end

function acQmngyVoApi:checkRankCanReward()
	local myRank = self:getMyRank()
	if myRank and self:checkCanRankReward() == true and self:checkIsDisplayStatus() == true then
		return true
	end
	return false
end

function acQmngyVoApi:showRankRwdSD(layerNum,parent,myRank)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyRankRwdSD"
    local td=acQmngyRankRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760, myRank=myRank}
    td:init(params)
end

function acQmngyVoApi:showRankDialog(layerNum)
	local function rCallBack()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acQmngyRankDialog"
		local td=acQmngyRankDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mainRank"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestRankList(rCallBack)
end

-- 攻击是否击杀boss
function acQmngyVoApi:checkAttackKillBoss()
	local vo = self:getAcVo()
	if vo and vo.attackinfo and vo.attackinfo.killflag == 1 then
		return true
	end
	return false
end

-- 跳过动画的勾选状态
function acQmngyVoApi:getForceAttackFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_forceAttackFlag"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acQmngyVoApi:setForceAttackFlag(flagValue)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_forceAttackFlag"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

-- 攻击boss掉血数量，
function acQmngyVoApi:getBossSubLife()
	local vo = self:getAcVo()
	if vo and vo.attackinfo and vo.attackinfo.dmg then
		local normalDmg = vo.attackinfo.dmg[1] or 0
		local buffDmg = vo.attackinfo.dmg[2] or 0
		return normalDmg, buffDmg
	end
	return 0, 0
end

-- 是否初次进入活动
function acQmngyVoApi:isFirstOpenActivity()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_firstOpenFlag"
	local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	if str == "1" then
		return false
	else
		CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, "1")
		CCUserDefault:sharedUserDefault():flush()
		return true
	end
end

-- 超级投掷的勾选状态
function acQmngyVoApi:getForceDiceFlag(idx)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_forceDiceFlag"..idx
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acQmngyVoApi:setForceDiceFlag(idx,flagValue)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acQmngy_forceDiceFlag"..idx

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end
