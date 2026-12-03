strategyCenterVoApi = {}

function strategyCenterVoApi:clear()
	if self == nil then
		do return end
	end
	
	--基础战略等级
	self.levelBasics = nil

	--巅峰战略等级
	self.levelPeakedness = nil

	--基础战略技能点
	self.skillPointBasics = nil

	--巅峰战略技能点
	self.skillPointPeakedness = nil

	--基础战略消耗的总技能点
	self.costSkillPointBasics = nil

	--巅峰战略消耗的总技能点
	self.costSkillPointPeakedness = nil

	--基础战略经验值
	self.expBasics = nil

	--巅峰战略经验值
	self.expPeakedness = nil

	--基础战略的每日捐献(经验转换)次数
	self.transformCount = nil

	--每日随机的派遣将领
	self.heroPool = nil

	--已派遣的将领数据
	self.dispatchEndTimer = nil --派遣结束时间戳
	self.dispatchRewardExp = nil --派遣奖励的经验
	self.dispatchRewardState = nil --派遣奖励领取状态
	self.dispatchNum = nil --已派遣的次数

	--基础战略技能
	self.skillBasics = nil

	--巅峰战略技能
	self.skillPeakedness = nil

	--巅峰buff数据
	self.buffData = nil

	--巅峰战略每日转换获得的经验
	self.todayExpPeakedness = nil
end

function strategyCenterVoApi:isOpen()
	return base.strategyCenter == 1
end

function strategyCenterVoApi:isCanEnter(isShowTips)
	if self:isOpen() == false then
		if isShowTips then
			G_showTipsDialog(getlocal("backstage180"))
		end
		return false
	end
	local openLv = self:getOpenLv()
	if playerVoApi:getPlayerLevel() < openLv then
		if isShowTips then
			G_showTipsDialog(getlocal("elite_challenge_unlock_level", {openLv}))
		end
		return false
	end
	return true
end

function strategyCenterVoApi:isOpen2( )
	if not self:isOpen() then
		return false
	end

	local openLv = self:getOpenLv()
	return playerVoApi:getPlayerLevel() >= openLv
end

--获取基础战略开启等级
function strategyCenterVoApi:getOpenLv()
	local cfg = self:getStrategyCenterCfg()
	return cfg.strategy1.playerLevel
end

--获取巅峰战略开启等级
function strategyCenterVoApi:getPeakednessOpenLv()
	local cfg = self:getStrategyCenterCfg()
	return cfg.strategy2.playerLevel
end

--获取战略中心的配置
function strategyCenterVoApi:getStrategyCenterCfg()
	if self.strategyCenterCfg == nil then
		G_requireLua("config/gameconfig/strategyCenterCfg")
		self.strategyCenterCfg = strategyCenterCfg
	end
	return self.strategyCenterCfg
end

--主入口界面(战略中心)
function strategyCenterVoApi:showMainDialog(layerNum)
	if spyVoApi:getSwitch() == true then
		require "luascript/script/game/scene/gamedialog/strategyCenter/strategyFunctionListDialog"
		local td = strategyFunctionListDialog:new(layerNum)
		local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("strategyCenter_text"), true, layerNum)
		sceneGame:addChild(dialog, layerNum)
	else
		self:showStrategyCenterDialog(layerNum)
	end
end

function strategyCenterVoApi:showStrategyCenterDialog(layerNum)
	if self:isCanEnter(true) == true then
		strategyCenterVoApi:requestInit(function()
			require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterDialog"
			local td = strategyCenterDialog:new(layerNum)
			local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("strategyCenter_text"), true, layerNum)
			sceneGame:addChild(dialog, layerNum)
		end)
	end
end

--提示
function strategyCenterVoApi:showSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,align2,cancleCallBack)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterSmallDialog"
	strategyCenterSmallDialog:showSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,align2,cancleCallBack)
end

--显示将领派遣小弹板
--@dispatchCallback : 派遣成功的回调函数
function strategyCenterVoApi:showHeroDispatchSmallDialog(layerNum, dispatchCallback)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterSmallDialog"
	strategyCenterSmallDialog:showHeroDispatch(layerNum, getlocal("strategyCenter_heroDispatch"), dispatchCallback)
end

--显示技能详情小弹板
--@skillId : 技能id
--@upgradeCallback : 升级按钮的回调函数
function strategyCenterVoApi:showSkillDetailsSmallDialog(layerNum, skillId, upgradeCallback)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterSmallDialog"
	strategyCenterSmallDialog:showSkillDetails(layerNum, getlocal("playerInfo"), skillId, upgradeCallback)
end

--显示扩展
function strategyCenterVoApi:showNormalExSkillSmallDialog(layerNum, skillId, stype, upgradeCallback)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyNormalExCenterSmallDialog"
	strategyNormalExCenterSmallDialog:showSkillDetails(layerNum, getlocal("playerInfo"), skillId,stype, upgradeCallback)
end

function strategyCenterVoApi:showNormalExSkillBatchUpgradeSmallDialog(sid, stype, upgradeCallback, layerNum)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyNormalExCenterSmallDialog"
	strategyNormalExCenterSmallDialog:showSkillBatchUpgradeSmallDialog(sid, stype, upgradeCallback, layerNum)
end

--显示巅峰升级小弹板
--@upgradeCallback : 升级按钮的回调函数
function strategyCenterVoApi:showPeakednessUpgradeSmallDialog(layerNum, upgradeCallback)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterSmallDialog"
	strategyCenterSmallDialog:showPeakednessUpgrade(layerNum, getlocal("strategyCenter_peakednessUpgrade"), upgradeCallback)
end

function strategyCenterVoApi:showSkillBatchUpgradeSmallDialog(sid, stype, upgradeCallback, layerNum)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterSmallDialog"
	strategyCenterSmallDialog:showSkillBatchUpgradeSmallDialog(sid, stype, upgradeCallback, layerNum)
end

