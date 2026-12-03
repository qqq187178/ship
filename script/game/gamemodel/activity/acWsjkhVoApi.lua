acWsjkhVoApi={
}

function acWsjkhVoApi:getAcVo()
	return activityVoApi:getActivityVo("wsjkh")
end

function acWsjkhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acWsjkhVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWsjkhVoApi:getStartTime()
	local vo=self:getAcVo()
	if vo then	
		return vo.et-24*3600
	end
end

function acWsjkhVoApi:getTimeStr2()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, self:getStartTime())
	end

	return str
end

function acWsjkhVoApi:canPlay()
	local vo=self:getAcVo()
	if vo and base.serverTime<self:getStartTime() then
		return true
	end
	return false
end

function acWsjkhVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWsjkhVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWsjkhVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWsjkhVoApi:getAwardStr()
	local vo=self:getAcVo()
	if vo and vo.rankReward then
		for k,v in pairs(vo.rankReward) do
			local award = FormatItem(v.reward,false)[1]
			local pm = nil
			local awardShow = award.name.."x"..award.num
			if v.range[1] ==v.range[2] then
				pm =getlocal("activity_cuikulaxiu_rankToReward",{v.range[1],awardShow})
			else
				pm =getlocal("activity_cuikulaxiu_rankTorankReward",{v.range[1],v.range[2],awardShow})
			end
			table.insert(rankRewardAllIdx,pm)
		end
		return vo.rankReward,SizeOfTable(rankRewardAllIdx),rankRewardAllIdx
	end
end

function acWsjkhVoApi:canReward()
	local acVo=self:getAcVo()
    local canReward = false
	if acVo and activityVoApi:isStart(acVo) == true then
		-- canReward = self:checkHasChargeR() -- 充值奖励

		-- if canReward == false then -- 排行奖励
		-- 	canReward = self:checkHasRankR()
		-- end
	end
	return canReward
end

-- 是不是有循环充值奖励
function acWsjkhVoApi:checkHasChargeR()
	local hasR = false
	local acVo=self:getAcVo()
	if acVo and activityVoApi:isStart(acVo) == true then
		local needCost = acVo.needCost
		local canDrawNum=math.floor(acVo.totalPayNum/needCost)-acVo.drawEdPayNum
		hasR = (canDrawNum > 0 and self:canPlay()==true)
	end
	return hasR
end


-- 是不是有可领取的排行奖励
function acWsjkhVoApi:checkHasRankR()
	local hasR = false
	local acVo=self:getAcVo()
	if acVo and activityVoApi:isStart(acVo) == true then
		local canRank=acVo.section[SizeOfTable(acVo.section)][2]
		local isNewJoin=false
		if allianceVoApi:getJoinTime()>(self:getStartTime()) then
			isNewJoin=true
		end
		if base.serverTime>(self:getStartTime()) and acVo.currank>0 and acVo.currank<=canRank and acVo.rk==0 and isNewJoin==false then
			hasR = true
		end
	end
	return hasR
end

function acWsjkhVoApi:showDialog(layerNum, refreshCallFunc)
	local acVo=self:getAcVo()

	local acTitle = "activity_wsjkh_title"
	local tabTb = {getlocal("ac_wsjkh_tab1"),getlocal("ac_wsjkh_tab2"),getlocal("ac_wsjkh_tab3")}

	local openDialog=acWsjkhDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum)
end

function acWsjkhVoApi:dispose()
end

