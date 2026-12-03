-- 飞机的数据接口
planeOverLoadVoApi={
    posList = {},--控制室槽位装配信息
    openTb = {},--7，8号位解锁情况
    holeList={},--装置孔装配信息
	partList={},-- 当前玩家拥有的控制室零件table，里面都是planePartVo
	partFragmentList={},-- 当前玩家拥有的控制室零件碎片table，里面都是planePartFragmentVo
	deviceList={},-- 当前玩家拥有的过载装置table，里面都是planeDeviceVo

	partExp = nil,--经验
    deviceExp=nil,--强化经验

    e1Num = nil,--高品质零件突破消耗道具

	lotteryInfo = {}, -- 抽奖信息
    initFlag = nil,--数据初始化标识

    effectIndexTb = nil,--激活套装
	hadFlag = false,--是否有套装被激活
    require "luascript/script/config/gameconfig/overloadCfg"
}

-- 清理
function planeOverLoadVoApi:clear()
	self.posList = {}
	self.openTb = {}
	self.holeList = {}
	self.partList = {}
	self.partFragmentList = {}
	self.deviceList = {}

	self.partExp = nil
	self.deviceExp = nil
	self.e1Num = nil

    self.lotteryInfo = {}
	self.initFlag = nil

	self.effectIndexTb = nil--激活套装
	self.hadFlag = false
end

----------------------------------获取配置----------------------------------
function planeOverLoadVoApi:getUnlockLv()
	return overloadCfg.main.unlocklevel
end
function planeOverLoadVoApi:getGuildPara1()
	return overloadCfg.main.guildPara1
end
function planeOverLoadVoApi:getPosNums()
	return SizeOfTable(overloadCfg.control)
end
--槽位配置
function planeOverLoadVoApi:getPosCfgByIndex(posIndex)
	return overloadCfg.control[posIndex]
end

--槽位上装置孔配置
function planeOverLoadVoApi:getPosPlaceCfgByIndex(posIndex)
	return overloadCfg.control[posIndex].place
end

--零件配置
function planeOverLoadVoApi:getPartCfgById(partId)
	return overloadCfg.component[partId]
end

--零件碎片配置
function planeOverLoadVoApi:getPartFragmentCfgById(partFragmentId)
	return overloadCfg.fragment[partFragmentId]
end

--装置配置
function planeOverLoadVoApi:getDeviceCfgById(deviceId)
	return overloadCfg.guozai[deviceId]
end

--获得过载装置的属性集合，分类显示用
function planeOverLoadVoApi:getDeviceAttTypeTb(placeType)
	local tb = {}
	local tb2 = {}
	for k,v in pairs(overloadCfg.guozai) do
		if placeType == nil or v.type == placeType then
			local attType = string.sub(k,1,-2)
			if tb2[attType] == nil then
				table.insert(tb,attType)
				tb2[attType] = tonumber(RemoveFirstChar(attType))
			end
		end
	end
	local function sortFunc(a,b)
        return tb2[a] < tb2[b]
    end
	table.sort(tb,sortFunc)
	return tb,tb2
end

--套装配置
function planeOverLoadVoApi:getSuitCfg()
	return overloadCfg.gzsuit
end

--套装配置
function planeOverLoadVoApi:getSuitCfgByIndex(index)
	return overloadCfg.gzsuit[index]
end


--根据零件id得到零件类型
function planeOverLoadVoApi:getPartTypeById(partId)
	return string.sub(partId,1,-2)
end

--根据零件id得到零件品质
function planeOverLoadVoApi:getPartColorById(partId)
	return tonumber(string.sub(partId,-1,-1))
end

function planeOverLoadVoApi:getPartFColorById(partFragmentId)
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(partFragmentId)
	if partFragmentCfg then
		return planeOverLoadVoApi:getPartColorById(partFragmentCfg.component)
	end
	return 1
end

function planeOverLoadVoApi:getDeviceColorById(deviceId)
	return tonumber(string.sub(deviceId,-1,-1))
end

--零件分解的经验返还比例
function planeOverLoadVoApi:getDecomposExpBack()
	return overloadCfg.main.expBack
end

--零件分解的碎片返还比例
function planeOverLoadVoApi:getDecomposFragmentBack()
	return overloadCfg.main.fragmentBack
end

--过载装置强化上限
function planeOverLoadVoApi:getMaxEnhance()
	return overloadCfg.main.openEnhance
end

function planeOverLoadVoApi:getStrongAttMul()
	return overloadCfg.main.attMul
end

function planeOverLoadVoApi:getPartNameById(partId)
	local partType = self:getPartTypeById(partId)
	return getlocal("plane2_partName_"..partType)
end

function planeOverLoadVoApi:getPartFragmentNameById(partFragmentId)
	local partFragmentCfg = self:getPartFragmentCfgById(partFragmentId)
	return getlocal("plane2_partFragmentName",{self:getPartNameById(partFragmentCfg.component)})
end

function planeOverLoadVoApi:getDeviceNameById(deviceId)
	-- return getlocal("plane2_deviceName_"..deviceId)
	local color = self:getDeviceColorById(deviceId)
	local attType = string.sub(deviceId,1,-2)
	return getlocal("plane2_deviceName_quality"..color)..getlocal("plane2_deviceName_"..attType)
end

function planeOverLoadVoApi:getNameColorByIndex(colorIndex)
	if colorIndex == 2 then
		return G_ColorEquipGreen
	elseif colorIndex == 3 then
		return G_ColorBlue
	elseif colorIndex == 4 then
		return G_ColorPurple
	elseif colorIndex == 5 then
		return G_ColorOrange
	elseif colorIndex == 6 then
		return G_ColorRed
	end

	return G_ColorWhite
end

function planeOverLoadVoApi:getSuitDescByCfg(suitCfg)
	local descStr = ""
    if suitCfg.type == 1 then
        descStr = getlocal("plane2_suit_desc1",{getlocal("plane_name_"..suitCfg.plane[1]),getlocal("plane_name_"..suitCfg.plane[2])})
    elseif suitCfg.type == 4 then
    	descStr = getlocal(buffEffectCfg[suitCfg.attType].name)
    else
    	local tankNameTb = {t1=getlocal("tanke"),t2=getlocal("jianjiche"),t4=getlocal("zixinghuopao"),t8=getlocal("huojianche")}
    	if suitCfg.type == 2 then
	        descStr = getlocal("plane2_suit_desc2",{tankNameTb["t"..suitCfg.restrainAdd[1]],tankNameTb["t"..suitCfg.restrainAdd[2]]})
	    else
	        descStr = getlocal("plane2_suit_desc3",{tankNameTb["t"..suitCfg.shipType[1]],tankNameTb["t"..suitCfg.shipType[2]]})
	    end
	end
	return descStr
end

function planeOverLoadVoApi:getShowAttCfg()
	return overloadCfg.main.showAtt
end

function planeOverLoadVoApi:getPartMaxLevel()
	return overloadCfg.main.componentMaxLevel
end

------------------------------------全局----------------------------------
--系统是否开放 1 已开启 0 玩家等级不足 -1 开关未开
function planeOverLoadVoApi:checkIsOpen()
	if base.plane == 1 and base.plane2 == 1 then
		if playerVoApi:getPlayerLevel() >= self:getUnlockLv() then
			return 1--已开启
		end
		return 0--玩家等级不足
	end
	return -1--开关未开
end

function planeOverLoadVoApi:tick()
end

function planeOverLoadVoApi:getInitFlag()
	return self.initFlag
end

function planeOverLoadVoApi:needInitData()
	if self:checkIsOpen()==1 and planeOverLoadVoApi:getInitFlag()~=true then
		return true
	else
		return false
	end
end

