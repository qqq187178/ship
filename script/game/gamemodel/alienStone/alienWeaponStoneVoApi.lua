require "luascript/script/config/gameconfig/alienStoneCfg"

-- 异星武器宝石系统 接口

alienWeaponStoneVoApi=
{
	allStoneData={}, -- 所有宝石
	stoneIndexMap={}, -- 宝石的index映射，为了能快速找到宝石数据，在处理宝石数据的时候，记录每个宝石的index对应id
	equipStone={}, -- 已装备宝石 wID={stoneData,0,0}

	stiveNum = 0, -- 宝石粉尘
	crystalNum = 0, -- 宝石结晶

	initFlag = false, -- 初始化标识

	shopItemBuyNum = {}, -- 所有商品的购买次数
	shopInitTime = 0, -- 商店初始化的时间戳

	maxLevelStoneNum = 0, -- 十级宝石的数量
}

--——————————————————————数据管理————————————————————————————
function alienWeaponStoneVoApi:clear()
	self.allStoneData={} -- 所有宝石
	self.stoneIndexMap={} -- 宝石的index映射，为了能快速找到宝石数据，在处理宝石数据的时候，记录每个宝石的index对应id
	self.equipStone={} -- 已装备宝石 wID={stoneData,0,0}

	self.stiveNum = 0 -- 宝石粉尘
	self.crystalNum = 0 -- 宝石结晶

	self.initFlag = false -- 初始化标识

	self.shopItemBuyNum = {} -- 所有商品的购买次数
	self.shopInitTime = 0 -- 商店初始化的时间戳

	self.maxLevelStoneNum = 0
end

-- 获取初始化标识
function alienWeaponStoneVoApi:getInitFlag()
	return self.initFlag
end

-- 需要重新请求数据，重置flag
function alienWeaponStoneVoApi:resetInitFlag()
	self.initFlag = false
end

-- 宝石数据 初始化
function alienWeaponStoneVoApi:initData(data)

	if data.jewelinfo1 and data.jewelinfo2 then
		self.allStoneData = {}
	end

	-- 1~9 级 宝石
	if data.jewelinfo1 then
		for k,v in pairs(data.jewelinfo1) do
			table.insert(self.allStoneData,{id=k,num=v})
		end
	end

	-- 10 级 宝石
	if data.jewelinfo2 then
		self.maxLevelStoneNum = 0
		for k,v in pairs(data.jewelinfo2) do
			local vo = {}
			vo.num = 1
			vo.level = 10
			vo.tid = k
			vo.id = v[1]
			vo.s = v[2]
			vo.e = v[3]
			table.insert(self.allStoneData,vo)
			self.maxLevelStoneNum = self.maxLevelStoneNum + 1
		end
	end

	local stoneCfg = alienStoneCfg.main
	local skillId1 = nil
	local skillId2 = nil
	-- 排序 高级宝石在上面
    local function sortAsc(a, b)
        if a and b and stoneCfg[a.id].sort and stoneCfg[b.id].sort then
            if stoneCfg[a.id].sort==stoneCfg[b.id].sort and b.tid~=nil then
            	return tonumber(RemoveFirstChar(a.s))>tonumber(RemoveFirstChar(b.s))
            else
	            return stoneCfg[a.id].sort < stoneCfg[b.id].sort
	        end
        end
    end
    table.sort(self.allStoneData,sortAsc)

    -- 记录宝石的index，对应是id
    for k,v in pairs(self.allStoneData) do
    	self.stoneIndexMap[v.tid or v.id] = k
    end

    -- 装备中的宝石
	if data.jewelused and type(data.jewelused)=="table" then
		self.equipStone = G_clone(data.jewelused)
	end

	-- 粉尘
	if data.stive then
		self.stiveNum = tonumber(data.stive)
	end

 	-- 结晶
	if data.crystal then
		self.crystalNum = tonumber(data.crystal)
	end

end

-- 获取宝石配置
function alienWeaponStoneVoApi:getStoneCfgById(jId)
	if alienStoneCfg and jId and alienStoneCfg.main[jId] then
		return alienStoneCfg.main[jId]
	end
end

