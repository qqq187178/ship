acAinltVoApi={
	name="ainlt"
}

function acAinltVoApi:getAcVo()
	return activityVoApi:getActivityVo("ainlt")
end

function acAinltVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAinltVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.f then
		isToday=G_isToday(vo.f)
	end
	return isToday
end

function acAinltVoApi:getBuffCfg(buffId)
	local vo=self:getAcVo()
	if vo and vo.l and vo.buff then
		local isToday=G_isToday(vo.l)
		local buffInfo={}
		local buffCfg=G_clone(vo.acCfg.buffList[buffId])
		buffInfo.id=buffId
		buffInfo.cfg=buffCfg
		buffInfo.useNum=0
		if vo.buff and SizeOfTable(vo.buff)>0 then
			for k,v in pairs(vo.buff) do
				if k==buffId then
					buffInfo.useNum=isToday==false and 0 or v
				end
			end
		end
		local bcfg=vo.acCfg.buffList[buffId]
        local maxNum=bcfg.buffLimit
        buffInfo.lastNum=maxNum-buffInfo.useNum
		return buffInfo
	end
end

function acAinltVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAinltVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAinltVoApi:canReward()
	return false
end

function acAinltVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


