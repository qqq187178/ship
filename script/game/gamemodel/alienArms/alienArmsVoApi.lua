require "luascript/script/config/gameconfig/alienArmsCfg"

-- 异星战略 
alienArmsVoApi=
{	
	initTime = 0, -- 初始化时间戳
	
	allAlienArms = {}, -- 异星战略
	branchInfo = {}, -- 所有分支属性
	equipBranch = {}, -- 已经镶嵌的分支属性
	lotteryInfo = {}, -- 抽奖信息
	alienArmsRes = {}, -- 战略资源

	towerLayer = 0, -- 当前层数
	loseTimes = 0, -- 挑战失败次数 达到配置数就结束
	raidLayer = 0, -- 可扫荡层数
	starNum = 0, -- 当前剩余星星数
	buyBuffList = nil, -- 可购买buy列表
	rewardList = nil, -- 领奖列表
	npcTroopList = nil, -- 当前层npc部队
	historyLayerNum = 0, -- 历史最高层数

	armsPointNum = {}, -- 三个种类每个阶段的点数总和
	commonAtt = nil, -- 主干加成属性  { dmage=0.15 }
	branchAtt = nil, -- 分支加成属性 
	troopAdd = 0, -- 带兵量加成
	moveSpeed = 0, -- 行军速度加成

	chooseIdx = 1, -- 当前选择的奖励序号
	task = {}, -- 任务

	selectDiff = 0, -- 当前选择的难度 前端自己用
}

function alienArmsVoApi:clear()
	
	self.initTime = 0 -- 初始化时间戳
	self.allAlienArms = {} -- 异星战略
	self.branchInfo = {} -- 所有分支属性
	self.equipBranch = {} -- 已经镶嵌的分支属性
	self.lotteryInfo = {} -- 抽奖信息
	self.alienArmsRes = {} -- 战略资源

	self.towerLayer = 0 -- 当前层数
	self.loseTimes = 0 -- 挑战失败次数 达到配置数就结束
	self.raidLayer = 0 -- 可扫荡层数
	self.starNum = 0 -- 当前剩余星星数
	self.buyBuffList = nil -- 可购买buy列表
	self.rewardList = nil -- 领奖列表
	self.npcTroopList = nil -- 当前层npc部队
	self.historyLayerNum = 0

	self.armsPointNum = {} -- 三个种类每个阶段的点数总和
	self.commonAtt = nil -- 主干加成属性  { dmage=0.15 }
	self.branchAtt = nil -- 分支加成属性 
	self.troopAdd = 0 -- 带兵量加成
	self.moveSpeed = 0 -- 行军速度加成

	self.chooseIdx = 1 -- 当前选择的奖励序号
	self.task = {} -- 任务
	self.times = 0 -- 已抽奖次数

	self.selectDiff = 0 -- 当前选择的难度 前端自己用
end

function alienArmsVoApi:formatData(data)
	
	if data then

		self.initTime = base.serverTime

		if data.mxly then
			self.historyLayerNum = data.mxly
		end

		if data.info1 then
			self.allAlienArms = data.info1
		end

		if data.info2 then
			self.branchInfo = data.info2
		end

		if data.used then
			self.equipBranch = data.used
		end

		if data.res then
			self.alienArmsRes = data.res
		end

		if data.lottery then
			self.lotteryInfo = data.lottery
			if data.lottery.cr then
				self.chooseIdx = data.lottery.cr
			end
			if data.lottery.n then
				self.times = data.lottery.n
			end
		end

		if data.tower then

			local towerData = data.tower
			if towerData.bn then
				self.loseTimes = tonumber(towerData.bn)
			end

			if towerData.ly1 then
				self.towerLayer = tonumber(towerData.ly1)
			end

			if towerData.ly2 then
				self.raidLayer = tonumber(towerData.ly2)
			end

			if towerData.star then
				self.starNum = tonumber(towerData.star)
			end

			if towerData.bf then
				self.buyBuffList = towerData.bf
			end

			if towerData.gt then
				self.rewardList = towerData.gt
			end

			if towerData.task then
				self.task = towerData.task
			end
		end

		if data.troops then
			self.npcTroopList = data.troops
		end
	end

	self:initArmsPointNum()
	self:refreshArmsAddBuff()
end

function alienArmsVoApi:updateLotteryData(data)
	if data then
		self.lotteryInfo = data
	end
end

function alienArmsVoApi:getPermitLevel()
	return alienArmsCfg.main.unlocklevel or 0
end

function alienArmsVoApi:isOpen()
	if base.alienArmsSwitch==1 and playerVoApi:getPlayerLevel()>=self:getPermitLevel() then
		return true
	else
		return false
	end
end

-- 获得战略的等级
function alienArmsVoApi:getArmsLevel(armsId)
	if armsId then
		if self.allAlienArms and self.allAlienArms[armsId] then
			return self.allAlienArms[armsId]
		end
		if self.branchInfo and self.branchInfo[armsId] then
			return self.branchInfo[armsId]
		end
	end
	return 0
end

-- 一个战略树包含战略最大数量
function alienArmsVoApi:getTreeHasArmsNum()
	return 11
end