-- 获取包裹里的所有宝石
function alienWeaponStoneVoApi:getAllStone()
	return self.allStoneData
end

-- 通过id获取宝石数据
function alienWeaponStoneVoApi:getStoneVoById(jId)
	local sIdx = self.stoneIndexMap[jId]
	if sIdx and self.allStoneData[sIdx] then
		return self.allStoneData[sIdx]
	else
		for k,v in pairs(self.allStoneData) do
			if v.tid~=nil then
				if v.tid==jId then
					return v
				end
			else
				if v.id==jId then
					return v
				end
			end
		end
	end
end

-- 获取宝石的基础效果
function alienWeaponStoneVoApi:getStoneEffectById(jId)
	local effectStr = ""
	local effectCfg = alienStoneCfg.main[jId].attUp
	for k,v in pairs(effectCfg) do
		if v>0 then
			effectStr = getlocal("property_"..k).."+"
			if v<1 then
				effectStr = effectStr..(v*100).."%"
			else
				effectStr = effectStr..v
			end
		end
	end
	return effectStr
end

-- 获取宝石技能效果颜色的区间
function alienWeaponStoneVoApi:getStoneSkillColorRange(skillId,color)
	local skillCfg = alienStoneCfg.skill[skillId]
	if skillCfg==nil then
		do return end
	end
	local si
	local ei
	if skillCfg.quality[color] then
		si = skillCfg.quality[color]
	end
	if skillCfg.quality[color+1] then
		ei = skillCfg.quality[color+1]
		if ei then
			if ei<1 then
				ei = ei - 0.001
			else
				ei = ei - 1
			end
		end
	else
		ei = skillCfg.maxValue
	end
	return si,ei
end

-- 获取宝石的附加效果
-- 返回技能效果字符串，与颜色idx
function alienWeaponStoneVoApi:getStoneSkillById(jId)
	local skillStr = getlocal("alliance_info_content")
	local colorIdx = 0
	local stoneVo = self:getStoneVoById(jId)
	if stoneVo and stoneVo.s and stoneVo.s~=0 and stoneVo.e then
        skillStr,colorIdx = self:getStoneSkillByKey(stoneVo.s,stoneVo.e)
    end
    return skillStr,colorIdx
end

-- 获取宝石的附加效果
-- 返回技能效果字符串，与颜色idx
function alienWeaponStoneVoApi:getStoneSkillByKey(skillId,value)
	local skillStr = getlocal("alliance_info_content")
	local colorIdx = 1
    local skillCfg = alienStoneCfg.skill[skillId]
    if skillCfg.skilltype==1 then
        skillStr = getlocal("property_"..skillCfg.attr).."+"
		if value<1 then
			skillStr = skillStr..(value*100).."%"
		else
			skillStr = skillStr..value
		end
		
	else
		skillStr = getlocal("aw_stone_skill_"..skillCfg.attr,{value})
	end
	for k,v in pairs(skillCfg.quality) do
        if value>=v then
            colorIdx = k
        end
    end
    return skillStr,colorIdx
end

-- 获取某个颜色的所有宝石
function alienWeaponStoneVoApi:getStoneByColor(color)
	local retTb = {}
	local cfg = nil
	for k,v in pairs(self.allStoneData) do
		cfg = self:getStoneCfgById(v.id)
		if cfg and cfg.color==color then
			table.insert(retTb,v)
		end
	end
	return retTb
end

-- 获取某个颜色指定等级的宝石（装备的不算）
function alienWeaponStoneVoApi:getStoneByColorAndLevel(color, level)
	local retTb = {}
	local cfg = nil
	for k,v in pairs(self.allStoneData) do
		cfg = self:getStoneCfgById(v.id)
		if cfg and level and cfg.color==color and cfg.level==level then
			table.insert(retTb,v)
		end
	end
	retTb = self:ProcessExceptEquip(retTb)
	return retTb
end

