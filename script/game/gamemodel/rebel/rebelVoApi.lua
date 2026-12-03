--叛军相关的voapi
rebelVoApi={
	rebelList={{},{},{},{}},	--{发现列表，击杀列表，未击杀列表，叛军天眼buff搜索的叛军列表}
	killcount=0,	--军团当天击杀次数
	--与个人相关的数据放在下面
	rebelData=
	{
		comboExpire=0,	 	--连击过期时间
		lastAttackPos={},   --上次攻击的叛军坐标
		attackCombo=0,	  	--攻击叛军次数
		energy=0,		  	--能量点数
		energyRecoverTs=0,  --上次攻击或者购买能量的时间戳
		buyEnergy=0,		--购买能量次数
		lastBuyTs=0,		--上次购买能量的时间
	},
}

function rebelVoApi:clear()
	self:clearList()
	self.killcount=0
	self.rebelData=nil
end

function rebelVoApi:clearList()
	self.rebelList={{},{},{},{}}
end

function rebelVoApi:initData(sData)
	if sData and sData.data and sData.data.userforces then
		local userforces=sData.data.userforces
		if userforces and userforces.killcount then
			self.killcount=tonumber(userforces.killcount) or 0
			if self.killcount and self.killcount>rebelCfg.rewardLimit then
				self.killcount=rebelCfg.rewardLimit
			end
		end
		if(self.rebelData==nil)then
			self.rebelData={}
		end
		if(userforces.info)then
			if(userforces.info[1] and type(userforces.info[1])=="table")then
				userforces.info=userforces.info[1]
			end
			self.rebelData.comboExpire=tonumber(userforces.info[3]) or 0
			if(userforces.info[2] and self.rebelData.comboExpire>tonumber(userforces.info[2]))then
				self.rebelData.comboExpire=tonumber(userforces.info[2])
			end
			self.rebelData.lastAttackPos={}
			local mid=tonumber(userforces.info[1]) or 0
			local x=mid%600
			if(x==0)then
				x=600
			end
			local y=math.ceil(mid/600)
			self.rebelData.lastAttackPos[1]=x
			self.rebelData.lastAttackPos[2]=y
			self.rebelData.attackCombo=tonumber(userforces.info[4]) or 0
		end
		self.rebelData.energy=tonumber(userforces.energy) or 0
		self.rebelData.energyRecoverTs=tonumber(userforces.energyts)
		self.rebelData.buyEnergy=tonumber(userforces.energybuy) or 0
		self.rebelData.lastBuyTs=tonumber(userforces.buyts) or 0
	end
	if sData and sData.data and sData.data.forcesfind then
    	local forcesfind=sData.data.forcesfind
    	for k,v in pairs(forcesfind) do
    		local mapId=tonumber(v[1])
    		local fleeTime=tonumber(v[2])
    		local id=mapId.."-"..fleeTime
    		local level=tonumber(v[3])
    		local num=tonumber(v[4])
    		local maxLife=tonumber(v[5])
    		local curLife=tonumber(v[6])
    		local place={tonumber(v[7]),tonumber(v[8])}

    		local vo=rebelVo:new()
			vo:initWithData(id,fleeTime,level,num,maxLife,curLife,place)
			table.insert(self.rebelList[1],vo)
    	end
    end
    if sData and sData.data and sData.data.killlog then
    	local killlog=sData.data.killlog
    	for k,v in pairs(killlog) do
        	local num=tonumber(v[1]) or 0
    		local id=v[2]
    		local killTime=tonumber(v[3]) or 0
    		local level=tonumber(v[4]) or 0
    		local killName=v[5] or "" --击杀玩家的名字
    		local arr=Split(id,"-")
    		local mapId=tonumber(arr[1]) or 0
    		local fleeTime=tonumber(arr[2]) or 0

    		local vo=rebelVo:new()
			vo:initWithData(id,fleeTime,level,num,nil,nil,nil,killTime,killName)
			table.insert(self.rebelList[2],vo)
    	end
    end
    if sData and sData.data and sData.data.overlist then
    	local overlist=sData.data.overlist
    	for k,v in pairs(overlist) do
        	local num=tonumber(v[1]) or 0
    		local id=v[2]
    		local killTime=tonumber(v[3]) or 0
    		local level=tonumber(v[4]) or 0
    		local killName=v[5] or "" --击杀军团的名字
    		local arr=Split(id,"-")
    		local mapId=tonumber(arr[1]) or 0
    		local fleeTime=tonumber(arr[2]) or 0

    		local vo=rebelVo:new()
			vo:initWithData(id,fleeTime,level,num,nil,nil,nil,killTime,killName)
			table.insert(self.rebelList[3],vo)
    	end
    end
	if sData and sData.data and sData.data.forceslist then --天眼搜索的叛军列表
		for k,v in pairs(sData.data.forceslist) do
			--格式：{x坐标,y坐标,等级,部队id,过期时间,叛军id,叛军状态(0未交战 1已交战 2已击杀)}
			local x,y,rebelLv,troopId,expireTs,tankType,dis=v[1],v[2],(v[3] or 0),v[4],v[5],0,0
			local tankId=rebelVoApi:getRebelIconTank(rebelLv,troopId)
			tankId=tonumber(RemoveFirstChar(tankId))
			if tankCfg[tankId] and tankCfg[tankId].type then
				tankType=tankCfg[tankId].type --坦克的类型
			end
			local mapx,mapy=playerVoApi:getMapX(),playerVoApi:getMapY()
			local dis=worldScene:getDistanceByPos({x=mapx,y=mapy},{x=x,y=y}) --叛军离基地的距离
			local rebel={mid=k,x=x,y=y,rebelLv=rebelLv,troopId=troopId,expireTs=expireTs,rebelId=v[6],rs=(v[7] or 0),tankType=tankType,dis=dis}
			   table.insert(self.rebelList[4],rebel)
		end
		self:sortForceslist() --排序
	end
