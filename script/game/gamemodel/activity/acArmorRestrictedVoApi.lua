acArmorRestrictedVoApi = {}

function acArmorRestrictedVoApi:getAcVo()
	return activityVoApi:getActivityVo("armorRestricted")
end

function acArmorRestrictedVoApi:getAcCfg(idx)
    local vo=self:getAcVo()
    if idx==nil and vo and vo.reward then
    	return vo.reward
    end

    if vo and vo.reward and vo.reward[idx] then
    	return vo.reward[idx]
    end

	return nil
end

function acArmorRestrictedVoApi:afterGetReward(idx)
	local vo=self:getAcVo()
	if vo.curNumTb==nil then
		vo.curNumTb = {}
	end
	if vo.curNumTb[idx] then
		vo.curNumTb[idx] = vo.curNumTb[idx]+1
	else
		vo.curNumTb[idx] = 1
	end
end

function acArmorRestrictedVoApi:canDraw(idx)
	if self:getCurNum(idx)<self:getMaxNum(idx) then
		return true
	else
		return false
	end
end

function acArmorRestrictedVoApi:canReward()
	return false
end

function acArmorRestrictedVoApi:getExpNum(idx)
	local cfg=self:getAcCfg(idx)
	if cfg then
		return cfg.r.armor_exp
	end
	return 0
end

function acArmorRestrictedVoApi:getPrice_zhekou(idx)
	local cfg=self:getAcCfg(idx)
	local vo=self:getAcVo()
	if cfg then
		return cfg.r.armor_exp * vo.price * cfg.rebate
	end
	return 0
end

function acArmorRestrictedVoApi:getPrice_yuanjia(idx)
	local vo=self:getAcVo()
	local cfg=self:getAcCfg(idx)
	if cfg then
		return cfg.r.armor_exp * vo.price
	end
	return 0
end

function acArmorRestrictedVoApi:getCurNum(idx)
	local vo=self:getAcVo()
	if vo.curNumTb then
		return vo.curNumTb[idx] or 0
	end
	return 0
end

function acArmorRestrictedVoApi:getMaxNum(idx)
	local cfg=self:getAcCfg(idx)
	if cfg then
		return cfg.count
	end
	return 0
end