-- 初始化数据
function planeOverLoadVoApi:initData(pData)
	if pData then
		if pData.pused and type(pData.pused) == "table" then
		    self.posList = pData.pused
	    end

	    --7、8位置上开放时需要钻石购买  该字段记录是否已购买  {7,8}
	    if pData.open and type(pData.open) == "table" then
		    self.openTb = pData.open
	    end

	    if pData.aused and type(pData.aused) == "table" then
		    self.holeList = pData.aused
	    end

	    if pData.pinfo and type(pData.pinfo) == "table" then
		    self.partList = {}
		    require "luascript/script/game/gamemodel/plane/planePartVo"--零件
		    for k,v in pairs(pData.pinfo) do
		     	local partVo = planePartVo:new(k)
		     	partVo:initWithData(v)
		     	self.partList[k] = partVo
		    end
	    end

	    if pData.plock and type(pData.plock) == "table" then
	    	for k,v in pairs(pData.plock) do
	    		if v then
	    			local partVo = self:getPartVoById(v)
	    			if partVo then
	    				partVo:setLock(true)
	    			end
	    		end
	    	end
	    end

	    if pData.pfinfo and type(pData.pfinfo) == "table" then
		    self.partFragmentList = {}
		    require "luascript/script/game/gamemodel/plane/planePartFragmentVo"--零件碎片
		    for k,v in pairs(pData.pfinfo) do
		    	if v and tonumber(v) > 0 then
			     	local partFragmentVo = planePartFragmentVo:new(k)
			     	partFragmentVo:setNum(tonumber(v))
			     	self.partFragmentList[k] = partFragmentVo
			    end
		    end
	    end

	    if pData.apparatus and type(pData.apparatus) == "table" then
	    	self.deviceList = {}
	    	require "luascript/script/game/gamemodel/plane/planeDeviceVo"--过载装置
		    for k,v in pairs(pData.apparatus) do
		    	if v and v[1] > 0 then
			     	local deviceVo = planeDeviceVo:new(k)
			     	deviceVo:initWithData(v)
			     	self.deviceList[k] = deviceVo
			    end
		    end
	    end

	    if pData.exp then
		    self.partExp = tonumber(pData.exp) or 0
	    end

	    if self.deviceExp == nil then
	    	self.deviceExp = {0,0}
	    end

	    if pData.wexp then--黑的用bexp 白的应wexp
		    self.deviceExp[1] = pData.wexp
	    end

	    if pData.bexp then--黑的用bexp 白的应wexp
		    self.deviceExp[2] = pData.bexp
	    end

	    if pData.e then
	    	self.e1Num = pData.e
	    end

	    if pData.lottery then
			self.lotteryInfo = pData.lottery
		end
        self.initFlag = true
	end
end

------------------------------------基础----------------------------------
--零件升级所需经验
function planeOverLoadVoApi:getPartExp()
	if self.partExp then
		return self.partExp
	end
	return 0
end

--装置升级所需经验 1 白 2 黑
function planeOverLoadVoApi:getDeviceExpByType(dType)
	if self.deviceExp then
		if dType == 1 then
			return self.deviceExp[1]
		end
		return self.deviceExp[2]
	end
	return 0
end

function planeOverLoadVoApi:getE1Num()
	if self.e1Num then
		return self.e1Num
	end
	return 0
end
--noLocked 不要锁定的
function planeOverLoadVoApi:getPartListForBag(noLocked,sortFlag)
	local showPartTb= {}
	if self.partList then
		for k,v in pairs(self.partList) do
			if v and self:getPartPosedIndex(v:getId()) == nil and (noLocked == nil or (noLocked==true and v:isLock() == false)) then--已装配的零件不再显示在仓库中
				table.insert(showPartTb,v:getId())
			end
		end
		if SizeOfTable(showPartTb) > 1 and sortFlag == true then
			local aColor,bColor
			local function sortFunc(a,b)
				aColor = self:getPartColorById(a)
				bColor = self:getPartColorById(b)
				if aColor == bColor then
                    return tonumber(RemoveFirstChar(self:getPartTypeById(a))) > tonumber(RemoveFirstChar(self:getPartTypeById(b)))
				end
				return aColor > bColor
	        end
	        table.sort(showPartTb,sortFunc)
	    end
	end		
	return showPartTb
end

function planeOverLoadVoApi:getPartFragmentListForBag(sortFlag)
	local showPartFTb = {}
	if self.partFragmentList then
		for k,v in pairs(self.partFragmentList) do
			if v then
				table.insert(showPartFTb,v:getId())
			end
		end
		if SizeOfTable(showPartFTb) > 1 and sortFlag == true then
			local aFVo,bFVo,aColor,bColor
			local function sortFunc(a,b)
				aFVo = self:getPartFragmentVoById(a)
				bFVo = self:getPartFragmentVoById(b)
				if aFVo and bFVo then
					aColor = aFVo:getColor()
					bColor = bFVo:getColor()
					if aColor and bColor then
	                    if aColor == bColor then
		                    return aFVo:getType() > bFVo:getType()
						end
						return aColor > bColor
					end
				end
	            return true
	        end
	        table.sort(showPartFTb,sortFunc)
	    end
	end
		
	return showPartFTb
end

function planeOverLoadVoApi:getDeviceListForBag(typeTb)
	local showDeviceTb = {}
	if self.deviceList then
		local placedTb = self:getAllDevicePlacedNum()
		local deviceTb = {}
		for k,v in pairs(self.deviceList) do
			if v and (typeTb == nil or typeTb[v:getType()] == 1) then
				local num = v:getNum()
				local usedNum = 0
				if placedTb[k] then
					usedNum = placedTb[k]
				end
				if num > usedNum then
					deviceTb[v:getId()] = v
					table.insert(showDeviceTb,{v:getId(),num - usedNum})
				end
			end
		end
		if SizeOfTable(showDeviceTb) > 1 then
			local aVo,bVo,aValue,bValue
			local function sortFunc(a,b)
				aVo = deviceTb[a[1]]
				bVo = deviceTb[b[1]]
				aValue = aVo:getType()
				bValue = bVo:getType()
				if aValue == bValue then
					aValue = aVo:getColor()
					bValue = bVo:getColor()
					if aValue == bValue then
						aValue = tonumber(RemoveFirstChar(Split(a[1],"_")[1]))
						bValue = tonumber(RemoveFirstChar(Split(b[1],"_")[1]))
	                    if aValue == bValue then
							return tonumber(Split(a[1],"_")[2]) > tonumber(Split(b[1],"_")[2])
						end
	                    return aValue > bValue
			        end
			        return aValue > bValue
			    end
			    return aValue > bValue
	        end
	        table.sort(showDeviceTb,sortFunc)
	    end

	    deviceTb = nil
    end
	return showDeviceTb
end

function planeOverLoadVoApi:getPartIdByPos(posIndex)
	if self.posList and self.posList[posIndex] then
		return self.posList[posIndex]
	end
	return nil
end

function planeOverLoadVoApi:getHoleTbByPos(posIndex)
	return self.holeList[posIndex]
end

function planeOverLoadVoApi:getHoleDeviceByPosAndId(posIndex,placeIndex)
	if self.holeList and self.holeList[posIndex] then
		local list = self.holeList[posIndex]
		if list and type(list) == "table" and list[placeIndex] then
			return list[placeIndex]
		end
	end
	return nil
end

function planeOverLoadVoApi:getPartVoById(partId)
    if self.partList and self.partList[partId] then
    	return self.partList[partId]
    end
    return nil
end

function planeOverLoadVoApi:getPartFragmentVoById(partFragmentId)
	if self.partFragmentList and self.partFragmentList[partFragmentId] then
    	return self.partFragmentList[partFragmentId]
    end
    return nil
end

function planeOverLoadVoApi:getDeviceVoById(deviceId)
	if self.deviceList and self.deviceList[deviceId] then
		return self.deviceList[deviceId]
	end
	return nil
end


function planeOverLoadVoApi:getPropNumByKey(key)
	if key == "exp" then--战机过载经验
        return self:getPartExp()
    elseif key == "e1" then--零件突破所需道具
        return self:getE1Num()
    elseif key == "wexp" then
        return self:getDeviceExpByType(1)
    elseif key == "bexp" then
        return self:getDeviceExpByType(2)
    else
        eType=string.sub(key,1,1)
        if eType == "c" then--零件
            local partVo = self:getPartVoById(key)
            if partVo then
            	return 1
            end
            return 0
        elseif eType == "f" then--零件碎片
            local partFVo = self:getPartFragmentVoById(key)
            if partFVo then
            	return partFVo:getNum()
            end
            return 0
        elseif eType == "g" then--过载装置
            local deviceVo = self:getDeviceVoById(key)
            if deviceVo then
            	return deviceVo:getNum()
            end
            return 0
        end
    end
