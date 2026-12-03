acGerrecallVoApi = {
}

function acGerrecallVoApi:getAcVo()
	return activityVoApi:getActivityVo("gerrecall")
end


function acGerrecallVoApi:canReward()
    return false
end

function acGerrecallVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acGerrecallVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGerrecallVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end

--优化
function acGerrecallVoApi:getRewardCfg()
    local  acVo = self:getAcVo()
    if acVo and acVo.gift and acVo.gift[acVo.r] then
        return acVo.gift[acVo.r]
    end
    return {}
end

function acGerrecallVoApi:getRewardCfgSize()
    return SizeOfTable(self:getRewardCfg())
end

function acGerrecallVoApi:getRewardCfgByIndex(rIndex)
    local  reCfg = self:getRewardCfg()
    if reCfg and reCfg[rIndex] then
        return reCfg[rIndex]
    end
    return {}
end

function acGerrecallVoApi:checkIfCanRewardByIndex(rIndex)
    local  acVo = self:getAcVo()
    if acVo and acVo.loginDays and acVo.loginDays >= rIndex then
        if acVo.rewardFlag and acVo.rewardFlag[rIndex] and acVo.rewardFlag[rIndex] == 1 then
            return false,-1
        end 
        return true
    end
    return false
end
