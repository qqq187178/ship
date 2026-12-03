dailyVoApi={
	allDailyVo=nil,
	coinGems=15,
	unlockLevel=10,
}

function dailyVoApi:clearDaily()
	if self.allDailyVo then
		for k,v in pairs(self.allDailyVo) do
			self.allDailyVo[k]=nil
		end
	end
	self.allDailyVo={}
end

function dailyVoApi:formatData(data)
    require "luascript/script/game/gamemodel/daily/dailyVo"
    local v,lv
    for k=1,2 do
    	local lotteryData={}
		if data and data["d"..k] then
			lotteryData=data["d"..k]
		end
		lv = nil
        if base.signupcfg == 1 then
            if lotteryData.cfg then
                lv=lotteryData.cfg
            end
        end
        
		if lv == nil or lv < 1 then
			lv = 1
		end
		-- print("k: ",k)
		-- print("lv: ",lv)
		-- print("k + (lv - 1) * 2: ",k + (lv - 1) * 2)

		v = playerCfg.dailygoods[k + (lv - 1) * 2]

		local num=0
		local freeNum=v.freeNum or 0
		local cost=v.consume or 0
		--local awardPool=v.awardPool or {}
		local award={}
        local award2={}
        local award3 = {}
		if v.reward then
			award=FormatItem(v.reward,false)
		end
        if v.reward2 then
            award2=FormatItem(v.reward2,false)
		end

		if v.reward3 then
            award3=FormatItem(v.reward3,false,true)
		end

		local time=0
		if lotteryData.ts then
			time=lotteryData.ts
		end
		if lotteryData.num then
			num=lotteryData.num
		end
		if v.perCoinGems then
			self.coinGems=v.perCoinGems
		end
        local vo = dailyVo:new()
        vo:initWithData(k,freeNum,num,award,cost,time,lv,award2,award3)
        table.insert(self.allDailyVo,k,vo)
    end
	-- for k,v in pairs(playerCfg.dailygoods) do
	-- 	local lotteryData={}
	-- 	if data and data["d"..k] then
	-- 		lotteryData=data["d"..k]
	-- 	end	
	-- 	local num=0
	-- 	local freeNum=v.freeNum or 0
	-- 	local cost=v.consume or 0
	-- 	--local awardPool=v.awardPool or {}
	-- 	local award={}
	-- 	if v.reward then
	-- 		award=FormatItem(v.reward,false)
	-- 	end
	-- 	local time=0
	-- 	if lotteryData.ts then
	-- 		time=lotteryData.ts
	-- 	end
	-- 	if lotteryData.num then
	-- 		num=lotteryData.num
	-- 	end
	-- 	if v.perCoinGems then
	-- 		self.coinGems=v.perCoinGems
	-- 	end
 --        local vo = dailyVo:new()
 --        vo:initWithData(k,freeNum,num,award,cost,time)
 --        table.insert(self.allDailyVo,k,vo)
 --    end
end

-- 可用的最大配置等级
function dailyVoApi:maxLevel(id)
	local levCfg = playerCfg.dailygoodsLevel[tonumber(id)]
	local playerLevel = playerVoApi:getPlayerLevel()
	local maxLevel = 0
	for k,v in pairs(levCfg) do
		if playerLevel >= v then
			maxLevel = k
		end
	end
	return maxLevel
end

function dailyVoApi:checkIfNeedUpgrade(id)
    if base.signupcfg == 1 then
        local vo = self:getDailyVo(id)
        local maxLevel = self:maxLevel(id)
        if vo and vo.level and maxLevel and vo.level < maxLevel then
            return true
        end
    end
    return false
end

function dailyVoApi:afterUpgrade(id)
	local voTb=self:getAllDailyVo()
	local maxLevel = self:maxLevel(id)
	for k,v in pairs(voTb) do
		if v and v.id and id and tostring(v.id)==tostring(id) and tonumber(v.level) < maxLevel then
			local cfg = playerCfg.dailygoods[id + (maxLevel - 1) * 2]
			local freeNum=cfg.freeNum or 0
			local cost=cfg.consume or 0
			local award={}
            local award2={}
            local award3={}
			if cfg.reward then
				award=FormatItem(cfg.reward,false)
			end
            if cfg.reward2 then
				award2=FormatItem(cfg.reward2,false)
			end
			if cfg.reward3 then
				award3=FormatItem(cfg.reward3,false,true)
			end
			if cfg.perCoinGems then
				self.coinGems=cfg.perCoinGems
			end
	        v:updateData(freeNum,award,cost,maxLevel,award2,award3)
		end
	end
