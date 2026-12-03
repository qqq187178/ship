acCpemVoApi = {
}

function acCpemVoApi:getAcVo()
	return activityVoApi:getActivityVo("cpem")
end


function acCpemVoApi:canReward()
    return false
end

function acCpemVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acCpemVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCpemVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end

function acCpemVoApi:acIsStop()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end

function acCpemVoApi:isOver()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et-24*3600 then
        return false
    end
    return true
end