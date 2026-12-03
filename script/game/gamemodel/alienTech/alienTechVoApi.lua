require "luascript/script/game/gamemodel/alienTech/alienTechVo"
require "luascript/script/game/gamemodel/friends/friendMailVoApi"
alienTechVoApi={
	allAlienTech={}, --{"t8":1,"t1":3}
	usedAlienTech={}, --{"a10033":{"t329","t323",0,0,-1},"a10001":{"t1",0,"t3","t9"},}  0 是默认解锁的位置 -1 是自己解锁的
	pointTb={},
	treeCfg={},
	flag=-1,

	canTransformCommonTb={},	--已经解锁可以改装的普通坦克
	canTransformSpecialTb={},	--已经解锁可以改装的特战坦克
	allCanTransformCommonTb={},	--所有已开放的可以改装的普通坦克
	canTransformTankIdTb={},--改造打折活动开启的坦克

	produceSpeedUpTb={},	--加速生产科技，{"a10002":"t13",}
	addAbilityTb={},		--坦克技能增加点数，{"a10005":"t49",}

	alienResource={},
	alienDailyResource={},
	resFlag=1,
	resDailyFlag=1,

	giftExpireTime=0, 
	giftAllList={}, -- 包含未领取与已领取的礼物的
	giftSendList={}, -- 已经发送过礼物的
	giftAcceptList={}, -- 已经接收的礼物

	usedAlienBuff = {}, -- 当前已经生效的异性科技终极buff

	alienShopData = nil, -- 异星商店的数据
	alienShopLastRefreshTime = base.serverTime, -- 上次刷新的时间戳
	alienBuyRefreshTimes = 0, -- 异星商店已经购买刷新的次数
	
	giftRequestFlag=false, --是否已经获取礼物列表的标记
}

function alienTechVoApi:getFlag()
	return self.flag
end
function alienTechVoApi:setFlag(flag)
	self.flag=flag
end

function alienTechVoApi:getResFlag()
	return self.resFlag
end
function alienTechVoApi:setResFlag(resFlag)
	self.resFlag=resFlag
end

function alienTechVoApi:getResDailyFlag()
	return self.resDailyFlag
end
function alienTechVoApi:setResDailyFlag(resDailyFlag)
	self.resDailyFlag=resDailyFlag
end

function alienTechVoApi:acIsOpen(key)
	local vo = activityVoApi:getActivityVo(key)
    if vo ~= nil then
    	return activityVoApi:isStart(vo) == true
    end
end

function alienTechVoApi:isAcOpen()
	local isOpen=false
	local openTb={}
	local keyTb={"luckcard","aliencard","chdl","luckcard2018","qflx2018"}

	for k,v in pairs(keyTb) do
		local acIsOpen=self:acIsOpen(v)
		if acIsOpen==true then
			isOpen=true
		end
		table.insert(openTb,acIsOpen)
	end

	return isOpen, openTb
end

--活动是否开启，给折扣显示地方用，用于无折扣的活动不显示折扣
function alienTechVoApi:isAcOpen_noZhe()
	local isOpen=false
	local openTb={}
	local keyTb={"luckcard","aliencard","chdl","luckcard2018","qflx2018"}

	for k,v in pairs(keyTb) do
		local acIsOpen=self:acIsOpen(v)
		if acIsOpen==true and v~="qflx2018" then
			isOpen=true
		end
		table.insert(openTb,acIsOpen)
	end

	return isOpen, openTb
end

function alienTechVoApi:getZheNum()
	--再三确认，策划强烈要求无限火力和异星卡牌同时开的时候，只按无限火力的折扣走
	local isOpen,openTb=self:isAcOpen()
	local zheNum=1
	local zheTb={
					acLuckcard2018VoApi and acLuckcard2018VoApi:getSaleValue() or 1,
					acChdlVoApi and acChdlVoApi:getAcVo().zheNum or 1,
					acAliencardVoApi and acAliencardVoApi:getAcVo().gaiZaoZheNum or 1,
					acLuckyPokerVoApi and acLuckyPokerVoApi:getSaleValue() or 1,
					1--群峰来袭改版无折扣
				}

	for k,v in pairs(openTb) do
		if v==true then
			zheNum=math.min(zheNum,zheTb[k])
		end
	end

	return zheNum
end

function alienTechVoApi:getZheCfg()
	local isOpen,openTb=self:isAcOpen()
	local cfgTb={
					acLuckyPokerVoApi and acLuckyPokerVoApi:getNextRequireUseInAlienFactory(acType) or {},
					acAliencardVoApi and acAliencardVoApi:getNextRequireUseInAlienFactory() or {},
					acChdlVoApi and acChdlVoApi:getAcVo().gaizao or {},
					acLuckcard2018VoApi and acLuckcard2018VoApi:getNextRequireUseInAlienFactory(acType) or {},
					acQflx2018VoApi and acQflx2018VoApi:getAcVo() and acQflx2018VoApi:getAcVo().unlock or {},
				}

	local len=#cfgTb
	local cfg=cfgTb[1]
	for k,v in pairs(cfgTb) do
		if k<len then
			for k2,v2 in pairs(cfgTb[k+1]) do
				local isDouble=false--是否重复了
				for k3,v3 in pairs(cfg) do
					if v2==v3 then
						isDouble=true
					end
				end
				if isDouble==false then
					table.insert(cfg,v2)
				end
			end
		end
	end
	return cfg
end

function alienTechVoApi:getGaiZaoZheNum()

end

