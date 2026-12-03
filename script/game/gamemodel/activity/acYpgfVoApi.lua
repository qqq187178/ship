acYpgfVoApi={
	name="ypgf"
}

function acYpgfVoApi:getAcVo()
	return activityVoApi:getActivityVo(self.name)
end

function acYpgfVoApi:getName()
	return self.name
end

function acYpgfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acYpgfVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs =  base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acYpgfVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs and base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acYpgfVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

function acYpgfVoApi:canReward()
	local canReNum,moreNeedNum,reNum  = self:getLotteryNum()
	if canReNum and reNum and canReNum > reNum then
		return true
	end
	local cost,mul,mulCost = self:getLotteryCost()
	if cost and mul and mulCost then
		if cost == 0 then
			return true
		end
	end
	return false
end

function acYpgfVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acYpgfVoApi:getLowRewardCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.lowReward then
		return FormatItem(vo.acCfg.lowReward[1].reward,nil,true)
	end
	return nil
end

function acYpgfVoApi:getPoolNumCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.poolNum then
		return vo.acCfg.poolNum
	end
	return 0
end

function acYpgfVoApi:getRewardMaxNum()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardMaxNum then
		return vo.acCfg.rewardMaxNum
	end
	return 0
end

function acYpgfVoApi:getLowNeedNum()
    local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.needNum then
		return vo.acCfg.needNum
	end
	return 0
end

function acYpgfVoApi:getLowLimit()
    local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.getLimit then
		return vo.acCfg.getLimit
	end
	return 0
end


function acYpgfVoApi:getLotteryCost()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local cost = vo.acCfg.cost
		if vo.lotteryTs == nil or vo.lotteryTs == 0 or (vo.lotteryTs > 0 and G_isToday(vo.lotteryTs) == false) then
			cost = 0
		end
		return cost,vo.acCfg.mul,vo.acCfg.mulCost
	end
	return nil
end

----每层奖励配置
function acYpgfVoApi:getRewardCfgByIndex(lvIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg and lvIndex then
		for k,v in pairs(vo.acCfg.rewardList) do
			if v and v.order == lvIndex then
				return FormatItem(v.reward,nil,true)
			end
		end
	end
	return nil
end

--当前所在层
function acYpgfVoApi:getCurPoolIndex()
	local vo = self:getAcVo()
	if vo and vo.curPool then
		return vo.curPool
	end
	return 1
end

function acYpgfVoApi:getCanReachMaxNum()
    local vo = self:getAcVo()
	if vo and vo.acCfg and vo.reachMaxNum then
		return math.max(vo.acCfg.rewardMaxNum - vo.reachMaxNum,0)
	end
	return 0
end

--我的抽奖次数(返回可领奖次数，再次领奖需抽取次数, 已领奖次数, 领取上限)
function acYpgfVoApi:getLotteryNum()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local canReNum,moreNeedNum = 0,vo.acCfg.needNum
		if vo.lotteryNum and vo.lotteryNum > 0 then
			canReNum = math.min(math.floor(vo.lotteryNum/vo.acCfg.needNum),vo.acCfg.getLimit)
			moreNeedNum = moreNeedNum - math.floor(vo.lotteryNum%vo.acCfg.needNum)
		end
		local reNum = 0
		if vo.getLotteryReNum and vo.getLotteryReNum > 0 then
			reNum = math.min(vo.getLotteryReNum,vo.acCfg.getLimit)
		end
		return canReNum,moreNeedNum,reNum,vo.acCfg.getLimit
	end
	return nil
end

function acYpgfVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.ypgf then
		        self:updateData(sData.data.ypgf)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:ypgf_refresh(getSuccess)
end


function acYpgfVoApi:getLowReward(callback)
	local canReNum,moreNeedNum,reNum  = self:getLotteryNum()
	if canReNum and reNum and canReNum > reNum then
		local function getSuccess(fn,data)
			local ret,sData=base:checkServerData(data)
			G_cancleLoginLoading()
	        if ret==true then
	        	if sData and sData.data and sData.data.ypgf then
			        self:updateData(sData.data.ypgf)
			        if sData.data.ypgf.reward then
			        	FormatItem2(sData.data.ypgf.reward,true,true)
			        end
			        self:daDian(3,canReNum-reNum)
			    end
			    if callback ~= nil then
		        	callback()
		        end
	        end
	    end
	    G_showLoginLoading()
	    socketHelper:ypgf_getReward(getSuccess)
	end
end

function acYpgfVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_ypgf_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

function acYpgfVoApi:dispose()
end