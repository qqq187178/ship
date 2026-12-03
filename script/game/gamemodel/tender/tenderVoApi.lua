require "luascript/script/config/gameconfig/tenderCfg"
require "luascript/script/config/gameconfig/tenderSkillCfg"
-- 超时空补给舰
tenderVoApi=
{	
	initFlag = false, -- 数据初始化标记
	initTime = 0, -- 初始化时间戳

	-- 补给舰自身相关
	level = 0, -- 补给舰等级
	upgradeLv = 0, -- 补给舰的强化等级
	exp = 0, -- 当前经验值

	-- 赏金任务相关
	taskList = {}, -- 任务列表
	taskSlotBuy = 0, -- 任务已购买次数
	taskRefreshNum = 0, -- 任务已刷新次数
	taskCreateTime = 0, -- 任务下次产出时间


	-- 补给品相关
	propBuff = {}, -- 当前使用的补给品数据
	propBuffTime = 0, -- 补给品失效倒计时
	propCreateList = {}, -- 当前补给品生产列表
	propCreateNum = 0, -- 当前补给品生产列表长度
	propList = 0, -- 当前拥有的补给品列表
	propWeight = 0, -- 已经使用的背包重量
	materialList = {}, -- 当前拥有的材料列表

	shopBuyNumTb = {}, -- 商店已购买数量

	propExtCreateList = {}, -- 当前补给品生产列表
	propExtCreateNum = 0, -- 当前补给品生产列表长度

	unlockInfo = nil, -- 当前全部的需要解锁的补给品（包括已经解锁的）
	allNeedUnlockProp = {}, -- 当前全部的需要解锁的补给品（包括已经解锁的）

	-- 其他
	-- 属性对应排序
	attSort = {maxhp=1,dmg=2,accuracy=3,evade=4,crit=5,anticrit=6,arp=7,armor=8,critDmg=9,decritDmg=10},
}

function tenderVoApi:clear()
	
	self.initFlag = false -- 数据初始化标记
	self.initTime = 0 -- 初始化时间戳

	-- 补给舰自身相关
	self.level = 0 -- 补给舰等级
	self.upgradeLv = 0 -- 补给舰的强化等级
	self.exp = 0 -- 当前经验值

	-- 赏金任务相关
	self.taskList = {} -- 任务列表
	self.taskSlotBuy = 0 -- 任务已购买次数
	self.taskRefreshNum = 0 -- 任务已刷新次数
	self.taskCreateTime = 0 -- 任务下次产出时间


	-- 补给品相关
	self.propBuff = {} -- 当前使用的补给品数据
	self.propBuffTime = 0 -- 补给品失效倒计时
	self.propCreateList = {} -- 当前补给品生产列表
	self.propCreateNum = 0 -- 当前补给品生产列表长度
	self.propList = 0 -- 当前拥有的补给品列表
	self.propWeight = 0 -- 已经使用的背包重量
	self.materialList = {} -- 当前拥有的材料列表

	self.shopBuyNumTb = {} -- 商店已购买数量

	self.speedUpSmallDialog = nil

	self.propExtCreateList = {} -- 当前补给品生产列表
	self.propExtCreateNum = 0 -- 当前补给品生产列表长度

	self.unlockInfo = nil -- 已经解锁生产的补给品 
	self.allNeedUnlockProp = {} -- 当前全部的需要解锁的补给品（包括已经解锁的）
end

function tenderVoApi:getPermitLevel()
	local permitLevel = tenderCfg.main.unlocklevel or 60
	return permitLevel
end

function tenderVoApi:tenderIsOpen()
	if base.tenderSwitch==1 and playerVoApi:getPlayerLevel()>=self:getPermitLevel() then
		return true
	else
		return false
	end
end

-- 首次开启补给舰，需要在主场景地图提示箭头new
function tenderVoApi:checkMapNewPrompt()
	local bRet = true
	if self:tenderIsOpen()==true then
	    local key=base.curZoneID.."@"..playerVoApi:getUid().."@tenderMapNew"
	    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
	    if valueStr and valueStr~="" and tonumber(valueStr)==1 then
	    	bRet = false
	    end
	else
		bRet = false
	end
	return bRet
end

-- 标记已经在主场景地图提示过箭头new
function tenderVoApi:markMapNewPrompt()
    local key=base.curZoneID.."@"..playerVoApi:getUid().."@tenderMapNew"
    local valueStr=1
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function tenderVoApi:resetInitFlag()
	self.initFlag = false
end

function tenderVoApi:formatData(tenderData)
	
	self.initFlag = true

	if tenderData then

		
		-- if tenderData.day_at then
			self.initTime = base.serverTime
		-- end

		if tenderData.level then
			self.level = tonumber(tenderData.level)
		end

		if tenderData.enhancelvl then
			self.upgradeLv = tonumber(tenderData.enhancelvl)
		end

		if tenderData.exp then
			self.exp = tonumber(tenderData.exp)
		end

		-- 下次任务产出时间
		if tenderData.taskcd then
			self.taskCreateTime = tonumber(tenderData.taskcd)
		end

		if tenderData.task then
			self.taskList = tenderData.task
		end

		if tenderData.queue then
			self.propCreateList = {}
			self.propCreateNum = 0
			local tmpTime = 0
			for k,v in pairs(tenderData.queue) do
				local vo = {}
				vo.key = v[1]
				local cfg = self:getPropCfg(vo.key)
				if v[2] and tonumber(v[2])>0 then
					vo.et = tonumber(v[2])
					vo.st = vo.et - cfg.lastTime
					tmpTime = vo.et
				else
					vo.st = tmpTime
					vo.et = vo.st + cfg.lastTime
					tmpTime = vo.et
				end
				vo.color = cfg.color
				table.insert(self.propCreateList,vo)
				self.propCreateNum = self.propCreateNum + 1
			end
		end

		if tenderData.queue_ext then
			self.propExtCreateList = {}
			self.propExtCreateNum = 0
			local tmpTime = 0
			for k,v in pairs(tenderData.queue_ext) do
				local vo = {}
				vo.key = v[1]
				local cfg = self:getPropCfg(vo.key)
				if v[2] and tonumber(v[2])>0 then
					vo.et = tonumber(v[2])
					vo.st = vo.et - cfg.lastTime
					tmpTime = vo.et
				else
					vo.st = tmpTime
					vo.et = vo.st + cfg.lastTime
					tmpTime = vo.et
				end
				vo.color = cfg.color
				table.insert(self.propExtCreateList,vo)
				self.propExtCreateNum = self.propExtCreateNum + 1
			end
		end

		if tenderData.bag then
			self.propList = tenderData.bag
		end

		if tenderData.used then
			self.propBuff = tenderData.used[1]
			self.propBuffTime = tenderData.used[2]
		end

		if tenderData.weight then
			self.propWeight = tonumber(tenderData.weight)
		end

		if tenderData.material then
			self.materialList = tenderData.material
		end

		if tenderData.buycount then
			self.taskSlotBuy = tonumber(tenderData.buycount)
		end

		if tenderData.shop then
			self.shopBuyNumTb = tenderData.shop
		end

		if tenderData.info then
			self.unlockInfo = tenderData.info
		end

		self.allNeedUnlockProp = self:getAllNeedUnlockRenderProp()
	end

