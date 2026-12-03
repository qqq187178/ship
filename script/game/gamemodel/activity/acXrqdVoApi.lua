acXrqdVoApi={
	
}

function acXrqdVoApi:getAcVo()
	return activityVoApi:getActivityVo("xrqd")
end

function acXrqdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXrqdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXrqdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXrqdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXrqdVoApi:isOver()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et-24*3600 then
        return false
    end
    return true
end

function acXrqdVoApi:isShowGift(idx)
	local vo=self:getAcVo()
	local cfg=vo.acCfg
    local isDraw=vo.rlog2[idx]==1
    local lastNum=cfg.partnerLimit-vo.rlog1[idx]
    local canDraw=vo.score[idx]>=cfg.rLimit
    local isOver=self:isOver()
    local isShow=isOver==true and canDraw==true and lastNum>0 and isDraw==false
    return isShow
end

function acXrqdVoApi:canReward()
	return false
end

function acXrqdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


