acNewYearsEveVoApi={
	tankState = {ALIVE = 1,REVIVING = 2},
	needRefresh = false,
	killType = {CUSTOM = 1,SPECIAL = 2},
	rankList = {{},{}},
	dataOverTime = 60,
	lastSyncTime = 0,
	spaceTime = 0,
	name="newyeareva",
}

function acNewYearsEveVoApi:getAcVo()
	if self.vo == nil then
		self.vo = activityVoApi:getActivityVo("newyeareva")
	end
	return self.vo
end

function acNewYearsEveVoApi:updateData(data)
	local acVo = self:getAcVo()
	if acVo then
		acVo:updateSpecialData(data)
	end
end

function acNewYearsEveVoApi:clearAll()
	self.needRefresh = false
	self.rankList = {{},{}}
	self.dataOverTime = 60
	self.lastSyncTime = 0
	self.spaceTime = 0
	self.vo = nil
end

function acNewYearsEveVoApi:canReward()
	return  false
end

function acNewYearsEveVoApi:getTimeStr()
	local vo = self:getAcVo()
	local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	return timeStr
end

--获取剩余免费带部队攻击坦克夕的次数
function acNewYearsEveVoApi:getFreeAttackCount()
	local freeCount = 0
	local vo = self:getAcVo()
	if vo then
		freeCount = vo.freeAttackNum - vo.attackedCount
		if tonumber(freeCount) < 0 then
			freeCount = 0
		end
	end
	return freeCount
end

function acNewYearsEveVoApi:judgeAttackEnable()
	local isEnable = false
	local attackCost = 0
	local vo = self:getAcVo()
	if vo and vo.freeAttackNum then
		local freeCount = vo.freeAttackNum
		local attackedCount = vo.attackedCount
		local buyAttackNum = SizeOfTable(vo.buyCost)
		if attackedCount - freeCount < buyAttackNum then
			isEnable = true
		else
			isEnable = false
		end
		if isEnable == true then
			if attackedCount < freeCount then
				attackCost = 0
			elseif vo.buyCost then
				attackCost = vo.buyCost[attackedCount + 1 - freeCount]
			elseif vo.buyCost == nil then
				isEnable = false
			end
		end
	end
	return isEnable,attackCost
end

function acNewYearsEveVoApi:isGemsEnough(cost)
	local isEnough = false
	if playerVoApi then
		local curGems = playerVoApi:getGems()
		if curGems >= tonumber(cost) then
			isEnough = true
		end
	end
	return isEnough
end

--获取礼炮攻击的剩余次数和总次数
function acNewYearsEveVoApi:getSaluteAttackNum()
	local attackedCount = 0
	local totalNum = 0
	local vo = self:getAcVo()
	if vo then
		if vo.saluteLimit then
			local vip = playerVoApi:getVipLevel()
			local vipLimit = SizeOfTable(vo.saluteLimit) - 1
			if tonumber(vip) >= vipLimit then
				vip = vipLimit
			end

			totalNum = vo.saluteLimit[vip + 1]
			attackedCount = vo.saluteAttackedCount
			if attackedCount == nil then
				attackedCount = 0
			end
		end
	end

	return attackedCount,totalNum
end

function acNewYearsEveVoApi:isVipReachTop()
	local vo = self:getAcVo()
	if vo then
		local vip = playerVoApi:getVipLevel()
		local vipLimit = SizeOfTable(vo.saluteLimit) - 1
		if tonumber(vip) >= vipLimit then
			return true
		end
	end
	return false
end

--获取除夕活动的爆竹攻击，爆竹连击，礼包攻击花费的金币数
function acNewYearsEveVoApi:getAttackCostNum()
	local crackerCost = 0
	local crackerMultiCost = 0
	local saluteCost = 0
	local vo = self:getAcVo()
	if vo then
		if vo.cost[1] then
			crackerCost = vo.cost[1]
		end
		if vo.cost[2] then
			crackerMultiCost = vo.cost[2]
		end
		if vo.cost[3] then
			saluteCost = vo.cost[3]
		end		
	end

	return crackerCost,crackerMultiCost,saluteCost
