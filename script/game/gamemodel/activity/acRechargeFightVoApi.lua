acRechargeFightVoApi={}

function acRechargeFightVoApi:getAcVo()
	return activityVoApi:getActivityVo("rechargeFight")
end

function acRechargeFightVoApi:getTimeStr()
	local vo=self:getAcVo()
	local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	return timeStr
end

--领奖
--param type: 充值档的id
function acRechargeFightVoApi:getReward(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		print(ret)
		if ret==true then
			local vo=self:getAcVo()
			local gem=sData.data.addgems
			if(gem)then
				local playerGem=playerVoApi:getGems()
				playerGem=playerGem+gem
				playerVoApi:setGems(playerGem)
			end
			activityVoApi:updateShowState(vo)
			if(callback)then
				callback(gem)
			end
		end
	end
	socketHelper:getRechargeFight(onRequestEnd)
end

function acRechargeFightVoApi:rechargeSuccess()

end

function acRechargeFightVoApi:canReward()
	local vo=self:getAcVo()
	if(vo.canDrawNum>0)then
		return true
	end
	return false
end

function acRechargeFightVoApi:clearAll()
	local vo=self:getAcVo()
	if(vo and vo.clear)then
		vo:clear()
	end
end