function strategyCenterVoApi:initData(data)
	if data then
		if data.strategy then
			--基础战略等级
			if data.strategy.blvl then
				self.levelBasics = data.strategy.blvl
			end

			--巅峰战略等级
			if data.strategy.plvl then
				self.levelPeakedness = data.strategy.plvl
			end

			--基础战略技能点
			if data.strategy.bspoint then
				self.skillPointBasics = data.strategy.bspoint
			end

			--巅峰战略技能点
			if data.strategy.pspoint then
				self.skillPointPeakedness = data.strategy.pspoint
			end

			--基础战略消耗的总技能点
			if data.strategy.bcost then
				self.costSkillPointBasics = data.strategy.bcost
			end

			--巅峰战略消耗的总技能点
			if data.strategy.pcost then
				self.costSkillPointPeakedness = data.strategy.pcost
			end

			--基础战略经验值
			if data.strategy.bexp then
				self.expBasics = data.strategy.bexp
			end

			--巅峰战略经验值
			if data.strategy.pexp then
				self.expPeakedness = data.strategy.pexp
			end

			--基础战略的每日捐献(经验转换)次数
			if data.strategy.bdonate then
				self.transformCount = data.strategy.bdonate[1]
				-- data.strategy.bdonate[2] --时间戳
			end

			--每日随机的派遣将领
			if data.strategy.hero then
				self.heroPool = data.strategy.hero
			end

			--已派遣的将领数据
			if data.strategy.bhero then
				self.dispatchHeroTb = data.strategy.bhero[1] --已派遣的将领id
				self.dispatchEndTimer = data.strategy.bhero[2] --派遣结束时间戳
				self.dispatchRewardExp = data.strategy.bhero[3] --派遣奖励的经验
				self.dispatchRewardState = data.strategy.bhero[4] --派遣奖励领取状态
				self.dispatchNum = data.strategy.bhero[5] --已派遣的次数
			end

			--基础战略技能
			if data.strategy.bskill then
				self.skillBasics = data.strategy.bskill
			end

			--巅峰战略技能
			if data.strategy.pskill then
				self.skillPeakedness = data.strategy.pskill
			end

			--巅峰buff数据
			if data.strategy.buff then
				self.buffData = data.strategy.buff
			end

			--巅峰战略每日转换获得的经验
			if data.strategy.pmaxexp then
				self.todayExpPeakedness = data.strategy.pmaxexp[1]
			end

			if data.strategy.expand then -- 扩展
				self.expand = data.strategy.expand
			end

		end
	end
end

