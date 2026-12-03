acFlzbVoApi={
	
}

function acFlzbVoApi:getAcVo()
	return activityVoApi:getActivityVo("flzb")
end

function acFlzbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFlzbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFlzbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFlzbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFlzbVoApi:getBuyNum()
	local vo=self:getAcVo()
	local buyLimit=vo.acCfg.buyLimit
	local buyNum=vo.b[vo.curWeek] or 0
	return buyLimit-buyNum
end

function acFlzbVoApi:canReward()
	return false
end

function acFlzbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