end


-------------------------------------逻辑------------------------------------
--判断控制室槽位是否解锁 -2--未开放 -1--建筑等级不足 0--已解锁 -3--其他条件满足的情况下但是没用钻石解锁
function planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
	local posCfg = self:getPosCfgByIndex(posIndex)
	if posCfg and posCfg.open == 1 then
		if planeVoApi:getPlaneLevel() < posCfg.buildingLevel then
			return -1,posCfg.buildingLevel--建筑等级不足
		end

		-- 没用钻石解锁
		if posCfg.gems ~= nil then -- 需要钻石解锁
			local state = -3
			if #self.openTb > 0 then
				for k, v in pairs(self.openTb) do
					if v == posIndex then
						state = 0
						break
					end	
				end
			end
			return state
		end
		
		return 0--已解锁
	end
	return -2--未开放
end

--获取零件的装配槽位,可用来判断该零件是否已装配  checkIfPartIsPosed
function planeOverLoadVoApi:getPartPosedIndex(partId)
	if partId and self.posList then
		for k,v in pairs(self.posList) do
			if v and v == partId then
				return k
			end
		end
	end
	return nil
end

--控制室槽位可装配零件类型
function planeOverLoadVoApi:getPosSetTypeTb(posIndex)
	local posCfg = self:getPosCfgByIndex(posIndex)
	if posCfg then
		local setType = {}
		for k,v in pairs(posCfg.setType) do
			if v then
				setType["c"..v] = 1
			end
		end
		--互斥的位置，即当前位置能装配的零件类型需要去掉相应互斥位置上已装配的零件类型。
		if posCfg.exclusion then
            for k,v in pairs(posCfg.exclusion) do
            	local partId = self:getPartIdByPos(v)
            	if partId then
            		local partType = self:getPartTypeById(partId)
            		if setType[partType] and setType[partType] == 1 then
            			setType[partType] = 0
            		end
            	end
            end
		end
		return setType
	end
	return nil
end

--控制室槽位是否可以装配 0 不可装配 1 可装配零件 2 有可装配零件碎片 -1 不展示前往按钮需要的一个值
function planeOverLoadVoApi:checkIfPartCanPosed(posIndex)
	local setType = self:getPosSetTypeTb(posIndex)--先获取可装配类型
	if setType then
		local partId = self:getPartIdByPos(posIndex)
		local partColor
		if partId then
			partColor = self:getPartColorById(partId)
		end
		if self.partList then--先判断是否有可装配零件
			for k,v in pairs(self.partList) do
				if v and v:getPosedIndex() == nil then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
						if partColor == nil or v:getColor() > partColor then
                            return 1
						end
					end
				end 
			end
		end

		if self.partFragmentList then--再判断是否有可装配零件碎片
			for k,v in pairs(self.partFragmentList) do
				if v and v:checkIfCanCompose() == true then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
						if partColor == nil or v:getColor() > partColor then
                            return 2
						end
					end
				end 
			end
		end
	end

	local isShowGo = planeOverLoadVoApi:getPosCfgByIndex(posIndex).isShowGo
	if isShowGo and isShowGo == 0 then
		return -1
	end
	return 0
end

--是否有槽位可以装配，用于判断是否显示一键装配
function planeOverLoadVoApi:checkIfHasPartCanPosed()
	local setType
	for i=1,self:getPosNums() do
		if self:checkIfUnlockByPos(i) == 0 then
	        setType = self:getPosSetTypeTb(i)--先获取可装配类型
			if setType then
				if self.partList then--先判断是否有可装配零件
					for k,v in pairs(self.partList) do
						if v and v:getPosedIndex() == nil then
							local partType = v:getType()
							if setType[partType] and setType[partType] == 1 then
								local partId = self:getPartIdByPos(i)
								if partId == nil or (partId and v:getColor() > self:getPartColorById(partId)) then
                                    return true
								end
							end
						end 
					end
				end
			end
		end
    end
    return false
end

--获取 控制室槽位 当前可装配的零件或零件碎片 id集合 sortFlag 是否需要排序
function planeOverLoadVoApi:getPartCanPosedTb(posIndex,sortFlag)
	local setType = self:getPosSetTypeTb(posIndex)--先获取可装配类型
	if setType then
		local partId = self:getPartIdByPos(posIndex)
		local partColor
		if partId then
			partColor = self:getPartColorById(partId)
		end
		if self.partList then--先判断是否有可装配零件
			local partIdTb = {}
			for k,v in pairs(self.partList) do
				if v and v:getPosedIndex() == nil then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
					    if partColor == nil or v:getColor() > partColor then
                            table.insert(partIdTb,v:getId())
						end
					end
				end 
			end
			if sortFlag == true and SizeOfTable(partIdTb) > 1 then
				local function sortFunc(a,b)
			        if a and b then
			            return planeOverLoadVoApi:getPartColorById(a)>planeOverLoadVoApi:getPartColorById(b)
			        end
			    end
			    table.sort(partIdTb,sortFunc)
			end
			if SizeOfTable(partIdTb) > 0 then
				return partIdTb,1
			end
		end
		if self.partFragmentList then--再判断是否有可装配零件碎片
			local partFragmentTb,partFIdTb = {},{}
			for k,v in pairs(self.partFragmentList) do
				if v and v:checkIfCanCompose() == true then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
						if partColor == nil or  v:getColor() > partColor then
							partFragmentTb[v:getId()] = v
						    table.insert(partFIdTb,v:getId())
						end
					end
				end 
			end
			if sortFlag == true and SizeOfTable(partFIdTb) > 1 then
				local function sortFunc(a,b)
			        if a and b then
			            return partFragmentTb[a]:getColor()>partFragmentTb[b]:getColor()
			        end
			    end
			    table.sort(partFIdTb,sortFunc)
			end
			partFragmentTb = nil
			if SizeOfTable(partFIdTb) > 0 then
				return partFIdTb,2
			end
		end
	end
	return nil
end

--获取所有已装配的过载装置数量
function planeOverLoadVoApi:checkIfDevicePlaced()
	if self.holeList then
		for k,v in pairs(self.holeList) do
			if v and type(v) == "table" and SizeOfTable(v) > 0 then
				for k1,v1 in pairs(v) do
					if v1 and type(v1) == "string" and v1 ~= "" then
                        return true
					end
				end
			end
		end
	end
	return false
end

--获取所有已装配的过载装置数量
function planeOverLoadVoApi:getAllDevicePlacedNum()
	if self.holeList then
		local placedTb = {}
		for k,v in pairs(self.holeList) do
			if v and type(v) == "table" and SizeOfTable(v) > 0 then
				for k1,v1 in pairs(v) do
					if v1 and type(v1) == "string" and v1 ~= "" then
                        if placedTb[v1] then
                        	placedTb[v1] = placedTb[v1] + 1
                        else
                        	placedTb[v1] = 1
                        end
					end
				end
			end
		end
		return placedTb
	end
	return nil
end
--获取当前槽位已装配的装置的属性类型集合，用于筛选可装配到当前位置的装置
function planeOverLoadVoApi:getDevicePlacedType(posIndex)
	local holeTb = self:getHoleTbByPos(posIndex)
	local partId = self:getPartIdByPos(posIndex)
	if holeTb and partId then
        local partVo = self:getPartVoById(partId)
		local placeNum = partVo:getPlaceNum()
		if placeNum > 0 then
			local typeTb = {}
	        for i=1,placeNum do
	       	    if holeTb[i] then
	       	    	local deviceVo = self:getDeviceVoById(holeTb[i])--id 是拼的，所以不能直接读取配置
	       	    	if deviceVo then
	       	    		local aType = deviceVo:getAttType()
	       	    		if typeTb[aType] == nil then 
		       	    		typeTb[aType] = 1
		       	    	end
	       	    	end
	       	    end
	        end
	        return typeTb
		end
	end
	return nil
end

