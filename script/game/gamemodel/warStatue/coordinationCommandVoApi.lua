-- 协同指挥
coordinationCommandVoApi={
	totalExp=0, -- 协同中心当前总经验值
	cellLvTb={}, -- 各部队格子的等级信息
	itemTb={}, -- 道具信息
	sLv=0 -- 协同中心等级
}


function coordinationCommandVoApi:clear()
	self.totalExp=0
	self.cellLvTb={}
	self.itemTb={}
	self.sLv=0
end

-- 数据刷新
function coordinationCommandVoApi:initData(data)
	if data then
		if data.exp then
			self.totalExp = data.exp
		end

		if data.c1 then
			self.itemTb["c1"] = data.c1
		end

		for i = 1, 6, 1 do
			if data["p"..i] then
				self.cellLvTb[i] = data["p"..i]
			end
		end

		if data.level then
			self.sLv = data.level
		end
	end
end

-- 协同指挥的配置
function coordinationCommandVoApi:getCfg(key)
	local cfgData = coordinationCfg
	if key then
		return cfgData[key]
	else
		return cfgData
	end
end

-- 当前所有雕像星级总和
function coordinationCommandVoApi:getTotalStarNum()
    local statueList=warStatueVoApi:getStatueList()
	local totalStars = 0
	for k, v in pairs(statueList) do
		local statueVo = v
		if statueVo and statueVo.hero then
			for kk, vv in pairs(statueVo.hero) do
				local colorLv = vv or 0
				totalStars = totalStars + colorLv
			end
		end
	end
	return totalStars
end

-- 协同指挥开关开启状态
function coordinationCommandVoApi:checkSwitchOpen(showTips)
	local isOpen = G_checkSwitchOpen("coordinationSwitch")
	if showTips == true and isOpen == false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage180"),28)
	end
	return isOpen
end

-- 检查星级总和的限制条件是否达到了
function coordinationCommandVoApi:checkStarCountEnough(showTips)
	-- 至少需要的雕像总星级
	local needStarCount = self:getCfg("statueStars")
	local curStarNum = self:getTotalStarNum()
	local isEnough = false
	if curStarNum >= needStarCount then
		isEnough = true
	else
		if showTips == true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("coordination_tips_starNotEnough", {needStarCount}),28)
		end
		isEnough = false
	end
	return isEnough
end

-- 协同中心总经验值
function coordinationCommandVoApi:getTotalExp()
	return self.totalExp or 0
end

-- 协同中心当前等级（不能超过塑像总等级）
function coordinationCommandVoApi:getCenterLv()
	local centerLvCfg = self:getCfg("centerList")
	local curTotalStarNum = self:getTotalStarNum()
	local curExp = self:getTotalExp()
	local lvNum = 0
	for k, v in pairs(centerLvCfg) do
		if curExp >= v.exp and curTotalStarNum >= v.needStatueStars then
			lvNum = v.cLv
		end
	end
	-- local serverLv = math.min(self.sLv, lvNum)
	return lvNum
end

-- 各个位置的部队格子等级
function coordinationCommandVoApi:getCellInfo(posIdx)
	local posLvInfo = self.cellLvTb
	if posIdx then
		return posLvInfo[posIdx]
	else
		return posLvInfo
	end
end

function coordinationCommandVoApi:getCellLv(posIndex)
	local cellInfo = self:getCellInfo(posIndex)
	return cellInfo and cellInfo[1] or 0
end

-- 系统道具的数量（格子升级用的）
function coordinationCommandVoApi:getItemNum(key)
	local itemNum = 0
	if key and self.itemTb[key] then
		itemNum = self.itemTb[key] or 0
	end
	return itemNum
end

-- 所有部队格子的等级上限
function coordinationCommandVoApi:getCellMaxLv()
	local centerLv = coordinationCommandVoApi:getCenterLv()
	local maxLv = 0
	if centerLv > 0 then
		local centerCfg = self:getCenterCfg(centerLv)
		maxLv = centerCfg.locMaxLv
	end
	return maxLv
end

-- 判断协同中心是不是达到了最大等级
function coordinationCommandVoApi:checkCenterLvGetMax()
	local lvList = self:getCenterCfg()
	local maxLvCfg = lvList[SizeOfTable(lvList)]
	local curExp = self:getTotalExp()
	local curTotalStarNum = self:getTotalStarNum()
	local maxNeedExp = maxLvCfg.exp
	local maxNeedStars = maxLvCfg.needStatueStars
	local getMax = false
	if curExp >= maxNeedExp and curTotalStarNum >= maxNeedStars then
		getMax = true
	end
	return getMax, maxNeedExp
