acWlhVoApi={
	
}

function acWlhVoApi:getAcVo()
	return activityVoApi:getActivityVo("wlh")
end

function acWlhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWlhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWlhVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWlhVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWlhVoApi:canReward()
	return false
end

function acWlhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWlhVoApi:getShopList()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local sTb=G_clone(cfg.changeList) or {}
	local canReward=false
	for k,v in pairs(sTb) do
		local info=cfg.changeList[k]
		local lastNum=info.limit-vo.exc[k]
		local costItem=FormatItem(info.cost)[1]
		if costItem then
			local hasNum=bagVoApi:getItemNumId(costItem.id)
			local isCache=self:getCheckTb(v.index)
			
			if isCache and isCache=="true" then--设置了提醒
				addNum=10000
			else--没设置提醒
				addNum=1000
			end
			
			if lastNum<1 then
				addNum=addNum*1--次数不足
			elseif hasNum<costItem.num then
				addNum=addNum*2--积分不够
			else
				addNum=addNum*3--积分足够
			end
			v.sIdx=addNum+(100-v.index)
			if addNum>=30000 then
				canReward=true
			end
		end
	end

	local function sortFunc(a,b)
        if a and b and a.sIdx and b.sIdx then
            return a.sIdx>b.sIdx
        end
    end
    table.sort(sTb,sortFunc)

	return sTb,canReward
end

function acWlhVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	local cacheKey="ac_wlh_check"..playerVoApi:getUid()..vo.et
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey..idx)
	return str
end

function acWlhVoApi:setCheckTb(idx,isV)
	local vo=self:getAcVo()
	local cacheKey="ac_wlh_check"..playerVoApi:getUid()..vo.et
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey..idx,isV==true and "true" or "false")
end


