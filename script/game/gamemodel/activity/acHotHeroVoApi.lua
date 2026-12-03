acHotHeroVoApi = {
    name="hothero",
}

function acHotHeroVoApi:getAcVo()
	return activityVoApi:getActivityVo("hothero")
end

function acHotHeroVoApi:getCost1()
    local vo=self:getAcVo()
    if vo and vo.cost1 then
    	return vo.cost1
    end
	return 0
end
function acHotHeroVoApi:getCost2()
    local vo=self:getAcVo()
    if vo and vo.cost2 then
    	return vo.cost2
    end
	return 0
end
function acHotHeroVoApi:getHeroIdList()
	local vo=self:getAcVo()
    if vo and vo.heroIdList then
    	local heroId1 = string.sub(vo.heroIdList[1],6)
    	local heroId2 = string.sub(vo.heroIdList[2],6)
    	return {heroId1,heroId2}
    end
    return nil
end
function acHotHeroVoApi:getShowList1()
    local vo=self:getAcVo()
    if vo and vo.showList1 then
    	return vo.showList1
    end
	return {}
end
function acHotHeroVoApi:getShowList2()
    local vo=self:getAcVo()
    if vo and vo.showList2 then
    	return vo.showList2
    end
	return {}
end
function acHotHeroVoApi:boxAward()
    local vo=self:getAcVo()
    if vo and vo.boxAward then
    	return vo.boxAward
    end
	return {}
end
function acHotHeroVoApi:getBoxScore()
    local vo=self:getAcVo()
    if vo and vo.boxScore then
        return vo.boxScore
    end
    return nil
end
function acHotHeroVoApi:getCurScore()
    local vo=self:getAcVo()
    if vo and vo.curScore then
        return vo.curScore
    end
    return 0
end

function acHotHeroVoApi:getBoxState(idx)
    local vo=self:getAcVo()
    if vo then
        if vo.boxState and vo.boxState[idx] then
            return vo.boxState[idx]
        else
            if self:getCurScore()>self:getBoxScore()[idx] then
                return 2
            end
        end
    end
    return 1
end

function acHotHeroVoApi:updateSpecialData(data)
    local vo = self:getAcVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acHotHeroVoApi:canReward()
	local boxLen=SizeOfTable(self:boxAward())
    for i=1,boxLen do
        if self:getBoxState(i)==2 then
            return true
        end
    end
    if self:isFree()==true then
        return true
    end
    return false
end

function acHotHeroVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHotHeroVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.lastTime then
        isToday=G_isToday(vo.lastTime)
    end
    return isToday
end