function alienWeaponStoneVoApi:ProcessExceptEquip(stoneTb)
	-- 减去已经装备的数量
    local equipTb = self:getAllEquipStone()
    local equipStoneNumTb = {}
    for k,v in pairs(equipTb) do 
        for kk,vv in pairs(v) do
            if equipStoneNumTb[vv]==nil then
                equipStoneNumTb[vv] = 0
            end
            equipStoneNumTb[vv] = equipStoneNumTb[vv] + 1
        end
    end
    local needRemoveIdxTb = {}
    for k,v in pairs(stoneTb) do
        if equipStoneNumTb[v.tid or v.id] then
            stoneTb[k].num = stoneTb[k].num - equipStoneNumTb[v.tid or v.id]
            if stoneTb[k].num<=0 then
                table.insert(needRemoveIdxTb,k)
            end
        end
    end
    -- 倒序
    local function sortAsc(a, b)
        if a and b then
            return a > b
        end
    end
    table.sort(needRemoveIdxTb,sortAsc)

    for k,v in pairs(needRemoveIdxTb) do
        table.remove(stoneTb,v)
    end

    return stoneTb
end

-- 获取level等级的宝石,装备的不算
function alienWeaponStoneVoApi:getStoneByLevel(level)
	local retTb = {}
	local retNum = 0
	for k,v in pairs(self.allStoneData) do
		cfg = self:getStoneCfgById(v.id)
		if cfg and cfg.level==level then
			table.insert(retTb,v)
		end
	end
	retTb = self:ProcessExceptEquip(retTb)
	retNum = SizeOfTable(retTb)
	return retTb,retNum
end

-- 获取包裹里的宝石，装备中的不算
function alienWeaponStoneVoApi:getStoneExceptEquip()
	local indexTb = {}
	local stoneTb = G_clone(self:getAllStone())
	stoneTb = self:ProcessExceptEquip(stoneTb)
    -- 记录宝石的index，对应是id
    for k,v in pairs(stoneTb) do
    	indexTb[v.tid or v.id] = k
    end
	return stoneTb,indexTb
end

-- 获取十级宝石的数量
function alienWeaponStoneVoApi:getMaxLevelStoneNum()
	return self.maxLevelStoneNum
end

-- 获取包裹里的某个颜色的宝石，装备中的不算
function alienWeaponStoneVoApi:getStoneByColorExceptEquip(color)
	local stoneTb = G_clone(self:getStoneByColor(color))
	stoneTb = self:ProcessExceptEquip(stoneTb)
	return stoneTb
end

-- 获取wID这件武器上的宝石
function alienWeaponStoneVoApi:getEquipStone(wID)
	return self.equipStone[wID]
end

-- 获取所有已经装备的宝石
function alienWeaponStoneVoApi:getAllEquipStone()
	return self.equipStone
end

-- 获取异星武器的宝石孔数量
function alienWeaponStoneVoApi:getWeaponStoneNum(wID)
	local fitCfg = alienStoneCfg.fit[wID]
	local weaponVo = alienWeaponVoApi:getWeaponVoById(wID)
	local showNum = 0
	for k=1,fitCfg.placeNum do
		if weaponVo.lv>=fitCfg.unlock[k] then
			showNum = k
		end
	end
	return showNum
end

-- 检查宝石等级是否与武器等级匹配
function alienWeaponStoneVoApi:checkStoneLvOk(wLevel,sLevel)
	local bRet = false
	local levelNeed = alienStoneCfg.others.levelLimit[sLevel]
	if levelNeed then
		if wLevel>=levelNeed then
			bRet = true
		end
	end
	return bRet,levelNeed
end
 
-- 检查宝石孔是否解锁
function alienWeaponStoneVoApi:checkSlotUnLock(wID,color)
	local bRet = false
	local fitCfg = alienStoneCfg.fit[wID]
	local weaponVo = alienWeaponVoApi:getWeaponVoById(wID)
	local needLv = 99
	if fitCfg and weaponVo then
		local idx
		for k,v in pairs(fitCfg.color) do
			if color==v then
				idx = k
				do break end
			end
		end
		if idx then
			needLv = fitCfg.unlock[idx]
			if needLv and weaponVo.lv>=needLv then
				bRet = true
			end
		end
	end
	return bRet,needLv
end

-- 重置商店购买次数
function alienWeaponStoneVoApi:resetShopData(data)
	self.shopItemBuyNum = data or {}
	self.shopInitTime = base.serverTime
end