function alienTechVoApi:showAlienTechFactoryDialog(layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/alienTechFactoryDialog/alienTechFactoryDialog"
	
    local function openAlienCallback()
        local isOpen=self:isAcOpen()
        if isOpen==true then
        	self.canTransformSpecialTb={}
    		self.canTransformTankIdTb={}
        end

        local canTransformTb=self:getCanTransformTb(2,nil)
        local tbArr={getlocal("alien_tech_common_transform")}
        if (canTransformTb and SizeOfTable(canTransformTb)>0) or isOpen ==true then
        	table.insert(tbArr,getlocal("alien_tech_special_transform"))
        end

        -- base.etank=0
        -- if base.etank==1 then
        -- 	table.insert(tbArr,getlocal("tank_reduction"))
        -- end
        local td = alienTechFactoryDialog:new()
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_factory_title"),true,layerNum)
        sceneGame:addChild(vd,layerNum)

        -- if tabIdx and tabIdx==2 then
        -- 	td:tabClick(1)
        -- end
    end
    self:getTechData(openAlienCallback)
end

function alienTechVoApi:getProduceSpeedUpTb()
	if self.produceSpeedUpTb==nil or SizeOfTable(self.produceSpeedUpTb)==0 then
		for k,v in pairs(alienTechCfg.talent) do
			local valueTb=v[alienTechCfg.keyCfg.value]
			local isAdd=false
			if valueTb and SizeOfTable(valueTb)>0 then
				for i,j in pairs(valueTb) do
					if j and type(j)=="table" and j[200] then
						isAdd=true
					end
				end
			end
			if isAdd==true then
				local tank
				local effectTroops=v[alienTechCfg.keyCfg.effectTroops]
				if type(effectTroops)=="table" then
					-- tank=effectTroops[1]
					for i,j in pairs(effectTroops) do
						self.produceSpeedUpTb[j]=k
					end
				else
					-- tank=effectTroops
					self.produceSpeedUpTb[effectTroops]=k
				end
				-- self.produceSpeedUpTb[tank]=k
			end
		end
	end
	return self.produceSpeedUpTb
end

function alienTechVoApi:getPointTb()
	return self.pointTb
end
function alienTechVoApi:getPointByTypeIndex(type,index)
	local point=0
	if self.pointTb==nil then
		self.pointTb={}
	end
	if type and index and point then
		if self.pointTb[type]==nil then
			self.pointTb[type]={}
		end
		if self.pointTb[type][index]==nil then
			self.pointTb[type][index]=0
		end
		point=self.pointTb[type][index]
	end
	return point
end
function alienTechVoApi:setPointByTypeIndex(type,index,point)
	if self.pointTb==nil then
		self.pointTb={}
	end
	if type and index and point then
		if self.pointTb[type]==nil then
			self.pointTb[type]={}
		end
		self.pointTb[type][index]=point
	end
end
function alienTechVoApi:getPointByType(type)
	if type then
		local point=0
		local pointTb=self:getPointTb()
		local pTb=pointTb[type]
		for k,v in pairs(pTb) do
			point=point+tonumber(v)
		end
		return point
	end
	return 0
end


function alienTechVoApi:clearTechData()
    self.allAlienTech={}
    self.usedAlienTech={}
    self.usedAlienBuff={}
end

function alienTechVoApi:setPartTechData(data)
	if data then
		if data.info then
			self.allAlienTech=data.info
		end
		if data.used then
			self.usedAlienTech=data.used
		end
	end
end

function alienTechVoApi:setTechData(data)
	if data then
		if data.info then
			self.allAlienTech=data.info
		end
		if data.used then
			self.usedAlienTech=data.used
		end
		if data.prop then
			self.alienResource=data.prop
		end
		if data.pinfo then
			self:setAlienDailyRes(data.pinfo)
		end
		if data.used1 then
			self.usedAlienBuff = data.used1
		end
		self.canTransformCommonTb={}
		self.canTransformSpecialTb={}
		self.canTransformTankIdTb={}
	end
end


function alienTechVoApi:checkUpdateDailyRes()
	if self.alienDailyResource and self.alienDailyResource.ts then
		if G_isToday(self.alienDailyResource.ts)==false then
			self.alienDailyResource={}
			self.alienDailyResource.ts=G_getWeeTs(base.serverTime)+86400
			self:setResDailyFlag(0)
		end
	end
end
function alienTechVoApi:setAlienDailyRes(resData)
	if resData then
		self.alienDailyResource=resData
		self:checkUpdateDailyRes() 
		self:setResDailyFlag(0)
	end
end
function alienTechVoApi:getAlienDailyResByType(resType)
	local num=0
	if resType and self.alienDailyResource and self.alienDailyResource[resType] then
		num=tonumber(self.alienDailyResource[resType]) or 0
	end
	return num
end
function alienTechVoApi:setAlienDailyResByType(resType,num)
	if self.alienDailyResource==nil then
		self.alienDailyResource={}
	end
	if resType then
		self.alienDailyResource[resType]=num
		self:setResDailyFlag(0)
	end
end

function alienTechVoApi:getAlienResByType(resType)
	local num=0
	if resType and self.alienResource and self.alienResource[resType] then
		num=tonumber(self.alienResource[resType]) or 0
	end
	return num
end
function alienTechVoApi:setAlienResByType(resType,num)
	if self.alienResource==nil then
		self.alienResource={}
	end
	if resType then
		self.alienResource[resType]=num
		self:setResFlag(0)
	end
end

function alienTechVoApi:getTechData(callback)
	if self:getFlag()==-1 then
		local function getTechDataCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
            	if sData.data and sData.data.alien then
	            	self:setTechData(sData.data.alien)
	            	self:getTreeCfg(true)
	            	self:setFlag(1)
	            end

            	if callback then
					callback()
				end
            end
		end
		socketHelper:alienGet(getTechDataCallback)
	else
		if callback then
			callback()
		end
	end
end


function alienTechVoApi:getAllAlienTech()
	return self.allAlienTech
end
function alienTechVoApi:getUsedAlienTech()
	return self.usedAlienTech
end
function alienTechVoApi:getAlienResource()
	return self.alienResource
end

function alienTechVoApi:getTechLevel(tid)
	if tid and tid~=0 and self.allAlienTech and self.allAlienTech[tid] then
		return self.allAlienTech[tid]
	end
	return 0
end

function alienTechVoApi:getTechTbByTank(tankId)
	local techTb={{},{}}
	if tankId and alienTechCfg.canUseTech and alienTechCfg.canUseTech[tankId] then
		-- techTb=alienTechCfg.canUseTech[tankId]
		local canUseTech=alienTechCfg.canUseTech[tankId]
		local commonTb=canUseTech[1] or {}
		local specialTb=canUseTech[2] or {}
		for k,v in pairs(commonTb) do
			if v and alienTechCfg.talent[v] then
				local unlockVersion=alienTechCfg.talent[v][alienTechCfg.keyCfg.unlockVersion] or 0
				local unlockAlienTech=playerVoApi:getMaxLvByKey("unlockAlienTech") or 0
				if unlockAlienTech and unlockVersion and tonumber(unlockAlienTech)>=tonumber(unlockVersion) then
					table.insert(techTb[1],v)
				end
			end
		end
		for k,v in pairs(specialTb) do
			if v and alienTechCfg.talent[v] then
				local unlockVersion=alienTechCfg.talent[v][alienTechCfg.keyCfg.unlockVersion] or 0
				local unlockAlienTech=playerVoApi:getMaxLvByKey("unlockAlienTech") or 0
				if unlockAlienTech and unlockVersion and tonumber(unlockAlienTech)>=tonumber(unlockVersion) then
					table.insert(techTb[2],v)
				end
			end
		end
	end
	return techTb
end
function alienTechVoApi:getSlotAndFixed(tankId)
	local fixedTb={}
	local techTb=self:getTechTbByTank(tankId)
	if techTb and techTb[2] then
		fixedTb=techTb[2]
	end
	local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
	local alienSlot=tankCfg[tid].alienSlot
	-- local fixedTb=tankCfg[tid].fixedSlot or {}
	return alienSlot,fixedTb
end
function alienTechVoApi:getSlotByTank(tankId)
	if tankId then
		local slotTb={-2,-2,-2,-2,-2,-2}
		local alienSlot,fixedTb=self:getSlotAndFixed(tankId)
		-- if alienSlot==nil then -- 测试代码,因为没有配置
		-- 	return {2,2},0
		-- end
		local fixedNum=alienSlot[1] or 0
		local num=alienSlot[2] or 0
		local totalNum=num+SizeOfTable(fixedTb)

		for i=1,6 do
			if i<=num then
				if i<=fixedNum then
					slotTb[i]=0
				else
					slotTb[i]=-1
				end
			elseif i>=5 then
				local tid=fixedTb[i-4]
				slotTb[i]=tid
			end
		end

		local index=0
		if self.usedAlienTech and self.usedAlienTech[tankId] then
			local usedAlienTech=self.usedAlienTech[tankId]
			for k,v in pairs(usedAlienTech) do
				if v==0 then
					index=index+1
					slotTb[index]=v
				else
					local talent=alienTechCfg.talent[v]
					if talent then
						local talentType=talent[alienTechCfg.keyCfg.talentType]
						if talentType and talentType==1 then
							index=index+1
							slotTb[index]=v
						end
					end
				end
			end
		end
		return slotTb,totalNum
	end
	return {},0
end


--返回：0可以使用，1已经装备，2已装有同类型的技能，3未解锁(等级为0也显示未解锁)
function alienTechVoApi:getTechCanUsedStatus(techType,tankId,techId)
	local aType=alienTechCfg.talent[techId][alienTechCfg.keyCfg.attributeType]
	local usedAlienTech=self:getUsedAlienTech()
	if usedAlienTech and usedAlienTech[tankId] then
		for k,v in pairs(usedAlienTech[tankId]) do
			if v and type(v)=="string" then
				if techId and v==techId then
					do return 1 end
				else
					local attributeType=alienTechCfg.talent[v][alienTechCfg.keyCfg.attributeType]
					if aType and aType==attributeType then
						do return 2,v end
					end
				end
			end
		end
	end
	local isUnlock=self:getTechIsUnlock(techId,techType,true)
	if isUnlock==true then
	else
		return 3
	end
	return 0
end
function alienTechVoApi:getCanUseTechTbByTank(tType,tankId)
	local tTab={}
	local techTb=self:getTechTbByTank(tankId)
	if techTb and techTb[1] then
		for k,v in pairs(techTb[1]) do
			if v and v~=0 then
				local isInsert=false
				local cfg=alienTechCfg.talent[v]
				local talentType=cfg[alienTechCfg.keyCfg.talentType]
				local effectTroops=cfg[alienTechCfg.keyCfg.effectTroops]
				if effectTroops and talentType and talentType==1 then
					if type(effectTroops)=="table" then
						for m,n in pairs(effectTroops) do
							if n and n==tankId then
								isInsert=true
							end
						end
					end
				end
				if isInsert==true then
					local status,techId=self:getTechCanUsedStatus(tType,tankId,v)
					local sortId
					if status==0 then
						sortId=1,techId
					elseif status==1 then
						sortId=0,techId
					elseif status>=2 then
						sortId=status-1,techId
					end
					local tab={tid=v,status=status,sortId=sortId,techId=techId}
					table.insert(tTab,tab)
				end
			end
		end
	end
	local function sortFunc(a,b)
		if a and b and a.status and b.status then
			if a.status==b.status then
				if a.tid and b.tid then
					local aid=(tonumber(a.tid) or tonumber(RemoveFirstChar(a.tid)))
					local bid=(tonumber(b.tid) or tonumber(RemoveFirstChar(b.tid)))
					return aid<bid
				end
			else
				return a.status<b.status
			end
			
		end
	end
	table.sort(tTab,sortFunc)
	return tTab
end

function alienTechVoApi:updateSavedTank()
	local hasTanks={}
	local homeTanks=tankVoApi:getAllTanks()
	for k,v in pairs(homeTanks) do
		if v and ((v[1] and v[1]>0) or (v[3] and v[3]>0)) then
			hasTanks["a"..k]=1
		end
	end
	local attackTankSlots=attackTankSoltVoApi:getAllAttackTankSlots()
	for k,v in pairs(attackTankSlots) do
		if v and v.troops then
			for m,n in pairs(v.troops) do
				for id,num in pairs(n) do
					if id then
						hasTanks[id]=1
					end
				end
			end
		end
	end

	local tanksStr=""
	for k,v in pairs(hasTanks) do
		if v and v==1 then
			tanksStr=tanksStr.."@"..k
		end
	end
	local dataKey="alienTechHasTanks@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tanksStr)
	CCUserDefault:sharedUserDefault():flush()
end

function alienTechVoApi:getIsShowTank(tanks)
	local dataKey="alienTechHasTanks@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local tanksStr=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
	if tanksStr and tanksStr~="" then
		local tankArr=Split(tanksStr,"@")
		if tanks and SizeOfTable(tanks)>0 and tankArr and SizeOfTable(tankArr)>0 then
			for k,v in pairs(tankArr) do
				if v and v~="" then
					for m,n in pairs(tanks) do
						local id = tonumber(v) or tonumber(RemoveFirstChar(v))
						local aid=v
						-- if G_pickedList(id)~=id then
						-- 	aid="a" .. G_pickedList(id) 
						-- end
						if aid==n then
							return true
						end
					end
				end
				
			end
		end
	end
	return false
end

-- 根据已经升级的科技来显示船（科技类）
function alienTechVoApi:checkTreeShowByTech(tankTb)
	local usedTb = self:getUsedAlienTech()
	if usedTb and SizeOfTable(usedTb)>0 then
		for k,v in pairs(tankTb) do
			for m,n in pairs(usedTb) do
				if v==m then
					return true
				end
			end
		end
	end
	return false
end

function alienTechVoApi:getTreeCfg(refreshFlag)
	if SizeOfTable(self.treeCfg)==0 or refreshFlag==true then
		self.treeCfg = {}
		self.pointTb = {}
		local tree=G_clone(alienTechCfg.tree)
		local index=1
		local unlockAlienTech=playerVoApi:getMaxLvByKey("unlockAlienTech")

		local tempTree={}
		for k,v in pairs(tree) do
			v.troopType=k
			table.insert(tempTree,v)
		end
		local function sortFunc(a,b)
			return a.troopType<b.troopType
		end
		table.sort(tempTree,sortFunc)

		for k,v in pairs(tempTree) do
			if v then
				local showTreeFlag = false
				-- 常规舰队都显示
				if v.troopType<=8 then
					showTreeFlag = true
				else
					-- 先根据是否拥有坦克来判断是否显示科技类
					showTreeFlag = self:getIsShowTank(v.desc)
					if showTreeFlag==false then
						-- 再根据已经升级的科技判断是否显示科技类
						showTreeFlag = self:checkTreeShowByTech(v.desc)
					end
				end
				if showTreeFlag==true then
					if self.pointTb[index]==nil then
						self.pointTb[index]={}
					end
					local totalPoint=0
					local pointTab={}
					for m,n in pairs(v.tech) do
						local idx=math.ceil(m/11)
						if pointTab[idx]==nil then
							pointTab[idx]=0
						end
						if self.pointTb[index][idx]==nil then
							self.pointTb[index][idx]=0
						end
						if n~=0 then
							local unlockVersion=alienTechCfg.talent[n][alienTechCfg.keyCfg.unlockVersion]
							if unlockAlienTech and unlockVersion and tonumber(unlockAlienTech)>=tonumber(unlockVersion) then

								local point=alienTechCfg.talent[n][alienTechCfg.keyCfg.maxLv]
								totalPoint=totalPoint+point
								pointTab[idx]=pointTab[idx]+point

								self.pointTb[index][idx]=self.pointTb[index][idx]+self:getTechLevel(n)
							else
								n=0
								v.tech[m]=0
							end
						end
					end
					v.totalPoint=totalPoint
					v.pointTab=pointTab

					local desc={}
					local subtreeId = {}
					for m,n in pairs(v.unlock) do
						if unlockAlienTech and n and tonumber(unlockAlienTech)>=tonumber(n) then
							desc[m]=v.desc[m]
							subtreeId[m] = v.subtreeId[m]
						end
					end
					v.desc=desc
					v.subtreeId = subtreeId

					table.insert(self.treeCfg,v)
					index=index+1
				end
			end
		end
	end
	return self.treeCfg
end
--科技在当前版本是否已经开放
function alienTechVoApi:getTechCurrVersionIsOpen(tid)
	if tid and tid~=0 then
		local unlockVersion=alienTechCfg.talent[tid][alienTechCfg.keyCfg.unlockVersion] or 0
		local unlockAlienTech=playerVoApi:getMaxLvByKey("unlockAlienTech") or 0
		if unlockAlienTech and unlockVersion and tonumber(unlockAlienTech)>=tonumber(unlockVersion) then
			return true
		end
	end
	return false
end

function alienTechVoApi:getTechIsUnlock(tid,type,zeroLvIsLock)
	local isUnlock=false
	if tid and tid~=0 and type then
		local tCfg=alienTechCfg.talent[tid]
		local enableRequireLv=tCfg[alienTechCfg.keyCfg.enableRequireLv] -- 前置科技模块需要的等级 table
		local enableRequireTroopTypeLv=tCfg[alienTechCfg.keyCfg.enableRequireTroopTypeLv] -- 本类科技的开发点数 number
		local enableRequireSubTreeLv = tCfg[alienTechCfg.keyCfg.unlockTreePoint] -- 需要前置科技子树的开发点数 number
		local enableRequirePlayerLv = tCfg[alienTechCfg.keyCfg.unlockPlayerLevel] -- 需要玩家的等级

		-- 默认是解锁的
		isUnlock=true

		-- 检查前置科技模块是否满足条件
		for k,v in pairs(enableRequireLv) do
			local level=self:getTechLevel(k)
			if level<v then
				isUnlock=false
			end
		end

		-- 检查本类开发点数是否满足条件
		local typePoint=self:getPointByType(type)
		if typePoint<enableRequireTroopTypeLv then
			isUnlock=false
		end

		if zeroLvIsLock==true then
			local curLevel=self:getTechLevel(tid)
			if curLevel<=0 then
				isUnlock=false
			end
		end

		-- 检车前置科技树的开发点满足条件
		if enableRequireSubTreeLv then
			local requireTreeId = tCfg[alienTechCfg.keyCfg.unlockTreeId]
			if requireTreeId then
				local treeCfg = alienTechCfg.subtree[requireTreeId]
				if treeCfg and treeCfg.tech then
					local pointSum = 0
					for k,v in pairs(treeCfg.tech) do
						pointSum = pointSum + self:getTechLevel(v)
					end
					if pointSum<enableRequireSubTreeLv then
						isUnlock = false
					end
				end 
			end
		end

		-- 检查玩家等级是否满足
		if enableRequirePlayerLv~=nil then
			local playerLv = playerVoApi:getPlayerLevel()
			if playerLv<enableRequirePlayerLv then
				isUnlock = false
			end
		end

	end
	return isUnlock
end

--index lineTb的索引
--lType 类型：1全的线，0少一条 
--type 技能大的类型
--idx 坦克索引：tree的desc
function alienTechVoApi:getLineIsUnlock(index,lType,type,idx)
	if lType==nil then
		lType=1
	end
	local isUnlock=false
	local treeCfg=self:getTreeCfg()
	local tech=treeCfg[type].tech
	if (lType==1 and index<8) or (lType==0 and index<7) then
		if lType==0 and index<7 and index>=3 then
			index=index+1
		end
	-- if index<8 then
		local techId=tech[idx*11+index+4]
		if techId==0 then
			if (index+4)==5 or (index+4)==6 then
				techId=tech[idx*11+9]
			elseif (index+4)==7 or (index+4)==8 then
				techId=tech[idx*11+10]
			end
			if techId==0 then
				techId=tech[idx*11+11]
			end
		end
		if techId~=0 then
			isUnlock=self:getTechIsUnlock(techId,type)
		end
	else
		for i=1,4 do
			local techId=tech[(idx+1)*11+i]
			if techId and techId~=0 then
				local tempUnlock=self:getTechIsUnlock(techId,type)
				if tempUnlock==true then
					isUnlock=true
				end
			end
		end
	end
	if isUnlock==true then
		return 2
	else
		return 1
	end
end

function alienTechVoApi:getTechValue(tid,attrType)
	local value=0
	local nextValue=0
	local curLevel=self:getTechLevel(tid)
	local nextLevel=curLevel+1
	local tCfg=alienTechCfg.talent[tid]
	local maxLv=tCfg[alienTechCfg.keyCfg.maxLv]
    local addAttrTb=tCfg[alienTechCfg.keyCfg.value]
	if curLevel>maxLv then
		curLevel=maxLv
	end
	if nextLevel>maxLv then
		nextLevel=maxLv
	end
	if addAttrTb and addAttrTb[curLevel] and addAttrTb[curLevel][attrType] then
		value=addAttrTb[curLevel][attrType] or 0
	end
	if addAttrTb and addAttrTb[nextLevel] and addAttrTb[nextLevel][attrType] then
		nextValue=addAttrTb[nextLevel][attrType] or 0
	end
	return value,nextValue
end


--返回：0可以，1已满级，2材料不足
function alienTechVoApi:canUpgradeTech(tid)
	if tid and self.allAlienTech then
		local tCfg=alienTechCfg.talent[tid]
		local maxLv=tCfg[alienTechCfg.keyCfg.maxLv]
		local resourceConsume=tCfg[alienTechCfg.keyCfg.resourceConsume]
		if self.allAlienTech[tid]==nil then
			self.allAlienTech[tid]=0
		end
		local curLevel=self.allAlienTech[tid]
		if curLevel and curLevel>=maxLv then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_level_max"),30)
			do return 1 end
		end

	    local costTb=resourceConsume[curLevel+1]
	    local itemTb=FormatItem(costTb)
	    if itemTb and SizeOfTable(itemTb)>0 then
	    	for k,v in pairs(itemTb) do
                if v and v.key then
                	if v.type=="p" then
                		local id=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                		local pNum=bagVoApi:getItemNumId(id)
                		if pNum<v.num then
                			do return 2 end
                		end
            		elseif v.type=="u" then
		                if v.key=="gem" or v.key=="gems" then
		                	if playerVo["gems"]<v.num then
		                		do return 2 end
		                	end
		                elseif playerVo[v.key] then
		                	if playerVo[v.key]<v.num then
		                		do return 2 end
		                	end
		                end
		            elseif v.type=="o" then
		            	local id=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
		            	local num=tankVoApi:getTankCountByItemId(id)
		            	if num<v.num then
		            		do return 2 end
		            	end
		            elseif v.type=="r" then
		            	local zheNum=self:getZheNum()
		            	local num=self:getAlienResByType(v.key)
		            	if num<v.num*zheNum then
		            		do return 2 end
		            	end
            		end
                end
            end
	    end

		do return 0 end
	end
	return -1
end

-- 升级科技之后处理数据
function alienTechVoApi:upgradeTechDataProcess(alienData)

	if alienData then

		-- 更新异星道具数量
		if alienData.prop then
			self.alienResource=alienData.prop
		end

		-- 更新科技信息
		if alienData.info then
			self.allAlienTech = alienData.info
			-- for k,v in pairs(alienData.info) do
			-- 	self.allAlienTech[k] = v
			-- end
		end

		-- 更新生效的科技
		if alienData.used then
			self.usedAlienTech = alienData.used
			-- for k,v in pairs(alienData.used) do
			-- 	self.usedAlienTech[k]=v
			-- end
		end

		-- 更新异星buff
		if alienData.used1 then
			self.usedAlienBuff = alienData.used1
			-- for k,v in pairs(alienData.used1) do
			-- 	self.usedAlienBuff[k] = v
			-- end
		end

		-- 重新刷新改造普通坦克列表
		self.canTransformCommonTb={}
		-- 重新刷新改造特战坦克列表
		self.canTransformSpecialTb={}
	end

end

function alienTechVoApi:upgradeTech(tid,callback)
	if tid and self.allAlienTech then
		local upgradeStatus=self:canUpgradeTech(tid)
		if upgradeStatus==0 then
			local function alienUpgradeCallback(fn,data)
	            local ret,sData=base:checkServerData(data)
	            if ret==true then
	            	if sData.data and sData.data.alien then
	            		self:upgradeTechDataProcess(sData.data.alien)
		            	-- self:setTechData(sData.data.alien)
		            	-- alienTechVoApi:setFlag(0)

		            	if callback then
		            		callback()
		            	end

		            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_upgrade_success"),30)
		            end
	            end
			end
			socketHelper:alienUpgrade(tid,alienUpgradeCallback)
		else
			if upgradeStatus==1 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_level_max"),30)
			elseif upgradeStatus==2 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_material_not_enough"),30)
			end
		end
	end
end



function alienTechVoApi:getCanTransformTb(tankType,isShowAll)
	if tankType==1 or tankType==nil then
		if isShowAll and isShowAll==true then
			if self.allCanTransformCommonTb==nil or SizeOfTable(self.allCanTransformCommonTb)==0 then
				for k,v in pairs(alienTechCfg.talent) do
					local talentType=alienTechCfg.talent[k][alienTechCfg.keyCfg.talentType]
					if talentType==3 then
						local isOpen=self:getTechCurrVersionIsOpen(k)
						if isOpen==true then
							local tankId=alienTechCfg.talent[k][alienTechCfg.keyCfg.effectTroops]
							-- local tid=(tonumber(j) or tonumber(RemoveFirstChar(j)))
							-- if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
							-- 	table.insert(self.allCanTransformCommonTb,{j,k})
							-- 	if tankId and type(tankId)=="string" then
							-- 		table.insert(self.allCanTransformCommonTb,{tankId,k})
							-- 	end
							-- end
							if tankId and type(tankId)=="table" then
								for i,j in pairs(tankId) do
									local tid=(tonumber(j) or tonumber(RemoveFirstChar(j)))
									if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
										table.insert(self.allCanTransformCommonTb,{j,k})
									end
								end
							elseif tankId and type(tankId)=="string" then
								local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
								if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
									table.insert(self.allCanTransformCommonTb,{tankId,k})
								end
							end
						end
					end
				end
				-- local allTech=self:getAllAlienTech()
				-- for k,v in pairs(allTech) do
				-- 	if v and tonumber(v) and tonumber(v)>0 then
				-- 		local talentType=alienTechCfg.talent[k][alienTechCfg.keyCfg.talentType]
				-- 		if talentType==3 then
				-- 			local tankId=alienTechCfg.talent[k][alienTechCfg.keyCfg.effectTroops]
				-- 			local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
				-- 			if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
				-- 				if tankId and type(tankId)=="string" then
				-- 					table.insert(self.allCanTransformCommonTb,{tankId,k})
				-- 				end
				-- 			end
				-- 		end
				-- 	end
				-- end
				local function sortFunc(a,b)
					if a and b and a[1] and b[1] then
						local aid=(tonumber(a[1]) or tonumber(RemoveFirstChar(a[1])))
						local bid=(tonumber(b[1]) or tonumber(RemoveFirstChar(b[1])))
						-- if aid and bid then
						-- 	return aid<bid
						-- end
						if aid and bid and tankCfg[aid] and tankCfg[bid] and tankCfg[aid].sortId and tankCfg[bid].sortId then
							return tonumber(tankCfg[aid].sortId)<tonumber(tankCfg[bid].sortId)
						end
					end
				end
				table.sort(self.allCanTransformCommonTb,sortFunc)
			end
			return self.allCanTransformCommonTb
		else
			if self.canTransformCommonTb==nil or SizeOfTable(self.canTransformCommonTb)==0 then
				local allTech=self:getAllAlienTech()
				for k,v in pairs(allTech) do
					if v and tonumber(v) and tonumber(v)>0 then
						local talentType=alienTechCfg.talent[k][alienTechCfg.keyCfg.talentType]
						if talentType==3 then
							local tankId=alienTechCfg.talent[k][alienTechCfg.keyCfg.effectTroops]
							-- local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
							-- if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
							-- 	if tankId and type(tankId)=="string" then
							-- 		table.insert(self.canTransformCommonTb,{tankId,k})
							-- 	end
							-- end
							if tankId and type(tankId)=="table" then
								for i,j in pairs(tankId) do
									local tid=(tonumber(j) or tonumber(RemoveFirstChar(j)))
									if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
										table.insert(self.canTransformCommonTb,{j,k})
									end
								end
							elseif tankId and type(tankId)=="string" then
								local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
								if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==0 then
									table.insert(self.canTransformCommonTb,{tankId,k})
								end
							end
						end
					end
				end
				local function sortFunc(a,b)
					if a and b and a[1] and b[1] then
						local aid=(tonumber(a[1]) or tonumber(RemoveFirstChar(a[1])))
						local bid=(tonumber(b[1]) or tonumber(RemoveFirstChar(b[1])))
						-- if aid and bid then
						-- 	return aid<bid
						-- end
						if aid and bid and tankCfg[aid] and tankCfg[bid] and tankCfg[aid].sortId and tankCfg[bid].sortId then
							return tonumber(tankCfg[aid].sortId)<tonumber(tankCfg[bid].sortId)
						end
					end
				end
				table.sort(self.canTransformCommonTb,sortFunc)
			end
			return self.canTransformCommonTb
		end
	else
		if self.canTransformSpecialTb==nil or SizeOfTable(self.canTransformSpecialTb)==0 then
			local allTech=self:getAllAlienTech()
			if self:isAcOpen() == true then
				local curTb = self:getZheCfg()
				for m,n in pairs(curTb) do
					table.insert(self.canTransformTankIdTb,n)
				end
				for m,n in pairs(self.canTransformTankIdTb) do
					for k,v in pairs(alienTechCfg.talent) do
						if alienTechCfg.talent[k][alienTechCfg.keyCfg.talentType] == 3 then 
							local tankId=alienTechCfg.talent[k][alienTechCfg.keyCfg.effectTroops]

							if tankId and type(tankId) =="table" then
								for i,j in pairs(tankId) do
									local tid=(tonumber(j) or tonumber(RemoveFirstChar(j)))
									if j ==n  and tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==1 then
										table.insert(self.canTransformSpecialTb,{j,k})
									end
								end
							elseif  n == tankId then
								local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
								if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==1 then
									table.insert(self.canTransformSpecialTb,{n,k})
								end
							end
						end
					end
				end
			end
			for k,v in pairs(allTech) do
				if v and tonumber(v) and tonumber(v)>0 then
					local talentType=alienTechCfg.talent[k][alienTechCfg.keyCfg.talentType]
					if talentType==3 then
						local tankId=alienTechCfg.talent[k][alienTechCfg.keyCfg.effectTroops]
						-- local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
						-- if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==1 then
						-- 	if tankId and type(tankId)=="string" then
						-- 		table.insert(self.canTransformSpecialTb,{tankId,k})
						-- 	end
						-- end
						local isRepeatId =false
						if tankId and type(tankId)=="table" then
							for i,j in pairs(tankId) do
								local tid=(tonumber(j) or tonumber(RemoveFirstChar(j)))
								if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==1 then
									for kk,vv in pairs(self.canTransformSpecialTb) do
										if vv[1] == j then
											isRepeatId =true
										end
									end
									if isRepeatId ==false then
										table.insert(self.canTransformSpecialTb,{j,k})
									end
								end
								isRepeatId =false
							end
						elseif tankId and type(tankId)=="string" then
							local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
							if tankCfg[tid] and tankCfg[tid].isSpecial and tankCfg[tid].isSpecial==1 then
								for kk,vv in pairs(self.canTransformSpecialTb) do
									if vv[1] == tankId then
										isRepeatId =true
									end
								end
								if isRepeatId ==false then
									table.insert(self.canTransformSpecialTb,{tankId,k})
								end
							end
						end
					end
				end
			end
			local function sortFunc(a,b)
				if a and b and a[1] and b[1] then
					local aid=(tonumber(a[1]) or tonumber(RemoveFirstChar(a[1])))
					local bid=(tonumber(b[1]) or tonumber(RemoveFirstChar(b[1])))
					-- if aid and bid then
					-- 	return aid<bid
					-- end
					if aid and bid and tankCfg[aid] and tankCfg[bid] and tankCfg[aid].sortId and tankCfg[bid].sortId then
						return tonumber(tankCfg[aid].sortId)<tonumber(tankCfg[bid].sortId)
					end
				end
			end
			table.sort(self.canTransformSpecialTb,sortFunc)
		end
		return self.canTransformSpecialTb
	end
end

function alienTechVoApi:isInCanTransformTankIdTb(tankId)
	
	for k,v in pairs(self.canTransformTankIdTb) do
		-- print("v-----tankId",v,tankId)
		if v ==tankId then

			return true
		end
	end
	return false
end

function alienTechVoApi:getIsCanTransform(tankId,nums,isSpecial,sale)
	local result=true
	if isSpecial and isSpecial==true then
		local costReR1=tankCfg[tankId].upgradeMetalConsume
		local costReR2=tankCfg[tankId].upgradeOilConsume
		local costReR3=tankCfg[tankId].upgradeSiliconConsume
		local costReR4=tankCfg[tankId].upgradeUraniumConsume
		if playerVoApi:getR1()<(costReR1*nums*sale) then
			result=false
		end
		if playerVoApi:getR2()<(costReR2*nums*sale) then
			result=false
		end
		if playerVoApi:getR3()<(costReR3*nums*sale) then
			result=false
		end
		if playerVoApi:getR4()<(costReR4*nums*sale) then
			result=false
		end
	else
		local costReR4=tankCfg[tankId].alienUraniumConsume
		if playerVoApi:getR4()<(costReR4*nums*sale) then
			result=false
		end
	end

	local costProps=tankCfg[tankId].upgradePropConsume
	if costProps~="" and type(costProps)=="table" then
		for k,v in pairs(costProps) do
			local pid=v[1]
			local pNum=tonumber(v[2]) or 0
			local hasPNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pid)))
			if hasPNum<(pNum*nums) then
				result=false
			end
		end
	end

	local costTanks=tankCfg[tankId].upgradeShipConsume
	local costTankId=0
	local costTankNum=0
	if costTanks and costTanks~="" then
		costTankId=tonumber(Split(costTanks,",")[1]) or 0
		costTankNum=tonumber(Split(costTanks,",")[2]) or 0
		if costTankId>0 then
			local hasTankNum=tankVoApi:getTankCountByItemId(costTankId)
			if hasTankNum<(costTankNum*nums) then
				result=false
			end
		end
	end

	return result