end

--param onlySelf: 是否只获取自己的数据
function rebelVoApi:rebelGet(callback,onlySelf,isRealRequest)
	local function rebelGetCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:clearList()
			self:initData(sData)
			if callback then
				callback()
			end
		end
	end
	local cmd,params,handler
	if isRealRequest~=nil and isRealRequest==false then
		cmd="alliancerebel.get"
		params={get=onlySelf}
		handler=rebelGetCallback
	else
		socketHelper:alliancerebelGet(rebelGetCallback,onlySelf)
	end
	return cmd,params,handler
end

function rebelVoApi:getKillcount()
	return self.killcount
end

function rebelVoApi:getRebelList(rType)
	if rType and self.rebelList[rType] then
		if rType == 2 then
			local cloneList = G_clone(self.rebelList[2])
			local function sortFunc(a,b)
				return a.killTime>b.killTime
			end
			table.sort(cloneList,sortFunc)
			local len = math.min(10,SizeOfTable(cloneList))
			local showTb = {}
			for i=1,len do
				showTb[i]=cloneList[i]
			end
			return showTb
		end
		return self.rebelList[rType]
	end
	return {}
end

function rebelVoApi:removeRebel(rType,id)
	if rType and id and self.rebelList[rType] then
		for k,v in pairs(self.rebelList[rType]) do
			if v and v.id and v.id==id then
				table.remove(self.rebelList[rType],k)
			end
		end
	end
end

--获取叛军连击数，连击概念：在一段时间内连续攻击同一支叛军
--param x,y: 坐标
function rebelVoApi:getAttackCombo(x,y)
	if(self.rebelData and self.rebelData.lastAttackPos and self.rebelData.lastAttackPos[1]==x and self.rebelData.lastAttackPos[2]==y)then
		if(base.serverTime<self.rebelData.comboExpire)then
			return self.rebelData.attackCombo
		else
			return 0
		end
	else
		return 0
	end
end

--获取连击加成结束时间
function rebelVoApi:getComboLeftTime()
	if(self.rebelData and self.rebelData.comboExpire)then
		return self.rebelData.comboExpire
	end
	return 0
end

--获取击败叛军的奖励
--param baseVo: 叛军的数据worldBaseVo
function rebelVoApi:getRebelReward(baseVo)
	local rewardCfg=rebelCfg.troops.showList[baseVo.level]
	local cfgStr=G_Json.encode(rewardCfg)
	local rewardTankCfg=rebelCfg.troops.tank[baseVo.lvIndex][baseVo.rebelIndex][1]
	for k,v in pairs(rewardTankCfg) do
		local tankID=Split(v,"_")[2]
		cfgStr=string.gsub(cfgStr,"tank"..k,tankID)
	end
	rewardCfg=G_Json.decode(cfgStr)
	local rewardTb=FormatItem(rewardCfg,false,true)
	return rewardTb
