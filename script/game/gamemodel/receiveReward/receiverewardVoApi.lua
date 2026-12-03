-- 总部补给上下午的两个整合在一起
receiverewardVoApi={
    noonFlag = 0,
	nightFlag = 0,
    require "luascript/script/config/gameconfig/energyNoonCfg",
    require "luascript/script/config/gameconfig/energyNightCfg"
}

-- 1上午 2 下午
function receiverewardVoApi:getFlag(type)
    local flag
    if type == 1 then
        flag = self.noonFlag
    else
        flag = self.nightFlag
    end
	return flag
end

-- 奖励实际领取过了没（后端状态）
function receiverewardVoApi:setFlag(type, flag)
    if type == 1 then
        self.noonFlag = flag
    else
        self.nightFlag = flag
    end
end

function receiverewardVoApi:getTimeStr()
	local time1 = string.format("%02d:%02d",getEnergyNoonCfg.opentime[1][1],getEnergyNoonCfg.opentime[1][2])
	local time2 = string.format("%02d:%02d",getEnergyNoonCfg.opentime[2][1],getEnergyNoonCfg.opentime[2][2])
	local timeStr1 = string.format("%s~%s",time1,time2)

	local time3 = string.format("%02d:%02d",getEnergyNightCfg.opentime[1][1],getEnergyNightCfg.opentime[1][2])
	local time4 = string.format("%02d:%02d",getEnergyNightCfg.opentime[2][1],getEnergyNightCfg.opentime[2][2])
	local timeStr2 = string.format("%s~%s",time3,time4)


	return timeStr1.."  "..timeStr2
end

function receiverewardVoApi:clear()
	self.noonFlag = 0
	self.nightFlag = 0
end

function receiverewardVoApi:checkShopOpen()
	-- 1 没到时间  false 过了最晚领奖时间   2 至少有一个已经开了 3 两个都没开始
	local flag

	if self:checkNoonShopOpen() == 2 or self:checkNightShopOpen() == 2 then
		flag = 2
	elseif self:checkNoonShopOpen() == 1 then -- 没到第一次领奖的开始时间
		flag = 1
	elseif self:checkNightShopOpen() == 1 then -- 没到第二次领奖的开始时间
		flag = 4
	elseif self:checkNightShopOpen() == false then -- 过了最晚的领奖时间
		flag = 5
	else
		flag = 3
	end
	return flag
end

-- 中午的领奖时间短
function receiverewardVoApi:getNoonStage()
	local openTime = getEnergyNoonCfg.opentime[1][1]*60*60+getEnergyNoonCfg.opentime[1][2]*60
	local endTime = getEnergyNoonCfg.opentime[2][1]*60*60+getEnergyNoonCfg.opentime[2][2]*60
	return openTime, endTime
end

-- 中午的开了没
function receiverewardVoApi:checkNoonShopOpen()
	local openTime,endTime = self:getNoonStage()
	if self:getNowTime()-(G_getWeeTs(self:getNowTime())+openTime)<0 then
		return 1
	elseif self:getNowTime()-(G_getWeeTs(self:getNowTime())+endTime)>0 then
		return false
	else
		return 2
	end
end

-- 下午的领奖时间短
function receiverewardVoApi:getNightStage()
	local openTime = getEnergyNightCfg.opentime[1][1]*60*60+getEnergyNightCfg.opentime[1][2]*60
	local endTime = getEnergyNightCfg.opentime[2][1]*60*60+getEnergyNightCfg.opentime[2][2]*60
	return openTime, endTime
end

-- 晚上的开了没
function receiverewardVoApi:checkNightShopOpen()
	local openTime, endTime = self:getNightStage()
	if self:getNowTime()-(G_getWeeTs(self:getNowTime())+openTime)<0 then
		return 1
	elseif self:getNowTime()-(G_getWeeTs(self:getNowTime())+endTime)>0 then
		return false
	else
		return 2
	end
end

-- 当前时间
function receiverewardVoApi:getNowTime()
	return base.meirilingjiangTime
end

-- todo
function receiverewardVoApi:showShop(layerNum, callFunc)
	local openTime1,endTime1 = self:getNoonStage()
	local openTime2, endTime2 = self:getNightStage()

	local rewardType
	local getFlag
	local jiangli

	if self:getNowTime() - (G_getWeeTs(self:getNowTime())+endTime1) < 0  then
		rewardType = 1
	else
		rewardType = 2
	end
 
	if rewardType == 1 then
		jiangli = FormatItem(getEnergyNoonCfg.reward)
	elseif rewardType == 2 then
		jiangli = FormatItem(getEnergyNightCfg.reward)
	end
	if rewardType then
		getFlag = self:getFlag(rewardType)
	end

	if self:checkShopOpen()==2 then
		if playerVoApi:getEnergy() >= 200 then -- 能量点到上限
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("energy_freeToLimit"),28)
		    do return end
		end

		local function callBack(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then 
                if sData.data==nil then 
                  return
                end

				G_addPlayerAward(jiangli[1].type,jiangli[1].key,jiangli[1].id,jiangli[1].num,false,true)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28,nil,nil,nil,jiangli)
				if callFunc then
					callFunc()
				end
			end
		end

		-- 1 中午的 2 晚上的
		if getFlag == 1 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage10007"),28)
		elseif rewardType ~= nil and getFlag==0 then
			socketHelper:activityGetenergy(rewardType,callBack)
			self:setFlag(rewardType, 1)
		end
	elseif self:checkShopOpen()==3 then -- 没有能领的奖励
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_nostart"),28)
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_nostart"),28)
		
		local str = jiangli[1].name
		str = string.format("%sx%d",str,jiangli[1].num)
		local dialog = smallDialog:showInfo("PanelPopup.png",CCSizeMake(500,200),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,25,{{"energyIcon.png",str}},CCSizeMake(450,160))
		sceneGame:addChild(dialog,layerNum)

	end
end