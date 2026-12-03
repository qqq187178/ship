acDouble112019VoApi={}

function acDouble112019VoApi:getAcVo( )
	return activityVoApi:getActivityVo("double112019")
end

function acDouble112019VoApi:canReward()
	return false
end

function acDouble112019VoApi:updateData(date)
	local vo = self:getAcVo()
	if vo and date then
		vo:updateSpecialData(date)
	end
end

function acDouble112019VoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acDouble112019VoApi:getStEdTime( )--拿到抢购时间段
	local vo = self:getAcVo()
	if vo and vo.timeShowTb then
		return vo.timeShowTb
	end
	return nil
end


function acDouble112019VoApi:getBeginGameTime( ) --拿到活动开启时间 不是抢购
	local vo = self:getAcVo()
	if vo and vo.st then
		return vo.st
	end
	return nil
end

function acDouble112019VoApi:getCountdown( ) --拿到倒计时
	local zeroTime=G_getWeeTs(base.serverTime)
	local hour=math.floor((base.serverTime - zeroTime)/3600)
	local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
	local curSec=(base.serverTime - zeroTime)%60
	-- local curTime = os.date("*t",base.serverTime)--拿到当前时间（年月日时分秒）  GetTimeStr
	-- local curMin = tonumber(curTime["min"])
	-- local curSec = tonumber(curTime["sec"])
	-- local needCurMin = nil
	curMin = 60-curMin-1
	curSec =60-curSec-1
	if curMin <0 then
		curMin =0
	end
	if curSec <0 then
		curmSec =0
	end
	return curMin,curSec,hour
end

function acDouble112019VoApi:isVer2021()
	local vo=self:getAcVo()
	if vo.appear and vo.appear == 2 then
		return true
	end
	return false
end

function acDouble112019VoApi:getG0Num()
	local vo=self:getAcVo()
	if vo.scratchTb and vo.scratchTb["g0"] ~= nil then
		return vo.scratchTb["g0"]
	end
	return 0
end

-- 领奖期的持续时间（天）
function acDouble112019VoApi:getRewardTimeDuring()
	local vo=self:getAcVo()
	local lastTime = 0
	if vo and vo.appear == 3 then
		lastTime = 1
	end
	return lastTime
end

function acDouble112019VoApi:canPlay() -- 活动时间中最后一天是领奖期
	local vo=self:getAcVo()
	if vo and vo.appear == 3 then
		-- 领奖期开始时间
		local rST = vo.et-24*3600*self:getRewardTimeDuring()
		if base.serverTime<rST then
			return true
		else
			return false
		end
	else
		return true
	end
end

-- 排行榜奖励的开始领奖时间
function acDouble112019VoApi:rewardSt()
	local vo=self:getAcVo()
	if vo and vo.et then
		return vo.et-24*3600*self:getRewardTimeDuring()
	end
end

function acDouble112019VoApi:getCountdown2()
	local vo=self:getAcVo()
	local curMin,curSec,hour = self:getCountdown()
	
	local zeroTime=G_getWeeTs(base.serverTime)
	local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)

	local isStart=tonumber(hour)>tonumber(vo.quickShow[1]) or (tonumber(hour)==tonumber(vo.quickShow[1]) and tonumber(curMin)>=30)
    local isEnd=tonumber(hour)>tonumber(vo.quickShow[2]) or (tonumber(hour)==tonumber(vo.quickShow[2]) and tonumber(curMin)>=30)
    local curMin2="00"
    local curSec2="00"

    if isStart==true and isEnd==false then
    	curSec2=curSec
    	curMin2=60-((hour-9)*60+(curMin-30))%60-1
    	-- if curMin2==60 then
    	-- 	curMin2=0
    	-- end

    	if curMin2<10 then
			curMin2="0"..curMin2
		end
		if curSec2<10 then
			curSec2="0"..curSec2
		end
    end
    -- print(hour,curMin,isStart,isEnd,curMin,curMin2)
	return curMin2,curSec2,(isStart==true and isEnd==false)
end

