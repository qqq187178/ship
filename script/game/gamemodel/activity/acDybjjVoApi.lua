acDybjjVoApi={
	
}

function acDybjjVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("dybjj")
end

function acDybjjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	acFFAcVoApi:updateShowState(vo)
end

function acDybjjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDybjjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acDybjjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acDybjjVoApi:canReward()
	return false
end

--0购买 1领取 2已领取
function acDybjjVoApi:getBtnState(idx)
	local vo=self:getAcVo()
	-- "st": 0, 开始时间  "l": 0,  上次领取时间戳   "et": 0, 结束时间
	local info=vo.info[idx]
    local cfg=dybjjCfg.rewardList[idx]

	if info.et>base.serverTime then
		if G_getWeeTs(base.serverTime)>G_getWeeTs(info.l) then
			return 1
		else
			return 2
		end
	end
	return 0
end

function acDybjjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


