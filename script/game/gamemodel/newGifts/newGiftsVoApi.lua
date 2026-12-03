newGiftsVoApi={
	allGiftsVo={},
}

function newGiftsVoApi:clear()
	if self.allGiftsVo then
		for k,v in pairs(self.allGiftsVo) do
			self.allGiftsVo[k]=nil
		end
	end
	self.allGiftsVo={}
end
function newGiftsVoApi:formatData(data)
    local tmpTb=playerCfg.newGifts
    if platCfg.platCfgNewGifts~=nil and platCfg.platCfgNewGifts[G_curPlatName()]~=nil then
        tmpTb=platCfg.platCfgNewGifts[G_curPlatName()]
    end
    if base.armor==1 then
        tmpTb=playerCfg.armor_newGifts
    end

	if true then -- 新的七日登陆奖励
		tmpTb=playerCfg.armor_newGifts2
	end
	
    for k,v in pairs(tmpTb) do
		if v.award then
			local awardCfg=v.award
			local num=1
			if data and data[k] then
				num=tonumber(data[k])
			end
			local award=FormatItem(awardCfg,nil,true)
			--[[
			local award
			for m,n in pairs(awardCfg) do
				awardCfg[m]
			end
			]]
            require "luascript/script/game/gamemodel/newGifts/newGiftsVo"
	        local vo = newGiftsVo:new()
	        vo:initWithData(k,num,award)
	        table.insert(self.allGiftsVo,k,vo)
		end
    end
end
function newGiftsVoApi:getAllGiftsVo()
    if self.allGiftsVo==nil then
        self.allGiftsVo={}
    end
    return self.allGiftsVo
end

function newGiftsVoApi:getNewGiftsVo(id)
    local gifts=self:getAllGiftsVo()
	for k,v in pairs(gifts) do
		if tostring(v.id)==tostring(id) then
			return v
		end
	end
	return {}
end

function newGiftsVoApi:getNewGiftsNum()
    local gifts=self:getAllGiftsVo()
	return SizeOfTable(gifts)
end

function newGiftsVoApi:getLoginDay()
	--[[
	print("base.serverTime",base.serverTime)
	print("playerVoApi:getRegdate()",1386227862)
	print("G_getWeeTs(base.serverTime)",G_getWeeTs(base.serverTime))
	print("G_getWeeTs(1386227862)",G_getWeeTs(1386227862))
	local dayNum=(G_getWeeTs(base.serverTime)-G_getWeeTs(1386227862))/30+1
	]]
	local dayNum=(G_getWeeTs(base.serverTime)-G_getWeeTs(playerVoApi:getRegdate()))/86400+1
	return dayNum
end

function newGiftsVoApi:hasReward()
	local flag=0
	local hasFlag=0
	local removeFlag=1
	local gifts=self:getAllGiftsVo()
	local loginDay=self:getLoginDay()
	if gifts then
		for k,v in pairs(gifts) do
			if v and v.num<=0 then
				removeFlag=0
				if loginDay>=k then
					hasFlag=1
				end
			end
		end
		if removeFlag==1 then
			flag=-1
		elseif hasFlag==1 then
			flag=1
		end
		return flag
	else
		return -1
	end
end

-- 是不是在引导中
function newGiftsVoApi:isInGuide()
	local guiding = false
    if TDSelectChapterVoApi:isOpen() and TDGuideMgr:isOver()==false and G_checkSwitchOpen("chapterTaskTD")==false then
        guiding = true
    else
        if playerVoApi:getTutorial()<10  then --是否是新手引导
            guiding = true
        end
    end
	return guiding
end

function newGiftsVoApi:showSignMainDialog(layerNum)
	self:setFirstOpenFlag(1)

	require "luascript/script/game/scene/gamedialog/sevenDaySign/sevenDaySignDialog"
	local nd = sevenDaySignDialog:new()
	--local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
	local tbArr={}
	local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,"",true,layerNum);
	sceneGame:addChild(vd,layerNum);

	-- 旧的七日登陆界面（不用了的）
	-- do return end
	-- require "luascript/script/game/scene/gamedialog/newGiftsDialog"
	-- local nd = newGiftsDialog:new()
	-- --local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
	-- local tbArr={}
	-- local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("newGiftsTitle"),true,layerNum);
	-- sceneGame:addChild(vd,layerNum);
