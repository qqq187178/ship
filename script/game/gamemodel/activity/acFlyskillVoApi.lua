acFlyskillVoApi={
	name="flyskill",
}

function acFlyskillVoApi:getAcVo()
	return activityVoApi:getActivityVo("flyskill")
end

function acFlyskillVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFlyskillVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFlyskillVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFlyskillVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acFlyskillVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFlyskillVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_wangpaifeixing_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

