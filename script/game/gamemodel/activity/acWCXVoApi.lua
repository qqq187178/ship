acWCXVoApi = {
}

function acWCXVoApi:getAcVo()
	return activityVoApi:getActivityVo("worldcupexchange")
end


function acWCXVoApi:canReward()
    return false
end

function acWCXVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acWCXVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWCXVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        print(vo.t)
        isToday=G_isToday(vo.t)
    end
    return isToday
end
