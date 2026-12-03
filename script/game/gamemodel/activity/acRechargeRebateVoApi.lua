acRechargeRebateVoApi = {}

function acRechargeRebateVoApi:getAcVo()
	return activityVoApi:getActivityVo("rechargeRebate")
end

function acRechargeRebateVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRechargeRebateVoApi:getDiscount()
	local vo = self:getAcVo()
	if vo and vo.discount then
		return vo.discount
	end
	return activityCfg.rechargeRebate.discount
end

function acRechargeRebateVoApi:canReward()
    local vo = self:getAcVo()
    if activityVoApi:isStart(vo)==true and vo.c ~= nil and vo.c>0 then
        return true
    end
	return false
end

-- function acRechargeRebateVoApi:updateData(data)
-- 	local vo=self:getAcVo()
-- 	vo:updateData(data)
-- 	activityVoApi:updateShowState(vo)
-- end

function acRechargeRebateVoApi:updateRecharge()
	local vo = self:getAcVo()
	vo.c=-1
	activityVoApi:updateShowState(vo)
end

function acRechargeRebateVoApi:updateRechargeNum(num)
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo)==true and base.serverTime<(vo.et-24*3600) and vo.c~=-1 then
		vo.c=num
		activityVoApi:updateShowState(vo)
	end
end