--根据等级返回当前拥有的装置 sortFlag 是否需要排序
function planeOverLoadVoApi:getDeviceListByRank(rank)
	if self.deviceList then
		local selectList,selectList2 = {},{}
		for k,v in pairs(self.deviceList) do
			if v and v:getNum() > 0 then
				if rank == nil or v:getRank() == rank then
					table.insert(selectList,v)
				end
			end
		end
		if SizeOfTable(selectList) > 1 then
			local function sortFunc(a,b)
		        if a and b then
		        	if a:getType() == b:getType() then
		        		if a:getAttType() == b:getAttType() then
				            if a:getColor() == b:getColor() then
					            return a:getRank()<b:getRank()
					        end
		                    return a:getColor()<b:getColor()
		                end
		                return tonumber(RemoveFirstChar(a:getAttType()))<tonumber(RemoveFirstChar(b:getAttType()))
	                end
	                return a:getType() < b:getType()
		        end
		    end
		    table.sort(selectList,sortFunc)
		end
            
        local placedTb = self:getAllDevicePlacedNum()

	    local index = 1
	    local id,num,usedNum
	    for i=1,SizeOfTable(selectList) do
            id = selectList[i]:getId()
            num = selectList[i]:getNum()
            if placedTb and placedTb[id] then
                usedNum = placedTb[id]
            	if num > usedNum then
			    	selectList2[index] = {id,num-usedNum}
			    	index = index + 1
			    end
			else
				selectList2[index] = {id,num}
		    	index = index + 1
		    end
	    end
		return selectList2
	end
	return nil
end

--根据等级返回当前拥有的装置 sortFlag 是否需要排序
function planeOverLoadVoApi:getDeviceListByAttType(attType,placeType)
	if self.deviceList then
		local selectList,selectList2 = {},{}
		for k,v in pairs(self.deviceList) do
			if v and v:getNum() > 0 then
				if (attType == nil or v:getAttType() == attType) and (placeType == nil or v:getType()==placeType) then
					table.insert(selectList,v)
				end
			end
		end
		if SizeOfTable(selectList) > 1 then
			local function sortFunc(a,b)
		        if a and b then
		        	if a:getType() == b:getType() then
			            if a:getColor() == b:getColor() then
				            return a:getRank()<b:getRank()
				        end
	                    return a:getColor()<b:getColor()
	                end
	                return a:getType() < b:getType()
		        end
		    end
		    table.sort(selectList,sortFunc)
		end
            
        local placedTb = self:getAllDevicePlacedNum()

	    local index = 1
	    local id,num,usedNum
	    for i=1,SizeOfTable(selectList) do
            id = selectList[i]:getId()
            num = selectList[i]:getNum()
            if placedTb and placedTb[id] then
                usedNum = placedTb[id]
            	if num > usedNum then
			    	selectList2[index] = {id,num-usedNum}
			    	index = index + 1
			    end
			else
				selectList2[index] = {id,num}
		    	index = index + 1
		    end
	    end
		
		return selectList2
	end
	return nil
end

--根据类型返回装置强化吃掉的同类型装置当前拥有的装置 sortFlag 是否需要排序, selectedList已选择的集合，不再选了
function planeOverLoadVoApi:getDeviceListForUp(deviceType,rankTb,selectedList)
	if self.deviceList then
		local selectList = {}
        local placedTb = self:getAllDevicePlacedNum()
		for k,v in pairs(self.deviceList) do
			if v and v:isLock() == false and v:getType() == deviceType then
				if rankTb == nil or (rankTb[v:getRank()+1] and rankTb[v:getRank()+1] == 1) then
					local id = v:getId()
					local num = v:getNum()
					if placedTb and placedTb[id] then--已装配的不能选
						num = num - placedTb[id]
					end
					if selectedList and selectedList[id] then--已选过的不再选
						num = num - selectedList[id]
				    end
                    if num > 0 then
						table.insert(selectList,{id,num})
					end
				end
			end
		end
		local function sortFunc(a,b)
	        if a and b then
	        	local aVo = self:getDeviceVoById(a[1])
	        	local bVo = self:getDeviceVoById(b[1])
	        	if aVo and bVo then
		        	if aVo:getColor() == bVo:getColor() then
		        		if aVo:getRank() == bVo:getRank() then
		        			return tonumber(RemoveFirstChar(aVo:getAttType()))<tonumber(RemoveFirstChar(bVo:getAttType()))
		        		end
			            return aVo:getRank()<bVo:getRank()
			        end
	                return aVo:getColor()<bVo:getColor()
	            end
	        end
	        return true
	    end

		if SizeOfTable(selectList) > 1 then
		    table.sort(selectList,sortFunc)
		end
		return selectList
	end
	return nil
end

--总属性
function planeOverLoadVoApi:getTotalAtt(withSuit)
	if self.posList then
		local attTb = {}
		for k,v in pairs(self.posList) do
			if v then
				local partVo = self:getPartVoById(v)
				if partVo then
					local partAdd = partVo:getAddAtt()
					if partAdd and SizeOfTable(partAdd) > 0 then
						for kk,vv in pairs(partAdd) do
							if attTb[kk] == nil then
								attTb[kk] = vv
							else
								attTb[kk] = vv + attTb[kk]
							end

							print("11111111111111", k, v, kk, vv, attTb[kk])
						end
	                end
	            end
			end
		end
		if withSuit == true then
            local effectIndexTb,hadFlag = self:getEffectSuitTb()
            if effectIndexTb and hadFlag == true then
                local suitCfg,suitCfg2,effectIndex
                for i=1,SizeOfTable(overloadCfg.gzsuit) do
                    suitCfg = overloadCfg.gzsuit[i]
					for j=1,SizeOfTable(suitCfg) do
						effectIndex = effectIndexTb[i][j]
						if effectIndex > 0 then
							suitCfg2 = suitCfg[j]
							if suitCfg2.type == 4 and suitCfg2.attType and effectIndex <= SizeOfTable(suitCfg2.att) then
                                if attTb[suitCfg2.attType] == nil then
									attTb[suitCfg2.attType] = suitCfg2.att[effectIndex]
								else
									attTb[suitCfg2.attType] = suitCfg2.att[effectIndex] + attTb[suitCfg2.attType]
								end
								print("222222222", suitCfg2.attType, attTb[suitCfg2.attType])
							end
						end
					end
                end
            end
		end
		return attTb
	end
	return nil
end

--当前生效的套装 resetFlag 是否需要重新计算
function planeOverLoadVoApi:getEffectSuitTb(resetFlag)
	if resetFlag == true or self.effectIndexTb == nil then
		self:resetEffectSuitTb()
	end
	return self.effectIndexTb,self.hadFlag
end

--重新计算当前生效的套装
function planeOverLoadVoApi:resetEffectSuitTb()
	self.effectIndexTb = {}
	self.hadFlag = false
    if self.holeList then
		local placedTb = {{},{}}
		local numTb = {0,0}
		for k,v in pairs(self.holeList) do
			if v and type(v) == "table" and SizeOfTable(v) > 0 then
				for k1,v1 in pairs(v) do
					if v1 and type(v1) == "string" and v1 ~= "" then
						local deviceVo = self:getDeviceVoById(v1)
						if deviceVo then
							local deviceType = deviceVo:getType()
	                        if placedTb[deviceType][deviceVo:getRank()] then
	                        	placedTb[deviceType][deviceVo:getRank()] = placedTb[deviceType][deviceVo:getRank()] + 1
	                        else
	                        	placedTb[deviceType][deviceVo:getRank()] = 1
	                        end
	                        numTb[deviceType] = numTb[deviceType] + 1
	                    end
					end
				end
			end
		end

		local suitCfg,suitCfg2,rankNeed,hadNum
		for i=1,SizeOfTable(overloadCfg.gzsuit) do
			self.effectIndexTb[i] = {}
			suitCfg = overloadCfg.gzsuit[i]
			for j=1,SizeOfTable(suitCfg) do
				self.effectIndexTb[i][j] = 0--没有激活
				suitCfg2 = suitCfg[j]
				if i == 3 then
                    if numTb[1]+numTb[2] >= suitCfg2.needNum then
                        for k=SizeOfTable(suitCfg2.enhanceNeed),1,-1 do
                        	rankNeed = suitCfg2.enhanceNeed[k]
                            hadNum = 0
							for k,v in pairs(placedTb[1]) do
								if k >= rankNeed then
									hadNum = hadNum + v
								end
							end
							for k,v in pairs(placedTb[2]) do
								if k >= rankNeed then
									hadNum = hadNum + v
								end
							end
							if hadNum >= suitCfg2.needNum then
								self.effectIndexTb[i][j] = k--激活第k个
								self.hadFlag = true
								break
							end
                        end
					end
				else
					if numTb[i] >= suitCfg2.needNum then
                        for k=SizeOfTable(suitCfg2.enhanceNeed),1,-1 do
                        	rankNeed = suitCfg2.enhanceNeed[k]
                            hadNum = 0
							for k,v in pairs(placedTb[i]) do
								if k >= rankNeed then
									hadNum = hadNum + v
								end
							end
							if hadNum >= suitCfg2.needNum then
								self.effectIndexTb[i][j] = k--激活第k个
								self.hadFlag = true
								break
							end
                        end
					end
				end
			end
		end	
	end
