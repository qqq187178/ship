acNationalDayVoApi={
}

function acNationalDayVoApi:getAcVo()
	if self.vo==nil then
		self.vo=activityVoApi:getActivityVo("nationalDay")
	end
	return self.vo
end

function acNationalDayVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end


function acNationalDayVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNationalDayVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acNationalDayVoApi:canReward()
	local vo=self:getAcVo()
	if vo==nil then
		return false
	end
	return false
end

function acNationalDayVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acNationalDayVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNationalDayVoApi:getCostOne()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost1 then
		return vo.Cost1
	end
	return 0
end
function acNationalDayVoApi:getReNum()
	local vo=self:getAcVo()
	if vo~=nil and vo.ReNum then
		return vo.ReNum
	end
	return 0
end
function acNationalDayVoApi:isFree()
	local vo=self:getAcVo()
	if vo~=nil and vo.free then
		return vo.free>0
	end
	return 0
end

function acNationalDayVoApi:getCostTen()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost2 then
		return vo.Cost2
	end
	return 0
end

function acNationalDayVoApi:getShowAward()
	local vo=self:getAcVo()
	if vo~=nil and vo.showList then
		return vo.showList
	end
	return 0
end

function acNationalDayVoApi:getReshCost()
	local vo=self:getAcVo()
	if vo~=nil and vo.refreshCost then
		return vo.refreshCost
	end
	return 0
end

--tab1 再转{1}次后转盘自动刷新
function acNationalDayVoApi:lastRefreshNum()
	local vo=self:getAcVo()
	if vo~=nil and vo.anum then
		return vo.anum
	end
	return 0
end

--奖池信息
function acNationalDayVoApi:turnPool()
	local vo=self:getAcVo()
	if vo~=nil and vo.pool then
		return vo.pool
	end
	return 0
end

--tab2 兑换
function acNationalDayVoApi:getExchangeCfg()
	local vo=self:getAcVo()
	if vo~=nil and vo.exchange then
		return vo.exchange
	end
	return nil
end

--兑换次数
function acNationalDayVoApi:getExchangeNum(type)
	local vo=self:getAcVo()
	if vo~=nil and vo.tbuy~=nil then
		for i,v in pairs(vo.tbuy) do
			if i==tostring(type) then
				print(k)
				print(v)
				return v
			end
		end
	end
	return 0
end

--兑换奖励
function acNationalDayVoApi:getExchangeRewardCfg(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.exchange and vo.exchange[idx].reward then
		return vo.exchange[idx].reward
	end
	return nil
end

--tab3 任务
function acNationalDayVoApi:getTaskCfg()
	local vo=self:getAcVo()
	if vo~=nil and vo.task then
		return vo.task
	end
	return nil
end

--任务奖励
function acNationalDayVoApi:getRewardCfg(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx].reward then
		return vo.task[idx].reward
	end
	return nil
end
--任务类型
function acNationalDayVoApi:getTaskType(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx].key then
		return vo.task[idx].key
	end
	return nil
end
--任务目标
function acNationalDayVoApi:getTaskMax(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx].needNum then
		return vo.task[idx].needNum
	end
	return nil
end
--任务进度
function acNationalDayVoApi:getTaskPro(type)
	local vo=self:getAcVo()
	if vo~=nil and vo.tk~=nil then
		for i,v in pairs(vo.tk) do
			if v[1]==type then
				return v[2]
			end
		end
	end
	return 0
end

function acNationalDayVoApi:canDraw()
	return false
end

function acNationalDayVoApi:isDrawed()
	return false
end
