require "luascript/script/config/gameconfig/redEquipCfg"
require "luascript/script/config/gameconfig/equipTreeCfg"

-- 红色超级装备(包含超级装备科技)
redEquipVoApi=
{	
	initTime = 0, -- 初始化时间戳

	lastLotteryTime = {}, -- 最近的抽奖时间
	redLotteryTimes = {}, -- 抽奖次数

	equipTreeData = nil, -- 装备科技数据
	equipTreeSkillData = nil, -- 科技技能数据
	equipTreeLock = nil, -- 科技树解锁
	equipTreeSkillLock = nil, -- 科技树技能解锁

	tmpEquipSkill = nil, -- 临时选择的装备技能
	battleEquipSkill = {}, -- 所有战斗的装备技能
	attackEquipSkill = nil, -- 所有出征的装备技能
}

function redEquipVoApi:clear()
	
	self.initTime = 0 -- 初始化时间戳

	self.lastLotteryTime = {}
	self.redLotteryTimes = {}

	self.equipTreeData = nil -- 装备科技数据
	self.equipTreeSkillData = nil -- 科技技能数据
	self.equipTreeLock = nil -- 科技树解锁
	self.equipTreeSkillLock = nil -- 科技树技能解锁

	self.tmpEquipSkill = nil
	self.battleEquipSkill = {}
	self:clearEquipTreeSkill()
end

function redEquipVoApi:isOpen()
	if base.redEquipSwitch==1 then
		return true
	else
		return false
	end
end

function redEquipVoApi:techTreeIsShow()
	if base.seTechTreeSwitch==1 and playerVoApi:getPlayerLevel()>=equipTreeCfg.main.showlevel then
		return true
	else
		return false
	end
end

function redEquipVoApi:techTreeOpen()
	if base.seTechTreeSwitch==1 and playerVoApi:getPlayerLevel()>=equipTreeCfg.main.unlocklevel then
		return true
	else
		return false
	end
end

-- 通过红色装备id获取红色装备基础配置
function redEquipVoApi:getRedEquipCfg(redId)
	return G_clone(redEquipCfg.redSe[redId])
end

-- 通过橙色装备id获取红色装备详细配置
function redEquipVoApi:getRedEquipCfgByOrange(equipId,equipVo)
	
	local orangeCfg = superEquipVoApi:getEquipCfgById(equipId)
	local redTmpCfg = self:getRedEquipCfg(orangeCfg.redID)
	redTmpCfg.orangeKey = equipId
	redTmpCfg.lv = orangeCfg.lv
	redTmpCfg.breakCost = redEquipCfg.main.breakCost
	redTmpCfg.redKey = orangeCfg.redID
	redTmpCfg.lvTo = orangeCfg.lvTo

	if orangeCfg.attUp then
		redTmpCfg.attUp = G_clone(orangeCfg.attUp)
		-- 计算突破之后的属性加成
		for k,v in pairs(redTmpCfg.attUp) do
			if k=="troopsAdd" then -- 带兵量衰减
				redTmpCfg.attUp[k] = redTmpCfg.attUp[k]*(1+redTmpCfg.initialUp)
			else
				redTmpCfg.attUp[k] = redTmpCfg.attUp[k]*(1+redTmpCfg.initialUp)
			end
		end
		redTmpCfg.oldAttUp = G_clone(redTmpCfg.attUp) -- 突破之后，保存原始值，方便升星的时候比较
	end

	if orangeCfg.attStr then
		redTmpCfg.attStr = orangeCfg.attStr*(1+redTmpCfg.initialUp)
	end

	if orangeCfg.qiangdu then
		redTmpCfg.qiangdu = orangeCfg.qiangdu*(1+redTmpCfg.initialUp)
	end

	if orangeCfg.upCost then
		redTmpCfg.upCost = G_clone(orangeCfg.upCost)
	end

	if orangeCfg.skill then
		redTmpCfg.skill = G_clone(orangeCfg.skill)
		redTmpCfg.skill[1] = redTmpCfg.skillID
	end

	-- 分解配置
	if orangeCfg.deCompose then
		redTmpCfg.deCompose = G_clone(orangeCfg.deCompose)
	end

	if equipVo and equipVo.riseStar then
		-- 计算升星的属性加成
		local riseStarUp = 1 + self:getAttUpByRiseStar(redTmpCfg.redKey,equipVo.riseStar)


		redTmpCfg.attStr = redTmpCfg.attStr*riseStarUp
		redTmpCfg.qiangdu = redTmpCfg.qiangdu*riseStarUp

		if redTmpCfg.attUp then
			for k,v in pairs(redTmpCfg.attUp) do
				if k=="troopsAdd" then -- 带兵量衰减
					local riseStarUp1 = 1 + self:getAttUpByRiseStar(redTmpCfg.redKey,equipVo.riseStar)*redEquipCfg.main.addWeaken
					redTmpCfg.attUp[k] = redTmpCfg.attUp[k]*riseStarUp1
				else
					redTmpCfg.attUp[k] = redTmpCfg.attUp[k]*riseStarUp
				end
			end
		end
		-- 升星对技能等级的提升
		if redTmpCfg.skill then
			redTmpCfg.oldSkillLv = redTmpCfg.skill[2]
			redTmpCfg.skill[2] = redTmpCfg.skill[2] + self:getSkillUpByRiseStar(redTmpCfg.redKey,equipVo.riseStar)
		end

		-- 统计分解所得
		if redTmpCfg.deCompose then
			local deComposeTb = {}
			if redTmpCfg.breakCost then
				local breakTb = redTmpCfg.breakCost.p
				if breakTb then
					for k,v in pairs(breakTb) do
						if deComposeTb[k] then
							deComposeTb[k] = deComposeTb[k] + v
						else
							deComposeTb[k] = v
						end
					end
				end
			end
			for starNum=1,equipVo.riseStar do
				local riseStarTb = self:getRiseStarCostProp(starNum,redTmpCfg.redKey)
				riseStarTb = riseStarTb.p
				if riseStarTb then
					for k,v in pairs(riseStarTb) do
						if deComposeTb[k] then
							deComposeTb[k] = deComposeTb[k] + v
						else
							deComposeTb[k] = v
						end
					end
				end
			end
			for k,v in pairs(deComposeTb) do
				deComposeTb[k] = self:getDecomposeNum(v)
			end
			for k,v in pairs(deComposeTb) do
				if redTmpCfg.deCompose[k] then
					redTmpCfg.deCompose[k] = redTmpCfg.deCompose[k] + v
				else
					redTmpCfg.deCompose[k] = v
				end 
			end
		end
	end

	if redTmpCfg.attUp then
		for k,v in pairs(redTmpCfg.attUp) do
			redTmpCfg.attUp[k] = self:formatEffectValue(k,v)
		end
	end

	if redTmpCfg.attStr then
		redTmpCfg.attStr = math.ceil(redTmpCfg.attStr)
	end

	if redTmpCfg.qiangdu then
		redTmpCfg.qiangdu = math.ceil(redTmpCfg.qiangdu)
	end

	redTmpCfg.color = orangeCfg.color + 1
	
	if orangeCfg.etype then
		redTmpCfg.etype = orangeCfg.etype
	end

	return redTmpCfg