end

-- 获取某个等级协同中心的配置
function coordinationCommandVoApi:getCenterCfg(lv)
	local centerLvCfg = self:getCfg("centerList")
	if lv then
		return centerLvCfg[lv]
	else
		return centerLvCfg
	end
end

-- 获取某位置对应等级的属性信息
function coordinationCommandVoApi:getPosCfgByLv(posIndex, lv)
	local locListCfg = self:getCfg("locList")
	if locListCfg[posIndex] and locListCfg[posIndex][lv] then
		return locListCfg[posIndex][lv]
	end
end

-- 获取某个位置对应槽位等级的技能数据
function coordinationCommandVoApi:getSkillCfgInfoByPos(posIndex)
	local skillInfo = {}
	local allSkillCfg = self:getSkillCfg()
	local cellLv = self:getCellLv(posIndex)
	local eachPosSkillNum = 3
	local skillMaxLv = 3

	for i = 1, eachPosSkillNum, 1 do
		local skillIndex = (posIndex-1)*eachPosSkillNum + i
		skillInfo[i] = "s"..skillIndex.."_1"
		for i1 = 1, skillMaxLv, 1 do
			local skillKey = "s"..skillIndex.."_"..i1
			local skillCfg = allSkillCfg[skillKey]
			if skillCfg.loc == posIndex and cellLv >= skillCfg.lLv then
				skillInfo[i] = skillKey
			end
		end
	end
	return skillInfo
end

-- 获取某个技能的配置
function coordinationCommandVoApi:getSkillCfg(skillId)
	local allSkillCfg = self:getCfg("skillList")
	if skillId then
		return allSkillCfg[skillId] 
	else
		return allSkillCfg
	end
end

-- 获取技能图标、名字
function coordinationCommandVoApi:getSkillIcon(sid)
	-- "cSkillIcon_s1.png"
	return "cSkillIcon_"..sid..".png", getlocal("coordination_skillName_"..sid)
end

-- 根据战争塑像的星级获得协同中心可以升级的等级上限
function coordinationCommandVoApi:getCanUpgradeLv()
	local curCLv = self:getCenterLv()
	local centerLvCfg = self:getCfg("centerList")
	local curStarNum = self:getTotalStarNum()
	local maxLv = 1
	for k, v in pairs(centerLvCfg) do
		local needStars = v.needStatueStars
		if curStarNum >= needStars and v.cLv >= curCLv then
			maxLv = v.cLv
		end
	end
	return maxLv
end

-- 获取技能描述
function coordinationCommandVoApi:getSkillDesc(sid, lv)
	local descStr = ""
	local descKey = "coordination_skilldesc_"..sid
	local skillCfg = self:getSkillCfg(sid.."_"..lv)
	local valueTb=skillCfg.values
    local valueTypeTb=skillCfg.valuesType
	local parmTb={}
	local attValueTb = {}

    for k,v in pairs(valueTb) do
		-- （1=属性类型，对应属性名；2=值类型；3=百分比类型（前端显示需要*100）；4=战舰类型（1=战列舰，2=潜艇，4=护卫舰，8=航母，0=全体）；        
		local str=""
        local type=valueTypeTb[k]
        if type==1 then
            str=getlocal("property_"..v)
		elseif type==2 then
            str=v
		elseif type==3 then
            str=(v*100)
        elseif type==4 then
            str=getlocal("ship_name"..v)
        end
        table.insert(parmTb, str)

		if type == 3 then
            valueStr = str.."%"
        else
            valueStr = str
        end
        table.insert(attValueTb, valueStr)
    end
	descStr=getlocal(descKey, parmTb)
	return descStr, attValueTb
end

-- 协同中心携带的各种属性信息
function coordinationCommandVoApi:getMainAttInfo()
	local attInfo = self:getCfg("centerAttr") -- 初始的属性信息
	local nextAttInfo = {}
	local centerLv = self:getCenterLv()
	if centerLv > 0 then
		local cfgInfo = self:getCenterCfg(centerLv)
		if cfgInfo then
			attInfo = cfgInfo.attr
		end
	end
	local nextAttCfg = self:getCenterCfg(centerLv+1)
	if nextAttCfg then
		nextAttInfo = nextAttCfg.attr
	end

	return {cur=attInfo, next=nextAttInfo}
end