end

--获取攻击叛军的能量点数
function rebelVoApi:getRebelEnergy()
	if(self.rebelData and self.rebelData.energy)then
		local recoverEnergy
		if(self.rebelData.energyRecoverTs and self.rebelData.energyRecoverTs>0 and base.serverTime>=self.rebelData.energyRecoverTs + rebelCfg.recoverTime)then
			recoverEnergy=math.floor((base.serverTime - self.rebelData.energyRecoverTs)/rebelCfg.recoverTime)
		else
			recoverEnergy=0
		end
		return math.min(self.rebelData.energy + recoverEnergy,rebelCfg.energyMax)
	end
	return 0
end

--获取叛军名字
--param lv: 叛军等级
--param index: 叛军编号
--param addLv: 是否加Lv.(name+Lv.1)
function rebelVoApi:getRebelName(lv,index,addLv)
	-- local tankID=tonumber(RemoveFirstChar(rebelVoApi:getRebelIconTank(lv,index)))
	-- local tankName=getlocal(tankCfg[tankID].name)
	-- if addLv==true then
	-- 	return getlocal("worldRebel_name_and_level",{tankName,lv})
	-- else
	-- 	return getlocal("worldRebel_name",{tankName})
	-- end
	local cfgIndex
	for k,v in pairs(rebelCfg.troops.tanklv) do
		if(lv<v)then
			cfgIndex=k - 1
			break
		end
	end
	if(cfgIndex==nil)then
		cfgIndex=#rebelCfg.troops.tanklv
	end
	local name = getlocal("rebel_"..rebelCfg.troops.tankIcon[cfgIndex][index][2])
	if addLv==true then
		name = name.."Lv."..lv
	end
	return name
end

--获取叛军的显示坦克ID
--param lv: 叛军等级
--param index: 叛军编号
function rebelVoApi:getRebelIconTank(lv,index)
	local cfgIndex
	for k,v in pairs(rebelCfg.troops.tanklv) do
		if(lv<v)then
			cfgIndex=k - 1
			break
		end
	end
	if(cfgIndex==nil)then
		cfgIndex=#rebelCfg.troops.tanklv
	end
	-- return rebelCfg.troops.tankIcon[cfgIndex][index]
	return self:getRebelIconTankByLvIndex(cfgIndex,index)
end

function rebelVoApi:getRebelIconTankByLvIndex(lvIndex,index)
	local hangmuTb = {a10031=1,a10032=1,a10033=1,a10034=1,a10035=1,a10036=1,a10082=1,a10083=1}
	local tankIDTb = rebelCfg.troops.tank[lvIndex][index][2]
	local selectTID
	for i=1,SizeOfTable(tankIDTb)do
		if hangmuTb[tankIDTb[i]] == nil then
			selectTID = tankIDTb[i]
			break
		end
	end
	if selectTID == nil then
		selectTID = "a10124"
	end
	return selectTID
end
--获取今日购买能量的次数
function rebelVoApi:getBuyEnergy()
	if(self.rebelData==nil)then
		return 0
	end
	if(self.rebelData.lastBuyTs==nil or self.rebelData.lastBuyTs<G_getWeeTs(base.serverTime))then
		self.rebelData.buyEnergy=0
	end
	return self.rebelData.buyEnergy
end

--是否可以购买能量
function rebelVoApi:checkCanBuyRebelEnergy()
	local buyEnergy=self:getBuyEnergy()
	if(buyEnergy<rebelCfg.vipBuyLimit[playerVoApi:getVipLevel() + 1])then
		return true
	else
		return false
	end
end

--获取下次能量回复的时间戳
function rebelVoApi:getEnergyRecoverTs()
	local lastChangeTs=self.rebelData.energyRecoverTs
	local num=math.ceil((base.serverTime - lastChangeTs)/rebelCfg.recoverTime)
	local nextTs=lastChangeTs + num*rebelCfg.recoverTime
	return nextTs
end

