--战机控制室零件
planePartVo={}

function planePartVo:new(id)
	local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id
    nc.lv=0--等级
    nc.rank=0--强化等级
    nc.lock=false--是否锁定
	return nc
end

function planePartVo:initWithData(pData)
	if pData then
		self.rank = pData[1] or 0
		self.lv = pData[2] or 0
	end
end

function planePartVo:getId()
	return self.id
end

function planePartVo:getLv()
	return self.lv
end

function planePartVo:getRank()
	return self.rank
end

function planePartVo:isLock()
	return self.lock
end

function planePartVo:setLock(lockFlag)
	self.lock = lockFlag
end

function planePartVo:getNextRank()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if self.rank < partCfg.maxStep then
		return self.rank + 1
	end
	return nil
end

function planePartVo:getMaxLv()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	return partCfg.maxLv
end

function planePartVo:getMaxRank()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	return partCfg.maxStep
end

--零件类型
function planePartVo:getType()
	return planeOverLoadVoApi:getPartTypeById(self.id)
end

--零件品质
function planePartVo:getColor()
	return planeOverLoadVoApi:getPartColorById(self.id)
end

--获取零件的装配槽位,可用来判断该零件是否已装配
function planePartVo:getPosedIndex()
	return planeOverLoadVoApi:getPartPosedIndex(self.id)
end

function planePartVo:getName()
	return planeOverLoadVoApi:getPartNameById(self.id)
end

function planePartVo:getIcon(clickCallBack,showLock)
	return planeOverLoadVoApi:getPartIcon(self.id,self.lv,self.rank,clickCallBack,showLock and self.lock or nil)
end

function planePartVo:getCfg()
	return planeOverLoadVoApi:getPartCfgById(self.id)
end

--装配该零件后解锁槽位上装置孔的数量（从前往后）
function planePartVo:getPlaceNum()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	return partCfg.placeNum
end

--突破后保留的品阶等级/强化等级
function planePartVo:rankAfterEvolution()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	return partCfg.stepLeft
end
--零件的属性
function planePartVo:getAddAttBase(nextLv,nextRank)
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	local attTb = {}
	--基础
	local baseValue = partCfg.att
	local addValue = 0
	local rankAddFlag = true--是否加上强化增加的属性值
	if nextLv == true then
	    if self.lv < partCfg.maxLv then
	        addValue = partCfg.lvGrow * (self.lv+1)
	    elseif partCfg.lvTo then
	    	local partCfgUp = planeOverLoadVoApi:getPartCfgById(partCfg.lvTo)
	    	baseValue = partCfgUp.att
	    	addValue = partCfgUp.lvGrow * (self.lv+1) + partCfgUp.stepAtt[partCfg.stepLeft]
	        rankAddFlag = false
	    end
	else
	    addValue = partCfg.lvGrow * self.lv
	end
    
    if rankAddFlag == true then
		if nextRank == true then
		    if self.rank < partCfg.maxStep then
				addValue = addValue + partCfg.stepAtt[self.rank + 1]
			end
		else
			if self.rank > 0 then
			    addValue = addValue + partCfg.stepAtt[self.rank]
			end
		end
	end
	attTb[partCfg.attType] = baseValue+addValue
	return attTb
end

--零件的属性
function planePartVo:getAddAtt(nextLv,nextRank)
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	--基础
	local attTb = self:getAddAttBase(nextLv,nextRank)
	--装置
	local posIndex = self:getPosedIndex()
	if posIndex then
		local holeTb = planeOverLoadVoApi:getHoleTbByPos(posIndex)
		if holeTb then
			for k,v in pairs(holeTb) do
				if v then
					local deviceVo = planeOverLoadVoApi:getDeviceVoById(v)
					if deviceVo then
						local deviceAdd = deviceVo:getAddAtt()-- nil, partCfg.guozaiUp) 测试说先不更
						if deviceAdd and SizeOfTable(deviceAdd) > 0 then
							local addValue
	                        for kk,vv in pairs(deviceAdd) do
	                        	addValue = vv
	                        	if partCfg.guozaiUp then
	                        		addValue = vv * (1+partCfg.guozaiUp)
	                        	end
	                        	if attTb[kk] == nil then
									attTb[kk] = addValue
								else
									attTb[kk] = addValue + attTb[kk]
								end

								print("jdsfljfldsjflfsdj", k, v, kk, vv, addValue, partCfg.guozaiUp)
	                        end
						end
					end
				end
			end
		end
	end
	return attTb
end

--零件的强度
function planePartVo:getStrong(nextLv,nextRank)
	return math.ceil(planeOverLoadVoApi:getStrongByAttTb(self:getAddAtt(nextLv,nextRank)))
end


--突破后的零件id
function planePartVo:getHigeCfg()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if partCfg and partCfg.lvTo then
		return partCfg.lvTo,planeOverLoadVoApi:getPartCfgById(partCfg.lvTo)
	end
	return nil
end

--获得突破后的等级上限
function planePartVo:getMaxLvHigeColor()
	local highId,partCfg = self:getHigeCfg()
	if partCfg then
		return partCfg.maxLv
	end
	return nil
end


