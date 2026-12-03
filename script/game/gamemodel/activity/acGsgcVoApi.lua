acGsgcVoApi={
	name="gsgc",
}

function acGsgcVoApi:getAcVo()
	return activityVoApi:getActivityVo("gsgc")
end

function acGsgcVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGsgcVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGsgcVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGsgcVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acGsgcVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGsgcVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_emoguoshi_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acGsgcVoApi:getVersion()
	local vo=self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
end

