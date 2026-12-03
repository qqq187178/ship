acXsczVoApi = {
}

function acXsczVoApi:getAcVo()
	return activityVoApi:getActivityVo("xscz")
end


function acXsczVoApi:canReward()
    return false
end

function acXsczVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acXsczVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXsczVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end
