alienWeaponVoApi=
{
	fbag=nil,				--异星武器碎片背包,格式{f1=fVo,f2=fVo,f3=fVo,碎片ID=碎片vo}
	weaponBag=nil,			--异星武器背包,格式{w1=weaponVo,w2=weaponVo,w3=weaponVo,武器ID=武器vo}
	weaponWear=nil,			--异星武器装配信息,格式{weaponId,weaponId,weaponId,装配位置=装配武器ID}
	weaponWearChange = nil, --记录变化的装配信息,格式同上
	props=nil,				--其他相关道具的数目,格式{p1=1,p2=2,p3=3,道具ID=道具数量}
    exp = nil,--武器升级所需经验总量
    y1 = nil,--碎片粉末数量

	mainDialog=nil, --武器主面板
	detailDialog=nil,--详细面板
	upgradeDialog=nil,--升级面板
	bgDialog = nil, --仓库面板

	init = nil,--是否初始化	
}

--——————————————————————数据管理————————————————————————————
function alienWeaponVoApi:clear()
	if self.fbag then
		for k,v in pairs(self.fbag) do
			self.fbag[k]=nil
		end
	end
	self.fbag=nil

	if self.weaponBag then
		for k,v in pairs(self.weaponBag) do
			self.weaponBag[k]=nil
		end
	end
	self.weaponBag=nil

	if self.weaponWear then
		for k,v in pairs(self.weaponWear) do
			self.weaponWear[k]=nil
		end
	end
	self.weaponWear=nil
	self.weaponWearChange = nil

    if self.props then
		for k,v in pairs(self.props) do
			self.props[k]=nil
		end
	end
	self.props={}

	self.exp = nil
	self.y1 = nil

	self.init = nil

	self.mainDialog=nil --武器主面板
	self.detailDialog=nil--详细面板
	self.upgradeDialog=nil--升级面板
	self.bgDialog = nil --仓库面板
end