--获取当前可以购买的最大能量
function rebelVoApi:getEnergyBuyMax()
	local max1=rebelCfg.energyMax - self:getRebelEnergy()
	local buyEnergy=self:getBuyEnergy()
	local max2=rebelCfg.vipBuyLimit[playerVoApi:getVipLevel() + 1] - buyEnergy
	local max=math.max(math.min(max1,max2),0)
	return max
end

--获取购买能量消耗的金币
--param type: 1是买1点，2是补到可以买的最大值
function rebelVoApi:getBuyRebelEneryCost(type)
	local buyEnergy=self:getBuyEnergy()
	if(type==1)then
		return rebelCfg.needMoney[buyEnergy + 1] or 0
	end
	local max=self:getEnergyBuyMax()
	local totalCost=0
	for i=1,max do
		totalCost=totalCost + (rebelCfg.needMoney[buyEnergy + i] or rebelCfg.needMoney[#rebelCfg.needMoney])
	end
	return totalCost
end

--购买能量
--param buyNum: 要购买几点能量
function rebelVoApi:buyRebelEnergy(buyNum,callback)
	local cost
	if(buyNum==1)then
		cost=self:getBuyRebelEneryCost(1)
	else
		cost=self:getBuyRebelEneryCost(2)
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if sData and sData.data and sData.data.userforces then
				local userforces=sData.data.userforces
				if(userforces.info)then
					if(userforces.info[1] and type(userforces.info[1])=="table")then
						userforces.info=userforces.info[1]
					end
					self.rebelData.comboExpire=tonumber(userforces.info[3]) or 0
					if(userforces.info[2] and self.rebelData.comboExpire>tonumber(userforces.info[2]))then
						self.rebelData.comboExpire=tonumber(userforces.info[2])
					end
					self.rebelData.lastAttackPos={}
					local mid=tonumber(userforces.info[1]) or 0
					local x=mid%600
					if(x==0)then
						x=600
					end
					local y=math.ceil(mid/600)
					self.rebelData.lastAttackPos[1]=x
					self.rebelData.lastAttackPos[2]=y
					self.rebelData.attackCombo=tonumber(userforces.info[4]) or 0
				end
				self.rebelData.energy=tonumber(userforces.energy) or 0
				self.rebelData.energyRecoverTs=tonumber(userforces.energyts)
				self.rebelData.buyEnergy=tonumber(userforces.energybuy) or 0
				self.rebelData.lastBuyTs=tonumber(userforces.buyts) or 0
			end
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:rebelBuyEnergy(buyNum,cost,onRequestEnd)
end

function rebelVoApi:buyRebelEnergyNew(buyNum,callback)
	local cost=self:getBuyRebelEneryCostNew(buyNum)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if sData and sData.data and sData.data.userforces then
				local userforces=sData.data.userforces
				if(userforces.info)then
					if(userforces.info[1] and type(userforces.info[1])=="table")then
						userforces.info=userforces.info[1]
					end
					self.rebelData.comboExpire=tonumber(userforces.info[3]) or 0
					if(userforces.info[2] and self.rebelData.comboExpire>tonumber(userforces.info[2]))then
						self.rebelData.comboExpire=tonumber(userforces.info[2])
					end
					self.rebelData.lastAttackPos={}
					local mid=tonumber(userforces.info[1]) or 0
					local x=mid%600
					if(x==0)then
						x=600
					end
					local y=math.ceil(mid/600)
					self.rebelData.lastAttackPos[1]=x
					self.rebelData.lastAttackPos[2]=y
					self.rebelData.attackCombo=tonumber(userforces.info[4]) or 0
				end
				self.rebelData.energy=tonumber(userforces.energy) or 0
				self.rebelData.energyRecoverTs=tonumber(userforces.energyts)
				self.rebelData.buyEnergy=tonumber(userforces.energybuy) or 0
				self.rebelData.lastBuyTs=tonumber(userforces.buyts) or 0
			end
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:rebelBuyEnergy(buyNum,cost,onRequestEnd)
end

function rebelVoApi:getBuyRebelEneryCostNew(num)
	local buyEnergy=self:getBuyEnergy()
	local max=num
	local totalCost=0
	for i=1,max do
		totalCost=totalCost + (rebelCfg.needMoney[buyEnergy + i] or rebelCfg.needMoney[#rebelCfg.needMoney])
	end
	return totalCost
end

--侦察叛军
function rebelVoApi:rebelScout(paramX,paramY,callback,layerNum)
	local baseVo=worldBaseVoApi:getBaseVo(paramX,paramY)
	if(baseVo==nil or baseVo.type~=7)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),28)
		do return end
	end
	local costGold=rebelCfg.troops.scoutConsume[baseVo.level]
	if(costGold==nil)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),28)
		do return end
	end


	local function afterMapScout(mailData)
		if base.isCheckCode==1 and base.isCheckCode2 == 0 then
			local checkcodeNum=CCUserDefault:sharedUserDefault():getIntegerForKey(G_checkCodeKey..playerVoApi:getUid())
			CCUserDefault:sharedUserDefault():setIntegerForKey(G_checkCodeKey..playerVoApi:getUid(),(checkcodeNum+1))
			CCUserDefault:sharedUserDefault():setIntegerForKey(G_lastMapscoutTime..playerVoApi:getUid(),base.serverTime)
			CCUserDefault:sharedUserDefault():flush()
		end
		playerVoApi:setGold(playerVoApi:getGold() - costGold)
		local reportTb
		if mailData and mailData.report then
			reportTb=mailData.report
		end
		local eid
		if reportTb then
			for k,v in pairs(reportTb) do
				eid=v.eid
			end
		end
		if(callback)then
			callback(eid)
		end
	end

	local function onRequestEnd(fn,data)
		local ret,retTb=base:checkServerData(data)
		if ret==true then
			if base.isCheckCode2 == 1 and retTb.data.captcha == true and retTb.data.question and retTb.data.captchaTs then
        		local function sucCallBack(data)
        			afterMapScout(data)
        		end
        		require "luascript/script/game/scene/gamedialog/checkCodeDialog"
        		local target={x=paramX,y=paramY}
			    local sd=checkCodeDialog:new(target,retTb.data.question,tonumber(retTb.data.captchaTs),sucCallBack,true)
			    sd:init(layerNum+1)
			    do return end
			elseif base.isCheckCode2 == 1 and retTb.data.captcha == false and retTb.data.captchaTs then
				local cdTs = tonumber(retTb.data.captchaTs) - base.serverTime--失效剩余CD时间
				if cdTs < 0 then
					cdTs = 0
				end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("checkCode2_inCDing",{G_getCountdownTimeStr(cdTs)}),30)
        	    do return end
			end
			afterMapScout(retTb.data.mail)
		end
	end
	local target={x=paramX,y=paramY}
	socketHelper:mapRebelscout(target,onRequestEnd)
