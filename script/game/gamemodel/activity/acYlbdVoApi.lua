acYlbdVoApi={
	mInfoTs = 0 -- 上次请求地图小boss信息的时间戳
}

function acYlbdVoApi:getAcVo()
	return activityVoApi:getActivityVo("ylbd")
end

function acYlbdVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYlbdVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	
	if self:checkHasAchiR() == true then -- 成就奖励
		do return true end
	end

	if self:checkHasNewMonster() == true then -- 是不是有新分享的小怪
		do return true end
	end

	return canReward
end

-- 活动配置
function acYlbdVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acYlbdVoApi:clearAll()
    self.mInfoTs = 0
end

-- 是不是领奖期
function acYlbdVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 获取兵力值、下次兵力值回复时间
function acYlbdVoApi:getEnergy()
	local maxEnergyNum = self:getAcCfg("maxEnergy") -- 兵力值上限
	local leftEnergyNum, nextRecoverTime = 0, 0
	-- 进攻次数上限
	local vo = self:getAcVo()
	if vo then
		local curEnergyNum = vo.energy or 0
		local addNum = 0
		local passTime = 0 -- 下一次进攻次数恢复已经走过的时间
		local recInterval = self:getAcCfg("recoverTime")

		if vo.energycd and curEnergyNum < maxEnergyNum then
			addNum = math.floor((base.serverTime-vo.energycd)/recInterval)
			if addNum >= 0 then
				passTime = base.serverTime - (vo.energycd + addNum*recInterval)
			end
		end
		leftEnergyNum = (curEnergyNum + math.max(0, addNum))
		if leftEnergyNum < maxEnergyNum and vo.energycd and passTime then
			nextRecoverTime = recInterval - passTime
		end
	end
	return math.min(maxEnergyNum, leftEnergyNum), nextRecoverTime, maxEnergyNum
end

function acYlbdVoApi:getBossAttackTime()
	local vo = self:getAcVo()
	local atkTime = 0
	local costProp = FormatItem(self:getAcCfg("acProp1"))[1]
	if vo then
		atkTime = vo[costProp.key] or 0
	end
	return atkTime
end