function acDouble112019VoApi:getScratchBeginOutTime(isNext)
	local PanicTimeTb = self:getStEdTime()
	local needBeginTime =nil
	local zeroTime=G_getWeeTs(base.serverTime)
	local hour=math.floor((base.serverTime - zeroTime)/3600)
	local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
	local curSec=(base.serverTime - zeroTime)%60

	-- local curTime = os.date("*t",base.serverTime)
	local str = nil
	if isNext then
		 needBeginTime = (PanicTimeTb[1]+1)*3600+G_getWeeTs(base.serverTime)-base.serverTime
	else
		needBeginTime = (PanicTimeTb[1])*3600+G_getWeeTs(base.serverTime)-base.serverTime
	end
	if hour== PanicTimeTb[1]-1 then
		str=GetTimeStr(needBeginTime,1)
	else
		str=GetTimeStr(needBeginTime,2)
	end
	return str
end
function acDouble112019VoApi:getScratchEndOutTime(isNext)
	local PanicTimeTb = self:getStEdTime()
	local needEndTime = nil
	local str = nil
	if isNext then
		 needEndTime = (24-PanicTimeTb[2])*3600+G_getWeeTs(base.serverTime+24*3600)+(PanicTimeTb[1]+1)*3600-base.serverTime
	else
		needEndTime = (24-PanicTimeTb[2])*3600+G_getWeeTs(base.serverTime+24*3600)+PanicTimeTb[1]*3600-base.serverTime
	end
	str=GetTimeStr(needEndTime,2)
	-- end
	return str
end
function acDouble112019VoApi:isInTime( )--判断 当前时间是否在抢购时间内 并且拿到当前时间
	local vo  = self:getAcVo()
	local StEdTImeTb = self:getStEdTime()
	-- local curTime = os.date("*t",base.serverTime)--拿到当前时间（年月日时分秒）
	local zeroTime=G_getWeeTs(base.serverTime)
	local hour=math.floor((base.serverTime - zeroTime)/3600)
	local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
	-- local curSec=(base.serverTime - zeroTime)%60
	
	if hour>= StEdTImeTb[1] and  hour<= StEdTImeTb[2] then
		-- print("curTime--true--->",curTime["hour"])
		return true,hour,curMin
	-- elseif curTime["hour"]< StEdTImeTb[1] then
	-- 	return
	-- elseif hour ==8 and curMin >54 then
	-- 	return false,hour,curMin,true
	end
	-- print("curTime--false--->",curTime["hour"])
	return false,hour,curMin
end


function acDouble112019VoApi:getCurShowShopIndex(nextSellShow)--拿到当前需要展示的商店idx,抢购商店的开关Tab
	local vo  = self:getAcVo()
	local inTime,curTime 		= self:isInTime() --
	local switchTab,switchNums 	= self:getSwitchTab()
	local timeShowTb 			= self:getStEdTime()
	local curShowShopIndex=nil
	local idx = 1
	if nextSellShow==true then
		idx =2
	end
	if nextSellShow ==false then
		idx =3
	end
	-- if inTime ==true then
		if timeShowTb[2] and timeShowTb[1] and curTime and switchNums then
			local dayNum = math.floor((base.serverTime-vo.st)/24/3600)--第几天
			local dayHourNum = timeShowTb[2]-timeShowTb[1]--每天几个小时（场）
			local addNum = dayNum*dayHourNum--前几天的场次
			-- print(base.serverTime)
			-- print(vo.st)
			-- print("dayNum:"..(base.serverTime-vo.st)/24/3600)
			-- print("dayNum: "..dayNum)
			-- print("dayHourNum: "..dayHourNum)
			-- print("addNum: "..addNum)
			local proNum=(timeShowTb[2]-timeShowTb[1])-(timeShowTb[2]-curTime)
			if proNum<0 then
				proNum = 0
			end
			curShowShopIndex =(proNum+idx+addNum)%switchNums
			-- print("proNum:"..proNum)
			-- print("curShowShopIndex:"..curShowShopIndex)
			-- print("tototototottototto")
			-- print("curShowShopIndex---->", curShowShopIndex)
			if curShowShopIndex ==0 then
				return switchNums,switchTab
			else
				return curShowShopIndex,switchTab
			end
		end
	-- end

	return idx,switchTab
end

function acDouble112019VoApi:getCurShowShopIndexNew(nextSellShow)--拿到当前需要展示的商店idx,抢购商店的开关Tab
	local vo  = self:getAcVo()
	local inTime,curTime 		= self:isInTime()
	local switchTab,switchNums 	= self:getSwitchTab()
	local timeShowTb 			= self:getStEdTime()
	local curShowShopIndex=nil
	local idx = 1
	if nextSellShow==true then
		idx =2
	end
	if nextSellShow ==false then
		idx =3
	end
	if inTime ==true then
		if timeShowTb[2] and timeShowTb[1] and curTime and switchNums then
			local proNum=(timeShowTb[2]-timeShowTb[1])-(timeShowTb[2]-curTime)
			if proNum<0 then
				proNum = 0
			end
			curShowShopIndex =(proNum+idx)%switchNums

			if curShowShopIndex ==0 then
				return switchNums,switchTab
			else
				return curShowShopIndex,switchTab
			end
		end
	end

	return idx,switchTab