end

function rebelVoApi:addRebelFind(data,fleeTs)
	if self.rebelList[1]==nil then
		do return end
	end
	local rebelData = data.rebelInfo
	if rebelData then
		-- 是否已经存在
		local isExist = false
		for k,v in pairs(self.rebelList[1]) do
			if tonumber(v.place[1])==tonumber(rebelData.place[1]) and tonumber(v.place[2])==tonumber(rebelData.place[2]) then
				isExist = true
			end
		end
		-- 不存在则添加
		if isExist==false then
			local mapId=tonumber(rebelData.mid)
			local fleeTime=tonumber(fleeTs)
			local id=mapId.."-"..fleeTime
			local level=tonumber(rebelData.level)
			local num = 1
			local maxLife=tonumber(rebelData.rebelLeftLife)
			local curLife=tonumber(rebelData.rebelLeftLife)
			local place={tonumber(rebelData.place[1]),tonumber(rebelData.place[2])}
			-- 新增伪数据
			local vo=rebelVo:new()
			vo:initWithData(id,fleeTime,level,num,maxLife,curLife,place)
			table.insert(self.rebelList[1],vo)
			print("新增伪叛军",place[1],place[2])
		end
	end
end

function rebelVoApi:getRebelBuffSp(target,pos,zorder,layerNum,callback,bgScale)
	--叛军特有buff显示
	local function touchHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if callback then
			callback()
		end
	end
	bgScale = bgScale or 1
	local rebelBuffSp=G_addSp(target, pos, "ac_ydcz_skyEye.png", {anchorCcp=ccp(0.5,0.5), childNum=(zorder or 0), layerNum=layerNum, touchNum=7, callFun=touchHandler, scale=bgScale})
	
	--放大镜
	local magnifierNode=CCNode:create()
	magnifierNode:setAnchorPoint(ccp(0.5,0.5))
	magnifierNode:setPosition(134,70.5)
	rebelBuffSp:addChild(magnifierNode)

	local circelCenter=getCenterPoint(magnifierNode)
	local radius,rt,rtimes,circelAc=10,2,2,nil
	local magnifierSp=CCSprite:createWithSpriteFrameName("ac_ydcz_magnifier.png")
	magnifierSp:setPosition(circelCenter)
	magnifierNode:addChild(magnifierSp)

	local acArr=CCArray:create()
	local moveTo=CCMoveTo:create(0.5,ccp(magnifierNode:getContentSize().width/2,radius))
	local function rotateBy()
		G_requireLua("componet/CircleBy")
		circelAc=CircleBy:create(magnifierSp,rt,circelCenter,radius,rtimes)
	end
	local function removeRotateBy()
		if circelAc and circelAc.stop then
			circelAc:stop()
		end
	end
	local moveTo2=CCMoveTo:create(0.5,ccp(magnifierNode:getContentSize().width/2,magnifierNode:getContentSize().height/2))
	local delay=CCDelayTime:create(1)
	acArr:addObject(moveTo)
	acArr:addObject(CCCallFunc:create(rotateBy))
	acArr:addObject(CCDelayTime:create(rt))
	acArr:addObject(CCCallFunc:create(removeRotateBy))
	acArr:addObject(moveTo2)
	acArr:addObject(delay)
	local seq=CCSequence:create(acArr)
	magnifierSp:runAction(CCRepeatForever:create(seq))

    local activeBg=G_addScale9Sp(rebelBuffSp, ccp(rebelBuffSp:getContentSize().width/2,G_getH(rebelBuffSp)*bgScale*0.06), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(120*bgScale,30), {anchorCcp=ccp(0.5,0), childNum=1})
	activeBg:setScale(1/bgScale)

    local activeStr,color
	local flag=playerVoApi:isRebelBuffActive() --叛军特有buff生效
	if flag==true then
		activeStr,color=getlocal("serverwarteam_activated"),G_ColorYellowPro
	else
		activeStr,color=getlocal("serverwarteam_notActivated"),G_ColorWhite
	end
    local activeLb=GetTTFLabel(activeStr,G_getLS(20,16))
    activeLb:setColor(color)
    activeBg:addChild(activeLb)
    activeLb:setPosition(getCenterPoint(activeBg))
	return rebelBuffSp,activeLb,activeBg
