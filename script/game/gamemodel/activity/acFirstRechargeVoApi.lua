acFirstRechargeVoApi = {}

function acFirstRechargeVoApi:getAcVo()
	return activityVoApi:getActivityVo("firstRecharge")
end

function acFirstRechargeVoApi:canReward()
	local vo = self:getAcVo()
    --print("ddddddddddd=",type(vo.c),vo.c,type(vo.v),vo.v)
	if vo.c ~= nil and vo.v ~= nil and vo.c >= vo.v then
		return true
	end
	return false
end

function acFirstRechargeVoApi:getMulGems()
    local vo = self:getAcVo()
    if vo and vo.value then
        return tonumber(vo.value)
    end
    return 1
end



