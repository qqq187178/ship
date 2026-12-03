acAllianceshareVoApi={
	name="allianceshare",
	isFirst=true,
	isFlash=false,
	isFlash2=false,
}

function acAllianceshareVoApi:getAcVo()
	return activityVoApi:getActivityVo("allianceshare")
end

function acAllianceshareVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAllianceshareVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAllianceshareVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAllianceshareVoApi:canReward()
	-- print("acallianceshare.........",self.isFlash,self.isFlash2)
	local vo=self:getAcVo()
	local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            self.isFlash2=sData.data.flag
        end
    end
    if self.isFirst==true then
    	self.isFirst=false
    	socketHelper:allianceshare_canreceive(realSwitchSubTab)
    else
    	for k,v in pairs(vo.drawNumTb) do
    		if v>0 then
    			return true
    		end
    	end
    end
    if self.isFlash or self.isFlash2 then
    	return true
    end

    return false
end

function acAllianceshareVoApi:getBigReward(idx)
	local vo=self:getAcVo()
	local info=vo.infoTb[idx]
	local reward={}
	if info then
		reward=FormatItem(info.specialIndex,true,true)
	end
	return reward[1] or {}
end

function acAllianceshareVoApi:isBigReward(item)
	local vo=self:getAcVo()
	for k,v in pairs(vo.infoTb) do
		local reward=FormatItem(v.specialIndex)
		for m,n in pairs(reward) do
			if item and n.key==item.key and n.num==item.num then
				return true
			end
		end
	end
	return false
end

function acAllianceshareVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end