end

function dailyVoApi:getAllDailyVo()
    if self.allDailyVo==nil then
        self.allDailyVo={}
    end
    return self.allDailyVo
end
function dailyVoApi:getCoinGems()
	return self.coinGems
end
function dailyVoApi:getUnlockLevel()
	return self.unlockLevel
end

function dailyVoApi:getDailyVo(id)
    local voTb=self:getAllDailyVo()
	for k,v in pairs(voTb) do
		if v and v.id and id and tostring(v.id)==tostring(id) then
			return v
		end
	end
	return {}
end

function dailyVoApi:getDailyNum()
    local tbb=self:getAllDailyVo()
	return SizeOfTable(tbb)
end
--[[
function dailyVoApi:getUpdateTime()
	local dailyTs=DailyUpdateTime()
	return dailyTs
end
function dailyVoApi:isReward(id)
	local rewardNum=0
	local vo=self:getDailyVo(id)
	--local udTime=self:getUpdateTime()
	if vo~=nil and SizeOfTable(vo)>0 then
		--if vo.time>0 and vo.time>udTime then
		if vo.time>0 and G_isToday(vo.time) then
			rewardNum=vo.num
		end
		if vo.maxNum>0 and rewardNum>=vo.maxNum then
			return true
		end
	end
	return false
end
function dailyVoApi:hasReward()
    local hasReward=true
    if self:isReward(1)==true and self:isReward(2)==true then
        hasReward=false
    end
    return hasReward
end
]]
function dailyVoApi:isFreeByType(index)
	local vo=self:getDailyVo(index)
	local time=vo.time
	if index==1 then
		if time and time>0 and G_isToday(time) and vo.num>=vo.freeNum then
			return false
		end
	elseif index==2 then
		if playerVoApi:getPlayerLevel()<self:getUnlockLevel() then
			do return false end
		end
		-- if time and time>0 then
            -- 高级抽奖每日免费1次
			local vipPrivilegeSwitch=base.vipPrivilegeSwitch or {}
			if vipPrivilegeSwitch.vfn==1 then
				local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
				local freeSeniorLotteryNum=vipRelatedCfg.freeSeniorLotteryNum or {}
				if playerVoApi:getVipLevel()>=freeSeniorLotteryNum[1] then
					-- if vo.num==vo.freeNum or G_isToday(time)==false then
					if G_isToday(time)==false then
						return true,true
					end
				end
			end
		if time and time>0 then
			return false
		end
	end
	return true
end
function dailyVoApi:isFree()
	if self:isFreeByType(1) or self:isFreeByType(2) then
		return true
	end
	return false
end
--幸运币数量
function dailyVoApi:getLuckyCoins()
	local luckyCoinNum=bagVoApi:getItemNumId(47)
    return luckyCoinNum
end
--差多少幸运币可以抽奖
function dailyVoApi:coinLessNum(id)
	local vo=self:getDailyVo(id)
	local coinsCost=vo.cost
	local luckyCoins=self:getLuckyCoins()
	if coinsCost>luckyCoins then
		return coinsCost-luckyCoins
	end
	return -1
end
--每种抽奖的成本   即全是用宝石购买时，花费的宝石数
function dailyVoApi:getGemsCost(id)
	local vo=self:getDailyVo(id)
	local gemsCost=self:getCoinGems()*vo.cost
	return gemsCost
end
--幸运币不足，购买幸运币需要花费宝石数
function dailyVoApi:buyCoinNeedGems(id)
	local vo=self:getDailyVo(id)
	local diffNum=self:coinLessNum(id)
	if diffNum>0 then
		return diffNum*self:getCoinGems()
	end
	return -1
end
--玩家宝石不足，还差多少宝石可以抽奖
function dailyVoApi:gemLessNum(id)
	--local gemsCost=self:getGemsCost(id)
	local gemsCost=self:buyCoinNeedGems(id)
	if gemsCost>playerVoApi:getGems() then
		return (gemsCost-playerVoApi:getGems())
	end
	return -1
end

function dailyVoApi:is_Today(idx)
	if idx ==nil then
		idx =2
	end
	local  vo = self:getDailyVo(idx)
	if vo and vo.time then
		return G_isToday(vo.time)
	end
	return false
end

function dailyVoApi:updateRewardNum()
	local id=1
	local vo=self:getDailyVo(id)
	local time=vo.time
	if time and time>0 and G_isToday(time)==false then
		if self.allDailyVo[id].num~=0 then
			self.allDailyVo[id].num=0
		end
		return true
	end
	return false
end




