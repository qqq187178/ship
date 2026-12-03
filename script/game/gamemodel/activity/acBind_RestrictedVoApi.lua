acBind_RestrictedVoApi = {}

function acBind_RestrictedVoApi:getAcVo()
	return activityVoApi:getActivityVo("bindrestricted")
end

function acBind_RestrictedVoApi:canReward()
	return false
end

function acBind_RestrictedVoApi:getVersion()
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acBind_RestrictedVoApi:getDiscountProp()
	local vo = self:getAcVo()
	local prop = {}
	if vo ~= nil and vo.props ~= nil then
       for k,v in pairs(vo.props) do
		table.insert(prop, {id = k, dis = v, gemCost=propCfg[k].gemCost*v })
	   end
	end
	local function sortAsc(a, b)
		return a.gemCost > b.gemCost
	end
	table.sort(prop,sortAsc)
	return prop
end

function acBind_RestrictedVoApi:getDiscountMaxCountById(pid)
	local vo = self:getAcVo()
	for k,v in pairs(vo.maxCount) do
		if k and k == pid then
           return tonumber(v)
		end
	end
	return 0
end

function acBind_RestrictedVoApi:getDiscountCountById(pid)
	local vo = self:getAcVo()
	if type(vo.v)=="table" then
		for k,v in pairs(vo.v) do
		   if k and k == pid then
              return tonumber(v)
		   end
	    end
	    return 0
	end
	return 0
end

function acBind_RestrictedVoApi:addBuyNum(id,num)
	local vo = self:getAcVo()
	local had = false
	if type(vo.v)=="table" then
		for k,v in pairs(vo.v) do
		    if k and k == id then
			   	had = true
	            local maxCount = self:getDiscountMaxCountById(id)
	            if vo.v[k] < maxCount then
	            	vo.v[k] = tonumber(v) + num
	            end
		    end
	    end
	else
		vo.v = {}
	end

	if had == false then
	    local maxCount = self:getDiscountMaxCountById(id)
        if num <= maxCount then
            vo.v[id] = num
        end
	end
end


-- 从前一天过度到后一天时重新获取数据
function acBind_RestrictedVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.t = G_getWeeTs(base.serverTime)
		acVo.v = {}
		acVo.refreshTs = acVo.t + 86400
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true
	end
	
end

function acBind_RestrictedVoApi:getAddFlickerPID(id,type)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.flick ~= nil then
		return acVo.flick[type][id]
	end
	return nil
end