end


--id tank的id：10001
function alienTechVoApi:getAlienAddAttr(id)
	--异星科技属性加成
    --精准,闪避,暴击,装甲,攻击力,生命值,暴击伤害增加,暴击伤害减少,防护,击破,增加技能等级,异星buff增加的攻击，异星buff增加的血量
    local accuracy,evade,crit,anticrit,dmg,maxhp,critDmg,decritDmg,armor,arp,skill,buffAttack,buffLife=0,0,0,0,0,0,0,0,0,0,0,0,0
    if base.alien==1 and base.richMineOpen==1 then
        local usedAlienTech=self:getUsedAlienTech()
        local tankid="a"..id
  --   	if alienTechCfg and alienTechCfg.tankRelationServer then
		-- 	for k,v in pairs(alienTechCfg.tankRelationServer) do
		-- 		if k==tankid then
		-- 			tankid=v
		-- 			break
		-- 		end
		-- 	end
		-- end
        if usedAlienTech and usedAlienTech[tankid] then
            for k,v in pairs(usedAlienTech[tankid]) do
                if v and type(v)=="string" and alienTechCfg.talent[v] and alienTechCfg.talent[v][alienTechCfg.keyCfg.value] then
                    local valueTb=alienTechCfg.talent[v][alienTechCfg.keyCfg.value]
                    local tLevel=alienTechVoApi:getTechLevel(v)
                    if valueTb and type(valueTb)=="table" and SizeOfTable(valueTb)>0 and tLevel>0 then
                        local value=valueTb[tLevel]
                        if value and type(value)=="table" and SizeOfTable(value)>0 then
                            require "luascript/script/config/gameconfig/abilityCfg"
                            for i,j in pairs(value) do
                                local tValue=tonumber(j)
                                if type(i)=="string" and abilityCfg[i] then
                                    skill=tValue
                                else
                                    if i==102 then
                                        accuracy=tValue
                                    elseif i==103 then
                                        evade=tValue
                                    elseif i==104 then
                                        crit=tValue
                                    elseif i==105 then
                                        anticrit=tValue
                                    elseif i==100 then
                                        dmg=tValue
                                    elseif i==108 then
                                        maxhp=tValue
                                    elseif i==110 then
                                        critDmg=tValue
                                    elseif i==111 then
                                        decritDmg=tValue
                                    elseif i==201 then
                                        armor=tValue
                                    elseif i==202 then
                                        arp=tValue
                                    end 
                                end
                            end
                        end
                    end
                end
            end
        end

        -- 如果该船身上的buff存在
	    if self.usedAlienBuff[tankid] then
	    	local buffId
	    	--- 遍历此船的所有buff
	    	for id,levelTab in pairs(self.usedAlienBuff[tankid]) do
	    		buffId = tonumber(id)
	    		-- 遍历此buff需要加成的等级
	    		for k,level in pairs(levelTab) do
	    			if buffId and alienTechCfg.subtree[buffId] and alienTechCfg.subtree[buffId].attr[level] then
	    				for attrName,attrVal in pairs(alienTechCfg.subtree[buffId].attr[level]) do
	                        if attrName==102 then
                                accuracy=accuracy+attrVal
                            elseif attrName==103 then
                                evade=evade+attrVal
                            elseif attrName==104 then
                                crit=crit+attrVal
                            elseif attrName==105 then
                                anticrit=anticrit+attrVal
                            elseif attrName==100 then
                                buffAttack=buffAttack+attrVal -- 异星buff增加攻击，不增加基础值，增加加成
                            elseif attrName==108 then
                                buffLife=buffLife+attrVal	-- 异星buff增加血量，不增加基础值，增加加成
                            elseif attrName==110 then
                                critDmg=critDmg+attrVal
                            elseif attrName==111 then
                                decritDmg=decritDmg+attrVal
                            elseif attrName==201 then
                                armor=armor+attrVal
                            elseif attrName==202 then
                                arp=arp+attrVal
                            end
	                    end
	    			end
	    		end
	    	end
	    end
    end
    return accuracy,evade,crit,anticrit,dmg,maxhp,critDmg,decritDmg,armor,arp,skill,buffAttack,buffLife