end

--获取玩家对夕当前最高的伤害值
function acNewYearsEveVoApi:getMyBestDamage()
	local bestDamage = 0
	local vo = self:getAcVo()
	if vo then
		bestDamage = vo.bestDamage
	end
	return bestDamage
end

function acNewYearsEveVoApi:getHpPercent()
	local percent = 100
	local hpIndex = 6
	local vo = self:getAcVo()
	if vo then
		if tonumber(vo.attckedHp) > tonumber(vo.maxHp) then
			curHp = 0
			vo.attckedHp = vo.maxHp
		else
			curHp = tonumber(vo.maxHp) - tonumber(vo.attckedHp)
		end
		maxHp = tonumber(vo.maxHp)
		local perHp = maxHp/6

		if  vo.attckedHp>=maxHp then
			percent = 0
		else
			percent = (perHp - vo.attckedHp%perHp)/perHp*100
		end

		hpIndex = 6 - math.floor(vo.attckedHp/perHp)

		-- print("attckedHp =========== ",vo.attckedHp)
		-- print("curHp ============ ",curHp)
		-- print("maxHp ============ ",maxHp)
		-- print("percent ============= ",percent)
	end
	return percent,hpIndex
end

function acNewYearsEveVoApi:hasAttacked()
	local vo = self:getAcVo()
	if vo then
		if vo.saluteAttackedCount == nil then
			return false
		elseif vo.bestDamage <= 0 then
			return false
		end
	end
	return true
end

function acNewYearsEveVoApi:getRemainReviveTime()
	local remainTime = 12*3600
	local vo = self:getAcVo()
	if vo then
		remainTime = vo.totalReviveTime - (base.serverTime - vo.lastKillTime) 
	end
	return remainTime
end

function acNewYearsEveVoApi:checkTankState()
	local state = self.tankState.ALIVE
	local remainTime = 0
	local vo = self:getAcVo()
	if vo then
		remainTime = vo.totalReviveTime - (base.serverTime - vo.lastKillTime)

		if remainTime < 0 then
			remainTime = 0
		end
		-- print("state ======= ",state)
		if vo.attckedHp < vo.maxHp then
			state = self.tankState.ALIVE
		else
			state = self.tankState.REVIVING
		end
	end
	-- print("state ======= ",state)
	-- print("remainTime ======= ",remainTime)
	return state,remainTime
end

function acNewYearsEveVoApi:setTankDamage(damage)
	local vo = self:getAcVo()
	if vo then
		vo.attckedHp = damage
	end
end

function acNewYearsEveVoApi:getTankHp()
	local curHp = 0
	local vo = self:getAcVo()
	if vo then
		curHp = vo.maxHp - vo.attckedHp
	end
	return curHp
end

function acNewYearsEveVoApi:setBossOldHp(hp)
	local vo = self:getAcVo()
	if vo then
		vo.oldHp = vo.oldHp - hp
	end
end


function acNewYearsEveVoApi:getBossOldHp()
	local vo = self:getAcVo()
	if vo then
		return vo.oldHp
	end
	return 0
end

function acNewYearsEveVoApi:getMaxHp()
	local vo = self:getAcVo()
	if vo then
		return vo.maxHp
	end
	return 0
end

function acNewYearsEveVoApi:getTankPaotouCfg()
	local vo = self:getAcVo()
	if vo then
		return vo.paotou
	end
end