-- 初始化战略等级点数
function alienArmsVoApi:initArmsPointNum()
	self.armsPointNum = {}
	-- 类型
	for armsType,x in pairs(alienArmsCfg.baseTree) do
		if self.armsPointNum[armsType]==nil then
			self.armsPointNum[armsType] = {}
		end
		self.armsPointNum[armsType].sum = 0
		-- 阶段
		for armsStep,y in pairs(x) do
			self.armsPointNum[armsType][armsStep] = 0
			-- 战略
			for k,armsId in pairs(y.subTree) do
				self.armsPointNum[armsType][armsStep] = self.armsPointNum[armsType][armsStep] + self:getArmsLevel(armsId)
			end
			self.armsPointNum[armsType].sum = self.armsPointNum[armsType].sum + self.armsPointNum[armsType][armsStep]
		end
	end
end

-- 获取战略等级点数总和
function alienArmsVoApi:getArmsPointNum(armsType,armsStep)
	if armsType and armsStep then
		local num = 0
		if self.armsPointNum[armsType] and self.armsPointNum[armsType][tonumber(armsStep)] then
			num = self.armsPointNum[armsType][tonumber(armsStep)]
		end
		return num
	elseif armsType then
		local num = 0
		if self.armsPointNum[armsType] and self.armsPointNum[armsType].sum then
			num = self.armsPointNum[armsType].sum
		end
		return num
	end
	return 0
end

-- 获取战略阶段配置
-- armsType:战略类型
-- armsStep:阶段
function alienArmsVoApi:getTreeCfg(armsType,armsStep)
	if armsType and armsStep then
		return alienArmsCfg.baseTree[armsType][armsStep]
	elseif armsType then
		return alienArmsCfg.cliBranch[armsType]
	end
end

-- 获取一个战略的配置
function alienArmsVoApi:getArmsCfg(armsId)
	if alienArmsCfg.subTree[armsId] then
		return alienArmsCfg.subTree[armsId]
	end
	if alienArmsCfg.branchTree[armsId] then
		return alienArmsCfg.branchTree[armsId]
	end
	return nil
end

-- 战略阶段是否解锁
function alienArmsVoApi:getArmsStepIsUnlock(cfg)
	-- 基础条件
	local unlock1 = true
	if cfg.baseCondition then
		local needType = cfg.baseCondition[1]
		local needStepLv = cfg.baseCondition[2]
		if self:getArmsPointNum(needType,needStepLv[1])<needStepLv[2] then
			unlock1 = false
		end
	end
	-- 特殊条件
	local unlock2 = false
	if cfg.exCondition then
		local needType = cfg.exCondition[1]
		local needStepLv = cfg.exCondition[2]
		if type(needType)=="table" then
			for m,n in pairs(needType) do -- 两个条件为或关系，有一个满足就ok
				if self:getArmsPointNum(n,needStepLv[1])>=needStepLv[2] then
					unlock2 = true
					do break end
				end
			end
		end
	else
		unlock2 = true
	end
	return (unlock1 and unlock2)
end

-- 某个战略是否解锁
function alienArmsVoApi:getArmsIsUnlock(armsId)
	local isUnlock = true
	local armsCfg = self:getArmsCfg(armsId)
	-- 先判断阶段是否解锁
	if self:getArmsStepIsUnlock(self:getTreeCfg(armsCfg.group,armsCfg.step))==true then
		local armsCfg = self:getArmsCfg(armsId)
		if armsCfg and armsCfg.condition then
			for k,v in pairs(armsCfg.condition) do
				if self:getArmsLevel(k)<v then
					isUnlock = false
					do break end
				end
			end
		end
	else
		isUnlock = false
	end
	return isUnlock
end

--index lineTb的索引
--lType 类型：1全的线，0少一条 
--armsType：战略类型 1=常规 2=特战 3=综合
--armsStep：战略阶段
function alienArmsVoApi:getLineIsUnlock(index,lType,armsType,armsStep)
	if lType==nil then
		lType=1
	end
	local isUnlock=false
	local bRetId = 0
	local treeCfg=self:getTreeCfg(armsType,armsStep)
	local armsCfg=treeCfg.subTree
	if (lType==1 and index<8) or (lType==0 and index<7) then
		if lType==0 and index<7 and index>=3 then
			index=index+1
		end
		local armsId=armsCfg[index+4]
		if armsId==0 then
			if (index+4)==5 or (index+4)==6 then
				armsId=armsCfg[9]
			elseif (index+4)==7 or (index+4)==8 then
				armsId=armsCfg[10]
			end
			if armsId==0 then
				armsId=armsCfg[11]
			end
		end
		if armsId~=0 then
			isUnlock=self:getArmsIsUnlock(armsId)
			bRetId = armsId
		end
	else
		for i=1,4 do
			local armsId=armsCfg[i]
			if armsId and armsId~=0 then
				local tempUnlock=self:getArmsIsUnlock(armsId)
				if tempUnlock==true then
					isUnlock=true
				end
			end
		end
	end
	if isUnlock==true then
		return 2,bRetId
	else
		return 1,bRetId
	end
end

