acAliencardVoApi={
	name="aliencard",
}

function acAliencardVoApi:getAcVo()
	return activityVoApi:getActivityVo("aliencard")
end

function acAliencardVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acAliencardVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAliencardVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAliencardVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAliencardVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAliencardVoApi:getNameStr()
	local cfg=alienTechCfg.tree
	local vo=self:getAcVo()
	for k,v in pairs(cfg) do
		if v.pic==vo.openId1 then
			return getlocal("alien_tech_class_name_"..k)
		end
	end
	return "."
end

function acAliencardVoApi:canReward()
	return false
end

function acAliencardVoApi:getTankId( ... )
	local vo=self:getAcVo()
	local aid
	local tankID
	if vo and vo.consume then
		for k,v in pairs(vo.consume) do
			aid=k
		end
	end
	if aid then
		local arr = Split(aid,"a")
		tankID =arr[2]
	end
	return aid,tonumber(tankID)
end

function acAliencardVoApi:getHotIcon(tid1,tid2,parentSp,posTb)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAliencard.plist")
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) and parentSp then
		local idx=-1
		for m,n in pairs(vo.openIdTb2) do
			if tid2 and tid2==n then
				idx=m
			end
		end
    	if tid1 and tid1==vo.openId1 or idx>0 then
    		local zheSp = CCSprite:createWithSpriteFrameName("acAliencard_zhe.png")
            zheSp:setAnchorPoint(ccp(0,1))
            zheSp:setPosition(ccp(posTb.x+2,posTb.y+8))
            parentSp:addChild(zheSp,10)

            local awardLb
            if tid1 then
	            awardLb = GetTTFLabel(getlocal("ac_aliencard_lab1"), 25)
			else
				awardLb = GetTTFLabel(getlocal("ac_ghost_lb3",{vo.zheNumTb[idx]*100}), 25)
			end
			awardLb:setAnchorPoint(ccp(0.5, 0.5))
		    awardLb:setPosition(ccp(25,46))
		    zheSp:addChild(awardLb)
		    awardLb:setRotation(-45)

            return zheSp,vo.zheNumTb[idx]
    	end
    end
    return nil
end

function acAliencardVoApi:getMinZheNum()
	local vo=self:getAcVo()
	local num=1
	for k,v in pairs(vo.zheNumTb) do
		if num>v then
			num=v
		end
	end
	return num
end

function acAliencardVoApi:getNextRequireUseInAlienFactory()
	local vo = self:getAcVo()
	return vo.openIdTb2
	-- if vo and vo.nextRequire then
	-- 	local curTb = {}
	-- 	for i=2,SizeOfTable(vo.nextRequire) do
	-- 		local tankId = vo.nextRequire[i]
	-- 		local formatedTankId = string.sub(tankId,8,string.len(tankId))
	-- 		table.insert(curTb,formatedTankId)
	-- 	end
	-- 	return curTb
	-- end
	-- return {}
end

function acAliencardVoApi:dispose()
end