end

function planeOverLoadVoApi:getSuitAddByPlaneId(planeId)
	local effectIndexTb,hadFlag = self:getEffectSuitTb()
	local addValue = 0
    if effectIndexTb and hadFlag == true then
        local suitCfg,suitCfg2,effectIndex
        for i=1,SizeOfTable(overloadCfg.gzsuit) do
            suitCfg = overloadCfg.gzsuit[i]
			for j=1,SizeOfTable(suitCfg) do
				effectIndex = effectIndexTb[i][j]
				if effectIndex > 0 then
					suitCfg2 = suitCfg[j]
					if suitCfg2.type == 1 and suitCfg2.plane then
                        for k,v in pairs(suitCfg2.plane) do
                       	    if v == planeId then
                       	    	addValue = addValue + addValue.att[effectIndex]
                       	    	break
                       	    end
                        end
					end
				end
			end
		end
    end
    return addValue
end

function planeOverLoadVoApi:getStrongByAttTb(attTb)
	if attTb then
		local strong = 0
		local attMul = self:getStrongAttMul()
		for k,v in pairs(attTb) do
			if attMul[k] then--判断属性类型
				strong = strong + v * attMul[k]
				print("xxxxxxxxx",k, v, strong, attMul[k])
			end
		end
		return strong
	end
	return 0
end
--总强度
function planeOverLoadVoApi:getTotalStrong()
	local attTb = self:getTotalAtt()
	if attTb then
		local strong = self:getStrongByAttTb(attTb)
		print("jjjjjjjjjj", strong)
		local effectIndexTb,hadFlag = self:getEffectSuitTb()
        if effectIndexTb and hadFlag == true then
            local suitCfg,suitCfg2,effectIndex
            for i=1,SizeOfTable(overloadCfg.gzsuit) do
                suitCfg = overloadCfg.gzsuit[i]
				for j=1,SizeOfTable(suitCfg) do
					effectIndex = effectIndexTb[i][j]
					if effectIndex > 0 then
						suitCfg2 = suitCfg[j]
						if suitCfg2.strength then
							if type(suitCfg2.strength) == "table" then
								strong = strong + suitCfg2.strength[effectIndex]
								G_dayin(suitCfg2)
								print("jjjjjjjjjj22222", suitCfg2.strength[effectIndex])
							else
	                            strong = strong + suitCfg2.strength
	                            print("jjjjjjjjjj33333", suitCfg2.strength)
	                        end

	                        
						end
					end
				end
            end
        end
        return math.ceil(strong)
	end
	return 0
end

function planeOverLoadVoApi:getDecomposRewardByPartIdTb(partIdTable)
	local expBack = 0
	local fr = {}
	local partVo
	for k,v in pairs(partIdTable) do
		partVo = planeOverLoadVoApi:getPartVoById(v)
		if partVo then
			local exp,frType,frNum = partVo:getDecomposExpAndPf()
			if exp > 0 then
				expBack = expBack + exp
			end
			if frNum > 0 then
				if fr[frType] then
					fr[frType] = fr[frType] + frNum
				else
					fr[frType] = frNum
				end
			end
		end
	end
	if expBack > 0 then
		fr.exp = expBack
	end
	return FormatItem({overload=fr})
end

function planeOverLoadVoApi:getDecomposRewardByPartFIdTb(partFIdTable)
	local expBack = 0
	local partFVo
	for k,v in pairs(partFIdTable) do
		partFVo = planeOverLoadVoApi:getPartFragmentVoById(v)
		if partFVo then
			local exp = partFVo:getDecomposExp()
			expBack = expBack + exp*partFVo:getNum()
		end
	end
	local backReward = {}
	table.insert(backReward,{exp=expBack})
	return FormatItem({overload=backReward})
end

--某槽位上是否有可装配的更高品质的零件
function planeOverLoadVoApi:hasBestPartForPos(posIndex)
	local partId = self:getPartIdByPos(posIndex)
	local partVo
	if partId and partId ~= 0 then
       partVo = self:getPartVoById(partId)
	end
	local setType = self:getPosSetTypeTb(posIndex)--先获取可装配类型
	if setType then
		if self.partList then--先判断是否有可装配零件
			for k,v in pairs(self.partList) do
				if v then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
                        if partVo then
                            if partId ~= v:getId() and partVo:getColor() < v:getColor() then
                            	return true
                            end
                        else
                        	return true
                        end
					end
				end 
			end
		end
		if self.partFragmentList then--再判断是否有可装配零件碎片
			for k,v in pairs(self.partFragmentList) do
				if v and v:checkIfCanCompose() == true then
					local partType = v:getType()
					if setType[partType] and setType[partType] == 1 then
					    if partVo then
                            if partId ~= v:getComponentPartId() and partVo:getColor() < v:getColor() then
                            	return true
                            end
                        else
                        	return true
                        end
					end
				end 
			end
		end
	end
	return false
end

-------------------------------------ui显示------------------------------------
--显示颜色
function planeOverLoadVoApi:getQualityColor(colorId)
	-- 白、绿、蓝、紫、橙、红；
	if colorId==2 then
        return G_PropertyColor18
    elseif colorId==3 then
        return G_PropertyColor19
    elseif colorId==4 then
        return G_PropertyColor20
    elseif colorId==5 then
        return G_PropertyColor21
    elseif colorId==6 then
        return G_PropertyColor22
    end
    return G_ColorWhite
end

--显示颜色
function planeOverLoadVoApi:getQualityName(colorId)
	-- 白、绿、蓝、紫、橙、红；
    return getlocal("plane2_color_"..colorId)
end

function planeOverLoadVoApi:getPartBgAndPic(partId)
	local color = self:getPartColorById(partId)
	local aType = self:getPartTypeById(partId)
	local bgPic
	if color == 1 then
		bgPic="iconBg_gray.png"
	elseif color==2 then
        bgPic="iconBg_green.png"
    elseif color==3 then
        bgPic="iconBg_blue.png"
    elseif color==4 then
        bgPic="iconBg_purple.png"
    elseif color==5 then
        bgPic="iconBg_orange.png"
    elseif color==6 then
    	bgPic="iconBg_red.png"
    else
    	bgPic="iconBg_gray.png"
    end
    return bgPic,"plane_OL_part_"..aType..".png",tonumber(RemoveFirstChar(aType))