-- 获取解锁需求文字
function alienArmsVoApi:getStepUnlockNeedStr(armsStepCfg)
	local strTb = {}
	if armsStepCfg.exCondition then
        local armsTypeStr = nil
        local armsType = {}
        local tmpStrTb = {}
    	for k,v in pairs(armsStepCfg.exCondition[1]) do
    		-- if armsTypeStr==nil then
    		-- 	armsTypeStr = getlocal("alienArms_fontNew"..v)..getlocal("alienArms_name_step"..armsStepCfg.exCondition[2][1])
    		-- else
    		-- 	armsTypeStr = armsTypeStr .. getlocal("alienArms_fontNew"..v)..getlocal("alienArms_name_step"..armsStepCfg.exCondition[2][1])
    		-- end
    		table.insert(tmpStrTb,getlocal("alienArms_fontNew"..v))
    		table.insert(tmpStrTb,getlocal("alienArms_name_step"..armsStepCfg.exCondition[2][1]))
    		table.insert(armsType,v)
    	end
    	local vo = {}
        vo.text =  getlocal("alienArms_exCondition",{tmpStrTb[1],tmpStrTb[2],tmpStrTb[3],tmpStrTb[4],armsStepCfg.exCondition[2][2]})
        for k,v in pairs(armsType) do
        	if self:getArmsPointNum(v,armsStepCfg.exCondition[2][1])>=armsStepCfg.exCondition[2][2] then
	    		vo.flag = true
	    		do break end
	    	end 
        end
    	table.insert(strTb,vo)
    end
    if armsStepCfg.baseCondition then
        local armsTypeStr = getlocal("alienArms_fontNew"..armsStepCfg.baseCondition[1])
        local vo = {}
        vo.text = getlocal("alienArms_baseCondition",{armsTypeStr,getlocal("alienArms_name_step"..armsStepCfg.baseCondition[2][1]),armsStepCfg.baseCondition[2][2]})
    	if self:getArmsPointNum(armsStepCfg.baseCondition[1],armsStepCfg.baseCondition[2][1])<armsStepCfg.baseCondition[2][2] then
    		vo.flag = false
    	else
    		vo.flag = true
    	end
    	table.insert(strTb,vo)
    end
    if armsStepCfg.condition then
    	for k,v in pairs(armsStepCfg.condition) do
    		local vo = {}
    		vo.text = getlocal("alienArms_armsUnlock",{self:getArmsName(k),v})
    		if self:getArmsLevel(k)<v then
				vo.flag = false
	    	else
	    		vo.flag = true
	    	end
	    	table.insert(strTb,vo)
    	end
    end
    return strTb
end

-- 获取抽奖配置
function alienArmsVoApi:getLotteryCfg(costType,numIndex)
	local lTypeTb = {{"c3","c4"},{"c1","c2"}}
	local lotteryType = lTypeTb[costType][numIndex]
	return alienArmsCfg.raffle[lotteryType],lotteryType
end

-- 获取抽奖的消耗
function alienArmsVoApi:getLotteryCost(costType,numIndex)
	local cfg = self:getLotteryCfg(costType,numIndex)
	local lotteryNum = self:getLotteryNum(costType,numIndex)
	local priceLen = #(cfg.costNum)
	local function getPrice(times)
		if times>priceLen then
			return cfg.costNum[priceLen]
		else
			return cfg.costNum[times]
		end
	end
	local cost = 0
	for k=1,cfg.buyTimes do
		lotteryNum = lotteryNum + 1
		cost = cost + getPrice(lotteryNum)
	end
	return cost
end

-- 获取抽奖配置次数
function alienArmsVoApi:getLotteryCfgNum(costType,numIndex)
	local cfg = self:getLotteryCfg(costType,numIndex)
	return cfg.times
end

function alienArmsVoApi:getLotteryTimes(lotteryType)
	if lotteryType=="c4" then
		return self.lotteryInfo["c3"] or 0
	else
		return self.lotteryInfo[lotteryType] or 0
	end
end

-- 获取已经抽奖次数
function alienArmsVoApi:getLotteryNum(costType,numIndex)
	local lTypeTb = {{"c3","c4"},{"c1","c2"}}
	local lotteryType = lTypeTb[costType][numIndex]
	return self:getLotteryTimes(lotteryType),lotteryType
end

-- 获取货币剩余
-- costType:1=钻石 2=（numIndex：1=异星晶尘 2=异星晶岩）
function alienArmsVoApi:getCoinNum(costType,numIndex)
	local bRet = 0
	if costType==1 then
		bRet = playerVoApi:getGems()
	else
		if numIndex==1 then
			bRet = alienTechVoApi:getAlienResByType("r1")
		else
			bRet = alienTechVoApi:getAlienResByType("r2")
		end
	end
	return bRet
end

-- 设置货币剩余
-- costType:1=钻石 2=（numIndex：1=异星晶尘 2=异星晶岩）
function alienArmsVoApi:setCoinNum(costType,numIndex,num)
	if costType==1 then
		playerVoApi:setGems(num)
	else
		if numIndex==1 then
			alienTechVoApi:setAlienResByType("r1",num)
		else
			alienTechVoApi:setAlienResByType("r2",num)
		end
	end
end

-- 获取仓库资源
function alienArmsVoApi:getResBag()
	return self.alienArmsRes
end

-- 获取仓库资源数量
function alienArmsVoApi:getResNumFromBg(key)
	return self.alienArmsRes[key] or 0
