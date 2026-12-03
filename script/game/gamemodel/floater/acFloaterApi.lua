acFloaterApi={
	floaterTb = nil,--漂浮物坐标集合
	refreshTs = nil,--刷新漂浮物时间
	MAX = nil,-- 漂浮物个数上限
	init = nil,-- 是否已经初始化过数据了

	ts = nil,-- 漂浮物拾取时间戳
	times = nil,-- 当天漂浮物拾取个数
	positionArea={{1350,280},{1500,220},{1650,220},{1650,320},{1800,220},{1800,320},{1800,420},{1700,420},{1950,330},{1950,420}},-- 漂浮物坐标集合
}

function acFloaterApi:getFloaterTable()
	if self.init ~= true then
		self:initData()
	end
	return self.floaterTb
end


function acFloaterApi:initData()
	local userData = self:getUserData()
	self.floaterTb = {}

	self.floaterTb=self.positionArea

	if self.ts == nil then
		self.ts = G_getWeeTs(base.serverTime)
		self.times = 0
	end
    
    self.MAX = 5
    if self.refreshTs == nil then
		self.refreshTs = 0
	end
	self.init = true
end

function acFloaterApi:getUserData()
	local dataKey="acfloater@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    return localData
end

function acFloaterApi:updateUserData()
	local localData = self.ts.."#"..self.times.."#"..self.refreshTs
	for k,v in pairs(self.floaterTb) do
		if v ~= nil and type(v) == "table" and SizeOfTable(v) == 2 then
			localData = localData.."@"..v[1]..","..v[2]
		end
	end
	local dataKey="acfloater@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
	CCUserDefault:sharedUserDefault():flush()
end


function acFloaterApi:pickUpFloater(idx)
	local function afterPickUp(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data ~= nil then
			local hasReward = false
            local hasGem = false
            local rewardStr = ""
            local rewardNum = 0
            local eggNum
            if sData.data.reward ~= nil then
            	local reward = sData.data.reward
			    local awardTab=FormatItem(reward,true)
			    hasReward = true
			    for k,v in pairs(awardTab) do
			        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                    if v.key=="gem" or v.key=="gems" then
			        	hasGem = true
			        	rewardNum = rewardNum + v.num
			        end
			    end
			    -- G_showRewardTip(awardTab, true)
			    if hasGem == false then
			    	rewardStr = G_showRewardTip(awardTab, false,true)
				end
				if sData.data.egg ~= nil and sData.data.egg.egg1 ~= nil then
                   eggNum = sData.data.egg.egg1
				end
			elseif sData.data.egg ~= nil and sData.data.egg.egg1 ~= nil then
				hasReward = true
				eggNum = sData.data.egg.egg1
			else--没有奖励返回表示此次刷出空奖励
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage1105"),28)
			end

			if G_isToday(self.ts) == true then
            	self.times = self.times + 1
            else
                self.ts = G_getWeeTs(base.serverTime)
                self.times = 1
            end
			self:deleteFloater(idx)
			if hasReward == true then
				portScene:afterPickUp(idx,hasGem,rewardStr,rewardNum,eggNum)
			else
				portScene:showFloater()-- 刷新漂浮物的显示
			end
		elseif sData.ret==-1105 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage1105"),28)
			self.times = self.MAX
			if G_isToday(self.ts) ~= true then
            	self.ts = G_getWeeTs(base.serverTime)
                self.times = 0    
            end
            self:deleteFloater(idx)
			portScene:showFloater()-- 刷新漂浮物的显示
		end
		--base:cancleWait()
		--base:cancleNetWait()
	end
	--base:setWait()
	--base:setNetWait()
	socketHelper:pickUpFloater(afterPickUp)
end

function acFloaterApi:getFloaterPosition()

    local fx,fy

    while fx == nil or fy == nil do
        for k,v in pairs(self.positionArea) do
            local canUse = true
            for k1,v1 in pairs(self.floaterTb) do
                if v1[1] == v[1] and v1[2] == v[2] then
                    canUse = false
                end
            end
            
            if canUse == true then
                fx = v[1]
                fy = v[2]
            end

        end
    end

    return fx,fy
end
--增加一个漂浮物
function acFloaterApi:addFloater()
	local x,y = self:getFloaterPosition()
	if x ~= nil and y ~= nil then
       local point = {}
       point[1] = x
       point[2] = y
       table.insert(self.floaterTb,point)
       --self:updateUserData()
	end
end

function acFloaterApi:deleteFloater(k)
	if self.floaterTb[k] ~= nil then
	   table.remove(self.floaterTb,k)
       self:updateUserData()
	end
end

function acFloaterApi:tick()
	if newGuidMgr:isNewGuiding()==true then
    	do return end
    end

	if self.init ~= true then
		do
		  return
		end
	end

	if G_isToday(self.ts) ~= true then
    	self.ts = G_getWeeTs(base.serverTime)
        self.times = 0
    end
    local value = math.ceil(deviceHelper:getRandom())
	if SizeOfTable(self.floaterTb) + self.times < self.MAX and base.serverTime > self.refreshTs then
        local value = math.ceil(deviceHelper:getRandom())--math.random(1,100) -- 每次有概率增加漂浮物
        local probability = 33
        local searchEasterEggVo = activityVoApi:getActivityVo("searchEasterEgg")
	    if searchEasterEggVo and activityVoApi:isStart(searchEasterEggVo) == true then
	       probability =  searchEasterEggVo.floater
	    end
        if value <= probability then 
	        self:addFloater()
	        portScene:showFloater()-- 刷新漂浮物的显示
        end
        self.refreshTs = base.serverTime + 3600
	    self:updateUserData()
	end
end

function acFloaterApi:clear()
	self.floaterTb = nil--漂浮物坐标集合
	self.refreshTs = nil--刷新漂浮物时间
	self.MAX = nil-- 漂浮物个数上限
	self.init = nil-- 是否已经初始化过数据了

	self.ts = nil-- 漂浮物拾取时间戳
	self.times = nil-- 当天漂浮物拾取个数
end
