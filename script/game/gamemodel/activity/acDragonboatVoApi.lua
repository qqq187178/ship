acDragonboatVoApi={
	name="dragonboat",
}

function acDragonboatVoApi:getAcVo()
	return activityVoApi:getActivityVo("dragonboat")
end

function acDragonboatVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDragonboatVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDragonboatVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acDragonboatVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acDragonboatVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acDragonboatVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_duanwujie2018_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