end

-- 获取战略名字
function alienArmsVoApi:getArmsName(armsId)
	local cfg = self:getArmsCfg(armsId)
	local aType = string.sub(armsId,1,1)
	local nameStr = ""
	if aType=="t" then
		nameStr = getlocal("alienArms_fontNew"..cfg.group)..G_gerAddSpaceStr()..getlocal("alienArms_name_step"..cfg.step)
		local buffName = ""
		for k,v in pairs(cfg.attType) do
			local buffCfg = buffEffectCfg[v]
			buffName = buffName..getlocal("char_bracke_useful",{getlocal(buffCfg.name)})
		end
		nameStr = getlocal("alienArms_name_main",{nameStr,buffName})
	elseif aType=="s" then
		nameStr = getlocal("alienArms_name_branch",{getlocal("alienArms_fontNew"..cfg.group),getlocal("medal_name_part"..cfg.name)})
	end
	return nameStr
end

-- 获取战略描述
function alienArmsVoApi:getArmsDesc(armsId)
	local cfg = self:getArmsCfg(armsId)
	local shipStr = ""
	if cfg.shipType then
		for k,v in pairs(cfg.shipType) do
			if shipStr~="" then
				shipStr = shipStr..getlocal("and_text")
			end
			shipStr = shipStr..getlocal("alienArms_ship_name"..v)
		end
	end
	local armsStepCfg = self:getTreeCfg(cfg.group,cfg.step)
	return getlocal("alienArms_desc_branch",{getlocal("serverCompetition_ship_color_"..G_shipColorMap[armsStepCfg.troopLevel]),getlocal("alienArms_font"..cfg.group),shipStr})
end

-- 获取战略icon图片名
function alienArmsVoApi:getArmsIconPicName(armsId)
	local cfg = self:getArmsCfg(armsId)
	return cfg.icon
end

-- 获取战略iconBg图片名
function alienArmsVoApi:getArmsIconBgPicName(armsId)
	local cfg = self:getArmsCfg(armsId)
	return cfg.iconbg
end

-- 获取战略的属性加成 当前等级的和下一个等级的
function alienArmsVoApi:getArmsAttValue(armsId,level,index)
	local armsCfg = self:getArmsCfg(armsId)
	if level<=0 then
		return 0
	else
		return armsCfg.att[level][index]
	end
end

-- 获取战略升级需要的道具
function alienArmsVoApi:getUpgradeCostProp(armsId,level)
	local armsCfg = self:getArmsCfg(armsId)
	local tb = {alienArms=armsCfg.lvCost[level+1]}
	return tb
end

-- 获取分支属性等级上限
function alienArmsVoApi:getBranchMaxLv(armsType)
	local stepCfg = alienArmsCfg.cliBranch[armsType]
	local index = 1
	for k,v in pairs(stepCfg.lvStepLevel) do
		if self:getArmsPointNum(armsType,v[1])>=v[2] then
			index = k
		end
	end
	return stepCfg.maxLv[index]
end

-- 战略是否满级
function alienArmsVoApi:checkArmsMaxLevel(armsId)
	local armsCfg = self:getArmsCfg(armsId)
	local maxLv = 0
	if armsCfg.maxLv then
		maxLv = armsCfg.maxLv
	else
		maxLv = self:getBranchMaxLv(armsCfg.group)
	end
	if self:getArmsLevel(armsId)>=maxLv then
		return true,maxLv
	else
		return false,maxLv
	end
end

-- 获取该分支的所有属性id
function alienArmsVoApi:getBranchSidList(armsType)
	return alienArmsCfg.cliBranch[armsType].subTree
end

-- 获取该分支的属性信息
function alienArmsVoApi:getBranchLevel(sid)
	return self.branchInfo[sid]
end

-- 获取该分支属性镶嵌的槽位
function alienArmsVoApi:getBranchEquipPos(sid)
	for armsType,v in pairs(self.equipBranch) do
		for index,key in pairs(v) do
			if key==sid then
				return armsType,index
			end
		end
	end
end

-- 获取槽位镶嵌的分支属性
function alienArmsVoApi:getBranchEquipSid(armsType,index)
	local sid = 0
	if self.equipBranch[armsType] and self.equipBranch[armsType][index] then
		sid = self.equipBranch[armsType][index]
	end
	return sid
end

-- 获取分支属性等级限制的描述
function alienArmsVoApi:getBranchMaxLvStr(armsType)
	local strTb = {}
	local armsStepCfg = self:getTreeCfg(armsType)
	for k,v in pairs(armsStepCfg.maxLv) do
		local step = armsStepCfg.lvStepLevel[k][1]
		local level = armsStepCfg.lvStepLevel[k][2]
		local str = getlocal("alienArms_branchMaxLvPrompt",{v})..getlocal("alienArms_baseCondition",{getlocal("alienArms_fontNew"..armsType),getlocal("alienArms_name_step"..step),level})
		table.insert(strTb,str)
	end
	return strTb
end

