-- 异星武器  神秘探索相关的voapi
alienWeaponExploreVoApi=
{	
	unlock = 0, -- 解锁的海域关键量，通过此数字计算出已解锁的海域与难度
	selectSea = nil, -- 神秘探索已经选择的大海域
	selectDiff = nil, -- 神秘海域选择的难度
	leftExploreNum = 0, -- 神秘海域剩余探索次数
	buyNum = 0, -- 海域中海岛的已经探索次数
	resetTime = nil, -- 重置时间戳
	bossState = 0, -- boss状态
	bossId = 0, -- 当前bossId
	bossDeadNum = 0, -- 当前boss被消灭的次数
	islandList = {}, -- 海岛详细信息
	fixLayerNum = 4, -- 神秘探索所有大界面的layerNum,防止超过battleScene
	exploreShowExp = true, -- 神秘海域探索时是否显示经验  每日零点重置
}  

function alienWeaponExploreVoApi:clear()
	self.unlock = 0
	self.selectSea = nil
	self.selectDiff = nil
	self.leftExploreNum = 0
	self.buyNum = 0
	self.resetTime = nil
	self.bossState = 0
	self.bossId = 0
	self.bossDeadNum = 0
	self.islandList = {}
	self.fixLayerNum = 4
	self.exploreShowExp = true
end

-- 同步数据统一接口
function alienWeaponExploreVoApi:initData(data)

	-- 当前解锁的最大海域id
    if data.unlock then
        self.unlock = tonumber(data.unlock)
    else
    	-- 判断第一个海域的限制玩家等级
    	local needPlayerLv = alienWeaponSecretSeaCfg.unlockLevel[1]
        if playerVoApi:getPlayerLevel()>=needPlayerLv then
        	self.unlock = 1
    	end
    end

    -- 当前攻打bossid与已经攻打boss的次数
    if data.psea then
    	self.bossId = tonumber(data.psea[1])
    	self.bossDeadNum = tonumber(data.psea[2])
    else
    	self.bossId = self.unlock
    	self.bossDeadNum = 0
    end

    -- 默认值剩余次数
	self.leftExploreNum = alienWeaponSecretSeaCfg.freeNum
	local enum = data.enum
	if enum then
		-- 剩余的探索次数
		self.leftExploreNum = enum[1] or self.leftExploreNum
		-- 已经购买的次数
		self.buyNum = enum[2] or 0
		-- 重置时间戳
		self.resetTime = enum[3] or nil
	end

    local seaData = data.sea
    if seaData==nil then
    	do return end
    end
	-- 选择的海域
	if seaData.chap then
		self.selectSea = tonumber(seaData.chap)
	end

	-- 选择的难度
	if seaData.type then
		self.selectDiff = tonumber(seaData.type)
	end 

	-- 海岛关卡详细信息
	if seaData.l then
		self.islandList = seaData.l
	end

	-- boss状态
	if seaData.boss then
		self.bossState = tonumber(seaData.boss)
	end

	-- 获取神秘探索是否显示经验
	self:loadExploreShowExp()
end

-- 获取当前解锁的最大海域id
function alienWeaponExploreVoApi:getUnlockSea()
    local unlockSea = 0
    if self.unlock and alienWeaponSecretSeaCfg.difficult then
    	unlockSea = math.ceil(self.unlock/alienWeaponSecretSeaCfg.difficult)
    end
	return unlockSea
end

-- 获取seaId海域的解锁难度
function alienWeaponExploreVoApi:getSeaUnlockDiff(seaId)
	-- 当前解锁的最大海域
	local unlockSea = self:getUnlockSea()
	-- 难度等级
	local diffLv = 0
	-- 小于当前最大海域的，最大难度都解锁
	if seaId<unlockSea then
		diffLv = alienWeaponSecretSeaCfg.difficult or 3
	elseif seaId==unlockSea then
		diffLv = self.unlock%alienWeaponSecretSeaCfg.difficult
		diffLv = diffLv==0 and alienWeaponSecretSeaCfg.difficult or diffLv
	end
	return diffLv
end

-- 当前难度还需要完全探索前一个难度几次
function alienWeaponExploreVoApi:getNeedExploreNum(seaId,diffLv)
	-- 此海域boss需要消灭几次开启下个难度
	local needBossNum = 0
	if seaId~=self:getUnlockSea() then
		needBossNum = alienWeaponSecretSeaCfg.unlockAttackNum[seaId-1] or 5
		if self:getSeaUnlockDiff(seaId-1)==alienWeaponSecretSeaCfg.difficult then
			needBossNum = needBossNum - self.bossDeadNum
		end
	else
		needBossNum = alienWeaponSecretSeaCfg.unlockAttackNum[seaId] or 5
		if diffLv and diffLv==(self:getSeaUnlockDiff(seaId)+1) then
			needBossNum = needBossNum - self.bossDeadNum
		end
	end
	needBossNum = needBossNum<0 and 0 or needBossNum
	return needBossNum