end

-- 根据当初消耗的材料，计算出分解所得，先算总和，再衰减
function redEquipVoApi:getDecomposeNum(num)
	return math.ceil(num*redEquipCfg.main.decomposeRate)
end

-- 通过红色装备id获取红色装备详细配置
function redEquipVoApi:getRedEquipCfgByRed(redId,equipVo)
	if redId==nil or redId==0 then
		do return end
	end	
	local function getCfg(key,vo)
		local detailCfg = nil
		local redEquipVo = vo
		if redEquipVo==nil then
			redEquipVo = redEquipVoApi:getEquipDataById(key)
		end
		if redEquipVo==nil then
			local redCfg = self:getRedEquipCfg(key)
			if redCfg then
				detailCfg = self:getRedEquipCfgByOrange(redCfg.orangeID[1])
			end
		else
			detailCfg = self:getRedEquipCfgByOrange(redEquipVo.orangeKey,redEquipVo)
		end
		return detailCfg
	end
	local cfg = getCfg(redId,equipVo)
	local redEquipVo = nil
	-- 到此处，如果还没找到配置，尝试拆分redId字符串，如果是 **|**|** 说明是新格式
	if cfg==nil then
		local findSymbol = string.find(redId,"|")
		if findSymbol and findSymbol>0 then
			local strTb = Split(redId,"|")
			local redKey = strTb[1]
			local riseStar = tonumber(strTb[2])
			local orangeKey = strTb[3]
			local vo = {redKey,riseStar,orangeKey}
			redEquipVo = superEquipVo:new()
            redEquipVo:initWithData(redKey,1,true,vo)
			cfg = self:getRedEquipCfgByOrange(orangeKey,redEquipVo)
		end
	end
	return cfg,redEquipVo
end

-- 通过唯一id获取红色装备数据
function redEquipVoApi:getEquipDataById(id)
	local list = superEquipVoApi:getRedEquipList()
	if list then
		for k,v in pairs(list) do
			if v.id==id then
				return v
			end
		end
	end
end

-- 通过唯一id获取红色装备key
function redEquipVoApi:getEquipKeyById(id)
	local equipData = self:getEquipDataById(id)
	if equipData and equipData.key then
		return equipData.key,equipData
	end
end

-- 获取红色装备的星阶
-- star=后端存的一个值
-- step=每一星需要多少阶 
function redEquipVoApi:getRiseStarAndStep(star,redKey)
	local redCfg = self:getRedEquipCfg(redKey)
    return math.floor(star/redCfg.stepNum),star%redCfg.stepNum
end

-- 红色装备升星是否max
function redEquipVoApi:checkRiseStarMax(rid)
	local equipVo = self:getEquipDataById(rid)
	local redCfg = self:getRedEquipCfg(equipVo.key)
    if equipVo and redCfg and equipVo.riseStar>=(redCfg.starNum*redCfg.stepNum) then
    	return true
    else
    	return false
    end
end

-- 获取升星所需的道具配置
function redEquipVoApi:getRiseStarCostProp(star,redKey)
	local redCfg = redEquipCfg.redSe[redKey]
	local costCfg = {}
	if redCfg and redCfg.starCost[star] then
		costCfg = redEquipCfg.costList[redCfg.starCost[star]]
	end
	return costCfg
end