-- 设置商店某个商品已经购买的数量
function alienWeaponStoneVoApi:addShopItem(itemId,num)
	if self.shopItemBuyNum[itemId]==nil then
		self.shopItemBuyNum[itemId] = 0
	end
	self.shopItemBuyNum[itemId] = self.shopItemBuyNum[itemId] + num
end

-- 获取商店某个商品已经购买的数量
function alienWeaponStoneVoApi:getShopItemBuyId(itemId)
	return self.shopItemBuyNum[itemId] or 0
end

-- 获取商店初始化的时间戳
function alienWeaponStoneVoApi:getShopInitTime()
	return self.shopInitTime
end

-- 获取商店某个商品已经购买的数量
function alienWeaponStoneVoApi:getShopItemPrice(itemId)
	local itemCfg = alienStoneCfg.shopList[itemId]
	local price = itemCfg.price
	if itemCfg.sellType==2 then
		local growNum = self:getShopItemBuyId(itemId)
		growNum = growNum<itemCfg.growLimit and growNum or itemCfg.growLimit
		price = price + itemCfg.growRate*growNum
	end
	return price
end

function alienWeaponStoneVoApi:getBuff35Value(itemId, price)
	local buffData35 = G_findBuffData("b35")
	local itemCfg = alienStoneCfg.shopList[itemId]
    if itemCfg.costType==1 and buffData35 then
        return math.ceil(price*(1-buffData35.rate))
    end
    return price
end


function alienWeaponStoneVoApi:getShopItemTotalCost(itemId,buyNum)
	local itemCfg = alienStoneCfg.shopList[itemId]
	local price = itemCfg.price
	if itemCfg.sellType==2 then
		local growNum = self:getShopItemBuyId(itemId)
		for i=1,buyNum do
			growNum = growNum<itemCfg.growLimit and growNum or itemCfg.growLimit
			price = price + itemCfg.growRate*growNum
			if i > 1 then
				price = price + itemCfg.price
			end
			growNum = growNum + 1
		end
	else
		price = price * buyNum
	end

	return price
end

-- 获取三种货币的数量
function alienWeaponStoneVoApi:getHasCoinNum(moneyType)
	if moneyType==1 then
		return self.stiveNum
	elseif moneyType==2 then
		return self.crystalNum
	elseif moneyType==3 then
		return playerVoApi:getGems()
	else
		return 0
	end
end

-- 获取某个武器的宝石共振等级
function alienWeaponStoneVoApi:getStoneBuffLevel(wID)
	local stoneVo = nil
	local stoneCfg = nil
	local minStoneLevel = 10
	local buffLevel = 0
	local equipStone = self:getEquipStone(wID)
	if equipStone==nil then
		return buffLevel
	end
	for k,v in pairs(equipStone) do
		if v==0 then
			return buffLevel
		else
			stoneVo = self:getStoneVoById(v)
			if stoneVo.tid==nil then
				stoneCfg = self:getStoneCfgById(stoneVo.id)
				if minStoneLevel>stoneCfg.level then
					minStoneLevel = stoneCfg.level
				end
			end
		end
	end
	if minStoneLevel then
		buffLevel = math.floor(minStoneLevel/3)
	end
	return buffLevel
end

function alienWeaponStoneVoApi:getStoneBuffEffect()
	--异形宝石共振效果提升x%（增加类）
    local buffNum=G_addBuff("b43") or 0

	local tmpTb = {}
    for k,v in pairs(alienStoneCfg.others.plus) do
        if v>0 then
            tmpTb[v] = true
        end
    end
    local effectValueTb = {}
    for k,v in pairs(tmpTb) do
        if v==true then
        	local num=math.ceil(k*(1+buffNum)*100)/100
            table.insert(effectValueTb,num)
        end
    end
    -- 正序
    local function sortAsc(a, b)
        if a and b then
            return a < b
        end
    end
    table.sort(effectValueTb,sortAsc)
    return effectValueTb
end