end

--排序天眼搜索到的叛军列表
--排序规则：
-- 1.已交战>未交战>已击杀
-- 2.坦克>火箭车>歼击车>火炮>其它（采矿车等）
-- 3.高等级>低等级
-- 4.当前坐标距叛军直线距离 近>远
function rebelVoApi:sortForceslist()
	local tankSortTb={[1]=4,[8]=3,[2]=2,[4]=1}
	local function sortFunc(r1,r2)
		local w1=(2-r1.rs)*math.pow(10,7)+tankSortTb[tonumber(r1.tankType)]*math.pow(10,6)+r1.rebelLv*math.pow(10,5)-r1.dis/10000
		local w2=(2-r2.rs)*math.pow(10,7)+tankSortTb[tonumber(r2.tankType)]*math.pow(10,6)+r2.rebelLv*math.pow(10,5)-r2.dis/10000
		if w1>w2 then
			return true
		end
		return false
	end
	table.sort(self.rebelList[4],sortFunc)
end

function rebelVoApi:showMainDialog(layerNum,tabIdx)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/allianceDialogNew/rebelDialog"
		local td = rebelDialog:new(layerNum)
		local tbArr={getlocal("rebel_tabWord1"),getlocal("alliance_rebel_page_title2"),getlocal("rebel_tabWord3")}
		if playerVoApi:isRebelBuffActive() == true then
			table.insert(tbArr,getlocal("rebelbuff_namestr"))
		end
		local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),tbArr,nil,nil,getlocal("alliance_rebel_info"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		if tabIdx then
			td:tabClick(tabIdx)
		end
	end
	self:rebelGet(showDialog)
end