end
--零件图标
function planeOverLoadVoApi:getPartIcon(partId,showLv,showRank,clickCallBack,showLock)
	local bgPic,iconPic,posIndex = self:getPartBgAndPic(partId)

    local function clickIcon(object,fn,tag)
        if clickCallBack ~= nil then
            clickCallBack(tag)
        end
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgPic,clickIcon)

    local partIcon = CCSprite:createWithSpriteFrameName(iconPic)
    partIcon:setAnchorPoint(ccp(0.5,0.5))
    partIcon:setPosition(getCenterPoint(iconBg))
    iconBg:addChild(partIcon)


    local posIcon = CCSprite:createWithSpriteFrameName("accessoryPos_"..posIndex..".png")
	if posIcon then
		posIcon:setAnchorPoint(ccp(1,1))
		posIcon:setPosition(iconBg:getContentSize().width,iconBg:getContentSize().height)
		iconBg:addChild(posIcon)
	end

    if showLv then
		local lvLb=GetTTFLabel(getlocal("fightLevel",{showLv}),G_t5)
	    lvLb:setAnchorPoint(ccp(1,0))
	    lvLb:setPosition(ccp(iconBg:getContentSize().width-5,5))
	    iconBg:addChild(lvLb)
	end

    if showRank then
	    local rankBg=CCSprite:createWithSpriteFrameName("plane_OL_rankBg.png")
		rankBg:setAnchorPoint(ccp(0,1))
		rankBg:setPosition(ccp(0,iconBg:getContentSize().height))
		iconBg:addChild(rankBg)

		local rankLb=GetTTFLabel(tostring(showRank),G_t5)
	    rankLb:setAnchorPoint(ccp(0.5,0.5))
	    rankLb:setPosition(getCenterPoint(rankBg))
	    rankBg:addChild(rankLb)
	end

	if showLock then
    	local lockIcon = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
    	lockIcon:setAnchorPoint(ccp(0,0))
    	lockIcon:setScale(0.6)
	    lockIcon:setPosition(ccp(3,4))
	    iconBg:addChild(lockIcon)
	end
    
    return iconBg
end

--零件碎片图标
function planeOverLoadVoApi:getPartFragmentIcon(partFragmentId,showNum,clickCallBack)
	local partFragmentCfg = self:getPartFragmentCfgById(partFragmentId)
	if partFragmentCfg then
		local partIcon = self:getPartIcon(partFragmentCfg.component,nil,nil,clickCallBack)
		if partIcon then
	        local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
	        fragmentSp:setAnchorPoint(ccp(0,1))
	        fragmentSp:setPosition(ccp(0,partIcon:getContentSize().height+2))
	        partIcon:addChild(fragmentSp)
	        
	        if showNum then
	        	local numLb = GetTTFLabel("x"..FormatNumber(showNum),G_t5)
                numLb:setAnchorPoint(ccp(1,0))
                partIcon:addChild(numLb)
                numLb:setPosition(ccp(partIcon:getContentSize().width-5,5))
            end

	        return partIcon
		end
	end
	return nil
end

function planeOverLoadVoApi:getDeviceIcon(deviceId,showRank,showNum,clickCallBack,showBg,showLock)
	local deviceCfg = self:getDeviceCfgById(deviceId)
	if deviceCfg then
		local function clickIcon(object,fn,tag)
	        if clickCallBack ~= nil then
	           clickCallBack(tag)
	        end
	    end
	    local iconBg = LuaCCSprite:createWithSpriteFrameName("plane_OL_device_iconBg"..deviceCfg.type.."_"..string.sub(deviceId,-1,-1)..".png",clickIcon)
	    local deviceIcon = CCSprite:createWithSpriteFrameName("plane_OL_device_"..string.sub(deviceId,1,-2)..".png") 
	    deviceIcon:setAnchorPoint(ccp(0.5,0.5))
	    deviceIcon:setPosition(getCenterPoint(iconBg))
	    iconBg:addChild(deviceIcon)

	    if showLock then
	    	local lockIcon = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
	    	lockIcon:setAnchorPoint(ccp(0,0))
	    	lockIcon:setScale(0.6)
		    lockIcon:setPosition(ccp(3,3))
		    iconBg:addChild(lockIcon)
		end

	    if showRank then
	    	local rankBg = CCSprite:createWithSpriteFrameName("plane_OL_lv_bg.png")
	    	rankBg:setAnchorPoint(ccp(0.5,1))
		    rankBg:setPosition(ccp(iconBg:getContentSize().width*0.5,iconBg:getContentSize().height-10))
		    iconBg:addChild(rankBg)
		    rankBg:setTag(10)

			local rankLb=GetTTFLabel(getlocal("fightLevel",{showRank}),18)
		    rankLb:setAnchorPoint(ccp(0.5,0.5))
		    rankLb:setPosition(getCenterPoint(rankBg))
		    rankBg:addChild(rankLb)
		    rankLb:setTag(1)
		end
		if showNum or showBg then
			local iconBox = LuaCCSprite:createWithSpriteFrameName("plane_OL_deviceBg.png",clickIcon)
            iconBg:setAnchorPoint(ccp(0.5,0.5))
            iconBg:setPosition(getCenterPoint(iconBox))
            iconBox:addChild(iconBg)
            if showNum then
				local numLb = GetTTFLabel("x"..FormatNumber(showNum),G_t5)
		        numLb:setAnchorPoint(ccp(1,0))
		        iconBox:addChild(numLb)
		        numLb:setPosition(ccp(iconBox:getContentSize().width-3,3))
		    end
	        return iconBox
	    end
		return iconBg
	end
	return nil
end

-- 显示装置孔
function planeOverLoadVoApi:addDeviceSmallIcon(parent,posIndex)
	local holeTb = self:getHoleTbByPos(posIndex)
	local placeCfg = self:getPosPlaceCfgByIndex(posIndex)
	local placeNum = SizeOfTable(placeCfg)
	local openNum = 0
	local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
    if unlockFlag == 0 then
    	local partId = self:getPartIdByPos(posIndex)
		if partId then
			local partVo = self:getPartVoById(partId)
			openNum = partVo:getPlaceNum()
		end
	end
    -- 显示每个空槽
    for k=1,placeNum do
    	local placeIcon = parent:getChildByTag(250+k)
    	if placeIcon then
    		placeIcon:removeFromParentAndCleanup(true)
    		placeIcon = nil
    	end
    	local picName,iconAlpha
    	if openNum < k then
	    	picName = "plane_OL_place_t"..placeCfg[k].."_lock.png"
	    	iconAlpha = 1
	    else
	    	picName = "plane_OL_place_t"..placeCfg[k]..".png"
	    	if holeTb and holeTb[k] and holeTb[k] ~= 0 then
	            iconAlpha = 1
	        else
	        	iconAlpha = 0.5
	        end
	    end
        placeIcon = CCSprite:createWithSpriteFrameName(picName)
        placeIcon:setOpacity(255*iconAlpha)
        

    	placeIcon:setAnchorPoint(ccp(0.5,0.5))
    	placeIcon:setPosition(parent:getContentSize().width/placeNum * (0.5 + (k-1)),0)

        placeIcon:setTag(250+k)
        placeIcon:setScale(20/placeIcon:getContentSize().height)
        parent:addChild(placeIcon)
    end
end

-- 战报中显示装置孔
function planeOverLoadVoApi:addDeviceSmallIconForReport(parent,posIndex,deviceTb)
	local placeCfg = self:getPosPlaceCfgByIndex(posIndex)
	local placeNum = SizeOfTable(placeCfg)
	local openNum = 0
	local partId = deviceTb[1]
	if partId then
		local partCfg = planeOverLoadVoApi:getPartCfgById(partId)
		openNum = partCfg.placeNum
	end
    -- 显示每个空槽
    for k=1,placeNum do
    	local placeIcon = parent:getChildByTag(250+k)
    	if placeIcon then
    		placeIcon:removeFromParentAndCleanup(true)
    		placeIcon = nil
    	end
    	local picName,iconAlpha
    	if openNum < k then
	    	picName = "plane_OL_place_t"..placeCfg[k].."_lock.png"
	    	iconAlpha = 1
	    else
	    	picName = "plane_OL_place_t"..placeCfg[k]..".png"
	    	if deviceTb[k+1] and tonumber(deviceTb[k+1]) == 1 then
	            iconAlpha = 1
	        else
	        	iconAlpha = 0.5
	        end
	    end
        placeIcon = CCSprite:createWithSpriteFrameName(picName)
        placeIcon:setOpacity(255*iconAlpha)

    	placeIcon:setAnchorPoint(ccp(0.5,0.5))
    	placeIcon:setPosition(parent:getContentSize().width/placeNum * (0.5 + (k-1)),0)

        placeIcon:setTag(250+k)
        placeIcon:setScale(20/placeIcon:getContentSize().height)
        parent:addChild(placeIcon)
    end