-- 计算一键完美合成宝石需要的道具数量
function alienWeaponStoneVoApi:getPerfectComposeNeedPropNum(select)
	local levelFlagTb = {}
	for k,v in pairs(select) do
		levelFlagTb[v] = true
	end
	-- 需要的道具数量
	local needNum = 0
	-- 可以合成多少次
	local canComposeTimes = 0
	local stoneCfg = nil
	local allStoneTb,indexTb = self:getStoneExceptEquip()
	-- 宝石数量
	local stoneNum = SizeOfTable(allStoneTb)
	-- 获取一个宝石的数据
	local function getStoneVo(jId)
		local sIdx = indexTb[jId]
		return allStoneTb[sIdx]
	end
	-- 添加一个宝石的数据
	local function addStoneVo(jId,num)
		local sIdx = indexTb[jId]
		if sIdx==nil then
			table.insert(allStoneTb,{id=jId,num=num})
			stoneNum = stoneNum + 1
			indexTb[jId] = stoneNum
		else
			allStoneTb[sIdx].num = allStoneTb[sIdx].num + num
		end
	end
	local maxStoneNum = self.maxLevelStoneNum+1-1
	local stone9Num = 0
	-- 遍历颜色
	for color=1,6 do
		-- 遍历等级
		for level=1,9 do
			local jId = "j"..((color-1)*10+level)
			local stoneVo = getStoneVo(jId)
			if stoneVo then
				stoneCfg = self:getStoneCfgById(stoneVo.id)
				if levelFlagTb[stoneCfg.level]==true and stoneVo.num>1 then
					local canComposeNum = math.floor(stoneVo.num/2)
					if level==9 then
						stone9Num = stone9Num + canComposeNum
						if maxStoneNum<alienStoneCfg.others.tenLimit then
							if (canComposeNum+maxStoneNum)>alienStoneCfg.others.tenLimit then
								canComposeNum = alienStoneCfg.others.tenLimit-maxStoneNum
							end
							needNum = needNum + stoneCfg.upNum*canComposeNum
							addStoneVo(stoneCfg.combineget,canComposeNum)
							canComposeTimes = canComposeTimes + canComposeNum
							-- 十级宝石数量增加
							maxStoneNum = maxStoneNum + canComposeNum
						end
					else
						needNum = needNum + stoneCfg.upNum*canComposeNum
						addStoneVo(stoneCfg.combineget,canComposeNum)
						canComposeTimes = canComposeTimes + canComposeNum
					end
				end
			end
		end
	end
	return needNum,canComposeTimes,stone9Num
end

-- 获取分解之后预计获得的道具
function alienWeaponStoneVoApi:getSaleReward(saleStoneTb)
	local stoneVo = nil
	local stoneCfg = nil
	local getStive = 0
	local getCrystal = 0
	for k,v in pairs(saleStoneTb) do
		stoneVo = self:getStoneVoById(k)
		if stoneVo then
			stoneCfg = self:getStoneCfgById(stoneVo.id)
			getStive = getStive + stoneCfg.stive*v
			getCrystal = getCrystal + stoneCfg.crystal*v
		end
	end
	return getStive,getCrystal
end

-- 获取宝石名称
function alienWeaponStoneVoApi:getStoneNameStr(stoneId)
	local nameStr = ""
	if stoneId==nil then
		return nameStr
	end
	local stoneCfg = self:getStoneCfgById(stoneId)
	nameStr = G_LV()..stoneCfg.level.." "..getlocal("stone_name_color_"..stoneCfg.color)
	return nameStr
end

-- 通过武器位置判断武器上是否有宝石
function alienWeaponStoneVoApi:checkWeaponHasStone(wIdx)
	if wIdx==nil then
		return false
	end
	local wID = alienWeaponVoApi:getWeaponWearForShow(wIdx)
	if wID and wID~=0 then
		local equipTb = self:getEquipStone(wID)
		for k,v in pairs(equipTb) do
			if v~=0 then
				return true
			end
		end
	end
	return false
end

-- 添加异星宝石或者材料
function alienWeaponStoneVoApi:addStoneData(key,addValue)
	if key=="p1" then
		self.stiveNum = self.stiveNum + addValue
	elseif key=="p2" then
		self.crystalNum = self.crystalNum + addValue
	else
		
	end
end