function redEquipVoApi:formatEffectValue(key,value)
	if key=="troopsAdd" or key=="first" then
		return math.ceil(value)
	else
		return value
	end
end

function redEquipVoApi:getEffectValueStr(key,value,notSymbol,wuNai,validNum)
	local str = ""
	if notSymbol~=true then
		str = "+"
	end
	if value==0 or key=="first" or key=="arp" or key=="armor" then
        str = str .. string.format("%.2f", self:formatEffectValue(key,value))
	elseif key == "troopsAdd" or key == "medalOutput" or key == "medalCapacity" then
		str = str .. self:formatEffectValue(key,value)
    else
        str = str .. (string.format("%."..(validNum or 4).."f",value) * 100)
        if wuNai==true then
        	str=str.."%%"
        else
        	str=str.."%"
        end
    end
    return str
end

-- 添加升星图标
function redEquipVoApi:addRiseStarIcon(parent,equipVo,scale,posXTb,posY)
	local equipCfg = superEquipVoApi:getEquipCfgById(equipVo.key)
    local nowStar,nowStep = redEquipVoApi:getRiseStarAndStep(equipVo.riseStar,equipVo.key)
    local starTb = {}
    for starIdx=0,equipCfg.starNum-1 do
        local starPic = "redEquip_riseStar0.png"
        if starIdx<nowStar then
            starPic = "redEquip_riseStar5.png"
        elseif starIdx==nowStar then
            starPic = "redEquip_riseStar"..nowStep..".png"
        end
        local starSp = CCSprite:createWithSpriteFrameName(starPic)
        starSp:setAnchorPoint(ccp(0.5,1))
        starSp:setPosition(posXTb[starIdx+1],posY)
        if scale then
	        starSp:setScale(scale)
		end
        parent:addChild(starSp)

        table.insert(starTb,starSp)
    end
    return starTb
end

-- 添加红色装备特效
function redEquipVoApi:addRedEquipAction(parent)
	local actionSpTb = {}
    for acIdx=1,5 do
        local circleSp = CCSprite:createWithSpriteFrameName("redEquip_circle"..acIdx..".png")
        circleSp:setAnchorPoint(ccp(0.5,0.5))
        circleSp:setPosition(parent:getContentSize().width/2,parent:getContentSize().height/2+20)
        parent:addChild(circleSp)

        table.insert(actionSpTb,circleSp)
    end
    
    local rotation1 = CCRotateBy:create(6, 360)
    local fade1 = CCFadeOut:create(1.5)
    local fade2 = CCFadeIn:create(1.5)
    local fade3 = CCFadeOut:create(1.5)
    local fade4 = CCFadeIn:create(1.5)
    local acArr1 = CCArray:create()
    acArr1:addObject(fade1)
    acArr1:addObject(fade2)
    acArr1:addObject(fade3)
    acArr1:addObject(fade4)
    local acSeq1 = CCSequence:create(acArr1)
    local acSpawn1 = CCSpawn:createWithTwoActions(rotation1,acSeq1)
    local repeatForever1 = CCRepeatForever:create(acSpawn1)
    actionSpTb[1]:runAction(repeatForever1)

    local rotation2 = CCRotateBy:create(6, -45)
    local scale1 = CCScaleTo:create(1.5,0.95)
    local scale2 = CCScaleTo:create(1.5,1.1)
    local scale3 = CCScaleTo:create(1.5,0.95)
    local scale4 = CCScaleTo:create(1.5,1.1)
    local acArr2 = CCArray:create()
    acArr2:addObject(scale1)
    acArr2:addObject(scale2)
    acArr2:addObject(scale3)
    acArr2:addObject(scale4)
    local acSeq2 = CCSequence:create(acArr2)
    local acSpawn2 = CCSpawn:createWithTwoActions(rotation2,acSeq2)
    local repeatForever2 = CCRepeatForever:create(acSpawn2)
    actionSpTb[2]:setScale(1.1)
    actionSpTb[2]:runAction(repeatForever2)

    local rotation3 = CCRotateBy:create(6, -180)
    local repeatForever3 = CCRepeatForever:create(rotation3)
    actionSpTb[3]:runAction(repeatForever3)

    local rotation4 = CCRotateBy:create(6, 200)
    local repeatForever4 = CCRepeatForever:create(rotation4)
    actionSpTb[4]:runAction(repeatForever4)

    local scale5 = CCScaleTo:create(1.5,1.1,1.1)
    local scale6 = CCScaleTo:create(1.5,0.9,0.9)
    local scale7 = CCScaleTo:create(1.5,1.1,1.1)
    local scale8 = CCScaleTo:create(1.5,0.9,0.9)
    local acArr3 = CCArray:create()
    acArr3:addObject(scale5)
    acArr3:addObject(scale6)
    acArr3:addObject(scale7)
    acArr3:addObject(scale8)
    local acSeq3 = CCSequence:create(acArr3)
    local repeatForever5 = CCRepeatForever:create(acSeq3)
    actionSpTb[5]:setScale(0.9)
    actionSpTb[5]:runAction(repeatForever5)
end

-- 获取红色装备等级
function redEquipVoApi:getEquipLv(redKey)
	local equipLv = 0
	local equipVo = self:getEquipDataById(redKey)
	if equipVo and equipVo.orangeKey then
        local orangeCfg = superEquipVoApi:getEquipCfgById(equipVo.orangeKey)
        equipLv = orangeCfg.lv
    end
    return equipLv
