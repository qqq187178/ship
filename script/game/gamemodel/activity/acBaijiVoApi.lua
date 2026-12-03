acBaijiVoApi = {
	isNeedRefresh = true,
	rankDataRefreshTs = 0,--排行榜刷新列表
}--百级成就（每日领奖+做任务+排行榜）

function acBaijiVoApi:getAcVo()
	return activityVoApi:getActivityVo("levelopen")
end

function acBaijiVoApi:getAcTimeStr()
	local str=""
	local acVo = self:getAcVo()
	if acVo ~= nil then
		str=activityVoApi:getActivityTimeStr(acVo.st, acVo.et-86400)
	end

	return str
end

function acBaijiVoApi:getAcRankTimeStr()
	local str=""
	local acVo = self:getAcVo()
	if acVo ~= nil then
		str=activityVoApi:getActivityTimeStr(G_getWeeTs(acVo.et), acVo.et)
	end

	return str
end

--获得签到上限
function acBaijiVoApi:getSignMaxNum()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.signMaxNum then
		return acVo.signMaxNum
	end
	return 0
end

--获得签到领奖配置
function acBaijiVoApi:getSignRewardCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.signReward
	end
	return nil
end

--获得冲级劵兑换奖励配置
function acBaijiVoApi:getCouponRewardCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.couponReward
	end
	return nil
end

--获得每次兑换消耗的冲级劵数量
function acBaijiVoApi:getCostCoupons()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.costCoupons then
		return acVo.costCoupons
	end
	return 999999
end

--获得冲级劵可兑换的最大次数
function acBaijiVoApi:getCouponMaxNum()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.couponMaxNum then
		return acVo.couponMaxNum
	end
	return 0
end

--获取任务配置
function acBaijiVoApi:getTaskCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.taskCfg
	end
	return nil
end

--获取排行榜奖励配置
function acBaijiVoApi:getRankCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.rankCfg
	end
	return nil
end

function acBaijiVoApi:getServerRankCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.serverRankCfg
	end
	return nil
end

function acBaijiVoApi:getRankToRewardCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.rankToRewardCfg
	end
	return nil
end


--根据玩家在排行榜中的排名返回对应的奖励配置
function acBaijiVoApi:getRankRewardCfgByRank(rank)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.rankToRewardCfg and acVo.rankCfg then
		local len = SizeOfTable(acVo.rankToRewardCfg)
		for i=len,1,-1 do
			local minAndMax = acVo.rankToRewardCfg[i]
			if rank and rank >= minAndMax[1] and rank <= minAndMax[2] and i <= SizeOfTable(acVo.rankCfg) then
				return acVo.rankCfg[i]
			end
		end
	end
	return nil
end

--根据玩家所在服在排行榜中的排名返回对应的奖励配置
-- function acBaijiVoApi:getServerRankRewardCfgByRank(rank)
-- 	local acVo = self:getAcVo()
-- 	if acVo ~= nil and acVo.rankToRewardCfg and acVo.serverRankCfg then
-- 		local len = SizeOfTable(acVo.rankToRewardCfg)
-- 		for i=len,1,-1 do
-- 			local minAndMax = acVo.rankToRewardCfg[i]
-- 			if rank and rank >= minAndMax[1] and rank <= minAndMax[2] and i <= SizeOfTable(acVo.serverRankCfg) then
-- 				return acVo.serverRankCfg[i]
-- 			end
-- 		end
-- 	end
-- 	return nil
-- end

function acBaijiVoApi:getRefreshFlag()
	return self.isNeedRefresh
end

function acBaijiVoApi:setRefreshFlag()
	self.isNeedRefresh = true
end

function acBaijiVoApi:getRankRefreshTs()
	return self.rankDataRefreshTs
end

function acBaijiVoApi:getVersion( )
	local  acVo = self:getAcVo()
	if acVo then
		return acVo.version
	end
	return nil
end

function acBaijiVoApi:getRankMax()
	local  acVo = self:getAcVo()
	if acVo and acVo.rankMax then
		return acVo.rankMax
	end
	return 999999
end

function acBaijiVoApi:getRankMaxShowNum()
	local  acVo = self:getAcVo()
	if acVo and acVo.rankMaxShowNum then
		return acVo.rankMaxShowNum
	end
	return 0
end

