acHundredactiveVoApi={}

function acHundredactiveVoApi:getAcVo()
	return activityVoApi:getActivityVo("hundredactive")
end

function acHundredactiveVoApi:getCurrentValue()
	local vo  = self:getAcVo()
	if vo and vo.value then
         return vo.value
	end
	return 0
end

function acHundredactiveVoApi:getBuyNumByIndex(index)
	local vo  = self:getAcVo()
	if vo and vo.get and index <= SizeOfTable(vo.get) then
         return tonumber(vo.get[index])
	end
	return 0
end

function acHundredactiveVoApi:getRewardCfg()
	local vo  = self:getAcVo()
	if vo and vo.rewardCfg then
		return vo.rewardCfg
	end
	return {}
end

function acHundredactiveVoApi:getRewardCfgByIndex(index)
	local cfg = self:getRewardCfg()
	if cfg and SizeOfTable(cfg) > 0 then
		for k,v in pairs(cfg) do
			if v and k == index then
                return v
			end
		end
	end
	return nil
end

function acHundredactiveVoApi:getVersion( )
	local vo = self.getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acHundredactiveVoApi:canReward()
	return false
end


function acHundredactiveVoApi:getReward(idx,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.reward then
				local acVo=self:getAcVo()
				if(acVo)then
					local itemCfg = self:getRewardCfgByIndex(idx)
					if itemCfg then
                        playerVoApi:setGems(playerVoApi:getGems() - itemCfg.price)
					end
					local awardTab=FormatItem(sData.data.reward,true)
					for k,v in pairs(awardTab) do
						G_addPlayerAward(v.type,v.key,v.id,v.num)
					end		
					G_showRewardTip(awardTab)
					activityVoApi:updateShowState(acVo)
				end
				if(callback)then
					callback()
				end
			end
		end
	end
	socketHelper:activityHundredactiveReward(idx,onRequestEnd)
end