--请求初始化数据接口
function strategyCenterVoApi:requestInit(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:strategyCenterInit(socketCallback)
end

--基础战略经验转换接口
function strategyCenterVoApi:requestExpTransform(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			local tranexpbr
        			if sData.data.tranexpbr and next(sData.data.tranexpbr) then
        				tranexpbr = FormatItem(sData.data.tranexpbr)
        			end
        			callback({tranexpbr = tranexpbr})
        		end
        	end
        end
	end
	socketHelper:strategyCenterExpTransform(socketCallback)
end

--将领派遣的接口
--@hidTb : 要派遣的将领id
function strategyCenterVoApi:requestHeroDispatch(callback, hidTb)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:strategyCenterHeroDispatch(socketCallback, hidTb)
end

--领取派遣奖励接口
function strategyCenterVoApi:requestRewardDispatch(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			local rewardList = {}
        			if sData.data.reward then
        				rewardList = FormatItem(sData.data.reward)
        			end
        			callback(rewardList)
        		end
        	end
        end
	end
	socketHelper:strategyCenterRewardDispatch(socketCallback)
end

--重置技能点接口(洗点)
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:requestResetPoint(callback, tabType)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:strategyCenterResetPoint(socketCallback, tabType)
end

--技能升级接口
--@tabType : 1-基础战略，2-巅峰战略
--@skillId : 技能id
function strategyCenterVoApi:requestSkillUpgrade(callback, tabType, skillId, upgradeLv)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:strategyCenterSkillUpgrade(socketCallback, tabType, skillId, upgradeLv)
end

--巅峰战略升级接口
function strategyCenterVoApi:requestPeakednessUpgrade(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:strategyCenterPeakednessUpgrade(socketCallback)
end

--获取战略等级
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getLevel(tabType)
	if tabType == 1 then
		return (self.levelBasics or 0)
	elseif tabType == 2 then
		return (self.levelPeakedness or 0)
	end
	return 0
end

--获取战略的最大等级
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getMaxLevel(tabType)
	local cfg = self:getStrategyCenterCfg()
	if tabType == 1 then
		return SizeOfTable(cfg.strategy1.grow)
	elseif tabType == 2 then
		return SizeOfTable(cfg.strategy2.grow)
	end
	return 99999999
end

--获取最大技能等级
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getSkillMaxLevel(tabType)
	local cfg = self:getStrategyCenterCfg()
	if tabType == 1 then
		return SizeOfTable(cfg.strategy1.skill) * (cfg.strategy1.skill["j1"].gradeMax)
	elseif tabType == 2 then
		return SizeOfTable(cfg.strategy2.skill) * (cfg.strategy2.skill["d1"].gradeMax)
	end
	return 99999999
end

--获取最大特殊技能等级
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getTsSkillMaxLevel(tabType)
	local cfg = self:getStrategyCenterCfg()
	local tempData
	if tabType == 1 then
		tempData = cfg.strategy1.skadd1 
	elseif tabType == 2 then
		tempData = cfg.strategy2.skadd2
	end
	local num = 0
	for k, v in pairs(tempData) do
		num = num + SizeOfTable(v)
	end
	return num
end


--获取战略技能点
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getSkillPoint(tabType)
	if tabType == 1 then
		return (self.skillPointBasics or 0)
	elseif tabType == 2 then
		return (self.skillPointPeakedness or 0)
	end
	return 0
end

--获取战略经验值
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getExp(tabType)
	if tabType == 1 then
		return math.floor(self.expBasics or 0)
	elseif tabType == 2 then
		return math.floor(self.expPeakedness or 0)
	end
	return 0
end

--获取战略最大经验值
--@level : 战略等级
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getExpMax(level, tabType)
	local cfg = self:getStrategyCenterCfg()
	if tabType == 1 then
		local growCfg = cfg.strategy1.grow[level + 1]
		if growCfg == nil then
			growCfg = cfg.strategy1.grow[level]
		end
		if growCfg then
			return growCfg.needExp1
		end
	elseif tabType == 2 then
		local growCfg = cfg.strategy2.grow[level + 1]
		if growCfg == nil then
			growCfg = cfg.strategy2.grow[level]
		end
		if growCfg then
			return growCfg.needExp2
		end
	end
	return 0
end

--获取巅峰战略升级消耗
--@scLevel : 巅峰战略等级
function strategyCenterVoApi:getPeakednessUpgardeCost(scLevel)
	local cfg = self:getStrategyCenterCfg()
	if cfg.strategy2.grow[scLevel + 1] then
		local costBuff = 0 --buildDecorateVoApi:getAttrByType(28) or 0
		local costResTb = {}
		for k, v in pairs(cfg.strategy2.grow[scLevel + 1].cost) do
			table.insert(costResTb, {key = k, value = math.floor(v * (1 - costBuff))})
		end
		return costResTb
	end
end

--获取消耗的总技能点数
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getCostSkillPoint(tabType)
	if tabType == 1 then
		return (self.costSkillPointBasics or 0)
	elseif tabType == 2 then
		return (self.costSkillPointPeakedness or 0)
	end
	return 0
end

--获取转换的加成
function strategyCenterVoApi:getSk1BuffValue()
	local skillId = "sk1"
	local cfg = self:getStrategyCenterCfg()
	local curLevel = self:getExCurLevel( skillId, 1) --当前等级
	local skCfg = cfg.strategy1.skadd1[skillId]
 	local curCfgItem = skCfg[curLevel] or {}

 	local buffValue22 = warStatueVoApi:getTotalWarStatueAddedBuff("rless")
 	local finalValue = (curCfgItem.value1 or 0) + ( buffValue22.rless or 0 )
 	return finalValue
end

--获取基础战略的经验转换消耗的资源(resource*（1+战略等级*weight+int（战略等级/10）*weight*20))
--@scLevel : 基础战略等级
function strategyCenterVoApi:getBasicsCostRes(scLevel)
	local cfg = self:getStrategyCenterCfg()
	local resourceType = cfg.strategy1.resourceType
	local rumTb = {}
	-- local num = cfg.strategy1.resource * (1 + scLevel * cfg.strategy1.weight + math.floor(scLevel / 10) * cfg.strategy1.weight * 20)
	for k, resKey in ipairs(resourceType) do
		local num = cfg.strategy1.resource[k] * (1 + scLevel * cfg.strategy1.weight + math.floor(scLevel / 10) * cfg.strategy1.weight * 5)
		local buffValue = self:getSk1BuffValue()
		num = num * ( 1 -  buffValue)
		rumTb[k] = num
	end
	return resourceType, rumTb
end

--获取基础战略中经验转换次数
function strategyCenterVoApi:getExpTransformCount()
	if self.transformCount then
		return self.transformCount
	end
	return 0
end

--获取基础战略中经验转换最大次数
function strategyCenterVoApi:getExpTransformMaxCount()
	local cfg = self:getStrategyCenterCfg()
	local result = cfg.strategy1.donateCount
	if acZlbsVoApi and acZlbsVoApi:buffState() == false then
		if acZlbsVoApi:getCfg("resTimes") and acZlbsVoApi:getCfg("resTimes") > 0 then
			result = result + acZlbsVoApi:getCfg("resTimes")
		end
	end
	return result
end

--获取基础战略资源转换获得的经验值
function strategyCenterVoApi:getTransformExp()
	local cfg = self:getStrategyCenterCfg()
	local exp = cfg.strategy1.exp
	local rateAdd = 0 -- buildDecorateVoApi:getAttrByType(21)
	exp = exp + math.ceil(exp * rateAdd)
	return exp
end

--获取每日派遣的将领池
function strategyCenterVoApi:getHeroPool()
	-- dump(self.heroPool,"self.heroPool ===>")
	if self.heroPool then
		--格式兼容下
		if type(self.heroPool[1]) ~= "table" then
			local tmp = {}
			table.insert(tmp, self.heroPool)
			self.heroPool = tmp
		end
		return self.heroPool
	end
end

--获取每日派遣的将领个数
function strategyCenterVoApi:getHeroDispatchCount()
	local cfg = self:getStrategyCenterCfg()
	return cfg.strategy1.sendNum
end

--获取派遣将领的奖励
function strategyCenterVoApi:getHeroDispatchReward(addExp)
	local reward = {}
	local cfg = self:getStrategyCenterCfg()
	if not self:isMaxLevel(1) then
		local scExpNum = cfg.strategy1.sendExp
		if self.dispatchRewardExp and self.dispatchRewardExp > 0 then
			scExpNum = self.dispatchRewardExp
		else
			if addExp and addExp > 0 then
				scExpNum = math.floor(scExpNum * addExp)
			end
		end
		local rTb = FormatItem(cfg.strategy1.jcLvProp)
		rTb[1].num = scExpNum
		-- table.insert(reward, {iconbg="iconBg_gray.png",key = "strategyBasicExp", name = getlocal("strategyCenter_heroDispatchExp"), desc = "strategyCenter_heroDispatchExp_desc", num = scExpNum, pic = "item_prop_7311.png"})
		table.insert(reward, rTb[1])
	end
	for k, v in pairs(cfg.strategy1.serverSendReward) do
		local pid = Split(k, "_")[2]
		local rTb = FormatItem({p={[pid]=v}})
		if rTb and rTb[1] then
			if addExp then
				rTb[1].num = math.floor(rTb[1].num * addExp) 
			end
			table.insert(reward, rTb[1])
		end
	end
	return reward
end

--获取派遣将领经验的倍数
function strategyCenterVoApi:getHeroDispatchExpMultiple(index)
	local cfg = self:getStrategyCenterCfg()
	local multiple = cfg.strategy1.sendWeight[index] or 1

	--如果是满级了，经验不加，战略宝箱获得有倍数加成，公式为数量 * 倍数 向下取整
	if self:isMaxLevel(1) then
		local rnum = cfg.strategy1.serverSendReward["props_p5087"]
		if math.floor(multiple * rnum) == rnum then --如果乘以倍数后跟原先奖励数量一样，视为没有倍数加成
			multiple = 1
		end
	end

	return multiple
end

--获取将领派遣状态
--return : 0-待派遣，1-派遣中，2-待领奖，3-派遣次数已用完
function strategyCenterVoApi:getHeroDispatchState()
	if self.dispatchRewardState == 1 then --派遣奖励已领取
		-- local cfg = self:getStrategyCenterCfg()
		-- local dispatchNumMax = cfg.strategy1.sendCount
		-- if self.dispatchNum and self.dispatchNum >= dispatchNumMax 
		-- 	and G_getWeeTs(base.serverTime) == G_getWeeTs(self.dispatchEndTimer or 0) then
		-- 	return 3
		-- end
	else
		if self.dispatchEndTimer and self.dispatchEndTimer > 0 then
			if base.serverTime <= self.dispatchEndTimer then
				return 1, self.dispatchEndTimer - base.serverTime
			else
				return 2
			end
		end
	end
	return 0
end

function strategyCenterVoApi:isCanGetReward( )
	local typeIndex = self:getHeroDispatchState()
	if typeIndex == 2 then--2-待领奖
		return {{1}}
	else
		return {{0}}
	end
end

--获取洗点消耗的金币数
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getResetPointCost(tabType)
	local cfg = self:getStrategyCenterCfg()
	if tabType == 1 then
		return cfg.strategy1.resetCost
	elseif tabType == 2 then
		return cfg.strategy2.resetCost
	end
	return 0
end

--获取巅峰每日转换获取的经验
function strategyCenterVoApi:getTodayExpPeakedness()
	return (self.todayExpPeakedness or 0)
end

--获取巅峰每日转换的最大经验
function strategyCenterVoApi:getTodayMaxExpPeakedness()
	local cfg = self:getStrategyCenterCfg()
	local expMax = cfg.strategy2.expMax
	local expPercent = cfg.strategy2.expPercent
	local addNum = self:getPeakednessExpAdd()
	expMax = expMax + addNum
	return expMax * expPercent
end

--获取技能列表
--@tabType : 1-基础战略，2-巅峰战略
function strategyCenterVoApi:getSkillList(tabType)
	local cfg = self:getStrategyCenterCfg()
	if tabType == 1 then
		return cfg.strategy1.skillShow1, cfg.strategy1.skadd1
	elseif tabType == 2 then
		return cfg.strategy2.skillShow2
	end
end

--获取技能等级
--@skillId : 技能id
function strategyCenterVoApi:getSkillLevel(skillId)
	local skillLevel
	if self.skillBasics then
		skillLevel = self.skillBasics[skillId]
	end
	if skillLevel == nil and self.skillPeakedness then
		skillLevel = self.skillPeakedness[skillId]
	end
	return (skillLevel or 0)
end

--获取技能等级总和
--@skillId : 技能id
function strategyCenterVoApi:getSkillLevelSum(type)
	local cfg = self:getStrategyCenterCfg()
	local tempData 
	if type == 1 then
		tempData = cfg.strategy1.skill
	elseif type == 2 then
		tempData = cfg.strategy2.skill
	end
	local num = 0
	for k, v in pairs(tempData) do
		num = num + self:getSkillLevel(k)
	end
	return num
end

--获取特殊技能等级总和
--@skillId : 技能id
function strategyCenterVoApi:getTsSkillLevelSum(type)
	local cfg = self:getStrategyCenterCfg()
	local tempData 
	if type == 1 then
		tempData = cfg.strategy1.skadd1
	elseif type == 2 then
		tempData = cfg.strategy2.skadd2
	end
	local num = 0
	for k, v in pairs(tempData) do
		num = num + self:getExCurLevel(k,type)
	end
	return num
end

--获取技能的配置数据
--@skillId : 技能id
function strategyCenterVoApi:getSkillCfgData(skillId)
	local cfg = self:getStrategyCenterCfg()
	local skillCfg = cfg.strategy1.skill[skillId]
	if skillCfg == nil then
		skillCfg = cfg.strategy2.skill[skillId]
		if skillCfg then
			skillCfg.tabType = 2
		end
	else
		skillCfg.tabType = 1
	end
	return skillCfg
end

function strategyCenterVoApi:getExSkillCfgData(skillId)
	local cfg = self:getStrategyCenterCfg()
	local skillCfg = cfg.strategy1.skadd1[skillId]
	if skillCfg == nil then
		skillCfg = cfg.strategy2.skadd2[skillId]
		if skillCfg then
			skillCfg.tabType = 2
		end
	else
		skillCfg.tabType = 1
	end
	return skillCfg
end

--获取技能的属性值
--@skillId : 技能id
--@skillLevel : 技能等级
function strategyCenterVoApi:getSkillDesc(skillId, skillLevel)
	local skillCfg = self:getSkillCfgData(skillId)
	if skillCfg then
		local valueTb = {}
		for k, v in pairs(skillCfg.value) do
			local value = v[1] + (skillLevel - 1) * v[2]
			if skillCfg.percent[k] == 1 then
				value = value * 100
			end
			table.insert(valueTb, value)
		end
		return getlocal(skillCfg.skillDes, valueTb)
	end
	return ""
end

--获取技能升级条件
--@skillId : 技能id
--@skillLevel : 技能等级
function strategyCenterVoApi:getSkillUpgradeCondition(skillId, skillLevel)
	local skillCfg = self:getSkillCfgData(skillId)
	if skillCfg then
		local cfg = self:getStrategyCenterCfg()
		local strategyCfg = cfg["strategy" .. skillCfg.tabType]
		if strategyCfg then
			local skillCostCfg = strategyCfg.skillCost[skillLevel + 1]
			if skillCostCfg then
				local conditionTb = {}
				local denum = skillCostCfg["needPoint" .. skillCfg.tabType]
				local v1
				if skillCfg.tabType == 1 then
					v1 = cfg.strategy1.jcSkillProp
				elseif skillCfg.tabType == 2 then
					v1 = cfg.strategy2.dfSkillProp
				end
				table.insert(conditionTb, {key = 2, value = v1, denum = denum }) -- denum 需要消耗的技能点
				if skillCfg.needProp == 1 then
					local propId = strategyCfg.needProp[1]
					local propNum = skillCostCfg["needPropNum" .. skillCfg.tabType] * strategyCfg.needProp[2]
					local v2 = {p = {[propId] = propNum}}
					table.insert(conditionTb, {key = 2, value = v2}) --需要消耗的道具
				end
				if skillLevel == 0 or (skillLevel + 1) % strategyCfg.needGrade == 0 then
					local costPointIndex = (skillLevel + 1) / strategyCfg.needGrade
					if skillLevel == 0 then
						costPointIndex = 1
					else
						costPointIndex = costPointIndex + 1
					end
					local v3 = skillCfg.costPoint1[costPointIndex]
					if v3 and v3 > 0 then
						table.insert(conditionTb, {key = 3, value = v3}) --需要已使用掉的基础技能点
					end
					if skillCfg.costPoint2 then
						local v4 = skillCfg.costPoint2[costPointIndex]
						if v4 and v4 > 0 then
							table.insert(conditionTb, {key = 4, value = v4}) --需要已使用掉的巅峰技能点
						end
					end
				end
				return conditionTb
			else
				--已升至满级
				return 0
			end
		end
	end
end

--获取当前扩展等级
function strategyCenterVoApi:getExCurLevel(skillId ,stype)
	local expand = self.expand or {}
	local normalSTb = expand[stype] or {} --基础扩展
	local curLevel = normalSTb[skillId] or 0 --当前等级
	return curLevel
end

--批量升级数据
function strategyCenterVoApi:getExBachMaxLv( skillId ,stype )
	local cfg = self:getStrategyCenterCfg()
	local expand = self.expand or {}
	local normalSTb = expand[stype] or {} --基础扩展
	local curLevel = self:getExCurLevel( skillId ,stype ) --当前等级
	local skCfg = nil
	if stype == 1 then
		skCfg = cfg.strategy1.skadd1[skillId]
	else
		skCfg = cfg.strategy2.skadd2[skillId]
	end
	local maxLv = SizeOfTable(skCfg)
	local canUpLv = 0
	if curLevel == maxLv then --满级
		canUpLv = 0
	else
		local payDic = {} --支付的数量
		local nextLevel = curLevel + 1
		for index = nextLevel, maxLv  do
			local info = skCfg[index]
			if info.ndj then --等级和
				local ndjSNum = 0
				for _, value in ipairs(info.ndj) do
					local sNum = self:getSkillLevel(value)
					ndjSNum = ndjSNum + sNum
				end

				if ndjSNum < info.sum then
					break --不满足条件
				end
			end

			if info.ndsk then
				local ndskNum = normalSTb[info.ndsk] or 0 --等级
				if ndskNum < info.ndsklv then
					break --不满足条件
				end
			end

			if info.grade then
				local level = self:getLevel(stype)
				if level < info.grade then
					break
				end
			end	

			--道具数量是否够
			local cost = FormatItem(info.cost)
			for _, payInfo in pairs(cost) do --统计总数
				if not payDic[payInfo.key] then
					payDic[payInfo.key] = payInfo
				else
					payDic[payInfo.key].num = payDic[payInfo.key].num + payInfo.num	
				end
			end

			--是否够？
			local enough = true
			for _, payInfo in pairs(payDic) do
				local haveNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(payInfo.key)))
				if haveNum < payInfo.num then
					enough = false
					break --不够
				end
			end
			if not enough then
				break
			end
			canUpLv = index
		end
	end
	return canUpLv
end

function strategyCenterVoApi:getExBachData(skillId, stype)
	local curLevel = self:getExCurLevel( skillId ,stype ) --当前等级
	local ret = {}
	ret.curLevel = curLevel
	ret.maxLv = self:getExBachMaxLv( skillId, stype) - curLevel
	ret.name, ret.icon = self:getExNameAndIcon(skillId, stype)	
	return ret
end

function strategyCenterVoApi:getExUpNeed(skillId,stype, lv1, lv2)
	local cfg = self:getStrategyCenterCfg()
	local skCfg = nil
	if stype == 1 then
		skCfg = cfg.strategy1.skadd1[skillId]
	else
		skCfg = cfg.strategy2.skadd2[skillId]
	end

	local payDic = {} --支付的数量
	local ret = {}
	for index = lv1, lv2  do
		local info = skCfg[index]
		--道具数量是否够
		local cost = FormatItem(info.cost)
		for _, payInfo in pairs(cost) do --统计总数
			if not payDic[payInfo.key] then
				payDic[payInfo.key] = payInfo
				table.insert(ret, payDic[payInfo.key])
				payDic[payInfo.key].haveNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(payInfo.key)))
			else
				payDic[payInfo.key].num = payDic[payInfo.key].num + payInfo.num
			end
		end		
	end
	if SizeOfTable(ret) == 0 then
		local info = skCfg[1]
		--道具数量是否够
		local cost = FormatItem(info.cost)[1]
		cost.num = 0
		cost.haveNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(cost.key)))
		table.insert(ret,cost)
	end
	table.sort(ret, function ( aa, bb )
		return aa.index > bb.index
	end)

	return ret
