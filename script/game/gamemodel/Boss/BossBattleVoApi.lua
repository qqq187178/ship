BossBattleVoApi={
flag=nil,
rankList={},
bossKiller=nil,
refreshData=nil,
bookAutoAttack=false,
vo={},
require "luascript/script/config/gameconfig/bossCfg",
}

function BossBattleVoApi:getAcVo()
    return self.vo
end

function BossBattleVoApi:onRefreshData(data)
  	self.dataNeedRefresh=false
  	BossBattleVo:updateData(data)

  	-- 预定自动攻击
  	if data.book then
  		self.bookAutoAttack = tonumber(data.book)==1 and true or false
  	end
end

function BossBattleVoApi:getBossMaxHp()
	if BossBattleVo.bossMaxHp then
		return tonumber(BossBattleVo.bossMaxHp)
	end
	return 0
end

function BossBattleVoApi:getBossAllDamage()
	if BossBattleVo.bossDamage then
		return tonumber(BossBattleVo.bossDamage)
	end
	return 0
end
function BossBattleVoApi:setBossAllDamage(damage)
	if BossBattleVo.bossDamage ==nil then
		BossBattleVo.bossDamage=0
	end

	BossBattleVo.bossDamage = damage
end

function BossBattleVoApi:getBossLv()
	if BossBattleVo.bossLv then
		return tonumber(BossBattleVo.bossLv)
	end
	return bossCfg.startLevel
end

function BossBattleVoApi:getBossGround()
	if BossBattleVo.bossGround then
		return tonumber(BossBattleVo.bossGround)
	end
	return 1
end

function BossBattleVoApi:getBossNowHp()
	local maxHp = self:getBossMaxHp()
	local damage = self:getBossAllDamage()
	if maxHp >= damage then
		return tonumber(maxHp-damage)
	end
	return 0
end

function BossBattleVoApi:getMyselfPoint()
	if BossBattleVo.point then
		if BossBattleVo.point >= self:getBossMaxHp() then
			BossBattleVo.point = self:getBossMaxHp()
		end
		return tonumber(BossBattleVo.point)
	end
	return 0
end

function BossBattleVoApi:getAttackSelf()
	if BossBattleVo.attackSelf then
		return BossBattleVo.attackSelf
	end
	return 0
end

function BossBattleVoApi:setAttackSelf(attack)
	BossBattleVo.attackSelf = attack

end

function BossBattleVoApi:getAttackTime()
	if BossBattleVo.attack_at then
		return BossBattleVo.attack_at
	end
	return -1
end
function BossBattleVoApi:getRewardTime()
	if BossBattleVo.rewardTime then
		return BossBattleVo.rewardTime
	end
	return -1
end

function BossBattleVoApi:hadRankReward()
	if G_isToday(self:getRewardTime()) == true then
		return true
	end
	return false
end
function BossBattleVoApi:canRankReward()
	if G_isToday(self:getAttackTime())==true and self:getMyselfPoint()>0 then
		return true
	end
	return false
end
function BossBattleVoApi:getRankNum()
	return 10
end

function BossBattleVoApi:setHadBuyBuff(buff)
	BossBattleVo.buffInfo = buff
end
function BossBattleVoApi:getBattlefieldUser()
	local buffTb = {b1=0,b2=0,b3=0,b4=0}
	if BossBattleVo.buffInfo then
		for i=1,10 do
			if BossBattleVo.buffInfo["b"..i] ==nil then
				buffTb["b"..i]=0
			else
				buffTb["b"..i]=BossBattleVo.buffInfo["b"..i]
			end
		end
		return buffTb
	end
	return buffTb
end


function BossBattleVoApi:getBossOpenTime()
	local openTimeCfg = bossCfg.opentime
	local startTime = openTimeCfg[1][1]*3600 + openTimeCfg[1][2]*60
	local endTime = openTimeCfg[2][1]*3600 + openTimeCfg[2][2]*60
    local vo =dailyActivityVoApi:getActivityVo("boss")
    if vo then
        if vo.st and vo.et then
            startTime = vo.st-G_getWeeTs(vo.st)
            endTime = vo.et-G_getWeeTs(vo.et)
        end
    end


	return startTime,endTime
end

function BossBattleVoApi:getBossState()
	local dayTime=base.serverTime-G_getWeeTs(base.serverTime)
	local startTime,endTime = self:getBossOpenTime()
	local state,time
	if dayTime<(startTime-bossCfg.inTime) then
		state =1
		time = (startTime-bossCfg.inTime)-dayTime
	elseif dayTime<startTime then
		state=2
		time = startTime-dayTime
	elseif dayTime<=endTime then
		if self:getBossNowHp()>0 then
			state = 3
			time=endTime-dayTime
		else
			state=4
			time = (startTime+24*60*60)-dayTime
		end
	elseif dayTime>endTime then
		state=5
		time = (startTime+24*60*60)-dayTime
	end
	return state,time