end

-- 属性加成  星阶
function redEquipVoApi:getAttUpByRiseStar(redKey,riseStar)
	local redCfg = self:getRedEquipCfg(redKey)
	local bRet = 0
	if redCfg and redCfg.stepUp[riseStar] then
		bRet = redCfg.stepUp[riseStar]
	end
	return bRet
end

-- 技能加成  星阶
function redEquipVoApi:getSkillUpByRiseStar(redKey,riseStar)
	local redCfg = self:getRedEquipCfg(redKey)
	local bRet = 0
	if redCfg and redCfg.skillUp[riseStar] then
		bRet = redCfg.skillUp[riseStar]
	end
	return bRet
end

function redEquipVoApi:initLotteryTimes(data)
	self.redLotteryTimes[1] = data.l1
    self.redLotteryTimes[2] = data.l2
    self:setLastLotteryTimes(1,data.st)
    self:setLastLotteryTimes(2,data.st)
end

function redEquipVoApi:setLotteryTimes(index,value)
	self.redLotteryTimes[index] = value
end

function redEquipVoApi:getLotteryTimes(index)
	if index and self.redLotteryTimes[index] then
		return self.redLotteryTimes[index]
	else
		return self.redLotteryTimes
	end
end

function redEquipVoApi:setLastLotteryTimes(index,time)
	self.lastLotteryTime[index] = time
end

function redEquipVoApi:getLastLotteryTimes(index)
	if index and self.lastLotteryTime[index] then
		return self.lastLotteryTime[index]
	else
		return self.lastLotteryTime
	end
end

--获取装备需要消耗的钻石或稀土(getType 获取消耗方式 1 钻石  2 稀土；index 第几个连抽)
function redEquipVoApi:getEquipCost(getType,index)
	local num = superEquipVoApi:getEquipNumCfg(true)[getType][index]
    if self:getLastLotteryTimes(getType)>0 and G_getWeeTs(base.serverTime)>G_getWeeTs(self:getLastLotteryTimes(getType)) then
        print("getEquipCost 重置 ！！！",self:getLastLotteryTimes(getType),G_getWeeTs(base.serverTime),G_getWeeTs(self:getLastLotteryTimes(getType)))
        self:setLotteryTimes(getType,0) --当前的抽奖次数重置
    end
    
	local cfg
    if getType == 1 then
        cfg = superEquipCfg.goldCost2 --钻石的抽取消耗
    elseif getType == 2 then
        cfg = superEquipCfg.r5Cost2 --稀土的抽取消耗
    end
    local maxTimesCfg = SizeOfTable(cfg)
	local times = self:getLotteryTimes(getType)
	local cost = 0
	local addCost= 0
	for i=1,num do
		if (times+i) > maxTimesCfg then
			addCost = cfg[maxTimesCfg]
		else
			addCost = cfg[times+i]
		end	
		cost = cost + addCost
	end

	if getType==2 then
        --b27装备科研所资源抽奖消耗降低x%（消耗类）
        local addValue=G_addBuff("b27") or 0
        cost=math.ceil(cost*(1-addValue))
    end
	--print("抽取装备消耗： ", getType,times, index,num,cost)
	return cost
end

--获取装备后刷新对应的数据(getType 获取消耗方式 1 钻石  2 稀土；index 第几个连抽)
function redEquipVoApi:afterGetEquip(getData,getType,index)
	local num = superEquipVoApi:getEquipNumCfg(true)[getType][index]
	if getData ~= nil and (getType == 1 or getType == 2) and num > 0 then
        superEquipVoApi:afterGetRefresh(getData,num)
	end
end

-- 是否已经拥有红色装备
function redEquipVoApi:checkHasEquip(redKey)
	local list = superEquipVoApi:getRedEquipList()
	if list then
		for k,v in pairs(list) do
			if v.key==redKey then
				return v
			end
		end
	end
end

-- 同步装备科技数据
function redEquipVoApi:refreshEquipTech(data)
	self.equipTreeData = data
end

-- 同步装备科技技能数据
function redEquipVoApi:refreshEquipTechSkill(data)
	self.equipTreeSkillData = data
end

-- 同步装备科技树解锁数据
function redEquipVoApi:refreshEquipTreeLock(data)
	self.equipTreeLock = data
end

-- 同步装备科技技能数据
function redEquipVoApi:refreshEquipTreeSkillLock(data)
	self.equipTreeSkillLock = data
end

-- 获取科技等级
function redEquipVoApi:getTechLevel(class,id)
	local lv = 0
	if self.equipTreeData and self.equipTreeData[class] and self.equipTreeData[class][id] then
		lv = self.equipTreeData[class][id]
	end
	return lv
end

-- 获取某个科技的属性加成
function redEquipVoApi:getTechAttUp(class,id,nextLv)
	local att = {}
	if equipTreeCfg.tech[class] and equipTreeCfg.tech[class][id] and equipTreeCfg.tech[class][id].attType then
		local techLv = self:getTechLevel(class,id)
		if nextLv then
			techLv = techLv + nextLv
		end
		for k,v in pairs(equipTreeCfg.tech[class][id].attType) do
			local buffKey = G_getBuffKeyById(v)
			if buffKey then
				att[buffKey] = equipTreeCfg.tech[class][id].att[techLv] and equipTreeCfg.tech[class][id].att[techLv][k] or 0
			end
		end
	end
	return att