end

--异星科技增加技能点数
function alienTechVoApi:getAlienAddSkill(id)
	local abilityID=""
	local abilityLv=0
    if base.alien==1 and base.richMineOpen==1 then
        local addAbilityTb=self:getAddAbilityTb()
        if addAbilityTb and addAbilityTb["a"..id] then
            local techId=addAbilityTb["a"..id]
            if alienTechVoApi:getTechLevel(techId)>0 then
                if alienTechCfg and alienTechCfg.talent and alienTechCfg.talent[techId] and alienTechCfg.talent[techId][alienTechCfg.keyCfg.value] then
                    local valueTb=alienTechCfg.talent[techId][alienTechCfg.keyCfg.value]
                    for k,v in pairs(valueTb[1]) do
                        if abilityID==nil or abilityID=="" then
                            abilityID=k
                        end
                        abilityLv=tonumber(v)
                    end
                end
            end
        end
    end
    return abilityID,abilityLv
end

function alienTechVoApi:getAddAbilityTb()
	require "luascript/script/config/gameconfig/abilityCfg"
    if self.addAbilityTb==nil or SizeOfTable(self.addAbilityTb)==0 then
		for k,v in pairs(alienTechCfg.talent) do
			local valueTb=v[alienTechCfg.keyCfg.value]
			local isAdd=false
			if valueTb and SizeOfTable(valueTb)>0 then
				for i,j in pairs(valueTb) do
					if j and type(j)=="table" then
						for m,n in pairs(j) do
							if type(m)=="string" and abilityCfg and abilityCfg[m] then
								isAdd=true
							end
						end
					end
				end
			end
			if isAdd==true then
				-- local tank
				local effectTroops=v[alienTechCfg.keyCfg.effectTroops]
				if type(effectTroops)=="table" then
					-- tank=effectTroops[1]
					for m,n in pairs(effectTroops) do
						self.addAbilityTb[n]=k
						if alienTechCfg and alienTechCfg.tankRelationServer then
							for i,j in pairs(alienTechCfg.tankRelationServer) do
								if j==n then
									self.addAbilityTb[i]=k
								end
							end
						end
					end
				else
					-- tank=effectTroops
					self.addAbilityTb[effectTroops]=k
					if alienTechCfg and alienTechCfg.tankRelationServer then
						for i,j in pairs(alienTechCfg.tankRelationServer) do
							if j==effectTroops then
								self.addAbilityTb[i]=k
							end
						end
					end
				end
				-- self.addAbilityTb[tank]=k
				-- if alienTechCfg and alienTechCfg.tankRelationServer then
				-- 	for i,j in pairs(alienTechCfg.tankRelationServer) do
				-- 		if j==tank then
				-- 			self.addAbilityTb[i]=k
				-- 		end
				-- 	end
				-- end
			end
		end
	end
	return self.addAbilityTb