end

function tenderVoApi:getLevel()
	return self.level
end

-- 获取升级需要的经验
function tenderVoApi:getLevelUpNeedExp()
	if tenderCfg.level[tenderVoApi:getLevel()+1] then
		return tenderCfg.level[tenderVoApi:getLevel()+1].expNeed
	else
		return 0
	end
end

-- 获取经验的途径
function tenderVoApi:getWayForExp(layerNum,parent)
	local retTb = {}

	local function goTo1()
		if parent then
			parent:tabClick(1)
		else
			G_closeAllCommonDialog()
			self:showMainDialog(layerNum,1)
		end
	end

	local function goTo2()
		G_closeAllCommonDialog()
		self:showPropDialog(layerNum,1)
	end

	-- 悬赏任务
	local wayTb = {}
	wayTb.title = getlocal("tender_task")
	wayTb.desc = getlocal("tender_get_exp_way_1")
	wayTb.goto = goTo1
	table.insert(retTb,wayTb)

	wayTb = {}
	wayTb.title = getlocal("aw_stone_sale_reward")
	wayTb.desc = getlocal("tender_get_exp_way_2")
	wayTb.goto = goTo2
	table.insert(retTb,wayTb)

	return retTb
end

function tenderVoApi:getUpgradeLv()
	return self.upgradeLv
end

function tenderVoApi:checkUpgradeMaxLevel()
	if self:getUpgradeLv()>=tenderCfg.main.maxIntensify then
		return true
	else
		return false
	end
end

-- 检查强化条件
function tenderVoApi:checkUpgradeNeedLevel()
	if self:checkUpgradeMaxLevel()==true then
		return false,0
	end
	local needLv = tenderCfg.intensify[self:getUpgradeLv()+1].levelNeed
	if self:getLevel()>=needLv then
		return true
	else
		return false,needLv
	end
end

function tenderVoApi:getExp()
	return self.exp
end

function tenderVoApi:getInitTime()
	return self.initTime
end

-- 获取补给舰的基础属性加成配置
function tenderVoApi:getAttCfg()
	local cfg = tenderCfg.level[self.level]
	if cfg then
		return cfg.attUp
	else 
		return {}
	end
end

-- 根据属性key取得通用buff配置
function tenderVoApi:getBuffEffectCfgByAttKey(key)
	local buffIdx = G_getFleetBuffIndexByKey(key)
	local buffCfg = buffEffectCfg[buffIdx]
	return buffCfg
end

-- 根据属性key取得通用buff名字
function tenderVoApi:getBuffNameByAttKey(key)
	local buffIdx = G_getFleetBuffIndexByKey(key)
	local buffCfg = buffEffectCfg[buffIdx]
	return getlocal(buffCfg.name) or ""
end

-- 根据属性key取得排序index
function tenderVoApi:getIndexByAttKey(key)
	return self.attSort[key] or 10
end

-- 属性数据 整理排序
function tenderVoApi:getSortAtt(attTb)
	local attData = {}
    for k,v in pairs(attTb) do
    	table.insert(attData,{key=k,value=v,index=self:getIndexByAttKey(k)})
    end
    local function sortAsc(a,b)
        return a.index < b.index
    end
    table.sort(attData,sortAsc)
    return attData
end

function tenderVoApi:getTaskList()
	return self.taskList
end

-- 取得当前任务栏数
function tenderVoApi:getTaskSlotNum()
	local vipLv = playerVoApi:getVipLevel()
	return tenderCfg.main.taskPlace[vipLv]
end

-- 获取已购买任务数
function tenderVoApi:getTaskBuyCount()
	return self.taskSlotBuy
end

-- 获取购买任务需要的花费钻石
function tenderVoApi:getBuyTaskGems()
	return tenderCfg.main.taskPrice[self.taskSlotBuy+1] or 200
end

-- 获取任务下次刷新时间
function tenderVoApi:nextTaskTime()
	return self.taskCreateTime
end

-- 获取补给品名称
function tenderVoApi:getTenderPropNameByKey(key)
	return getlocal("tender_prop_name_"..key)
end

function tenderVoApi:getCfg(idx)
	local cfg1=G_clone(tenderSkillCfg.compose)

	local addNum=G_addBuff("b57")
	if addNum then
		for k,v in pairs(cfg1) do
			-- 补给品生产速度提升x%：公式=（原时长）/（1+加速比例1+加速比例2+……+加速比例n），最终秒数向上取整
			v.lastTime=math.ceil(v.lastTime/(1+addNum))
		end
	end

	local cfg2=G_clone(tenderSkillCfg.compose2)
	local cfg3=G_clone(tenderSkillCfg.compose3)
	local cfgTb={cfg1, cfg2, cfg3}
	return cfgTb[idx]
end

-- 获取可以生产的补给品列表
function tenderVoApi:getCanCreatePropList()
	local list = {}
	local cfg = self:getCfg(1)
	local lockList = {}
	for k,v in pairs(cfg) do
		v.key = k
		if v.unlockNeed and tenderVoApi:getUpgradeLv()<v.unlockNeed then
			table.insert(lockList,v)
		else
			table.insert(list,v)
		end
	end
	local cfg2 = self:getCfg(2)
	for k,v in pairs(cfg2) do
		v.key = k
		local showFlag,acName,acEnd,acStart = activityVoApi:checkTenderSpecialPropCanCreate(v.key)
		if showFlag==true and base.serverTime>=acStart and base.serverTime<acEnd then
			v.acName = acName
			v.acEndTime = acEnd
			table.insert(list,v)
		end
	end
	local function sortAsc(a,b)
        return a.color > b.color
    end
    local function sortAsc1(a,b)
        return a.color < b.color
    end
    table.sort(list,sortAsc)
    table.sort(lockList,sortAsc1)
    for k,v in pairs(lockList) do
    	table.insert(list,v)
    end
	return list
end

function tenderVoApi:getPropList()
	return self.propList
end

function tenderVoApi:getMaterialList()
	return self.materialList
end

function tenderVoApi:getPropWeight()
	return self.propWeight
end

function tenderVoApi:getMaxPropWeight()
	--b63补给舰仓库重量上限增加x（基础值+加成1+加成2+……）
	local buffNum=G_addBuff("b63") or 0
	return tenderCfg.main.maxWeight+buffNum
end

-- 补给品生产列表
function tenderVoApi:getPropCreateList()
	return self.propCreateList
end

-- 补给品生产列表长度
function tenderVoApi:getPropCreateNum()
	return self.propCreateNum
end

-- 特定补给品生产列表（时空合成器）
function tenderVoApi:getPropExtCreateList()
	return self.propExtCreateList
end

-- 特定补给品生产列表长度（时空合成器）
function tenderVoApi:getPropExtCreateNum()
	return self.propExtCreateNum
end

-- 获取基础资源数量
function tenderVoApi:getResNumNow(key)
	if key=="r1" then
		return playerVoApi:getR1()
	elseif key=="r2" then
		return playerVoApi:getR2()
	elseif key=="r3" then
		return playerVoApi:getR3()
	elseif key=="r4" then
		return playerVoApi:getR4()
	elseif key=="gold" then
		return playerVoApi:getGold()
	else
		return self:getMaterialNum(key)
	end
