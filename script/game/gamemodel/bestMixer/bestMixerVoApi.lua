require "luascript/script/config/gameconfig/bestMixerCfg"

-- 极品融合器
bestMixerVoApi=
{	
	initTime = 0, -- 初始化时间戳

	mixCoin = 0, -- 代币
	shopBuyTb = {}, -- 代币商店已购买数据
	putInTb = {0,0,0,0,0}, -- 本人投放的数量 
	iNeedFlag = nil, -- 是否可以需求珍品

	allPutInTb = {0,0,0,0,0}, -- 所有人投放各道具的数量
	allNeedTb = nil, -- 所有人需求的列表

	cTimeList = nil, -- 创建时间集合,珍品站内的道具最多只有三个创建时间，所以货品数据只记录创建时间的id，不记录时间，减少数据量
	itemList = nil, -- 珍品站列表

	itemRecordList = nil, -- 珍品记录
}

function bestMixerVoApi:clear()
	
	self.initTime = 0 -- 初始化时间戳

	self.mixCoin = 0 -- 代币
	self.shopBuyTb = {} -- 代币商店已购买数据
	self.putInTb = {0,0,0,0,0} -- 本人投放的数量 
	self.iNeedFlag = nil -- 是否可以需求珍品

	self.allPutInTb = {0,0,0,0,0} -- 所有人投放各道具的数量
	self.allNeedTb = nil -- 所有人需求的列表

	self.cTimeList = nil -- 创建时间集合,珍品站内的道具最多只有三个创建时间，所以货品数据只记录创建时间的id，不记录时间，减少数据量
	self.itemList = nil -- 珍品站列表

	self.itemRecordList = nil -- 珍品记录
end

function bestMixerVoApi:formatData(mixData)
	
	if mixData then

		self.initTime = base.serverTime

		-- 个人相关数据
		if mixData.umixer then

			local umixerData = mixData.umixer

			if umixerData.crystal then
				self.mixCoin = tonumber(umixerData.crystal)
			end

			if umixerData.shop then
				self.shopBuyTb = umixerData.shop
			end

			if umixerData.sequipnum then
				self.putInTb[1] = umixerData.sequipnum
			end

			if umixerData.armornum then
				self.putInTb[2] = umixerData.armornum
			end

			if umixerData.accessorynum then
				self.putInTb[3] = umixerData.accessorynum
			end

			if umixerData.alienweaponnum then
				self.putInTb[4] = umixerData.alienweaponnum
			end

			if umixerData.badgenum then
				self.putInTb[5] = umixerData.badgenum
			end
		end

		-- 军团共享数据
		if mixData.amixer then

			local amixerData = mixData.amixer

			if amixerData.itime then
				self.cTimeList = amixerData.itime
			end

			if amixerData.items then
				self.itemList = amixerData.items
			end

			if amixerData.sequip then
				self.allPutInTb[1] = amixerData.sequip
			end

			if amixerData.armor then
				self.allPutInTb[2] = amixerData.armor
			end

			if amixerData.accessory then
				self.allPutInTb[3] = amixerData.accessory
			end

			if amixerData.alienWeapon then
				self.allPutInTb[4] = amixerData.alienWeapon
			end

			if amixerData.badge then
				self.allPutInTb[5] = amixerData.badge
			end

			-- 珍品需求列表
			if amixerData.requests then
				self.allNeedTb = {}
				for k,v in pairs(amixerData.requests) do
					local strTb = Split(v,"-")
					if strTb and #strTb>0 then
						local needVo = {}
						needVo.uid = k
						needVo.text = strTb[2]
						needVo.time = tonumber(strTb[3])
						if self.allNeedTb[strTb[1]]==nil then
							self.allNeedTb[strTb[1]] = {}
						end
						table.insert(self.allNeedTb[strTb[1]],needVo)

						if tonumber(k)==playerVoApi:getUid() then
							self.iNeedFlag = strTb[1]
						end
					end
				end
				local function sortAsc(a,b)
			        return a.time < b.time
			    end
				-- 排序
				for k,v in pairs(self.allNeedTb) do
					table.sort(self.allNeedTb[k],sortAsc)
				end
			end
		end
	end
end

function bestMixerVoApi:getPermitLevel()
	local permitLevel = bestMixerCfg.main.unlocklevel or 30
	return permitLevel
end

function bestMixerVoApi:isOpen()
	if base.bestMixerSwitch==1 and playerVoApi:getPlayerLevel()>=self:getPermitLevel() then
		return true
	else
		return false
	end
end