end

--获取要解锁的位置
function alienTechVoApi:getUnlockSlotIndex(tankId)
	local slotTb,totalPoint=self:getSlotByTank(tankId)
	if slotTb and SizeOfTable(slotTb)>0 then
		for i=1,6 do
			local techId=slotTb[i]
	        if techId and techId==-1 then
	        	return i
	        end
		end
	else
		return 3
	end
end

function alienTechVoApi:getAddAttrStr(attrType)
	if type(attrType)=="string" then
		require "luascript/script/config/gameconfig/abilityCfg"
        local name=abilityCfg[attrType][1].name
		return getlocal(name),1
	else
		return G_getPropertyStr(attrType),2
	end
end

function alienTechVoApi:getTechName(tid)
	return getlocal("alien_tech_name_"..tid)
end

function alienTechVoApi:getTechDesc(tid)
	local enableRequireTroopTypeLv=alienTechCfg.talent[tid][alienTechCfg.keyCfg.enableRequireTroopTypeLv]
	return getlocal("alien_tech_desc_t1",{enableRequireTroopTypeLv}),enableRequireTroopTypeLv
end



-------------以下军团赠送-------------

function alienTechVoApi:updateFriendData(sData)
	if sData and sData.data and sData.data.friendgift then
		self.giftAllList={}
		self.giftSendList={}
		self.giftAcceptList={}

		local friendData=sData.data.friendgift
		if(friendData.give)then
			for k,uid in pairs(friendData.give) do
				table.insert(self.giftSendList,uid)
			end
		end
		if(friendData.receive)then
			for k,uid in pairs(friendData.receive) do
				table.insert(self.giftAcceptList,uid)
			end
		end
		if(friendData.giftlist)then
			for k,tb in pairs(friendData.giftlist) do
				table.insert(self.giftAllList,tb)
			end
		end
		self.giftRequestFlag=true
	end
