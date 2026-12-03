tankAdventureVoApi = {
	state = -1, --游戏状态机
	power = 0, --战力
	data = {
		propertiesLevel = {
			atk = 0, --攻击力
			hp = 0, --体力
			hpr = 0, --体力恢复
			crt = 0, --暴击率
			cdmg = 0, --暴击伤害系数（暴击伤害=伤害*（1+系数））
			as = 0, --攻击速度
			dbl = 0, --两连发（每次攻击时，发射两个子弹的概率）
			tpl = 0, --三连发（每次攻击时，发射3个子弹的概率）
		},
		checkpoint_level = 1, --当前关卡等级
		checkpoint_wave = 1, --当前关的敌人波次
		specialLevel_wave = 1, --特殊关波次
		itemNum = {
			r1 = 0, --升级主角属性用的货币
			r2 = 0, --刷新特性用的货币
			r3 = 0, --抽奖用货币
			p1 = 0, --获取r1的副本用的入场券
			p2 = 0, --获取r2的副本用的入场券
		},
		po1 = {}, --已拥有装备 po2技能，po3宠物
		po2 = {},
		po3 = {},
		p1 = 0, --已抽取次数 p2技能，p3宠物
		p2 = 0,
		p3 = 0,
		maxLevel = 0, --已经完成过的最高等级的关卡
		maxFuben1 = 0,
		maxFuben2 = 0,
		tFC = 0, --总战力
		curEquip = {}, --当前装备
		curSkill = {}, --当前技能
		curPet = {}, --当前宠物
		curTX = {}, --当前特性
		levelLimit = 0, --统计当天收到了几次关卡收益
		task = {},--任务数据
		zgTb = {},--直购礼包购买情况
		SPTime = nil,--上次领取月卡奖励的当天零点的时间戳
		offReward = {},--未领取的离线奖励的数量
		st = 0,--本赛季开始时间
		et = 0,--本赛季结束时间
		curSid = 0,--当前赛季编号
		sysxTb = {},--与坦克联动的属性列表
		curAttrValue = 0,--本赛季获得了多少属性
		fNum1 = 0,--特殊副本1免费次数
		fNum2 = 0,--特殊副本2免费次数
		attrFnum = 0,--是否已经用了赛季属性的免费切换次数，1是已经用了
		tet = nil,--上次通关的时间戳
	},
	propertiesValue = {},
	enemies = {},
	bullets = {},
	enemyNum = 0,
	bulletNum = 0,
	enemyCount = 0,--统计杀敌数量
	totalTb = {},--统计所有属性加成
}


function tankAdventureVoApi:canReward()
    return false
end

function tankAdventureVoApi:getAcVo()
	return activityVoApi:getActivityVo("gjwf")
end

function tankAdventureVoApi:clearAll()
	self:clear()
end

function tankAdventureVoApi:getEnemyCount()
	return self.enemyCount
end

function tankAdventureVoApi:addEnemyCount()
	self.enemyCount = self.enemyCount + 1
end

function tankAdventureVoApi:clearEnemyCount()
	self.enemyCount = 0
end

function tankAdventureVoApi:getCfg()
	return G_requireLua("config/gameconfig/gjwf")
end

function tankAdventureVoApi:getSkillCfg(skillIdx)
	local result
	for k, v in pairs(self:getCfg().skillslist) do
		if skillIdx == v.id then
			result = v
		end
	end
	return result
end

function tankAdventureVoApi:getPropertyCfg(key)
	local cfg = self:getCfg()
	for k, v in pairs(cfg.roleproperties) do
		if v.r == key then
			return v
		end
	end
end

function tankAdventureVoApi:getGameState()
	return self.state
end

function tankAdventureVoApi:setGameState(state)
	self.state = state
end

function tankAdventureVoApi:getPower()
	return self.power or 0
end

function tankAdventureVoApi:getProperty(pkey)
	return self.property[pkey] or 0
end

function tankAdventureVoApi:getEnemies()
	return self.enemies
end

function tankAdventureVoApi:setEnemies(enemies)
	self.enemies = enemies
end

function tankAdventureVoApi:addEnemy(enemy)
	table.insert(self.enemies, enemy)
end

function tankAdventureVoApi:delEnemy(enemyid)
	if self.enemies and next(self.enemies) then
		for ek, eo in pairs(self.enemies) do
			if eo.id == enemyid then
				table.remove(self.enemies, ek)
			end
		end
	end
end

function tankAdventureVoApi:sortEnemies()
	table.sort(self.enemies, function (a, b)
		if a.dis < b.dis then
			return true
		end
		return false
	end)
end

function tankAdventureVoApi:getBullets()
	return self.bullets
end

function tankAdventureVoApi:setBullets(bullets)
	self.bullets = bullets
end

function tankAdventureVoApi:addBullet(bullet)
	table.insert(self.bullets, bullet)
	self.bulletNum = self.bulletNum + 1
end

function tankAdventureVoApi:delBullet(bulletid)
	if self.bullets and next(self.bullets) then
		for bk, bo in pairs(self.bullets) do
			if bo.id == bulletid then
				table.remove(self.bullets, bk)
			end
		end
	end
end

function tankAdventureVoApi:getMainPlayer()
	return self.mainPlayer
end

function tankAdventureVoApi:setMainPlayer(player)
	self.mainPlayer = player
end

function tankAdventureVoApi:recoverMainPlayer()
	self.mainPlayer:fullHealth()
end

function tankAdventureVoApi:getCdPercentage(idx)
	local cdTb = self.mainPlayer:getSkillCDTb()
	if cdTb[idx] and cdTb[idx][1] and cdTb[idx][2] then
		return (cdTb[idx][1] / cdTb[idx][2]) * 100
	end
	return 0
end

function tankAdventureVoApi:upgradeProperty(pkey,pIdx, levelNum,callback)
	local cfg = self:getCfg()
	if pkey == "dbl" then
		if self.data.propertiesLevel.as < cfg.roleproperties[6].levelUpper then
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_Lb45", {getlocal("tankAdventure_property_as")}), 30, nil, true)
			do
				return
			end
		end
	elseif pkey == "tpl" then
		if self.data.propertiesLevel.dbl < cfg.roleproperties[7].levelUpper then
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_Lb45", {getlocal("tankAdventure_property_dbl")}), 30, nil, true)
			do
				return
			end
		end
	end
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			self:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end	
	socketHelper:tankAdv_upgradeP(pIdx,levelNum,socketCallback)
end

