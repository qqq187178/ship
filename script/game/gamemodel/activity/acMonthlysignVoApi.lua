acMonthlysignVoApi = {
    --充值签到状态（3已领奖   2已充值   1未充值   0未开启 -1已结束）
	payStateHadReward = 3,--已领奖
	payStateHadRecharge = 2,--已充值，未领奖
	payStateNotRecharge = 1,--已开启，未充值
	payStateNotOpen = 0,--未开启
	payStateEnd = -1,--时间已过，但是未充值

	-- 免费签到状态（2已领奖   1未领奖   0未开启 -1已结束）
	freeStateHadReward = 2,--已领奖
	freeStateNoReward = 1,--未领奖
	freeStateNotOpen = 0,--未开启
	freeStateEnd = -1,--时间已过
}

function acMonthlysignVoApi:getAcVo()
	return activityVoApi:getActivityVo("monthlysign")
end

function acMonthlysignVoApi:getTimeStr()
	local vo=self:getAcVo()
	local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	return timeStr
end

function acMonthlysignVoApi:getFreeState()
	local acVo = self:getAcVo()
	if acVo and acVo.freeState then
		return acVo.freeState
	end
	return {}
end

--得到免费签到总天数
function acMonthlysignVoApi:getFreeTotalSign()
    local freeState = self:getFreeState()
    local num = 0
    if freeState then
	    for k,v in pairs(freeState) do
	    	if v and tonumber(v) > 0 then
                num = num + 1
	    	end
	    end
	end
	return num
end

function acMonthlysignVoApi:getPayState()
	local acVo = self:getAcVo()
	if acVo and acVo.payState then
		return acVo.payState
	end
	return {}
end

function acMonthlysignVoApi:getFreeCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		local data = math.ceil((acVo.et - G_getWeeTs(acVo.st))/86400)
		if SizeOfTable(acVo.freereward) > data then
			local freeCfg = {}
			for i=1,data do
				freeCfg[i] = G_clone(acVo.freereward[i])
			end
			return freeCfg
		end
		return acVo.freereward
	end
	return nil
end

function acMonthlysignVoApi:getFreeCfgByIndex(index)
	local freeCfg = self:getFreeCfg()
	if freeCfg and index <= SizeOfTable(freeCfg) then
        return freeCfg[index]
	end
	return nil
end

function acMonthlysignVoApi:getPayCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		local data = math.ceil((acVo.et - G_getWeeTs(acVo.st))/86400)
		if SizeOfTable(acVo.payreward) > data then
			local payCfg = {}
			for i=1,data do
				payCfg[i] = G_clone(acVo.payreward[i])
			end
			return payCfg
		end
		return acVo.payreward
	end
	return nil
end

function acMonthlysignVoApi:getPayCfgByIndex(index)
	local payCfg = self:getPayCfg()
	if payCfg and index <= SizeOfTable(payCfg) then
       return payCfg[index]
	end
	return nil
end

function acMonthlysignVoApi:getVersion( )
	local  acVo = self:getAcVo()
	if acVo then
		return acVo.version
	end
	return nil
end

function acMonthlysignVoApi:setVersion(version)
	local  acVo = self:getAcVo()
	if acVo then
		acVo.version = version 
	end
end

function acMonthlysignVoApi:getCurrentData()
	local date=os.date("*t",base.serverTime)
	return date.month,date.day
end

-- 得到当前时间是第几天
function acMonthlysignVoApi:getCurrentDay()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400) + 1 -- 当前是活动的第几天
		return day
	end
	return 0
end
-----------------------------------------领奖状态判断----------------------------------------
function acMonthlysignVoApi:canReward()
	if self:checkIfCanGetFreeReward() == true or self:checkIfCanGetPayReward() == true then
		return true
	end
	return false
end


-- 当前是否有可以领取的免费签到奖励
function acMonthlysignVoApi:checkIfCanGetFreeReward()
	local freeCfg = self:getFreeCfg()
	if freeCfg ~= nil then
		for k,v in pairs(freeCfg) do
			if v then
				local state
				if v.d ~= nil or v.m ~= nil then
					local month
					local day = k
					if v.d then
		                day = v.d
		            end
		            if v.m then
		            	month = v.m
		            end
		            state = self:getFreeRewardState(k,month,day)
		        else
		        	state = self:getFreeRewardState(k)
		        end

				if state == self.freeStateNoReward then
					return true
				end
			end
		end
	end	
	return false