end

--普通扩展技能能升级？
function strategyCenterVoApi:getExData(skillId, stype)
	local cfg = self:getStrategyCenterCfg()
	local expand = self.expand or {}
	local normalSTb = expand[stype] or {}
	local curLevel = self:getExCurLevel( skillId ,stype ) --当前等级
	local nextLevel = curLevel + 1 --下一级
	local skCfg = nil
	if stype == 1 then
		skCfg = cfg.strategy1.skadd1[skillId]
	else
		skCfg = cfg.strategy2.skadd2[skillId]
	end
	local ret = {}
	ret.curLevel = curLevel --当前等级
	ret.name, ret.icon = self:getExNameAndIcon(skillId, stype)
 
 	local curCfgItem = skCfg[curLevel] or {}
	ret.curLvDes = getlocal("plane_skill_current_text") .. self:getExDes( skillId, curCfgItem, stype )
	local nextCfgItem = skCfg[nextLevel]
	if nextLevel > SizeOfTable(skCfg) then --满级
		ret.nextLvDes = getlocal("plane_skill_upgrade_text") .. getlocal("alliance_lvmax")
	else
		ret.nextLvDes = getlocal("plane_skill_upgrade_text") ..  self:getExDes( skillId, nextCfgItem, stype )
	end

	local status = 0 
	local rule = {}
	if curLevel == SizeOfTable(skCfg) then  --满级
		status = 1 --满级
	else --没满级
		if nextCfgItem.ndj then
			--条件1
			local ndjSNum = 0
			for _, value in ipairs(nextCfgItem.ndj) do
				local sNum = self:getSkillLevel(value)
				ndjSNum = ndjSNum + sNum
			end

			local str = getlocal("strategyCenter_normal_up_des_ndj", { string.sub(skillId, 3), ndjSNum, nextCfgItem.sum})
			local item = {}
				item.str = str
				item.curNum = ndjSNum
				item.needNum = nextCfgItem.sum
			table.insert(rule, item)
		end

		--条件2
		if nextCfgItem.ndsk then
			local ndskNum = normalSTb[nextCfgItem.ndsk] or 0 --等级
			local tmpName = getlocal("strategyCenter_ex_name_" .. nextCfgItem.ndsk)
			local str = getlocal("strategyCenter_normal_up_des_ndsklv", {tmpName, ndskNum, nextCfgItem.ndsklv})
			local item = {}
				item.str = str
				item.curNum = ndskNum
				item.needNum = nextCfgItem.ndsklv
			table.insert(rule, item)
		end

		--条件3
		if nextCfgItem.grade then
			local level = self:getLevel(stype)
			local str = getlocal("strategyCenter_grade_limit" .. stype, {level, nextCfgItem.grade})
			local item = {}
				item.str = str
				item.curNum = level
				item.needNum = nextCfgItem.grade
			table.insert(rule, item)
		end		

		--支付的条件
		local payList = FormatItem(nextCfgItem.cost, nil, true)
		for _, info in ipairs(payList) do
			table.insert(rule, info)
			local haveNum = bagVoApi:getItemNumId(info.id)
			-- info.str = "<rayimg>" .. haveNum .. "<rayimg>" .. "/" .. info.num 
			info.str = haveNum .. "/" .. info.num 
			info.curNum = haveNum
			info.needNum = info.num
		end
	end
	ret.rule = rule
	ret.status = status
	ret.maxLv = SizeOfTable(skCfg)

	-- dump(ret, "ret ====> " , 10)
	return ret
