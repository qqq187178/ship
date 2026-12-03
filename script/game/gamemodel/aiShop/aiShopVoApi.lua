aiShopVoApi=
{
	giftTb=nil,--礼包
	startTs=nil,--开始时间
	endTs=nil,--结束时间
	initFlag=nil,         --是否已经初始化过
	showFlag = nil,       --是否显示图标
	require "luascript/script/config/gameconfig/aishopCfg"
}

function aiShopVoApi:clear()
    self.giftTb = nil
    self.startTs = nil
    self.endTs = nil
    self.initFlag = nil
    self.showFlag = nil
end

function aiShopVoApi:setTs(startTs)
	if startTs then
	    self.startTs = startTs
	    self.endTs = startTs + aishopCfg.lastTime
	end
end

function aiShopVoApi:setShowFlag(flag)
	if flag and flag == 1 then
		self.showFlag = true
	else
		self.showFlag = nil
	end
end

function aiShopVoApi:checkIfOpen()
	if self.showFlag == true and self.startTs and self.endTs and base.serverTime >= self.startTs and base.serverTime <= self.endTs and playerVoApi:getPlayerLevel()>=aishopCfg.levelLimit then
		if self.initFlag == nil or (self.initFlag == true and self.giftTb and SizeOfTable(self.giftTb) > 0) then
			return true
		end
	end
	return false
end

function aiShopVoApi:checkIfInit()
	if self.initFlag == true then
		return true
	end
	return false
end

function aiShopVoApi:getLastTime()
	if base.serverTime < self.endTs then
	    return GetTimeStr(self.endTs - base.serverTime)
	end
	return 0
end

function aiShopVoApi:updateData(data)
	if data then
        if data.info then
        	self.giftTb = data.info
        	-- self.giftTb = {}
        	-- local tb
        	-- local index
        	-- for i=1,13 do
        	-- 	tb = {}
        	-- 	for j=1,10 do
        	-- 		index = (i-1)* 10 + j
        	-- 		if index < 125 then
	        -- 			tb["i"..index] = 1
	        -- 		end
        	-- 	end
        	-- 	self.giftTb[i] = {i=tb,b=0}
        	-- end
        end
        self.initFlag = true
	end
end

function aiShopVoApi:getGiftSize()
	if self.giftTb then
		return SizeOfTable(self.giftTb)
	end
	return 0
end

function aiShopVoApi:getGiftInfoByIndex(giftIndex)
	if self.giftTb and self.giftTb[giftIndex] then
		return self.giftTb[giftIndex]
	end
	return nil
end

function aiShopVoApi:getGiftReward(giftIndex)
	local giftInfo = self:getGiftInfoByIndex(giftIndex)
	if giftInfo and giftInfo.i then
		local reward = {}
		for k,v in pairs(giftInfo.i) do
		 	local rCfg = aishopCfg.itemList[k]
		 	if rCfg then
		 		local rItem = FormatItem(rCfg.r,nil,true)
		 		local had
		 		for k1,v1 in pairs(rItem) do
		 			v1.num = v1.num * v
                    had = false
                    for k2,v2 in pairs(reward) do
                    	if v2 and v2.type == v1.type and v2.key == v1.key then
                    		had = true
                    		reward[k2].num = reward[k2].num + v1.num
                    		break
                    	end
                    end
                    if had == false then
			 			table.insert(reward,v1)
			 		end
		 		end
		 	end
		end
		if reward and SizeOfTable(reward) > 2 then
		    local function sortAsc(a, b)
	            if a.index and b.index and tonumber(a.index) and tonumber(b.index) then
                    return a.index < b.index
                end
	        end
	        table.sort(reward,sortAsc)
        end 
		return reward
	end
	return nil
end

function aiShopVoApi:getGiftCost(giftIndex)
	local giftInfo = self:getGiftInfoByIndex(giftIndex)
	if giftInfo and giftInfo.i and SizeOfTable(giftInfo.i) > 0 then
		local cost,costOld,sale = 0,0,0
        for k,v in pairs(giftInfo.i) do
		 	local rCfg = aishopCfg.itemList[k]
		 	if rCfg then
		 		cost = cost + rCfg.price * v
		 		costOld = costOld + (rCfg.price * v)/rCfg.discount
		 	end
		end 
        if cost > 1000 then
           cost = math.floor(cost / 100) * 100
        end
		costOld = math.ceil(costOld)

		sale = tonumber(string.format("%.2f", cost/costOld)) * 10
		return cost,costOld,sale
	end
	return nil
end

--是否可以购买
function aiShopVoApi:checkIfCanBuy(giftIndex)
	local giftInfo = self:getGiftInfoByIndex(giftIndex)
	if giftInfo and giftInfo.b == 0 then
		return true
	end
	return false
end

function aiShopVoApi:getGiftTb(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.aishop then
                self:updateData(sData.data.aishop)
            end
			if callback then
				callback()
			end
		end
	end
	socketHelper:aiShopGetGiftInfo(onRequestEnd)
end

function aiShopVoApi:buyGift(giftIndex,callback)
	local useGems = self:getGiftCost(giftIndex)
	if useGems and playerVoApi:getGems() >= useGems and self:checkIfCanBuy(giftIndex) == true then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				if sData and sData.data then
					if sData.data.aishop then
						self:updateData(sData.data.aishop)
						if sData.data.aishop.reward then
				            local getReward = FormatItem(sData.data.aishop.reward)
			                for k,v in pairs(getReward) do
			                	-- print("~~~~~~~~getReward: ", v.type, v.key, v.id, v.num)
								G_addPlayerAward(v.type,v.key,v.id,v.num)
							end
			                G_showRewardTip(getReward,true) 
			            end
					end
		            playerVoApi:setGems(playerVoApi:getGems()-useGems)

		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
					if callback then
						callback()
					end
				end
			end
		end
		socketHelper:aiShopBuyGift(giftIndex,onRequestEnd)
	end
end


function aiShopVoApi:showDialog(layerNum)
	if self:checkIfOpen() == true then
		local function show( ... )
			if self:getGiftSize() > 0 then
				require "luascript/script/game/scene/gamedialog/aiShop/aiShopDialog"
		        local td = aiShopDialog:new()
		        local tbArr = {}
		        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, "", false, layerNum)
		        sceneGame:addChild(dialog, layerNum)
		        local dataKey="aishop_view@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		        local localData=CCUserDefault:sharedUserDefault():getIntegerForKey(dataKey)
		        if localData and localData == 1 then
		        else
			        G_dadian2("aishop_view",1)
			        CCUserDefault:sharedUserDefault():setIntegerForKey(dataKey,1)
				    CCUserDefault:sharedUserDefault():flush()
			    end
		    end
		end
		if self.initFlag == true then
	        show()
	    else
	    	self:getGiftTb(show)
	    end
	end
end



