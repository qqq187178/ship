acSpeedUpDiscVoApi = {}

function acSpeedUpDiscVoApi:getAcVo()
	return activityVoApi:getActivityVo("speedupdisc")
end

function acSpeedUpDiscVoApi:getSpeedCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.speedup
	end
	return nil
end

function acSpeedUpDiscVoApi:getOrderCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.order
	end
	return nil
end

function acSpeedUpDiscVoApi:getMaxOrderNum()
	local orderCfg = self:getOrderCfg()
	if orderCfg ~= nil then
		return SizeOfTable(orderCfg)
	end
	return 0
end

function acSpeedUpDiscVoApi:getOrderCfgByIndex(index)
	local orderCfg = self:getOrderCfg()
	if orderCfg ~= nil and index <= SizeOfTable(orderCfg) then
		return orderCfg[index]
	end
	return nil
end

function acSpeedUpDiscVoApi:getVersion( )
	local  acVo = self:getAcVo()
	if acVo then
		return acVo.version
	end
	return nil
end

function acSpeedUpDiscVoApi:getTypeIndex(type)
	local orderCfg = self:getOrderCfg()
	if orderCfg ~= nil and SizeOfTable(orderCfg) > 0 then
		for i=1,SizeOfTable(orderCfg) do
			if tostring(orderCfg[i]) == tostring(type) then
                return i
			end
		end
	end
	return nil
end

function acSpeedUpDiscVoApi:checkIfOpen(type)
	local index = self:getTypeIndex(type)
	local acVo = self:getAcVo()
	if acVo ~= nil and index ~= nil then
		local openTs = G_getWeeTs(acVo.st) + 86400 * (index-1)
		if base.serverTime >= openTs then
			return true
		end
	end
	return false
end

function acSpeedUpDiscVoApi:getOpenedNum()
	local num = 0
	local orderCfg = self:getOrderCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil and orderCfg ~= nil and SizeOfTable(orderCfg) > 0 then
		for i=1,SizeOfTable(orderCfg) do
			local openTs = G_getWeeTs(acVo.st) + 86400 * (i-1)
			if base.serverTime >= openTs then
				num = num + 1
			end
		end
	end
	return num
end

function acSpeedUpDiscVoApi:canReward()
	return false
end


-- 刷新数据
function acSpeedUpDiscVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.refreshTs = G_getWeeTs(base.serverTime)+86400  -- 刷新时间（每天0点刷新)
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true
	end
	
end