end

function strategyCenterVoApi:getExDes( skillId, item, stype )
	if stype == 1 then
		if "sk2" == skillId or "sk3" == skillId then
			return getlocal("strategyCenter_normal_des_" .. skillId, {(item.value1 or 0) * 100, (item.value1 or 0) * 100} )
		elseif "sk4" == skillId then
			return getlocal("strategyCenter_normal_des_" .. skillId, {(item.value1 or 0) * 100, (item.value2 or 0) * 100} )
		elseif "sk1" == skillId then
			return getlocal("strategyCenter_normal_des_" .. skillId, {(item.value1 or 0) * 100, (item.value2 or 0) * 100 , (item.value3 or 0)})
		end
	else
		return getlocal("strategyCenter_extreme_des_" .. skillId, {(item.value1 or 0) * 100 })
	end
end

--巅峰
function strategyCenterVoApi:getExNameAndIcon( skillId, stype )
	if stype == 1 then
		return ("strategyCenter_ex_name_" .. skillId), ("strategy_skill_" .. skillId .. ".png")
	else
		return ("strategyCenter_ex_name_" .. skillId), ("strategy_skill_" .. skillId .. ".png")
	end
end

--技能id
--技能类型（1 基础 2巅峰）
--次数
function strategyCenterVoApi:expandFunc( sid,etype, num, callback )
    socketHelper:sendReq("strategy.basic.expand",{sid = sid, etype = etype , num = num},function(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret and sData.data then
            self:initData(sData.data)
            if callback then
                callback()
            end
        end
    end)
end

--判断技能是否可以升级
--@skillId : 技能id
--@skillLevel : 技能等级
function strategyCenterVoApi:isCanUpgrade(skillId, skillLevel)
	local conditionTb = self:getSkillUpgradeCondition(skillId, skillLevel)
	if conditionTb and conditionTb ~= 0 then
		local conditionTbSize, curCount = 0, 0
		for k, data in pairs(conditionTb) do
			conditionTbSize = conditionTbSize + 1
			if data.key == 1 then --需要消耗的技能点
				local skillCfg = self:getSkillCfgData(skillId)
				local skillPoint = self:getSkillPoint(skillCfg.tabType)
				if skillPoint < data.value then
					return false
				else
					curCount = curCount + 1
				end
			elseif data.key == 2 then --需要消耗的道具
				local itemData = FormatItem(data.value)[1]
				if itemData then
					local xNum  = itemData.num		
					local ownNum = bagVoApi:getItemNumId(itemData.id)
					if itemData.key == "exp3" or itemData.key == "exp4" then
						local type = itemData.key == "exp3" and 1 or 2
						ownNum = strategyCenterVoApi:getSkillPoint(type)
						xNum = data.denum
					end
					if ownNum < xNum then
						return false
					else
						curCount = curCount + 1
					end
				end
			elseif data.key == 3 then --需要已使用掉的基础技能点
				local costSkillPoint = self:getCostSkillPoint(1)
				if costSkillPoint < data.value then
					return false
				else
					curCount = curCount + 1
				end
			elseif data.key == 4 then --需要已使用掉的巅峰技能点
				local costSkillPoint = self:getCostSkillPoint(2)
				if costSkillPoint < data.value then
					return false
				else
					curCount = curCount + 1
				end
			end
		end
		return (conditionTbSize > 0 and curCount == conditionTbSize)
	end
	return false
end

--获取buff配置数据
--@buffId : 爸父id
function strategyCenterVoApi:getBuffCfgData(buffId)
	local cfg = self:getStrategyCenterCfg()
	local buffCfg = cfg.strategy2.buff[buffId]
	if buffCfg then
		return buffCfg
	end
end

--获取buff的描述
--@buffId : 爸父id
--@buffLevel : 爸父等级
function strategyCenterVoApi:getBuffDesc(buffId, buffLevel)
	local buffCfg = self:getBuffCfgData(buffId)
	if buffCfg then
		local value = (buffCfg.value[buffLevel] or 0)
		if buffCfg.percent == 1 then
			value = value * 100
		end
		return getlocal(buffCfg.skillDes, {value})
	end
	return ""
end

--获取buff的解锁条件描述
--@buffId : 爸父id
--@buffLevel : 爸父等级
function strategyCenterVoApi:getBuffUnlockDesc(buffId, buffLevel)
	local descStr = ""
	local buffCfg = self:getBuffCfgData(buffId)
	if buffCfg then
		for k, skillId in pairs(buffCfg.needSkill2) do
			local skillCfg = self:getSkillCfgData(skillId)
			if skillCfg then
				local needSkillLv = 0
				local needGrade = buffCfg.needGrade[buffLevel + 1]
				if needGrade and needGrade[k] then
					needSkillLv = needGrade[k]
				end
				descStr = descStr .. getlocal(skillCfg.skillName) .. " " ..getlocal("fightLevel", {needSkillLv}) .. " "
			end
		end
	end
	return descStr
end

--获取buff等级
--@buffId : 爸父id
function strategyCenterVoApi:getBuffLevel(buffId)
	if self.buffData then
		return (self.buffData[buffId] or 0)
	end
	return 0
end

--是否为最大buff等级
--@buffId : 爸父id
--@buffLevel : 爸父等级
function strategyCenterVoApi:isMaxBuffLevel(buffId, buffLevel)
	if buffLevel > 0 then
		local buffCfg = self:getBuffCfgData(buffId)
		if buffCfg then
			return (buffCfg.value[buffLevel + 1] == nil)
		end
	end
	return false
end

--[[ @sType : 
1--基础属性
2--战斗经验增加百分比
3--坦克制造速度增加百分比
4--坦克属性增加
5--火炮属性增加
6--火箭车属性增加
7--歼击车属性增加
8--上阵坦克类型每增加一种，我方全体第一回合坚韧增加X%
9--上阵坦克类型每增加一种，我方全体第二回合起受到AI伤害减弱X%
10--上阵坦克类型每增加一种，我方全体命中增加X%
11--上阵坦克类型每增加一种，我方全体防护增加X
12--装备探索经验加成百分比
13--人物技能上限
14--声望上限
15--统帅上限
--]]
function strategyCenterVoApi:getAttributeValue(sType)
	local cfg = self:getStrategyCenterCfg()
	if cfg.mirror[sType] then
		local attrTb
		for k, id in pairs(cfg.mirror[sType]) do
			local skillCfg = self:getSkillCfgData(id)
			if skillCfg then
				local skillLv = self:getSkillLevel(id)
				if skillLv > 0 then
					if attrTb == nil then
						attrTb = {}
					end
					if skillCfg.attribute then
						for k, v in pairs(skillCfg.attribute) do
							local valueTb = skillCfg.value[k]
							if valueTb then
								local value = valueTb[1] + (skillLv - 1) * valueTb[2]
								-- if skillCfg.percent[k] == 1 then
								-- 	value = value * 100
								-- end
								if attrTb[v] then
									attrTb[v].value = attrTb[v].value + value
								else
									attrTb[v] = {["value"] = value, ["percent"] = skillCfg.percent[k]}
								end
							end
						end
					elseif sType == 3 then
						local value = skillCfg.value[1][1] + (skillLv - 1) * skillCfg.value[1][2]
						if attrTb["tankSpeed"] then
							attrTb["tankSpeed"].value = attrTb["tankSpeed"].value + value
						else
							attrTb["tankSpeed"] = {["value"] = value, ["percent"] = skillCfg.percent[1]}
						end
					end
				end
			else
				local buffCfg = self:getBuffCfgData(id)
				if buffCfg then
					local buffLv = self:getBuffLevel(id)
					if buffLv > 0 then
						return (buffCfg.value[buffLv] or 0)
					end
				end
			end
		end
		return attrTb
	end
end

--获取玩家统率升级需要的战略中心统率突破技能的等级
function strategyCenterVoApi:getPlayerRankUpNeedBuffLv(rank)
	if rank < 120 then
		return 0
	end
	local buffCfg = self:getBuffCfgData("b4")
	for k, v in pairs(buffCfg.value) do
		if rank < (120 + v) then
			return k
		end
	end
	return 0
end

function strategyCenterVoApi:getBuffMaxLvAndValue(buffId)
	local buffCfg = self:getBuffCfgData(buffId)
	local maxLv = #buffCfg.value
	return maxLv, buffCfg.value[maxLv]
end

--获取技能最高可以升级到多少级
function strategyCenterVoApi:getSkillLevelCanUpgrade(sid, stype)
	local sLv = strategyCenterVoApi:getSkillLevel(sid)
	local strategyCfg = self:getStrategyCenterCfg()[string.format("strategy%d", stype)]
	local skillCfg = self:getSkillCfgData(sid)
	local maxLv = #strategyCfg.skillCost
	if sLv >= maxLv then
		return 0
	end
	local point = self:getSkillPoint(stype)
	local needPropId = strategyCfg.needProp[1]
	local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(needPropId)))
	local cost1 = self:getCostSkillPoint(1)
	local cost2 = self:getCostSkillPoint(2)
	--{技能点可以升到的等级，道具可以升到的等级，已分配基础技能点可以升到的等级，已分配巅峰技能点可以升到的等级}
	local upgradeLv = 0
	for k = sLv, maxLv - 1 do
		local upgradeFlag = true
		local pointCost, propCost = strategyCfg.skillCost[k + 1][string.format("needPoint%d", stype)], strategyCfg.skillCost[k + 1][string.format("needPropNum%d", stype)]
		if point >= pointCost then
			point = point - pointCost
		else
			upgradeFlag = false
		end
		if skillCfg.needProp ~= 0 then
			propCost = propCost * skillCfg.needProp
			if propNum >= propCost then
				propNum = propNum - propCost
			else
				upgradeFlag = false
			end
		end

		if k == 0 or (k + 1) % strategyCfg.needGrade == 0 then
			local costPointIndex = (k + 1) / strategyCfg.needGrade
			if k == 0 then
				costPointIndex = 1
			else
				costPointIndex = costPointIndex + 1
			end
			--需要已使用掉的基础技能点
			if skillCfg.costPoint1 then
				local costPoint1 = skillCfg.costPoint1[costPointIndex]
				if costPoint1 and cost1 < costPoint1 then
					upgradeFlag = false
				end	
			end
			--需要已使用掉的巅峰技能点
			if skillCfg.costPoint2 then
				local costPoint2 = skillCfg.costPoint2[costPointIndex]
				if costPoint2 and cost2 < costPoint2 then
					upgradeFlag = false		
				end	
			end
		end
		if upgradeFlag then
			if stype == 1 then
				cost1 = cost1 + pointCost
			else
				cost2 = cost2 + pointCost
			end
			upgradeLv = upgradeLv + 1
		else
			do break end
		end
	end
	
	return upgradeLv