end

-- 某天免费签到领奖状态
function acMonthlysignVoApi:getFreeRewardState(cfgIndex,cfgMonth,cfgDay)
	local month,day =self:getCurrentData()
	if cfgMonth == nil then
		cfgMonth = month
	end
	local state = self.freeStateNotOpen
	local had = false -- 是否已经领取过该奖励
	local freeState = self:getFreeState()
	for k,v in pairs(freeState) do
		if tonumber(v) == tonumber(cfgIndex) then
           had = true
		end
	end

	
    if cfgMonth and cfgDay then
		if tonumber(month) == tonumber(cfgMonth) and tonumber(day) == tonumber(cfgDay) then--今天
	        if had then
	        	state = self.freeStateHadReward
	        else
	        	state = self.freeStateNoReward
	        end
		elseif (tonumber(month) == tonumber(cfgMonth) and tonumber(day) >= tonumber(cfgDay)) or (month > cfgMonth) then--今天之前
	        if had then
	        	state = self.freeStateHadReward
	        else
	        	state = self.freeStateEnd
	        end
		end
	else
		local day = self:getCurrentDay()
	    if tonumber(day) == tonumber(cfgIndex) then--今天
	    	if had then
	        	state = self.freeStateHadReward
	        else
		        state = self.freeStateNoReward
		    end
		elseif tonumber(day) > tonumber(cfgIndex)then--今天之前
			if had then
	        	state = self.freeStateHadReward
	        else
		        state = self.freeStateEnd
		    end
		end
	end
	return state
end


-- 当前是否有可以领取的充值签到奖励
function acMonthlysignVoApi:checkIfCanGetPayReward()
	local payCfg = self:getPayCfg()
	if payCfg ~= nil then
		for k,v in pairs(payCfg) do
			if v then
				local state
				if v.d ~= nil or v.m ~= nil then
					local month
					local day = k
					if v.d then
		                day = v.d
		            end
		            if v.m then
		            	month = v.m
		            end
		            state = self:getPayRewardState(k,month,day)
		        else
		        	state = self:getPayRewardState(k)
				end
				if state == self.payStateHadRecharge then
					return true
				end
			end
		end
	end	
	return false
end

-- 某天充值签到领奖状态(领奖条件：时间到+已充值)
function acMonthlysignVoApi:getPayRewardState(cfgIndex,cfgMonth,cfgDay)
	local month,day =self:getCurrentData()
	if cfgMonth == nil then
		cfgMonth = month
	end
	local state = self.payStateNotOpen
	local saveState
	local payState = self:getPayState()
	
	if payState and cfgIndex <= SizeOfTable(payState) then
		saveState = payState[cfgIndex]--这里需要确保前后台状态id与对应意义保持一致
	end
	if cfgMonth and cfgDay then
	    if tonumber(month) == tonumber(cfgMonth) and tonumber(day) == tonumber(cfgDay) then--今天
			if saveState then
				state = saveState
			else
				state = self.payStateNotRecharge
			end
		elseif (tonumber(month) == tonumber(cfgMonth) and tonumber(day) >= tonumber(cfgDay)) or (month > cfgMonth) then--今天之前
	        if saveState and (saveState == self.payStateHadRecharge or saveState == self.payStateHadReward) then
				state = saveState
			else
				state = self.payStateEnd
			end
		end
	else
		local day = self:getCurrentDay()
		if tonumber(day) == tonumber(cfgIndex) then--今天
			if saveState then
				state = saveState
			else
				state = self.payStateNotRecharge
			end
		elseif tonumber(day) > tonumber(cfgIndex) then--今天之前
			if saveState then
				state = saveState
			else
		        state = self.payStateEnd
		    end
		end
	end
	return state
end

-- 得到当天充值签到的配置中表示节日的字段
function acMonthlysignVoApi:getCurrentFestivalPayCfg()
    if G_isArab() == true then
        return 0
    end
	local currentDayIndex,currentDayCfg = self:getCurrentPayCfg()
	if currentDayCfg and currentDayCfg.sf then
        return currentDayCfg.sf
    end
	return 0
