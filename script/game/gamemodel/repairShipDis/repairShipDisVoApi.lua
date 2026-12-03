repairShipDisVoApi=
{
	startTime = nil,--当前活动的开始时间
	endTime = nil,--当前活动的结束时间
	recentOpenTime=nil,		--最新一次面板的时间
    require "luascript/script/config/gameconfig/fixdiscount",
}

function repairShipDisVoApi:getGemDis()
	return fixdiscount.gemDiscount
end

function repairShipDisVoApi:getGoldDis()
	return fixdiscount.goldDiscount
end

function repairShipDisVoApi:getLvLimit()
	return fixdiscount.levelLimit
end


function repairShipDisVoApi:getAcTime()
	if self.endTime == nil or  base.serverTime > self.endTime then--初始或时间已过要重新计算时间 
	    local zeroTime=G_getWeeTs(base.serverTime)
		local date=G_getDate(base.serverTime)
	    
	    local theDay = date.wday - 1--这周的第一天（周一是第一天，周二是第二天，周日是第七天）
	    if theDay == 0 then
	    	theDay = 7
	    end

		local openWeekCfg = fixdiscount.openWeek
		local openTimeCfg = fixdiscount.openTime
		local len = SizeOfTable(openWeekCfg)
		local st = 0,0
		local et,etLast = 0,0
		local theMinDayCfg,theMinDayCfgIndex
		for di=1,len do
			local wdayCfg = openWeekCfg[di]--配置的 这周的第几天（周一是第一天，周二是第二天，周日是第七天）
			if wdayCfg == 0 then
				wdayCfg = 7
			end
			if theMinDayCfg == nil or (theMinDayCfg > wdayCfg) then
				theMinDayCfg = wdayCfg
				theMinDayCfgIndex = di
			end
		end

		for i=1,len do
			--这天的零点时间戳
			local wdayCfg = openWeekCfg[i]--配置的 这周的第几天（周一是第一天，周二是第二天，周日是第七天）
			if wdayCfg == 0 then
				wdayCfg = 7
			end

			local theZeroTime-- = zeroTime + (wdayCfg - theDay) * 86400--所配置当天的0点时间戳
			if i < theMinDayCfgIndex then
	            theZeroTime = zeroTime - (7 - wdayCfg + theDay) * 86400--所配置当天的0点时间戳
	        else
	        	theZeroTime = zeroTime + (wdayCfg - theDay) * 86400--所配置当天的0点时间戳
			end
	        -- print("~~~~~~~~~~~~~~theZeroTime: ",theDay, wdayCfg,theZeroTime)

			local st1 = theZeroTime + openTimeCfg[i][1] * 3600 
			local et1 = theZeroTime + openTimeCfg[i][2] * 3600

			-- print("~~~~~~~~st1 + et1: ", st1, et1)

	        if (et == 0 and base.serverTime < et1) or (et > 0 and st1 == et) then--第一次发现截止时间还需要继续判断最终截止时间
	            et = et1
	        end

	        if (st == 0) or (st1 ~= etLast and et > st1) then--初始以及在每次发现时间段不连续（上次结算时间跟这次的开始时间戳不相等）时重置开始时间
	        	st = st1
	        end

	        --记录上次结束时间，方便下一个回合时计算时间是否连续
	        etLast = et1
		end
		-- print("~~~~~~~~~~~the time: ", st,et)
		if st > 0 and et > 0 and st < et then
			-- print("在本周时间段内")
			self.startTime = st
			self.endTime = et
		else--计算下周开启时间
			-- print("本周时间段已过")
			et = 0
	        for i=1,len do
				--这天的零点时间戳
				local wdayCfg = openWeekCfg[i]--配置的 这周的第几天（周一是第一天，周二是第二天，周日是第七天）
				if wdayCfg == 0 then
					wdayCfg = 7
				end

				local theZeroTime
				if i < theMinDayCfgIndex then
		            theZeroTime = zeroTime - (7 - wdayCfg + theDay) * 86400--所配置当天的0点时间戳
		        else
		        	theZeroTime = zeroTime + (wdayCfg - theDay) * 86400--所配置当天的0点时间戳
				end

				-- print("~~~~~~~~~~~~~~theZeroTime（2）: ",zeroTime,theDay, wdayCfg,theZeroTime)

				local st1 = theZeroTime + openTimeCfg[i][1] * 3600 + 7 * 86400 
				local et1 = theZeroTime + openTimeCfg[i][2] * 3600 + 7 * 86400

				-- print("~~~~~~~~st1 + et1（2）: ", st1, et1)

				if (et == 0 and base.serverTime < et1) or (et > 0 and st1 == et) then--第一次发现截止时间还需要继续判断最终截止时间
		            et = et1
		        end

		        if (st == 0) or (st1 ~= etLast and et > st1) then--初始以及在每次发现时间段不连续（上次结算时间跟这次的开始时间戳不相等）时重置开始时间
		        	st = st1
		        end

		        --记录上次结束时间，方便下一个回合时计算时间是否连续
		        etLast = et1
			end
			self.startTime = st
			self.endTime = et
		end
	end
	local isOpen = false
	if base.serverTime > self.startTime and base.serverTime < self.endTime then
		isOpen = true
	end
    return self.startTime, self.endTime,isOpen
end

function repairShipDisVoApi:getTimeStr()
	local st,et = repairShipDisVoApi:getAcTime()
	if st and et then
		return activityVoApi:getActivityTimeStr(st,et)
	end
	return ""
end

--是否生效
function repairShipDisVoApi:checkShopEffect()
	local st,et,isOpen = repairShipDisVoApi:getAcTime()
	if(base.repairShipDis == 1 and isOpen == true and playerVoApi:getPlayerLevel() >= fixdiscount.levelLimit)then
	    return true
	end
	return false
end


function repairShipDisVoApi:showDialog(layerNum)
	local st,et,isOpen = repairShipDisVoApi:getAcTime()
	if(isOpen == true)then
		self:refreshRecentOpenTime()
		require "luascript/script/game/scene/gamedialog/repairShipDis/repairShipDisDialog"
		local td=repairShipDisDialog:new()
		local tbArr={}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("repairShipDis_title"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		return td
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("repairShipDis_openTime"),30)
		do return end
	end
end

function repairShipDisVoApi:refreshRecentOpenTime()
	local zeroTime=G_getWeeTs(base.serverTime)
	local date=G_getDate(base.serverTime)
    self.recentOpenTime=base.serverTime
	local dataKey="repairShipDis@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setIntegerForKey(dataKey,self.recentOpenTime)

	local vo = dailyActivityVoApi:getActivityVo("repairShipDis")
	if vo then
		dailyActivityVoApi:updateShowState(vo)
	end
end

--检测在当前活动时间段内是否打开过界面, 用于显示new图标和转圈
--return: true or false
function repairShipDisVoApi:checkNoticed()
	local st,et,isOpen = repairShipDisVoApi:getAcTime()
	if(isOpen==false)then
		return true
	end
	if(self.recentOpenTime==nil)then
		local dataKey="repairShipDis@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		self.recentOpenTime=CCUserDefault:sharedUserDefault():getIntegerForKey(dataKey)
	end
	if self.recentOpenTime > st and self.recentOpenTime < et then
		return true
	end
	return false
end


function repairShipDisVoApi:clear()
	self.startTime = nil
	self.endTime = nil
	self.recentOpenTime = nil
end