-- 购买进攻需要消耗的钻石数
function acYlbdVoApi:getBuyAtkCost()
	-- 当前已经购买几次进攻次数
	local gemCost
	local costCfg = self:getAcCfg("buyAttackGems")
	local vo = self:getAcVo()
	if vo and vo.buyTime then
		gemCost = costCfg[math.min(vo.buyTime+1, #costCfg)]
	else
		gemCost = costCfg[1]
	end
	return gemCost
end

-- 购买兵力值需要消耗的钻石数
function acYlbdVoApi:getBuyEnergyCost()
	-- 当前已经购买几次兵力值
	local gemCost
	local costCfg = self:getAcCfg("buyEnergyGems")
	local vo = self:getAcVo()
	if vo and vo.be then
		gemCost = costCfg[math.min(vo.be+1, #costCfg)]
	else
		gemCost = costCfg[1]
	end
	return gemCost
end

-- 大boss的配置
function acYlbdVoApi:getBossCfg(bIdx)
	local bList = self:getAcCfg("bossList")
	if bIdx then
		return bList[bIdx]
	else
		return bList
	end
end

-- 判断是不是有可领取的成就奖励
function acYlbdVoApi:checkHasAchiR()
	local achTaskList = self:getAchTaskData()
	local hasR = false

	for k, tInfo in pairs(achTaskList) do  -- {{yl1, 进度, 奖励领取状态, 任务配置, 任务下标, 排序, 奖励状态}}
		local rStatus = tInfo[7]
        if rStatus == 0 then
			hasR = true
			do break end
        end
	end
	return hasR
end

-- 当前已经击杀的最后一个大boss的id，下一个要击杀的boss的id
function acYlbdVoApi:getLastBid()
	local vo = self:getAcVo()
	local lastId = nil
	local nextId = 1
	if vo then
		local bInfo = vo.bInfo
		if bInfo then
			if bInfo[3] > 0 then -- 当前这个没打完
				if bInfo[1] == 1 then
					lastId = nil
					nextId = bInfo[1]
				else
					lastId = bInfo[1] - 1
					nextId = bInfo[1]
				end
			else
				lastId = bInfo[1]
				nextId = lastId + 1
			end
		end
	end
	return lastId, nextId
end

-- 判断是不是所有的大boss都打完了
function acYlbdVoApi:bossAllFinish()
	local allFinish = true
	local lastBid, nextId = self:getLastBid()
	if self:getBossCfg(nextId) ~= nil then
		allFinish = false
	end
	return allFinish
end

-- 当前的搜集进度
function acYlbdVoApi:getCurSearchSch()
	local vo = self:getAcVo()
	local pInfo = FormatItem(self:getAcCfg("pointProp"))[1]
	-- local curSch = vo[pInfo.key] or 0
	local curSch = vo.p or 0
	local needSch = 0 -- 需要的累计进度

	-- 当前的搜集进度	
	local lastBossId, nextId = self:getLastBid()-- 上一个击杀的boosid
	if self:getBossCfg(nextId) then
		local bCfg = self:getBossCfg(nextId)
		needSch = bCfg.pointNeed
	end
	
	return curSch, needSch
end

-- 当前召唤boss的信息
function acYlbdVoApi:getCallBossInfo()
	local bossInfo, escapeTS
	local vo = self:getAcVo()
	if vo and vo.bInfo then
		bossInfo = vo.bInfo
		local bKey = vo.bInfo[1] -- 怪物等级
		local bCfg = self:getBossCfg(bKey)
		escapeTS = vo.bInfo[2] -- boss逃跑时间
	end
	return bossInfo, escapeTS
end

-- 召唤道具
function acYlbdVoApi:getCostProp()
	local vo = self:getAcVo()
	return FormatItem(vo.acCfg.acProp2)[1]
end

-- 召唤道具数量
function acYlbdVoApi:getCostPropOwnNum()
    local num = 0
	local vo = self:getAcVo()
	if vo then
		local needProp = self:getCostProp()
		num = vo[needProp.key] or 0
	end
    return num
end

-- 成就任务数据
function acYlbdVoApi:getAchTaskData()
	local allTaskCfg = self:getAcCfg("achieveList")
	local taskList = {} -- {{yl1, 进度, 奖励领取状态, 任务配置, 任务下标, 排序标识, 奖励是否可领取}}
	local vo = self:getAcVo()

	for i = 1, 2, 1 do
		local taskKey = "yl"..i
		local sData = vo[taskKey] or {}
		local tempCfg = allTaskCfg[taskKey]
		if true then
			if taskKey == "yl1" then -- 对军团boss造成n点伤害
				local showTaskIndex = 1

				local bIdx = self:getLastBid()
				local callBossInfo = self:getCallBossInfo()
				if callBossInfo then
					bIdx = callBossInfo[1]
				end
				for i = 1, #tempCfg, 1 do
					local tempKey = "b"..i
					if vo[taskKey] and vo[taskKey][tempKey] and tempCfg[i].value <= vo[taskKey][tempKey][1] and vo[taskKey][tempKey][2] == 0 then -- 有能领的奖励
						if (bIdx and bIdx == i and callBossInfo and callBossInfo[3] <= 0) then
							showTaskIndex = i
							do break end
						elseif bIdx and bIdx > i then
							showTaskIndex = i
							do break end
						end
					elseif bIdx and tempCfg[i].npc <= bIdx then -- 最新一个需要击杀的boss
						showTaskIndex = i
					end
				end

				for k, v in pairs(tempCfg) do
					local tempKey = "b"..k
					local taskSch = 0
					local rFlag = 0
					local sortFlag = 1 -- 0 可领奖 1 未完成 2 已领奖

					if vo[taskKey] and vo[taskKey][tempKey] then
						taskSch = vo[taskKey][tempKey][1]
						rFlag = vo[taskKey][tempKey][2]
					end

					if k < showTaskIndex then
						if rFlag == 1 then
							sortFlag = 2
						elseif taskSch >= v.value then -- 可领奖的
							sortFlag = 0
						end
					elseif k == showTaskIndex then
						if rFlag == 1 then
							sortFlag = 2
						elseif taskSch >= v.value then
							if (bIdx and bIdx > k) or (bIdx == k and callBossInfo and callBossInfo[3] <= 0) then -- 当前boss等级不小于需求等级并且被击杀
								sortFlag = 0
							end
						end
					else
						if taskSch >= v.value then
							if rFlag == 1 then
								sortFlag = 2
							else
								sortFlag = 0
							end
						end						
					end

					local sortIdx = sortFlag*1000+k
					local tempData = {taskKey, taskSch, rFlag, v, k, sortIdx, sortFlag}
					table.insert(taskList, tempData)
				end
			elseif taskKey == "yl2" then
				local taskSch = 0
				local rFlag = 0
				local showTaskIndex = 1
				local sortIdx = -1
				local rStatus = 1 -- 0 可领奖 1 未完成 2 已领奖
				for i = 1, #tempCfg, 1 do
					local tempKey = "b"..i
					if vo[taskKey] and vo[taskKey][tempKey] and tempCfg[i].value <= vo[taskKey][tempKey][1] and vo[taskKey][tempKey][2] == 0 then -- 第一个能领奖励的
						showTaskIndex = i
						rStatus = 0
						do break end
					elseif vo[taskKey] == nil or (vo[taskKey] and vo[taskKey][tempKey] and tempCfg[i].value > vo[taskKey][tempKey][1]) or (vo[taskKey] and vo[taskKey][tempKey] == nil) then -- 第一个没完成的
						showTaskIndex = i
						do break end
					elseif i == #tempCfg then -- 最后一个任务
						showTaskIndex = i
						rStatus = 2
					end
				end
				if vo[taskKey] and vo[taskKey]["b"..showTaskIndex] then
					taskSch = vo[taskKey]["b"..showTaskIndex][1]
					rFlag = vo[taskKey]["b"..showTaskIndex][2]
				end
				local tCfg = tempCfg[showTaskIndex]
				local tempData = {taskKey, taskSch, rFlag, tCfg, showTaskIndex, sortIdx, rStatus}
				table.insert(taskList, tempData)
			end
		end

	end

	local function sortFunc(a,b)
		if a and b and a[6] and b[6] then
			return a[6] < b[6]
		end
	end
	table.sort(taskList,sortFunc)

	return taskList
end

-- boss相关处理
function acYlbdVoApi:setBossOldHp(lifesub)
	local vo = acYlbdVoApi:getAcVo()
	if vo.bInfo and vo.bInfo[3] then
        vo.bInfo[3]=vo.bInfo[3]-lifesub
    end
end

-- 是不是有正在进攻中的行军队列
function acYlbdVoApi:checkHasAttackSlotVo(mid)
    local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
	local otherBossSlotNum = 0
    if slotTb and SizeOfTable(slotTb)>0 then
        for k,v in pairs(slotTb) do
            if v.type==G_landType_acYlbd and v.ylbdFlag==1 then
				if G_checkIsSameNumber(v.ylbd, playerVoApi:getUid()) and mid == v.mid then -- 自己的小boss
					if v.bs ~= nil then -- 返回的队列
						return false
					else -- 当前有正在出征的队列
						return true
					end
				else -- 别人分享的 todo
					if v.bs == nil then
						if G_checkIsSameString(mid, v.mid) then -- 这个点已经派出部队了
							return true
						else
							otherBossSlotNum = otherBossSlotNum + 1
						end
					end
				end
            end
        end
    end
	-- 当前已经接受的分享小怪的数量
	local shareList = self:filterInviteList()
	local acceptMonsterNum = 0
	local isExist = false -- 当前这个点是不是在当前接受的小怪中
	for k, bInfo in pairs(shareList) do
		if bInfo and type(bInfo) == "table" and bInfo[5] >= base.serverTime and bInfo[10] > 0 then
			acceptMonsterNum = acceptMonsterNum + 1
			if G_checkIsSameString(mid, bInfo[7][1]) == true then
				isExist = true
			end
		end
	end
	-- 是不是自己召唤的怪
	local isSelfM = false
	local vo = acYlbdVoApi:getAcVo()
    local selfBoss = vo.selfBoss

    if selfBoss and selfBoss[3] and selfBoss[3] > base.serverTime then
        if G_checkIsSameNumber(mid, selfBoss[5][1]) then
			isSelfM = true
		end
    end
	
	-- if isSelfM == false and ((otherBossSlotNum >= self:getAcCfg("attackLimit")) or (acceptMonsterNum >= self:getAcCfg("attackLimit") and isExist == false)) then
	if isSelfM == false and (acceptMonsterNum >= self:getAcCfg("attackLimit") and isExist == false) then
		return true, true -- 是否能派出，是否到达派出部队上限
	end
    return false
end

-- 分享列表过滤
function acYlbdVoApi:filterInviteList(isAll)
	local retTb = {}
	local vo = acYlbdVoApi:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local inviteList = vo.invite or {}
		for k, v in pairs(inviteList) do
			if base.serverTime < v[5] and v[10] > 0 then
				if isAll == true then
					table.insert(retTb, v)
				elseif v[9] == 1 then
					table.insert(retTb, v)
				end
			end
		end
	end

	return retTb
end

-- 最后一个被分享的小怪信息时间戳
function acYlbdVoApi:getLastShareTs()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acYlbd_shareBossTS"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acYlbdVoApi:setLastShareTs(timeStamp)
	local valueStr = ""
	if timeStamp and timeStamp > base.serverTime then
		valueStr = timeStamp
	end
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acYlbd_shareBossTS"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, valueStr)
	CCUserDefault:sharedUserDefault():flush()
end

-- 判断是不是有新分享的小怪
function acYlbdVoApi:checkHasNewMonster()
	local vo = acYlbdVoApi:getAcVo()
	local hasNew = false
	local mList = self:filterInviteList(true)
	local lastTs = acYlbdVoApi:getLastShareTs() -- 最后一个被分享的小怪时间戳
	if #mList > 0 then
		-- 最新一个被分享的小怪
		if lastTs == nil or lastTs == "" then
			hasNew = true
		else
			local firstM = mList[1]
			if tonumber(lastTs) < firstM[5] then
				hasNew = true
			end
		end
	end
	return hasNew
end

-- 刷新接口
function acYlbdVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_get(realSwitchSubTab)
end

-- 排行榜数据
function acYlbdVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if sData.data.rlist and callback then
				callback(sData.data.rlist)
			end
		end
	end
	socketHelper:ylbd_rank(realSwitchSubTab)
end

-- 召唤大boss
function acYlbdVoApi:callBoss(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_callBoss(realSwitchSubTab)
end

-- 购买进攻次数
function acYlbdVoApi:buyAttack(callback, gemCost)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			-- playerVoApi:setGems(playerVoApi:getGems()-gemCost)

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_buyAtk(realSwitchSubTab)
end

-- 购买兵力值
function acYlbdVoApi:buyEnergy(callback, gemCost)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			-- playerVoApi:setGems(playerVoApi:getGems()-gemCost)

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_buyEnergy(realSwitchSubTab)
end

-- 打大boss callBack2 -- boss已经消失的回调
function acYlbdVoApi:attackCallBoss(callback, callBack2)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback(sData.data)
			end
		else
			-- if sData and sData.data then
			-- 	self:updateData(sData.data)
			-- end
			self:requestInitData(callBack2)
		end
	end
	socketHelper:ylbd_atkBigBoss(realSwitchSubTab)
end

-- 设置部队
function acYlbdVoApi:setTroops(troops, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_setTroops(troops, realSwitchSubTab)
end

-- 分享boss
function acYlbdVoApi:shareBoss(uidTb, callback)
	local vo = acYlbdVoApi:getAcVo()
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback(sData.data)
			end
		end
	end
	if vo and activityVoApi:isStart(vo) == true and vo.selfBoss and vo.selfBoss[3] > base.serverTime and vo.selfBoss[6] > 0 then
		socketHelper:ylbd_shareBoss(uidTb, realSwitchSubTab)
	else -- 自己当前召唤的boss已经没了
		G_showTipsDialog(getlocal("ac_ylbd_tips_monsterDisappear"))
	end 
end

-- 搜索boss
function acYlbdVoApi:searchBoss(callback)
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if(selfAlliance==nil)then
		G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
		do return end
	end
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_search(realSwitchSubTab)
end

-- 被分享的boss列表 showSD 跳转到boss列表
function acYlbdVoApi:otherBossList(callback, showSD, layerNum, closeSDFunc)
	if self:isRewardTime(false) == true then
        do return end
    end
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback(sData.data)
			end

			if showSD == true then
				self:showBossListSD(layerNum, closeSDFunc)
			end
		end
	end
	socketHelper:ylbd_otherBossList(realSwitchSubTab)
end

-- 领成就奖励
function acYlbdVoApi:getAchR(atype, ahid, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data then
				self:updateData(sData.data)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ylbd_achiR(atype, ahid, realSwitchSubTab)
end

-- 进攻记录
function acYlbdVoApi:getAttackLog(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local logData = sData.data.log or {}
			if callback then
				callback(logData)
			end
		end
	end
	socketHelper:ylbd_atkLog(realSwitchSubTab)
end

-- 地图小怪数据
function acYlbdVoApi:getMonsterInfo(mid, callback, refreshUIFunc)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local mData = sData.data.mdata or {}

			if sData.data then
				self:updateData(sData.data)
			end
			if next(mData) == nil then
				G_showTipsDialog(getlocal("ac_ylbd_tips_withoutBoss"))
				if refreshUIFunc then
					refreshUIFunc()
				end
			else
				if callback then
					callback(mData)
				end
			end
		end
	end
	socketHelper:ylbd_monsterInfo(mid, realSwitchSubTab)
end 

-- 活动主界面
function acYlbdVoApi:showDialog(layerNum, closeCallFunc)
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if(selfAlliance==nil)then
		G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
		do return end
	end
	local function showDialog()
		local acTitle="activity_ylbd_title"
		local vo = self:getAcVo()
		if vo and vo.appear > 1 then
			acTitle="activity_ylbd_title_v"..vo.appear
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdDialog"
		local openDialog=acYlbdDialog:new(closeCallFunc)
		local tabTb = {}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
		sceneGame:addChild(vd,layerNum+1)
    end
    self:requestInitData(showDialog)
end

-- 召唤boss部队设置界面
function acYlbdVoApi:showSetTroops(layerNum)
	-- 当前boss数据
	
	local vo = acYlbdVoApi:getAcVo()
	local troopsInfo = vo.atkTroop -- 当前已经设置的部队数据
	local bInfo, escapeTS = self:getCallBossInfo() -- boss信息
	local leftNum = self:getBossAttackTime() -- 剩余进攻次数

	local function fightFun(parmTb)
		local function setCallBack()
			if not troopsInfo and bInfo and escapeTS and escapeTS > base.serverTime and leftNum > 0 then -- 直接战斗

				local function refrshUI()
					-- 刷新相关界面
					eventDispatcher:dispatchEvent("acYlbd.attackBoss")
				end

				local function showBattle(sData)
					local function closeResult()
						if sData.reward then
							FormatItem2(sData.reward, true,true)
						end
						refrshUI()
					end

					-- 战报
					local battleData={}
					battleData.data={}
					battleData.data.report=sData.report
					battleData.data.report.t[1]={{},{"a99999",1},{},{},{},{}}
					battleData.battleType = G_FIGHT_TYPE_YLBD
					battleData.isReport = true 
					battleData.dmg = sData.ylbd.damage
					battleData.bLv = vo.bInfo[1]

					require "luascript/script/game/scene/gamedialog/Boss/BossBattleSceneNew"
					BossBattleSceneNew:initData(battleData, nil, closeResult)
				end

				self:attackCallBoss(showBattle, refrshUI)
			end
		end
		self:setTroops(parmTb, setCallBack)
	end
	GF_showSetTankDialog(layerNum, G_FIGHT_TYPE_YLBD, {fightFun=fightFun, btnStr=getlocal("collect_border_save")})
end

-- 排行榜
function acYlbdVoApi:showRankDialog(layerNum, closeCallFunc)
	local function realOpen()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdRankDialog"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdRankTab1"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdRankTab2"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdRankTab3"
		
		local acTitle="mainRank"
		local openDialog=acYlbdRankDialog:new(closeCallFunc)
		local tabTb = {getlocal("ac_ylbd_lb_rankTab1"),getlocal("ac_ylbd_lb_rankTab2"),getlocal("ac_ylbd_lb_rankTab3")}
		local vd
		local vo = self:getAcVo()
		-- if vo and vo.appear == 3 then
		-- 	vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
		-- else
		if true then
			vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
		end
		sceneGame:addChild(vd,layerNum)
	end
	realOpen()
end

-- 排行奖励预览弹板 {{range={1, 2}, r={p={xxx=1, index=1}}}, {range={3, 5}, r={p={xxx=1, index=1}}}}
function acYlbdVoApi:showRankRewardSD(layerNum, rTb, descStr)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankRewardSD"
	local td = acJjjgRankRewardSD:new(rTb)
	local titleStr = getlocal("arena_rankReward")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 670, noTouch=true, botDesc=descStr}
	td:init(params)
end

-- 奖励总览
function acYlbdVoApi:showRewardDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdRewardSD"
	local td = acYlbdRewardSD:new()
	local titleStr = getlocal("ac_dlft_lb_rewardPreviewTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
	td:init(params)
end

-- 进攻记录
function acYlbdVoApi:showAttackLog(layerNum)
	local function reqCallFunc(log)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdAttackLogSD"
		local td = acYlbdAttackLogSD:new(log)
		local titleStr = getlocal("ac_ylbd_lb_attackLog")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
		td:init(params)
	end

	self:getAttackLog(reqCallFunc)
end

-- 可以分享的玩家列表
function acYlbdVoApi:showShareSD(layerNum)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data then
				self:updateData(sData.data)
			end

			local members = {}
			if sData.data and sData.data.members then
				members = sData.data.members
			end

			require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdShareSD"
			local td = acYlbdShareSD:new(members)
			local titleStr = getlocal("unionDrill_invite")
			local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
			local vo = self:getAcVo()
			td:init(params)
		end
	end
	socketHelper:ylbd_sharedList(realSwitchSubTab)
end

-- 被分享的boss列表
function acYlbdVoApi:showBossListSD(layerNum, closeSDFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdBossListSD"
	local td = acYlbdBossListSD:new(closeSDFunc)
	local titleStr = getlocal("ac_ylbd_lb_bossList")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true, needRefresh=true}
	td:init(params)
end

-- 成就弹板
function acYlbdVoApi:showAchSD(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdAchSD"
	local td = acYlbdAchSD:new(callBack)
	local titleStr = getlocal("achievement_name")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
	td:init(params)
end

-- boss进攻弹板
function acYlbdVoApi:showBossInfoSD(layerNum, island)
	if self:isRewardTime(true) == true then
		do return end
	end
	local function reqCallFunc(mData)
		self.mInfoTs = base.serverTime
		if (mData == nil or next(mData) == nil) and worldBaseVoApi:checkHasMapData(island.x,island.y) == true then
			G_showTipsDialog(getlocal("ac_ylbd_tips_withoutBoss"))

			if worldScene.clayer~=nil then
				worldScene:worldBaseTick()
			end
			worldBaseVoApi:removeBaseVo(island.x,island.y)
			do return end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdMapBossInfoSD"
		local td = acYlbdMapBossInfoSD:new(island, mData)
		local titleStr = ""
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 490, noTouch=true, needRefresh=true}
		td:init(params)
	end
	if self.mInfoTs > 0 and base.serverTime - self.mInfoTs < 3 then
		G_showTipsDialog(getlocal("tacLottery_requestLater"))
	else
		self:getMonsterInfo(island.id, reqCallFunc)
	end
end

-- 伤害排行弹板
function acYlbdVoApi:showBossHurtSD(layerNum)
	local function showSD()
		local vo = self:getAcVo()
		local rankList = vo.bossrank or {}
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdBossHurtRankSD"
		local td = acYlbdBossHurtRankSD:new(rankList)
		local titleStr = getlocal("ac_cpem_tab3")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 720, noTouch=true}
		td:init(params)
	end
	showSD()
end

-- 贡献度展示
function acYlbdVoApi:showPointSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYlbdBossPointSD"
	local td = acYlbdBossPointSD:new(callBack)
	local titleStr = getlocal("ac_ylbd_lb_bossName")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 360, noTouch=true}
	td:init(params)
end