end

function acDouble112019VoApi:returWhiPanicShop(nextSellShow)---返回当前可以抢购的商店Tab,在商店列表里的具体第几个
	local curShowShopIndex,allSwitchTab = self:getCurShowShopIndexNew(nextSellShow)--当前需要展示的抢购商店idx,抢购商店的开关Tab
	local allPanicTab 					= self:getPanicShopTb()
	local inSwitchTab 					= 1
	if curShowShopIndex then
		for k,v in pairs(allSwitchTab) do
			if v ==0 then
				-- print("k-----v-------",k,v)
			elseif v ==1 and inSwitchTab ==curShowShopIndex then
				-- print("returWhiPanicShop----->k",k)
					return allPanicTab[k],k
			else
				inSwitchTab=inSwitchTab+1
			end
		end
		-- print("no find Show PanicShop")
	end
	return nil
end


function acDouble112019VoApi:getShowDiaAllNums(num,nextSellShow)--拿到可显示的板子数量，num 为一个板子可显示的数量,nextSellShow 第一个签使用的
	local  panicShop = self:returWhiPanicShop(nextSellShow)---tab里:i1 i2 i3 i4 i5 i6...
	local resNums = SizeOfTable(panicShop)--每个商店总道具数
	local mayShowNums = math.ceil(resNums/num)--num 为行数

	if mayShowNums then
		-- print("getShowDiaAllNums---->",resNums,mayShowNums)
		return mayShowNums,resNums,panicShop
	end
	-- print("getShowDiaAllNums--oooo-->",resNums,mayShowNums)
	return nil
end

function acDouble112019VoApi:getShowAllNums()
	local  panicShop = self:returWhiPanicShop()---tab里:i1 i2 i3 i4 i5 i6...
	local resNums = SizeOfTable(panicShop)--每个商店总道具数
	local mayShowNums = math.ceil(resNums/3)
	local vo = self:getAcVo()
	if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
		mayShowNums = math.ceil(resNums/4)
	end
	return mayShowNums,resNums,panicShop
end

function acDouble112019VoApi:getPanicShopTbData(idx,nextSellShow)--idx 在板子上需要显示的id,num 为行数,nextSellShow--下一个需要展示
	local  panicShop = self:returWhiPanicShop(nextSellShow)

	local needResData = panicShop["i"..idx]
	local rewardTb = FormatItem(needResData["r"])
	local rdData=needResData["r"]
	local initRewardTb = G_clone(rewardTb)
	-- rewardTb[1].pic = G_getItemIcon(rewardTb[1],100,false)

	return needResData["p"],needResData["g"],needResData["bn"],rewardTb,initRewardTb, rdData--bn=buynum  p=原价   g= 抢购价
end

function acDouble112019VoApi:getFuncTb( )---抢购 拿到抢购商店的对应功能信息信息
	local vo = self:getAcVo()
	if vo and vo.funcTb then
		return vo.funcTb
	end
	-- print("funcTb is nil")
	return {}
end

function acDouble112019VoApi:getDescVer()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.activeDes
	end
	return 1
end