-- 获取珍品站源生数据(筛选掉过期的)
function bestMixerVoApi:getItemList()
	local retTb = {}
	for k,v in pairs(self.itemList) do
		local endTime = self.cTimeList[v[2]]+bestMixerCfg.main.privilegeTime+bestMixerCfg.main.buyTime
		if base.serverTime<endTime then
			table.insert(retTb,v)
		end
	end
	return retTb
end

function bestMixerVoApi:getShopStatusAndLeftTime(idx)
	local status,leftTime = 0,0
	if self.itemList and self.itemList[idx] then
		local propData = self.itemList[idx]
		if self.cTimeList and self.cTimeList[propData[2]] then
			-- 道具融合时间
			local cTime = self.cTimeList[propData[2]]
			local endTime = cTime+bestMixerCfg.main.privilegeTime+bestMixerCfg.main.buyTime
			-- 特权时间
			local buyEndTime = cTime + bestMixerCfg.main.privilegeTime
			if base.serverTime<buyEndTime then -- 特权时间内
				if propData[3] then -- 已经指定特权玩家
					status = 1
				else
					status = 0
				end
				leftTime = buyEndTime - base.serverTime
			else
				status = 2
				leftTime = endTime - base.serverTime
			end
		end
	end
	return status,leftTime
end

-- 获取珍品配置
function bestMixerVoApi:getItemCfg(key)
	return bestMixerCfg.itemList[key]
end

-- 获取珍品对应的道具数据
function bestMixerVoApi:getItemData(key)
	local cfg = self:getItemCfg(key)
	return cfg.get
end

-- 获取珍品的type
function bestMixerVoApi:getItemTypeByKey(key)
	local cfg = self:getItemCfg(key)
	return cfg.type
end

-- 获取珍品的名字
function bestMixerVoApi:getItemName(key)
	local item = self:getItemData(key)
	item = FormatItem(item)
	item = item[1]
	return item.name
end

-- 获取投放珍品返还代币的数量
function bestMixerVoApi:getBackCoinByKey(key)
	local cfg = self:getItemCfg(key)
	return cfg.coinBack
end

-- 获取道具玩家需求的数量
function bestMixerVoApi:getItemNeedNum(key)
	local num = 0
	if self.allNeedTb and self.allNeedTb[key] then
		num = SizeOfTable(self.allNeedTb[key])
	end
	return num
end

-- 获取道具所有需求数据
function bestMixerVoApi:getItemNeedListByKey(itemKey)
	local bRet = {}
	if self.allNeedTb and self.allNeedTb[itemKey] then
		bRet = self.allNeedTb[itemKey]
	end
	return bRet
end

-- 添加一条需求
function bestMixerVoApi:addItemNeedToList(itemKey,uid,text,time)
	if self.allNeedTb==nil then
		self.allNeedTb = {}
	end
	if self.allNeedTb[itemKey]==nil then
		self.allNeedTb[itemKey] = {}
	end
	local needVo = {uid=uid,text=text,time=time}
	table.insert(self.allNeedTb[itemKey],needVo)
end

-- 获取道具已经投放的数量
function bestMixerVoApi:getItemPutInNum(key)
	local iType = bestMixerVoApi:getItemTypeByKey(key)
	local num = 0
	if self.allPutInTb[iType]~=0 and self.allPutInTb[iType][key] then
		num = self.allPutInTb[iType][key]
	end
	return num
end

-- 获取自己的代币数量
function bestMixerVoApi:getMyMixCoin()
	return self.mixCoin
end

-- 获取道具列表
function bestMixerVoApi:getPropList(propType)
	local keyTb = {}
	local propTb = {}
	if propType==1 then -- 超级装备
        local list = superEquipVoApi:getEquipList()
        if list then
	        local len = #list
	        for idx=len,1,-1 do
	        	local seTb = list[idx]
	        	if seTb and #seTb>0 then
	        		for k,v in pairs(seTb) do
	        			if self:getItemKey(propType,v.id)~=nil and v:getFreeNum()>0 then
		        			propTb[v.id] = v:getFreeNum()
		        			table.insert(keyTb,{key=v.id})
		        		end
	        		end
	        	end
	        end
		end
    elseif propType==2 then -- 海兵方阵
    	local list = armorMatrixVoApi:getBagList()
    	local voTb = armorMatrixVoApi:getAllArmorMatrix()
    	for k,v in pairs(list) do
    		if self:getItemKey(propType,voTb[v][1])~=nil and voTb[v][2]==1 then
	    		table.insert(keyTb,{key=v})
	    		propTb[v] = G_clone(voTb[v])
	    	end
    	end
    elseif propType==3 then -- 配件
    	local list = accessoryVoApi:getFragmentBag()
    	for k,v in pairs(list) do
    		if self:getItemKey(propType,v.id)~=nil then
	    		table.insert(keyTb,{key=v.id})
	    		propTb[v.id] = v.num
	    	end
    	end
    elseif propType==4 then -- 异星武器
    	local list = alienWeaponVoApi:getWeaponFragmentListForShow()
    	for k,v in pairs(list) do
    		if self:getItemKey(propType,v.id)~=nil then
	    		table.insert(keyTb,{key=v.id})
	    		propTb[v.id] = v.num
	    	end
    	end
    elseif propType==5 then -- 指挥官徽章
    	local list = medalVoApi:getMedalFragmentForBag()
    	for k,v in pairs(list) do
    		if self:getItemKey(propType,v)~=nil then
	    		table.insert(keyTb,{key=v})
	    		propTb[v] = medalVoApi:getBagNumForItem(v)
	    	end
    	end
    end
    return keyTb,propTb