end

-- 获取材料道具的配置
function tenderVoApi:getMaterialCfg(key)
	return tenderSkillCfg.item[key]
end

-- 获取材料道具数量
function tenderVoApi:getMaterialNum(key)
	if self.materialList[key] then
		return self.materialList[key]
	else
		return 0
	end
end

-- 获取商店某个商品购买次数
function tenderVoApi:getShopItemBuyTimes(key)
	return self.shopBuyNumTb[key] or 0
end

-- 重置商店所有商品购买次数
function tenderVoApi:resetShopBuyTimes()
	self.shopBuyNumTb = {}
end

-- 获取补给品配方
function tenderVoApi:getPropCfg(key)
	for k,v in pairs(self:getCfg(1)) do
		if k==key then
			return v
		end
	end
	for k,v in pairs(self:getCfg(2)) do
		if k==key then
			return v
		end
	end
	for k,v in pairs(self:getCfg(3)) do
		if k==key then
			return v
		end
	end
end

-- 获取材料配置
function tenderVoApi:getMaterialCfg(key)
	return tenderSkillCfg.item[key]
end

-- 消耗其他模块的道具，需要先获取模块数据
function tenderVoApi:checkRequestOtherData(callBack,taskId)
	local taskCfg = tenderCfg.taskList[taskId]
	local cost = FormatItem(taskCfg.cost)
	cost = cost[1]
	local cType = cost.type
	local function requestCallBack()
		if callBack then
			callBack()
		end
	end
	if cType=="e" then
		accessoryVoApi:refreshData(requestCallBack)
	elseif cType=="aj" then
		alienWeaponStoneVoApi:requestInit(requestCallBack)
	elseif cType=="am" then
		armorMatrixVoApi:armorGetData(requestCallBack)
	else
		requestCallBack()
	end
end

-- 获取任务消耗物品拥有数量
function tenderVoApi:getTaskPropOwnNum(cType,key)
	local num = 0
	if cType=="o" then
		num = tankVoApi:getTankCountByItemId(tonumber(RemoveFirstChar(key)))
	elseif cType=="e" then
		local propTb = accessoryVoApi:getPropNums()
		num = propTb[key] or 0
	elseif cType=="aj" then
		num = alienWeaponStoneVoApi:getStoneNumById(key)
	elseif cType=="am" then
		if key=="exp" then
			num = armorMatrixVoApi:getArmorExp()
		end
	elseif cType=="r" then
		num = alienTechVoApi:getAlienResByType(key)
	end
	return num
end

-- 获取任务道具积分综合或者钻石综合
-- sType：1=积分 2=钻石
function tenderVoApi:getTaskCostGems(cType,cost,sType)
	local gems = 0
	local cfg = nil
	if cType=="o" then
		cfg = tenderCfg.shipScore
	elseif cType=="e" then
		cfg = tenderCfg.accessoryScore
	elseif cType=="aj" then
		cfg = tenderCfg.jewelScore
	elseif cType=="am" then
		cfg = tenderCfg.armorScore
	elseif cType=="r" then
		cfg = tenderCfg.alienScore
	end
	if cfg then
		for k,v in pairs(cost) do
			if cfg[k] then
				if sType==1 then
					gems = gems + cfg[k].score*v
				else
					gems = gems + cfg[k].gemCost*v
				end
			end
		end
	end
	return gems
end