function tankAdventureVoApi:getZLReward(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			if sData and sData.data and sData.data.gjwf and sData.data.gjwf.reward then
				FormatItem2(sData.data.gjwf.reward, true, true)
			end
			self:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tankAdv_getZLReward(socketCallback)
end

-- 领排行奖励
function tankAdventureVoApi:getRankReward(callback)
	local yRank = self:getYRank()
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			if sData and sData.data and sData.data.gjwf and sData.data.gjwf.reward then
				FormatItem2(sData.data.gjwf.reward, true, true)
			end
			self:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tankAdv_getRankReward(yRank, socketCallback)
end

function tankAdventureVoApi:getData(sync)
    return self.data
end

function tankAdventureVoApi:calculatePropertiesValue()
	local cfg = self:getCfg()
	local vu = 0
	for k, v in pairs(self.data.propertiesLevel) do
		if k == "atk" then
			vu = self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade
		elseif k == "hp" then
			vu = self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade
		elseif k == "hpr" then
			vu = tonumber(string.format("%.1f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		elseif k == "crt" then
			vu = tonumber(string.format("%.3f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		elseif k == "cdmg" then
			vu = tonumber(string.format("%.3f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		elseif k == "as" then
			vu = tonumber(string.format("%.2f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		elseif k == "dbl" then
			vu = tonumber(string.format("%.3f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		elseif k == "tpl" then
			vu = tonumber(string.format("%.3f", self:getPropertyCfg(k).initialValue + v * self:getPropertyCfg(k).upgrade))
		end
		self.propertiesValue[k] = vu
	end
	self:calculateTotalTb()
	self:calculateAddProperties()

	self.propertiesValue["atk"] = math.ceil(self.propertiesValue["atk"])
	self.propertiesValue["hp"] = math.ceil(self.propertiesValue["hp"])
	self.propertiesValue["hpr"] = math.ceil(self.propertiesValue["hpr"])
end

function tankAdventureVoApi:calculateTotalTb()
	local totalTb = {}
	local cfg = self:getCfg()
	--相同字段加成加算，不同字段加成乘算 **atk，atkp hp,hpp
	--暴击率crt暴击伤害加算cdmg 其他乘算
	--装备的hp字段也对hpr有加成 特殊处理
	--装备拥有属性
	local temp = self:getEquipPropertyT(1)
	for k, v in pairs(temp) do
		if totalTb[k] == nil then
			totalTb[k] = 0
		end
		totalTb[k] = totalTb[k] + v
		if k == "hp" then
			if totalTb["hpr"] == nil then
				totalTb["hpr"] = 0
			end
			totalTb["hpr"] = totalTb["hpr"] + v
		end
	end
	--装备装备属性
	temp = self:getEquipPropertyT(2)
	for k, v in pairs(temp) do
		if totalTb[k] == nil then
			totalTb[k] = 0
		end
		totalTb[k] = totalTb[k] + v
		if k == "hp" then
			if totalTb["hpr"] == nil then
				totalTb["hpr"] = 0
			end
			totalTb["hpr"] = totalTb["hpr"] + v
		end
	end
	--技能拥有属性
	temp = self:getSkillPropertyT(1)
	for k, v in pairs(temp) do
		if totalTb[k] == nil then
			totalTb[k] = 1
		end
		if v > 0 then
			totalTb[k] = totalTb[k] * v
		end
	end
	--宠物拥有属性
	temp = self:getPetPropertyT(1)
	for k, v in pairs(temp) do
		if totalTb[k] == nil then
			totalTb[k] = 1
		end
		if v > 0 then
			totalTb[k] = totalTb[k] * v
		end
	end
	--特性词条 基础攻击atkp 基础生命hpp 暴击率crt 暴击伤害cdmg 攻击速度as
	temp = self:getTXTb()
	for k, v in pairs(temp) do
		local proKey = cfg.txeffect[v[1]].t
		local proValue = cfg.txeffect[v[1]].x[v[2]]
		if totalTb[proKey] == nil then
			totalTb[proKey] = 0
		end
		totalTb[proKey] = totalTb[proKey] + proValue
	end
	--特性组合 基础生命hp 基础攻击atkp 暴击伤害cdmg
	temp = self:getTXGroudLv()
	for k, v in pairs(temp) do
		local proKey = cfg.txgroud[k].sx
		local proValue = cfg.txgroud[k].s
		for kk, vv in pairs(proKey) do
			if v > 0 then
				if vv == "hp" then
					if totalTb[vv] == nil then
						totalTb[vv] = 1
					end
					if proValue[kk][v] > 0 then
						totalTb[vv] = totalTb[vv] * (proValue[kk][v] + 1)
					end
				else
					if totalTb[vv] == nil then
						totalTb[vv] = 0
					end
					totalTb[vv] = totalTb[vv] + proValue[kk][v]
				end
			end
		end
	end
	self.totalTb = totalTb
end

function tankAdventureVoApi:getTotalTb()
	return self.totalTb
end

function tankAdventureVoApi:calculateAddProperties()
	local totalTb = self:getTotalTb()
	local cfg = self:getCfg()
	for k, v in pairs(self.propertiesValue) do
		if totalTb and totalTb[k] then
			if k == "crt" or k == "cdmg" then
				self.propertiesValue[k] = self.propertiesValue[k] + totalTb[k]
			else
				self.propertiesValue[k] = self.propertiesValue[k] + self.propertiesValue[k] * totalTb[k]
			end
		end
	end
	local specialTb = {{"atkp","atk"},{"hpp","hp"},}
	for k, v in pairs(specialTb) do
		if totalTb and totalTb[v[1]] then
			self.propertiesValue[v[2]] = self.propertiesValue[v[2]] + self.propertiesValue[v[2]] * totalTb[v[1]]
		end
	end
	self.propertiesValue["atk"] = math.ceil(self.propertiesValue["atk"])
	self.propertiesValue["hp"] = math.ceil(self.propertiesValue["hp"])
	if totalTb.hpa and totalTb.hpa > 0 then
		self.propertiesValue["hpr"] = self.propertiesValue["hpr"] + self.propertiesValue["hp"] * totalTb.hpa
	end
end

function tankAdventureVoApi:getPropertyValue(pkey)
	return self.propertiesValue[pkey] or 0
end

function tankAdventureVoApi:getCheckpoint(isSpecialLevel) --specialLevel_wave
	local cfg = self:getCfg()
	self.data.checkpoint_level = math.min(self.data.checkpoint_level, cfg.maxlevel)
	if isSpecialLevel == 0 then
		return self.data.checkpoint_level, self.data.checkpoint_wave
	else
		return self.data.checkpoint_level, self.data.specialLevel_wave
	end
end

function tankAdventureVoApi:setCheckPointwave(param) --specialLevel_wave
	if param then
		self.data.checkpoint_wave = param
	end
end

function tankAdventureVoApi:clearSpecialWave()
	self.data.specialLevel_wave = 1
end

function tankAdventureVoApi:initCheckPointLevel()
	self:setCheckPointLevel(self.data.maxLevel)
	self.checkpoint_wave = 1
end

--下一关
function tankAdventureVoApi:nextCheckpointLevel(isSpecialLevel)
	if isSpecialLevel ~= 0 then
		do
			return
		end
	end
	local cfg = self:getCfg()
	self.data.checkpoint_level = self.data.checkpoint_level + 1
	self.data.checkpoint_level = math.min(self.data.checkpoint_level, cfg.maxlevel)
	self.data.checkpoint_wave = 1
end

function tankAdventureVoApi:nextCheckpointWave(isSpecialLevel)
	if isSpecialLevel == 0 then
		self.data.checkpoint_wave = self.data.checkpoint_wave + 1
	else
		self.data.specialLevel_wave = self.data.specialLevel_wave + 1
	end
end

--检测是否进入下一关
function tankAdventureVoApi:checkGotoNextCheckpointLevel(isSpecialLevel,specialLv)
	local cfg = self:getCfg()
	if isSpecialLevel == 0 then
		if self.data.checkpoint_wave >= (cfg.fuben0[self.data.checkpoint_level].waves + 1) then
			return true
		end
		return false
	else
		if self.data.specialLevel_wave >= (cfg[("fuben"..isSpecialLevel)][specialLv].waves) then
			return true
		end
		return false
	end
end

--如果输了，需要降低关卡难度
function tankAdventureVoApi:reduceCheckpointDifficult()
	self.data.checkpoint_level = self.data.checkpoint_level - 1
	self.data.checkpoint_level = math.max(self.data.checkpoint_level, 1)
	self.data.checkpoint_wave = 1
end

function tankAdventureVoApi:isBossWave(wave)
	local cfg = self:getCfg()
	if self.data.checkpoint_wave == (cfg.fuben0[self.data.checkpoint_level].waves + 1) then
		return true
	end
	return false
end

function tankAdventureVoApi:rand(m, n)
	math.random(m, n); math.random(m, n); math.random(m, n)
    return math.random(m,n)
end

function tankAdventureVoApi:setPetSmallDialog(layerNum,callBack)
	if self:getFuncIsUnlocked(3,1) == false then
		do
			return
		end
	end
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_menuBtnLb2")
	params.width = 576
	params.height = 900

	params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureSetPetSD"
    local td = tankAdventureSetPetSD:new()
    local initData = {closeCallBack = callBack, parent = parent, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:chargeSmallDialog(layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("market")
	params.width = 576
	params.height = 626

	params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureChargeSD"
    local td = tankAdventureChargeSD:new(tIdx or 1)
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:playerSmallDialog(layerNum,callBack,tipsTb)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_menuBtnLb1")
	params.width = 576
	params.height = 900

	params.dataTb = {tipsTb = tipsTb}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventurePlayerSD"
    local td = tankAdventurePlayerSD:new(tIdx or 1)
    local initData = {parent = parent, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:checkUnlockHint(curNum) --如果解锁了新系统 弹出提示并展示红点
	local tipsTb = {}
	local cfg = self:getCfg().openfunction
	for k, v in pairs(cfg) do
		if curNum == v.unlock[1] and (k ~= 4 and k ~= 5 and k ~= 8 and k ~= 9) then
			table.insert(tipsTb,k)
		end
	end
	if #tipsTb > 0 then
		eventDispatcher:dispatchEvent("tankAdv.unlockHint", {tipsTb = tipsTb})

		local arr1 = CCArray:create()
		for k, v in pairs(tipsTb) do
			local function showTips()
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_unlockHint",{getlocal("tankAdventure_unlockParam_"..v)}), 30)
			end
			arr1:addObject(CCCallFunc:create(showTips))
			arr1:addObject(CCDelayTime:create(1.5))
		end
		local seq1 = CCSequence:create(arr1)
		sceneGame:runAction(seq1)
	end
end

function tankAdventureVoApi:updateData(data)
	local cfg = self:getCfg().roleproperties
	if data.gjwf.ro then --玩家各属性的等级
		for k, v in pairs(data.gjwf.ro) do
			local pIdx = tonumber(RemoveFirstChar(k))
			self.data.propertiesLevel[cfg[pIdx].r] = v
		end
	end
	if data.gjwf.r1 then
		self.data.itemNum.r1 = data.gjwf.r1
	end
	if data.gjwf.r2 then
		self.data.itemNum.r2 = data.gjwf.r2
	end
	if data.gjwf.r3 then
		self.data.itemNum.r3 = data.gjwf.r3
	end
	if data.gjwf.p1 then
		self.data.itemNum.p1 = data.gjwf.p1
	end
	if data.gjwf.p2 then
		self.data.itemNum.p2 = data.gjwf.p2
	end
	if data.gjwf.p3 then
		self.data.itemNum.p3 = data.gjwf.p3
	end
	if data.gjwf.p4 then
		self.data.itemNum.p4 = data.gjwf.p4
	end
	if data.gjwf.p5 then
		self.data.itemNum.p5 = data.gjwf.p5
	end
	if data.gjwf.p6 then
		self.data.itemNum.p6 = data.gjwf.p6
	end
	if data.gjwf.gk0 then
		local temp = self.data.maxLevel
		self.data.maxLevel = data.gjwf.gk0
		if temp and temp > 0 and self.data.maxLevel > temp then
			self:checkUnlockHint(self.data.maxLevel)
		end
	end
	if data.gjwf.gk1 then
		self.data.maxFuben1 = data.gjwf.gk1
	end
	if data.gjwf.gk2 then
		self.data.maxFuben2 = data.gjwf.gk2
	end
	if data.gjwf.zl then
		if self.data and self.data.tFC and self.data.tFC > 0 then
			G_showNumberChange(self.data.tFC, data.gjwf.zl, nil, {font = "public/tankAdventure/number_Gold.fnt", needFormat = true, preStr = getlocal("tankAdventure_LbPower"), addPreBBg=true})
		end
		self.data.tFC = data.gjwf.zl
	end
	if data.gjwf.s1 then
		self.data.p1 = data.gjwf.s1
	end
	if data.gjwf.s2 then
		self.data.p2 = data.gjwf.s2
	end
	if data.gjwf.s3 then
		self.data.p3 = data.gjwf.s3
	end
	if data.gjwf.po1 then
		self.data.po1 = data.gjwf.po1
	end
	if data.gjwf.po2 then
		self.data.po2 = data.gjwf.po2
	end
	if data.gjwf.po3 then
		self.data.po3 = data.gjwf.po3
	end
	if data.gjwf.cs then
		self.data.levelLimit = data.gjwf.cs
	end
	if data.gjwf.mf then
		self.data.attrFnum = data.gjwf.mf
	end
	if data.gjwf.zb1 then
		for k, v in pairs(data.gjwf.zb1) do
			if v ~= 0 then
				self.data.curEquip[tonumber(RemoveFirstChar(k))] = v
			else
				self.data.curEquip[tonumber(RemoveFirstChar(k))] = nil
			end
		end
	end
	if data.gjwf.zb2 then
		for k, v in pairs(data.gjwf.zb2) do
			if v ~= 0 then
				self.data.curSkill[tonumber(RemoveFirstChar(k))] = v
			else
				self.data.curSkill[tonumber(RemoveFirstChar(k))] = nil
			end
		end
	end
	if data.gjwf.zb3 then
		for k, v in pairs(data.gjwf.zb3) do
			if v ~= 0 then
				self.data.curPet[tonumber(RemoveFirstChar(k))] = v
			else
				self.data.curPet[tonumber(RemoveFirstChar(k))] = nil
			end
		end
	end
	if data.gjwf.tx then
		self.data.curTX = data.gjwf.tx
	end
	if data.gjwf.task then
		self.data.task = data.gjwf.task
	end
	if data.gjwf.g then
		self.data.zgTb = data.gjwf.g
	end
	if data.gjwf.mo and (data.gjwf.mo ~= 0) then
		self.data.SPTime = data.gjwf.mo
	end
	if data.gjwf.off then
		self.data.offReward = data.gjwf.off
	end
	if data.st then
		self.data.st = data.st
	end
	if data.et then
		self.data.et = data.et
	end
	if data.sid then
		self.data.curSid = data.sid
	end
	if data.sysx then
		self.data.sysxTb = data.sysx
	end
	if data.gjwf.z then
		self.data.curAttrValue = data.gjwf.z
	end
	if data.gjwf.m1 then
		self.data.fNum1 = data.gjwf.m1
	end
	if data.gjwf.m2 then
		self.data.fNum2 = data.gjwf.m2
	end

	-- 关卡排行
	if data.gjwf.yrank then
		self.data.yrank = data.gjwf.yrank
	end
	-- 战令直购状态
	if data.gjwf.zgFlag then
		self.data.zgFlag = data.gjwf.zgFlag
	end
	-- 战令奖励领取状态
	if data.gjwf.zgR then
		self.data.zgR = data.gjwf.zgR
	end
	-- 挂机玩法上次通关的时间戳
	if data.gjwf.tet then
		self.data.tet = data.gjwf.tet
	end
	
	self:calculatePropertiesValue()
end
-- "t2":[   主线任务
-- 	3,   到达第几个任务
-- 	0    当前任务进度
-- ]
function tankAdventureVoApi:getTaskData(type)
	if type == 1 then --每日任务 返回进度 下标是任务类型
		return self.data.task["t1"] or {}
	elseif type == 2 then --主线任务 返回当前正在做的任务的下标以及该任务的进度
		local result1,result2 = 1,0
		if self.data.task and self.data.task["t2"] and self.data.task["t2"][1] then
			result1,result2 = self.data.task["t2"][1],self.data.task["t2"][2]
		end
		return result1,result2
	elseif type == 3 then --赛季任务 返回每个任务种类已经领过奖励的任务的下标以及该任务的进度
		return self.data.task["t3"] or {}
	end
end

function tankAdventureVoApi:getTaskNameAndState(taskType,taskIdx)
    local function getLevelStr(levelIdx)
        local checkpointStr = self:getCfg().fuben0[levelIdx].level
        local arr = Split(checkpointStr, ",")
        checkpointStr = string.format("%s%s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
        return checkpointStr
    end
    local taskDataTb = self:getTaskData(taskType)
    local taskCfg
	if taskType == 1 then
        taskCfg = self:getCfg().dadlytask[taskIdx]
    elseif taskType == 3 then
        taskCfg = self:getCfg().seasontask[taskIdx]
    end
    local taskPro = 0
    local taskState = 0
    local taskName = ""
    if taskDataTb and taskDataTb[taskCfg.type] then
        if taskType == 1 then
            taskPro = taskDataTb[taskCfg.type]
        else
            if taskDataTb[taskCfg.type].j then
                taskPro = taskDataTb[taskCfg.type].j
            end
        end
    end

    local needNum = taskCfg.p1
    local curNum = taskPro
	if taskCfg.type == "g1" then
		curNum = self:getMaxLevel()
	elseif taskCfg.type == "zl" then
		curNum = self:getFC()
	end
    local p2Param
    if taskType == 1 then
        p2Param = taskCfg.p2
        if curNum >= 0 and curNum < needNum then
            taskState = 0
        else
            if curNum == -1 then
                taskState = 2
            else
                taskState = 1
            end
        end
    else
        local tempIdx = 0
		if taskDataTb[taskCfg.type] and taskDataTb[taskCfg.type].s then
			tempIdx = taskDataTb[taskCfg.type].s
		end
        local curIdx = math.min(tempIdx+1,#taskCfg.p1)
        needNum = taskCfg.p1[curIdx]
        if taskCfg.p2 then
			p2Param = taskCfg.p2[curIdx]
		end
		if tempIdx >= #taskCfg.p1 then
			taskState = 2
		else
			if curNum >= 0 and curNum < needNum then
				taskState = 0
			else
				taskState = 1
			end
		end
        
    end
    local taskParam1 = (taskCfg.type == "g1") and (getLevelStr(needNum)) or taskPro
    local taskParam2 = needNum
    local taskParam3 = (taskCfg.type == "g8") and (getlocal("tankAdventure_property_"..p2Param)) or p2Param
	if (taskCfg.type == "g9") or (taskCfg.type == "g10") or (taskCfg.type == "g11") then
		taskParam3 = getlocal("tankAdventure_quality_"..p2Param)
	end
	if (taskCfg.type == "zl") then
		taskParam1 = FormatNumber(self:getFC())
		taskParam2 = FormatNumber(needNum)
	end
    if taskState == 1 or taskState == 2 then
		if taskCfg.type ~= "g1" then
			taskParam1 = taskParam2
		end
	end
	if taskCfg.type == "cn" then
		taskName = getlocal("tankAdventure_Lb42",{taskParam1,taskParam2,taskParam3})
	else
		taskName = G_getTaskName(taskCfg.type, {taskParam1,taskParam2,taskParam3}, addStr, isSimple)
	end
    return taskName,taskState
end

function tankAdventureVoApi:openTaskDialog(layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("task")
	params.width = 570
	params.height = 745

	params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureTaskSD"
    local td = tankAdventureTaskSD:new(tIdx or 1)
    local initData = {closeCallBack = callBack,layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:setCheckPointLevel(param)
	if param then --玩家当前进度，已完成的关卡
		self.data.checkpoint_level = param + 1
	end
end

function tankAdventureVoApi:isOpen()
	if playerVoApi:getPlayerLevel() >= self:getCfg().openLevel then
        return true
    end
    return false
end

function tankAdventureVoApi:main(layerNum, callFunc, getData)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			self:updateData(sData.data)
			if getData == true then -- 只是刷新数据
				if callFunc then
					callFunc()
				end
			else
				self:setCheckPointLevel(sData.data.gjwf.gk0)
				G_dadianPlayerForOnce("tankAdv_playerNum", self.data.st)

				local function realOpen()
					require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureMainDialog"
					local td = tankAdventureMainDialog:new(callFunc)
					local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("tankAdventure_title"), true, layerNum, nil, nil, 1)
					sceneGame:addChild(dialog, layerNum)
				end
				self:refreshRank(realOpen)
			end
		end
	end	
	socketHelper:tankAdv_refresh(socketCallback)
end

function tankAdventureVoApi:refreshRank(callFunc)
	local zeroTS = G_getWeeTs(base.serverTime)
	local tet = self:getTet()
	local lastReqTs = self:getOverDayTS()
	local rankNeed = self:getCfg().rankCondition
	local maxLv = self:getMaxLevel()
	if maxLv and maxLv >= rankNeed and (lastReqTs == nil or lastReqTs == "" or tonumber(lastReqTs) < zeroTS) then
		local function socketCallback(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true then
				self:updateData(sData.data)
				if callFunc then
					callFunc()
				end
				self:setOverDayTS()
			end
		end	
		socketHelper:tankAdv_setRank(socketCallback)
	else
		if callFunc then
			callFunc()
		end
	end
end

function tankAdventureVoApi:getItemNum(key)
	if key == "gems" then
		return playerVoApi:getGems()
	else
		return self.data.itemNum[key] or 0
	end
end

function tankAdventureVoApi:getLotteryLv(idx)
	local cfg = self:getCfg().poolchance
	local curNum = self.data["p"..idx]
	local result1,result2,temp1,temp2,result3,result4 = #cfg,100,0,0,cfg[#cfg-1].num,cfg[#cfg-1].num
	for k, v in pairs(cfg) do
		temp1 = temp1 + v.num
		if temp1 > curNum then
			result1 = k
			result2 = (curNum - temp2)/(temp1 - temp2) * 100
			result3 = (curNum - temp2)
			result4 = (temp1 - temp2)
			break
		end
		temp2 = temp2 + v.num
	end
	return result1,result2,result3,result4
end

function tankAdventureVoApi:getFuncIsUnlocked(func,idx)
	local needLv = self:getCfg().openfunction[func].unlock[idx]
	local curLv = self.data.maxLevel
	local result = true
	if curLv < needLv then
		result = false
	end
	if result == false then
		local arr = Split(self:getCfg().fuben0[needLv].level, ",")
		checkpointStr = string.format("%s %s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_hintLb1",{checkpointStr}), 30)
	end
	return result
end

function tankAdventureVoApi:getFC()
	return self.data.tFC
end

function tankAdventureVoApi:getPropertyCost(pKey,pIdx,num)
	local pLv = self.data.propertiesLevel[pKey]
	local result = 0
	for i = pLv, pLv+num-1, 1 do
		result = result + math.floor(self:getCfg().roleproperties[pIdx].initiacost + self:getCfg().roleproperties[pIdx].upcost * i)
	end
	return result
end

function tankAdventureVoApi:checkTankPicBarrel(isPet,tankType)
	local enemyTb = {3,6}
	local petTb = {6,10,13,18,20,22,24,28,30,33,34,35}
	local temp
	if isPet == 1 then
		temp = petTb
	elseif isPet == 2 then
		temp = enemyTb
	end
	for k, v in pairs(temp) do
		if v == tankType then
			return false
		end
	end
	return true
end

function tankAdventureVoApi:getCurEquip()
	return self.data.curEquip
end

function tankAdventureVoApi:getEquipIcon(parent,equipID,param)
	local equipCfg = self:getCfg().equiplist
	local bgPic = "tankAdventure_propBg_Q1.png"
	local callFun = param.touchFunc or function () end
	local equipPic,starNum
	if equipID then
		for k, v in pairs(equipCfg) do
			if v.id == equipID then
				bgPic = "tankAdventure_propBg_Q"..v.ra..".png"
				equipPic = "tankAdventure_equip_"..v.icon..".png"
				starNum = v.star
				break
			end
		end
	end
	local iconBg = LuaCCSprite:createWithSpriteFrameName(bgPic, callFun)

	if equipPic then
		G_addSp(iconBg, getCenterPoint(iconBg), equipPic, {anchorCcp = ccp(0.5,0.5),childNum = 1})
		local needNum = self:getCfg().exp[self:getEquipLv(equipID)]
		local curNum = self:getEquipNum(equipID)
		if param.noPro then
			
		else
			AddProgramTimer(iconBg, ccp(G_getW(iconBg)/2, param.barY or -10), 74751, 11, curNum.."/"..needNum, "tankAdventure_itemProSBg.png", "tankAdventure_itemProS.png", 11,nil,nil,nil,nil,18,nil,5)
			local ccprogress = iconBg:getChildByTag(74751)
			ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
			ccprogress:setPercentage((curNum/needNum)*100)
			if (curNum >= needNum) and (self:checkEquipCanUpgrade(equipID) == true) then
				local arrowPic = G_addSp(iconBg, ccp(16,14), "tankAdventure_nUpArrow.png", {anchorCcp = ccp(0.5,0),scale=0.85,childNum = 20})

				local moveTime = 0.2
				local spwanb1 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,8)),CCScaleTo:create(moveTime,0.85*1.2,0.85*0.7))
				local spwanb2 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local spwanb3 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,18)),CCScaleTo:create(moveTime,0.85*0.7,0.85*1.2))
				local spwanb4 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local acArrb = CCArray:create()
				acArrb:addObject(spwanb1)
				acArrb:addObject(spwanb2)
				acArrb:addObject(spwanb3)
				acArrb:addObject(spwanb4)
				arrowPic:runAction(CCRepeatForever:create(CCSequence:create(acArrb)))
			end
		end
	end
	iconBg:setAnchorPoint(param.anchorCcp or ccp(0.5, 0.5))
    iconBg:setPosition(param.posTb or ccp(0, 0))
	parent:addChild(iconBg, param.childNum or 3)
	if param.layerNum then
        iconBg:setTouchPriority(-(param.layerNum - 1) * 20 - (param.touchNum or 3))
    end
	if equipID and (param.noLv ~= true) then
		G_addLb(iconBg, ccp(5, G_getH(iconBg)-5), getlocal("fightLevel",{self:getEquipLv(equipID)}), 20, {anchorCcp = ccp(0,1),childNum = 3})
	end

	return iconBg
end

function tankAdventureVoApi:getEquipLv(equipID)
	local result = 1
	if self.data.po1["z"..equipID] and self.data.po1["z"..equipID].l then
		result = self.data.po1["z"..equipID].l + 1
	end
	return math.min(result,self:getCfg().maxlv)
end

function tankAdventureVoApi:getEquipNum(equipID)
	local result = 0
	if self.data.po1["z"..equipID] and self.data.po1["z"..equipID].s then
		result = self.data.po1["z"..equipID].s
	end
	return result
end

function tankAdventureVoApi:getEquipUnlocked(equipID)
	local result = false
	if self.data.po1["z"..equipID] then
		result = true
	end
	return result
end

function tankAdventureVoApi:getEquipProperty(equipID,type)--type1拥有属性，type2装备属性
	local result = {}
	if self.data.po1["z"..equipID] then
		local equipCfg
		for k, v in pairs(self:getCfg().equiplist) do
			if v.id == equipID then
				equipCfg = v
				break
			end
		end
		local lv = self:getEquipLv(equipID)
		if result[equipCfg.sx] == nil then
			result[equipCfg.sx] = 0
		end
		if type == 1 then
			result[equipCfg.sx] = equipCfg.iys + equipCfg.lvys*(lv-1)
		elseif type == 2 then
			result[equipCfg.sx] = equipCfg.ieq + equipCfg.lvieq*(lv-1)
		end
	end
	return result
end

function tankAdventureVoApi:getEquipPropertyPreView(equipID,type)--未解锁预览 显示1级
	local result = {}
	local equipCfg
		for k, v in pairs(self:getCfg().equiplist) do
			if v.id == equipID then
				equipCfg = v
				break
			end
		end
		local lv = 1
		if result[equipCfg.sx] == nil then
			result[equipCfg.sx] = 0
		end
		if type == 1 then
			result[equipCfg.sx] = equipCfg.iys + equipCfg.lvys*(lv-1)
		elseif type == 2 then
			result[equipCfg.sx] = equipCfg.ieq + equipCfg.lvieq*(lv-1)
		end
	return result
end

function tankAdventureVoApi:getEquipPropertyT(type)--type1拥有属性 获取仓库内所有装备总拥有%加成，type2装备属性 获取两个装备槽的装备的装备属性%加成
	local result = {atk=0,hp=0}
	if type == 1 then
		for k, v in pairs(self.data.po1) do
			local equipID = tonumber(RemoveFirstChar(k))
			local addP = self:getEquipProperty(equipID,type)
			for kk, vv in pairs(addP) do
				if result[kk] == nil then
					result[kk] = 0
				end
				result[kk] = result[kk] + vv
			end
		end
	elseif type == 2 then
		for k, v in pairs(self:getCurEquip()) do
			local equipID = tonumber(v)
			local addP = self:getEquipProperty(equipID,type)
			for kk, vv in pairs(addP) do
				if result[kk] == nil then
					result[kk] = 0
				end
				result[kk] = result[kk] + vv
			end
		end
	end
	return result
end

function tankAdventureVoApi:checkEquipCanUpgrade(equipID)
	local curLv = self:getEquipLv(equipID)
	local needNum = self:getCfg().exp[curLv]
	local curNum = self:getEquipNum(equipID)
	local maxLv = self:getCfg().maxlv
	local result = false
	if curLv < maxLv then
		if curNum >= needNum then
			result = true
		end
	end
	return result
end

function tankAdventureVoApi:checkEquipCanUpgradeT()
	local result = false
	for k, v in pairs(self.data.po1) do
		local equipID = tonumber(RemoveFirstChar(k))
		if self:checkEquipCanUpgrade(equipID) == true then
			result = true
			break
		end
	end
	return result
end

function tankAdventureVoApi:showEquipDetail(equipID,layerNum,callBack,needBtn)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_playerTab1")
	params.width = 554
	if needBtn == true then
		params.height = 525
	else
		params.height = 480
	end

	params.dataTb = {id=equipID,needBtn=needBtn}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureEquipSD"
    local td = tankAdventureEquipSD:new()
    local initData = {closeCallBack = callBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:getSkillBarMaxNum()
	local result = 0
	for k, v in pairs(self:getCfg().openfunction[2].unlock) do
		if self.data.maxLevel >= v then
			result = k
		end
	end
	return result
end

function tankAdventureVoApi:getSkillMax()
	return 6
end

function tankAdventureVoApi:getSkillTb()
	return self.data.curSkill
end

function tankAdventureVoApi:setSkillTb(valueTb)
	self.data.curSkill = valueTb
end

function tankAdventureVoApi:skillBarUnlockState(idx)
	local result = self:getFuncIsUnlocked(2,idx)
	return result
end

function tankAdventureVoApi:getSkillIcon(parent,skillID,param)
	local skillCfg = self:getCfg().skillslist
	local bgPic = "tankAdventure_propBg_Q1.png"
	local callFun = param.touchFunc or function () end
	local skillPic,starNum
	if skillID then
		skillPic = "tankAdventure_skillIcon_"..skillID..".png"
	end
	if skillID then
		for k, v in pairs(skillCfg) do
			if v.id == skillID then
				bgPic = "tankAdventure_propBg_Q"..v.rare..".png"
				break
			end
		end
	end
	local iconBg = LuaCCSprite:createWithSpriteFrameName(bgPic, callFun)

	if skillPic then
		G_addSp(iconBg, getCenterPoint(iconBg), skillPic, {anchorCcp = ccp(0.5,0.5),childNum = 1})
		if param.showPro == true then
			local needNum = self:getCfg().exp[self:getSkillLv(skillID)]
			local curNum = self:getSkillNum(skillID)
			AddProgramTimer(iconBg, ccp(G_getW(iconBg)/2,-10), 74751, 11, curNum.."/"..needNum, "tankAdventure_itemProSBg.png", "tankAdventure_itemProS.png", 11,nil,nil,nil,nil,18,nil,5)
			local ccprogress = iconBg:getChildByTag(74751)
			ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
			ccprogress:setPercentage((curNum/needNum)*100)
			if (curNum >= needNum) and (self:checkSkillCanUpgrade(skillID) == true) then
				local arrowPic = G_addSp(iconBg, ccp(16,14), "tankAdventure_nUpArrow.png", {anchorCcp = ccp(0.5,0),scale=0.85,childNum = 20})

				local moveTime = 0.2
				local spwanb1 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,8)),CCScaleTo:create(moveTime,0.85*1.2,0.85*0.7))
				local spwanb2 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local spwanb3 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,18)),CCScaleTo:create(moveTime,0.85*0.7,0.85*1.2))
				local spwanb4 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local acArrb = CCArray:create()
				acArrb:addObject(spwanb1)
				acArrb:addObject(spwanb2)
				acArrb:addObject(spwanb3)
				acArrb:addObject(spwanb4)
				arrowPic:runAction(CCRepeatForever:create(CCSequence:create(acArrb)))
			end
		end
	end
	iconBg:setAnchorPoint(param.anchorCcp or ccp(0.5, 0.5))
    iconBg:setPosition(param.posTb or ccp(0, 0))
	parent:addChild(iconBg, param.childNum or 3)
	if param.layerNum then
        iconBg:setTouchPriority(-(param.layerNum - 1) * 20 - (param.touchNum or 3))
    end

	if skillID and (param.noLv ~= true) then
		G_addLb(iconBg, ccp(5, G_getH(iconBg)-5), getlocal("fightLevel",{self:getSkillLv(skillID)}), 20, {anchorCcp = ccp(0,1),childNum = 3})
		-- G_addLb(iconBg, ccp(G_getW(iconBg)/2-3, 0), getlocal("fightLevel",{self:getSkillLv(skillID)}), 20, {anchorCcp = ccp(0, 0),childNum = 3})
	end

	return iconBg
end

function tankAdventureVoApi:getSkillLv(skillID)
	local result = 1
	if self.data.po2["z"..skillID] and self.data.po2["z"..skillID].l then
		result = self.data.po2["z"..skillID].l + 1
	end
	return math.min(result,self:getCfg().maxlv)
end

function tankAdventureVoApi:getSkillNum(skillID)
	local result = 0
	if self.data.po2["z"..skillID] and self.data.po2["z"..skillID].s then
		result = self.data.po2["z"..skillID].s
	end
	return result
end

function tankAdventureVoApi:getSkillUnlocked(skillID)
	local result = false
	if self.data.po2["z"..skillID] then
		result = true
	end
	return result
end

function tankAdventureVoApi:getSkillProperty(skillID,type)
	local result = {atk=0,hp=0}
	if self.data.po2["z"..skillID] then
		local skillCfg
		for k, v in pairs(self:getCfg().skillslist) do
			if v.id == skillID then
				skillCfg = v
				break
			end
		end
		local lv = self:getSkillLv(skillID)
		if skillCfg then
			if result[skillCfg.sx] == nil then
				result[skillCfg.sx] = 0
			end
			if type == 1 then
				result[skillCfg.sx] = skillCfg.iys + skillCfg.lvys*(lv-1)
			elseif type == 2 then
				result = skillCfg.damagerate + skillCfg.lvdmg*(lv-1)
			end
		end
	end
	return result
end

function tankAdventureVoApi:getSkillPropertyPreView(skillID,type)--未解锁预览 显示1级
	local result = {atk=0,hp=0}
	local skillCfg
	for k, v in pairs(self:getCfg().skillslist) do
		if v.id == skillID then
			skillCfg = v
			break
		end
	end
	local lv = 1
	if result[skillCfg.sx] == nil then
		result[skillCfg.sx] = 0
	end
	if type == 1 then
		result[skillCfg.sx] = skillCfg.iys + skillCfg.lvys*(lv-1)
	elseif type == 2 then
		result = skillCfg.damagerate + skillCfg.lvdmg*(lv-1)
	end
	return result
end

function tankAdventureVoApi:getSkillPropertyT()
	local result = {atk=0,hp=0}
	for k, v in pairs(self.data.po2) do
		local skillID = tonumber(RemoveFirstChar(k))
		local addP = self:getSkillProperty(skillID,1)
		for kk, vv in pairs(addP) do
			if result[kk] == nil then
				result[kk] = 0
			end
			result[kk] = result[kk] + vv
		end
	end
	return result
end

function tankAdventureVoApi:checkSkillCanUpgrade(skillID)
	local curLv = self:getSkillLv(skillID)
	local needNum = self:getCfg().exp[curLv]
	local curNum = self:getSkillNum(skillID)
	local maxLv = self:getCfg().maxlv
	local result = false
	if curLv < maxLv then
		if curNum >= needNum then
			result = true
		end
	end
	return result
end

function tankAdventureVoApi:checkSkillCanUpgradeT()
	local result = false
	for k, v in pairs(self.data.po2) do
		local skillID = tonumber(RemoveFirstChar(k))
		if self:checkSkillCanUpgrade(skillID) == true then
			result = true
			break
		end
	end
	return result
end

function tankAdventureVoApi:getUpgradeTb(type)
	local result = {}
	if type == 1 then--装备
		for k, v in pairs(self.data.po1) do
			local equipID = tonumber(RemoveFirstChar(k))
			if self:checkEquipCanUpgrade(equipID) == true then
				result[equipID] = self:getEquipLv(equipID)
			end
		end
	elseif type == 2 then--技能
		for k, v in pairs(self.data.po2) do
			local skillID = tonumber(RemoveFirstChar(k))
			if self:checkSkillCanUpgrade(skillID) == true then
				result[skillID] = self:getSkillLv(skillID)
			end
		end
	elseif type == 3 then--宠物
		for k, v in pairs(self.data.po3) do
			local petID = tonumber(RemoveFirstChar(k))
			if self:checkPetCanUpgrade(petID) == true then
				result[petID] = self:getPetLv(petID)
			end
		end
	end
	return result
end

function tankAdventureVoApi:showSkillDetail(skillID,layerNum,callBack,needBtn)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_playerTab2")
	params.width = 553
	if needBtn == true then
		params.height = 575
	else
		params.height = 530
	end

	params.dataTb = {id=skillID,useFunc=callBack,needBtn=needBtn}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureSkillSD"
    local td = tankAdventureSkillSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:getPetTb()
	return self.data.curPet
end

function tankAdventureVoApi:setPetTb(valueTb)
	self.data.curPet = valueTb
end

function tankAdventureVoApi:getPetBarMaxNum()
	local result = 0
	for k, v in pairs(self:getCfg().openfunction[3].unlock) do
		if self.data.maxLevel >= v then
			result = k
		end
	end
	return result
end

function tankAdventureVoApi:getPetMax()
	return 5
end

function tankAdventureVoApi:petBarUnlockState(idx)
	local result = self:getFuncIsUnlocked(3,idx)
	return result
end

function tankAdventureVoApi:getPetIcon(parent,petID,param)
	local petCfg = self:getCfg().petslist
	local bgPic = "tankAdventure_propBg_Q1.png"
	local callFun = param.touchFunc or function () end
	local petPic,starNum
	if petID then
		for k, v in pairs(petCfg) do
			if v.id == petID then
				bgPic = "tankAdventure_propBg_Q"..v.ra..".png"
				petPic = "subTank"..v.id..".png"
				break
			end
		end
	end
	local iconBg = LuaCCSprite:createWithSpriteFrameName(bgPic, callFun)

	if petPic then
		local petSp = G_addSp(iconBg, getCenterPoint(iconBg), petPic, {anchorCcp = ccp(0.5,0.5),childNum = 1, scale = 0.38})
		if self:checkTankPicBarrel(1,petID) == true then
			G_addSp(petSp, ccp(0,0), "subTank"..petID.."_barrel_2.png", {anchorCcp = ccp(0,0), scale = 1})
		end
		local needNum = self:getCfg().exp[self:getPetLv(petID)]
		local curNum = self:getPetNum(petID)
		if param.noPro then
			
		else
			AddProgramTimer(iconBg, ccp(G_getW(iconBg)/2,-10), 74751, 11, curNum.."/"..needNum, "tankAdventure_itemProSBg.png", "tankAdventure_itemProS.png", 11,nil,nil,nil,nil,18,nil,5)
			local ccprogress = iconBg:getChildByTag(74751)
			ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
			ccprogress:setPercentage((curNum/needNum)*100)
			if (curNum >= needNum) and (self:checkPetCanUpgrade(petID) == true) then
				local arrowPic = G_addSp(iconBg, ccp(16,14), "tankAdventure_nUpArrow.png", {anchorCcp = ccp(0.5,0),scale=0.85,childNum = 20})

				local moveTime = 0.2
				local spwanb1 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,8)),CCScaleTo:create(moveTime,0.85*1.2,0.85*0.7))
				local spwanb2 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local spwanb3 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,18)),CCScaleTo:create(moveTime,0.85*0.7,0.85*1.2))
				local spwanb4 = CCSpawn:createWithTwoActions(CCMoveTo:create(moveTime, ccp(16,14)),CCScaleTo:create(moveTime,0.85,0.85))
				local acArrb = CCArray:create()
				acArrb:addObject(spwanb1)
				acArrb:addObject(spwanb2)
				acArrb:addObject(spwanb3)
				acArrb:addObject(spwanb4)
				arrowPic:runAction(CCRepeatForever:create(CCSequence:create(acArrb)))
			end
		end
	end
	iconBg:setAnchorPoint(param.anchorCcp or ccp(0.5, 0.5))
    iconBg:setPosition(param.posTb or ccp(0, 0))
	parent:addChild(iconBg, param.childNum or 3)
	if param.layerNum then
        iconBg:setTouchPriority(-(param.layerNum - 1) * 20 - (param.touchNum or 3))
    end
	if petID and (param.noLv ~= true) then
		G_addLb(iconBg, ccp(5, G_getH(iconBg)-5), getlocal("fightLevel",{self:getPetLv(petID)}), 20, {anchorCcp = ccp(0,1),childNum = 3})
	end

	return iconBg