end

-- 获取道具配置
function bestMixerVoApi:getPropConfigByKey(propType,key)
	local bRet = {}
	local iconPic = nil
	local iconBgPic = nil
	local iconBox = nil
	local partIcon = nil
	local isFragment = nil
	if propType==1 then -- 超级装备
		bRet = {se2={[key]=1}}
    elseif propType==2 then -- 海兵方阵
    	local mid,lv = armorMatrixVoApi:getMidAndLevelById(key)
    	bRet={am={[mid]=1}}
    	local cfg=armorMatrixVoApi:getCfgByMid(mid)
    	if(cfg.quality==1)then
			iconBgPic="amIconBgGray.png"
		elseif(cfg.quality==2)then
			iconBgPic="amIconBgGreen.png"
		elseif(cfg.quality==3)then
			iconBgPic="amIconBgBlue.png"
		elseif(cfg.quality==4)then
			iconBgPic="amIconBgPurple.png"
		elseif(cfg.quality==5)then
			iconBgPic="amIconBgOrange.png"
		end
    elseif propType==3 then -- 配件
    	local cfg = accessoryCfg.fragmentCfg[key]
    	bRet = {e={[key]=1}}
    	local aCfg = accessoryCfg.aCfg[cfg.output]
		iconPic = "tank"..aCfg.tankID.."accessory_"..aCfg.part..".png"
    	iconBgPic = "accessoryIconBg_"..cfg.quality..".png"
    	iconBox = "accessoryBox_"..aCfg.tankID..".png"
	    partIcon = "accessoryPos_"..aCfg.part..".png"
    	isFragment = "fragmentsuperscript.png"
    elseif propType==4 then -- 异星武器
    	bRet = {aw={[key]=1}}
    	isFragment = "alienWeapon_fragmentIcon.png"
    elseif propType==5 then -- 指挥官徽章
    	bRet = {badge={[key]=1}}
    	local fragmentCfg = medalVoApi:getMedalFragmentCfgByType(key)
    	partIcon = "medal_pos_"..fragmentCfg.part..".png"
    	isFragment = "alienWeapon_fragmentIcon.png"
    	iconBox = "medal_icon_"..fragmentCfg.nameClass..".png"
    end
    if bRet then
	    bRet = FormatItem(bRet)
		bRet = bRet[1]
		if iconPic then
			bRet.pic = iconPic
		end
		if iconBgPic then
			bRet.iconbg = iconBgPic
		end
		if iconBox then
			bRet.iconBox = iconBox
		end
		if partIcon then
			bRet.partIcon = partIcon
		end
		if isFragment then
			bRet.isFragment = isFragment
		end
	end
    return bRet
end

-- 根据材料道具的type和key获取珍品道具的key
function bestMixerVoApi:getItemKey(propType,propKey)
	return bestMixerCfg.itemMatch[propType][propKey]
end

-- 投放材料可获得的代币数量
function bestMixerVoApi:getCoinNumByPutIn(propType,selectTb)
	local num = 0
	local keyTb = {}
	local armorTb = nil
    if propType==2 then
        armorTb = armorMatrixVoApi:getAllArmorMatrix()
    end
    -- 海兵方阵每个装备不可叠加有独立key，所以需要特殊处理
    local function getPropKey(key)
    	if propType==2 then
    		return armorTb[key][1]
    	else
    		return key
    	end
    end
	for k,v in pairs(selectTb) do
		local itemKey = self:getItemKey(propType,getPropKey(k))
		num = num + self:getBackCoinByKey(itemKey)*v
		if propType==2 then
			if keyTb[itemKey]==nil then
				keyTb[itemKey] = {}
			end
			table.insert(keyTb[itemKey],k)
		else
			keyTb[itemKey] = v
		end
	end
	return num,keyTb