function acNewYearsEveVoApi:getNoSubLifeBossPaotou(btdata,mm)--预先判断损失的炮口
  local vo = self:getAcVo()
  local subHp = 0
  for i=1,mm do
  		local curDate = btdata[i]
	    local dataTb=Split(curDate,"-")
	    subHp = subHp + tonumber(dataTb[1])
  end

  local newHp = vo.oldHp-subHp
  local maxHp = self:getMaxHp()
  local tankTb = {}
  if newHp <=0 then
    return tankTb
  end
  for i=1,6 do
    if newHp>maxHp/6*(i-1) then
      tankTb[vo.paotou[6-i+1]]=1
    end
  end

   return tankTb
end

function acNewYearsEveVoApi:getBossPaotou()
	local tankTb = {}
	local vo = self:getAcVo()
	if vo then
  		if vo.oldHp <=0 then
    		return tankTb
 		end
  		for i=1,6 do
    		if vo.oldHp>vo.maxHp/6*(i-1) then
      			tankTb[vo.paotou[6-i+1]]=1
    		end
  		end
	end
   	return tankTb
end

function acNewYearsEveVoApi:getDestoryPaotouByHP(bossHP,oldHP)
    local maxHp = self:getMaxHp()
    local oldTankHP = oldHP
    local bossHp = bossHP
    local paotouCfg = self:getTankPaotouCfg()
    
    local oldPaotou = {}
    if oldTankHP <=0 then
        oldPaotou = {}
    end
    for i=1,6 do
        if oldTankHP>maxHp/6*(i-1) then
            oldPaotou[paotouCfg[6-i+1]]=1
        end
    end

    local destoryPaotou = {}
    local tankTb = {}
    for i=1,6 do
        if bossHp>maxHp/6*(i-1) then
            tankTb[paotouCfg[6-i+1]]=1
        end
    end

    for k,v in pairs(oldPaotou) do
        if v and tankTb[k]==nil then
            table.insert(destoryPaotou,k)
        end
    end
    return destoryPaotou
end

function acNewYearsEveVoApi:getLastAttackTime()
	local time
	local vo = self:getAcVo()
	if vo then
		time = vo.lastAttackTime
	end
	return time
end

function acNewYearsEveVoApi:resetAttackNum()
	local vo = self:getAcVo()
	if vo then
		vo:resetAcData()
	end
end

function acNewYearsEveVoApi:getCustomRewards()
	local vo = self:getAcVo()
	if vo then
		return vo.customRewards.r
	end
	return nil
end

function acNewYearsEveVoApi:getSpecialRewards()
	local vo = self:getAcVo()
	if vo then
		return vo.specialRewards.r
	end
	return nil
end

--获取年兽的等级
function acNewYearsEveVoApi:getTankLv()
	local vo = self:getAcVo()
	if vo then
		return vo.evaLevel
	end
	return bossCfg.startLevel
end

function acNewYearsEveVoApi:getRankCount()
	local rankCount = 0
	local vo = self:getAcVo()
	if vo then
		rankCount = vo.rankCount
	end
	return rankCount
end

function acNewYearsEveVoApi:getTroopsData()
	local tanks={{},{},{},{},{},{}}
	local hero={0,0,0,0,0,0}
	local emblemId=nil
	local planePos=nil
	local equipSkillStr=nil
	local aiTb={}
	local airShipId=nil
	local dataKey="acNewYearsEveTroops@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        local troopsDataTab=G_Json.decode(localData)
        if troopsDataTab and type(troopsDataTab)=="table" and troopsDataTab.tanks then
        	tanks=troopsDataTab.tanks
        	if troopsDataTab.hero then
        		hero=troopsDataTab.hero
        	end
        	print("troopsDataTab.emblemId",troopsDataTab.emblemId)
        	if troopsDataTab.emblemId then
        		emblemId=troopsDataTab.emblemId
        	end
        	if troopsDataTab.plane then
        		planePos=troopsDataTab.plane
        	end 
        	if troopsDataTab.sequipSkill then
        		equipSkillStr=troopsDataTab.sequipSkill
        	end
        	if troopsDataTab.aiTb then
        		aiTb=troopsDataTab.aiTb
        	end
        	if troopsDataTab.airship then
        		airShipId=troopsDataTab.airship
        	end
        end
    end
    return tanks,hero,emblemId,planePos,equipSkillStr,aiTb,airShipId