function acDouble112019VoApi:getSwitchTab()--抢购 确定所有商店的开关,拿到开张的总商店个数
	local vo = self:getAcVo()
	local funcTb = self:getFuncTb()
	local  idx = 0
	-- print("base.ifSuperWeaponOpen---base.alien---base.heroSwitch---base.ifAccessoryOpen",base.ifSuperWeaponOpen,base.alien,base.heroSwitch,base.ifAccessoryOpen)
	for k,v in pairs(vo.switchTab) do
		if funcTb[k] ==0 then
			idx =idx+1
			vo.switchTab[k]=1	
			
		elseif funcTb[k] =="ec" and base.ifAccessoryOpen==1 then
			-- v=1
			idx =idx+1
			vo.switchTab[k]=1
			
		elseif funcTb[k] == "alienWeapon" and base.alienWeaponSwitch == 1 then
			idx =idx+1
			vo.switchTab[k]=1
			
		elseif funcTb[k]=="alien" and base.alien==1 then
			-- v=1
			idx =idx+1
			vo.switchTab[k]=1
			-- print("k-----funcTb",k,v)
			
		elseif funcTb[k] =="sw" and base.ifSuperWeaponOpen ==1 then
			-- v=1
			idx =idx+1
			vo.switchTab[k]=1
			-- print("k-----funcTb",k,v)
			
		elseif funcTb[k] =="hero" and base.heroSwitch ==1 then
			-- v=1
			idx =idx+1
			vo.switchTab[k]=1
			
		elseif funcTb[k] =="he" and base.he ==1 then
			idx =idx+1
			vo.switchTab[k]=1
			
		elseif funcTb[k] == "medal" and base.medalSwitch == 1 then
			idx =idx+1
			vo.switchTab[k]=1
			
		elseif funcTb[k] == "plane" and base.plane == 1 then
			idx =idx+1
			vo.switchTab[k]=1  
			
		elseif funcTb[k] == "aitroops" and base.AITroopsSwitch == 1 then
			idx =idx+1
			vo.switchTab[k]=1  
			
		elseif funcTb[k] == "sequip" and base.superEquipSwitch == 1 then
			idx =idx+1
			vo.switchTab[k]=1  
			
		elseif funcTb[k] == "minister" and base.minister == 1 then
			idx =idx+1
			vo.switchTab[k]=1 
		elseif funcTb[k] == "airship" and warAirShipVoApi:checkSysOpen(false) == true then -- 飞艇
			idx =idx+1
			vo.switchTab[k]=1 
		elseif funcTb[k] == "armyUniform" and armyUniformVoApi:checkOpen(false) == true then -- 军装
			idx =idx+1
			vo.switchTab[k]=1 
			
		end
		
	end
	return vo.switchTab,idx
end

function acDouble112019VoApi:getwhiSelfShop(whiNum)--拿到当前需要初始化的商店
	local buyShopTb = self:getbuyShop()
	local swhitchTb,idxs = self:getSwitchTab()
	local inNum = 1
	for k,v in pairs(swhitchTb) do
		if v==0 then

		elseif whiNum ==inNum and v==1 then
			return buyShopTb[k],k
		else
			inNum = inNum+1
		end
	end
	-- print("nil----->getwhiSelfShop")
	return nil
end

function acDouble112019VoApi:getShowSelfAllNums(num,idx)--拿到可显示的板子数量，num 页面可放置几列,idx 第几个商店
	local  selfShop = self:getwhiSelfShop(idx)---tab里:i1 i2 i3 i4 i5 i6...
	local resNums = SizeOfTable(selfShop)--每个商店总道具数
	local mayShowNums = math.ceil(resNums/num)--num 为列数

	if mayShowNums then
		-- print("getShowDiaAllNums---->",resNums,mayShowNums)
		return mayShowNums,resNums,selfShop
	end
	-- print("getShowDiaAllNums--oooo-->",resNums,mayShowNums)
	return nil
end


function acDouble112019VoApi:getSelfShopTbData(idx,whiIdx)--idx 在板子上需要显示的id,num 为行数,
	local selfShop = self:getwhiSelfShop(whiIdx)---tab里:i1 i2 i3 i4 i5 i6...
	local needResData = selfShop["i"..idx]
	local rewardTb = FormatItem(needResData["r"])
	local initRewardTb = G_clone(rewardTb)

	-- rewardTb[1].pic = G_getItemIcon(rewardTb[1],100,false)
	return needResData["p"],needResData["g"],needResData["bn"],rewardTb,initRewardTb--bn=buynum  p=原价   g= 抢购价
end

function acDouble112019VoApi:getbuyShop( )---拿到打折商店的信息
	local vo = self:getAcVo()
	if vo and vo.buyShopTb then
		return vo.buyShopTb
	end
	return {}
end--

function acDouble112019VoApi:getPanicedShopNums( )--拿到本轮的道具抢购的次数
	local  vo  = self:getAcVo()
	if vo and vo.shopPanicedNums then
		return vo.shopPanicedNums
	end
end
function acDouble112019VoApi:setPanicedShopNums(shopPanicedNums)--更新本轮的道具抢购的次数
	local  vo  = self:getAcVo()
	if vo  and shopPanicedNums then
		 vo.shopPanicedNums =shopPanicedNums
	else
		vo.shopPanicedNums ={}
	end
end

function acDouble112019VoApi:getbuyShopNums( )--拿到所有商店所有物品购买的次数
	local  vo  = self:getAcVo()
	if vo and vo.buyShopNumsTb then
		return vo.buyShopNumsTb
	end