end
function BossBattleVoApi:setRankList(list,killer)
	self.rankList=list
	self.bossKiller=killer
end
function BossBattleVoApi:getRankList()
	if self.rankList then
		return self.rankList 
	end
	return {}
end

function BossBattleVoApi:getBossKiller()
	if self.bossKiller then
		return self.bossKiller
	end
	return nil
end

function BossBattleVoApi:getMyRank()
	if self.rankList then
		for k,v in pairs(self.rankList) do
			if v and v[1] and v[1]==playerVoApi:getUid() then
				return k
			end
		end
	end
	return -1
end

function BossBattleVoApi:getMyAttackedBoss()
	if BossBattleVo.attackedTb then
		return BossBattleVo.attackedTb
	end
	return {}
end


function BossBattleVoApi:getAllReward()
	local myRank = self:getMyRank()
	local allReward ={}
	if self:getMyAttackedBoss() and SizeOfTable(self:getMyAttackedBoss())>0 then
		for k,v in pairs(self:getMyAttackedBoss()) do
			if v then
				if v == 6 then
					table.insert(allReward,FormatItem(bossCfg.attackHpreward[2]))
				else
					table.insert(allReward,FormatItem(bossCfg.attackHpreward[1]))
				end
			end
		end
	end
	if self:getBossNowHp()<=0 and myRank ~= -1 then
		table.insert(allReward,self:getRankReward())
	end
	if self:getMyselfPoint()>0 then
		local damagePer = math.ceil(self:getMyselfPoint()/self:getBossMaxHp()*bossCfg.attacktolHprewardRate)
		local oneItem = FormatItem(bossCfg.attacktolHpreward[1])
		local twoItem = FormatItem(bossCfg.attacktolHpreward[2])
		local threeItem = FormatItem(bossCfg.attacktolHpreward[3])
		if damagePer>=100 then
			for k,v in pairs(oneItem) do
				oneItem[k].num = v.num*math.floor(damagePer/100)
			end
			table.insert(allReward,oneItem)

			if math.floor((damagePer-math.floor(damagePer/100)*100)/10)>0 then
				for k,v in pairs(twoItem) do
					twoItem[k].num = v.num*math.floor((damagePer-math.floor(damagePer/100)*100)/10)
				end
				table.insert(allReward,twoItem)
			end
			if (damagePer-math.floor(damagePer/10)*10) >0 then
				for k,v in pairs(threeItem) do
					threeItem[k].num = v.num*(damagePer-math.floor(damagePer/10)*10)
				end
				table.insert(allReward,threeItem)
			end
		elseif damagePer>=10 then
			for k,v in pairs(twoItem) do
				twoItem[k].num = v.num*math.floor(damagePer/10)
			end
			table.insert(allReward,twoItem)
			if (damagePer-math.floor(damagePer/10)*10)>0 then
				for k,v in pairs(threeItem) do
					threeItem[k].num = v.num*(damagePer-math.floor(damagePer/10)*10)
				end
				
				table.insert(allReward,threeItem)
			end
		elseif damagePer>0 then
			for k,v in pairs(threeItem) do
				threeItem[k].num = v.num*damagePer
			end
			table.insert(allReward,threeItem)
		end
	end
	return allReward
end
function BossBattleVoApi:getRankReward()
  local rank1
  local rank2
  local reward={}
  local myRank = self:getMyRank()
  for k,v in pairs(bossCfg.rankReward) do
  	if v and type(v)=="table" then
  		local award = {}
  		for m,n in pairs(v) do
  			if m=="range" then
  				rank1 = n[1]
        		rank2 = n[2]
  			else
  				award=FormatItem(n)
  			end
  		end
  		if myRank>=rank1 and myRank<=rank2 then
  			reward =award
  		end 
  	end
  end
  return reward
end

function BossBattleVoApi:getBossOldHp()
	if BossBattleVo.bossOldHp then
		return BossBattleVo.bossOldHp 
	end
	return 0
end

function BossBattleVoApi:setBossOldHp(hp)
	BossBattleVo.bossOldHp = BossBattleVo.bossOldHp-hp
end

function BossBattleVoApi:getBossPaotou()
	local maxHp = self:getBossMaxHp()
	local bossHp = self:getBossOldHp()
	local tankTb = {}
	if bossHp <=0 then
	    return tankTb
	end
	for i=1,6 do
	    if bossHp>maxHp/6*(i-1) then
	      tankTb[bossCfg.paotou[6-i+1]]=1
	    end
	end

	return tankTb
end


function BossBattleVoApi:checkPaoTouLive(index)
	local paotou = self:getBossPaotou()
	for k,v in pairs(paotou) do
		if k == index and v and v==1 then
			return true
		end
	end
	return false
end