--获得（剩余）冲级劵的数量
function acBaijiVoApi:getCouponCount()
    local acVo = self:getAcVo()
	if acVo ~= nil and acVo.couponCount then
		return acVo.couponCount
	end
	return 0
end

--获得积分的数量
function acBaijiVoApi:getPointCount()
    local acVo = self:getAcVo()
	if acVo ~= nil and acVo.pointCount then
		return acVo.pointCount
	end
	return 0
end

--获得任务数据
function acBaijiVoApi:getTaskData()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.taskData then
		return acVo.taskData
	end
	return nil
end

--获得排行榜数据
function acBaijiVoApi:getRankData()
	local acVo = self:getAcVo()
	if acVo ~= nil then
	    if acVo.rankData then
			return acVo.rankData
		end
	end
	return nil
end

function acBaijiVoApi:resetData(acData)
	local acVo = self:getAcVo()
	if acVo ~= nil  then
		if acData.sign then
			acVo.signNum = acData.sign
		end
		if acData.remark then
			acVo.signFlag = tonumber(acData.remark)
		end

		if acData.welnum then
			acVo.exchangeNum = tonumber(acData.welnum)
		end

		if acData.levelopen_a1 then
			acVo.couponCount = tonumber(acData.levelopen_a1)
		end
		if acData.levelopen_a2 then
			local oldPoint = acVo.pointCount
			acVo.pointCount = tonumber(acData.levelopen_a2)
			if oldPoint ~= acVo.pointCount then
				self.rankDataRefreshTs = 0--积分发生改变了，需要重新请求排行榜信息
			end
		end
		if acData.task then
			acVo.taskData = acData.task
		end

		if acData.ranklist then
            acVo.rankData = acData.ranklist--排行数据
        end

		if acData.r and acData.r == 1 then
            acVo.isHadRankReward = true --是否已经领取
        end

		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true-- 强制更新数据并刷新面板
	end
end


--是否在排行榜领奖时间内
function acBaijiVoApi:checkIfInRankTime()
	local  acVo = self:getAcVo()
	if acVo then
		local lastDayZeroTime = G_getWeeTs(acVo.et)
		--判断是否在领奖时间内
		if base.serverTime > lastDayZeroTime and base.serverTime < acVo.et then
			return true
		end
	end
	return false
end


--判断当天是否可以签到领奖
function acBaijiVoApi:checkIfCanSign()
	local  acVo = self:getAcVo()
	if acVo then
		if self:checkIfInRankTime() == true then
			return false
		end
		if acVo.signFlag == 0 and acVo.signNum < acVo.signMaxNum then
			return true
		end
	end
	return false
end

--获得当前签到领奖的相关配置（第几天+奖励配置）
function acBaijiVoApi:getSignIndexAndCfg()
	local  acVo = self:getAcVo()
	if acVo and acVo.signReward and acVo.signNum then
		local showIndex = acVo.signNum--显示第几次的奖励
		if acVo.signFlag == 0 and acVo.signNum < acVo.signMaxNum then
			showIndex = acVo.signNum + 1
		end
		if acVo.signReward[showIndex] then
			return showIndex,acVo.signReward[showIndex]
		end
	end
	return nil
end

--签到
function acBaijiVoApi:doSign(callBack)
	if self:checkIfCanSign()== true then
		local function infoCallback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	base:cancleWait()
	            if sData and sData.data and sData.data.levelopen then
	            	local acData = sData.data.levelopen
	            	FormatItem2(acData.reward,true,true)

		            self:resetData(acData)
		            if callBack then
		            	callBack()
		            end
	            end
	        end
	    end
	    base:setWait()
	    socketHelper:acBaijiSign(infoCallback,false)
	end
end

--得到可冲级劵可兑换数量
function acBaijiVoApi:getCanExchangeNum()
	local  acVo = self:getAcVo()
	if acVo ~= nil then
		if self:checkIfInRankTime() == true then
			return 0
		end
		if acVo.couponCount and acVo.costCoupons then
			if acVo.couponCount > 0 and acVo.costCoupons > 0 and acVo.couponCount >= acVo.costCoupons then
				if acVo.couponMaxNum then
					local maxNum = math.floor(acVo.couponCount/acVo.costCoupons)
					if acVo.couponMaxNum == 0 then--兑换上限配置为0，可无限兑换
						return maxNum
					elseif acVo.couponMaxNum > 0 and acVo.exchangeNum and acVo.exchangeNum < acVo.couponMaxNum then
						return math.min(maxNum, acVo.couponMaxNum - acVo.exchangeNum)
					end
				end
			end
		end
	end
	return 0