end

-- 首次打开七日签到界面的本地标识 -- 0 没打开过 1 打开过
function newGiftsVoApi:getFirstOpenFlag()
	local cacheKey="sevenDaySign_openFlag@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function newGiftsVoApi:setFirstOpenFlag(flag)
	local cacheKey="sevenDaySign_openFlag@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, tostring(flag))
end

-- 新七日登录奖励展示配置
function newGiftsVoApi:getRewardShowCfg(dayIdx)
	local cfg
	if dayIdx ~= nil and playerCfg.giftShow[dayIdx] then
		cfg = playerCfg.giftShow[dayIdx]
	else
		cfg = playerCfg.giftShow
	end
	return cfg
end

-- 新七日登录判断某天的奖励是不是大奖
function newGiftsVoApi:isSuperReward(dayIdx)
	local rewardShowCfg = self:getRewardShowCfg(dayIdx)
	local isSuper = false
	if rewardShowCfg and rewardShowCfg.isSpecialDay == 1 then
		isSuper = true
	end
	return isSuper
end

-- 新七日登录页面上展示的大奖信息
function newGiftsVoApi:getShowRewardDay()
	local dayNum -- dayNum 需要展示的天数(第几天)
	local showCfg = self:getRewardShowCfg()
	local loginDay = self:getLoginDay()
	local dayTb = {}
	for k, v in pairs(showCfg) do
		if v.isSpecialDay == 1  then -- 需要展示大奖的
			table.insert(dayTb, k)
		end
	end

	local maxDayNum = dayTb[#dayTb]
	if loginDay >= maxDayNum then -- 登录的天数超过了最大的天数显示最后一个大奖
		dayNum = maxDayNum
	else
		for k1, v1 in pairs(dayTb) do
			local giftVo = self:getNewGiftsVo(v1)
			if v1 == loginDay then -- 登录当天
				if giftVo.num <= 0 then -- 没领取
					dayNum = v1
					do break end
				end
			elseif v1 > loginDay then
				dayNum = v1
				do break end
			end
		end	
	end

	return dayNum, showCfg[dayNum]
end

function newGiftsVoApi:getAwardStr(id)
	local newGiftsVo = self:getNewGiftsVo(id)
	local awardTab = newGiftsVo.award
	-- local str = getlocal("daily_lotto_tip_10")
	-- if awardTab then
	-- 	for k,v in pairs(awardTab) do
	-- 		if k==SizeOfTable(awardTab) then
	-- 			str = str .. v.name .. " x" .. v.num
	-- 		else
	-- 			str = str .. v.name .. " x" .. v.num .. ","
	-- 		end
	-- 	end
	-- end
	-- return str
	return awardTab
end

--[[
function newGiftsVoApi:getDailyGem()
	return self.dailyGemNum
end

function newGiftsVoApi:isReward(id)
	local rewardNum=0
	local vo=self:getNewGiftsVo(id)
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

function newGiftsVoApi:hasReward()
    local hasReward=true
    if self:isReward(1)==true and self:isReward(2)==true then
        hasReward=false
    end
    return hasReward
end
function newGiftsVoApi:gemTaskNum(id)
    local vo=self:getNewGiftsVo(id)
    return vo.cost
end
function newGiftsVoApi:gemLessNum(id)
	local vo=self:getNewGiftsVo(id)
	if vo.cost>playerVoApi:getGems() then
		return (vo.cost-playerVoApi:getGems())
	end
	return -1
end

function newGiftsVoApi:updateRewardNum()
	local tbb=self:getAllGiftsVo()
	--local udTime=self:getUpdateTime()
	if tbb then
		for k,v in pairs(tbb) do
			if k~=4 then
				--if self.allGiftsVo[k].time>0 and udTime>self.allGiftsVo[k].time then
				if self.allGiftsVo[k].time>0 and G_isToday(self.allGiftsVo[k].time)==false then
					if self.allGiftsVo[k].num~=0 then
						self.allGiftsVo[k].num=0
						return true
					end
				end
			end
		end
	end
	return false
end
]]