function BossBattleVoApi:getDestoryPaotouByHP(bossHP,oldHP)
    local maxHp = self:getBossMaxHp()
    local oldBossHP =oldHP
    local bossHp = bossHP
    local oldPaotou = {}
    if oldBossHP <=0 then
        oldPaotou = {}
    end
    for i=1,6 do
        if oldBossHP>maxHp/6*(i-1) then
            oldPaotou[bossCfg.paotou[6-i+1]]=1
        end
    end

    local destoryPaotou = {}
    local tankTb = {}
    for i=1,6 do
        if bossHp>maxHp/6*(i-1) then
            tankTb[bossCfg.paotou[6-i+1]]=1
        end
    end

    for k,v in pairs(oldPaotou) do
        if v and tankTb[k]==nil then
            table.insert(destoryPaotou,k)
        end
    end
    return destoryPaotou
end


function BossBattleVoApi:pushMessage(params)
	--print("......params.damage",params.damage)
	self:setBossAllDamage(params.damage)

end
function BossBattleVoApi:setFlag(flag)
	self.flag = flag
end
function BossBattleVoApi:getFlag()
	if self.flag then
		return self.flag
	end
	return -1
end

function BossBattleVoApi:showShop(layerNum)
	if playerVoApi:getPlayerLevel()< bossCfg.levelLimite then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage15001",{bossCfg.levelLimite}),30)
		do return end
	end
	if(self:checkShopOpen())then
		if self.refreshData==false or self.refreshData==nil  then
			local function onRequestEnd(fn,data)
				base:cancleWait()
				base:cancleNetWait()
	            local ret,sData=base:checkServerData(data)
	            if ret==true then
	                if sData and sData.data and sData.data.worldboss then
	                    self.refreshData=true
                        self:onRefreshData(sData.data.worldboss)
                        require "luascript/script/game/scene/gamedialog/Boss/BossBattleDialog"
						local vd=BossBattleDialog:new()
				        local dialog = vd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("playerInfo"),getlocal("BossBattle_damageRank"),getlocal("fleetCard")},nil,nil,getlocal("BossBattle_title"),true,layerNum)
						sceneGame:addChild(dialog,layerNum)
	                end
	            end
	        end
	        base:setWait()
			base:setNetWait()
	        socketHelper:BossBattleInfo(onRequestEnd)
	    else
            require "luascript/script/game/scene/gamedialog/Boss/BossBattleDialog"
			local vd=BossBattleDialog:new()
	        local dialog = vd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("playerInfo"),getlocal("BossBattle_damageRank"),getlocal("fleetCard")},nil,nil,getlocal("BossBattle_title"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)
	    end
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_notOpen"),30)
		do return end
	end
end

function BossBattleVoApi:checkShopOpen()
	local state = self:getBossState()
	if state==1 then
		return false
	else
		return true
	end
end

function BossBattleVoApi:getBossTroops()
	if BossBattleVo.bossTroops then
		return BossBattleVo.bossTroops
	end
	return {}
end

function BossBattleVoApi:tick()
	if playerVoApi:getPlayerLevel()<bossCfg.levelLimite then
		do return end
	end
	local dayTime=base.serverTime-G_getWeeTs(base.serverTime)
	local stTime,endTime = self:getBossOpenTime()
	if dayTime == endTime then
		 local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.worldboss then
                   BossBattleVoApi:onRefreshData(sData.data.worldboss)
                end
                if self:getBossNowHp()>0 then
                	local params={subType=4,contentType=3,message={key="BossBattle_fail_chatSystemMessage",param={getlocal("BossBattle_name")}},ts=base.serverTime}
					chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
                end
            end
        end
        socketHelper:BossBattleInfo(onRequestEnd)
	end
end

function BossBattleVoApi:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end

function BossBattleVoApi:showDailyPrompt(layerNum)
	local params = {}
    params.content = getlocal("worldBoss_book_prompt",{GetTimeStrForFleetSlot(BossBattleVoApi:getBossOpenTime())})
    params.name = "worldBossReserve"
	if base.worldBossReserve==1 and self:getBossState()==2 and self:checkNeedPrompt(params.name)==true then
        G_showDailyPromptSmallDialog(layerNum,params)
    end
end

function BossBattleVoApi:requestBossBook(callBack,flag)
	local function bookCallBack(fn,data)
	  	local ret,sData = base:checkServerData(data)
	  	if ret==true then
	      	self:setBookStatus(flag)
	      	if callBack then
	      		callBack(flag)
	      	end
	  	end
	end
	socketHelper:boosBookAttack(bookCallBack,flag)
end

-- 是否预定自动攻击
function BossBattleVoApi:getBookStatus()
	return self.bookAutoAttack
end

-- 设置预定自动攻击
function BossBattleVoApi:setBookStatus(flag)
	self.bookAutoAttack = flag
end

function BossBattleVoApi:clear()
	self.flag=nil
	self.rankList=nil
	self.bossKiller=nil
	self.refreshData=nil
	self.bookAutoAttack=nil
end