end

-- 获取一类科技的所有加成
function redEquipVoApi:getClassAttUp(class)
	local att = {}
	if equipTreeCfg.tech[class] then
		for k,v in pairs(equipTreeCfg.tech[class]) do
			if v.effectNeed and att[v.effectNeed]==nil then
				att[v.effectNeed] = {}
			end
			local tmp = self:getTechAttUp(class,k)
			for kk,vv in pairs(tmp) do
				if att[v.effectNeed][kk] then
					att[v.effectNeed][kk] = att[v.effectNeed][kk] + vv
				else
					att[v.effectNeed][kk] = vv
				end
			end
		end
	end
	return att
end

-- 获取一类科技的总等级
function redEquipVoApi:getClassTotalLevel(class)
	local lv = 0
	if self.equipTreeData and self.equipTreeData[class] then
		for k,v in pairs(self.equipTreeData[class]) do
			lv = lv + tonumber(v)
		end
	end
	return lv
end

-- 获取一类科技的最大等级
function redEquipVoApi:getClassMaxLevel(class)
	local cfg = self:getTreeTechCfg(class)
	local lv = 0
	if cfg then
		for k,v in pairs(cfg) do
			lv = lv + v.maxLv
		end
	end
	return lv
end

-- 获取所有科技的加成
function redEquipVoApi:getTreeAllAttUp()
	local att = {}
	local cfg = self:getTreeCfg()
	for k,v in pairs(cfg) do
		-- if self:checkClassUnlock(k)==true then
			local tmp = self:getClassAttUp(k)
			for kk,vv in pairs(tmp) do
				if att[kk]==nil then
					att[kk] = {}
				end
				for buffKey,buffValue in pairs(vv) do
					if att[kk][buffKey] then
						att[kk][buffKey] = att[kk][buffKey] + buffValue
					else
						att[kk][buffKey] = buffValue
					end
				end
			end
		-- end
	end
	return att
end

-- 科技类是否解锁
function redEquipVoApi:checkClassUnlock(class)
	-- 后端控制
	if self.equipTreeLock and self.equipTreeLock[class]==1 then
		return true
	end
	return false
end

-- 科技是否解锁
function redEquipVoApi:checkTechUnlock(class,index)
	local cfg = self:getTreeTechCfg(class,index)
	if cfg and cfg.condition then
		if self:getTechLevel(class,index-1)>=cfg.condition then
			return true
		end
	else
		return true
	end
	return false
end

-- 获取科技画线状态
function redEquipVoApi:getTechLineStatus(class,index)
	local status = 1
	local cfg = self:getTreeTechCfg(class,index)
	if self:getTechLevel(class,index)>=cfg.maxLv then
		status = 3
	else
		local nextCfg = self:getTreeTechCfg(class,index+1)
		if nextCfg and nextCfg.condition then
			if self:getTechLevel(class,index)>=nextCfg.condition then
				status = 2
			end
		end
	end
	return status
end

function redEquipVoApi:getTreeCfg(class)
	if class and equipTreeCfg.unlock[class] then
		return equipTreeCfg.unlock[class]
	else
		return equipTreeCfg.unlock
	end
end

--本类科技中存在的更高级的科技
function redEquipVoApi:getHighClass(class)
	if class then
		for k,v in pairs(equipTreeCfg.unlock) do
			if v.type == 4 and v.para1 == class then
				return k
			end
		end
	end
	return nil
end

function redEquipVoApi:getTreeTechCfg(class,index)
	if index then
		return equipTreeCfg.tech[class][index]
	else
		return equipTreeCfg.tech[class]
	end
end

function redEquipVoApi:getTreeSkillCfg(class,skillId)
	if skillId==nil then
		return equipTreeCfg.skill[class]
	else
		return equipTreeCfg.skill[class][skillId]
	end
end

-- 获取科技升级所需的材料
function redEquipVoApi:getTechUpgradeCostProp(class,index,level)
	local cfg = self:getTreeTechCfg(class,index)
	local bRet = {}
	if cfg and cfg.lvCost and cfg.lvCost[level] then
		bRet.p = cfg.lvCost[level]
	end
	return bRet
end

-- 获取科技树名称
function redEquipVoApi:getTreeName(class)
	return getlocal("seTechTree_treeName"..class)
end

-- 获取科技树小科技名称
function redEquipVoApi:getTreeTechName(class,techId)
	local cfg = self:getTreeTechCfg(class,techId)
	local attNum = #cfg.attType
	local nameStrTb = {}
	for k,v in pairs(cfg.attType) do
		local buffKey = G_getBuffKeyById(v)
		local nameStr = getlocal("superEquip_attUp_"..buffKey)
		table.insert(nameStrTb,nameStr)
	end
	return getlocal("seTechTree_treeTech_name"..attNum,nameStrTb)
end

-- 获取科技技能名称
function redEquipVoApi:getTreeSkillName(class,skillId)
	local cfg = self:getTreeSkillCfg(class,skillId)
	return getlocal("seTechTree_treeSkill"..cfg.name)
end