end

-- 是否可以提交需求
function bestMixerVoApi:getINeedFlag()
	return self.iNeedFlag
end

-- 获取珍品记录
function bestMixerVoApi:getItemRecordList()
	return self.itemRecordList or {}
end

-- 获取可投放的数量
function bestMixerVoApi:getNumForPutIn(propType)
	local maxNum = bestMixerCfg.main.numLimit[propType]
	return (maxNum-self.putInTb[propType])
end

-- 获取我的军团贡献
function bestMixerVoApi:getMyDonate()
	return allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
end

function bestMixerVoApi:resetShopBuy()
	self.shopBuyTb = {}
end

-- 获取商店已购买次数
function bestMixerVoApi:getShopBuyNum(key)
	return self.shopBuyTb[key] or 0
end

-- 当前是否零点锁定期
function bestMixerVoApi:checkIsLockStatus()
	if (base.serverTime-G_getWeeTs(base.serverTime))<300 then
		return true
	else
		return false
	end
end

-- 是否跨天
function bestMixerVoApi:checkIsToday()
	return G_isToday(self.initTime)
end

-- 初始化其他系统的数据
function bestMixerVoApi:initOtherData(callBack,propType)
	if propType==1 then -- 超级装备
		if callBack then
			callBack()
		end
    elseif propType==2 then -- 海兵方阵
    	armorMatrixVoApi:armorGetData(callBack)
    elseif propType==3 then -- 配件
    	accessoryVoApi:refreshData(callBack)
    elseif propType==4 then -- 异星武器
    	if callBack then
			callBack()
		end
	elseif propType==5 then -- 指挥官徽章
		medalVoApi:getInitData(callBack, nil, true)
    end
end

-- 获取融合器模块等级限制
-- fid:模块id
function bestMixerVoApi:getAchieveLimit(fid)
	local platStr = G_curPlatName()
	local isSpecial = false
	local retLv = bestMixerCfg.main.achieveLevel
	for k,v in pairs(bestMixerCfg.main.platform) do
		if v==platStr then
			isSpecial = true
			do break end
		end
	end
	if isSpecial==true and bestMixerCfg.main.specialAchieve[fid] then
		retLv = bestMixerCfg.main.specialAchieve[fid] 
	end
	return retLv
end

-- 请求初始化数据
function bestMixerVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerInit(initCallBack)
end

-- 请求某个模块数据
function bestMixerVoApi:requestModuleData(callBack,pType)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerGetModule(requestCallBack,pType)
end

-- 投入某个材料道具
function bestMixerVoApi:requestPutIn(callBack,pType,items,coin)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.armor then
				armorMatrixVoApi:setArmorMatrixInfo(sData.data.armor)
			end
			if sData.data.accessory then
				accessoryVoApi:updateAccData(sData)
			end
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerSetModule(requestCallBack,pType,items,coin)
end

-- 珍品分配
function bestMixerVoApi:requestItemAllot(callBack,idx,item,member)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerItemAllot(requestCallBack,idx,item,member)
end

-- 珍品购买
function bestMixerVoApi:requestItemBuy(callBack,idx,item,len)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local itemCfg = self:getItemCfg(item)
			allianceVoApi:changeAlliancePoint(itemCfg.wealth)
			playerVoApi:setGems(playerVoApi:getGems()-itemCfg.gemCost)
			allianceMemberVoApi:setUseDonate(playerVoApi:getUid(),allianceMemberVoApi:getUseDonate(playerVoApi:getUid())+itemCfg.contriCost)
			if callBack then
				callBack(true)
			end
		elseif sData.ret==-8468 then
			if sData.data.bestMixer then
				bestMixerVoApi:formatData(sData.data.bestMixer)
			end
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerItemBuy(requestCallBack,idx,item,len)
end

-- 珍品需求
function bestMixerVoApi:requestItemNeed(callBack,item,text)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:addItemNeedToList(item,playerVoApi:getUid(),text,base.serverTime)
			self.iNeedFlag = item
			if callBack then
				callBack()
			end
		end
	end
	local textStr = text.."-"..base.serverTime
	socketHelper:bestMixerItemNeed(requestCallBack,item,textStr)
end

-- 代币商城兑换道具
function bestMixerVoApi:requestShopBuy(callBack,item,num,coin)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerShopBuy(requestCallBack,item,num,coin)
end

