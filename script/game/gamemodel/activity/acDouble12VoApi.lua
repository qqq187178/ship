-- 活动 双12
acDouble12VoApi={
}

function acDouble12VoApi:getAcVo()
	return activityVoApi:getActivityVo("double12")
end

function acDouble12VoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDouble12VoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acDouble12VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDouble12VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

-- 4同类被买过 3已领取 2未领取已购买 1未购买
function acDouble12VoApi:getStateByIdx(idx1, idx2)
	local vo = self:getAcVo()
	if vo.r and vo.r[idx1] and vo.r[idx1] then
		for k,v in pairs(vo.r[idx1]) do
			if v==idx2 then
				return 3
			end
		end
		if SizeOfTable(vo.r[idx1])>0 then
			return 4
		end
	end
	if vo.giftBuy and vo.giftBuy[idx1] and vo.giftBuy[idx1] then
		for k,v in pairs(vo.giftBuy[idx1]) do
			if v==idx2 then
				return 2
			end
		end
		if SizeOfTable(vo.giftBuy[idx1])>0 then
			return 4
		end
	end
	return 1
end

function acDouble12VoApi:canReward()
	local cfg = self:getCfg("shop")
	for k,v in pairs(cfg) do
		for k2,v2 in pairs(v) do
			if self:getStateByIdx(k,k2)==2 then
				return true
			end
		end
	end
	return false
end

function acDouble12VoApi:showDialog(layerNum, closeCallFunc)
	local vo=self:getAcVo()
	local tabTb ={}
	local acTitle="activity_double12_title"
	local openDialog=acDouble12Dialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end