end

function tankAdventureVoApi:getPetLv(petID)
	local result = 1
	if self.data.po3["z"..petID] and self.data.po3["z"..petID].l then
		result = self.data.po3["z"..petID].l + 1
	end
	return math.min(result,self:getCfg().maxlv)
end

function tankAdventureVoApi:getPetNum(petID)
	local result = 0
	if self.data.po3["z"..petID] and self.data.po3["z"..petID].s then
		result = self.data.po3["z"..petID].s
	end
	return result
end

function tankAdventureVoApi:getPetUnlocked(petID)
	local result = false
	if self.data.po3["z"..petID] then
		result = true
	end
	return result
end

function tankAdventureVoApi:getPetProperty(petID,type)
	local result = {atk=0,hp=0}
	if self.data.po3["z"..petID] then
		local petCfg
		for k, v in pairs(self:getCfg().petslist) do
			if v.id == petID then
				petCfg = v
				break
			end
		end
		local lv = self:getPetLv(petID)
		if result[petCfg.sx] == nil then
			result[petCfg.sx] = 0
		end
		if type == 1 then
			result[petCfg.sx] = petCfg.iys + petCfg.lvys*(lv-1)
		elseif type == 2 then
			result = petCfg.atkrate + petCfg.atkrateUP*(lv-1)
		end
	end
	return result
