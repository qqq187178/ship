-- 限时兑换

acXsdhVoApi={}

function acXsdhVoApi:getAcVo()
	return activityVoApi:getActivityVo("xsdh")
end

function acXsdhVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXsdhVoApi:canReward()
	return false
end

function acXsdhVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end


function acXsdhVoApi:getShopItemList()
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	local tb = {}
	for k,v in pairs(cfg.shopList) do
		local cfg = v
		if cfg.lv <= playerVoApi:getPlayerLevel() then
			table.insert(tb, {cfg = cfg})
		end
	end
	return tb
end