-- 获取科技技能描述
function redEquipVoApi:getTreeSkillDesc(class,skillId)
	local strTb = {}
	local cfg = self:getTreeSkillCfg(class,skillId)
	if cfg.shipType then
		local paramStr = getlocal("seTechTree_skillDescSign1")
		local strNum = 0
		for k,v in pairs(cfg.shipType) do
			local str = getlocal("alienArms_ship_name"..v)
			if strNum==0 then
				paramStr = paramStr..str
			else
				paramStr = paramStr.."，"..str
			end
			strNum = strNum + 1
		end
		table.insert(strTb,paramStr)
	else
		table.insert(strTb,"")
	end

	if cfg.effectType==4 or cfg.effectType==5 then
		local str = getlocal("seTechTree_skillDescPart"..cfg.effectType)
		table.insert(strTb,str)
	else
		table.insert(strTb,"")
	end
	if cfg.attType then
		local paramStr = ""
		-- if paramStr~="" then
		-- 	paramStr = paramStr..getlocal("seTechTree_skillDescPart1")
		-- end
		local strNum = 0
		for k,v in pairs(cfg.attType) do
			local buffKey = G_getBuffKeyById(v)
			local str = getlocal("superEquip_attUp_"..buffKey)..self:getEffectValueStr(buffKey,cfg.att[k],nil,true)
			if strNum==0 then
				paramStr = str
			else
				paramStr = paramStr.."，"..str
			end
			strNum = strNum + 1
		end
		table.insert(strTb,paramStr)
	else
		table.insert(strTb,"")
	end
	return getlocal("seTechTree_skillDesc",strTb)
end

-- 获取技能是否被装备
function redEquipVoApi:checkSkillHasEquiped(class,skillId)
	if self.equipTreeSkillData[class]==skillId then
		return true
	else
		return false
	end
end

-- 查看此树是否已装备技能
function redEquipVoApi:checkTreeSkillEquiped(class)
	if self.equipTreeSkillData[class] and self.equipTreeSkillData[class]>0 then
		return true
	else
		return false
	end
end

-- 获取技能是否解锁
function redEquipVoApi:checkTreeSkillUnlock(class,skillId)
	if self.equipTreeSkillLock and self.equipTreeSkillLock[class] and self.equipTreeSkillLock[class][skillId]==1 then
		return true
	end
	return false
end

-- 查看某个技能的单一要求是否满足
function redEquipVoApi:checkSingleSkillUnlock(class,skillId,index)
	local cfg = self:getTreeSkillCfg(class,skillId)
	if cfg then
		if cfg["type"..index]==1 then
			if SizeOfTable(superEquipVoApi:getRedEquipList())>=cfg["para"..(index*2-1)] then
				return true
			end
		elseif cfg["type"..index]==2 then
			if superEquipVoApi:getMasterNum()>=cfg["para"..(index*2-1)] then
				return true
			end
		elseif cfg["type"..index]==3 then
			if superEquipVoApi:getMaxStrongFromMaster()>=cfg["para"..(index*2-1)] then
				return true
			end
		elseif cfg["type"..index]==4 then
			if self:getClassTotalLevel(cfg["para"..(index*2-1)])>=cfg["para"..(index*2)] then
				return true
			end
		end
	end
	return false
end

-- 请求初始化数据
function redEquipVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:superEquipTechInit(initCallBack)
end

-- 保存科技树技能
function redEquipVoApi:saveTreeSkill(callBack,skillTb)
	local skillId = {0,0,0,0,0}
	for k,v in pairs(skillTb) do
		if v>0 then
			skillId[k] = v
		end
	end
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:redEquipTechSkillSave(requestCallBack,skillId)
end

function redEquipVoApi:getUnlockStr(uType,param1,param2)
	local str = param1
	if uType== 4 then
		str = self:getTreeName(param1)
	end
	return getlocal("seTechTree_treeUnlockPrompt"..uType,{str,param2})
end

-- 获取科技树技能解锁提示
function redEquipVoApi:getTreeSkillUnlockStr(class,skillId)
	local strTb = {}
	local cfg = self:getTreeSkillCfg(class,skillId)
	if cfg then
		if cfg.type1 then
			local str = self:getUnlockStr(cfg.type1,cfg.para1,cfg.para2)
			table.insert(strTb,str)
		end
		if cfg.type2 then
			local str = self:getUnlockStr(cfg.type2,cfg.para3,cfg.para4)
			table.insert(strTb,str)
		end
	end
	return strTb
end

-- 技能是否可以被选中
function redEquipVoApi:checkSkillCanSelect(class,skillId)
	local unlock = self:checkTreeSkillUnlock(class,skillId)
	if self:checkTreeSkillUnlock(class,skillId)==false then
		return false
	end 
	if self.equipTreeSkillData and self.equipTreeSkillData[class] and self.equipTreeSkillData[class]>0 then
		return false
	end
	return true
end

-- 获取装备技能（出征）
function redEquipVoApi:getEquipSkillFoyBattle()
	local skillTb = {}
	if self.equipTreeSkillData then
		for k,v in pairs(self.equipTreeSkillData) do
			if v>0 then
				skillTb[k] = v 
			end
		end
	end
	return skillTb
end