-- 珍品记录
function bestMixerVoApi:requestItemRecord(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.log and type(sData.data.log)=="table" then
				self.itemRecordList = {}
				for k,v in pairs(sData.data.log) do
					local vo = {}
					vo.time = v[1]
					local rType = v[2]
					local strTb = Split(v[3],"-")
					if rType==1 then
						-- 取字符串中最后一个“-”后面的字符串
						local strRevers = string.reverse(v[3])
						local tmpPos = string.find(strRevers,"-")
						local itemIdStr = string.sub(strRevers,1,tmpPos-1)
						itemIdStr = string.reverse(itemIdStr)
						vo.desc = getlocal("bestMixer_record_text"..rType,{strTb[1],self:getItemName(itemIdStr),strTb[2]})
					elseif rType==2 then
						-- 取字符串中最后一个“-”后面的字符串
						local strRevers = string.reverse(v[3])
						local tmpPos = string.find(strRevers,"-")
						local itemIdStr = string.sub(strRevers,1,tmpPos-1)
						itemIdStr = string.reverse(itemIdStr)
						vo.desc = getlocal("bestMixer_record_text"..rType,{strTb[1],self:getItemName(itemIdStr)})
					elseif rType==3 then
						vo.desc = getlocal("bestMixer_record_text"..rType,{strTb[1],FormatNumber(tonumber(strTb[2]))})
					end
					table.insert(self.itemRecordList,vo)
				end
			end
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:bestMixerItemRecord(requestCallBack)
end

-- 主面板
function bestMixerVoApi:showEnterDialog(layerNum)
	if base.bestMixerSwitch~=1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	if bestMixerVoApi:checkIsLockStatus()==true then
	 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8469"),30)
	 	do return end
	end
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerDialog"
	    local td=bestMixerDialog:new()
	    local tabStr = { getlocal("bestMixer_tab_1"),getlocal("bestMixer_tab_2") }
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("bestMixer_name"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:initData(showDialog)
end

-- 可投放道具的面板
function bestMixerVoApi:showPutInDialog(layerNum,pType)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerPutInDialog"
	    local td=bestMixerPutInDialog:new(pType)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("bestMixer_title_"..pType),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestModuleData(showDialog,pType)
end

-- 指定道具专属人的面板
function bestMixerVoApi:showSelectUserDialog(layerNum,callBack)
	require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerSelectUserDialog"
    local td=bestMixerSelectUserDialog:new(callBack)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_member"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 珍品记录面板
function bestMixerVoApi:showItemRecordDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerItemRecordDialog"
	    local td=bestMixerItemRecordDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverwar_point_record"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	bestMixerVoApi:requestItemRecord(showDialog)
end

-- 选择道具的小面板
function bestMixerVoApi:showSelectPropSmallDialog(layerNum,parent,pType,callBack)
    require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerSelectPropSD"
    local td=bestMixerSelectPropSD:new()
    local params = {}
	params.layerNum = layerNum
	params.parent = parent
	params.type = pType
	params.callBack = callBack
    td:init(params)
end

-- 珍品信息的小面板
function bestMixerVoApi:showItemInfoSmallDialog(layerNum,callBack,pIdx)
    require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerPropInfoSD"
    local td=bestMixerPropInfoSD:new()
    local params = {}
	params.layerNum = layerNum
	params.callBack = callBack
	params.pIdx = pIdx
    td:init(params)
end

-- 珍品需求信息的小面板
function bestMixerVoApi:showItemNeedSmallDialog(layerNum,itemKey)
	require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerNeedListSD"
    local td=bestMixerNeedListSD:new()
    local params = {}
	params.layerNum = layerNum
	params.itemKey = itemKey
    td:init(params)
end

-- 选择需求文字的小面板
function bestMixerVoApi:showSelectTextSmallDialog(layerNum,callBack)
    require "luascript/script/game/scene/gamedialog/bestMixer/bestMixerSelectTextSD"
    local td=bestMixerSelectTextSD:new()
    td:init(layerNum,callBack)
end

-- 显示道具详情界面
function bestMixerVoApi:showPropDetailDialog(layerNum,propType,key,item)
	if propType==1 then
		require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
		local smallDialog=superEquipInfoDialog:new()
		smallDialog:init(layerNum,key,4)
	elseif propType==2 then
		armorMatrixVoApi:showInfoSmallDialog(nil,layerNum,false,key,1)
	elseif propType==3 then
		require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
		local fVo=accessoryFragmentVo:new()
		fVo:initWithData({id=key,num=""})
		accessoryVoApi:showSmallDialog(layerNum,2,fVo,nil,nil,nil,1,true)
	elseif propType==4 then
		alienWeaponVoApi:showFragmentSmallDialog(key,layerNum,nil,true)
	elseif propType==5 then
		medalVoApi:showMedalFragmentInfoDialog(item,layerNum)
	end
end