-- 刷新战略的所有加成
function alienArmsVoApi:refreshArmsAddBuff()
	-- 带兵量
	self.troopAdd = 0
	-- 行军速度
	self.moveSpeed = 0

	-- 常规舰船属性
	self.normalAtt = {}
	-- 特战舰船属性
	self.specialAtt = {}
	-- 所有舰船属性加成
	self.commonAtt = {}

	-- 常规舰船分支属性加成 
	self.branchNormalAtt = {}
	-- 部分特战分支属性加成 
	self.branchSpecialAtt = {}
	-- 部分舰船分支属性加成 
	self.branchCommonAtt = {}

	for armsId,level in pairs(self.allAlienArms) do
		if level>0 then
			local cfg = self:getArmsCfg(armsId)
			if cfg.attType then
				local stepCfg = self:getTreeCfg(cfg.group,cfg.step)
				for idx,buffId in pairs(cfg.attType) do
					local buffCfg = buffEffectCfg[buffId]
					if buffCfg then
						if buffCfg.key=="add" then -- 带兵量
							self.troopAdd = self.troopAdd + cfg.att[level][idx]
						elseif buffCfg.key=="moveSpeed" then -- 行军速度
							self.moveSpeed = self.moveSpeed + cfg.att[level][idx]
						else -- 十围属性
							if stepCfg.isSpecial==0 then -- 常规
								if self.normalAtt[tostring(stepCfg.troopLevel)]==nil then
									self.normalAtt[tostring(stepCfg.troopLevel)] = {}
								end
								if self.normalAtt[tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
									self.normalAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = 0
								end
								self.normalAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = self.normalAtt[tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[level][idx]
							elseif stepCfg.isSpecial==1 then -- 特战
								if self.specialAtt[tostring(stepCfg.troopLevel)]==nil then
									self.specialAtt[tostring(stepCfg.troopLevel)] = {}
								end
								if self.specialAtt[tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
									self.specialAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = 0
								end
								self.specialAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = self.specialAtt[tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[level][idx]
							else -- 所有
								if self.commonAtt[tostring(stepCfg.troopLevel)]==nil then
									self.commonAtt[tostring(stepCfg.troopLevel)] = {}
								end
								if self.commonAtt[tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
									self.commonAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = 0
								end
								self.commonAtt[tostring(stepCfg.troopLevel)][buffCfg.key] = self.commonAtt[tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[level][idx]
							end
						end
					end
				end
			end
		end
	end
	
	for armsType,vo in pairs(self.equipBranch) do -- 镶嵌的
		for pos,armsId in pairs(vo) do
			if armsId~=0 then
				local cfg = self:getArmsCfg(armsId)
				if cfg.attType then
					local stepCfg = self:getTreeCfg(cfg.group,cfg.step)
					for idx,buffId in pairs(cfg.attType) do
						local buffCfg = buffEffectCfg[buffId]
						if cfg.shipType then
							for k,fleetType in pairs(cfg.shipType) do
								if stepCfg.isSpecial==0 then -- 常规
									if self.branchNormalAtt[tostring(fleetType)]==nil then
										self.branchNormalAtt[tostring(fleetType)] = {}
									end
									if self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)]==nil then
										self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)] = {}
									end
									if self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
										self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = 0
									end
									self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = self.branchNormalAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[self:getBranchLevel(armsId)][idx]
								elseif stepCfg.isSpecial==1 then -- 特战
									if self.branchSpecialAtt[tostring(fleetType)]==nil then
										self.branchSpecialAtt[tostring(fleetType)] = {}
									end
									if self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)]==nil then
										self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)] = {}
									end
									if self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
										self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = 0
									end
									self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = self.branchSpecialAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[self:getBranchLevel(armsId)][idx]
								else -- 所有
									if self.branchCommonAtt[tostring(fleetType)]==nil then
										self.branchCommonAtt[tostring(fleetType)] = {}
									end
									if self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)]==nil then
										self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)] = {}
									end
									if self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key]==nil then
										self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = 0
									end
									self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] = self.branchCommonAtt[tostring(fleetType)][tostring(stepCfg.troopLevel)][buffCfg.key] + cfg.att[self:getBranchLevel(armsId)][idx]
								end
							end 
						end
					end
				end
			end
		end
	end
end

-- 获取带兵量加成
function alienArmsVoApi:getAddTroopsNum()
	return self.troopAdd
end

-- 获取行军速度加成
function alienArmsVoApi:getMoveSpeedAdd()
	return self.moveSpeed
end

-- 获取一类舰船的加成
function alienArmsVoApi:getAddAttByFleetType(fleetId)

	local fleetType = tankCfg[fleetId].type -- string 舰船类型 1 2 4 8
	local fleetSpecial = tankCfg[fleetId].isSpecial -- number 是否为特战船 0 1
	local fleetLevel = tankCfg[fleetId].level -- number 舰船颜色品质 

	local attUp = {}

	local function addHandler(buffTb,valueTb)
		if buffTb then
			for k,v in pairs(buffTb) do
				if fleetLevel>=tonumber(k) then -- 判断舰船的颜色
					for key,value in pairs(v) do
						if valueTb[key]==nil then
							valueTb[key] = 0
						end
						valueTb[key] = valueTb[key] + value
					end
				end
			end
		end
	end
		
	-- 主干战略 所有buff
	if self.commonAtt then
		addHandler(self.commonAtt,attUp)
	end

	-- 分支战略 所有buff
	if self.branchCommonAtt and self.branchCommonAtt[fleetType] then
		addHandler(self.branchCommonAtt[fleetType],attUp)
	end

	if fleetSpecial==0 then -- 常规
		if self.normalAtt then
			addHandler(self.normalAtt,attUp)
		end 
		if self.branchNormalAtt and self.branchNormalAtt[fleetType] then
			addHandler(self.branchNormalAtt[fleetType],attUp)
		end
	elseif fleetSpecial==1 then -- 特战
		if self.specialAtt then
			addHandler(self.specialAtt,attUp)
		end 
		if self.branchSpecialAtt and self.branchSpecialAtt[fleetType] then
			addHandler(self.branchSpecialAtt[fleetType],attUp)
		end
	end

	return attUp
