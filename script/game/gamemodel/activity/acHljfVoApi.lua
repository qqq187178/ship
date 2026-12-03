acHljfVoApi={
	name="hljf",
}

function acHljfVoApi:getAcVo()
	return activityVoApi:getActivityVo("hljf")
end

function acHljfVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHljfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHljfVoApi:getShopList()
	local vo=self:getAcVo()
	local sTb=vo.shopList or {}
	local canReward=false
	if vo.score==nil then
		return {},false
	end
	for k,v in pairs(sTb) do
		local addNum=0
		local isJifen=vo.score>=v.num
		local hasNum=vo.task[v.index] or v.limit
		local isCache=self:getCheckTb(v.index)
		
		if isCache and isCache=="true" then--设置了提醒
			addNum=10000
		else--没设置提醒
			addNum=1000
		end
		
		if hasNum<1 then
			addNum=addNum*1--次数不足
		elseif isJifen==false then
			addNum=addNum*2--积分不够
		else
			addNum=addNum*3--积分足够
		end
		v.sIdx=v.index+addNum
		if addNum>=30000 then
			canReward=true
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

function acHljfVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	local cacheKey="acHljf_check"..playerVoApi:getUid()..vo.et
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey..idx)
	return str
end

function acHljfVoApi:setCheckTb(idx,isV)
	local vo=self:getAcVo()
	local cacheKey="acHljf_check"..playerVoApi:getUid()..vo.et
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey..idx,isV==true and "true" or "false")
end

function acHljfVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHljfVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	local x,canReward=self:getShopList()
	return isfree or canReward
    
end