end
function acNewYearsEveVoApi:setTroopsData(troopsData)
	if troopsData then
		local localData=G_Json.encode(troopsData)
		print("localData",localData)
		local dataKey="acNewYearsEveTroops@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
		CCUserDefault:sharedUserDefault():flush()
	end
end
function acNewYearsEveVoApi:setNewYearBossFleet(tanks,hero,troopsType,emblemId,planePos,sequipSkill,aiTb,airShipId)
	if tanks then
        for k,v in pairs(tanks) do
            if v and v[1] and v[2] and tonumber(v[2]) then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopsType,k,tid,tonumber(v[2]))
            else
                tankVoApi:deleteTanksTbByType(troopsType,k)
            end
        end
    end
    if hero then
        heroVoApi:setNewYearBossHeroList(hero)
    end
    print("troopsType,emblemId",troopsType,emblemId)
    if emblemId then
    	superEquipVoApi:setBattleEquip(troopsType,emblemId)
	end
	if planePos then
    	planeVoApi:setBattleEquip(troopsType,planePos)
	end
	if sequipSkill then
		redEquipVoApi:setBattleEquipSkill(troopsType,sequipSkill)
	end
	if aiTb then
		AITroopsFleetVoApi:setAITroopsByType(troopsType,aiTb)
	end
	if airShipId then
		warAirShipTroopsVoApi:setAirShipId(troopsType, airShipId)
	end
end

function acNewYearsEveVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNewYearsEveVoApi:pushMessage(params)
	--print("......params.damage",params.damage)
	self:setTankDamage(params.damage)
	eventDispatcher:dispatchEvent("newyeareva.damageChanged",nil)
	print("newyeareva.damageChanged")
end

function acNewYearsEveVoApi:checkNoTroops()
  local isEableAttack=true
  local num=0;
  for k,v in pairs(self:getTroopsData()) do
      if SizeOfTable(v)==0 then
          num=num+1;
      end
  end
  if num==6 or SizeOfTable(self:getTroopsData())==0 then
      isEableAttack=false
  end
  return isEableAttack
end

function acNewYearsEveVoApi:checkPaoTouLive(index)
	local paotou = self:getBossPaotou()
	for k,v in pairs(paotou) do
		if k == index and v and v==1 then
			return true
		end
	end
	return false
end

function acNewYearsEveVoApi:composeRewards(killTypeTb)
	local cPaotouRewards = {}--普通炮头奖励
	local sPaotuRewards = {}--特殊炮头奖励（击杀奖励）
	local cPaotouNum = 0
	local sPaotouNum = 0
	for k,v in pairs(killTypeTb) do
		if v == self.killType.CUSTOM then
			cPaotouNum = cPaotouNum + 1
		elseif v == self.killType.SPECIAL then
			sPaotouNum = sPaotouNum + 1
		end
	end
	if cPaotouNum > 0 then
		cPaotouRewards = self:getCustomRewards()
		cPaotouRewards = FormatItem(cPaotouRewards,nil,true)
		for k,v in pairs(cPaotouRewards) do
			if v.num then
				v.num = v.num*cPaotouNum
			end
		end
	end
	if sPaotouNum > 0 then
		sPaotuRewards = self:getSpecialRewards()
		sPaotuRewards = FormatItem(sPaotuRewards,nil,true)
		for k,v in pairs(sPaotuRewards) do
			if v.num then
				v.num = v.num*sPaotouNum
			end
		end
	end
	return cPaotouRewards,sPaotuRewards
end