end

function acBaijiVoApi:doExchange(callBack)
	local exchangeNum = self:getCanExchangeNum()
	if exchangeNum > 0 then
		local function infoCallback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	base:cancleWait()
	            if sData and sData.data and sData.data.levelopen then
	            	local acData = sData.data.levelopen
		            --添加奖励
		            FormatItem2(acData.reward,true,true)

		            self:resetData(acData)
		            if callBack then
		            	callBack()
		            end
	            end
	        end
	    end
	    base:setWait()
	    socketHelper:acBaijiExchange(infoCallback,exchangeNum)
	end
end

function acBaijiVoApi:updateTaskData(callBack)
	local function infoCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	base:cancleWait()
            if sData and sData.data and sData.data.levelopen then
            	local acData = sData.data.levelopen
            	self:resetData(acData)
            	self.isNeedRefresh = false
            	if callBack then
            		callBack()
            	end
            end
        end
    end
    base:setWait()
    socketHelper:acBaijiInitData(infoCallback)
end

--判断是否有任务完成可领取奖励,若指定任务就返回所指定任务的状态
function acBaijiVoApi:checkIfOneTaskCanGetReward(tIndex)
    local taskData = self:getTaskData()
    if taskData then
    	if tIndex and taskData[tIndex] then
    		local taskItem = taskData[tIndex]
            if (tIndex == "f2" and taskItem.cur >= taskItem.cron) or (tIndex ~= "f2" and taskItem.cur >= 1) then
	           	return true
            end
    	else
		    for k,v in pairs(taskData) do
		    	if v then
			    	if (k == "f2" and v.cur >= v.cron) or (k ~= "f2" and v.cur >= 1) then
		                return true
			    	end
			    end
		    end
		end
	end
    return false
end