end

function acDouble112019VoApi:getPanicShopTb( ) ---拿到抢购商店的配置信息
	local vo = self:getAcVo()
	if vo and vo.shopItemTb then
		return vo.shopItemTb
	end
	return {}
end

function acDouble112019VoApi:getPanicedTab( )--拿到本轮已抢购的tab
	local vo = self:getAcVo()
	if vo and vo.panicedTab then
		return vo.panicedTab
	end
	return nil
end

function acDouble112019VoApi:setPanicedTab(panicedTab )--设置本轮已抢购的tab
	local vo = self:getAcVo()
	if vo and panicedTab and SizeOfTable(panicedTab) then
		vo.panicedTab=G_clone(panicedTab)
	else
		vo.panicedTab={}
	end
end

function acDouble112019VoApi:getScratchTb( )--拿到刮刮奖 奖池的金币数量
	local vo =self:getAcVo()
	if vo and vo.scratchTb then
		return vo.scratchTb
	end
end

function acDouble112019VoApi:getNearScratchGold()
	local vo =self:getAcVo()
	if vo and vo.nearScratchGold then
		return vo.nearScratchGold
	end
end

function acDouble112019VoApi:isLastTim( )
	local vo = self:getAcVo()
	if vo  and vo.et then
		local stEdTime = self:getStEdTime()
		local rankRewardCanGetDuring = self:getRewardTimeDuring()
		local lastDay=vo.et-24*3600*(1+rankRewardCanGetDuring)
		if base.serverTime > lastDay then
			if base.serverTime> lastDay+(stEdTime[2]-1)*3600 then
				return true
			end
		end
	end
	return false
end

function acDouble112019VoApi:getChatSillValue( )
	local vo = self:getAcVo()
	if vo.chatSillValue then
		return vo.chatSillValue
	end
	return 0
end
function acDouble112019VoApi:setChatSillValue(chatSillValue)
	local vo = self:getAcVo()
	if chatSillValue then
		vo.chatSillValue = chatSillValue
	end
end


function acDouble112019VoApi:getMiaoShaItem()
	local vo=acDouble112019VoApi:getAcVo()
	return vo.sg[vo.msItemId] or vo.sg.i1
end

--获得特殊礼包结束时间 >0显示 <=0不显示
function acDouble112019VoApi:getSpGiftData(getGift)
	local vo=acDouble112019VoApi:getAcVo()
	if vo and vo.spbag and SizeOfTable(vo.spbag) > 0 and vo.spbag[3] > 0 and SizeOfTable(vo.spbag[4]) > 0 then
		local endTs = vo.spbag[4][3] + vo.spTime[vo.spbag[4][4]]
		if base.serverTime < endTs then
		    if getGift == true then
		    	local gift = {}
		    	local price1 = 0--原价
		    	local price2 = 0--现价
		    	local spCfg = vo.spGift[vo.spbag[4][4]][vo.spbag[3]]
		    	if spCfg then
			    	if vo.spbag[4][1] and spCfg[1][vo.spbag[4][1]] then
			    		local spCfg1 = spCfg[1][vo.spbag[4][1]]
			    		gift = FormatItem(spCfg1.r,nil,true)
			    		price1 = spCfg1.p
			    		price2 = spCfg1.g
			    	end
			    	if vo.spbag[4][2] and spCfg[2][vo.spbag[4][2]] then
			    		local spCfg2 = spCfg[2][vo.spbag[4][2]]
			    		local gift2 = FormatItem(spCfg2.r,nil,true)
			    		local had = false
			    		for k,v in pairs(gift2) do
			    			if v and v.num > 0 then
			    				had = false
			    				for k1,v1 in pairs(gift) do
			    					if v1 and v1.type == v.type and v1.key == v.key then
			    						v1.num = v1.num + v.num
			    						had = true
			    						break
			    					end
			    				end
			    				if had == false then
			    					table.insert(gift,v)
			    				end
			    			end
			    		end

			    		price1 = price1 + spCfg2.p
			    		price2 = price2 + spCfg2.g
			    	end
			    end
				return endTs-base.serverTime,gift,price1,price2,vo.spbag[4][4]
			end
			return endTs-base.serverTime
		end
		return 0
	end
	return -1
end