-- 技能是否可以出征
function redEquipVoApi:checkSkillCanBattle(class,skillId,battleType)
	local equipSkillStr = self:getSkillStr(class,skillId)
	if self:checkSkillHasAttack(equipSkillStr)==true then -- 已经出征
		return false
	end
	if battleType then -- 判断同时设置三支部队的大战
		if self:checkSkillOccupyForBigWar(battleType,equipSkillStr)==true then
			return false
		end
	end
	return true
end

-- 检查大战部队镜像的技能占用
function redEquipVoApi:checkSkillOccupyForBigWar(battleType,equipSkillStr)
	local occupy = false
	local st,et = 0,0
	if battleType>=7 and battleType<=9 then
		st,et = 7,9
	elseif battleType>=13 and battleType<=15 then
		st,et = 13,15
	elseif battleType>=G_troopType_platWarTroop1 and battleType<=G_troopType_platWarTroop3 then
		st,et = G_troopType_platWarTroop1,G_troopType_platWarTroop3
	elseif battleType>=G_troopType_defenceEnemy_troop1 and battleType<=G_troopType_defenceEnemy_troop4 then
		st,et = G_troopType_defenceEnemy_troop1,G_troopType_defenceEnemy_troop4
	elseif battleType>=G_FIGHT_TYPE_rewourceWar1 and battleType<=G_FIGHT_TYPE_rewourceWar3 then
		st,et = G_FIGHT_TYPE_rewourceWar1,G_FIGHT_TYPE_rewourceWar3
	elseif battleType>=G_FIGHT_TYPE_crossDrill1 and battleType<=G_FIGHT_TYPE_crossDrill3 then
		st,et = G_FIGHT_TYPE_crossDrill1,G_FIGHT_TYPE_crossDrill3
	elseif battleType>=G_FIGHT_TYPE_tradeWar_pTrade1 and battleType<=G_FIGHT_TYPE_tradeWar_pTrade5 then
		st,et = G_FIGHT_TYPE_tradeWar_pTrade1,G_FIGHT_TYPE_tradeWar_pTrade5
	elseif battleType>=G_FIGHT_TYPE_tradeWar_aTrade1 and battleType<=G_FIGHT_TYPE_tradeWar_aTrade3 then
		st,et = G_FIGHT_TYPE_tradeWar_aTrade1,G_FIGHT_TYPE_tradeWar_aTrade3
	elseif battleType>=G_FIGHT_TYPE_tradeWar_aRob1 and battleType<=G_FIGHT_TYPE_tradeWar_aRob3 then
		st,et = G_FIGHT_TYPE_tradeWar_aRob1,G_FIGHT_TYPE_tradeWar_aRob3
	elseif battleType>=G_FIGHT_TYPE_trioWar1 and battleType<=G_FIGHT_TYPE_trioWar3 then
		st,et = G_FIGHT_TYPE_trioWar1,G_FIGHT_TYPE_trioWar3
	elseif battleType>=G_FIGHT_TYPE_hhzf1 and battleType<=G_FIGHT_TYPE_hhzf3 then
		st,et = G_FIGHT_TYPE_hhzf1,G_FIGHT_TYPE_hhzf3
	elseif battleType>=G_FIGHT_TYPE_hhzfb1 and battleType<=G_FIGHT_TYPE_hhzfb3 then
		st,et = G_FIGHT_TYPE_hhzfb1,G_FIGHT_TYPE_hhzfb3
	end
	for k=st,et do
		if self:getBattleEquipSkill(k)==equipSkillStr and k ~= battleType then
			occupy = true
			do break end
		end
	end
	return occupy
end

-- 获取技能字符串
function redEquipVoApi:getSkillStr(class,skillId)
	return class.."_"..skillId
end

-- 获取树和技能id
function redEquipVoApi:getClassAndSkillId(skillStr)
	local strTb = Split(skillStr,"_")
	if #strTb~=2 then
		return nil,nil
	end
	return tonumber(strTb[1]),tonumber(strTb[2])
end

-- 设置临时的装备技能
function redEquipVoApi:setTmpEquipSkill(skillStr)
	if self:techTreeOpen()==false then
		do return nil end
	end
	self.tmpEquipSkill = skillStr 
end

-- 获取临时的装备技能
function redEquipVoApi:getTmpEquipSkill()
	if self:techTreeOpen()==false then
		do return nil end
	end
	return self.tmpEquipSkill
end

-- 清空临时的装备技能
function redEquipVoApi:clearTmpEquipSkill()
	self.tmpEquipSkill = nil 
end

-- 设置某个战斗的装备技能
function redEquipVoApi:setBattleEquipSkill(bType,skillStr)
	if self:techTreeOpen()==false then
		do return nil end
	end
	self.battleEquipSkill[bType] = skillStr 
end

-- 获取某个战斗的装备技能
function redEquipVoApi:getBattleEquipSkill(bType)
	if self:techTreeOpen()==false then
		do return nil end
	end
	return self.battleEquipSkill[bType]
end

-- 清空某个战斗的装备技能
function redEquipVoApi:clearBattleEquipSkill(bType)
	if bType then
		self.battleEquipSkill[bType] = nil 
	else
		self.battleEquipSkill = {}
	end
end

function redEquipVoApi:clearEquipTreeSkill()
	self.attackEquipSkill = {}
end