end

-- 得到当天充值签到的配置
function acMonthlysignVoApi:getCurrentPayCfg()
	local payCfg = self:getPayCfg()
	if payCfg ~= nil then
		for k,v in pairs(payCfg) do
			if v then
				if v.d ~= nil or v.m ~= nil then
					local currentMonth,currentDay = self:getCurrentData()
					local month
					local day = k
					if v.d then
		                day = v.d
		            end
		            if v.m then
		            	month = v.m
		            end
		            if month == nil then
						month = currentMonth
					end

					if tonumber(month) == tonumber(currentMonth) and tonumber(day) == tonumber(currentDay) then--今天
		                return k,v
					end
				else
					local day = self:getCurrentDay()
					if tonumber(k) == tonumber(day) then--今天
		                return k,v
					end
				end
			end
			
		end
	end
	return nil,nil
end

-- 得到当天免费签到的配置
function acMonthlysignVoApi:getCurrentFreeCfg()
	local freeCfg = self:getFreeCfg()
	if freeCfg ~= nil then
		for k,v in pairs(freeCfg) do
			if v then
				if v.d ~= nil or v.m ~= nil then
					local currentMonth,currentDay = self:getCurrentData()
					local month
					local day = k
					if v.d then
		                day = v.d
		            end
		            if v.m then
		            	month = v.m
		            end
		            if month == nil then
						month = currentMonth
					end

					if tonumber(month) == tonumber(currentMonth) and tonumber(day) == tonumber(currentDay) then--今天
		                return k,v
					end
				else
					local day = self:getCurrentDay()
                    if tonumber(day) == tonumber(k) then--今天
		                return k,v
					end
				end
			end
		end
	end
	return nil,nil
end

--得到充值完成但是未领奖的配置
function acMonthlysignVoApi:getPayCanRewardCfg()
	local payCfg = self:getPayCfg()
	if payCfg ~= nil then
		local payState = self:getPayState()
		if payState then
			for k,v in pairs(payCfg) do
				if k <= SizeOfTable(payState) and payState[k] == self.payStateHadRecharge then
					return k,v
				end
			end
		end
	end
	return nil,nil
end
-----------------------------------------------------------------------------

-- 充值后更新状态数据(月度奖励重置后活动数据后台会推送给前台，所以这里不需要前台重新设置数据)
-- function acMonthlysignVoApi:updateAfterRecharge()
-- 	local acVo = self:getAcVo()
-- 	if acVo ~= nil then
--         local currentM,currentD = self:getCurrentData()
--         local cfgIndex = currentD
--         local payCfg = self:getPayCfg()
--         if payCfg then
--         	for k,v in pairs(payCfg) do
--         		if v then
--                     if v.d and v.m and v.d == currentD and v.m == currentM then
--                         cfgIndex = k
--                     elseif v.d and v.m == nil and v.d == currentD then
--                     	cfgIndex = k
--                     end
--         		end
--         	end
--         	local payState = self:getPayState()
--         	for i=1,cfgIndex do
--         		if payState[i] == nil then
--                     payState[i] = self.payStateNotRecharge
--                     if i == cfgIndex then
--                        payState[i] = self.payStateHadRecharge
--                     end
--         		end
--         	end
-- 			activityVoApi:updateShowState(acVo)-- 若领奖状态发生了改变重置领奖状态并更新UI
-- 			acVo.stateChanged = true -- 强制更新UI
-- 		end
-- 	end
-- end

-- 领奖后更新状态数据(领奖后活动数据后台会一起发送给前台，所以这里不需要前台重新设置数据)
function acMonthlysignVoApi:afterGetReward()
	local acVo = self:getAcVo()
	activityVoApi:updateShowState(acVo)-- 若领奖状态发生了改变重置领奖状态并更新UI
	acVo.stateChanged = true-- 强制更新UI
end

function acMonthlysignVoApi:afterUpdate()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.refreshTs = G_getWeeTs(base.serverTime) + 86400--玩家在线时间跨多天
	end
end

-- 从前一天过度到后一天时重新获取数据
function acMonthlysignVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		activityVoApi:updateShowState(acVo) -- 若领奖状态发生了改变重置领奖状态并更新UI
		acVo.stateChanged = true-- 强制更新UI
	end
end