--获取分享礼包的奖励集合
function acDouble112019VoApi:getShareGiftRewardTb()
	local vo=acDouble112019VoApi:getAcVo()
	if vo and vo.shareGift then
		local rewardTb = {}
		for k,v in pairs(vo.shareGift) do
			local award = FormatItem(v.r)[1]
			award.isF = v.isF
			rewardTb[tonumber(RemoveFirstChar(k))] = award
		end
		return rewardTb
	end
	return nil
end

--根据红包配置id获取红包内容
function acDouble112019VoApi:getShareGiftByIndex(index)
	local vo=acDouble112019VoApi:getAcVo()
	if vo and vo.shareGift and index and vo.shareGift[index] then
		local cfg = vo.shareGift[index]
		return FormatItem(cfg.r)[1],cfg.isF
	end
	return nil
end

--获取玩家当日领取红包数量以及每日可领取红包总数
function acDouble112019VoApi:getShareNum()
	local vo=acDouble112019VoApi:getAcVo()
	if vo and vo.getShareNum and vo.getShareTs then
        if G_isToday(vo.getShareTs) == true then
        	return vo.getShareNum,vo.getLimit
        end
	end
	return 0,vo.getLimit
end

function acDouble112019VoApi:getHideFlag()
	local hideFlag = 0
	local vo=self:getAcVo()
	if vo and vo.hideSelfInfo ~= nil then
		hideFlag = vo.hideSelfInfo
	end
	return hideFlag
end

--获得军团分享礼包列表
function acDouble112019VoApi:getShareList()
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if selfAlliance and selfAlliance.aid then
		local vo=acDouble112019VoApi:getAcVo()
		if vo and vo.shareList and vo.shareTime and vo.getNum then
			local list = {}
			local uid = playerVoApi:getUid()
			for k,v in pairs(vo.shareList) do
				if v and type(v) == "string" and v ~= "" then
					local shareData = G_Json.decode(v)
					-- print("~~~~~~~~~shareData: ", shareData, v)
					if shareData and type(shareData) == "table" and SizeOfTable(shareData) > 0 and shareData[6] + vo.shareTime > base.serverTime and shareData[4] == selfAlliance.aid then
						shareData[6] = shareData[6] + vo.shareTime
						shareData[8] = 1--可领取
						if shareData[7] then
							if SizeOfTable(shareData[7]) >= vo.getNum then
								shareData[8] = 3--已领取完
							else
		                        for k1,v1 in pairs(shareData[7]) do
		                        	if v1 and v1[1] == uid then
		                        		shareData[8] = 2--玩家已领取过
		                        		break
		                        	end
		                        end
							end
						end
						table.insert(list,shareData)
					end
				end
			end
	        local function sortFunc(a,b)
	            if a and b and a[8] and b[8] then
	            	if a[8] == b[8] then
	            		return a[6] < b[6]
	            	end
	                return a[8]<b[8]
	            end
	        end
	        table.sort(list,sortFunc)
	        return list
		end
	end
	return {}
end

function acDouble112019VoApi:showTab3SD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112022Tab3SD"
	local td = acDouble112022Tab3SD:new()
	local titleStr = getlocal("ac_double112019_btnGiftShare")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 690, noTouch=true, closeCallBack=closeCallFunc, dataTb={}}
	td:init(params)
end

function acDouble112019VoApi:getAcTitle()
	local vo=self:getAcVo()
	local vStr=1
	if vo.version and vo.version>1 then
		vStr=vo.version
		if vo.version > 2 then
			vStr = 2
		end
	end
	if (vo.appear and vo.appear == 2) or (vo.version and vo.version == 8) or (vo.version and vo.version == 9)then
		vStr = 3
	end
	if vo and (vo.acCfg.appear and vo.acCfg.appear == 3) then
		vStr = 4
	end

	local descV = self:getDescVer()
	local titleVer = vStr
	if vo.version >= 17 and descV then
		titleVer = descV
	end
	local acTitle =getlocal("activity_double112019_title_v"..titleVer)
	local tabTb = {getlocal("activity_double112019_tab1_v"..vStr),getlocal("activity_double112019_tab2_v"..vStr),getlocal("activity_double112019_tab3_v"..vStr)}
	return acTitle, tabTb
end

function acDouble112019VoApi:showDialog(layerNum, closeCallFunc, titleKey, tabIdx)
	local acTitle, tabTb = self:getAcTitle()
	if titleKey and titleKey ~= "" then
		acTitle = getlocal(titleKey)
	end

	local openDialog=acDouble112019Dialog:new(layerNum, tabIdx, closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end