end

function strategyCenterVoApi:isMaxLevel(stype)
	local cfg = self:getStrategyCenterCfg()
	local maxLv = #cfg[string.format("strategy%d", stype)].grow
	if self:getLevel(stype) >= maxLv then
		return true
	end
	return false
end

--基础战略总等级
function strategyCenterVoApi:getBasicsTotalLevel()
	local total = 0
	if self.skillBasics and next(self.skillBasics) then
		for _, value in pairs(self.skillBasics) do
			total = total + value
		end
	end
	return total
end

--开启的额外将领队列数
function strategyCenterVoApi:openExHeroListNum( )
	local ndGrade = self:getStrategyCenterCfg().strategy1.ndGrade
	local totalLv = self:getLevel(1)
	local num = 0
	for _, value in ipairs(ndGrade) do
		if totalLv >= value then
			num = num + 1
		end
	end
	return num
end
--获取将领派遣队列
function strategyCenterVoApi:getHeroList()
	local dispatchHeroTb = self:getSHeroList()
	local openNum = self:openExHeroListNum()
	local unlockNum = openNum + 1 
	local ret = {}
	local ndGrade = self:getStrategyCenterCfg().strategy1.ndGrade
	for i = 1, 3 do
		local item = {}
		if i <= unlockNum then --开启
			item.unlock = true
			local heroInfo =  dispatchHeroTb[i] or {} --当前位置的将领 --{"h39", "h23"}
			item.shero = G_clone(heroInfo)
		else --没解锁
			item.unlock = false
			item.shero = {}
			item.unlocklevel = ndGrade[i - 1]
		end
		table.insert(ret, item)
	end
	-- dump(ret, "ret ====>")
	return ret
