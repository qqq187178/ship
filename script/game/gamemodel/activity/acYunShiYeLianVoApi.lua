acYunShiYeLianVoApi = {
	name="yunshiyelian",
}

function acYunShiYeLianVoApi:getAcVo()
	return activityVoApi:getActivityVo("yunshiyelian")
end

function acYunShiYeLianVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acYunShiYeLianVoApi:refreshClear()
	local vo=self:getAcVo()
	vo.lastTime=base.serverTime
	vo.c=0
	vo.v=0
	vo.free=0
	vo.tr={}
end

function acYunShiYeLianVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYunShiYeLianVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acYunShiYeLianVoApi:canReward()
	local vo=self:getAcVo()
	if self:isFree()==true then
		return true
	end

	if self:hastaskDraw()==true then
		return true
	end

	return false
end

function acYunShiYeLianVoApi:hastaskDraw()
	local task = self:getTaskCfg()
	if task then
		local size = SizeOfTable(task)
	    for idx=1,size do
	    	local taskType = self:getTaskType(idx)
		    local curN = self:getTaskPro(taskType)
		    local maxN = self:getTaskMax(idx)
		    local canReward = curN>=maxN
		    if canReward==true then
		    	return true
		    end
	    end
	end
    return false
end

function acYunShiYeLianVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acYunShiYeLianVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYunShiYeLianVoApi:getCostOne()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost1 then
		return vo.Cost1
	end
	return 0
end
function acYunShiYeLianVoApi:isFree()
	local vo=self:getAcVo()
	if vo and vo.free == nil then
		return true
	end
	if vo and vo.free==0 then
		return true
	end
	return false
end

function acYunShiYeLianVoApi:getCostTen()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost2 then
		return vo.Cost2
	end
	return 0
end

function acYunShiYeLianVoApi:getShowAward()
	local vo=self:getAcVo()
	if vo~=nil and vo.showList then
		return vo.showList
	end
	return 0
end

function acYunShiYeLianVoApi:getFlickReward()
	local acVo = self:getAcVo()
	if acVo then
		return acVo.flickReward
	end
	return {}
end

function acYunShiYeLianVoApi:getLog()
	local acVo = self:getAcVo()
	if acVo then
		return acVo.rlog
	end
	return {}
end

--tab3 任务
function acYunShiYeLianVoApi:getTaskCfg()
	local vo=self:getAcVo()
	if vo~=nil and vo.task then
		return vo.task
	end
	return nil
end

--任务奖励
function acYunShiYeLianVoApi:getRewardCfg(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx].reward then
		return vo.task[idx].reward
	end
	return nil
end
--任务类型
function acYunShiYeLianVoApi:getTaskType(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx] and vo.task[idx].key then
		return vo.task[idx].key
	end
	return nil
end
--任务目标
function acYunShiYeLianVoApi:getTaskMax(idx)
	local vo=self:getAcVo()
	if vo~=nil and vo.task and vo.task[idx] and vo.task[idx].needNum then
		return vo.task[idx].needNum
	end
	return nil
end
--任务进度
function acYunShiYeLianVoApi:getTaskPro(type)
	local vo=self:getAcVo()
	if vo~=nil and vo.tr~=nil then
		for i,v in pairs(vo.tr) do
			if v[1]==type then
				return v[2]
			end
		end
	end
	return 0
end