-- 某个位置的属性信息
function coordinationCommandVoApi:getAttInfoByPos(posIndex)
	local attInfo = self:getCfg("locAttr") -- 初始的属性信息
	local nextAttInfo = {}
	local nextAttData
	local posLv = self:getCellLv(posIndex)
	local posCfg
	if posLv > 0 then
		posCfg = self:getPosCfgByLv(posIndex, posLv)
	end
	if posCfg then
		attInfo = posCfg.attr
	end
	local nextAttCfg = self:getPosCfgByLv(posIndex, posLv+1)
	if nextAttCfg then
		nextAttInfo = nextAttCfg.attr
	end
	return {cur=attInfo, next=nextAttInfo}
end

-- 格式化属性信息
function coordinationCommandVoApi:formatAttInfo(attData, nextAttData)
	local formatInfo = {}
	if attData then
		for k, v in pairs(attData) do
			local attNameStr = getlocal("property_"..k)
			local attValueStr 
			local attValueStr_next
			if k == "arp" or k == "armor" then
				attValueStr = getlocal("sample_build_des_07_d98", {v})
				if nextAttData and nextAttData[k] then
					attValueStr_next = getlocal("coordination_lb_attAdd1", {nextAttData[k]})
				end
			else
				attValueStr = getlocal("armorMatrix_suit_add_attr", {v*100})
				if nextAttData and nextAttData[k] then
					attValueStr_next = getlocal("coordination_lb_attAdd2", {nextAttData[k]*100})
				end
			end

			table.insert(formatInfo, {nStr=attNameStr, vStr=attValueStr, vStr_next=attValueStr_next})
		end
	end
	return formatInfo
end

-- 格式化道具信息
function coordinationCommandVoApi:formatItemInfo(itemData)
	for k, v in pairs(itemData) do
		local typeArr = Split(k)
		local itemType = typeArr[1]
		local itemKey = typeArr[2]
		if self.itemTb[itemType] == nil then
			self.itemTb[itemType] = {}
		end
		self.itemTb[itemType][itemKey] = v
	end
end

-- 添加道具
function coordinationCommandVoApi:addItemNum(key, num)
	local oldNum = self:getItemNum(key)
	self.itemTb[key] = oldNum + num
end

-- 可以升级协同中心的将领魂魄信息
function coordinationCommandVoApi:getSoulCostTb()
	-- 现有的魂魄数据
	local soulList = heroVoApi:getSoulList()
	local retTb = {}
	-- local maxStarNum = SizeOfTable(heroCfg.heroLevel) todo
	local maxStarNum = 5

	local heroExpListCfg = self:getCfg("heroExpList")
	for k, v in pairs(soulList) do
		local soulId = v.sid
		-- 将领魂魄对应的将领ID
		local heroId = heroCfg.soul2hero[soulId]
		local heroVo = heroVoApi:getHeroByHid(heroId)
		local sortId = tonumber(RemoveFirstChar(soulId))
		local heroStarNum -- 将领星级
		local isFullStar = false
		if heroVo ~= nil then
			sortId = heroVo.sortId
			heroStarNum = heroVo.productOrder
		end
		if heroStarNum and heroStarNum >= maxStarNum then
			isFullStar = true
		end
		if heroExpListCfg and heroExpListCfg[soulId] then
			local addExpNum = heroExpListCfg[soulId]
			table.insert(retTb, {sortId=sortId, isFullStar=isFullStar, costId=soulId, ownNum=v.num, addExpNum=addExpNum, isSoul=true})
		end
	end

	-- 排序
	local function sortFunc(a, b)
		return a.sortId > b.sortId
	end
	table.sort(retTb, sortFunc)
	return retTb
end

-- 可以升级协同中心的道具信息
function coordinationCommandVoApi:getPropCostTb()
	local costPropCfg = self:getCfg("propExpList")
	local retInfo = {}
	for k, v in pairs(costPropCfg) do
		local propId = v[1]
		local addExpNum = v[2]
		local ownNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) -- 道具拥有数量
		if ownNum > 0 then
			table.insert(retInfo, {ownNum=ownNum, addExpNum=addExpNum, costId=propId, isSoul=false})
		end
	end
	return retInfo
end

