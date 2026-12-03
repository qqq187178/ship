signVoApi={
	dailySignTab={},
	totalSignTab={},
	addSignTab={},
	signData={},
	rewardNumTab={},
	maxNum=5,
	flag=-1,
    require "luascript/script/game/gamemodel/sign/signVo",
}

function signVoApi:clear()
	if self.dailySignTab then
		for k,v in pairs(self.dailySignTab) do
			self.dailySignTab[k]=nil
		end
		self.dailySignTab=nil
	end
	self.dailySignTab={}
	if self.totalSignTab then
		for k,v in pairs(self.totalSignTab) do
			self.totalSignTab[k]=nil
		end
		self.totalSignTab=nil
	end
	self.totalSignTab={}
	if self.addSignTab then
		for k,v in pairs(self.addSignTab) do
			self.addSignTab[k]=nil
		end
		self.addSignTab=nil
	end
	self.addSignTab={}
	if self.signData then
		for k,v in pairs(self.signData) do
			self.signData[k]=nil
		end
		self.signData=nil
	end
	self.signData={}
	 if self.rewardNumTab then
		for k,v in pairs(self.rewardNumTab) do
	 		self.rewardNumTab[k]=nil
		end
	 	self.rewardNumTab=nil
	end
	self.rewardNumTab={}
	self.flag=-1
end

function signVoApi:initData()
	if self.signData==nil then
		self.signData={}
	end
	if SizeOfTable(self.signData)==0 then
		self.signData.signDay=0
		self.signData.lastTime=0
		self.signData.rewardNum=0
		self.signData.totalNum=0
		self.signData.level=1

		-- self.signData.signDay=1
		-- self.signData.lastTime=1393430400
		-- self.signData.rewardNum=1
		-- self.signData.totalNum=22
	end
end

function signVoApi:formatData(data)
	-- mUserinfo.flags.sign = {连续签道的天数,最后一次签到的时间,当前领到的奖励（0-3档）,签到累积的天数,配置等级}
	self:initData()
	if data and SizeOfTable(data)>0 then
		self.signData.signDay=tonumber(data[1]) or 0
		self.signData.lastTime=tonumber(data[2]) or 0
		self.signData.rewardNum=tonumber(data[3]) or 0
		self.signData.totalNum=tonumber(data[4]) or 0
        if base.signupcfg == 1 then
            self.signData.level=tonumber(data[5]) or 1
        else
            self.signData.level= 1
        end
	end
--[[
	for k,v in pairs(playerCfg.signCfg) do
		if k=="dailySign" then
			for m,n in pairs(v) do
				local dailySignCfg=n
				-- local time=0
				local award=FormatItem(dailySignCfg,nil,true)
		        local vo = signVo:new()
		        vo:initWithData(m,award)
		        self.dailySignTab[m]=vo
		        -- table.insert(self.dailySignTab,m,vo)
		    end
		end
		if k=="totalSign" then
			for m,n in pairs(v) do
				local totalSignCfg=n
				-- local num=0
				local award=FormatItem(totalSignCfg,nil,true)
		        local vo = signVo:new()
		        local id=tonumber(RemoveFirstChar(m))
		        vo:initWithData(id,award)
		        table.insert(self.totalSignTab,vo)
			end
			local function sortAsc(a, b)
				if tonumber(a.id) and tonumber(b.id) then
					return tonumber(a.id) < tonumber(b.id)
				end
			end
			table.sort(self.totalSignTab,sortAsc)
		end
		if k=="AddSign" then
			self.addSignTab=v
		end
    end
]]
	local rewardNumTab=signVoApi:getRewardNumTab()
	local maxDay=rewardNumTab[SizeOfTable(rewardNumTab)]
    if self.signData.totalNum>maxDay then
    	self.signData.totalNum=maxDay
    end
    self:setFlag(0)

 --    if self.signData.signDay>=signVoApi:getMaxNum() then
	-- 	self.signData.signDay=signVoApi:getMaxNum()
	-- end
end

function signVoApi:getFlag()
	return self.flag
end
function signVoApi:setFlag(flag)
	self.flag=flag
end

--距离上一次签到过了几天
function signVoApi:getSignLessDay()
	self:initData()
	if self.signData.lastTime==0 then
		do return 0 end
	end
	local dayNum=((G_getWeeTs(base.serverTime)-G_getWeeTs(self.signData.lastTime))/86400)-1
	if dayNum<0 then
		dayNum=0
	end
	return dayNum
end

--几天没签到
function signVoApi:getNotSignDay()
	local lessDay=signVoApi:getSignLessDay()
	return lessDay+1
end