function planePartVo:getAddAttHigeColor()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	local highId,partHighCfg = self:getHigeCfg()
	local attTb = {}
	if partHighCfg then
		--基础
		attTb[partHighCfg.attType] = partHighCfg.att + partHighCfg.lvGrow * self.lv + partHighCfg.stepAtt[partCfg.stepLeft]
		--装置
		local posIndex = self:getPosedIndex()
		if posIndex then
			local holeTb = planeOverLoadVoApi:getHoleTbByPos(posIndex)
			if holeTb then
				for k,v in pairs(holeTb) do
					if v then
						local deviceVo = planeOverLoadVoApi:getDeviceVoById(v)
						if deviceVo then
							local deviceAdd = deviceVo:getAddAtt(nil, partHighCfg.guozaiUp)
							if deviceAdd and SizeOfTable(deviceAdd) > 0 then
								local addValue
		                        for kk,vv in pairs(deviceAdd) do
		                        	addValue = vv
		                        	-- if partHighCfg.guozaiUp then
		                        	-- 	addValue = vv * (1+partHighCfg.guozaiUp)
		                        	-- end
		                        	if attTb[kk] == nil then
										attTb[kk] = addValue
									else
										attTb[kk] = addValue + attTb[kk]
									end
		                        end
							end
						end
					end
				end
			end
		end
	end
	return attTb
end

function planePartVo:getAddAttTbHigeColor()
	local highId,partHighCfg = self:getHigeCfg()
	local attTb = {}
	if partHighCfg then
		local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
		--基础
		attTb[partHighCfg.attType] = partHighCfg.att+partHighCfg.lvGrow * self.lv + partHighCfg.stepAtt[partCfg.stepLeft]
	end
	return attTb
end

--零件的强度
function planePartVo:getHigeStrong()
	return math.ceil(planeOverLoadVoApi:getStrongByAttTb(self:getAddAttHigeColor()))
end

--升级消耗(消耗 经验卡，返回 经验卡数量)
function planePartVo:getUpLvCost()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if self.lv < partCfg.maxLv then
        return FormatItem({overload={exp=partCfg.expCost}})
    elseif partCfg.lvTo then
	    local partCfgUp = planeOverLoadVoApi:getPartCfgById(partCfg.lvTo)
	    return FormatItem({overload={exp=partCfgUp.expCost}})
	end
	return nil
end

--是否可升级
function planePartVo:checkIfCanUpLv()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if self.lv < partCfg.maxLv then
		if planeOverLoadVoApi:getPartExp() >= partCfg.expCost then
			return 1
		end
		return 0--经验不足
	end
	if partCfg.lvTo then
		local partCfg = planeOverLoadVoApi:getPartCfgById(partCfg.lvTo)
		if planeOverLoadVoApi:getPartExp() >= partCfg.expCost then
			return 1
		end
		return 0
	end
	return -1--已达最大等级
end

--强化消耗(消耗 同品质零件碎片，返回 同品质零件碎片数量)
function planePartVo:getUpRankCost()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	local fr = {}
	fr[partCfg.fragment] = partCfg.stepCost[self.rank+1]
	return FormatItem({overload=fr})
end

--是否可强化
function planePartVo:checkIfCanUpRank()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if self.rank < partCfg.maxStep then
		local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(partCfg.fragment)
        if partFragmentVo and partFragmentVo:getNum() >= partCfg.stepCost[self.rank+1] then
        	return 1
        end
        return 0--零件碎片不足
	end
	return -1--已达最大强化等级
end

--突破消耗(消耗 经验卡+高一品质零件碎片，返回 返回经验卡数量+高一品质零件碎片数量)
function planePartVo:getEvolutionCost()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	local cost = {}
	cost.exp=partCfg.breakExp
	cost[partCfg.breakFragment] = partCfg.breakNum
	if partCfg.extraCost then
		cost.e1=partCfg.extraCost
	end
	return FormatItem({overload=cost})
end

--是否可突破
function planePartVo:checkIfCanUpEvolution()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	if self.rank < partCfg.maxStep then
		return -4,partCfg.maxStep--强化等级未满级
	end
	if partCfg.breakFragment == nil then
		return -3--已满级
	end
	if self.lv < partCfg.maxLv then
		return -2,partCfg.maxLv--等级未满级
	end
	if planeOverLoadVoApi:getPartExp() < partCfg.breakExp then
		return -1,partCfg.breakExp--经验不足
	end

	if partCfg.extraCost and planeOverLoadVoApi:getE1Num() < partCfg.extraCost then
		return -1.5,partCfg.extraCost--所需道具不足
	end

	local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(partCfg.breakFragment)
    if partFragmentVo and partFragmentVo:getNum() >= partCfg.breakNum then
    	return 1
    end
    return 0,partCfg.breakNum--所需零件碎片不足
end

--分解返还 经验返还  返还碎片类型  返还碎片数量
function planePartVo:getDecomposExpAndPf()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.id)
	local expUsed = partCfg.expCost * self.lv
	local partFragmentUsed = 0
	if self.rank > 0 then
		for i=1,self.rank do
			partFragmentUsed = partFragmentUsed + partCfg.stepCost[i]
		end
	end
	local expBack = math.floor(expUsed * planeOverLoadVoApi:getDecomposExpBack())
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(partCfg.fragment)
	partFragmentUsed = partFragmentUsed + partFragmentCfg.needNum
	return expBack,partCfg.fragment,math.floor(partFragmentUsed * planeOverLoadVoApi:getDecomposFragmentBack())
end

--分解返还
function planePartVo:getDecomposReward()
	local expBack,fragment,fragmentNum = self:getDecomposExpAndPf()
	local backReward = {}
	if expBack > 0 then
		backReward.exp=expBack
	end
	if fragment and fragmentNum > 0 then
		backReward[fragment] = fragmentNum
	end
	return FormatItem({overload=backReward})
end