end

--[[function planeOverLoadVoApi:getBuffDesc(buffKey,buffValue)
	local str={}
	local buffId=buffKeyMatchCodeCfg[buffKey]
	if buffId and buffEffectCfg[buffId] then
		local cfg=buffEffectCfg[buffId]
		local valueStr1,valueStr2
		if buffKey=="first" or buffKey=="add" or buffKey=="armor" or buffKey=="arp" then --先手值和带兵量是数字不是百分比
			if buffValue[1] == math.floor(buffValue[1]) then
				valueStr1 = buffValue[1]
			else
				valueStr1 = string.format("%.1f",buffValue[1])
			end
			if buffValue[2] == math.floor(buffValue[2])  then
				valueStr2 = "+"..buffValue[2]
			else
				valueStr2 = "+"..string.format("%.1f",buffValue[2])
			end
		else
			local value = buffValue[1]*100
			if value == math.floor(value)  then
				valueStr1 = value.."%"
			else
				valueStr1 = string.format("%.1f",value).."%"
			end
			value = buffValue[2]*100
			if value == math.floor(value)  then
				valueStr2 = "+"..value.."%"
			else
				valueStr2 = "+"..string.format("%.1f",value).."%"
			end
		end
		str={getlocal(cfg.name),valueStr1,valueStr2}
	end
	return str
end]]

function planeOverLoadVoApi:getBuffDesc2(buffKey,buffValue)
	local str={}
	local buffId=buffKeyMatchCodeCfg[buffKey]
	if buffId and buffEffectCfg[buffId] then
		local cfg=buffEffectCfg[buffId]
		local valueStr
		if buffValue > 0 then
			if buffKey=="first" or buffKey=="add" or buffKey=="armor" or buffKey=="arp" then --先手值和带兵量是数字不是百分比
				if buffValue == math.floor(buffValue) then
					valueStr = buffValue
				else
					valueStr = string.format("%.1f",buffValue)
				end
			else
				local value = buffValue*100
				if value == math.floor(value)  then
	                valueStr = value.."%"
				else
					valueStr = string.format("%.1f",value).."%"
				end
			end
		else
			valueStr = buffValue
		end
		valueStr = valueStr
		str={getlocal(cfg.name),valueStr,cfg.icon}
	end
	return str
end

-- 显示控制室主界面
function planeOverLoadVoApi:showControlDialog(layerNum,fromPosIndex)
    if planeVoApi:getPlaneLevel() < 1 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_tab_no_plane_prompt"),28)
        do return end
    end

	local function showDialog()
		require "luascript/script/game/scene/gamedialog/planeOL/planeControlDialog"
        local td=planeControlDialog:new(fromPosIndex)
        local tbArr--={getlocal("battlebuff_overview"),getlocal("plane2_suit")}
        local subTbArr--={getlocal("playerInfo"),getlocal("upgradeBuild"),getlocal("upgrade")}
        local vd=td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,subTbArr,nil,getlocal("plane2_sub_title1"),true,layerNum)
        sceneGame:addChild(vd,layerNum)
        -- 引导下一步
	    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==107)then
	        otherGuideMgr:toNextStep(108)
	    end
	end
	if fromPosIndex then
		showDialog()
	else
		self:planeOverLoadGet(showDialog)
	end
end