function signVoApi:getSignData()
    self:initData()
	-- if self.signData.signDay>=signVoApi:getMaxNum() then
	-- 	self.signData.signDay=signVoApi:getMaxNum()
	-- end
	
	local rewardNumTab=signVoApi:getRewardNumTab()
	local maxDay=rewardNumTab[SizeOfTable(rewardNumTab)]
    if self.signData.totalNum>maxDay then
    	self.signData.totalNum=maxDay
    end
    if self.signData.signDay~=0 and self:getSignLessDay()>=5 then
		self.signData.signDay=0
	end
    return self.signData
end
function signVoApi:updateData(data)
	self:initData()
	if data and SizeOfTable(data)>0 then
		if data.signDay then
			self.signData.signDay=data.signDay
		end
		if data.lastTime then
			self.signData.lastTime=data.lastTime
		end
		if data.rewardNum then
			self.signData.rewardNum=data.rewardNum
		end
		if data.totalNum then
			self.signData.totalNum=data.totalNum
		end

		if data.level then
			if base.signupcfg == 1 then
	            self.signData.level=data.level
	        end
		end
	end
	local rewardNumTab=signVoApi:getRewardNumTab()
	local maxDay=rewardNumTab[SizeOfTable(rewardNumTab)]
    if self.signData.totalNum>maxDay then
    	self.signData.totalNum=maxDay
    end
 --    if self.signData.signDay>=signVoApi:getMaxNum() then
	-- 	self.signData.signDay=signVoApi:getMaxNum()
	-- end
	if self.signData.signDay~=0 and self:getSignLessDay()>=5 then
		self.signData.signDay=0
	end
end

function signVoApi:getDailySign()
    if self.dailySignTab==nil then
        self.dailySignTab={}
    end
    if SizeOfTable(self.dailySignTab)==0 then
    	for k,v in pairs(playerCfg.signCfg) do
			if k=="dailySign" then
			    print("getDailySign------self.signData.level: ",self.signData.level)
				for m,n in pairs(v[self.signData.level]) do
					local dailySignCfg=n
					local award=FormatItem(dailySignCfg,nil,true)
			        local vo = signVo:new()
			        vo:initWithData(m,award)
			        self.dailySignTab[m]=vo
			    end
			end
		end
    end
    return self.dailySignTab
end
function signVoApi:getTotalSign()
    if self.totalSignTab==nil then
        self.totalSignTab={}
    end
    if SizeOfTable(self.totalSignTab)==0 then
    	for k,v in pairs(playerCfg.signCfg) do
	    	if k=="totalSign" then
				for m,n in pairs(v[self.signData.level]) do
					local totalSignCfg=n
					-- local num=0
					local award=FormatItem(totalSignCfg,nil,true)
			        local vo = signVo:new()
			        local id=tonumber(RemoveFirstChar(m))
			        vo:initWithData(id,award)
			        table.insert(self.totalSignTab,vo)
				end
				
			end
		end
		local function sortAsc(a, b)
			if tonumber(a.id) and tonumber(b.id) then
				return tonumber(a.id) < tonumber(b.id)
			end
		end
		table.sort(self.totalSignTab,sortAsc)

    end
    return self.totalSignTab
end

function signVoApi:getRewardNumTab()
	if self.rewardNumTab==nil then
		self.rewardNumTab={}
	end
	if SizeOfTable(self.rewardNumTab)==0 then
    	for k,v in pairs(playerCfg.signCfg.totalSign[self.signData.level]) do
	    	local days=tonumber(RemoveFirstChar(k))
			table.insert(self.rewardNumTab,days)
		end
		local function sortAsc(a, b)
			if tonumber(a) and tonumber(b) then
				return tonumber(a) < tonumber(b)
			end
		end
		table.sort(self.rewardNumTab,sortAsc)
	end
	return self.rewardNumTab
end

function signVoApi:getAddSign()
	return playerCfg.signCfg.AddSign
    -- if self.addSignTab==nil then
    --     self.addSignTab={}
    -- end
    -- if SizeOfTable(self.addSignTab)==0 then
    -- 	self.addSignTab=playerCfg.signCfg.AddSign
    -- end
    -- return self.addSignTab
end

function signVoApi:getDailySignNum()
    local signs=self:getDailySign()
	return SizeOfTable(signs)
end
function signVoApi:getTotalSignNum()
    local signs=self:getTotalSign()
	return SizeOfTable(signs)
end

function signVoApi:getMaxNum()
	return self.maxNum
end

function signVoApi:getDailySignVo(id)
    local signs=self:getDailySign()
	for k,v in pairs(signs) do
		if tostring(v.id)==tostring(id) then
			return v
		end
	end
	return {}
end
function signVoApi:getTotalSignTab(id)
    local signs=self:getTotalSign()
	for k,v in pairs(signs) do
		if tostring(v.id)==tostring(id) then
			return v
		end
	end
	return {}