function acNewYearsEveVoApi:activeNewyeareva(action,method,callback)
	if action=="ranklist" then
		local function listCallback(fn,data)
			local ret,sData=base:checkServerData(data)
	        if ret==true then
	            if sData and sData.data and sData.data.ranklist then
	            	local rank=sData.data.ranklist
	            	self:setRankList(method,rank)
	                if callback then
	                	callback()
	                end
	            end
	        end
	    end
		socketHelper:activeNewyeareva(action,method,nil,listCallback)
	elseif action=="rankreward" then
		local canReward,status,rank=self:canRankReward(method)
		if canReward==true and rank and rank>0 then
			local function rewardCallback(fn,data)
				local ret,sData=base:checkServerData(data)
		        if ret==true then
		            if sData and sData.data and sData.data.newyeareva then
		            	self:updateData(sData.data.newyeareva)
		            end
		            if sData and sData.data and sData.data.reward then
		            	local reward=sData.data.reward
		            	local award=FormatItem(sData.data.reward) or {}
						for k,v in pairs(award) do
							G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
						end
						G_showRewardTip(award)
		            end
		            if callback then
	                	callback()
	                end
		        end
		    end
			socketHelper:activeNewyeareva(action,method,rank,rewardCallback)
		end
	end
end

function acNewYearsEveVoApi:getRankList(type)
	if type and self.rankList and self.rankList[type] then
		return self.rankList[type]
	else
		return {}
	end
end
function acNewYearsEveVoApi:setRankList(type,rank)
	if type and rank then
		if self.rankList==nil then
			self.rankList={}
		end
		self.rankList[type]=rank
		-- local function sortFunc(a,b)
		-- 	if a and b and a[3] and b[3] then
		-- 		return a[3]>b[3]
		-- 	end
		-- end
		-- table.sort(self.rankList[type],sortFunc)
	end
end

function acNewYearsEveVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 是否是领奖时间
function acNewYearsEveVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end


function acNewYearsEveVoApi:canRankReward(type)
	if self and self:acIsStop()==true then
		local rankList=self:getRankList(type)
		if rankList and SizeOfTable(rankList)>0 then
			for k,v in pairs(rankList) do
				if v and v[1] and tonumber(v[1])==playerVoApi:getUid() then
					local vo = self:getAcVo()
					if vo and vo.hasRewardTb then
						for m,n in pairs(vo.hasRewardTb) do
							if n and n==type then
								return false,2
							end
						end
					end
					return true,0,k
				end
			end
		end
	end
	return false,1
end

function acNewYearsEveVoApi:isCanJoinActivity()
	local curLevel = playerVoApi:getPlayerLevel()
	if tonumber(curLevel) >= 30 then
		return true,30
	end
	return false,30
end

--获取击败夕后的全服奖励
function acNewYearsEveVoApi:getAllServerRewards()
	local killrewards = {}
	local vo = self:getAcVo()
	if vo then
		killrewards = vo.killreward
	end
	return killrewards
end

function acNewYearsEveVoApi:getTimeStr()
	local str = ""
	local vo=self:getAcVo()
	if vo then
		local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt-86400)
		str=getlocal("activity_timeLabel")..":"..timeStr
	end

	return str
end

function acNewYearsEveVoApi:getRewardTimeStr()
	local str = ""
	local vo = self:getAcVo()
	if vo then
		local rewardTimeStr = activityVoApi:getActivityRewardTimeStr(vo.acEt-86400,60,86400)
		str = getlocal("recRewardTime")..":"..rewardTimeStr
	end
	return str
end

function acNewYearsEveVoApi:sendDamageNote(damage)
	local version = self:getAcVo().version
    local vStr="_v2"
    if version and version==1 then
        vStr=""
    end
	message={key="activity_newyearseve_note1"..vStr,param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),FormatNumber(damage)}}
    chatVoApi:sendSystemMessage(message)
end

-- function acNewYearsEveVoApi:sendReviveNote()
-- 	message={key="activity_newyearseve_note2",param={}}
--     chatVoApi:sendSystemMessage(message)
-- end

