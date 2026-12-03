acJxydsVoApi={
	name="jxyds",
}

function acJxydsVoApi:getAcVo()
	return activityVoApi:getActivityVo("jxyds")
end

function acJxydsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJxydsVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJxydsVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJxydsVoApi:canReward()
	return false
end

function acJxydsVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJxydsVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_youdengsheng_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