end

function strategyCenterVoApi:getSHeroList()
	local dispatchHeroTb = self.dispatchHeroTb or {}
	return G_clone(dispatchHeroTb)
end

-- --降低派遣CD
-- function strategyCenterVoApi:baseSubCDTime()
-- 	local totalLv = self:getLevel(1)
-- 	local cd = self:getStrategyCenterCfg().strategy1.cd
-- 	local maxLv = self:getMaxLevel(1)
-- 	local subTime = 0
-- 	for level = 1,  maxLv do
-- 		local value = cd[level]
-- 		if value then
-- 			if totalLv >= level then
-- 				subTime =  value
-- 			else
-- 				break
-- 			end
-- 		end
-- 	end
-- 	return subTime
-- end

--巅峰经验
function strategyCenterVoApi:getPeakednessExpAdd()
	local totalLv = self:getLevel(2)
	local expAdd = self:getStrategyCenterCfg().strategy2.expAdd
	local maxLv = self:getMaxLevel(2)
	local addNum = 0
	for level = 1,  maxLv do
		local value = expAdd[level]
		if value then
			if totalLv >= level then
				addNum =  value
			else
				break
			end
		end
	end
	-- print("addNum ===> " .. addNum)
	return addNum
end

-- 检查开关
function strategyCenterVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("strategyCenter")
end

