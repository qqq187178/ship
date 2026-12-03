acAbjbVoApi={
	name="abjb",
}

function acAbjbVoApi:getAcVo()
	return activityVoApi:getActivityVo("abjb")
end

function acAbjbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAbjbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAbjbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAbjbVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acAbjbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAbjbVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_anbujiuban_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