end

function tankAdventureVoApi:getPetPropertyPreView(petID,type)--未解锁预览 显示1级
	local result = {atk=0,hp=0}
	local petCfg
	for k, v in pairs(self:getCfg().petslist) do
		if v.id == petID then
			petCfg = v
			break
		end
	end
	local lv = 1
	if result[petCfg.sx] == nil then
		result[petCfg.sx] = 0
	end
	if type == 1 then
		result[petCfg.sx] = petCfg.iys + petCfg.lvys*(lv-1)
	elseif type == 2 then
		result = petCfg.atkrate + petCfg.atkrateUP*(lv-1)
	end
	return result
end

function tankAdventureVoApi:getPetPropertyT()
	local result = {atk=0,hp=0}
	for k, v in pairs(self.data.po3) do
		local petID = tonumber(RemoveFirstChar(k))
		local addP = self:getPetProperty(petID,1)
		for kk, vv in pairs(addP) do
			if result[kk] == nil then
				result[kk] = 0
			end
			result[kk] = result[kk] + vv
		end
	end
	return result
end

function tankAdventureVoApi:checkPetCanUpgrade(petID)
	local curLv = self:getPetLv(petID)
	local needNum = self:getCfg().exp[curLv]
	local curNum = self:getPetNum(petID)
	local maxLv = self:getCfg().maxlv
	local result = false
	if curLv < maxLv then
		if curNum >= needNum then
			result = true
		end
	end
	return result