-- 获取可以选择的舰船
-- showLevel:筛选舰船等级
function tenderVoApi:getCanSelectShips(hasTb,maxNum,showLevel,sortType,isUp)
	local tab = {}
	local allShips = G_clone(tankVoApi:getAllTanks())
	for k,v in pairs(allShips) do
		if #hasTb~=0 then
            num=v[1]
            for i,j in pairs(hasTb) do
                if j.key==k then
                    num=num-j.num
                end
            end
            if num~=0 then
                tab[k]={num}
            end
        else
            tab[k]=v
        end
	end
	if maxNum then
		for k,v in pairs(tab) do
			if v[1]>maxNum then
				v[1] = maxNum
			end
		end
	end
	local keyTb={}
    local keyTb2={}
    for k,v in pairs(tab) do
        table.insert(keyTb,{key=k})
    end
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local resultType={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
        end
    end
    for kk=1,#playerCfg.addedTanks do
    	if tonumber(playerCfg.addedTanks[kk])~=10103 then -- 不显示武装驳船
	        table.insert(resultType,tonumber(playerCfg.addedTanks[kk]))
		end
    end
    for kk=#resultType,1,-1 do
        
        for k,v in pairs(keyTb) do
            if tonumber(resultType[kk])==v.key and tab[v.key][1]>0 then
                local sortId=tonumber(tankCfg[v.key].sortId)
                local sortNum = tab[v.key][1]
                table.insert(keyTb2,{v,sortId,sortNum})
            end
        end
    end
    --按sortId排序
    local sortTb=function(a,b)
    	if sortType==1 then
    		if a[3]==b[3] then
    			return a[2]>b[2]
    		else
    			return a[3]>b[3]
    		end
    	else
    		return a[2]>b[2]
    	end
    end
    table.sort(keyTb2,sortTb)
    local tempTb={}
    for k,v in pairs(keyTb2) do
    	if showLevel==nil then
	        table.insert(tempTb,v[1])
	    else
	    	if isUp==true and tankCfg[v[1].key].level>=showLevel then
	    		table.insert(tempTb,v[1])
	    	elseif tankCfg[v[1].key].level==showLevel then
	    		table.insert(tempTb,v[1])
	    	end
    	end
    end
    return tempTb,tab
end

-- 获取所有开放舰船   数量默认为99999
-- showLevel:筛选舰船等级
function tenderVoApi:getAllOpenShips(showLevel)
 	local tab = {}
    local keyTb2 = {}
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local resultType={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
        end
    end
    for kk=1,#playerCfg.addedTanks do
    	if tonumber(playerCfg.addedTanks[kk])~=10103 then -- 不显示武装驳船
	        table.insert(resultType,tonumber(playerCfg.addedTanks[kk]))
		end
    end
    for kk=#resultType,1,-1 do
    	local key = resultType[kk]
        local sortId=tonumber(tankCfg[key].sortId)
        table.insert(keyTb2,{{key=key},sortId})
        tab[key] = {99999,0}
    end
    --按sortId排序
    local sortTb=function(a,b)
        return a[2]<b[2]
    end
    table.sort(keyTb2,sortTb)
    local tempTb={}
    for k,v in pairs(keyTb2) do
    	if showLevel==nil then
	        table.insert(tempTb,v[1])
	    else
	    	if tankCfg[v[1].key].level==showLevel then
	    		table.insert(tempTb,v[1])
	    	end
    	end
    end
    return tempTb,tab
end

-- 根据船的等级获取可以num数量的船
function tenderVoApi:getShipForLevel(hasTb,level,num,replace)
	local keyTb,shipTb
	if replace==true then
		keyTb,shipTb = self:getAllOpenShips(level)
	else
		keyTb,shipTb = self:getCanSelectShips(hasTb,num,level)
	end
	local selectNum = 0
	local retTb = {}
	for k,v in pairs(keyTb) do
		if shipTb[v.key][1]>0 then
			if (selectNum+shipTb[v.key][1])<num then
				selectNum = selectNum + shipTb[v.key][1]
				retTb["a"..v.key] = shipTb[v.key][1]
			else
				retTb["a"..v.key] = num - selectNum
				selectNum = num
			end
		end
		if selectNum>=num then
			do break end
		end
	end
	return retTb,selectNum
end

-- 获取满足point积分的船
function tenderVoApi:getShipForPoint(hasTb,point,num,replace)
	local keyTb,shipTb
	if replace==true then
		keyTb,shipTb = self:getAllOpenShips()
	else
		keyTb,shipTb = self:getCanSelectShips(hasTb,nil,nil,1)
	end
	local retTb = {}
	local selectPoint = 0
	local selectTypeNum = 0
	for k,v in pairs(keyTb) do
		if shipTb[v.key][1]>0 then
			local fKey = "a"..v.key
			local perPoint = tenderCfg.shipScore[fKey].score
			local shipNum = shipTb[v.key][1]
			local needPoint = point-selectPoint
			if (perPoint*shipNum)>needPoint then
				retTb[fKey] = math.ceil(needPoint/perPoint)
			else
				retTb[fKey] = shipNum
			end
			selectPoint = selectPoint + retTb[fKey]*perPoint
			selectTypeNum = selectTypeNum + 1
		end
		if selectPoint>=point then
			do break end
		end
		if selectTypeNum>=num then
			do break end
		end
	end
	return retTb,selectTypeNum
end

-- 数转数组
function tenderVoApi:dec2Bin(dec)
    local temp = {}
    while (dec>0) do
        quo = dec % 2
        dec = math.floor(dec / 2)
        table.insert(temp,quo)
    end
    return temp
end

-- 数组转数
function tenderVoApi:bin2Dec(tb)
	local bin = 0
	for k,v in pairs(tb) do
		bin = bin + math.pow(2,(k-1))
	end
	return bin
end


-- 获取补给品增加的属性
function tenderVoApi:getTenderPropAtt(key,value)
	local reTmp = self:dec2Bin(value)
	local retTb = {}
	local retTb1 = {}
	local attContain = self:getPropCfg(key)["attContain"]
	local result = {}
	for k,v in pairs(reTmp) do
		if v==1 then
			table.insert(retTb,attContain[k])
			local idx = self:getIndexByAttKey(attContain[k])
			result[idx] = 1
		end
	end

	return retTb,result
end

-- 通过属性key来获取强化是否对补给品有加成
function tenderVoApi:getUpgradeAttUpByAttKey(attKey)
	local retValue = 0
	local cfg = tenderCfg.intensify[self:getUpgradeLv()]
	if cfg and cfg.attMulPlusAll and cfg.attMulPlusAll[attKey] then
		retValue = cfg.attMulPlusAll[attKey]
	end
	return retValue
end

function tenderVoApi:getUsedPropData()
	if self.propBuffTime and self.propBuffTime>base.serverTime then
		return self.propBuff
	else
		return nil
	end
end

function tenderVoApi:getUsedPropTime()
	return self.propBuffTime or 0
end

-- 从仓库中取出补给品数据
function tenderVoApi:getPropDataFromList(propIdx)
	return self.propList[propIdx]
end

-- 获取当前加速所需钻石
function tenderVoApi:getProduceSpeedUpCost(cellIdx,isExt)
	local cost = 0
	local leftTime,produceVo = tenderVoApi:getProduceLeftTime(cellIdx,isExt)
	if leftTime>0 then
		local cfg = self:getPropCfg(produceVo.key)
	  	cost = math.ceil(leftTime/cfg.timeWorth)
	end
  	return cost
end

-- 获取生产队列的剩余时间
function tenderVoApi:getProduceLeftTime(cellIdx,isExt)
	local time = 0
	local produceVo = nil
	local list = nil
	if isExt==true then
		list = self.propExtCreateList
	else
		list = self.propCreateList
	end
	for k,v in pairs(list) do
		if k==cellIdx then
			time = v.et
			produceVo = v
			do break end
		end
	end
	return (time-base.serverTime),produceVo
end

-- 获取多个颜色的补给品数量
function tenderVoApi:getPropNumByColor(colorTb)
	local num = 0
	local propList = {}
	for k,v in pairs(self.propList) do
		local cfg = self:getPropCfg(v[1])
		if cfg and colorTb[cfg.color]==true then
			num = num + 1
			table.insert(propList,v)
		end
	end
	return num,propList
end

-- 计算出预计获得
function tenderVoApi:saleGetReward(saleTb)
	local reward = {}
	local idxTb = {}
	local rwdnum = 0
	local saleNum = 0
	for k,v in pairs(saleTb) do
		local cfg = nil
		if type(v)=="table" then
			saleNum = 1 -- 补给品唯一
			cfg = self:getPropCfg(v[1])
		else
			saleNum = v
			cfg = self:getMaterialCfg(k)
		end
		if cfg and cfg.decompose then
			local decompose = FormatItem(cfg.decompose)
			for kk,vv in pairs(decompose) do
				if idxTb[vv.key]~=nil and reward[idxTb[vv.key]]~=nil then
					reward[idxTb[vv.key]].num = reward[idxTb[vv.key]].num + vv.num*saleNum
				else
					vv.num = vv.num*saleNum
					table.insert(reward,vv)
					rwdnum = rwdnum + 1
					idxTb[vv.key] = rwdnum
				end
			end
		end
	end
	return reward
end

function tenderVoApi:getSkillCfg(key)
	if key==nil or key=="0" or key=="" then
		return nil
	end
	return tenderSkillCfg.skill[key]
end

function tenderVoApi:getAttAdd()
	local att = G_clone(tenderCfg.level[self.level].attUp) 
	local add = self:getUsedPropData()
	if add then
		local propBuffCfg = self:getPropCfg(add[1])
		local enlargeTb = self:getTenderPropAtt(add[1],add[2])
		for k,v in pairs(enlargeTb) do
			if att[v] then
				local attUp = propBuffCfg.attMul
				local upgradeUp = self:getUpgradeAttUpByAttKey(v)
				if upgradeUp>0 then
					attUp = attUp + upgradeUp
				end
				att[v] = att[v]*attUp
			end
		end
	end
	return att
end

function tenderVoApi:getSkillNameAndDesc(skillKey)
	if skillKey==nil or skillKey=="" or tonumber(skillKey)==0 then
		return getlocal("alliance_info_content"),getlocal("alliance_info_content")
	end
	print("getSkillNameAndDesc",skillKey)
	local cfg = self:getSkillCfg(skillKey)
	local function format(key,value)
		if key=="arp" or key=="armor" then
			return value
		else
			return (value*100).."%%"
		end
	end
	local param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param11,param12 = "","","","","", "","","","","","",""
	if cfg.attType and cfg.value then
		if cfg.attType[1] and cfg.value[1] then
			param1 = self:getBuffNameByAttKey(cfg.attType[1])
			param2 = format(cfg.attType[1],cfg.value[1])
		end
		if cfg.attType[2] and cfg.value[2] then
			param3 = self:getBuffNameByAttKey(cfg.attType[2])
			param4 = format(cfg.attType[2],cfg.value[2])
		end
		if cfg.attType[3] and cfg.value[3] then
			param5 = self:getBuffNameByAttKey(cfg.attType[3])
			param6 = format(cfg.attType[3],cfg.value[3])
		end
	end
	local fleetNameMap = { [1]=getlocal("tanke"),[2]=getlocal("jianjiche"),[4]=getlocal("zixinghuopao"),[8]=getlocal("huojianche")}
	param7 = cfg.first or 0
	param8 = cfg.diffValue or 0
	if param8>0 then
		param8 = (param8*100).."%%"
	end
	param9 = cfg.turn or 0
	if cfg.tankType then
		param10 = fleetNameMap[cfg.tankType]
	end
	if cfg.enemyType then
		param11 = fleetNameMap[cfg.enemyType]
	end
	if cfg.divisor then
		param12 = cfg.divisor
	end
	local name = getlocal(cfg.name,{"","","","","","","","","",param10})..G_LV()..cfg.level
	local desc = getlocal(cfg.description,{param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param11,param12})
	return name,desc
end

-- 整理战斗界面补给舰信息数据格式
function tenderVoApi:formatBattleTender(data)
	local retTb = {}
	if data then
		for k,v in pairs(data) do
			if v~=0 then
				local tb = Split(v,"-")
				local vo = {}
			    vo.level = tonumber(tb[1])
			    vo.upgrade = tonumber(tb[2])
			    vo.strength = tonumber(tb[3])
			    vo.key = tb[4]
			    vo.att = tonumber(tb[5])
			    vo.skill = tb[6]
			    vo.buffStrength = tonumber(tb[7])
			    vo.index = k
			    retTb[k] = vo
			end
		end
	end
	return retTb
end

-- 生新计算使用中的补给品的强度
function tenderVoApi:getPropBuffStrength(propVo)
    local strength = 0
    -- 强化等级强度
    if tenderCfg.intensify[self:getUpgradeLv()] then
        strength = strength + tenderCfg.intensify[self:getUpgradeLv()].strength
    end
    -- 补给品强度为属性条数乘以基数值
    local propBuffCfg = tenderVoApi:getPropCfg(propVo[1])
    if propBuffCfg then
        local perStr = propBuffCfg.perStr
        local result = tenderVoApi:getTenderPropAtt(propVo[1],propVo[2])
        strength = strength + SizeOfTable(result)*perStr
    end
    -- 技能强度
    if propVo[3] ~= 0 then
        strength = strength + tenderSkillCfg.skill[propVo[3]].strength
    end
    return strength
end

function tenderVoApi:getTaskDesc(key)
	local taskCfg = tenderCfg.taskList[key]
	local desc = ""
	if taskCfg then
		if taskCfg.taskType==3 then
			desc = getlocal("tender_task_desc_"..taskCfg.taskType,{taskCfg.shipScore})
		elseif taskCfg.taskType==2 then
			desc = getlocal("tender_task_desc_"..taskCfg.taskType,{taskCfg.costNum,getlocal("serverCompetition_ship_color_"..G_shipColorMap[taskCfg.costShipLevel])})
		else
			desc = getlocal("tender_task_desc_"..taskCfg.taskType)
		end
	end
	return desc
end

-- 整理战斗界面补给舰buff数据格式
function tenderVoApi:formatBattleTenderBuff(data)
    local tenderBuffTb = {}
    for k,v in pairs(data) do
        tenderBuffTb[k] = {}
        for kk,vv in pairs(v) do
            local tmp = Split(vv,"-")
            if #tmp>0 then
	            local buffVo = {}
	            buffVo.type = tmp[1]
	            buffVo.turn = tonumber(tmp[2])
	            buffVo.area = {}
	            if tmp[3]=="*" then
	            	for i=1,6 do
	            		buffVo.area[i] = true
	            	end
	            else
	            	local tmpValue = tmp[3] or 0
		            -- 第三位数据为二进制格式，1~6位=buff添加位置
		            local result = self:dec2Bin(tonumber(tmpValue))
		            for i=1,6 do
	            		buffVo.area[i] = result[i]==1 
	            	end
	           	end
	           	buffVo.deadArea = tonumber(tmp[4])
	            buffVo.deadPos = tonumber(tmp[5])
	            table.insert(tenderBuffTb[k],buffVo)
	        end
        end
    end
    return tenderBuffTb
end

function tenderVoApi:getEmailCellHeightByData(data)
	return 360
end

function tenderVoApi:getTenderScoreByData(data)
	local ret = { 0,0 }
	if base.tenderSwitch==1 and data and data.d and data.d.tender then
		local tenderData = self:formatBattleTender(data.d.tender)
		if tenderData then
			for k,v in pairs(tenderData) do
				if v.strength then
					ret[k] = v.strength
				end
			end
		end
	end
	return ret
end

-- 检查背包重量,是否可以添加
function tenderVoApi:checkBagWeight(weight)
	if (self:getPropWeight()+weight)>tenderVoApi:getMaxPropWeight() then
		return false
	else
		return true
	end
end

-- 获取强化福利
function tenderVoApi:getUpgreadeBigEffectStr(upgradeLv)
	local attStr = ""
	local upgradeCfg = tenderCfg.intensify[upgradeLv]
    if upgradeCfg.unlockCompose~=nil then
        attStr = getlocal("tender_upgrade_unlock",{tenderVoApi:getTenderPropNameByKey(upgradeCfg.unlockCompose)})
    else
        local attVal = 0
        local attTb = tenderVoApi:getSortAtt(upgradeCfg.attMulPlus)
        for k,v in pairs(attTb) do
            local nameStr = tenderVoApi:getBuffNameByAttKey(v.key)
            if attStr=="" then
                attStr = nameStr
            else
                attStr = attStr..","..nameStr
            end
            attVal = v.value
        end
        attVal = (attVal*100).."%%"
        attStr = getlocal("tender_upgrade_effect",{attStr,attVal})
    end
    return attStr
end

-- 检查生产队列是否已满
function tenderVoApi:checkProduceQueueIsFull(isExt)
	local num = 0
	local max = 0
	if isExt==true then
		num = self:getPropExtCreateNum()
		max = tenderCfg.main.newProduceLine
	else
		num = self:getPropCreateNum()
		max = tenderCfg.main.produceLine
	end
	if num>=max then
		return true
	else
		return false
	end
end

-- 悬赏任务是否有可领奖的
function tenderVoApi:checkTaskHasCanReward()
	local bRet = false
	if self.taskList then
		for k,v in pairs(self.taskList) do
			if v[3] and v[3]>0 then
				if v[3]<=base.serverTime then
					bRet = true
					do break end
				end
			end
		end
	end
	return bRet
end

-- 悬赏任务栏是否已满
function tenderVoApi:checkTaskSlotFull()
	local bRet = false
	if self.taskList then
		if SizeOfTable(self.taskList)>=tenderVoApi:getTaskSlotNum() then
			bRet = true
		end
	end
	return bRet
end

-- 生产补给品是否有完成的
function tenderVoApi:checkProduceHasCanReward()
	local bRet = false
	if self.propCreateList then
		for k,v in pairs(self.propCreateList) do
			if v.et<=base.serverTime then
				bRet = true
				do break end
			end
		end
	end
	return bRet
end

-- 建筑头顶图标点击跳转
function tenderVoApi:gotoDialogForCue(cueId,layerNum)
	if cueId==1 then
		tenderVoApi:showMainDialog(layerNum,1)
	elseif cueId==2 then
		tenderVoApi:showTechDialog(layerNum,1)
	elseif cueId==3 then
		tenderVoApi:showPropDialog(layerNum,2)
	elseif cueId==4 then
		tenderVoApi:showMainDialog(layerNum,1)
	elseif cueId==6 then -- 跳到时空合成器
		tenderVoApi:showPropComposeDialog(layerNum, 0)
	end
end

-- 执行任务之后，扣除消耗
function tenderVoApi:taskExecuteCost(cost,costType)
	if cost==nil then
		do return end
	end
	if costType=="o" then
		local costNum = SizeOfTable(cost)
		local num = 1
		for k,v in pairs(cost) do
			local itemId = tonumber(RemoveFirstChar(k))
			if num==costNum then
				tankVoApi:addTank(itemId,v*(-1),true)
			else
				tankVoApi:addTank(itemId,v*(-1))
			end
			num = num + 1
		end
	else
		local costTb = FormatItem(cost)
		if costTb and SizeOfTable(costTb)>0 then
			local cType = costTb[1].type
			if cType=="o" then
				local costNum = SizeOfTable(costTb)
				local num = 1
				for k,v in pairs(costTb) do
					local itemId = tonumber(RemoveFirstChar(v.key))
					if num==costNum then
						tankVoApi:addTank(itemId,v.num*(-1),true)
					else
						tankVoApi:addTank(itemId,v.num*(-1))
					end
					num = num + 1
				end
			elseif cType=="e" then
				if accessoryVoApi:getFlag()==1 then
					for k,v in pairs(costTb) do
						accessoryVoApi:changePropNums(v.key,v.num*(-1))
					end
				end
			elseif cType=="aj" then
				if alienWeaponStoneVoApi:getInitFlag()==true then
					for k,v in pairs(costTb) do
						alienWeaponStoneVoApi:changeStoneNumById(v.key,v.num*(-1))
					end
				end
			elseif cType=="am" then
				if armorMatrixVoApi:getInitFlag()==true then
					for k,v in pairs(costTb) do
						if v.key then
							armorMatrixVoApi:addArmorExp(armorMatrixVoApi:getArmorExp()-v.num)
						end
					end
				end
			elseif cType=="r" then
				if alienTechVoApi:getFlag()==1 then
					for k,v in pairs(costTb) do
						local num = alienTechVoApi:getAlienResByType(v.key) - v.num
						alienTechVoApi:setAlienResByType(v.key,num)
					end
				end
			end
		end
	end
end

function tenderVoApi:useGetTender(pid)
	if pid==nil or base.tenderSwitch~=1 then
		do return end
	end
	local id = tonumber(RemoveFirstChar(pid)) 
	if id>=4954 and id<=5054 then
		self:resetInitFlag()
	end
end

-- 刷新整个模块的数据
function tenderVoApi:refreshData(callBack)
	self:resetInitFlag()
	self:initData(callBack)
end

function tenderVoApi:getTenderRequest(callBack)
	local function getDataSuccess(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
                callBack()
            end
		end
	end

	local cmd="tender.tender.get"
	local params={}
	local callback=getDataSuccess

	return cmd,params,callback
end

function tenderVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	-- if self.initFlag==true then
	-- 	if callBack then
	-- 		callBack()
	-- 	end
	-- else
		socketHelper:tenderInit(initCallBack)
	-- end
end

-- 补给舰升级
function tenderVoApi:requestLevelUp(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderLevelUp(requestCallBack)
end

-- 补给舰强化
function tenderVoApi:requestUpgrade(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderUpgrade(requestCallBack)
end

-- 补给品生产
-- 相关活动名称
function tenderVoApi:requestProduce(callBack,key,acName)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	local tenderPropCfg = self:getPropCfg(key)
	if tenderPropCfg.composeType==20 then -- 指定生产 时空合成器
		socketHelper:tenderExtProduce(requestCallBack,key)
	else
		socketHelper:tenderProduce(requestCallBack,key,acName)
	end
end

-- 补给品生产领奖
function tenderVoApi:requestProduceCollect(callBack,idx,isExt)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	if isExt==true then -- 指定生产 时空合成器
		socketHelper:tenderExtCollect(requestCallBack,idx)
	else
		socketHelper:tenderProduceCollect(requestCallBack,idx)
	end
end

-- 补给品生产加速
function tenderVoApi:requestProduceSpeedUp(callBack,cost,idx,isExt)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	if isExt==true then -- 指定生产 时空合成器
		socketHelper:tenderExtSpeedUp(requestCallBack,idx,cost)
	else
		socketHelper:tenderProduceSpeedUp(requestCallBack,cost,idx)
	end
end

-- 补给品生产加速
function tenderVoApi:requestProduceSpeedUpUseProp(callBack,pid,num,idx,isExt)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	if isExt==true then -- 指定生产 时空合成器
		socketHelper:tenderExtSpeedUpByItem(requestCallBack,idx,pid)
	else
		socketHelper:tenderProduceSpeedUpUseProp(requestCallBack,pid,num,idx)
	end
end

-- 补给品生产删除
function tenderVoApi:requestProduceDelete(callBack,idx,isExt)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	if isExt==true then -- 指定生产 时空合成器
		socketHelper:tenderExtCancel(requestCallBack,idx)
	else
		socketHelper:tenderProduceDelete(requestCallBack,idx)
	end
end

-- 补给品使用
function tenderVoApi:requestPropUse(callBack,idx,pid)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderPropUse(requestCallBack,idx,pid)
end

-- 单个补给品分解
function tenderVoApi:requestPropSale(callBack,idx,pid)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("tender.bag.refresh",{index=1})
			eventDispatcher:dispatchEvent("tender.bag.refresh",{index=2})
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderPropSale(requestCallBack,idx,pid)
end

-- 补给品批量分解
function tenderVoApi:requestPropBulkSale(callBack,color)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("tender.bag.refresh",{index=1})
			eventDispatcher:dispatchEvent("tender.bag.refresh",{index=2})
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderPropBulkSale(requestCallBack,color)
end

-- 材料道具分解
function tenderVoApi:requestMaterialSale(callBack,items)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("tender.bag.refresh",{index=2})
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderMaterialSale(requestCallBack,items)
end

-- 任务购买
function tenderVoApi:requestTaskBuy(callBack,cost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderTaskBuy(requestCallBack,cost)
end

-- 任务更换
function tenderVoApi:requestTaskRefresh(callBack,idx,tid,cost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderTaskRefresh(requestCallBack,idx,tid)
end

-- 任务删除
function tenderVoApi:requestTaskRemove(callBack,idx,tid)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderTaskRemove(requestCallBack,idx,tid)
end

-- 任务执行
function tenderVoApi:requestTaskExecute(callBack,idx,tid,cost,items,itemlack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if cost and cost>0 then
				playerVoApi:setGems(playerVoApi:getGems() - cost)
			end
			if items then
				self:taskExecuteCost(items,"o")
			end
			if callBack then
				callBack()
			end
		else
			self:refreshData(callBack)
		end
	end
	socketHelper:tenderTaskExecute(requestCallBack,idx,tid,cost,items,itemlack)
end

-- 任务领奖
function tenderVoApi:requestTaskReward(callBack,idx,tid,cost)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems() - cost)
			if callBack then
				callBack()
			end
			eventDispatcher:dispatchEvent("tender.buff.refresh")
		end
	end
	socketHelper:tenderTaskReward(requestCallBack,idx,tid,cost)
end

-- 商店兑换
function tenderVoApi:requestShopBuy(callBack,itemId,num)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderShopBuy(requestCallBack,itemId,num)
end

-- 消耗道具解锁补给舰
function tenderVoApi:requestTenderUnlock(tenderPropId, callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:tenderExtUnlock(requestCallBack, tenderPropId)
end

function tenderVoApi:showEnterDialog(layerNum)
	if base.tenderSwitch~=1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	require "luascript/script/game/scene/gamedialog/tender/tenderDialog"
    local td=tenderDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("sample_build_name_107"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

function tenderVoApi:showMainDialog(layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/tender/tenderMainDialog"
    local td=tenderMainDialog:new(tabIdx)
	local tbArr={getlocal("tender_name"),getlocal("tender_task")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tender_name"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 补给品界面
function tenderVoApi:showPropDialog(layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/tender/tenderPropDialog"
    local td=tenderPropDialog:new(tabIdx)
	local tbArr={getlocal("startProduce"),getlocal("sample_build_name_10"),getlocal("alienMines_troops")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tender_prop_name"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 时空合成器
function tenderVoApi:showPropComposeDialog(layerNum,tabIdx, unlockTenderPropId)
	require "luascript/script/game/scene/gamedialog/tender/tenderPropComposeDialog"
    local td=tenderPropComposeDialog:new(tabIdx, unlockTenderPropId)
	local tbArr={getlocal("startProduce"),getlocal("alienMines_troops")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tender_compose_name"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 补给舰强化小面板
function tenderVoApi:showUpgradeSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/tender/tenderUpgradeSmallDialog"
    local td=tenderUpgradeSmallDialog:new()
    td:init(layerNum,parent)
end

-- 补给品生产小面板
function tenderVoApi:showPropCreateSmallDialog(layerNum,parent,propData)
    require "luascript/script/game/scene/gamedialog/tender/tenderPropCreateSmallDialog"
    local td=tenderPropCreateSmallDialog:new(propData)
    td:init(layerNum,parent)
end

-- 任务执行消耗面板
function tenderVoApi:showTaskExecuteSmallDialog(layerNum,parent,cellIdx,taskId)
	require "luascript/script/game/scene/gamedialog/tender/tenderTaskExecuteSmallDialog"
    local td=tenderTaskExecuteSmallDialog:new()
    td:init(layerNum,parent,cellIdx,taskId)
end

--补给舰科技
function tenderVoApi:showTechDialog(layerNum,tabIdx, unlockTenderPropId)
	if G_checkSwitchOpen("tenderTechSwitch") == false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),28)
		do return end
	end
	if tenderVoApi:getLevel() < tenderTechVoApi:getConfig().NeedTenderLv then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_kjjh_lb_tipsLevelLimit",{tenderTechVoApi:getConfig().NeedTenderLv}),28)
		do return end
	end
	require "luascript/script/game/scene/gamedialog/tender/tenderTechDialog"
    local td=tenderTechDialog:new(tabIdx, unlockTenderPropId)
	local tbArr={getlocal("tendertech_tech"),getlocal("tendertech_startProduce")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tenderTech"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 任务执行消耗面板(需要手动选择)
-- selectType: 1=分类选择  2=跨等级选择，积分选够即可
function tenderVoApi:showTaskExecuteSelectDialog(layerNum,parent,cellIdx,taskId,selectType)
    if selectType==1 then
    	require "luascript/script/game/scene/gamedialog/tender/tenderTaskExecuteSelectTypeDialog"
	    local td=tenderTaskExecuteSelectTypeDialog:new(parent,cellIdx,taskId)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("tender_task_execute_tile"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    else
    	require "luascript/script/game/scene/gamedialog/tender/tenderTaskExecuteSelectDialog"
	    local td=tenderTaskExecuteSelectDialog:new(parent,cellIdx,taskId)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("tender_task_execute_tile"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    end
end

-- 显示补给品信息小面板
function tenderVoApi:showPropInfoSmallDialog(layerNum,parent,propIdx,display,propInfo)
	require "luascript/script/game/scene/gamedialog/tender/tenderPropInfoSmallDialog"
    local td=tenderPropInfoSmallDialog:new()
    td:init(layerNum,parent,propIdx,display,propInfo)
end

-- 显示材料道具信息小面板
function tenderVoApi:showMaterialInfoSmallDialog(layerNum,parent,propKey)
	require "luascript/script/game/scene/gamedialog/tender/tenderMaterialInfoSmallDialog"
    local td=tenderMaterialInfoSmallDialog:new()
    td:init(layerNum,parent,propKey)
end

-- 补给品生产加速小面板
function tenderVoApi:showSpeedUpSmallDialog(layerNum,speedType,id,callback,isExt)
    if self.speedUpSmallDialog~=nil then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
    local function disposeCallBack()
        self.speedUpSmallDialog = nil
    end
    require "luascript/script/componet/speedUpPropSmallDialog"
    self.speedUpSmallDialog=speedUpPropSmallDialog:new(speedType,id,callback,disposeCallBack,isExt)
    self.speedUpSmallDialog:init(layerNum+1)
end

-- 批量分解的面板
function tenderVoApi:showBulkSaleDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tender/tenderPropBulkSaleDialog"
	local smallDialog=tenderPropBulkSaleDialog:new()
	smallDialog:init(layerNum)
end

-- 分解所得预览界面
function tenderVoApi:showSaleRewardDialog(sVoTb,layerNum,callback,bulkFlag)
	require "luascript/script/game/scene/gamedialog/tender/tenderPropSaleRewardSmallDialog"
	local sd=tenderPropSaleRewardSmallDialog:new(sVoTb,callback,bulkFlag)
	sd:init(layerNum)
end

-- 补给舰经验来源界面
function tenderVoApi:showGetExpSmallDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/tender/tenderGetExpSmallDialog"
	local sd=tenderGetExpSmallDialog:new()
	local item = {name=getlocal("tender_prop_exp_name"),pic="tender_exp_icon.png",desc="tender_prop_exp_desc",iconbg="blueBg.png",key="exp",type="ten"}
	local challangeList = tenderVoApi:getWayForExp(layerNum,parent) or {}
	sd:init(item,(self:getExp() or 0),(self:getLevelUpNeedExp() or 0),challangeList,layerNum)
end

-- 战斗界面查看补给品信息
function tenderVoApi:showTenderBattleInfoSmallDialog(layerNum,propData,closeCallBack)
	require "luascript/script/game/scene/gamedialog/tender/tenderBattleInfoSmallDialog"
	local sd=tenderBattleInfoSmallDialog:new()
	local layer = sd:init(layerNum,propData,closeCallBack)
	return sd
end

-- 分解材料道具选择面板 通用面板
function tenderVoApi:showSelectNumSmallDialog(layerNum,parent,maxNum,callback,showCost,titleStr)
	require "luascript/script/game/scene/gamedialog/tender/tenderSelectNumSmallDialog"
	local sd=tenderSelectNumSmallDialog:new()
	sd:init(layerNum,parent,maxNum,callback,showCost,titleStr)
end

-- 显示任务选择舰队界面
function tenderVoApi:showTaskSelectShipDialog(layerNum,callback,keyTb,shipTb,defaultNum,selectPoint,needPoint)
	require "luascript/script/game/scene/gamedialog/tender/tenderTaskSelectShipDialog"
	local sd=tenderTaskSelectShipDialog:new()

	local params = {}
	params.layerNum = layerNum
    params.callBack = callback
    params.keyTable = keyTb
    params.shipTb = shipTb
    params.defaultNum = defaultNum
    params.selectPoint = selectPoint
    params.needPoint = needPoint

	sd:init(params)
end

-- 显示补给品生产预览小面板
function tenderVoApi:showPropCreateDisplayDialog(layerNum,propKey)
	local propBuffCfg = self:getPropCfg(propKey)
	if propBuffCfg then
		local tabStr = {getlocal(propBuffCfg.description,{propBuffCfg.attNum[1].."~"..propBuffCfg.attNum[2]})}
		tipShowSmallDialog:showStrInfo(layerNum,true,true,nil,getlocal("tender_preview"),tabStr,nil,G_t11)
	end
end

-- 补给品解锁弹板
function tenderVoApi:showPropUnlockDialog(layerNum,parent,propData,unlockCallBack)
    require "luascript/script/game/scene/gamedialog/tender/tenderPropUnlockSmallDialog"
    local td=tenderPropUnlockSmallDialog:new(propData)
    td:init(layerNum,unlockCallBack,parent)
end


---------------------------- 时空合成器 -----------------------------
-- 获取指定补给品列表
function tenderVoApi:getAppointPropListOld()
	local cfg = self:getCfg(3)
	local list = {}
	for k,v in pairs(cfg) do
		if v.isShow == 1 then
			v.key = k
			table.insert(list,v)
		end 
	end
	local function sortAsc(a,b)
		if a.color==b.color then
			return tonumber(RemoveFirstChar(a.key)) > tonumber(RemoveFirstChar(b.key))
		else
	        return a.color > b.color
		end
    end
    table.sort(list,sortAsc)
	return list
end

-- 新的可指定生产的补给品列表
-- 排序规则：可解锁＞新增未解锁橙＞解锁橙＞原橙＞解锁紫＞原紫＞以前未解锁橙＞以前未解锁紫
function tenderVoApi:getAppointPropList()
	local cfg = self:getCfg(3)
	local list = {}
	for k,v in pairs(cfg) do
		if v.isShow == 1 then
			v.key = k
			local tenderState
			if v.unlockProp == nil then
				tenderState = 0
			else
				tenderState = self:getTenderUnlockState(v)
			end
			v.sortId = v.color*10000 + tenderState * 1000 + tonumber(RemoveFirstChar(k))
			table.insert(list,v)
		end 
	end
	local function sortAsc(a,b)
		return a.sortId > b.sortId
    end
    table.sort(list,sortAsc)
	return list
end

-- 获取某个补给品的解锁状态 60 新的可解锁的 50 道具足够可解锁 40 新未解锁的（isNew = 1）2 新已解锁的 1 旧的已解锁的 -100 旧的不能解锁的
function tenderVoApi:getTenderUnlockState(tenderCfgData)
	local state = 0
	if tenderCfgData and tenderCfgData.unlockProp ~= nil then -- 需要解锁的
		local unlock = self:checkUnlock(tenderCfgData.key)
		if unlock == false then -- 没解锁的
			state = -100
			if self:unlockEnabled(tenderCfgData.key) then -- 可解锁的
				if tenderCfgData.isNew == 1 then
					state = 60
				else
					state = 50
				end
			elseif tenderCfgData.isNew == 1 then -- 新的未解锁的
				state = 40
			end
		else
			if tenderCfgData.isNew == 1 then
				state = 2
			else
				state = 1
			end
		end
	end
	return state
end

-- 判断某个补给品是否已经解锁
function tenderVoApi:checkUnlock(tenderPropId)
	local unlock = true
	if self.allNeedUnlockProp and (self.allNeedUnlockProp[tenderPropId] == 0) then -- 已经解锁的和不需要解锁的
		unlock = false
	end
	return unlock
end

-- 判断某个未解锁的补给品是否可解锁
function tenderVoApi:unlockEnabled(tenderPropId)
	local enabled = false
	local unlockItem
	if self:checkUnlock(tenderPropId) == false then
		local tenderCfgData = self:getCfg(3)[tenderPropId]
		unlockItem = FormatItem(tenderCfgData.unlockProp)[1]
		if bagVoApi:getItemNumId(unlockItem.id) >= unlockItem.num then
			enabled = true
		end
	end
	return enabled, unlockItem
end

-- 所有可展示的需要解锁生产的补给品
function tenderVoApi:getAllNeedUnlockRenderProp()
	local tb = {}
	local allProp = self:getCfg(3)
	for k,v in pairs(allProp) do
		local unlock = 0
		if v.isShow == 1 and v.unlockProp ~= nil then
			if self.unlockInfo and self.unlockInfo.unlock and self.unlockInfo.unlock[k] == 1 then
				unlock = 1
			end
			tb[k] = unlock
		end
	end
	return tb
end

-- 判断是否有可解锁的补给品（建筑头顶上来回晃的提示要用到，还有界面里面的红点）
function tenderVoApi:checkHasCanUnlock()
	local tenderPropId
	local unlockProp
	for k,v in pairs(self.allNeedUnlockProp) do
		if v == 0 then
			local enabled, unlockItem = self:unlockEnabled(k)
			if enabled == true then
				tenderPropId = k
				unlockProp = unlockItem
				do break end
			end
		end 
	end
	return tenderPropId, unlockProp
end

function tenderVoApi:showAppointPropInfo(layerNum,parent,key)
	local tenderPropCfg = self:getPropCfg(key)
	local propInfo = {}
	propInfo[1] = key
	propInfo[2] = self:bin2Dec(tenderPropCfg.attContain)
	propInfo[3] = tenderPropCfg.skill
	self:showPropInfoSmallDialog(layerNum,parent,0,true,propInfo)
end

-- 检测补给品是否为特定 时空合成器
function tenderVoApi:checkPropIsExtend(key)
	local tenderPropCfg = self:getPropCfg(key)
	if tenderPropCfg.composeType==20 then
		return true
	end
	do return false end
end

-- 获取补给品数量
function tenderVoApi:getPropNumFromBag(key)
  local num = 0
  if self.propList then
    for k,v in pairs(self.propList) do
      if v[1]==key then
        num = num + 1
      end
    end
  end
  return num
end

-- 战力提升引导 补给舰界面显示几条
function tenderVoApi:getTenderPowerGuideNum()
	local num = 2
	if tenderTechVoApi:checkOpen() == true then -- 需要判断补给舰科技是否开启
		num = num + 1 
	end
	return num
end