-- 建筑可见等级限制
function strategyCenterVoApi:getShowBuildLevel()
    local cfg = self:getStrategyCenterCfg()
	return cfg.strategy1.seeBuildingLv
end

--获得派遣奖励倍数
function strategyCenterVoApi:getDispatchRewardDouble(t1,t2)
	local num = 0
	local max = 0
	local t1 = t1 or {}
	local t2 = t2 or {}
	local cfg = self:getStrategyCenterCfg().strategy1.sendWeight
	if cfg then
		for key, value in pairs(t1) do
			for k, v in pairs(value) do
				if G_table_contains(t2,v) then
					num = num + 1
				end
			end
			if num > 0 then
				max = max + math.floor(cfg[num])
			else
				if SizeOfTable(value) == 3 then
					max = max + 1
				end
			end
			num = 0
		end
	end
	if max == 0 then
		max = 1
	end
	return max
end

--洗点
function strategyCenterVoApi:showUseDialog(layerNum, item, callBack, drawNum)
	require "luascript/script/game/scene/gamedialog/strategyCenter/strategyCenterUsePanel"
	local sd=strategyCenterUsePanel:new()
	sd:init(layerNum+1, item, callBack, drawNum)
end

function strategyCenterVoApi:getStrategyPercent(idx)
    local percent, num,cur = 0, 0,0
    local scCfg = self:getStrategyCenterCfg()
	if idx == 1 or idx == 2 then
		cur = self:getLevel(idx)
		num = self:getMaxLevel(idx)
	elseif idx == 3 then
		cur = self:getSkillLevelSum(1)
		num = self:getSkillMaxLevel(1)
	elseif idx == 4 then
		cur = self:getSkillLevelSum(2)
		num = self:getSkillMaxLevel(2)
	elseif idx == 5 then
		cur = self:getTsSkillLevelSum(1)
		num = self:getTsSkillMaxLevel(1)
	elseif idx == 6 then
		cur = self:getTsSkillLevelSum(2)
		num = self:getTsSkillMaxLevel(2)
	end
	percent = cur / num
    if percent > 1 then
        percent = 1
    end
    return percent, cur
end