--领取任务奖励  tIndex 任务序号
function acBaijiVoApi:doGetTaskReward(tIndex,callBack)
	local taskData = self:getTaskData()
    if taskData[tIndex] then
    	local taskItem = taskData[tIndex]
    	local getNum = 0
    	if (tIndex == "f2" and taskItem.cur >= taskItem.cron) then
    		getNum = math.floor(taskItem.cur/taskItem.cron)
    	elseif (tIndex ~= "f2" and taskItem.cur >= 1) then
            getNum = taskItem.cur
    	end
    	if getNum > 0 then
    		local function infoCallback(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true then
		        	base:cancleWait()
		            if sData and sData.data and sData.data.levelopen then
		            	local acData = sData.data.levelopen
		            	FormatItem2(acData.reward,true,true)
			            self:resetData(acData)
			            if callBack then
			            	callBack()
			            end
		            end
		        end
		    end
		    base:setWait()
		    socketHelper:acBaijiGetTaskReward(infoCallback,tIndex,getNum)
    	end
    end
end

--返回当前可做最高级任务的索引
function acBaijiVoApi:getHighTaskIndex(tType)
	local taskCfg = self:getTaskCfg()
	local highLvTaskIndex = 1
	local curValue = playerVoApi:getPlayerLevel()
	-- if tType == "f1" then
	-- 	curValue = playerVoApi:getPlayerLevel()
	-- elseif tType == "f2" then
	-- 	curValue = playerVoApi:getPlayerExp()
	-- elseif tType == "f3" then
	-- 	local bid=3
	--     local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
	--     if buildVo and buildVo.status>0 then
	-- 		curValue = buildVo.level
	-- 	end
	-- elseif tType == "f4" then
	-- 	curValue = checkPointVoApi:getUnlockNum()
	-- elseif tType == "f5" then
	-- 	curValue = technologyVoApi:getMaxLevel()
	-- end

	if taskCfg and taskCfg[tType] then
		local cfgTab = taskCfg[tType]
		local len = SizeOfTable(cfgTab)
        for i=1,len do
        	if curValue >= cfgTab[i].levelLimit and highLvTaskIndex < cfgTab[i].index then
        		highLvTaskIndex = cfgTab[i].index
        	end
        end
	end
	return highLvTaskIndex
end

--升级任务
function acBaijiVoApi:doUpgradeTask(tIndex,callBack)
	local function infoCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	base:cancleWait()
        	if sData and sData.data and sData.data.levelopen then
            	local acData = sData.data.levelopen
	            self:resetData(acData)
	            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_baiji_task_upgradeSuccess"),30)
	            if callBack then
	            	callBack()
	            end
            end
        end
    end
    base:setWait()
    socketHelper:acBaijiUpgradeTask(infoCallback,tIndex)
end

function acBaijiVoApi:updateRankData(callBack)
	local function infoCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	base:cancleWait()
            if sData and sData.data and sData.data.levelopen then
            	local acData = sData.data.levelopen
            	self:resetData(acData)
            	self.rankDataRefreshTs = base.serverTime
            	if callBack then
            		callBack()
            	end
            end
        end
    end
    base:setWait()
    socketHelper:acBaijiGetRankData(infoCallback)
end
--获得当前玩家的排名
function acBaijiVoApi:getUserRank()
	local rankData = self:getRankData()
	if rankData then
		for k,v in pairs(rankData) do
			if v and tonumber(v.uid) == playerVoApi:getUid() then
				return k,v
			end
		end
	end
	return nil
end

--获得当前玩家所在服的排名
-- function acBaijiVoApi:getUserZoneRank()
-- 	local rankData = self:getRankData()
-- 	if rankData then
-- 		for k,v in pairs(rankData) do
-- 			if v and tonumber(v.zoneid) == base.curZoneID then
-- 				return k,v
-- 			end
-- 		end
-- 	end
-- 	return nil
-- end

function acBaijiVoApi:isHadRankReward()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.isHadRankReward == true then
        return true
	end
	return false
end

--当前玩家是否可以获得排名奖励
function acBaijiVoApi:checkIfCanGetRankReward()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.isHadRankReward == false then
		--先判断是否在领奖时间内
		if self:checkIfInRankTime() == true then
			local userRank = self:getUserRank()
			local rankCfg =  acBaijiVoApi:getRankRewardCfgByRank(userRank)
			if rankCfg then
				return true,userRank
			end
		end
	end
	return false
end

function acBaijiVoApi:doGetRankReward(callBack)
	local canReward,rank = self:checkIfCanGetRankReward()
	if canReward == true then
        local function infoCallback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	base:cancleWait()
	        	if sData and sData.data and sData.data.levelopen then
	            	local acData = sData.data.levelopen
		            --添加奖励
		            FormatItem2(acData.reward,true,true)

		            self:resetData(acData)
		            if callBack then
		            	callBack()
		            end
	            end
	        end
	    end
	    base:setWait()
	    socketHelper:acBaijiGetRankReward(infoCallback,rank)
	end
end


function acBaijiVoApi:canReward()
    if self:checkIfCanSign() == true or self:getCanExchangeNum() > 0 or self:checkIfOneTaskCanGetReward() == true or self:checkIfCanGetRankReward() == true then
    	return true
    end
	return false
end

-- 从前一天过度到后一天时重新获取数据
function acBaijiVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local function updateRefreshTs( )
			acVo.refreshTs = base.serverTime + 86400
		end
		acBaijiVoApi:updateTaskData(updateRefreshTs)		
	end
end


function acBaijiVoApi:daDian(dType,value)
    -- 完成任务1的次数。（ac_level100_1）
    -- 完成任务2的次数。（ac_ level100_2）
    -- 完成任务3的次数。（ac_ level100_3）
    -- 完成任务4的次数。（ac_ level100_4）
    -- 完成任务5的次数。（ac_ level100_5）
    -- 领取冲级补贴的次数。（ac_ level100_6）
    local events={}
    if dType==1 then
        events={ac_baiji_1={type=2,value=value}}
    elseif dType==2 then
        events={ac_baiji_2={type=2,value=value}}
    elseif dType==3 then
        events={ac_baiji_3={type=2,value=value}}
    elseif dType==4 then
        events={ac_baiji_4={type=2,value=value}}
    elseif dType==5 then
        events={ac_baiji_5={type=2,value=value}}
    elseif dType==6 then
        events={ac_baiji_6={type=2,value=value}}
    end
    G_dadian(events)
end


function acBaijiVoApi:clearAll()
	self.isNeedRefresh = true
	self.rankDataRefreshTs = 0
end