function acNewYearsEveVoApi:composeRewardPool()
	local version = self:getAcVo().version
    local vStr="_v2"
    if version and version==1 then
        vStr=""
    end
	local crackerRewards,saluteRewards,paotouRewards,killRewards = self:getRewardPool()
	local allRewardContent = {}
  	if SizeOfTable(crackerRewards) > 0 then
    	table.insert(allRewardContent,getlocal("activity_newyearseve_prompt13"..vStr))
	    for k,v in pairs(crackerRewards) do
          table.insert(allRewardContent,v)
        end
    end
  	if SizeOfTable(saluteRewards) > 0 then
    	table.insert(allRewardContent,getlocal("activity_newyearseve_prompt14"..vStr))
	    for k,v in pairs(saluteRewards) do
          table.insert(allRewardContent,v)
        end
    end
  	if SizeOfTable(paotouRewards) > 0 then
    	table.insert(allRewardContent,getlocal("activity_newyearseve_prompt15"))
	    for k,v in pairs(paotouRewards) do
          table.insert(allRewardContent,v)
        end
    end
  	if SizeOfTable(killRewards) > 0 then
    	table.insert(allRewardContent,getlocal("activity_newyearseve_prompt16"..vStr))
	    for k,v in pairs(killRewards) do
          table.insert(allRewardContent,v)
        end
    end

    return allRewardContent
end

function acNewYearsEveVoApi:getRewardPool()
	local pool1 = {}
	local pool2 = {}
	local pool3 = {}
	local pool4 = {}
	local vo = self:getAcVo()
	if vo then
		if vo.rewardPool.pool1 then
			for k,v in pairs(vo.rewardPool.pool1) do
				local reward = FormatItem(v,nil,true)
				for k,item in pairs(reward) do
					table.insert(pool1,item)
				end
			end
		end
		if vo.rewardPool.pool3 then
			for k,v in pairs(vo.rewardPool.pool3) do
				local reward = FormatItem(v,nil,true)
				for k,item in pairs(reward) do
					table.insert(pool2,item)
				end
			end
		end
		pool3 = self:getCustomRewards()
		pool3 = FormatItem(pool3,nil,true)

		pool4 = self:getSpecialRewards()
		pool4 = FormatItem(pool4,nil,true)
	end
	return pool1,pool2,pool3,pool4
end

function acNewYearsEveVoApi:getBattleRewards(damage,baseRewards,killTypeTb,data)
    local baseRewardList = {}  
    local cpaotouRewards = {}
    local spaotouRewards = {}
    if baseRewards then
    	baseRewardList = FormatItem(baseRewards,nil,true)
    	-- G_dayin(baseRewardList)
    end
    if killTypeTb then
        cpaotouRewards,spaotouRewards = acNewYearsEveVoApi:composeRewards(killTypeTb)
    end
    local rewardsViewContent = {}
    local rewardList = {}
    local version = self:getAcVo().version
    local vStr="_v2"
    if version and version==1 then
        vStr=""
    end

    if data then
    	local addReward=nil
	    if base.harmonyversion==1 and data.newyeareva and data.newyeareva.hReward then
	        local rd=FormatItem(data.newyeareva.hReward[1])[1]
	        addReward=rd
	        addReward.index=999
	        -- G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
	    end

	    if baseRewardList and addReward~=nil then
	        table.insert(baseRewardList,addReward)
	        local function sortFunc(a,b)
	            return a.index>b.index
	        end
	        table.sort(baseRewardList,sortFunc)
	    end
    end

    if SizeOfTable(baseRewardList) > 0 then
	    table.insert(rewardsViewContent,getlocal("activity_newyearseve_prompt7"..vStr,{FormatNumber(damage)}))
    	for k,v in pairs(baseRewardList) do
      		table.insert(rewardsViewContent,v)
      		table.insert(rewardList,v)
    	end
	end

    if SizeOfTable(cpaotouRewards) > 0 then
        table.insert(rewardsViewContent,getlocal("activity_newyearseve_prompt10"))
        for k,v in pairs(cpaotouRewards) do
          table.insert(rewardsViewContent,v)
          table.insert(rewardList,v)
        end
    end

    if SizeOfTable(spaotouRewards) > 0 then
        table.insert(rewardsViewContent,getlocal("activity_newyearseve_prompt11"..vStr))
        for k,v in pairs(spaotouRewards) do
          table.insert(rewardsViewContent,v)
          table.insert(rewardList,v)
        end
    end

    return rewardsViewContent,rewardList