end

-- 设置当前选择的海域
function alienWeaponExploreVoApi:setSelectSea(seaId)
	self.selectSea = seaId
end

-- 获取当前选择的海域
function alienWeaponExploreVoApi:getSelectSea()
	return self.selectSea
end

-- 设置当前选择的海域难度
function alienWeaponExploreVoApi:setSelectDiff(level)
	self.selectDiff = level
end

-- 获取当前选择的海域难度
function alienWeaponExploreVoApi:getSelectDiff()
	return self.selectDiff
end

-- 设置神秘海域剩余探索次数
function alienWeaponExploreVoApi:setLeftExploreNum(num)
	self.leftExploreNum = num
end

-- 获取神秘海域剩余探索次数
function alienWeaponExploreVoApi:getLeftExploreNum()
	return self.leftExploreNum
end

-- 设置购买探索的次数
function alienWeaponExploreVoApi:setBuyNum(num)
	self.buyNum = num
end

-- 获取购买探索的次数
function alienWeaponExploreVoApi:getBuyNum()
	return self.buyNum
end

-- 设置重置时间戳
function alienWeaponExploreVoApi:setResetTime(time)
	self.resetTime = time
end

-- 获取重置时间戳
function alienWeaponExploreVoApi:getResetTime()
	return self.resetTime
end

-- 获取当前海域内的海岛列表
function alienWeaponExploreVoApi:getIslandList()
	return self.islandList
end

-- 获取层级
function alienWeaponExploreVoApi:getFixLayerNum()
	return self.fixLayerNum
end

-- 是否需要重置数据
function alienWeaponExploreVoApi:checkResetData()
	-- 时间戳为空，则不需要拉数据
	if self.resetTime==nil then
		do return end
	end
	-- 是否为今天
	if G_isToday(self.resetTime)==false then
		-- self:requestTradeData()
	end
end

-- boss是否被消灭  fasle未消灭
function alienWeaponExploreVoApi:checkBossState()
	if self.bossState==2 then
		return true
	else
		return false
	end
end

-- 是否可以领取章节奖励
function alienWeaponExploreVoApi:checkChapterReward()
	-- 如果boss未消灭，则不可领取
	if self:checkBossState()==false then
		return false
	end
	if self:getLeftLandNum()>0 then
		return false
	end
	return true
end

-- 初始化神秘探索的数据
function alienWeaponExploreVoApi:requestExploreData(callback)
	local function initCallBack(fn,data)
        G_cancleLoginLoading()
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
        	if callback then
        		callback()
        	end
        end
	end
    G_showLoginLoading()
	socketHelper:alienWeaponExploreInit(initCallBack)
end

-- 选择海域与难度
function alienWeaponExploreVoApi:selectSeaAndDifficult(callback,seaId,diffLevel)
	local function selectSeaCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
        	if callback then
        		callback()
        	end
        end
	end
	socketHelper:alienWeaponExploreSelectSea(selectSeaCallBack,seaId,diffLevel)
end

-- 探索海岛
function alienWeaponExploreVoApi:exploreIsland(callback,islandId,useGems)
	local function selectSeaCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
        	local addExp = sData.data.addexp
        	if addExp then
        		addExp = tonumber(addExp)
        		alienWeaponVoApi:setExp(alienWeaponVoApi:getExp()+addExp)
        	end
			local otherReward
			if sData.data.rewards then
				otherReward = sData.data.rewards
			end
        	if callback then
        		callback(addExp, otherReward)
        	end
        end
	end
	socketHelper:alienWeaponExploreIsland(selectSeaCallBack,islandId,useGems)
end

-- 攻击boss
function alienWeaponExploreVoApi:exploreBossBattle(callback,troopInfo)
	local function attackBossCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
            if sData.data~=nil and sData.data.report and SizeOfTable(sData.data.report)>0 then
                local dateTb={}
                dateTb.data={}
                dateTb.data.report=sData.data.report
                dateTb.battleType=9
                battleScene:initData(dateTb)
                -- 如果有战利品，则增加战利品
	            if sData.data.report and sData.data.report.r and sData.data.report.r~=(-1) then
	            	local reward = FormatItem(sData.data.report.r)
	            	for k,v in pairs(reward) do
	            		G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
	            	end
	            end
            end
        	if callback then
        		callback()
        	end
        end
    end
    socketHelper:alienWeaponExploreBossBattle(attackBossCallBack,troopInfo)
end