end

-- 获取buff加成字符串
function alienArmsVoApi:getBuffValueStr(buffId,value)
	local valueStr = value
	local buffCfg = buffEffectCfg[tonumber(buffId)]
    if buffCfg and buffCfg.showType==1 then
       	valueStr = (valueStr*100).."%"
    end
    valueStr = "+"..valueStr
    return valueStr
end

-- 是否触发专精战略引导
function alienArmsVoApi:checkUnlockBranch(armsType)
	local cfg = self:getTreeCfg(armsType)
	if cfg.baseCondition then
		-- 满足解锁条件
		if self:getArmsPointNum(cfg.baseCondition[1],cfg.baseCondition[2][1])>=cfg.baseCondition[2][2] then
			-- 还没有触发过引导
			if otherGuideMgr:checkGuide(101)==false then
				return true
			end
		end
	end
	do return false end
end

-- 获取每个系的总等级，armsType==4则返回装备的专精战略
function alienArmsVoApi:getArmasTotalLevel(armsType)
	if armsType==4 then
		local level = 0 
		for k=1,3 do
			for kk=1,2 do
				local equipSid = alienArmsVoApi:getBranchEquipSid(k,kk)
				if equipSid and equipSid~=0 then
					level = level + self:getArmsLevel(equipSid)
				end
			end
		end
		return level
	else
		return self:getArmsPointNum(armsType)
	end
end

-- 获取历史最高层数
function alienArmsVoApi:getHistoryLayerNum()
	return self.historyLayerNum
end

------------------------------------------------------------
-- 请求初始化数据
function alienArmsVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:alienArmsInit(initCallBack)
end

function alienArmsVoApi:checkInitData(callBack)
	if self.initTime == nil or self.initTime <= 0 then
		self:initData(callBack)
	else
		callBack()
	end
end