-- 获取宝石icon
function alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo,hideNum,hideSkill,hideLv)
	local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)

    local iconSp = LuaCCSprite:createWithSpriteFrameName(stoneCfg.icon,clickIconFunc)

    local lvStr = G_LV()..(stoneVo.level or stoneCfg.level)
    local tmpLvLb = GetTTFLabel(lvStr,18)

    if hideLv~=true then
	    local lvLb = GetTTFLabelWrap(lvStr,18,CCSizeMake(tmpLvLb:getContentSize().width+20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
	    lvLb:setAnchorPoint(ccp(0.5,1))
	    lvLb:setPosition(ccp(-5+lvLb:getContentSize().width/2,iconSp:getContentSize().height))
	    lvLb:setTag(11)
	    iconSp:addChild(lvLb)
	end

    -- 十级宝石有技能图标
	if stoneVo.level and stoneVo.level==10 then
		if hideSkill~=true then
			if stoneVo.isHideSkill==nil then
				local skillCfg = alienStoneCfg.skill[stoneVo.s]
				local skillStr,colorIdx = self:getStoneSkillByKey(stoneVo.s,stoneVo.e)
				local skillBg = CCSprite:createWithSpriteFrameName("alien_stone_skill_bg_"..colorIdx..".png")
				skillBg:setAnchorPoint(ccp(1,0))
				skillBg:setPosition(iconSp:getContentSize().width-3,3)
				skillBg:setTag(13)
				iconSp:addChild(skillBg)

				local skillIcon = CCSprite:createWithSpriteFrameName("alien_stone_skill_"..skillCfg.attr..".png")
				skillIcon:setPosition(getCenterPoint(skillBg))
				skillBg:addChild(skillIcon)
			end
		end
	end

	-- 数量
	if hideNum~=true then
    	local numLb = GetTTFLabel("x"..stoneVo.num,18)
	    numLb:setAnchorPoint(ccp(1,0))
	    numLb:setPosition(ccp(iconSp:getContentSize().width-5,5))
	    numLb:setTag(12)
	    iconSp:addChild(numLb)
	end

    return iconSp
end

-- 异星武器上显示宝石
function alienWeaponStoneVoApi:addStoneIconOnWeapon(parent,wID,posType,posDiffX,posDiffY)
	if base.alienWeaponSwitch==1 and self:checkFuncOpen()==true then
    else
		do return end
	end
	local stoneData = self:getEquipStone(wID)
	local stoneNum = self:getWeaponStoneNum(wID)
	local centerPosTb = G_getIconSequencePosx(2,18,parent:getContentSize().width/2,stoneNum)
    local colorCfg = alienStoneCfg.fit[wID].color
    -- 显示每个空槽
    for k=1,stoneNum do
    	local stoneBg = parent:getChildByTag(250+k)
    	if stoneBg then
    		stoneBg:removeFromParentAndCleanup(true)
    		stoneBg = nil
    	end
    	local jId = nil
    	local picName = "alien_stone_small_slot_"..colorCfg[k]..".png"
    	if stoneData and stoneData[k] then
    		jId = stoneData[k]
    	end
    	if jId and jId~=0 then
    		picName = "alien_stone_small_icon_"..colorCfg[k]..".png"
    	end
        stoneBg = CCSprite:createWithSpriteFrameName(picName)
        if posType==1 then -- 右上角
        	stoneBg:setAnchorPoint(ccp(0,1))
	        stoneBg:setPosition(parent:getContentSize().width-(stoneNum-k+1)*18-(posDiffX or 10),parent:getContentSize().height-(posDiffY or 10))
        elseif posType==2 then -- 右边中心
        	stoneBg:setAnchorPoint(ccp(0,0.5))
        	stoneBg:setPosition(parent:getContentSize().width+(k-1)*20+10,parent:getContentSize().height/2)
        elseif posType==3 then -- 正下方
        	stoneBg:setAnchorPoint(ccp(0.5,1))
        	stoneBg:setPosition(centerPosTb[k],-10)
        end
        stoneBg:setTag(250+k)
        stoneBg:setScale(20/stoneBg:getContentSize().height)
        parent:addChild(stoneBg)
    end
end

-- 宝石数据 初始化请求
function alienWeaponStoneVoApi:requestInit(callback)
	if self.initFlag==false then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self.initFlag = true
				if callback then
					callback()
				end
			end
		end
		socketHelper:alienStoneInit(onRequestEnd)
	else
		if callback then
			callback()
		end
	end
end

-- 宝石商店数据 初始化
function alienWeaponStoneVoApi:initShopData(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.shop then
				self:resetShopData(sData.data.shop)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:alienStoneShopInit(onRequestEnd)
end

-- 宝石镶嵌、卸下
-- oType: 1=镶嵌 2=卸下
function alienWeaponStoneVoApi:requestEquipStone(callback,oType,wID,stoneId)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	if oType==1 then -- 镶嵌
		socketHelper:alienStoneEquip(onRequestEnd,wID,stoneId)
	else -- 卸下
		socketHelper:alienStoneEquipCancle(onRequestEnd,wID,stoneId)
	end
end

-- 宝石合成
function alienWeaponStoneVoApi:requestComposeStone(callback,stoneId,useProp,useGems,method)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback(sData.data)
			end
		end
	end
	socketHelper:alienStoneCompose(onRequestEnd,stoneId,useProp,useGems,method)
end

-- 一键合成
-- method：1=普通合成 2=一键合成
function alienWeaponStoneVoApi:requestComposeOneKey(callback,method,select,useProp,useGems)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback(sData.data)
			end
		end
	end
	socketHelper:alienStoneComposeOneKey(onRequestEnd,method,select,useProp,useGems)
end

-- 宝石洗练
function alienWeaponStoneVoApi:requestWashStone(callback,stoneId)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback(sData.data)
			end
		end
	end
	socketHelper:alienStoneWash(onRequestEnd,stoneId)
end

-- 宝石洗练 保存数据
function alienWeaponStoneVoApi:requestWashStoneSave(callback,stoneId,skillId,skillValue)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	socketHelper:alienStoneWashSave(onRequestEnd,stoneId,skillId,skillValue)
end

-- 商店购买
function alienWeaponStoneVoApi:requestShopBuy(callback,itemId,num,bType,price)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback(sData.data.reward)
			end
		end
	end
	socketHelper:alienStoneShopBuy(onRequestEnd,itemId,num,bType,price)
end

-- 一键镶嵌
function alienWeaponStoneVoApi:requestEquipOneKey(callback,wID)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	socketHelper:alienStoneEquipOneKey(onRequestEnd,wID)
end

-- 一键卸下
function alienWeaponStoneVoApi:requestTakeOffOneKey(callback,wID)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	socketHelper:alienStoneTakeOffOneKey(onRequestEnd,wID)
end

-- 宝石分解
function alienWeaponStoneVoApi:requestSaleStone(callback,stoneTb)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback(sData.data.reward)
			end
		end
	end
	socketHelper:alienStoneSaleStone(onRequestEnd,stoneTb)
end

------------------------ Show Dialog ------------------------

-- 显示宝石主界面
function alienWeaponStoneVoApi:showAlienStoneDialog(layerNum)
	local function requestCallBack()
		require "luascript/script/game/scene/gamedialog/alienStone/alienWeaponStoneDialog"
	    local td=alienWeaponStoneDialog:new()
		local tbArr={getlocal("aw_stone_equip"),getlocal("alienWeapon_compose"),getlocal("aw_stone_wash"),getlocal("market")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("aw_stone"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	alienWeaponStoneVoApi:requestInit(requestCallBack)
end

-- 显示宝石详情小面板
function alienWeaponStoneVoApi:showStoneInfoSmallDialog(layerNum,oType,stoneVo,wID)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneInfoSmallDialog"
    local rebelSmallDialog=alienStoneInfoSmallDialog:new(oType,stoneVo,wID)
    rebelSmallDialog:init(layerNum+2)
end

-- 显示一键合成小面板
function alienWeaponStoneVoApi:showStoneComposeSmallDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneComposeSmallDialog"
    local rebelSmallDialog=alienStoneComposeSmallDialog:new()
    rebelSmallDialog:init(layerNum)
end

-- 显示宝石分解小面板
function alienWeaponStoneVoApi:showStoneSaleSmallDialog(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneSaleSmallDialog"
    local rebelSmallDialog=alienStoneSaleSmallDialog:new()
    rebelSmallDialog:init(layerNum,callback)
end

-- 显示宝石分解预计获得的小面板
function alienWeaponStoneVoApi:showStoneSaleRewardSmallDialog(layerNum,stive,crystal,callback)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneSaleRewardSmallDialog"
    local rebelSmallDialog=alienStoneSaleRewardSmallDialog:new()
    rebelSmallDialog:init(layerNum,stive,crystal,callback)
end

-- 显示宝石共振效果小面板
function alienWeaponStoneVoApi:showStoneBuffSmallDialog(layerNum,wIdx)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneBuffSmallDialog"
    local rebelSmallDialog=alienStoneBuffSmallDialog:new()
    rebelSmallDialog:init(layerNum,wIdx)
end

-- 显示宝石一键合成后显示获得宝石的小面板
function alienWeaponStoneVoApi:showStoneComposeRewardSmallDialog(layerNum,stoneTb,showPrompt,reward)
	require "luascript/script/game/scene/gamedialog/alienStone/alienStoneComposeRewardSmallDialog"
    local rebelSmallDialog=alienStoneComposeRewardSmallDialog:new()
    rebelSmallDialog:init(layerNum,stoneTb,showPrompt,reward)
end

-- 是否开启异星宝石功能
function alienWeaponStoneVoApi:checkFuncOpen()
	if base.alienStoneSwitch==1 and playerVoApi:getPlayerLevel()>=alienStoneCfg.others.unlocklevel then
		return true
	else
		return false
	end 
end

function alienWeaponStoneVoApi:checkFuncShow()
	if base.alienStoneSwitch==1 and playerVoApi:getPlayerLevel()>=alienStoneCfg.others.showlevel then
		return true
	end
	return false
end

-- 获取可消耗掉的宝石数量，装备中的不算
function alienWeaponStoneVoApi:getStoneNumById(jId)
	local num = 0
	local stoneTb = self:getStoneExceptEquip()
	for k,v in pairs(stoneTb) do
		if v.id==jId then
			num = v.num
			do break end
		end
	end
	return num
end

-- 修改宝石数量，如果为0，移除掉
function alienWeaponStoneVoApi:changeStoneNumById(jId,num)
	local sIdx = self.stoneIndexMap[jId]
	if sIdx and self.allStoneData[sIdx] then
		self.allStoneData[sIdx].num = self.allStoneData[sIdx].num + num
		if self.allStoneData[sIdx].num<=0 then
			table.remove(self.allStoneData,sIdx)
		end
	else
		for k,v in pairs(self.allStoneData) do
			if v.tid~=nil then
			else
				if v.id==jId then
					self.allStoneData[k].num = self.allStoneData[k].num + num
					if self.allStoneData[k].num<=0 then
						table.remove(self.allStoneData,k)
						do break end
					end
				end
			end
		end
	end
end

function alienWeaponStoneVoApi:getBagNumForItem(item)
	local alienWeaponStoneTb=self:getAllStone() or {}
	for k,v in pairs(alienWeaponStoneTb) do
		if v.id==item.key then
			return v.num
		end
	end
	return 0
end

-- 获取此武器上的宝石加成
function alienWeaponStoneVoApi:getStoneAttUpToWeapon(wID)
	local stoneTb = self:getEquipStone(wID)
	local bRet = {}
	if stoneTb then
		for k,v in pairs(stoneTb) do
			local vo = self:getStoneVoById(v)
			if vo then
				local attCfg = alienStoneCfg.main[vo.id]
				if attCfg then
					for kk,vv in pairs(attCfg.attUp) do
						if vv>0 then
							if bRet[kk] then
								bRet[kk] = bRet[kk] + vv
							else
								bRet[kk] = vv
							end
						end
					end
					-- 10级宝石额外加成
					if attCfg.level>=10 then
						local cfg = alienStoneCfg.skill[vo.s]
						if cfg.attr~="slv" then
							if bRet[cfg.attr] then
								bRet[cfg.attr] = bRet[cfg.attr] + vo.e
							else
								bRet[cfg.attr] = vo.e
							end
						end
					end
				end
			end
		end
	end
	return bRet
end


