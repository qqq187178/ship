acCleanmirrorVoApi={
	name="cleanmirror",
}

function acCleanmirrorVoApi:getAcVo()
	return activityVoApi:getActivityVo("cleanmirror")
end

function acCleanmirrorVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCleanmirrorVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCleanmirrorVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCleanmirrorVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acCleanmirrorVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCleanmirrorVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_cashitongxiang_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

