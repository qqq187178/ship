acWcguessVoApi = {
}

function acWcguessVoApi:getAcVo()
	return activityVoApi:getActivityVo("wcguess")
end


function acWcguessVoApi:canReward()
    return false
end

function acWcguessVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acWcguessVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWcguessVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end