-- 添加出征的装备科技技能
function redEquipVoApi:addEquipTreeSkill(key,equipSkillStr)
	if self.attackEquipSkill==nil then
        self.attackEquipSkill = {}
    end
    self.attackEquipSkill[key] = equipSkillStr
end

-- 根据队列id获得当前队列对应的超级装备科技技能
function redEquipVoApi:getEquipTreeSkillBySlotId(slotId)
    if slotId and self.attackEquipSkill then
        for k,v in pairs(self.attackEquipSkill) do
            if tonumber(RemoveFirstChar(k)) == slotId then
                return v
            end
        end
    end
    return nil
end

-- 查看技能是否已经出征
function redEquipVoApi:checkSkillHasAttack(equipSkillStr)
	if self.attackEquipSkill then
		for k,v in pairs(self.attackEquipSkill) do
			if v==equipSkillStr then
				return true
			end
		end
	end
	return false
end

-- 获取最强的装备技能
function redEquipVoApi:getMaxEquipSkill(battleType)
	local canSelect = self:getEquipSkillFoyBattle()
	local maxSkill = nil
	for k,v in pairs(canSelect) do
		if self:checkSkillCanBattle(k,v,battleType)==true then
			if maxSkill==nil then
				maxSkill = self:getSkillStr(k,v)
			else
				local maxClass,maxSkillId = self:getClassAndSkillId(maxSkill)
				local maxCfg = self:getTreeSkillCfg(maxClass,maxSkillId)
				local newCfg = self:getTreeSkillCfg(k,v)
	            if maxCfg and newCfg then
	                if maxCfg.strength==newCfg.strength then
	                    if maxCfg.index<newCfg.index then
	                        maxSkill = self:getSkillStr(k,v)
	                    end
	                elseif maxCfg.strength<newCfg.strength then
	                    maxSkill = self:getSkillStr(k,v)
	                end
	            end
			end
		end
	end
	return maxSkill
end

-- 同步超级装备科技技能出战
function redEquipVoApi:syncEquipTreeSkill(data)
	if self:techTreeOpen()==false then
		do return end
	end
	if data.d then
		self:setBattleEquipSkill(1,data.d[1])
	end
	-- 出征
    if data.a then
    	self:clearEquipTreeSkill()
        --添加出征数量
        for k,v in pairs(data.a) do
            -- 加到出征队列
            self:addEquipTreeSkill(k,v)
            -- 同步异星武器护航队列的装备信息
            if k=="aweapon1" then
                self:setBattleEquipSkill(35,v)
            elseif k=="aweapon2" then
                self:setBattleEquipSkill(36,v)
            elseif k=="aweapon3" then
                self:setBattleEquipSkill(37,v)
            end
        end
    end
	if data.m then
		self:setBattleEquipSkill(5,data.m[1])
	end

	-- 战机革新死斗防守
	if data.z then
		planeZjgxVoApi:setDefenseTroopsInfo({sequipSkill=data.z[1]})
	end
end

-- 是否有解锁的技能
function redEquipVoApi:checkHasSkillUnlock()
	local bRet = false
	for k,v in pairs(equipTreeCfg.skill) do
		for kk,vv in pairs(v) do
			if self:checkTreeSkillUnlock(k,kk)==true then
				bRet = true
				do break end
			end
		end
	end
	return bRet
end

-- 突破面板
function redEquipVoApi:showBreakDialog(layerNum,parent,eid)
	require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipBreakDialog"
	local td = superEquipBreakDialog:new()
	local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("breakthrough"),true,layerNum)
	td:initEquipInfoSp(eid,parent)
	sceneGame:addChild(dialog,layerNum)
end

-- 升星面板
function redEquipVoApi:showRiseStarDialog(layerNum,eid)
	require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipRiseStarDialog"
	local td = superEquipRiseStarDialog:new(eid)
	local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("redEquip_riseStar"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 科技树面板
function redEquipVoApi:showTechTreeDialog(layerNum)
	if self:techTreeOpen()==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("seTechTree_title"),equipTreeCfg.main.unlocklevel}),30)
      	do return end
	end
	
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/superEquipDialog/seTechTreeDialog"
		local td = seTechTreeDialog:new()
		local tabTb = {getlocal("alliance_skill"),getlocal("skillTab")}
		local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("seTechTree_title"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:initData(showDialog)
end

-- 科技树类科技详细面板
function redEquipVoApi:showTechTreeDetailDialog(layerNum,class)
	require "luascript/script/game/scene/gamedialog/superEquipDialog/seTechTreeDetailDialog"
	local td = seTechTreeDetailDialog:new(class)
	local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,redEquipVoApi:getTreeName(class),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 科技学习小面板
function redEquipVoApi:showTechUpgradeSmallDialog(layerNum,parent,class,techId)
	require "luascript/script/game/scene/gamedialog/superEquipDialog/seTechUpgradeSD"
    local td=seTechUpgradeSD:new(class,techId)
    td:init(layerNum,parent)
end

-- 将rid转换成eid
function redEquipVoApi:translateRid(rid)
	local firstChar = nil
	if type(rid)=="string" then
		firstChar = string.sub(rid,1,1)
	end
	if firstChar and firstChar=="r" then
		local equipData = self:getEquipDataById(rid)
		if equipData then
			return equipData.key.."|"..equipData.riseStar.."|"..equipData.orangeKey.."|"..rid
		end
	end
	return rid
end