-- --从后台获取所有异星武器相关的信息
function alienWeaponVoApi:refreshData(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
		end
	end
	-- socketHelper:alienWeaponAddDataForTest(nil,{af11=888,af12=888,af13=888,af14=888,af17=888,af18=888,af19=88,af20=88},{ap1=999,ap2=999,ap3=999,ap4=999,ap5=999},999999,onRequestEnd)
	socketHelper:alienWeaponAddDataForTest(nil,nil,nil,999999,onRequestEnd)
end

--刷新异星武器数据
function alienWeaponVoApi:onRefreshData(data)
    if self.init == nil then	
		self.fbag={}--碎片
		self.weaponBag={}--武器背包
		self.weaponWear={0,0,0,0,0,0}--已装配的武器
		self.props={}--材料等其他道具
		self.exp=0--武器升级经验池
		self.y1=0--粉末数量
		self.init = true
	end

	if data ~= nil then
		if(data.fragment~=nil)then
			self.fbag={}--碎片
			require "luascript/script/game/gamemodel/alienWeapon/alienWeaponFragmentVo"
            for k,v in pairs(data.fragment) do
				local fVo=alienWeaponFragmentVo:new()
				fVo:initWithData(k,v)
				self.fbag[k] = fVo
			end
		end
		if(data.props~=nil)then
			self.props={}--材料等其他道具
			for k,v in pairs(data.props) do
				self.props[k]=tonumber(v)
			end
		end
		if(data.used~=nil)then
			self.weaponWear={0,0,0,0,0,0}--已装配的武器
			for k,v in pairs(data.used) do
				if v then
					self.weaponWear[k]=v
				end
			end
		end
		if(data.info~=nil)then
			self.weaponBag={}--武器背包
			require "luascript/script/game/gamemodel/alienWeapon/alienWeaponVo"
			for k,v in pairs(data.info) do
				local weaponVo=alienWeaponVo:new()
				weaponVo:initWithData(k,v)
				self.weaponBag[k]=weaponVo
			end
		end
		if data.exp ~= nil then
			self.exp = tonumber(data.exp)
		end
		if data.y1 ~= nil then
			self.y1 = tonumber(data.y1)
		end
		if data.trade then
			local sData = {alienweapon=data}
			alienWeaponTradeVoApi:syncData(sData)
			-- alienWeaponTradeVoApi:initTradeData(data.trade)
		end
	end

	if self.weaponWearChange == nil then
		self:resetWear()
	end
	return true
end

function alienWeaponVoApi:addWeaponOrFragment(id,num,wLv,wsLv)
	if id and num then
		if id=="exp" then
			if self.exp == nil then
				self.exp = num
			else
				self.exp = self.exp + num
			end
		elseif id=="y1" then
			if self.y1 == nil then
				self.y1 = num
			else
				self.y1 = self.y1 + num
			end
		else
			local type=string.sub(id,1,2)
			if type=="aw" then
				local weaponCfg = self:getWeaponCfgById(id)
				if weaponCfg then
					local fCfg = alienWeaponCfg.fragmentList[weaponCfg.fragment]
					if fCfg and fCfg.cost then
						if self.weaponBag[id] == nil then
							require "luascript/script/game/gamemodel/alienWeapon/alienWeaponVo"
							local weaponVo=alienWeaponVo:new()
							if wLv == nil then
								wLv = 0
							end
							if wsLv == nil then
								wsLv = 0
							end
							weaponVo:initWithData(id,{wLv,wsLv})
							self.weaponBag[id] = weaponVo
							if num > 1 then
								self:addWeaponOrFragment(weaponCfg.fragment,(num - 1)*fCfg.cost)
							end
						else
				            self:addWeaponOrFragment(weaponCfg.fragment,num*fCfg.cost)
						end
					end
				end
			elseif type=="af" then
				local fCfg = alienWeaponCfg.fragmentList[id]
				if fCfg then
					if self.fbag[id] == nil then
						require "luascript/script/game/gamemodel/alienWeapon/alienWeaponFragmentVo"
						local fVo=alienWeaponFragmentVo:new()
						fVo:initWithData(id,num)
						self.fbag[id] = fVo
					else
						self.fbag[id].num = tonumber(self.fbag[id].num) + num
					end
				end
			elseif type=="ap" then
				local pcfg = self:getPropCfgById(id)
				if pcfg then
					if self.props[id] == nil then
						self.props[id] = num
					else
						self.props[id] = tonumber(self.props[id]) + num
					end
				end
			end
		end
	end
end

function alienWeaponVoApi:resetWear()
	if self.weaponWearChange == nil then
		self.weaponWearChange = {0,0,0,0,0,0}
	end
	for k,v in pairs(self.weaponWear) do
		self.weaponWearChange[k] = v
	end
end

--根据ID获得武器配置
function alienWeaponVoApi:getWeaponCfgById(wID)
	return alienWeaponCfg.weaponList[wID]
end

function alienWeaponVoApi:formatAttUp(data,nameAndPic)
	local showList = {}
	local index = 1
	local pic,name
	for k,v in pairs(data) do
		if nameAndPic == true then
			if k == "maxhp" then--血量
				pic = "pro_ship_life.png"
				name = "tankBlood"
			elseif k == "dmg" then--攻击
				pic = "pro_ship_attack.png"
				name = "tankAtk"
			elseif k == "accuracy" then--命中
				pic = "skill_01.png"
				name = "sample_skill_name_101"
			elseif k == "evade" then--机动
				pic = "skill_02.png"
				name = "sample_skill_name_102"
			elseif k == "crit" then--暴击
				pic = "skill_03.png"
				name = "sample_skill_name_103"
			elseif k == "armor" then--防护
				pic = "attributeArmor.png"
				name = "accessory_prop_name_2"
			elseif k == "anticrit" then--装甲
				pic = "skill_04.png"
				name = "sample_skill_name_104"
			elseif k == "arp" then--击破
				pic = "attributeARP.png"
				name = "accessory_prop_name_1"
			elseif k == "first" then--先手值
				pic = "buffIcon_firstValue.png"
				name = "property_first"
			elseif k == "critDmg" then--暴伤
				pic = "skill_110.png"
				name = "property_critDmg"
			elseif k == "decritDmg" then--韧性
				pic = "skill_111.png"
				name = "property_decritDmg"
			end
			showList[index]={k,v,pic,name}
		else
			showList[index]={k,v}
		end
		index = index + 1
	end
	return showList
end

function alienWeaponVoApi:getWeaponAttUpCfgById(wID,nameAndPic)
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponCfg and weaponCfg.attUp then
		return self:formatAttUp(weaponCfg.attUp,nameAndPic)
	end
	return nil
end

--根据ID获得武器碎片配置
function alienWeaponVoApi:getWeaponFragmentCfgById(fID,needWeaponCfg)
	local fCfg = alienWeaponCfg.fragmentList[fID]
    if fCfg.weaponId == nil or needWeaponCfg == false then
        return fCfg,nil
    end

    local weaponCfg = self:getWeaponCfgById(fCfg.weaponId)
    return fCfg,weaponCfg
end

function alienWeaponVoApi:getWeaponVoById(wID)
	if self.weaponBag and self.weaponBag[wID] then
		return  self.weaponBag[wID]
	end
	return nil
end

function alienWeaponVoApi:getWeaponFragmentNumById(fID)
	if self.fbag then
		local fVo = self.fbag[fID]
		if fVo then
		    return  fVo.num
		end
	end
	return 0
end

--得到当前的升级经验值
function alienWeaponVoApi:setExp(exp)
	self.exp = exp
end

--得到当前的升级经验值
function alienWeaponVoApi:getExp()
	if self.exp then
		return self.exp
	end
	return 0
end

-- 获取异星武器可提升的最高等级
function alienWeaponVoApi:weaponUpgradeMaxLv(wID)
	local weaponCfg = self:getWeaponCfgById(wID)
	local upgradeNeedExpCfg = alienWeaponCfg.levelupexp[weaponCfg.color]
	local maxLv = alienWeaponCfg.initLvLimit

	-- b89 提升异星武器可升级等级上限
	local num = G_addBuff("b89") or 0
	maxLv = maxLv + num

	local limitType = 0--当前升级最大等级的限制类型，0 是配置最大等级 1受到强化等级限制，2收到玩家等级限制

	local playerLv=playerVoApi:getPlayerLevel()
	if playerLv < maxLv then
		maxLv = playerLv
		limitType = 2
	end
	return maxLv,limitType
end
--得到武器可以升的最大等级(upLv可以升级的最大等级，allExp升到最大级所需要的经验，oneNeedExp升1级所需要的经验)
function alienWeaponVoApi:canMaxUpLevel(wID)
	local weaponCfg = self:getWeaponCfgById(wID)
	local upgradeNeedExpCfg = alienWeaponCfg.levelupexp[weaponCfg.color]
	local weaponVo = self:getWeaponVoById(wID)
	local maxLv,limitType = self:weaponUpgradeMaxLv(wID)
	local currentLv = 0
	if weaponVo then
		currentLv = weaponVo.lv
	end

	if currentLv >= maxLv then
		return maxLv,limitType,nil,nil,nil
	end

	local upLv=0
	local currentExp = self:getExp()
	local oneNeedExp,allExp
	for i=currentLv+1,maxLv do
		local needExp = upgradeNeedExpCfg[i]
		if oneNeedExp == nil then
			oneNeedExp = needExp
		end

		if allExp == nil and currentExp >= needExp then
			allExp = needExp
			upLv = upLv + 1
		elseif allExp and currentExp >= (needExp + allExp) then
			allExp = allExp + needExp
            upLv = upLv + 1
		end
	end
	return maxLv,limitType,upLv,allExp,oneNeedExp
end

--得到强化等级达到sLv需要的武器等级
function alienWeaponVoApi:getAdvanceNeedLv(sLv)
	return alienWeaponCfg.strengWeaponLimit[sLv]
end

--得到武器可以强化的最大等级(lvLimit 是否加入等级限制)
function alienWeaponVoApi:weaponAdvanceMaxLv(wID,lvLimit)
	local weaponCfg = self:getWeaponCfgById(wID)
	local limitType = 0

	local advanceNeedCfg = alienWeaponCfg.levelStreng[weaponCfg.color]
	local maxLv = 0

	if lvLimit == true then
		local weaponVo = self:getWeaponVoById(wID)
		for i=1,SizeOfTable(alienWeaponCfg.strengWeaponLimit) do
			if weaponVo.lv >= tonumber(alienWeaponCfg.strengWeaponLimit[i]) then
	           maxLv = i
	           limitType = 2
			end
		end
		if maxLv > SizeOfTable(advanceNeedCfg) then
			maxLv = SizeOfTable(advanceNeedCfg)
		end
	else
		maxLv = SizeOfTable(advanceNeedCfg)
	end

	local playerLv=playerVoApi:getPlayerLevel()
	if playerLv < maxLv then
		maxLv = playerLv
		limitType = 1
	end

	return maxLv,limitType
end

--武器是否可以进阶
function alienWeaponVoApi:checkIfCanAdvance(wID,sLv)
	local maxLv = self:weaponAdvanceMaxLv(wID,true)
	if sLv == nil then
		local weaponVo = self:getWeaponVoById(wID)
		if weaponVo then
			sLv = weaponVo.sLv
		end
	end
	if sLv and sLv < maxLv then
		local advanceCost,advanceCostNum = self:getAdvanceCost(wID,sLv)
		if advanceCost then
			advanceCost = FormatItem(advanceCost)
			for k,v in pairs(advanceCost) do
				if v.num < advanceCostNum[v.key] then
					return false,1
				end
			end
			return true
		end
	end
	return false,2
end



--获取某装备的某种属性加成
function alienWeaponVoApi:getAttValueByType(wID,valueType,weaponVo)
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponVo == nil then
	    weaponVo = self:getWeaponVoById(wID)
	end
	local baseValue = weaponCfg.attUp[valueType] or 0
	if weaponVo then
			-- 当前属性=初始属性+等级*等级属性+强化等级*强化属性
		local lvAdd = alienWeaponCfg.attLevelUp[weaponCfg.color][valueType]
		local sLvAdd = alienWeaponCfg.attStrengLevel[weaponCfg.color][valueType]
		local finalAdd = baseValue + weaponVo.lv * lvAdd + weaponVo.sLv * sLvAdd
		return finalAdd,baseValue
	end
	return baseValue
end

-- 添加宝石属性到异星武器的属性面板
function alienWeaponVoApi:getStoneAttUpByWID(wID,tb)
  local bRet = tb
  -- 宝石共振效果 在基础值上加成
  local buffLv = alienWeaponStoneVoApi:getStoneBuffLevel(wID)
  if buffLv>0 then
    local effect = alienWeaponStoneVoApi:getStoneBuffEffect()
    for k,v in pairs(bRet) do
      bRet[k] = bRet[k] * (1 + effect[buffLv])
    end
  end
  -- 宝石效果 直接加
  local stoneAddTb = alienWeaponStoneVoApi:getStoneAttUpToWeapon(wID)
  for k,v in pairs(stoneAddTb) do
    if bRet[k] then
      bRet[k] = bRet[k] + v
    else
      bRet[k] = v
    end
  end
  return bRet
end

--得到某武器的强度(isNextLv是否是下一个等级isNextSlv是否是下一个进阶等级)
function alienWeaponVoApi:getWeaponStrong(wID,weaponVo,isNextLv,isNextSlv)
	local strong = 0
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponVo == nil then
	    weaponVo = self:getWeaponVoById(wID)
	end
	local value,addStrong
	for k,v in pairs(weaponCfg.attUp) do
		if k == "arp" or k == "armor" then
			value = 1
		elseif k == "dmg" or k == "maxhp" then
			value = 200
		else
			value = 800
		end
		addStrong = nil
		if isNextLv == true then
			addStrong = self:getAttValueByTypeNextLv(wID,k,weaponVo)
		elseif isNextSlv == true then
			addStrong = self:getAttValueByTypeNextSLv(wID,k,weaponVo)
		else
			addStrong = self:getAttValueByType(wID,k,weaponVo)
	    end
	    
		if addStrong == nil then
			addStrong = 0
		end
		strong = strong + addStrong * value
	end
	return math.ceil(strong)
end

--获取某装备的某种属性下一个等级可得加成
function alienWeaponVoApi:getAttValueByTypeNextLv(wID,valueType,weaponVo)
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponVo == nil then
	    weaponVo = self:getWeaponVoById(wID)
	end
	local baseValue = weaponCfg.attUp[valueType] or 0

	local maxLv = self:weaponUpgradeMaxLv(wID)

	if weaponVo  and weaponVo.lv < maxLv then
			-- 当前属性=初始属性+等级*等级属性+强化等级*强化属性
		local lvAdd = alienWeaponCfg.attLevelUp[weaponCfg.color][valueType]
		local sLvAdd = alienWeaponCfg.attStrengLevel[weaponCfg.color][valueType]
		local finalAdd = baseValue + (weaponVo.lv + 1) * lvAdd + weaponVo.sLv * sLvAdd
		return finalAdd
	end
	return nil
end

--获取某装备的某种属性下一个进阶等级可得加成
function alienWeaponVoApi:getAttValueByTypeNextSLv(wID,valueType,weaponVo)
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponVo == nil then
	    weaponVo = self:getWeaponVoById(wID)
    end
	local baseValue = weaponCfg.attUp[valueType] or 0

	local maxLv = self:weaponAdvanceMaxLv(wID)

	if weaponVo and weaponVo.sLv < maxLv then
			-- 当前属性=初始属性+等级*等级属性+强化等级*强化属性
		local lvAdd = alienWeaponCfg.attLevelUp[weaponCfg.color][valueType]
		local sLvAdd = alienWeaponCfg.attStrengLevel[weaponCfg.color][valueType]
		local finalAdd = baseValue + weaponVo.lv * lvAdd + (weaponVo.sLv + 1) * sLvAdd
		return finalAdd
	end
	return nil
end

--武器进阶所需要的道具
function alienWeaponVoApi:getAdvanceCost(wID,sLv)
	local weaponCfg = self:getWeaponCfgById(wID)
	if weaponCfg and weaponCfg.stuff then
		local advanceNeedCfg = alienWeaponCfg.levelStreng[weaponCfg.color][sLv + 1]
		local costCfg = {}
		local costNumCfg = {}
		local index = 1
		if advanceNeedCfg.af then
			local tb = {}
            tb[weaponCfg.fragment] = alienWeaponVoApi:getWeaponFragmentNumById(weaponCfg.fragment)--拥有数量
            tb["index"] = index
            table.insert(costCfg,tb)
            costNumCfg[weaponCfg.fragment] = tonumber(advanceNeedCfg.af)--需要的数量
            index = 2
		end
        
        local valueLen = SizeOfTable(advanceNeedCfg.stuff)
		local len = SizeOfTable(weaponCfg.stuff)
		for i=1,len do
			if i <= valueLen then
				local tb = {}
				tb[weaponCfg.stuff[i]] = alienWeaponVoApi:getWeaponPropNumById(weaponCfg.stuff[i])--拥有数量
				tb["index"] = index
				table.insert(costCfg,tb)
				costNumCfg[weaponCfg.stuff[i]] = tonumber(advanceNeedCfg.stuff[i])--需要的数量
				index = index + 1
			end
		end
		return {aw=costCfg},costNumCfg
	end
	return nil
end

--得到兑换材料列表
function alienWeaponVoApi:getShopListCfg()
	local showList = {}
	for k,v in pairs(alienWeaponCfg.alienWeaponShop) do
		showList[v.index] = k
	end
	return showList
end

function alienWeaponVoApi:getShopCfgById(pID)
	return alienWeaponCfg.alienWeaponShop[pID]
end

--得到材料列表
function alienWeaponVoApi:getPropListCfg()
	local showList = {}
	local index = 1
	for k,v in pairs(alienWeaponCfg.propCfg) do
		showList[index] = k
		index = index + 1
	end
	return showList
end

function alienWeaponVoApi:getPropCfgById(pID)
	return alienWeaponCfg.propCfg[pID]
end

function alienWeaponVoApi:getWeaponPropNumById(pID)
	if self.props then
		return tonumber(self.props[pID] or 0)
	end
	return 0
end

--获取碎片分解所得碎片粉末y1的数量
function alienWeaponVoApi:getWeaponResource()
	if self.y1 then
		return self.y1
	end
	return 0
end

--获取碎片分解产物(fID分解碎片ID,fNum分解碎片数量)
function alienWeaponVoApi:getDeComposeProducts(fID,fNum)
	local fCfg,weaponCfg = self:getWeaponFragmentCfgById(fID)
	if weaponCfg then
		if fNum == nil then
			fNum = self:getWeaponFragmentNumById(fID)
		end
		local productCfg = alienWeaponCfg.resolveAlienWeaponFragment[weaponCfg.color]
		local products = {}
		for k,v in pairs(productCfg) do
		 	products[k] = math.floor(tonumber(v) * fNum)
		end
		return FormatItem({aw=products})
	end
	return nil
end

--获取武器分解产物(wID分解武器ID)
function alienWeaponVoApi:getWeaponDeComposeProducts(wID)
	local weaponCfg = self:getWeaponCfgById(wID)
	local weaponVo = self:getWeaponVoById(wID)
	if weaponCfg and weaponVo then
		local products = {}
		if weaponVo.lv > 0 then
			local expCfg = alienWeaponCfg.levelupexp[weaponCfg.color]
			local costNum = 0
			for i=1,weaponVo.lv do
				costNum = costNum + expCfg[i]
			end
			products["exp"] = math.floor(costNum * alienWeaponCfg.returnProportion)
		end
        local advanceCostAfNum = 0
		if weaponVo.sLv > 0 then
            local advanceCostApTb = weaponCfg.stuff
            local costNumCfg = alienWeaponCfg.levelStreng[weaponCfg.color]
            local advanceCostApNumTb = {}
            for k,v in pairs(advanceCostApTb) do
            	advanceCostApNumTb[k] = {v,0}
            end
            for i=1,weaponVo.sLv do
            	for k2,v2 in pairs(costNumCfg[i].stuff) do
            		advanceCostApNumTb[k2][2] = advanceCostApNumTb[k2][2] + v2
            	end
            	advanceCostAfNum = advanceCostAfNum + costNumCfg[i].af
            end
            for k3,v3 in pairs(advanceCostApNumTb) do
            	products[v3[1]] =  math.floor(v3[2] * alienWeaponCfg.returnProportion)
            end
		end
		local fCfg = self:getWeaponFragmentCfgById(weaponCfg.fragment,false)
		if fCfg and fCfg.cost then
			advanceCostAfNum = advanceCostAfNum + fCfg.cost
		end

		if advanceCostAfNum > 0 then
			products[weaponCfg.fragment] = math.floor(advanceCostAfNum * alienWeaponCfg.returnProportion)
		end
		return {aw=products} 
	end
	return nil
end
--——————————————————————玩家操作管理————————————————————————————
--碎片合成
function alienWeaponVoApi:fragmentCompose(fID,callback,layerNum)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
			if self.bgDialog then
				self.bgDialog:refresh(2)
			end
			if self.mainDialog then
				self.mainDialog:refresh(2)
			end
			local fCfg = self:getWeaponFragmentCfgById(fID)
			self:composeShowReward(fCfg.weaponId,layerNum+1)
		end
	end
	socketHelper:alienWeaponCompose(fID,onRequestEnd)
end


--碎片分解(deNum 分解数量)
function alienWeaponVoApi:fragmentDeCompose(fID,deNum,callback)
	local products = self:getDeComposeProducts(fID,deNum)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
			if self.bgDialog then
				self.bgDialog:refresh(1)
			end
			if products then
                G_showRewardTip(products,true)
			end
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_deCompose_success"),30)
		end
	end
	socketHelper:alienWeaponFragmentDeCompose(fID,deNum,onRequestEnd)
end

--交换两个武器的位置
function alienWeaponVoApi:exchangeWeapons(p1,p2)
	local tempTab = self.weaponWearChange
    local tab1 = G_clone(tempTab[p1])
    tempTab[p1] = tempTab[p2]
    tempTab[p2] = tab1
end

--脱掉某位置已装配的武器
function alienWeaponVoApi:takeOffWeapon(pos)
	self.weaponWearChange[pos] = 0
end

--某位置装配武器
function alienWeaponVoApi:wearWeapon(pos,wID)
	self.weaponWearChange[pos] = wID
end


--武器升级(addLv 增加的等级)
function alienWeaponVoApi:weaponUpgrade(wID,addLv,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
			if self.upgradeDialog then
				self.upgradeDialog:refresh()
			end
			if self.detailDialog then
				self.detailDialog:refresh()
			end
			if self.mainDialog then
				self.mainDialog:refresh(1)
			end
		end
	end
	socketHelper:alienWeaponUpgrade(wID,addLv,onRequestEnd)
end


--武器进阶
function alienWeaponVoApi:weaponAdvance(wID,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
			if self.upgradeDialog then
				self.upgradeDialog:refresh()
			end
			if self.detailDialog then
				self.detailDialog:refresh()
			end
			if self.mainDialog then
				self.mainDialog:refresh(1)
			end
		end
	end
	socketHelper:alienWeaponAdvance(wID,onRequestEnd)
end

--武器分解
function alienWeaponVoApi:weaponDeCompose(wID,callback)
	local products = self:getWeaponDeComposeProducts(wID)
	if products then
		products = FormatItem(products)
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if(callback~=nil)then
				callback()
			end
			if self.mainDialog then
				self.mainDialog:refresh(3)
			end
			if products then
	            G_showRewardTip(products, true)
	        end
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_wDeCompose_success"),30)
		end
	end
	socketHelper:alienWeaponDeCompose(wID,onRequestEnd)
end

--材料兑换
function alienWeaponVoApi:exchangeProp(pID,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			local propCfg = alienWeaponVoApi:getShopCfgById(pID)
            if propCfg then
                local reward = FormatItem(propCfg.reward)[1]
                G_addPlayerAward(reward.type,reward.key,reward.id,reward.num)
            end
			if(callback~=nil)then
				callback()
			end
			if self.bgDialog then
				self.bgDialog:refresh(3)
			end
		end
	end
	socketHelper:alienWeaponExchange(pID,onRequestEnd)
end

-- 异星武器碎片批量分解接口
function alienWeaponVoApi:weaponResolve(colorTb,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.alienweapon then
				self:onRefreshData(sData.data.alienweapon)
			end

			if self.bgDialog then
				self.bgDialog:refresh(1)
			end
			if refreshCalback then
				refreshCalback()
			end
		end
	end
	socketHelper:alienWeaponResolve(colorTb, callback)
end

function alienWeaponVoApi:checkIfWearChanged()
	if self.weaponWearChange and self.weaponWear then
		local request = false
		for i=1,6 do
			if self.weaponWearChange[i] ~= self.weaponWear[i] then
				request = true--玩家更改了装配信息，且装配信息与服务器保存的不一致
				break
			end
		end
		return request
	end
	return false
end
--更新装配武器
function alienWeaponVoApi:updateWear(callback)
	if self.weaponWearChange then
		local request = self:checkIfWearChanged()
		if request == true then
			local function onRequestEnd(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					self:resetWear()
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_weaponEquip_success"),30)
					if(callback~=nil)then
						callback()
					end
				end
			end
			socketHelper:alienWeaponWear(self.weaponWearChange,onRequestEnd)
			self:resetWear()--这里重置是为了防止请求发送不成功
		end
	end
end
--——————————————————————显示相关————————————————————————————

function alienWeaponVoApi:getWeaponBookListForShow()
	local showList = {}
	for k,v in pairs(alienWeaponCfg.weaponList) do
		if v.show == 1 then
			table.insert(showList,k)
		end
	end
	local function sortFunc(a,b)
		local aCfg = alienWeaponCfg.weaponList[a]
		local bCfg = alienWeaponCfg.weaponList[b]
		if aCfg.color == bCfg.color then
			local aId = tonumber(string.sub(a,3))
			local bId = tonumber(string.sub(b,3))

			if aCfg.color == 5 then -- 橙色的id越大越靠前
				return aId > bId
			else
				return aId < bId
			end
		else
			return aCfg.color > bCfg.color
		end
	end
	table.sort(showList,sortFunc)
	return showList
end

--获取武器展示列表
function alienWeaponVoApi:getWeaponListForShow()
	local showList = {}
	if self.weaponBag then
		for k,v in pairs(self.weaponBag) do
			table.insert(showList,v)
		end
	end
	local function sortFunc(a,b)
		local aCfg = self:getWeaponCfgById(a.id)
		local bCfg = self:getWeaponCfgById(b.id)
		if aCfg and bCfg then
			if aCfg.color == bCfg.color then
				local aStrong = self:getWeaponStrong(a.id)
				local bStrong = self:getWeaponStrong(b.id)
				return aStrong > bStrong
			else
				return aCfg.color > bCfg.color
			end
		end
		return false
	end
	table.sort(showList,sortFunc)
	return showList
end
function alienWeaponVoApi:checkIfWeared(wID)
	for i=1,6 do
		if self.weaponWearChange and self.weaponWearChange[i] ~= 0 and self.weaponWearChange[i] == wID then
            return true
		end
	end
	return false
end

function alienWeaponVoApi:getWeaponListNotWeared()
	local showList = {}
	if self.weaponBag then
		for k,v in pairs(self.weaponBag) do
			local wear = self:checkIfWeared(v.id)
			if wear == false then
				table.insert(showList,v)
			end
		end
	end
	local function sortFunc(a,b)
		local aCfg = self:getWeaponCfgById(a.id)
		local bCfg = self:getWeaponCfgById(b.id)
		if aCfg and bCfg then
			if aCfg.color == bCfg.color then
				local aStrong = self:getWeaponStrong(a.id)
				local bStrong = self:getWeaponStrong(b.id)
				return aStrong > bStrong
			else
				return aCfg.color > bCfg.color
			end
		end
		return false
	end
	table.sort(showList,sortFunc)
	return showList
end

--获取最大战力的武器队列
function alienWeaponVoApi:getBestWeapons()
	local showList = self:getWeaponListForShow()

	local function sortTb(a,b)
	    if a.id and b.id then
		    local aStrong = self:getWeaponStrong(a.id)
		    local bStrong = self:getWeaponStrong(b.id)
	        return aStrong>bStrong
	    end
	    return false
    end
    table.sort(showList,sortTb)
    
    local resultTb={}
    for k,v in pairs(showList) do
        if k<=6 then
        	resultTb[k]=v
        end
    end

    return resultTb
end

--isShowHad已经拥有响应武器的碎片是否显示
function alienWeaponVoApi:getWeaponFragmentListForShow(isShowHad)
	local showList = {}
	if self.fbag then
		for k,v in pairs(self.fbag) do
			if isShowHad == nil or isShowHad == true then
				table.insert(showList,v)
			else
				local fCfg,weaponCfg = self:getWeaponFragmentCfgById(v.id)
				if fCfg and weaponCfg then
					local weaponVo = self:getWeaponVoById(fCfg.weaponId)
					if weaponVo == nil then
						table.insert(showList,v)
					end
				end
			end
		end
	end
	local function sortFunc(a,b)
		local afCfg,aweaponCfg = self:getWeaponFragmentCfgById(a.id)
		local bfCfg,bweaponCfg = self:getWeaponFragmentCfgById(b.id)
		if aweaponCfg and bweaponCfg then
			if aweaponCfg.color == bweaponCfg.color then
				return a.num > b.num
			else
				return aweaponCfg.color > bweaponCfg.color
			end
		end
		return false
	end
	table.sort(showList,sortFunc)
	return showList
end

--获取某位置的武器装配信息  positionIndex 装配位置（1~6）
function alienWeaponVoApi:getWeaponWearForShow(positionIndex)
	if self.weaponWearChange then
		return self.weaponWearChange[positionIndex]
	end
	return nil
end



--获取武器Icon(id 武器ID noMsg 没有名字、强度、等级等信息)
function alienWeaponVoApi:getWeaponIcon(id,callback,noMsg,iconBgName,showStone)
	-- 武器配置
    local weaponCfg = self:getWeaponCfgById(id)
    local weaponVo = self:getWeaponVoById(id)
    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback("aw"..tag)
        end
    end
    local bgName = "alienWeapon_bgColor1.png"
    if weaponCfg then
        bgName = "alienWeapon_bgColor"..weaponCfg.color..".png"
    end
    if iconBgName then
        bgName = iconBgName
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack) --LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",CCRect(50, 50, 10, 10),clickCallBack)
    -- iconBg:setContentSize(CCSizeMake(150,150))
    iconBg:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
    iconBg:setTag(tonumber(string.sub(id,3)))

    local iconName = self:getWeaponPicById(id)
    -- 装备的icon
    local icon = CCSprite:createWithSpriteFrameName(iconName)
    if icon == nil then
        icon =  CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
    end
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2+20))
    icon:setTag(11)
    iconBg:addChild(icon)

    if noMsg == nil and weaponVo then
    	local lvBg = CCSprite:createWithSpriteFrameName("alienWeapon_lvBg3.png")
    	if lvBg == nil then
    		lvBg = CCSprite:createWithSpriteFrameName("BlackBg.png")
    	end
	    lvBg:setAnchorPoint(ccp(0,1))
	    lvBg:setPosition(ccp(0,iconBg:getContentSize().height))
	    lvBg:setTag(22)
	    iconBg:addChild(lvBg)

	    local lvLb = GetTTFLabel(G_LV()..weaponVo.lv,G_t11)
	    lvBg:addChild(lvLb)
	    lvLb:setAnchorPoint(ccp(0.5,0.5))
	    lvLb:setPosition(ccp(30,lvBg:getContentSize().height/2))



	    -- 文字大小
	    local nameFontSize = 22
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	        nameFontSize = 20
	    end

	    -- 武器强度
	    local strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{self:getWeaponStrong(id)}),G_t11)
	    strongLb:setAnchorPoint(ccp(0.5,0))
	    strongLb:setPosition(ccp(iconBg:getContentSize().width/2, 10))
	    strongLb:setTag(33)
	    iconBg:addChild(strongLb)
	    -- strongLb:setColor(G_ColorRed)
	    

	    -- 武器名称
	    local nameStr = self:getWeaponName(id,weaponVo.sLv)
	    -- 武器名称
	    local weaponNameLb = GetTTFLabelWrap(nameStr,G_t11,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	    local  weaponNameY = 12 + strongLb:getContentSize().height + weaponNameLb:getContentSize().height/2
	    weaponNameLb:setAnchorPoint(ccp(0.5,0.5))
	    weaponNameLb:setPosition(ccp(iconBg:getContentSize().width/2,weaponNameY))
	    weaponNameLb:setTag(44)
	    iconBg:addChild(weaponNameLb,2)
	    weaponNameLb:setColor(self:getWeaponLbColorByCfg(weaponCfg.color))
	elseif 	noMsg == true then
		local lbColor = self:getWeaponLbColorByCfg(weaponCfg.color)
		-- 是否拥有
		local str
		if weaponVo then
			str = getlocal("alienWeapon_book_had")
		else
			str = getlocal("alienWeapon_book_noHad")
			icon:setColor(G_ColorGray)
		end
	    local hadLb = GetTTFLabel(str,G_t11)
	    hadLb:setAnchorPoint(ccp(0.5,0))
	    hadLb:setPosition(ccp(iconBg:getContentSize().width/2, 10))
	    iconBg:addChild(hadLb)
	    hadLb:setColor(lbColor)
		-- 武器名称
	    local nameStr = self:getWeaponName(id)
	    -- 武器名称
	    local weaponNameLb = GetTTFLabelWrap(nameStr,G_t11,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	    local  weaponNameY = 12 + hadLb:getContentSize().height + weaponNameLb:getContentSize().height/2
	    weaponNameLb:setAnchorPoint(ccp(0.5,0.5))
	    weaponNameLb:setPosition(ccp(iconBg:getContentSize().width/2,weaponNameY))
	    weaponNameLb:setTag(44)
	    iconBg:addChild(weaponNameLb,2)
	    weaponNameLb:setColor(lbColor)
    end

    if showStone==true then
    	alienWeaponStoneVoApi:addStoneIconOnWeapon(iconBg,id,1)
    end

    return iconBg
end

--获取武器碎片Icon(id 武器碎片ID)
function alienWeaponVoApi:getWeaponFragmentIcon(fID,callback,setGray,iconBgName)
	-- 武器配置
    local fCfg,weaponCfg = self:getWeaponFragmentCfgById(fID)
    if fCfg == nil or weaponCfg == nil then
        return nil
    end 
    local weaponId = fCfg.weaponId
    local weaponVo = self:getWeaponVoById(weaponId)

    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback("af"..tag)
        end
    end
    local bgName = "alienWeapon_bgColor1.png"
    if weaponCfg then
        bgName = "alienWeapon_bgColor"..weaponCfg.color..".png"
    end
    if iconBgName then
        bgName = iconBgName
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack)
    iconBg:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
    iconBg:setTag(tonumber(string.sub(fID,3)))

    local iconName = self:getWeaponPicById(weaponId)
    local icon = CCSprite:createWithSpriteFrameName(iconName)
    if icon == nil then
        icon =  CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
    end
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2+20))
    icon:setTag(11)
    iconBg:addChild(icon)

    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
	fragmentSp:setAnchorPoint(ccp(0,1))
	fragmentSp:setPosition(ccp(10,iconBg:getContentSize().height-10))
	iconBg:addChild(fragmentSp)
    
    -- 文字大小
    local nameFontSize = G_t11
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        nameFontSize = 16
    end

    -- 装备名称
    local nameStr = self:getFragmentName(fID)
    -- 装备名称
    local fragmentNameLb = GetTTFLabelWrap(nameStr,G_t11,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    local fragmentNameY = 34 + fragmentNameLb:getContentSize().height/2
    fragmentNameLb:setAnchorPoint(ccp(0.5,0.5))
    fragmentNameLb:setPosition(ccp(iconBg:getContentSize().width/2,fragmentNameY))
    fragmentNameLb:setTag(33)
    iconBg:addChild(fragmentNameLb)

    fragmentNameLb:setColor(self:getWeaponLbColorByCfg(weaponCfg.color))
    
    local num = self:getWeaponFragmentNumById(fID)
    if weaponVo then
        local ownLb = GetTTFLabel(getlocal("alienWeapon_fragmentOwnNum",{num}),nameFontSize)
        ownLb:setAnchorPoint(ccp(0.5,0.5))
        ownLb:setPosition(ccp(iconBg:getContentSize().width/2,20))
        iconBg:addChild(ownLb)
    else
	    local composeCost = fCfg.cost
	    local per = num/composeCost
	    if per < 0 then
	    	per = 0
	    end

	    if per > 1 then
	    	per = 1
	    end
		AddProgramTimer(iconBg,ccp(iconBg:getContentSize().width/2,20),21,22,num.."/"..composeCost,"player_barBgGreen.png","player_barGreen.png",23,0.65,0.65,nil,22)
		local timerSpriteLv = iconBg:getChildByTag(21)
		timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
		timerSpriteLv:setPercentage(per * 100)
        
        if num >= composeCost then
        	local function nilFunc()
			end
	        local composeBg = LuaCCScale9Sprite:createWithSpriteFrameName("alienWeapon_composeBg.png",CCRect(26, 22, 1, 1),nilFunc)
	        composeBg:setAnchorPoint(ccp(0.5,0.5))
	        composeBg:setPosition(ccp(iconBg:getContentSize().width/2,85))
	        iconBg:addChild(composeBg)

	        local composeLb = GetTTFLabel(getlocal("alienWeapon_list_composeTip"),G_t11)
	        composeLb:setAnchorPoint(ccp(0.5,0.5))
	        composeLb:setPosition(ccp(iconBg:getContentSize().width/2,85))
	        iconBg:addChild(composeLb)

	        composeBg:setContentSize(CCSizeMake(composeLb:getContentSize().width + 60,composeLb:getContentSize().height + 20))
	    else
	    	if setGray == true then
		    	icon:setColor(G_ColorGray)
		    end
	    end
    end
    return iconBg
end

function alienWeaponVoApi:getWeaponLbColorByCfg(color,wID)
	if wID and color == nil then
		local weaponCfg = self:getWeaponCfgById(wID)
		color = weaponCfg.color
	end
	if color==2 then
        return G_ColorEquipGreen
    elseif color==3 then
        return G_ColorEquipBlue
    elseif color==4 then
        return G_ColorEquipPurple
    elseif color==5 then
        return G_ColorEquipOrange
    end
	return G_ColorWhite
end

function alienWeaponVoApi:getWeaponPicById(wID)
	return "alienWeapon_"..wID..".png"
end


function alienWeaponVoApi:getWeaponName(wID,wslv)
	if wslv and wslv > 0 then
		return getlocal("alienWeapon_name_"..wID).."+"..wslv
	end
	return getlocal("alienWeapon_name_"..wID)
end


function alienWeaponVoApi:getFragmentName(fID)
	return getlocal("alienWeapon_name_"..fID)
end


function alienWeaponVoApi:getWeaponDesc(wID)
	return getlocal("alienWeapon_des_"..wID)
end

function alienWeaponVoApi:getWeaponFragmentDesc(wID)
	return getlocal("alienWeapon_fragment_desc",{self:getWeaponName(wID)})
end

--sLv武器的强化等级
function alienWeaponVoApi:getWeaponSkillName(skillId,sLv)
	local skillLv = 1
	if sLv then
		skillLv = sLv + 1
	end
	return getlocal("alienWeapon_skill_name_"..skillId)..G_LV()..skillLv
end

--sLv武器的强化等级
function alienWeaponVoApi:getWeaponSkillDesc(skillId,sLv)
	local skillLv = 1
	if sLv then
		skillLv = sLv + 1
	end
	local skillCfg = alienWeaponCfg.skillList[skillId]
	local skillType = skillCfg.type
	local valueCfg = skillCfg.value[skillLv]
	local typeCfg = skillCfg.attType

	local showValue = {}
	if type(valueCfg) == "table" then
		for k,v in pairs(valueCfg) do
			if skillType == 21 and k == 2 then
				showValue[k] = v
			elseif skillType == 30 and (k == 2 or k == 3) then
				showValue[k] = v
			elseif skillType == 35 and k == 3 then
				showValue[k] = v
			else
				if type(typeCfg) == "table" and typeCfg[k] and (typeCfg[k] == "armor" or typeCfg[k] == "arp" or typeCfg[k]=="first" or typeCfg[k]=="turn") then
					showValue[k] = v
				elseif (typeCfg == "armor" or typeCfg == "arp") and k == 1 then
				    showValue[k] = v
				else
					showValue[k] = v * 100
				end
			end
		end
	elseif type(valueCfg) == "number" then
		if typeCfg == "armor" or typeCfg == "arp" or typeCfg=="first" or typeCfg=="turn" then
			showValue[1] = valueCfg
		else
			showValue[1] = valueCfg * 100
		end
	end
	return getlocal("alienWeapon_skillDesc_"..skillId,showValue)
end

--合成武器后的展示面板
function alienWeaponVoApi:composeShowReward(weaponId,layerNum,callbackFun)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    local function callback()
	     
    end
    local sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),callback)
	sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum-1)*20-1)
    layer:addChild(sceneSp)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",callback)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bigBg:setAnchorPoint(ccp(0.5,0.5))
    bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    layer:addChild(bigBg)
    local fadeTo = CCFadeTo:create(1.5, 100)
    local fadeBack = CCFadeTo:create(1.5, 255)
    local acArr = CCArray:create()
    acArr:addObject(fadeTo)
    acArr:addObject(fadeBack)
    local seq = CCSequence:create(acArr)
    bigBg:runAction(CCRepeatForever:create(seq))

    local totalWidth = G_VisibleSizeWidth
    local totalHeight = G_VisibleSizeHeight
    local centerX = totalWidth/2

    local mIconY = totalHeight - 200

    local function showParticle1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(centerX,mIconY))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,10)

        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(centerX,mIconY))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS2,11)
    end

    local function showParticle2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(centerX,mIconY))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,12)
    end

    local function callback2()
        local mIcon = CCSprite:createWithSpriteFrameName(self:getWeaponPicById(weaponId))
        if mIcon == nil then
        	mIcon = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
        end
        if mIcon then
        	local weaponCfg = self:getWeaponCfgById(weaponId)
            local function callback3()
                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPosition(ccp(centerX,mIconY))
                starParticleS:setScale(1.5)
                layer:addChild(starParticleS,20)
                

                local color = weaponCfg.color
				local particleName = "public/superEquip/superEquipGetwhite.plist"
				if color == 2 then
					particleName = "public/superEquip/superEquipGetgreen.plist"
				elseif color == 3 then
					particleName = "public/superEquip/superEquipGetblue.plist"
				elseif color == 4 then
					particleName = "public/superEquip/superEquipGetpurple.plist"
				elseif color == 5 then
					particleName = "public/superEquip/superEquipGetyellow.plist"
				end
                local starParticleS = CCParticleSystemQuad:create(particleName)
                starParticleS:setPosition(ccp(centerX,mIconY))
                starParticleS:setScale(1.8)
                layer:addChild(starParticleS)

                local descStr=getlocal("alienWeapon_composeGetNewWeapon")

                local nameStr = alienWeaponVoApi:getWeaponName(weaponId)
                
                local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")

                local lb=GetTTFLabelWrap(descStr,G_getLS(35,25),CCSizeMake(totalWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(getCenterPoint(titleBg))
                titleBg:addChild(lb)

                titleBg:setPosition(ccp(centerX,totalHeight - 50))
                layer:addChild(titleBg,11)
                
                local nameBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
                nameBg:setPosition(ccp(centerX,totalHeight - 350))
                layer:addChild(nameBg)

                local nameLb=GetTTFLabel(nameStr,30)
                nameLb:setPosition(getCenterPoint(nameBg))
                nameLb:setColor(G_ColorYellowPro)
                nameBg:addChild(nameLb,11) 
            end
            local function showAttUp()
            	local weaponAttUpCfg = self:getWeaponAttUpCfgById(weaponId,true)
		    	if weaponAttUpCfg then
		    		local hang = math.ceil(SizeOfTable(weaponAttUpCfg)/2)
		    		local attIndex,attCfg
		    		local titleLb=GetTTFLabel(getlocal("alienWeapon_addPro"),28)
		    		local function nilFunc(hd,fn,idx)
				    end
	            	local attBg = LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
				    attBg:setContentSize(CCSizeMake(totalWidth, 20 + titleLb:getContentSize().height + hang * 80))
				    attBg:setAnchorPoint(ccp(0.5,1))
				    attBg:setPosition(ccp(-centerX,totalHeight - 400))
				    layer:addChild(attBg)

		    		
				    titleLb:setAnchorPoint(ccp(0.5,1))
				    titleLb:setPosition(ccp(centerX,attBg:getContentSize().height - 10))
				    attBg:addChild(titleLb)

				    local attStartY = titleLb:getPositionY() - titleLb:getContentSize().height - 10 - 40

		    		for i=1,hang do
		    			for k=1,2 do
			                attIndex = (i-1) * 2 + k
			                attCfg = weaponAttUpCfg[attIndex]
			                if attCfg then
					            -- 描述文字
					            local detailStr = getlocal(attCfg[4])

					            -- 属性图标
					            local function iconClick()
					            end
					            local attackSp = LuaCCSprite:createWithSpriteFrameName(attCfg[3],iconClick)
					            local iconScale= 50/attackSp:getContentSize().width
					            attackSp:setAnchorPoint(ccp(0,0.5))
					            attackSp:setPosition(ccp(80 + (totalWidth - 100)/2 * (k-1),attStartY))
					            attackSp:setScale(iconScale)
					            -- attackSp:setTouchPriority(-(layerNum-1)*20-4)
					            attBg:addChild(attackSp)

					            -- 加成文字  GetTTFLabelWrap
					            local detailLb=GetTTFLabel(detailStr,20)
					            detailLb:setAnchorPoint(ccp(0,0))
					            detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,attStartY+4))
					            attBg:addChild(detailLb)

					            local addValue = alienWeaponVoApi:getAttValueByType(weaponId,attCfg[1])
					            local attLb
					            if attCfg[1] == "arp" or attCfg[1] == "armor" then
					            	attLb=GetTTFLabel("+"..addValue,20)
					            else
					            	attLb=GetTTFLabel("+"..(addValue * 100).."%",20)
					            end
					            attLb:setAnchorPoint(ccp(0,1))
					            attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,attStartY-4))
					            attBg:addChild(attLb)
					        end
				        end
				        attStartY = attStartY - 80
		    		end
		    		local moveTo=CCMoveTo:create(0.5,CCPointMake(centerX,totalHeight - 400))
					-- 创建正弦缓冲动作  
					-- local moveEase = CCEaseElasticIn:create(moveTo)--CCEaseSineInOut  CCEaseElasticIn
					attBg:runAction(moveTo)
					attBg:setOpacity(0)
			    end
            end

            local function showSkill()
            	local skillStartY = 300
            	if(G_isIphone5()==false and G_isIphoneX() == false)then
			        skillStartY=150
			    end
            	local function nilFunc(hd,fn,idx)
			    end
            	local skillBg = LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
			    skillBg:setAnchorPoint(ccp(0.5,0))
			    skillBg:setPosition(ccp(-centerX,skillStartY))
			    layer:addChild(skillBg)
            	if weaponCfg.skill then
            		local skillDescLb = GetTTFLabelWrap(self:getWeaponSkillDesc(weaponCfg.skill),G_getLS(20,16),CCSizeMake(totalWidth - 80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
					skillDescLb:setAnchorPoint(ccp(0,0))
					skillDescLb:setPosition(ccp(40,10))
				    skillBg:addChild(skillDescLb)
				    skillDescLb:setColor(G_ColorYellowPro)

			    	local skillName = GetTTFLabelWrap(self:getWeaponSkillName(weaponCfg.skill),23,CCSizeMake(totalWidth - 80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
					skillName:setAnchorPoint(ccp(0,0))
					skillName:setPosition(ccp(40, 10 + skillDescLb:getContentSize().height + 5))
				    skillBg:addChild(skillName)
				    skillName:setColor(G_ColorBlue)

				    skillBg:setContentSize(CCSizeMake(totalWidth, skillName:getPositionY() + skillName:getContentSize().height + 10))
				else
					local skillName = GetTTFLabelWrap(getlocal("alienWeapon_wear_noSkill"),23,CCSizeMake(totalWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					skillName:setAnchorPoint(ccp(0.5,0))
					skillName:setPosition(ccp(centerX, 10))
				    skillBg:addChild(skillName)
				    skillName:setColor(G_ColorRed)
				    skillBg:setContentSize(CCSizeMake(totalWidth, 20 + skillName:getContentSize().height))
				end
                local moveTo=CCMoveTo:create(0.5,CCPointMake(centerX,skillStartY))
				skillBg:runAction(moveTo)
				skillBg:setOpacity(0)
            end

            local function showBtn()
            	local function ok( ... )
            		CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
                    layer:removeAllChildrenWithCleanup(true)
                    layer:removeFromParentAndCleanup(true)
                    layer = nil
                    if callbackFun then
                        callbackFun()
                    end
                end

                local okItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",ok,nil,getlocal("confirm"),25)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(0.5,0.5))
                okBtn:setPosition(ccp(layer:getContentSize().width/2,60))
                layer:addChild(okBtn)
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(centerX,mIconY))
            layer:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local callFunc4=CCCallFunc:create(showAttUp)
            local delay1=CCDelayTime:create(0.2)
            local callFunc5=CCCallFunc:create(showSkill)
            local callFunc6=CCCallFunc:create(showBtn)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            acArr:addObject(callFunc4)
            acArr:addObject(delay1)
            acArr:addObject(callFunc5)
            acArr:addObject(callFunc6)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    local callFunPar1=CCCallFunc:create(showParticle1)
    local callFunPar2=CCCallFunc:create(showParticle2)

    local callFunc2=CCCallFunc:create(callback2)

    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(callFunPar1)
    acArr:addObject(delay)
    acArr:addObject(callFunPar2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)

end

--得到武器或碎片以奖励的格式显示所需要的东西
function alienWeaponVoApi:getWeaponOrFragmentItem(id)
	local name,pic,desc,iconbg
	if id then
		if id=="exp" then
	    	name = getlocal("alienWeapon_exp")
			pic = "alienWeapon_expIcon.png"
			desc = getlocal("alienWeapon_expDesc")
			iconbg = "iconBg_blue.png"
		elseif id=="y1" then
	    	name = getlocal("alienWeapon_y1")
			pic = "alienWeapon_y1.png"
			desc = getlocal("alienWeapon_y1Desc")
			iconbg = "iconBg_blue.png"
	    else
			local type=string.sub(id,1,2)
			if type=="aw" then
				local weaponCfg = self:getWeaponCfgById(id)
				name = self:getWeaponName(id)
				pic = self:getWeaponPicById(id)
	            desc = self:getWeaponDesc(id)
	            iconbg = self:getWeaponIconBg(weaponCfg.color)
			elseif type=="af" then
				local fCfg,weaponCfg = self:getWeaponFragmentCfgById(id)
				if weaponCfg then
					name = self:getFragmentName(id)
					pic = self:getWeaponPicById(fCfg.weaponId)
					desc = self:getWeaponFragmentDesc(fCfg.weaponId)
					iconbg = self:getWeaponIconBg(weaponCfg.color)
		        end
		    elseif type=="ap" then
		    	local pcfg = self:getPropCfgById(id)
		    	if pcfg then
		    		name = getlocal("alienWeapon_prop_"..id)
					pic = "alienWeapon_"..id..".png"
					desc = getlocal("alienWeapon_propDesc_"..id)
					iconbg = "iconBg_blue.png"
		    	end
			end
		end
	end
	return name,pic,desc,iconbg
end

function alienWeaponVoApi:getWeaponIconBg(color)
	local iconbg = "iconBg_green.png"
	if color ==3 then
        iconbg="iconBg_blue.png"
    elseif color ==4 then
        iconbg="iconBg_purple.png"
    elseif color ==5 then
        iconbg="iconBg_orange.png"
    end
    return iconbg
end
--——————————————————————面板打开入口————————————————————————————
--弹出异星武器主面板（武器列表和装配信息）
--param layerNum: 面板的层
-- goBackStone: 关闭之后是否返回宝石界面
function alienWeaponVoApi:showAlienWeaponMainDialog(layerNum,tabIndex,goBackStone)
	--alienWeaponVoApi:refreshData()
	
	local function requestCallBack()
		if tabIndex == nil then
			tabIndex = 0
		end
		require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponMainDialog"
	    local td=alienWeaponMainDialog:new(tabIndex,goBackStone)
		local tbArr={getlocal("alienWeapon_list"),getlocal("alienWeapon_wear"),getlocal("alienWeapon_book")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alienWeapon"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
		self.mainDialog = td
		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==15)then
		    otherGuideMgr:toNextStep(16)
		end
	end
	if alienWeaponStoneVoApi:checkFuncOpen()==true then
		alienWeaponStoneVoApi:requestInit(requestCallBack)
	else
		requestCallBack()
	end
end

function alienWeaponVoApi:clearAlienWeaponMainDialog()
	self.mainDialog = nil
end

--弹出异星武器详细信息面板（武器列表和装配信息）
--param parent: 面板的parent
--param layerNum: 面板的层
function alienWeaponVoApi:showAlienWeaponDetailDialog(layerNum,selectWeaponId,parent)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponDetailDialog"
    local td=alienWeaponDetailDialog:new(selectWeaponId,parent)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienWeapon_detail"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
	self.detailDialog = td
end

function alienWeaponVoApi:clearAlienWeaponDetailDialog()
	self.detailDialog = nil
end

--弹出异星武器升级和进阶面板
--param layerNum: 面板的层
function alienWeaponVoApi:showAlienWeaponUpgradeDialog(layerNum,selectWeaponId,tabIndex,parent)
	if tabIndex == nil then
		tabIndex = 0
	end
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponUpgradeDialog"
    local td=alienWeaponUpgradeDialog:new(selectWeaponId,tabIndex,parent)
    local tbArr={getlocal("upgradeBuild"),getlocal("upgrade")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,self:getWeaponName(selectWeaponId),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
	self.upgradeDialog = td
end


function alienWeaponVoApi:clearAlienWeaponUpgradeDialog()
	self.upgradeDialog = nil
end

--弹出异星武器仓库面板
--param parent: 面板的parent
--param layerNum: 面板的层
function alienWeaponVoApi:showAlienWeaponBagDialog(layerNum,tabIndex)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponBagDialog"
	if tabIndex == nil then
		tabIndex = 0
	end
    local td=alienWeaponBagDialog:new(tabIndex)
    local tbArr={getlocal("fragment"),getlocal("accessory_material"),getlocal("activity_loversDay_tab2")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alienWeapon_bag"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
	self.bgDialog = td
end

function alienWeaponVoApi:clearAlienWeaponBagDialog()
	self.bgDialog = nil
end


--弹出武器碎片信息小面板
--param fID: 碎片ID
--param layerNum: 显示层次
--param parent: 父UI
function alienWeaponVoApi:showFragmentSmallDialog(fID,layerNum,parent,hideBtn)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponFragmentSmallDialog"
	local smallDialog=alienWeaponFragmentSmallDialog:new()
	smallDialog:init(fID,layerNum,parent,hideBtn)
	return smallDialog
end

--异星武器碎片批量分解的弹板
function alienWeaponVoApi:showBulkSaleDialog(layerNum, callback, colorTb, titleStr)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponFragmentBulkSaleDialog"
	local smallDialog=alienWeaponFragmentBulkSaleDialog:new()
	smallDialog:init(layerNum, callback, colorTb, titleStr)
	return smallDialog
end

--异星武器碎片批量分解的确认弹板
function alienWeaponVoApi:showSellRewardDialog(layerNum,callback,titleStr,desStr,dataInfo)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponFragmentSellRewardSmallDialog"
	local sd=alienWeaponFragmentSellRewardSmallDialog:new(callback,dataInfo)
	sd:init(layerNum,titleStr,desStr)
end

function alienWeaponVoApi:sortAtt(data)

		local attupCfg = {}
		for k,v in pairs(data) do
				attupCfg[v[1]] = v
		end

    local showAtt = {}

    if attupCfg.first then -- 先手值
        table.insert(showAtt,attupCfg.first)
    end

    if attupCfg.troopsAdd then -- 带兵量
        table.insert(showAtt,attupCfg.troopsAdd)
    end

    if attupCfg.add then -- 带兵量
        table.insert(showAtt,attupCfg.add)
    end

    if attupCfg.dmg then -- 攻击
        table.insert(showAtt,attupCfg.dmg)
    end

    if attupCfg.hp then -- 血量
        table.insert(showAtt,attupCfg.hp)
    end

    if attupCfg.maxhp then -- 血量
        table.insert(showAtt,attupCfg.maxhp)
    end
    
    if attupCfg.accuracy then -- 命中
        table.insert(showAtt,attupCfg.accuracy)
    end

    if attupCfg.evade then -- 闪避
        table.insert(showAtt,attupCfg.evade)
    end
    
    if attupCfg.crit then -- 暴击
        table.insert(showAtt,attupCfg.crit)
    end

    if attupCfg.anticrit then -- 装甲
        table.insert(showAtt,attupCfg.anticrit)
    end

    if attupCfg.arp then -- 击破
        table.insert(showAtt,attupCfg.arp)
    end

    if attupCfg.armor then -- 防护
        table.insert(showAtt,attupCfg.armor)
    end

    if attupCfg.critDmg then -- 爆伤
        table.insert(showAtt,attupCfg.critDmg)
    end

    if attupCfg.decritDmg then -- 韧性
        table.insert(showAtt,attupCfg.decritDmg)
    end

    if attupCfg.dmgIndirect then -- 伤害
        table.insert(showAtt,attupCfg.dmgIndirect)
    end

    if attupCfg.hpTotal then -- 总血量
        table.insert(showAtt,attupCfg.hpTotal)
    end

    if attupCfg.restrain then -- 舰船克制关系
        table.insert(showAtt,attupCfg.restrain)
    end

    if attupCfg.seaUp then -- 海域效果提升
        table.insert(showAtt,attupCfg.seaUp)
    end

    return showAtt
end

function alienWeaponVoApi:showDialog()
		if base.alienWeaponSwitch~=1 then
        do return end
    end
    -- -- 14级才能进入远
    if playerVoApi:getPlayerLevel()<alienWeaponCfg.funcOpenLv then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{alienWeaponCfg.funcOpenLv}),30)
        do return end
    end
    local td = nil
    if zjtzVoApi and zjtzVoApi:isOpen()~=0 then
		    require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponDialog_new"
		    td=alienWeaponDialog_new:new()
		else
				require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponDialog"
		    td=alienWeaponDialog:new()
		end
    local tbArr={}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_104"),true,3)
    sceneGame:addChild(dialog,4)
end