-- 添加技能特效
-- coordinationCommandVoApi:addSkillEff(self.bgLayer, "coordination_skillEff_s8_", 10)	-- 6个位置的部队格子
function coordinationCommandVoApi:addSkillEff(parent, picStr, childNum, effPos)
	local animArr=CCArray:create()
	for kk = 0, 16 do
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picStr..kk..".png")
		if frame then
		   animArr:addObject(frame)
		end
	end
	local pos = effPos and effPos or getCenterPoint(parent)

	local sp = CCSprite:createWithSpriteFrameName(picStr.."0.png")
	sp:setAnchorPoint(ccp(0.5,0.5))
	sp:setPosition(pos)
	sp:setScale(0)
	sp:setOpacity(255)
	-- G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
	parent:addChild(sp, childNum)

	local animation=CCAnimation:createWithSpriteFrames(animArr)
	animation:setDelayPerUnit(0.1)
	local actionArr = CCArray:create()
	actionArr:addObject(CCScaleTo:create(0.4, 1))
	actionArr:addObject(CCAnimate:create(animation))

	-- 后4帧的渐隐动画
	local function hideFunc()
		sp:setScale(0)
		sp:setOpacity(255)
		local hideSp = CCSprite:createWithSpriteFrameName(picStr.."16.png")
		hideSp:setPosition(pos)
		hideSp:setOpacity(255)
		hideSp:setScale(1)
		parent:addChild(hideSp, childNum)
		G_setBlendFunc(addSp,GL_SRC_ALPHA,GL_ONE)
		
		local pzArr = CCArray:create()
		for k = 16, 19 do
			local nameStr = picStr..k..".png"
			local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			pzArr:addObject(frame)
		end
		local animation = CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(0.1)
		local animate = CCAnimate:create(animation)
		local function removeEndCallBack()
			hideSp:removeFromParentAndCleanup(true)
		end
		local callFunc = CCCallFuncN:create(removeEndCallBack)
		local fadeOut = CCFadeOut:create(0.4)
		local acSpawn1 = G_getActionSpawn({fadeOut,animate})
		local delay = CCDelayTime:create(0.2)
		hideSp:runAction(G_getActionSequence({acSpawn1, callFunc, delay}))
	end
	actionArr:addObject(CCCallFuncN:create(hideFunc))
	-- sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
	local function effRemove()
		sp:removeFromParentAndCleanup(true)
		sp=nil
	end
	local removeFunc = CCCallFuncN:create(effRemove)
	actionArr:addObject(removeFunc)
	sp:runAction(CCSequence:create(actionArr))
	return sp
end

-- 战力引导的百分比计算
function coordinationCommandVoApi:getPowerPercent(idx)
	local percent,num=0,0
	if idx == 1 then -- 战争塑像总星级
		local maxStarNum = self:getCfg("statueMaxStars")
		local curStarNum = self:getTotalStarNum()

		percent = curStarNum/maxStarNum
		num = maxStarNum - curStarNum
	elseif idx == 2 then -- 协同中心等级
		local maxCenterLv = self:getCfg("coMaxLv")
		local curCenterLv = self:getCenterLv()

		percent = curCenterLv/maxCenterLv
		num = maxCenterLv - curCenterLv
	elseif idx == 3 then -- 部队格子平均等级
		local maxCellLv = self:getCfg("locMaxLv")
		local averageCellLv = 0 -- 格子平均等级
		local totalCellLv = 0
		for i = 1, 6, 1 do
			local cellLv = self:getCellLv(i)
			totalCellLv = totalCellLv + cellLv
		end
		averageCellLv = totalCellLv/6

		percent = averageCellLv/maxCellLv
		num = maxCellLv - averageCellLv
	end
    do return percent,num end
end

----------------- 界面 -----------------
-- 协同中心的主界面
function coordinationCommandVoApi:showMainDialog(layerNum, callFunc)
    require "luascript/script/game/scene/gamedialog/warStatue/CoordinationMainDialog"
    local td=CoordinationMainDialog:new(callFunc)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("coordination_lb_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 选择奖励魂魄的弹板
function coordinationCommandVoApi:showSelectSoulSD(layerNum, callFunc)
	require "luascript/script/game/scene/gamedialog/warStatue/CoordinationSelectSoulNumSD"
	local td = CoordinationSelectSoulNumSD:new()
	local titleStr = getlocal("coordination_lb_btnSelectSoul")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 560, height = 510, closeCallBack=callFunc, noTouch=true}
	td:init(params)
end

----------------- 接口 -----------------
-- 刷新接口
function coordinationCommandVoApi:refreshData(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:coordination_refresh(reqCallFunc)
end

-- 升级格子
function coordinationCommandVoApi:upgradeCell(cellId, callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:coordination_upLvCell(cellId, reqCallFunc)
end

-- 消耗将领魂魄
function coordinationCommandVoApi:costSoul(soulTb, propTb, callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:coordination_costSoul(soulTb, propTb, reqCallFunc)
end