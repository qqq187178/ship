acjtzksdVoApi={
	name="jtzksd",
}

function acjtzksdVoApi:getAcVo()
	return activityVoApi:getActivityVo("jtzksd")
end

function acjtzksdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acjtzksdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acjtzksdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acjtzksdVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.task and vo.legion and vo.rlimit and vo.giftList then
		for k,v in pairs(vo.task) do
			local cfg=vo.giftList[k]
			if v==0 and vo.legion>=cfg.rechargeNum and vo.rlimit[k]>0 then
				return true
			end
		end
	end
	return false
end
