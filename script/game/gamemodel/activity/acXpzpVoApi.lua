acXpzpVoApi={
	name="xpzp",
}

function acXpzpVoApi:getAcVo()
	return activityVoApi:getActivityVo("xpzp")
end

function acXpzpVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXpzpVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXpzpVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXpzpVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acXpzpVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXpzpVoApi:daDian(type)
    local events={}
    local oneKey="ac_xinpianzhuangpei_"..type
    events[oneKey]={type=1,value=1}
    G_dadian(events)
end