-- 重置海域
function alienWeaponExploreVoApi:exploreResetSea(callback)
	local function resetCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
        	-- 清理当前选择的海域
			self:setSelectSea(nil)
			-- 清理当前选择的海域难度
			self:setSelectDiff(nil)
        	if callback then
        		callback()
        	end
        end
	end
	socketHelper:alienWeaponExploreExitSea(resetCallBack)
end

-- 领取章节奖励
function alienWeaponExploreVoApi:exploreChapterReward(callback)
	local function getRewardCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data.alienweapon and sData.data.alienweapon.sinfo then
        		self:initData(sData.data.alienweapon.sinfo)
        	end
        	-- 清理当前选择的海域
			self:setSelectSea(nil)
			-- 清理当前选择的海域难度
			self:setSelectDiff(nil)
        	local reward = nil
        	if sData.data.reward then
        		reward = FormatItem(sData.data.reward)
        		for k,v in pairs(reward) do
            		G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
            	end
        	end 
        	if callback then
        		callback(reward)
        	end
        else 
        	if callback then
        		callback()
        	end
        end
	end
	socketHelper:alienWeaponExploreChapterReward(getRewardCallBack)
end

-- 打开神秘海域面板
function alienWeaponExploreVoApi:showAlienWeaponExploreDialog(needRequest)
	local function openDialog()
		local selectSeaId = self:getSelectSea()
		if selectSeaId~=nil then
			self:showExploreIslandDialog(selectSeaId)
		else
			require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponExploreDialog"
		    local td = alienWeaponExploreDialog:new()
		    local tbArr={}
		    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alienWeapon_explore_title"),true,alienWeaponExploreVoApi:getFixLayerNum())
		    sceneGame:addChild(vd,alienWeaponExploreVoApi:getFixLayerNum())
		end
	end
	if needRequest==true then
		self:requestExploreData(openDialog)
	else
		openDialog()
	end
end

-- 进入海域，等待选择海岛探索
function alienWeaponExploreVoApi:showExploreIslandDialog(selectSeaId)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponExploreIslandDialog"
	local td = alienWeaponExploreIslandDialog:new(selectSeaId)
	local tbArr={}
	local titleStr = getlocal("alienWeapon_explore_sea_name_"..selectSeaId)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,titleStr,true,alienWeaponExploreVoApi:getFixLayerNum())
	sceneGame:addChild(dialog,alienWeaponExploreVoApi:getFixLayerNum())
end

-- 获取神秘海域探索时是否提示经验面板
function alienWeaponExploreVoApi:getExploreShowExp()
	return self.exploreShowExp
end

-- 设置神秘海域探索时是否提示经验面板
function alienWeaponExploreVoApi:setExploreShowExp(flag)
	self.exploreShowExp = flag
	self:saveExploreShowExp()
end

-- 保存神秘海域探索时是否提示经验面板到本地
function alienWeaponExploreVoApi:saveExploreShowExp()
	local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "alienWeaponShowExp"..zoneId.."@"..uid
    local valueStr = base.serverTime
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

-- 从本地读取神秘海域探索时是否提示经验面板
function alienWeaponExploreVoApi:loadExploreShowExp()
	local zoneId = base.curZoneID
	local uid = playerVoApi:getUid()
	local key = "alienWeaponShowExp"..zoneId.."@"..uid
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    local flag = true
    if valueStr and valueStr~="" then
    	local time = tonumber(valueStr)
    	if time and G_isToday(time)==true then
			flag = false
		end
    end
    self.exploreShowExp = flag
end

function alienWeaponExploreVoApi:tick()
	-- 0点重置每日类数据
	if base.alienWeaponSwitch==1 then
		if G_isToday(base.serverTime)==false then
			self.exploreShowExp = true
		end
	end
end

-- 获取当前海域还有几个海岛未探索
function alienWeaponExploreVoApi:getLeftLandNum()
	local num = 0
	-- 遍历岛屿状态
	local islandList = self:getIslandList()
	for k,v in pairs(islandList) do
		-- 如果有岛屿未探索，则不可领取
		if v<=0 then
			num = num + 1
		end
	end
	return num
end

-- 检测当前海域是否可以扫荡
function alienWeaponExploreVoApi:checkCakRaid(seaId)
	if seaId==nil then
		return false
	end
	print("self.selectSeaId ####",self.selectSeaId,self:getUnlockSea())
	if self.unlock==(alienWeaponSecretSeaCfg.maxChapter*alienWeaponSecretSeaCfg.difficult) then
		if self.bossDeadNum<alienWeaponSecretSeaCfg.unlockAttackNum[self:getUnlockSea()] then
			return false
		end
	else
		if seaId>=self:getUnlockSea() then
			return false
		end
	end
	return true
end