end
function alienTechVoApi:initFriend(callback)
	if(base.serverTime<self.giftExpireTime)then
		if(callback)then
			callback()
		end
	else
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self:updateFriendData(sData)
				self.giftExpireTime=math.min(base.serverTime + 900,self:getNextGiftRefreshTime())
				if(callback)then
					callback()
				end
			end
		end
		socketHelper:alienGift("init",nil,onRequestEnd)
	end
end

function alienTechVoApi:getNextGiftRefreshTime()
	local todayExpire=G_getWeeTs(base.serverTime)+alienTechCfg.giftRefreshTime*3600
	if(base.serverTime<todayExpire)then
		return todayExpire
	else
		return todayExpire + 86400
	end
end

function alienTechVoApi:checkGiftExpired()
	if(base.serverTime>=self.giftExpireTime)then
		return true
	else
		return false
	end
end

--处理后台推送, 有好友给用户送了礼物
--param userData: 赠送礼物的玩家数据
function alienTechVoApi:receiveGift(userData)
	local giftVo = nil
	--G_dayin(userData)
	if userData.data then
		giftVo = {}
		giftVo[1] = userData.data[1]
		giftVo[2] = userData.ts
		giftVo[3] = userData.data[2]
		giftVo[4] = userData.data[3]
	end
	if giftVo then
		table.insert(self.giftAllList,giftVo)
		eventDispatcher:dispatchEvent("alien.gift.refresh")
	end
end

function alienTechVoApi:getAllGift()
	return self.giftAllList
end

function alienTechVoApi:getGiftSend()
	return self.giftSendList
end

function alienTechVoApi:getGiftAccept()
	return self.giftAcceptList
end

--检查今天是否已经赠送过该好友礼物
--param uid: 要检测的uid
function alienTechVoApi:checkHasSend(uid)
	for k,v in pairs(self.giftSendList) do
		if(tonumber(v)==tonumber(uid))then
			return true
		end
	end
	return false
end

--检查今天是否已经收取过好友礼物
--param uid: 要检测的uid
function alienTechVoApi:checkHasAccept(uid)
	for k,v in pairs(self.giftAcceptList) do
		if(tonumber(v)==tonumber(uid))then
			return true
		end
	end
	return false
end

--检查该好友今天是否给自己送过礼物
--param uid: 要检测的uid
function alienTechVoApi:checkHasGift(uid)
	for k,v in pairs(self.giftAllList) do
		if(tonumber(v[1])==tonumber(uid))then
			return true
		end
	end
	return false
end

--向指定好友送礼
function alienTechVoApi:sendGift(uid,callback)
	if uid and self:checkHasSend(uid)==false then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self:updateFriendData(sData)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_send_success"),30)
				if(callback)then
					callback()
				end
			end
		end
		local uidTb={uid}
		socketHelper:alienGift("give",uidTb,onRequestEnd)
	end
end

