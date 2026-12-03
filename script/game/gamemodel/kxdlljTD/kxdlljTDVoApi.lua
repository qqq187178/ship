kxdlljTDVoApi={
	r = nil, -- 是否已领取可选奖励
	st = nil, -- 活动启动时间（实际开始时间是这个时间所在天的零点）
	p = nil, -- 已领取奖励进度
	last = nil, -- 上次领取时间戳
}

function kxdlljTDVoApi:clear()
	self.r = nil
	self.st = nil
	self.p = nil
	self.last = nil
end

function kxdlljTDVoApi:updateData(data)
	if data then
		if data.r then
			self.r = data.r
		end
		if data.st then
			self.st = data.st
		end
		if data.p then
			self.p = data.p
		end
		if data.last then
			self.last = data.last
		end
	end
end

-- 上次领奖时间
function kxdlljTDVoApi:getLastRewardTime()
    return self.last
end

-- 领奖进度
function kxdlljTDVoApi:getRewardPro()
    return self.p
end

-- 大奖是否已经领取
function kxdlljTDVoApi:getBigRewardState()
    return self.r
end

-- 原始的开始时间
function kxdlljTDVoApi:getRealSt()
    return self.st
end

-- 活动开始时间
function kxdlljTDVoApi:getAcBeginTime()
	if self.st then
		return G_getWeeTs(self.st)
	end
end

-- 活动是否已经开始
function kxdlljTDVoApi:isStart()
	local isStart = false
	if self.st and self.st > 0 and base.serverTime > self.st then
		isStart = true
	end
	return isStart
end

-- 活动结束时间
function kxdlljTDVoApi:getAcEndTime()
	local endTime
	if self.st and towerDefenceCfg then
		endTime = G_getWeeTs(self.st) + 86400 * towerDefenceCfg.chooseNums
	end
	return endTime
end

-- 是不是当天
function kxdlljTDVoApi:isToday()
	local isToday=false
	if self.last then
		isToday=G_isToday(self.last)
	end
	return isToday
end

-- 是否有领取的奖励
function kxdlljTDVoApi:canReward()
	local canReward = false
	if self:isToday() == false then -- 可领取每日奖励
		canReward = true
	elseif self:checkSelectRewardCanGet() == true then -- 可领取可选奖励
		canReward = true
	end
	return canReward
end

-- 活动是否结束
function kxdlljTDVoApi:isEnd()
	local isEnd = true
	local acEndTime = self:getAcEndTime()
	if acEndTime ~= nil and base.serverTime < acEndTime then
		isEnd = false
	end
	return isEnd
end

-- 活动页面
function kxdlljTDVoApi:showMainDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/kxdlljTD/acKxdlljTDDialog"
	local openDialog=acKxdlljTDDialog:new()
	local titleName = ""
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleName,true,layerNum);
    openDialog:initDialog(layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- 获取某一天的奖励配置
function kxdlljTDVoApi:getRewards(day)
	local rewardData
	for k,v in pairs(towerDefenceCfg.dailyReward) do
		if v.days==day then
			rewardData = v.r1
		end
	end
    return rewardData
end

-- 获取可选奖励中内政官的配置
function kxdlljTDVoApi:getHeroRewards()
	local rewardHeroData = {}
	for k,v in pairs(towerDefenceCfg.optionalReward) do
		local award=FormatItem(v,nil,true)
		for k,v in pairs(award) do
			local awardInfo = award[1]
			local fId = awardInfo.key

			for k,v in pairs(ministerCfg.ministerList) do
				if v.fid == fId then
					table.insert(rewardHeroData, v)
				end
			end				
		end
	end
    return rewardHeroData
end

-- 判断是否可领取每日奖励
function kxdlljTDVoApi:checkDailyRewardCanGet(day)
	local canGetDailyReward = false
	if self.p then
		if day <= self.p then
			canGetDailyReward = false
		elseif day == (self.p + 1) and self:isToday() == false then
			canGetDailyReward = true
		elseif day > (self.p + 1) then
			canGetDailyReward = false
		end
	end
	return canGetDailyReward
end

--判断某天奖励是否已经领取过
function kxdlljTDVoApi:checkCanGet(day)
	local hasGotReward = false
	if self.p then
		if day <= self.p then
			hasGotReward = true
		else
			hasGotReward = false
		end
	end
	return hasGotReward
end

-- 判断是否可领取可选奖励
function kxdlljTDVoApi:checkSelectRewardCanGet()
	local canReward = false
	if self.p == SizeOfTable(towerDefenceCfg.dailyReward) and self.r == 0 then
		canReward = true
	end
	return canReward
end

-- 领取每日奖励
function kxdlljTDVoApi:getDailyReward(callback, dayIndex)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.towerDefence then
				self:updateData(sData.data.towerDefence.info.ac)
				G_dadian2("ac_kxdlljTD_get_"..dayIndex, 1) -- 打点
				if sData.data.towerDefence.reward then
					local reward=FormatItem(sData.data.towerDefence.reward)
					for m,n in pairs(reward) do
						if n.type == "h" then
							self:refreshHeroData(n)
						end
						G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
					end  
					G_showRewardTip(reward,true)
				end
			end
		    if callback ~= nil then
	        	callback()
	        end
		end
	end
	socketHelper:getKxdlljTDDialyReward(getSuccess)

	-- test
	-- local reward = {h={{h6=1,index=1}}}
	-- local rewardTb = FormatItem(reward)
	-- for m,n in pairs(rewardTb) do
	-- 	if n.type == "h" then
	-- 		self:refreshHeroData(n)
	-- 	end
	-- end
end

-- 刷新将领数据
function kxdlljTDVoApi:refreshHeroData(reward)
	local oldHeroList=heroVoApi:getHeroList()
	local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
	if heroIsExist==true then
		if heroVoApi:heroHonorIsOpen()==true and heroVoApi:getIsHonored(reward.key)==true then
			if addNum and addNum>0 then
				local pid=heroCfg.getSkillItem
				local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
				bagVoApi:addBag(id,addNum)
				
			end
		else
			if newProductOrder then
			else
				local soulId = heroVoApi:getSoulSid(reward.key)
				heroVoApi:addSoul(soulId, addNum)
			end
		end
	elseif heroIsExist==false then
		local vo=heroVo:new()
		vo.hid=reward.key
		vo.level=1
		vo.points=0
		vo.productOrder=tonumber(reward.num)
		vo.skill={s201=1, s191=1, s222=0, s305=0} -- 只针对将领h6的，不是这个奖励的话这个字段可能要改
		table.insert(oldHeroList,vo)
		-- heroVoApi:getNewHeroChat(reward.key)
		if vo.productOrder and vo.productOrder>=2 then
			local star=heroVoApi:getHeroStars(vo.productOrder)
			local name=heroVoApi:getHeroName(vo.hid)
			local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("ac_kxdllj_lb5"),star,name}}
			chatVoApi:sendSystemMessage(message)
		end
	end
end

--领取可选奖励
function kxdlljTDVoApi:getSelectReward(callback, i)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData and sData.data and sData.data.towerDefence then
				self:updateData(sData.data.towerDefence.info.ac)
				G_dadian2("ac_kxdlljTD_getMinisterHero_"..i, 1) -- 打点
				if sData.data.towerDefence.reward then
					FormatItem2(sData.data.towerDefence.reward,true,true)
				end
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
	end
	socketHelper:getKxdlljTDSelectReward(getSuccess, i)
end