-- 异星战略主面板
function alienArmsVoApi:showEnterDialog(layerNum,defaltTab)
	if base.alienArmsSwitch~=1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienArmsDialog"
	    local td=alienArmsDialog:new(defaltTab)
	    local tabStr = { getlocal("alienArms_tab1"),getlocal("alienArms_tab2"), getlocal("alienArms_tab3")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("alienArms_name"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	local function techCallBack()
		self:initData(showDialog)
	end
	alienTechVoApi:getTechData(techCallBack)
end

-- 战略资源
function alienArmsVoApi:showResDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienArmsResDialog"
	    local td=alienArmsResDialog:new()
	    local tabStr = { getlocal("alienArms_res_tab1"),getlocal("alienArms_res_tab2")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("alienArms_armsRes"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	showDialog()
end

-- 分支属性列表
function alienArmsVoApi:showBranchDialog(layerNum,armsType,equipPos,callBack)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienArmsBranchDialog"
	    local td=alienArmsBranchDialog:new(armsType,equipPos,callBack)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienArms_branchArms"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)

		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==101 then
                otherGuideMgr:toNextStep(102)
            end
        end
	end
	showDialog()
end

-- 升级小面板
function alienArmsVoApi:showUpgradeSmallDialog(layerNum,parent,armsId,callBack)
    require "luascript/script/game/scene/gamedialog/alienArms/alienArmsUpgradeSD"
    local td=alienArmsUpgradeSD:new(armsId)
    td:init(layerNum,parent,callBack)
end


--------------------------------------------------------------
---------------------------- 异能塔 ---------------------------

--获得最大层数
function alienArmsVoApi:getTowerLayerMax()
	if base.alienTowerHighSwitch == 1 then
		return alienArmsCfg.main.towerStep[2]
	end
	return alienArmsCfg.main.towerStep[1]
end
-- 获取当前层数
function alienArmsVoApi:getTowerLayerNum()
	return self.towerLayer
end

-- 获取当前层数显示（最大值为配置）
function alienArmsVoApi:getTowerLayerNumForShow()
	local maxStep = self:getTowerLayerMax()
	return (self.towerLayer>maxStep and maxStep or self.towerLayer)
end

-- 获取当前层数的关卡配置
function alienArmsVoApi:getTowerLayerCfg(tower)
	return alienArmsCfg.tower[tower or self:getTowerLayerNum()]
end

-- 获取当前层数难度的关卡配置
function alienArmsVoApi:getTowerCfgByDiff(tower,diff)
	return self:getTowerLayerCfg(tower)[diff or self:getSelectedDifficult()]
end

-- 设置当前选择的难度
function alienArmsVoApi:setSelectedDifficult(diff)
	self.selectDiff = diff
end

-- 获取当前选择的难度
function alienArmsVoApi:getSelectedDifficult()
	return self.selectDiff
end

-- 获取布阵屏蔽位置
function alienArmsVoApi:getForbidPosTb(diff)
	local cfg = self:getTowerCfgByDiff(nil,diff)
	local bRet = {1,1,1,1,1,1}
	local num = 0
	for k,v in pairs(cfg.fightPlace) do
		bRet[v] = 0
		num = num + 1
	end
	return bRet,num
end

-- 当前是否在挑战时间内
function alienArmsVoApi:checkCanFight()
	local zeroTime = G_getWeeTs(base.serverTime)
	if base.serverTime>=(zeroTime+alienArmsCfg.main.towerTime[1]*3600) and base.serverTime<=(zeroTime+alienArmsCfg.main.towerTime[2]*3600) then
		return true
	else
		return false,(zeroTime+alienArmsCfg.main.towerTime[1]*3600)-base.serverTime
	end
end

-- 检查当前是否可以挑战，有提示
function alienArmsVoApi:checkFightAndPrompt()
	if self:checkCanFight()==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienTower_fightClose_prompt"),28)
		return false
	end
	local flag = self:checkTowerEnd()
	if flag>0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienTower_loseTimes_prompt"..flag),28)
		return false
	end
	return true
end

-- 获取关卡的推荐战力
function alienArmsVoApi:getTowerProposePower()
	return alienArmsCfg.tower[self:getTowerLayerNum()][self:getSelectedDifficult()].fighting or 0 
end

-- 获取剩余可失败次数
function alienArmsVoApi:getCanLoseTimes()
	return (alienArmsCfg.main.towerChance - self.loseTimes)
end

-- 今天的挑战是否已经结束
function alienArmsVoApi:checkTowerEnd()
	local bRet = 0
	if self:getTowerLayerNum()>self:getTowerLayerMax() then
		bRet = 1
	elseif self:getCanLoseTimes()<0 then
		bRet = 2
	end
	return bRet
end


-- 获取当前能领取的奖励
function alienArmsVoApi:getRewardList()
	return self.rewardList or {}
end

-- 当前是否有可领取或可购买的宝箱
function alienArmsVoApi:checkCanReward()
	local num1,num2 = 0,0
	local list = self:getRewardList()
	for k,v in pairs(list) do
		if v[3]==0 then
			num1 = num1 + 1
		end
		if v[4]==0 then
			num2 = num2 + 1
		end
	end
	if num1>0 or num2>0 then
		return true,num1,num2
	else
		return false,num1,num2
	end
end

-- 获取当前能购买的buff
function alienArmsVoApi:getBuyBuffList()
	local bRet = {}
	if self.buyBuffList then
		for k,v in pairs(self.buyBuffList) do
			if v[3]==0 and self:getTowerLayerNum()>=v[1] then
				v[4] = k
				table.insert(bRet,v)
			end
		end
	end
	return bRet
end

-- 获取异能塔buff配置
function alienArmsVoApi:getTowerBuffCfg(key)
	return alienArmsCfg.towerAtt[key]
end

-- 获取关卡的敌军部队
function alienArmsVoApi:getTroopInfo()
	if self.npcTroopList and self.npcTroopList[2]==self:getTowerLayerNum() then
		local troop = self.npcTroopList[1][self:getSelectedDifficult()]
		-- 格式转换，将 a10001 转成 10001
        for k,v in pairs(troop) do
            if v[1] and type(v[1])=="string" and v[2] and v[2]>0 then
                troop[k][1] = tonumber(RemoveFirstChar(v[1]))
            end
        end
		return troop
	else
		return {}
	end
end

-- 获取当前剩余星星数
function alienArmsVoApi:getStarNum()
	return self.starNum
end

-- 获取当前所有加成
function alienArmsVoApi:getAllBuffList()
	local list = {}
	if self.buyBuffList then
		for k,v in pairs(self.buyBuffList) do
			if v[3]>0 and self:getTowerLayerNum()>=v[1] then
				local towerBuffCfg = self:getTowerBuffCfg(v[2][v[3]])
				if list[tostring(towerBuffCfg.attType)]==nil then
					list[tostring(towerBuffCfg.attType)] = 0
				end
				list[tostring(towerBuffCfg.attType)] = list[tostring(towerBuffCfg.attType)] + towerBuffCfg.att
			end
		end
	end
	local bRet = {}
	for k,v in pairs(list) do
		local buffCfg = buffEffectCfg[tonumber(k)]
		local vo = {key=tonumber(k),value=v,index=buffCfg.index}
		table.insert(bRet,vo)
	end
	local function sortFunc()
		if a and b and a.index and b.index then
            return a.index<b.index
        end
	end
	table.sort(bRet,sortFunc)
	return bRet
end

-- 获取可扫荡层数
function alienArmsVoApi:getRaidLayerNum()
	local num = 0
	local wipeStep
    if base.alienTowerHighSwitch == 1 then
    	wipeStep = alienArmsCfg.main.wipeStep[2]
    else
    	wipeStep = alienArmsCfg.main.wipeStep[1]
    end
	for k,v in pairs(wipeStep) do
		if self.raidLayer>=v[1] then
			num = v[2]
		else 
			do break end
		end
	end
	return num
end

-- 获取可以扫荡的最大层数
function alienArmsVoApi:getMaxRaidLayerNum()
	local maxStep = 0
	local wipeStep
    if base.alienTowerHighSwitch == 1 then
    	wipeStep = alienArmsCfg.main.wipeStep[2]
    else
    	wipeStep = alienArmsCfg.main.wipeStep[1]
    end
	for k,v in pairs(wipeStep) do
		if v[2] > maxStep then
			maxStep = v[2]
		end
	end
	return maxStep
end

-- 刚才打的层数是否有星星商店
function alienArmsVoApi:checkHasStarShop(layer)
	local starShop
	if base.alienTowerHighSwitch == 1 then
		starShop = alienArmsCfg.main.starShop[2]
	else
		starShop = alienArmsCfg.main.starShop[1]
	end
	for k,v in pairs(starShop) do
		if layer==v then
			return true
		end
	end
	do return false end
end

-- 获取异能塔的有宝箱的层数
function alienArmsVoApi:getHasRewardLayer()
	local retTb = {}
	local maxStep = alienArmsVoApi:getTowerLayerMax()
	for k,v in pairs(alienArmsCfg.tower) do
		if k <= maxStep and v[1] and v[1].gift then
			table.insert(retTb,k)
		end
	end
	return retTb
end

-- 获取当前选择奖励
function alienArmsVoApi:getChooseIdx()
	return self.chooseIdx
end

-- 获取当前任务列表
function alienArmsVoApi:getTask()
	return self.task
end

-- 获取保底描述
function alienArmsVoApi:getBaodiStr()
	local times = self.times
	local needTimes = 10 - (self.times % 10)
	local str
	if needTimes == 1 then
		str = getlocal("alienArms_resBaodi2")
	else
		str = getlocal("alienArms_resBaodi",{needTimes})
	end
	return str
end

-- 异能塔欢迎界面
function alienArmsVoApi:showTowerHelloDialog(layerNum)
	if base.alienTowerSwitch~=1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienTowerHelloDialog"
	    local td=alienTowerHelloDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienTower_name"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:initData(showDialog)
end

-- 异能塔主面板
function alienArmsVoApi:showTowerMainDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienTowerMainDialog"
	    local td=alienTowerMainDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienTower_name"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	showDialog()
end

-- 异能塔 设置出战阵型
function alienArmsVoApi:showTowerSetTroopDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienTowerSetTroopDialog"
	    local td=alienTowerSetTroopDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetCard"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	showDialog()
end

-- 异能塔 敌军部队
function alienArmsVoApi:showTroopInfoSmallDialog(layerNum,parent,closeCallBack)
    require "luascript/script/game/scene/gamedialog/alienArms/alienTowerTroopInfoSD"
    local td=alienTowerTroopInfoSD:new()
    local troop = {troops=self:getTroopInfo()}
    td:init(layerNum,parent,troop,closeCallBack)
end

-- 异能塔 领奖小面板
function alienArmsVoApi:showTowerRewardSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/alienArms/alienTowerRewardSD"
    local td=alienTowerRewardSD:new()
    td:init(layerNum,parent)
end

-- 异能塔 买buff小面板
function alienArmsVoApi:showTowerBuyBuffSmallDialog(layerNum,parent)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/alienArms/alienTowerBuyBuffSD"
	    local td=alienTowerBuyBuffSD:new()
	    td:init(layerNum,parent)
	end
    showDialog()
end

-- 异能塔 所有buff加成
function alienArmsVoApi:showTowerBuffInfoSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/alienArms/alienTowerBuffInfoSD"
    local td=alienTowerBuffInfoSD:new()
    td:init(layerNum,parent)
end

-- 异能塔 奖励预览
function alienArmsVoApi:displayRewardList(layerNum,rewardTb,titleStr,desStr,btnInfo,closeCallBack)
	local btnTb = {}
	if btnInfo and #btnInfo>0 then
		for k,v in pairs(btnInfo) do
			table.insert(btnTb,{name=v.name,tag=v.tag,callback=v.handler})
		end
	end
	bagVoApi:showPropDisplaySmallDialog(layerNum,rewardTb,titleStr,desStr,btnTb,closeCallBack)
end

-- 异能塔 随机奖励预览
function alienArmsVoApi:showRandomReward(layerNum,item)
	local sbReward = G_rewardFromPropCfg(item.key)
	local desStr = ""
	local random = propCfg[item.key].isRandom
	if random and random==1 then
	    desStr=getlocal("database_des1")
	elseif random and random==0 then
	    desStr=getlocal("database_des2")
	else
	    desStr=getlocal("database_des3")
	end
	self:displayRewardList(layerNum,sbReward,item.name,desStr)
end

-- 异能塔 宝箱奖励展示
function alienArmsVoApi:showTowerAwardSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/alienArms/alienTowerShowAwardSD"
    local td=alienTowerShowAwardSD:new()
    td:init(layerNum,parent)
end

-- 异能塔 任务
function alienArmsVoApi:showTask(layerNum)
	require "luascript/script/game/scene/gamedialog/alienArms/alienArmsTaskDialog"
	local td=alienArmsTaskDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("task"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