--收取指定好友的礼物
function alienTechVoApi:acceptGift(uid,callback)
	if uid and self:checkHasGift(uid)==true and self:checkHasAccept(uid)==false then
		if self:isAcceptNumMax()==false then
			local function onRequestEnd(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					self:updateFriendData(sData)

					if sData and sData.data and sData.data.giftreward then
						local giftreward=sData.data.giftreward or {}
						if giftreward and SizeOfTable(giftreward)>0 then
							local rewardTb=giftreward[1] or {}
							if rewardTb and rewardTb[1] and rewardTb[2] then
								local memUid=rewardTb[1]
								local reward=rewardTb[2]
								if memUid and reward and SizeOfTable(reward)>0 then
									local award=FormatItem(reward)
									for k,v in pairs(award) do
										G_addPlayerAward(v.type,v.key,v.id,v.num)
									end

									local memName=""
									local memTab=self:getAllGift()
									for k,v in pairs(memTab) do
										if v and v[1] and tonumber(v[1])==tonumber(memUid) then
											memName= v[3]
										end
									end
									local awardStr=G_showRewardTip(award,false,true)
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_accept_gift",{memName,awardStr}),30)
								end
							end
						end
					end

					if(callback)then
						callback()
					end
				end
			end
			local uidTb={uid}
			socketHelper:alienGift("receive",uidTb,onRequestEnd)
		end
	end
end

--向所有好友送礼
function alienTechVoApi:sendAllGift(callback)
	local uidTb=self:sendAllUidTb()
	if uidTb and SizeOfTable(uidTb)>0 then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self:updateFriendData(sData)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_send_success"),30)
				if(callback)then
					callback()
				end
			end
		end
		socketHelper:alienGift("give",uidTb,onRequestEnd)
	end
end

--收取所有好友的礼物
function alienTechVoApi:acceptAllGift(callback)
	if self:isAcceptNumMax()==false then
		local uidTb=self:acceptAllUidTb()
		if uidTb and SizeOfTable(uidTb)>0 then
			local function onRequestEnd(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					self:updateFriendData(sData)

					local rewardStr=""
					if sData and sData.data and sData.data.giftreward then
						local giftreward=sData.data.giftreward
						if giftreward and SizeOfTable(giftreward)>0 then
							for k,v in pairs(giftreward) do
								if v and v[1] and v[2] and SizeOfTable(v[2])>0 then
									local memUid=v[1]
									local reward=v[2]
									local award=FormatItem(reward)
									for m,n in pairs(award) do
										G_addPlayerAward(n.type,n.key,n.id,n.num)
									end

									local memName=""
									local memTab=self:getAllGift()
									for k,v in pairs(memTab) do
										if v and v[1] and tonumber(v[1])==tonumber(memUid) then
											memName= v[3]
										end
									end
									local awardStr=G_showRewardTip(award,false,true)
									local str=getlocal("alien_tech_accept_gift",{memName,awardStr})
									if rewardStr=="" then
										rewardStr=str
									else
										rewardStr=rewardStr.."\n"..str
									end
								end
							end
							-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr,30)
						end
					end

					if(callback)then
						callback(rewardStr)
					end
				end
			end
			socketHelper:alienGift("receive",uidTb,onRequestEnd)
		end
	end
end

--收取数量是否达到上限
function alienTechVoApi:isAcceptNumMax()
	if self.giftAcceptList then
		if SizeOfTable(self.giftAcceptList)<alienTechCfg.rewardlimit then
			return false
		end
		return true
	end
	return false
end

--是否能赠送全部
function alienTechVoApi:sendAllUidTb()
	local uidTb={}
	local memTab = self:getFriendData()
	local flag=self:getGiftRequestFlag()
	if memTab and SizeOfTable(memTab)>0 and flag==true then
		for k,v in pairs(memTab) do
			if v.noSend~=true and self:checkHasSend(v.uid)==false then
				table.insert(uidTb,v.uid)
			end
		end
	end
	return uidTb
end

--是否能接受全部
function alienTechVoApi:acceptAllUidTb()
	local uidTb={}
	local acceptNum=0
	if self.giftAcceptList then
		acceptNum=SizeOfTable(self.giftAcceptList)
	end
	local memTab = self:getFriendData()
	local flag=self:getGiftRequestFlag()
	if memTab and SizeOfTable(memTab)>0 and flag==true then
		for k,v in pairs(memTab) do
			if self:checkHasGift(v.uid)==true and self:checkHasAccept(v.uid)==false then
				if acceptNum+SizeOfTable(uidTb)<alienTechCfg.rewardlimit then
					table.insert(uidTb,v.uid)
				end
			end
		end
	end
	return uidTb
end

-- 是否有未领取的礼物
function alienTechVoApi:checkHasCanAccept()
	-- 未领取的数量
	local canAcceptNum = 0
	-- 所有收到的礼物
	local giftList = self:getAllGift()
	-- 已经接受的礼物
	local receiveList = self:getGiftAccept()
	if receiveList and SizeOfTable(receiveList)>=10 then
		return canAcceptNum
	end
	for k,v in pairs(giftList) do
		local bRet = true
		for kk,vv in pairs(receiveList) do
			if v[1]==vv then
				bRet = false
			end
		end
		if bRet==true then
			canAcceptNum = canAcceptNum + 1
		end
	end
	return canAcceptNum
end

-------------以上军团赠送-------------

--根据技能判断，是否显示xx改坦克
function alienTechVoApi:getIsShowTankGaiBySid(techId)
	if techId then
		if alienTechCfg and alienTechCfg.talent and alienTechCfg.talent[techId] then
			local techCfg=alienTechCfg.talent[techId]
			local talentType=techCfg[alienTechCfg.keyCfg.talentType]
			if talentType and talentType~=3 and techCfg[alienTechCfg.keyCfg.effectTroops] then
				local tanks={}
				local effectTroops=G_clone(techCfg[alienTechCfg.keyCfg.effectTroops])
				if type(effectTroops)=="string" then
					tanks={effectTroops}
				else
					tanks=effectTroops
				end
				local isShowGai,tankGaiId=self:getIsShowTankGai(tanks)
				if isShowGai==true and tankGaiId then
					return true,tankGaiId
				end
			end
		end
	end
	return false
end
--根据坦克判断，是否显示xx改坦克 tanks={"a10001","a10002"}
function alienTechVoApi:getIsShowTankGai(tanks)
	if tanks and SizeOfTable(tanks)>0 then
		if alienTechCfg and alienTechCfg.tankRelationServer then
			for k,v in pairs(alienTechCfg.tankRelationServer) do
				local id=(tonumber(k) or tonumber(RemoveFirstChar(k)))
				if id<50000 then
					for m,n in pairs(tanks) do
						if v and v==n then
							if id and tankCfg[id] and self:getIsShowTank({k})==true then
								return true,k
							end
						end
					end
				end
			end
		end
	end
	return false
end

-- 所有能还原的精英坦克
function alienTechVoApi:getAllReductionTank()
	local allTank = tankVoApi:getAllTanks()
	local allReductionTank = {}

	-- for k,v in pairs(allTank) do
	-- 	if G_pickedList(tonumber(k))~=tonumber(k) then
	-- 		table.insert(allReductionTank,{k,v[1]})
	-- 	end
	-- end
	local function sortFunc(a,b)
		local aid=(tonumber(a[1]) or tonumber(RemoveFirstChar(a[1])))
		local bid=(tonumber(b[1]) or tonumber(RemoveFirstChar(b[1])))
		return aid<bid
	end
	table.sort(allReductionTank,sortFunc)

	return allReductionTank
end

function alienTechVoApi:isCanGatherAlienRes()
	local gatherFlag=false
	local myLv=playerVoApi:getPlayerLevel()
	if base.alien==1 and base.landFormOpen==1 and myLv>=alienTechCfg.openlevel then
		gatherFlag=true
	end
	return gatherFlag
end

function alienTechVoApi:getAlienGatherUpByType(resType)
	local max=0
	if resType then
	    local acVo = activityVoApi:getActivityVo("alienbumperweek")
	    local vo=activityVoApi:getActivityVo("yichujifa")
	    local maxLv=alienTechCfg.resource[resType].maxLv
	    max=maxLv*playerVoApi:getPlayerLevel()
        local baseMax =  max
	    local addUpp=0
	    if vo and activityVoApi:isStart(vo)==true then
	        addUpp=acImminentVoApi:getUpperLimit()/100*max
	    end
	    if acVo and activityVoApi:isStart(acVo)==true then
	        local rate = acAlienbumperweekVoApi:getResRate()
	        max=max*rate
	    end

	    local warStatueBuff=0 --战争塑像的加成
	    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("alienCollectLimit")
	    warStatueBuff=skillBuff.alienCollectLimit or 0
	    if warStatueBuff>0 then
	      warStatueBuff=baseMax*warStatueBuff
	      addUpp=addUpp+warStatueBuff
	    end
	    
	    if addUpp>0 then
	        max=max+addUpp
	    end

	    local buffData25 = G_findBuffData("b25")
	    if buffData25 then
	        max=max+baseMax*buffData25.rate
	    end
	end
    
    return max
end

-- 显示异星商店的dialog
function alienTechVoApi:showAlienShopDialog(layerNum)
	if base.mergedShopSwitch == 1 then
		allShopVoApi:showAllPropDialog(layerNum,"alien")
	else
		require "luascript/script/game/scene/gamedialog/alienTechDialog/alienShopDialog"
	    local td = alienShopDialog:new()
	    local tbArr = {} 
	    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_mystery_shop_name"),true,layerNum)
	    sceneGame:addChild(vd,layerNum)
	end
end

-- 距离下次刷新的剩余时间
function alienTechVoApi:getAutoRefreshLeftTime()
	local time = 0
	local leftTime = -1
	for k,v in pairs(alienShopCfg.refreshTime) do
		time = G_getWeeTs(self.alienShopLastRefreshTime) + v[1]*3600 + v[2]*60
		if base.serverTime<=time then
			leftTime = time - base.serverTime
			do return leftTime end
		end
	end
	return leftTime
end

-- 获取商店数据
function alienTechVoApi:getAlienShopData()
	if self.alienShopData==nil then
		self.alienShopData = {}
	end
	return self.alienShopData
end

-- 获取商店购买次数
function alienTechVoApi:getShopBuyRefreshTimes()
	return self.alienBuyRefreshTimes
end

-- 请求异星商店的商品数据
-- flag:请求类型  1：自动刷新   2：主动刷新（扣钻石）   3：购买物品
-- cellIndex:货柜index 1~6
-- shelfIndex:货品的index
function alienTechVoApi:requestAlienShopData(flag,callback,cellIndex,shelfIndex)
	local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	-- 接收数据
        	if sData.data and sData.data.alien and sData.data.alien.shop then
        		if sData.data.alien.prop then
        			self.alienResource = sData.data.alien.prop
        		end
        		local shopData = sData.data.alien.shop
        		-- 购买刷新的次数
        		if shopData.buycnt then
        			self.alienBuyRefreshTimes = tonumber(shopData.buycnt)
        		end
        		-- 当前商店的版本，用于取配置
        		local shopIndex = 1
        		if shopData.ver then
        			shopIndex = tonumber(shopData.ver)
        		end
        		-- 更新最近一次刷新的时间戳
        		if shopData.ts then
        			self.alienShopLastRefreshTime = tonumber(shopData.ts)
        		end
        		-- 货品列表
        		if shopData.list then
        			-- 所有货品数据
        			self.alienShopData = {}
        			-- 一个版本的商店配置
        			local shopCfg = alienShopCfg.reward[shopIndex]
        			if shopCfg then
	        			-- 一个货柜格子的配置
	        			local shelfCfg
	        			-- 货品在配置中的index
	        			local shelfIdx
	        			-- 一件货品的所有数据
	        			local propVo
	        			-- list里面的table:  s=购买状态   r=货品索引   rate=倍率
        				for cellIdx,dataTb in  pairs(shopData.list) do
	        				shelfIdx = tonumber(dataTb.r)
	        				shelfCfg = shopCfg[alienShopCfg.allShelfs[cellIdx]]
	        				propVo = FormatItem(shelfCfg.clientPool[shelfIdx])
	        				propVo = propVo[1]
	        				if propVo then
		        				-- 倍率
		        				propVo.rate = tonumber(dataTb.rate)
		        				-- 购买状态
		        				propVo.status = tonumber(dataTb.s)
		        				-- 价格
		        				propVo.price = shelfCfg.price[shelfIdx]
		        				-- 货柜index
		        				propVo.shelfIndex = shelfIdx
		        				-- 价格类型
		        				propVo.priceType = shelfCfg.priceType
		        				table.insert(self.alienShopData,propVo)
		        			end
	        			end
	        		else
	        			print("商店货品的配置 为空",shopIndex)
        			end
        		end
        	end
            callback()
        end
    end
    socketHelper:alienShopRefresh(flag,onRequestEnd,cellIndex,shelfIndex)
end

function alienTechVoApi:tick()
	if self:getAutoRefreshLeftTime()==0 then
		eventDispatcher:dispatchEvent("alienShop.refresh")
	end
end

-- 获取互赠列表，包括军团成员与好友，好友：双项好友=可以互相赠送； 单项好友：玩家加别人=(只能给别人赠送，不能收取) 别人加玩家并赠送了礼物，则玩家只能领取，不能赠送
function alienTechVoApi:getFriendData()
	local selfUid = playerVoApi:getUid()
	-- 先获取军团成员
	local fData = allianceMemberVoApi:getMemberTab() or {}
	-- 遍历军团成员的时候，保存自己的索引，移除掉自己
	local removeIndex = nil 
	for k,v in pairs(fData) do
		if(tonumber(v.uid)==tonumber(selfUid))then
			removeIndex = k
			do break end
		end
	end
	-- 移除掉自己
	if removeIndex then
		table.remove(fData,removeIndex)
	end

	-- 以uid为索引存储此数据在fData中的索引，便于添加好友的时候判断是否已存在
	local flagTb = {} 
	-- 当前的数量,为了记录好友数据在table内的index
	removeIndex = 0
	for k,v in pairs(fData) do
		removeIndex = removeIndex + 1
		flagTb[tostring(v.uid)] = removeIndex
	end

	-- 添加好友
	local friendData = friendMailVoApi:getFriendTb()
	for k,v in pairs(friendData) do
		if flagTb[tostring(v.uid)]==nil and G_checkIsSameString(v.uid, selfUid) == false then
			table.insert(fData,v)
			removeIndex = removeIndex + 1
			flagTb[tostring(v.uid)] = removeIndex
		end
	end

	-- 添加收到的礼物列表，显示非好友的玩家赠送的礼物，需要筛选掉军团与好友的
	local giftList = self:getAllGift()
	for k,v in pairs(giftList) do
		if flagTb[tostring(v[1])]==nil and G_checkIsSameString(v[1], selfUid) == false then
			local vo = {}
			vo.uid = v[1] -- uid
			vo.name = v[3] -- 昵称
			vo.level = v[4] -- 等级
			vo.noSend = true -- 非玩家不可赠送的标记
			table.insert(fData,vo)
			removeIndex = removeIndex + 1
			flagTb[tostring(v[1])] = removeIndex
		end
	end 
	
	-- 移除掉已经领取的非好友赠送的礼物
	local receiveTb = self:getGiftAccept() 
	for k,v in pairs(receiveTb) do
		removeIndex = flagTb[tostring(v)]
		if removeIndex~=nil then
			if fData[removeIndex] and fData[removeIndex].noSend==true then
				table.remove(fData,removeIndex)
			end
		end
	end

	return fData
end

function alienTechVoApi:getFriendRequest(callback)
	local cmd="alien.gift"
	local params={action="init"}
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:updateFriendData(sData)
			if callback then
				callback()
			end
		end
	end
	local callback=onRequestEnd
	return cmd,params,callback
end

function alienTechVoApi:getGiftRequestFlag()
	return self.giftRequestFlag
end

function alienTechVoApi:acceptAllGiftHandler()
	local function callback(rewardStr)
		if rewardStr and rewardStr~="" then
			smallDialog:showTableViewSure("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),rewardStr,true,8,nil,true)
		end
	end
	self:acceptAllGift(callback)
end

-- 是否有异星科技可以升级
function alienTechVoApi:isCanUpdate()

	local treeCfg=self:getTreeCfg()
	if treeCfg and SizeOfTable(treeCfg)>0 then
	else
		do return false end
	end
	local allTech=self:getAllAlienTech()
	for k,v in pairs(treeCfg) do
		local tech=v.tech
		for kk,vv in pairs(tech) do
			if vv~=0 then
				local tCfg=alienTechCfg.talent[vv]
				local maxLv=tCfg[alienTechCfg.keyCfg.maxLv]
				local curLv=allTech[vv] or 0
				if curLv<maxLv then
					return false
				end
			end
		end
	end
	return true
	
end

--判断某兵种是否可以重置所有异星科技
function alienTechVoApi:checkIfCanReset(selectIndex,tankIndex)
	local treeCfg = self:getTreeCfg()
	local cfg=treeCfg[selectIndex]
	local tPoint=self:getPointByTypeIndex(selectIndex,tankIndex)
	local nextPoint = 0
	if SizeOfTable(cfg.desc) > tankIndex then
		nextPoint = self:getPointByTypeIndex(selectIndex,tankIndex + 1)
	end
	if tPoint > 0 and nextPoint == 0 then
        return true
    end
	return false
end

--重置返还比例
function alienTechVoApi:resetReturnRatio()
	return alienTechCfg.reset.rate
end

--某兵种所有异星科技重置返还的材料
function alienTechVoApi:resetGetProp(selectIndex,tankIndex)
	local totalRes = {}

	local treeCfg = self:getTreeCfg()
	local cfg=treeCfg[selectIndex]

	local subTreeId = cfg.subtreeId[tankIndex]

	local subTreeCfg = alienTechCfg.subtree[subTreeId]

	local ratio = self:resetReturnRatio()

	for k,v in pairs(subTreeCfg.tech) do--遍历该科技树上所有的科技
		if v ~= 0 then
			local techLv = self:getTechLevel(v)
			if techLv > 0 then --计算所有升级过的科技消耗的资源
				local tCfg=alienTechCfg.talent[v]
				local resourceConsume=tCfg[alienTechCfg.keyCfg.resourceConsume]
				for i=1,techLv do--计算该科技升级消耗的所有资源
					if resourceConsume[i] then
						for rType,rTable in pairs(resourceConsume[i]) do
						    if totalRes[rType] == nil then
						    	totalRes[rType] = {}
						    end

						    for rk,rv in pairs(rTable) do
	                         	if totalRes[rType][rk] then
	                                totalRes[rType][rk] = totalRes[rType][rk] + rv * ratio
	                         	else
	                                totalRes[rType][rk] = rv * ratio
	                         	end
	                         end 
						end
					end
				end
			end
		end
	end


	for tType,tTable in pairs(totalRes) do
		if tTable then
		    for tk,tv in pairs(tTable) do
		    	if tv and tv > 0 then
			    	totalRes[tType][tk] = math.floor(tv)
			    end
	        end
	    end 
	end

	return FormatItem(totalRes)
end

--获取重置消耗的钻石数
function alienTechVoApi:getResetCost(selectIndex,tankIndex)
	local treeCfg = self:getTreeCfg()
	local cfg=treeCfg[selectIndex]

	return cfg.cost[tankIndex]
end

function alienTechVoApi:clear()
    self:clearTechData()
    self.pointTb={}
	self.treeCfg={}
    self.flag=-1
    self.canTransformCommonTb={}
	self.canTransformSpecialTb={}
	self.allCanTransformCommonTb={}
	self.canTransformTankIdTb = {}
	self.produceSpeedUpTb={}
	self.addAbilityTb={}
	self.alienResource={}
	self.alienDailyResource={}
	self.resFlag=1
	self.resDailyFlag=1

	self.giftExpireTime=0
	self.giftAllList={}
	self.giftSendList={}
	self.giftAcceptList={}
	self.usedAlienBuff = {}
	self.alienShopData = {}
	self.alienShopLastRefreshTime = 0
	self.alienBuyRefreshTimes = 0
	
	self.giftRequestFlag=false
end