end

function tankAdventureVoApi:checkPetCanUpgradeT()
	local result = false
	for k, v in pairs(self.data.po3) do
		local petID = tonumber(RemoveFirstChar(k))
		if self:checkPetCanUpgrade(petID) == true then
			result = true
			break
		end
	end
	return result
end

function tankAdventureVoApi:showPetDetail(petID,layerNum,callBack,needBtn)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_menuBtnLb2")
	params.width = 554
	if needBtn == true then
		params.height = 565
	else
		params.height = 520
	end

	params.dataTb = {id=petID,useFunc=callBack,needBtn=needBtn}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventurePetSD"
    local td = tankAdventurePetSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:getTXItem()
	return {g={{r2=1,index=1}}}
end
-- "tx":{    拥有的特性
-- 	"t1":[
-- 		4,   特性效果
-- 		5,   品质
-- 		1    组合属性
-- 	], 
function tankAdventureVoApi:getTXTb()
	return self.data.curTX
end

function tankAdventureVoApi:getTXNum()
	local result = 0
	for k, v in pairs(self:getTXTb()) do
		if v ~= nil then
			result = result + 1
		end
	end
	return result
end

function tankAdventureVoApi:setTXLockState(idx,param) --1代表已锁定 0代表未锁定
	G_setCache("tankAdv_TXLock"..idx,param)
end

function tankAdventureVoApi:getTXIsLocked(idx) --返回true已锁定 返回false未锁定
	if self:getTXTb() and self:getTXTb()["t"..idx] then
		if G_getCache("tankAdv_TXLock"..idx) == "1" then
			return true
		end
	end
	return false
end

function tankAdventureVoApi:getTXUnLockTb()
	local result = {}
	for i = 1, 5, 1 do
		if self:getTXIsLocked(i) == false then
			table.insert(result,i)
		end
	end
	return result
end

function tankAdventureVoApi:getTXLockedNum()
	local result = 0
	for i = 1, 5, 1 do
		if self:getTXIsLocked(i) == true then
			result = result + 1
		end
	end
	return result
end

function tankAdventureVoApi:getTXCost()
	local result = 0
	if self:getTXLockedNum() < 5 and self:getCfg().lockcost[self:getTXLockedNum()+1] and self:getCfg().lockcost[self:getTXLockedNum()+1].cost then
		result = self:getCfg().lockcost[self:getTXLockedNum()+1].cost
	end
	return result
end

function tankAdventureVoApi:getTXGroudLv()--组合等级，组合个数
	local result = {0,0,0,0,0}
	local temp = {0,0,0,0,0}
	local gCfg = self:getCfg().txgroud
	local txTb = self:getTXTb()
	for k, v in pairs(txTb) do
		if temp[v[3]] == nil then
			temp[v[3]] = 0
		else
			temp[v[3]] = temp[v[3]] + 1
		end
	end
	for k, v in pairs(temp) do
		for kk, vv in pairs(gCfg[k].condition) do
			if v >= vv then
				result[k] = kk
			end
		end
	end
	return result,temp
end

function tankAdventureVoApi:showTXCombineSD(layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("tankAdventure_Lb13")
	params.width = 540
	params.height = 865

	params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureTXCombineSD"
    local td = tankAdventureTXCombineSD:new()
    local initData = {closeCallBack = callBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

-- 战令弹板
function tankAdventureVoApi:showZLSD(layerNum,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureZLSD"
    local td = tankAdventureZLSD:new()
    local initData = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH}
	td:init(initData)
end

-- 排行榜
function tankAdventureVoApi:showRankSD(layerNum,getRewardCallFunc)
	if self:checkHasRankReward() == true then -- 能领奖
		require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureRankRewardGetSD"
		local td = tankAdventureRankRewardGetSD:new()
		local params = {layerNum = layerNum, titleStr = getlocal("crazytank_rankreward_confirm"), callBack=getRewardCallFunc, width = 482, height = 460}
		td:init(params)
	else -- 展示排行
		local function showSD(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret and sData.data then
				local rankData = sData.data.rlist or {}
				require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureRankSD"
				local td = tankAdventureRankSD:new()
				local params = {layerNum = layerNum, titleStr = getlocal("mainRank"), width = 576, height = 756, rankData=rankData}
				td:init(params)
			end
		end
		socketHelper:tankAdv_getRank(showSD)
	end
end

function tankAdventureVoApi:getFubenMaxLv(idx)
	if idx == 1 then
		return self.data.maxFuben1
	elseif idx == 2 then
		return self.data.maxFuben2
	end
end

function tankAdventureVoApi:getCanRaid(idx) --0主线
	if self:getPackStatus(self:getCfg().func[1].pid) == 0 then
		return false
	else
		return true
	end
end

function tankAdventureVoApi:getLevelLimit()
	return self.data.levelLimit
end

function tankAdventureVoApi:getMaxLevel()
	return self.data.maxLevel
end

--购买 国外的用这个买
function tankAdventureVoApi:buy(packId, cost, callback, cfg)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret and sData.data then
			self:updateData(sData.data)
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if cfg.r then
				G_showRewardTip(FormatItem(cfg.r), true)
			end
			if callback then
				callback()
			end
		end
    end	
	socketHelper:tankAdv_buy(packId, socketCallback)
end

function tankAdventureVoApi:getZgTb()
	return self.data.zgTb
end

function tankAdventureVoApi:getPackStatus(pId)
	local cfg
	for k, v in pairs(self:getCfg().gf) do
		if v.pid == pId then
			cfg = v
		end
	end
	if pId == self:getCfg().func[1].pid then--季票 返回0未购买 返回1未领取 返回2今日已领取
		if self.data.SPTime == nil then
			return 0
		else
			if G_isToday(self.data.SPTime) == true then
				return 2
			else
				return 1
			end
		end
	else--返回true可以购买 返回false不可购买
		local maxNum
		local curNum = 0
		if cfg.seasonmax then
			maxNum = cfg.seasonmax
		elseif cfg.weekmax then
			maxNum = cfg.weekmax
		end
		if self:getZgTb() and self:getZgTb()["i"..pId] then
			curNum = self:getZgTb()["i"..pId]
		end
		if maxNum and maxNum > 0 then
			if maxNum > curNum then
				return true
			else
				return false
			end
		else
			return true
		end
	end
end

function tankAdventureVoApi:openSeasonPassDialog(layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = ""
	params.width = 472
	params.height = 746

	params.dataTb = {useFunc=callBack,fubenIdx=idx}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureSeasonPassSD"
    local td = tankAdventureSeasonPassSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:isShowOffReward()
	local result = false
	if self.data.offReward and self.data.offReward.s then
		if self.data.offReward.s > 0 then
			result = true
		end
	end
	return result
end

function tankAdventureVoApi:compareDate(dateA, dateB) --A大于等于B返回true
	if dateA.year > dateB.year then
		return true
	elseif dateA.year == dateB.year then
		if dateA.month > dateB.month then
			return true
		elseif dateA.month == dateB.month then
			if dateA.day >= dateB.day then
				return true
			else
				return false
			end
		else
			return false
		end
	else
		return false
	end
end

function tankAdventureVoApi:formatDate(dateNum)--返回key是年月日的表格，参数是年月日八位数字
	local resultTb = {}
	resultTb.year = tonumber(string.sub(tostring(dateNum), 1, 4))
	resultTb.month = tonumber(string.sub(tostring(dateNum), 5, 6))
	resultTb.day = tonumber(string.sub(tostring(dateNum), 7, 8))
	return resultTb
end

function tankAdventureVoApi:minusDate(dateA, dateB)--B减A，剩余几天
	if dateB.year > dateA.year then
		return 365
	end
	local monthTb = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
	if dateA.year % 4 == 0 then
		monthTb = {31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
	end
	if dateB.month and dateA.month and dateB.day and dateA.day then
		local temp1, temp2 = dateB.day, dateA.day
		if dateB.month > dateA.month then
			for i = dateA.month, dateB.month - 1, 1 do
				temp1 = temp1 + monthTb[i]
			end
		elseif dateB.month < dateA.month then
			return 0
		end
		return math.max((temp1 - temp2), 0)
	end

	return 0
end

function tankAdventureVoApi:getTet()
	return self.data.tet
end

-- 是不是领奖期
function tankAdventureVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 活动是哪个阶段 0领奖期 1能正常玩
function tankAdventureVoApi:getSeasonState()
	local state = 1
	if self:isRewardTime(false) then
		state = 0
	end
	return state
end

function tankAdventureVoApi:getCurChooseAttr() --获取当前赛季选择的属性，返回属性名，没有选择返回0
	return 0
end

--table的key是属性名
-- "jianjicheAdd":{  属性
-- "t":0,  是否是生效属性
-- "n":0,   属性加成
-- "l":{    历史赛季
-- 	"s1":0   1赛季加成
-- }
-- },
function tankAdventureVoApi:getsysxTb()
	return self.data.sysxTb
end

function tankAdventureVoApi:getcurSid()
	return self.data.curSid
end

function tankAdventureVoApi:getcurValSid()
	local sid = self:getcurSid()
    local cfg = self:getCfg().seasonattr
	return sid%(#cfg) == 0 and #cfg or sid%(#cfg)
end


function tankAdventureVoApi:getattrValue()
	return self.data.curAttrValue
end

-- 战令直购状态
function tankAdventureVoApi:getZgFlag()
	local flag = false
	if self.data and self.data.zgFlag == 1 then
		flag = true
	end
	return flag
end

function tankAdventureVoApi:getZlRData(rIdx)
	if rIdx then
		if self.data.zgR then
			return self.data.zgR[rIdx]
		else

		end
	else
		return self.data.zgR
	end
end

-- 判断战令某条奖励能不能领取 0 没到条件 1 可领奖 2 领过了
function tankAdventureVoApi:checkHasZlRewardByIdx(rIdx)
	local flag = 0
	local curPassLv = self:getMaxLevel()
	local passCfg = self:getCfg().battlePass[rIdx]
	local zgR = self:getZlRData()
	local zgFlag = self:getZgFlag()
	if passCfg and passCfg.index <= curPassLv then
		if zgR == nil or zgR[rIdx] == nil or zgR[rIdx][1] == 0 or (zgFlag == true and zgR[rIdx][2] == 0) then
			flag = 1
		else
			flag = 2
		end
	else

	end
	return flag
end

-- 是不是有能领奖的战令奖励
function tankAdventureVoApi:checkHasZlReward()
	local flag = false
	local passTb = self:getCfg().battlePass
	for i = 1, #passTb, 1 do
		if self:checkHasZlRewardByIdx(i) == 1 then
			flag = true
			do break end
		end
	end
	return flag
end

-- 排行榜排名
function tankAdventureVoApi:getYRank()
	local rankNum = 0
	if self.data and self.data.yrank then
		rankNum = self.data.yrank
	end
	return rankNum
end

-- 是不是有能领奖的排行奖励
function tankAdventureVoApi:checkHasRankReward()
	local flag = false
	if self:getYRank() > 0 then
		flag = true
	end
	return flag
end

function tankAdventureVoApi:openRaidSD(raidType,raidLevel,layerNum,callBack) --raidtype1 主线扫荡 2特殊副本1扫荡 3特殊副本2扫荡
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("elite_challenge_raid_btn")
	params.width = 576
	params.height = 396

	params.dataTb = {useFunc=callBack,raidType=raidType,raidLevel=raidLevel}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureRaidSD"
    local td = tankAdventureRaidSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:showOffRSD(rewardTb,layerNum)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = ""
	params.width = 561
	params.height = 619

	params.dataTb = {rewardTb=rewardTb}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureOffRSD"
    local td = tankAdventureOffRSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

--免费进入副本的使用次数
function tankAdventureVoApi:getFreeNum(idx)
	if idx == 1 then
		return self.data.fNum1
	elseif idx == 2 then
		return self.data.fNum2
	end
	return 0
end

function tankAdventureVoApi:taskCanReward()
	local temp1 = self:getCfg().dadlytask
	local temp2 = self:getCfg().seasontask
	local result1,result2 = false,{0,0}
	for k, v in pairs(temp1) do
		local temp1,temp2 = self:getTaskNameAndState(1,k)
		if temp2 == 1 then
			result1 = true
			result2[1] = 1
			break
		end
	end
	for k, v in pairs(temp2) do
		local temp1,temp2 = self:getTaskNameAndState(3,k)
		if temp2 == 1 then
			result1 = true
			result2[2] = 1
			break
		end
	end
	return result1,result2
end

function tankAdventureVoApi:openTXProDialog(layerNum)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("superWeapon_desc_3")
	params.width = 570
	params.height = 835

	params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/activityAndNote/tankAdventure/tankAdventureTXProSD"
    local td = tankAdventureTXProSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function tankAdventureVoApi:getPColorTb() --7种品质的颜色
	return {ccc3(231,231,231),ccc3(28,242,109),ccc3(47,184,255),ccc3(199,110,255),ccc3(255,181,71),ccc3(255,45,55),ccc3(44,230,232)}
end

function tankAdventureVoApi:getAttrFree() --当前是否可以免费切换属性
	if self.data.attrFnum == 1 then
		return false
	end
	return true
end

-- 上次请求跨天接口的时间戳
function tankAdventureVoApi:getOverDayTS()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."gjwf_overDayTS"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function tankAdventureVoApi:setOverDayTS()
	local flagValue = base.serverTime
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."gjwf_overDayTS"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

function tankAdventureVoApi:clear()
	self.data = {
		propertiesLevel = {
			atk = 0, --攻击力
			hp = 0, --体力
			hpr = 0, --体力恢复
			crt = 0, --暴击率
			cdmg = 0, --暴击伤害系数（暴击伤害=伤害*（1+系数））
			as = 0, --攻击速度
			dbl = 0, --两连发（每次攻击时，发射两个子弹的概率）
			tpl = 0, --三连发（每次攻击时，发射3个子弹的概率）
		},
		checkpoint_level = 1, --当前关卡等级
		checkpoint_wave = 1, --当前关的敌人波次
		specialLevel_wave = 1, --特殊关波次
		itemNum = {
			r1 = 0, --升级主角属性用的货币
			r2 = 0, --刷新特性用的货币
			r3 = 0, --抽奖用货币
			p1 = 0, --获取r1的副本用的入场券
			p2 = 0, --获取r2的副本用的入场券
		},
		po1 = {}, --已拥有装备 po2技能，po3宠物
		po2 = {},
		po3 = {},
		p1 = 0, --已抽取次数 p2技能，p3宠物
		p2 = 0,
		p3 = 0,
		maxLevel = 0, --已经完成过的最高等级的关卡
		maxFuben1 = 0,
		maxFuben2 = 0,
		tFC = 0, --总战力
		curEquip = {}, --当前装备
		curSkill = {}, --当前技能
		curPet = {}, --当前宠物
		curTX = {}, --当前特性
		levelLimit = 0, --统计当天收到了几次关卡收益
		task = {},--任务数据
		zgTb = {},--直购礼包购买情况
		SPTime = nil,--上次领取月卡奖励的当天零点的时间戳
		offReward = {},--未领取的离线奖励的数量
		st = 0,--本赛季开始时间
		et = 0,--本赛季结束时间
		curSid = 0,--当前赛季编号
		sysxTb = {},--与坦克联动的属性列表
		curAttrValue = 0,--本赛季获得了多少属性
		fNum1 = 0,--特殊副本1免费次数
		fNum2 = 0,--特殊副本2免费次数
		attrFnum = 0,--是否已经用了赛季属性的免费切换次数，1是已经用了
		tet = nil,-- 上一次通关的时间戳
		zgFlag = 0, -- 直购状态
		zgR = {}, -- 直购奖励领取状态
		yrank = 0, -- 关卡排行
	}
	self.tankAdventure_config = nil
	self.propertiesValue = {}
	self.enemies = {}
	self.bullets = {}
	self.enemyNum = 0
	self.bulletNum = 0
	self.enemyCount = 0
	self.totalTb = {}
	self.state = -1
	self.power = 0
end