--选择零件小面板
function planeOverLoadVoApi:showPartInfoSDialog(partTb,partIndex,posIndex,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadPageDialog"
	local sd=planeOverLoadPageDialog:new(partTb,partIndex,posIndex,nil,1)
	sd:init(layerNum)
end


--选择零件小面板
function planeOverLoadVoApi:showPartInfoSDialog2(partId,partNum,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadSDialog"
	local sd=planeOverLoadSDialog:new(partId,partNum,1)
	sd:init(layerNum)
end

--选择零件碎片小面板
function planeOverLoadVoApi:showPartFInfoSDialog(partFTb,partFIndex,posIndex,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadPageDialog"
	local sd=planeOverLoadPageDialog:new(partFTb,partFIndex,posIndex,nil,3)
	sd:init(layerNum)
end

--选择零件碎片小面板
function planeOverLoadVoApi:showPartFInfoSDialog2(partFId,partFNum,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadSDialog"
	local sd=planeOverLoadSDialog:new(partFId,partFNum,3)
	sd:init(layerNum)
end

--零件分解详情小面板
function planeOverLoadVoApi:showPartDecomposeSDialog(partId,layerNum,callback)
	require "luascript/script/game/scene/gamedialog/planeOL/planePartDecomposeSDialog"
	local sd=planePartDecomposeSDialog:new(partId,callback)
	sd:init(layerNum)
end

--零件突破小面板
function planeOverLoadVoApi:showPartBreakSDialog(partId,layerNum,callback)
	require "luascript/script/game/scene/gamedialog/planeOL/planePartBreakSDialog"
	local sd=planePartBreakSDialog:new(partId,callback)
	sd:init(layerNum)
end

-- 显示过载装置主界面 isFromControl  是否从控制面板跳转过来的  posIndex 初始槽位  placeIndex第几个镶嵌孔
function planeOverLoadVoApi:showDeviceDialog(layerNum,tabIndex,isFromControl,posIndex,placeIndex)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/planeOL/planeDeviceDialog"
	    local td=planeDeviceDialog:new(tabIndex,isFromControl,posIndex,placeIndex)
		local tbArr={getlocal("plane2_device_sub1"),getlocal("plane2_device_sub2")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("plane2_sub_title2"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
		-- 引导下一步
	    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==117)then
	        otherGuideMgr:toNextStep(118)
	    end
	end
	if isFromControl == true then
		showDialog()
	else
		self:planeOverLoadGet(showDialog)
	end
end

--选择装置小面板
function planeOverLoadVoApi:showDevicePageSDialog(deviceTb,deviceIndex,posIndex,placeIndex,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadPageDialog"
	local sd=planeOverLoadPageDialog:new(deviceTb,deviceIndex,posIndex,placeIndex,2)
	sd:init(layerNum)
end

--选择装置小面板
function planeOverLoadVoApi:showDevicePageSDialog2(deviceId,deviceNum,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadSDialog"
	local sd=planeOverLoadSDialog:new(deviceId,deviceNum,2)
	sd:init(layerNum)
end

--选择装置强化材料小面板
function planeOverLoadVoApi:showDeviceUpDialog(deviceId,posIndex,placeIndex,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeDeviceUpDialog"
	local td=planeDeviceUpDialog:new(deviceId,posIndex,placeIndex)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("plane2_select_deviceForUp"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--选择装置强化材料小面板(selectedList 已选中的列表)
function planeOverLoadVoApi:showDeviceUpSelectSDialog(deviceId,posIndex,placeIndex,layerNum,callback,selectedList)
	require "luascript/script/game/scene/gamedialog/planeOL/planeDeviceUpSelectDialog"
	local sd=planeDeviceUpSelectDialog:new(deviceId,posIndex,placeIndex,callback,selectedList)
	sd:init(layerNum)
end

--套装效果小面板
function planeOverLoadVoApi:showSuitSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOLsuitSDialog"
	local sd=planeOLsuitSDialog:new()
	sd:init(layerNum)
end

--批量分解选择面板
function planeOverLoadVoApi:showDecomposeSDialog(doType,layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOLDecomposeSDialog"
	local sd=planeOLDecomposeSDialog:new(doType)
	sd:init(layerNum)
end
--分解小面板
function planeOverLoadVoApi:showDecomposeSureSDialog(doType,sVoTb,layerNum,callback,bulkFlag)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOLDecomposeSureSDialog"
	local sd=planeOLDecomposeSureSDialog:new(doType,sVoTb,callback,bulkFlag)
	sd:init(layerNum)
end
--------------------------------------抽奖-----------------------------------
-- 获取抽奖配置
function planeOverLoadVoApi:getLotteryCfg(costType,numIndex)
	local lTypeTb = {{"c3","c4"},{"c1","c2"}}
	local lotteryType = lTypeTb[costType][numIndex]
	return overloadCfg.raffle[lotteryType],lotteryType
end

-- 获取抽奖的消耗
function planeOverLoadVoApi:getPartCost(costType,numIndex)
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
function planeOverLoadVoApi:getLotteryCfgNum(costType,numIndex)
	local cfg = self:getLotteryCfg(costType,numIndex)
	return cfg.times
end

function planeOverLoadVoApi:getLotteryTimes(lotteryType)
	if lotteryType=="c4" or lotteryType=="c3" then
		return self.lotteryInfo["c3"] or 0
	else
		return self.lotteryInfo["c1"] or 0
	end
end

-- 获取已经抽奖次数
function planeOverLoadVoApi:getLotteryNum(costType,numIndex)
	local lTypeTb = {{"c3","c4"},{"c1","c2"}}
	local lotteryType = lTypeTb[costType][numIndex]
	return self:getLotteryTimes(lotteryType),lotteryType
end

--抽奖界面
function planeOverLoadVoApi:showGetDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/planeOL/planeOverLoadGetDialog"
	local td=planeOverLoadGetDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("plane2_lottery"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
	if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==108)then
        otherGuideMgr:toNextStep(109)
    end
end

--抽零件(201)
--type 获取消耗稀土还是钻石   num 是抽1次 还是5次
function planeOverLoadVoApi:lotteryPart(ltype,act,cost,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=201})
			if sData and sData.data then
				if base.harmonyversion == 1 and sData.data.hReward then
					local hReward = FormatItem(sData.data.hReward[1])[1]
					G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
				end
				if sData.data.reward then
					local award={}
					for k,v in pairs(sData.data.reward) do
						if v and type(v) == "table" then
							for k1,v1 in pairs(v) do
								if award[k1] == nil then
									award[k1] = {}
								end
								if v1 and type(v1) == "table" then
									for k2,v2 in pairs(v1) do
										if award[k1][k2] then
											award[k1][k2] = award[k1][k2] + v2
										else
											award[k1][k2] = v2
										end
									end
								end
							end
						end
					end
					award = FormatItem(award)
					for k,v in pairs(award) do
						if v.type ~= "overload" then
							G_addPlayerAward(v.type,v.key,v.id,v.num)
						end
					end
					if ltype==1 then
						playerVoApi:setGems(playerVoApi:getGems() - cost)
					elseif ltype==2 then
					    playerVoApi:setGold(playerVoApi:getGold() - cost)
					end
					if(callback)then
						callback(sData.data.reward)
					end
				end
			end
		end
	end
	local cmd
	if ltype==1 then
		cmd="plane.overload.lottery2"
	elseif ltype==2 then
		cmd="plane.overload.lottery1"
	end
	if cmd then
		socketHelper:planeOLLottery(cmd,act,cost,onRequestEnd)
	end
end

---------------------------------------接口---------------------------------

function planeOverLoadVoApi:getPlaneOverLoadRequest(getCallback)
    local cmd="plane.overload.init"
    local params={}
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if getCallback then
                getCallback()
            end
        end
    end
    local callback=onRequestEnd
    return cmd,params,callback
end

function planeOverLoadVoApi:planeOverLoadGet(callback)
	if self:checkIsOpen()==1 then
		local function onGet(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				if callback then
					callback()
				end
			end
		end
		socketHelper:planeOLGet(onGet)
	end
end

--零件碎片合成（0）
function planeOverLoadVoApi:partFragmentCompose(partFragmentId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=0})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_composeSuccess"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartFCompose(partFragmentId,onRequestEnd)
end

--零件碎片合成并装配（1）
function planeOverLoadVoApi:partFragmentComposeAndPosed(partFragmentId,posIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=1})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_ok"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartFComposeAndPosed(partFragmentId,posIndex,onRequestEnd)
end

--零件锁定/解锁（2）
function planeOverLoadVoApi:partLock(partId,callback)
	local partVo = self:getPartVoById(partId)
	if partVo then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				eventDispatcher:dispatchEvent("plane.ol.refresh",{type=2})
				if callback then
					callback()
				end
			end
		end
		socketHelper:planeOLPartLock(partId,partVo:isLock() == true and 0 or 1,onRequestEnd)
	end
end

--零件装配（3）
function planeOverLoadVoApi:partPosed(partId,posIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=3})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip5"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartPosed(partId,posIndex,onRequestEnd)
end

--零件一键装配（4）
function planeOverLoadVoApi:partPosedOneKey(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=4})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip5"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartPosedOneKey(onRequestEnd)
end

--零件分解（5）
function planeOverLoadVoApi:partDecompose(partId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=5})
			if sData and sData.data and sData.data.reward then
				local award = FormatItem(sData.data.reward)
				G_showRewardTip(award,true)
				if callback then
					callback()
				end
			end
		end
	end
	socketHelper:planeOLPartDecompose(partId,onRequestEnd)
end

--一键分解零件（6）
function planeOverLoadVoApi:partDecomposeOneKey(partQualityTb,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=6})
			if sData and sData.data and sData.data.reward then
				local award = FormatItem(sData.data.reward)
				G_showRewardTip(award,true)
				if callback then
					callback()
				end
			end
		end
	end
	socketHelper:planeOLPartDecomposeOneKey(partQualityTb,onRequestEnd)
end

--零件碎片分解（7）
function planeOverLoadVoApi:pFDecompose(partFragmentId,num,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=7})
			if sData and sData.data and sData.data.reward then
				local award = FormatItem(sData.data.reward)
				G_showRewardTip(award,true)
				if callback then
					callback()
				end
			end
		end
	end
	socketHelper:planeOLPFDecompose(partFragmentId,num,onRequestEnd)
end

--一键分解零件碎片（8）
function planeOverLoadVoApi:pFDecomposeOneKey(pFQualityTb,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=8})
			if sData and sData.data and sData.data.reward then
				local award = FormatItem(sData.data.reward)
				G_showRewardTip(award,true)
				if callback then
					callback()
				end
			end
		end
	end
	socketHelper:planeOLPFDecomposeOneKey(pFQualityTb,onRequestEnd)
end

--零件升级（9）
function planeOverLoadVoApi:partUpLv(partId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=9})
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartUpLv(partId,onRequestEnd)
end

--零件强化（10）
function planeOverLoadVoApi:partUpRank(partId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=10})
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartUpRank(partId,onRequestEnd)
end

--零件突破（11）
function planeOverLoadVoApi:partEvolution(partId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=11})
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLPartEvolution(partId,onRequestEnd)
end

--装置装配（101）
function planeOverLoadVoApi:devicePosed(deviceId,posIndex,placeIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=101})
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLDevicePosed(deviceId,posIndex,placeIndex,onRequestEnd)
end

--装置锁定/解锁（102）
function planeOverLoadVoApi:deviceLock(deviceId,callback)
	local deviceVo = self:getDeviceVoById(deviceId)
	if deviceVo then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				eventDispatcher:dispatchEvent("plane.ol.refresh",{type=102})
				if callback then
					callback()
				end
			end
		end
		socketHelper:planeOLDeviceLock(deviceId,deviceVo:isLock() == true and 0 or 1,onRequestEnd)
	end
end

--装置一键装配(103)
function planeOverLoadVoApi:devicePosedOneKey(posIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=103})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_ok"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLDevicePosedOneKey(posIndex,onRequestEnd)
end

--装置一键卸下(104)
function planeOverLoadVoApi:deviceTakeOffOneKey(posIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=104})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_takeOff_ok"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLDeviceTakeOffOneKey(posIndex,onRequestEnd)
end

--装置强化(105)
function planeOverLoadVoApi:deviceUpRank(deviceId,costTb,lvs,posIndex,placeIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:resetEffectSuitTb()
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=105})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_grow_success"),30)
			if callback and sData and sData.data and sData.data.newid then
				callback(sData.data.newid)
			end
		end
	end
	socketHelper:planeOLDeviceUpRank(deviceId,costTb,lvs,posIndex,placeIndex,onRequestEnd)
end

--解锁槽位(301)
function planeOverLoadVoApi:unlockPos(posIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("plane.ol.refresh",{type=301})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ryml_lb18"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:planeOLUnlockPos(posIndex,onRequestEnd)
end