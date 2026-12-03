acOneshotVoApi = {
}

function acOneshotVoApi:getAcVo()
	return activityVoApi:getActivityVo("oneshot")
end


function acOneshotVoApi:canReward()
    return false
end

function acOneshotVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acOneshotVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acOneshotVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.lastTime then
        isToday=G_isToday(vo.lastTime)
    end
    return isToday
end