end

function acNewYearsEveVoApi:tick()
	if self:acIsStop() == false then
		if base.serverTime-self.lastSyncTime>=self.dataOverTime then
	        local function infoCallback(fn,data)
	            local ret,sData=base:checkServerData(data)
	            if ret==true then
	                if sData and sData.data then
	                    acNewYearsEveVoApi:updateData(sData.data)
	                    self.lastSyncTime = base.serverTime
	                end
	                if self:getHpPercent()<=0 then
	                	self.dataOverTime = self:getRemainReviveTime()
	                	self.spaceTime = self.dataOverTime
	                else
	                	self.dataOverTime = 60
	                end
	            end
	        end
	        socketHelper:getNewYearEvaInfo(infoCallback,false)
		end

		-- print("self.spaceTime ======= ",self.spaceTime)
		if self.spaceTime > 10 then
			self.spaceTime = self.spaceTime - 10
			if self.spaceTime <= 0 then
				--发送复活公告
				-- print("发送复活年兽公告")
				local version = self:getAcVo().version
			    local vStr="_v2"
			    if version and version==1 then
			        vStr=""
			    end
	         	local params={subType=4,contentType=3,message={key="activity_newyearseve_note2"..vStr,param={}},ts=base.serverTime}
				chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
				self.spaceTime = 0
			end
		end
	end
end

function acNewYearsEveVoApi:getReviveHour()
	local time = 6
	local vo = self:getAcVo()
	if vo then
		time = math.floor(vo.totalReviveTime/3600)
	end

	return time
end

function acNewYearsEveVoApi:isSameToGunNum(btdata,curIdx,beAttkPos)
	local GunNums = SizeOfTable(self:getBossPaotou())
	local addHurt = 0
	local isDie = 1
	local maxHp = self:getMaxHp()
  	local bossHp = self:getBossOldHp()
  	local tankTb = {}
  	local isSame = true
  	local nextAttPos = 0
  	local curGunNum = 0
  	local paotouCfg = self:getTankPaotouCfg()
  	for i=1,curIdx do
  		if btdata==nil or  btdata[i]==nil then
  			return isSame,0
  		end
		local willHurtTb = Split(btdata[i],"-")
		addHurt =addHurt+willHurtTb[1]
		if willHurtTb[2] ==0 then
			isDie =willHurtTb[2]
		end
	end
  	for i=1,6 do
    	if bossHp-addHurt>maxHp/6*(i-1) then
      	tankTb[paotouCfg[6-i+1]]=1
    	end
  	end
  	for k,v in pairs(paotouCfg) do
  		if v ==beAttkPos then
  			curGunNum =k
  		end
  	end
  	if SizeOfTable(tankTb) ~=GunNums and tankTb[paotouCfg[curGunNum]] ==nil then
  		isSame =false
  		for i=1,6 do
  			if beAttkPos ==paotouCfg[i]  then
  				if i+1>6 then
  					nextAttPos =paotouCfg[i-1]
  				else
  					nextAttPos =paotouCfg[i+1]
  				end
  			end
  		end
  	end
	return isSame ,isDie,nextAttPos
end

function acNewYearsEveVoApi:getBossLv()
	local vo = self:getAcVo()
	return vo.evaLevel
end