end

--可以签到或补签，按钮位置
function signVoApi:getCanSignDay()
	local lessDay=self:getSignLessDay()
	local maxNum=self:getMaxNum()
	local signDay=self.signData.signDay
	if signVoApi:isTodaySign()==true then
		do return -1 end
	end
	if lessDay==0 then
		if signDay+1<maxNum then
			return signDay+1
		else
			return maxNum
		end
	elseif lessDay>=maxNum or signDay==0 then
		return 1
	elseif signDay>=maxNum then
		return maxNum
	elseif lessDay+signDay>=maxNum then
		return maxNum
	elseif lessDay+signDay<maxNum then
		return lessDay+signDay+1
	end
end

--领奖
function signVoApi:isCanReward()
	local totalNum=self.signData.totalNum
	local rewardNum=self.signData.rewardNum
	local rewardNumTab=self:getRewardNumTab()

	local isCanReward=false
	if rewardNum<=0 then
		rewardNum=0
	end
	if rewardNum>=3 then
	elseif totalNum>=rewardNumTab[rewardNum+1] then
		isCanReward=true
	end

	return isCanReward
end
function signVoApi:showRewardIdx()
	local rewardNum=self.signData.rewardNum
	local nextRewardIdx=rewardNum+1
	if nextRewardIdx<=0 then
		nextRewardIdx=1
	elseif nextRewardIdx>3 then
		nextRewardIdx=3
	end
	return nextRewardIdx
end


function signVoApi:getAwardStr(award)
	local str = ""
	local awardTab = award
	if awardTab and SizeOfTable(awardTab)>0 then
		str = getlocal("daily_lotto_tip_10")
		for k,v in pairs(awardTab) do
			local num=v.num
			if v.key=="honors" then
				num=playerVoApi:getRankDailyHonor(playerVoApi:getRank())
			end
			if k==SizeOfTable(awardTab) then
				str = str .. v.name .. " x" .. num
			else
				str = str .. v.name .. " x" .. num .. ","
			end
		end
	end
	return str
end


--是否是今天签到
function signVoApi:isTodaySign()
	self:initData()
	--[[if G_isToday(self.signData.lastTime)==true then
		return true
	else
		return false
	end--]]

    if math.floor((base.serverTime - (self.signData.lastTime)) / 86400)>0 then
        return false
    else
        return true
    end
end


--发送每日签到奖励
function signVoApi:signReward()
	local signDay=self.signData.signDay--连续签到天数
	local notSignday=signVoApi:getNotSignDay()--未签到天数
	local day=signDay+notSignday
	for i=notSignday,1,-1 do
		self:rewardById(day)
		day=day-1
	end	
end


--发送每日签到奖励
function signVoApi:rewardById(id)
	if id<=0 then
		do return end
	end
	if id>self.maxNum then
		id=self.maxNum
	end
	local signVo=self:getDailySignVo(id)
	local award=signVo.award
	for k,v in pairs(award) do
		if v.key=="honors" then
			playerVoApi:setValue("honors",playerVoApi:getHonors()+tonumber(playerVoApi:getRankDailyHonor(playerVoApi:getRank())))
		end
		if v.key=="gems" then
			playerVoApi:setValue("gems",playerVoApi:getGems()+tonumber(v.num))
		end
		if v.id and v.id>0 then
			bagVoApi:addBag(v.id,tonumber(v.num))
		end
	end
	G_showRewardTip(award)

	-- local awardStr=self:getAwardStr(award)
	-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),awardStr,28)			
end


-- 可用的最大配置等级
function signVoApi:maxLevel()
	local levCfg = playerCfg.signCfg.lv
	local playerLevel = playerVoApi:getPlayerLevel()
	local maxLevel = 0
	for k,v in pairs(levCfg) do
		if playerLevel >= v then
			maxLevel = k
		end
	end
	return maxLevel
end

function signVoApi:checkIfNeedUpgrade()
	if base.signupcfg == 1 then
        if self.signData.level < self:maxLevel() then
            return true
        end
    end

	return false
end

function signVoApi:afterUpgrade()
	self.signData.level = self:maxLevel()

	-- 重新加载配置相关数据
	if self.dailySignTab then
		for k,v in pairs(self.dailySignTab) do
			self.dailySignTab[k]=nil
		end
		self.dailySignTab=nil
	end
	self.dailySignTab={}
	if self.totalSignTab then
		for k,v in pairs(self.totalSignTab) do
			self.totalSignTab[k]=nil
		end
		self.totalSignTab=nil
	end
	self.totalSignTab={}
	print("self.signData.level: ",self.signData.level)
end


