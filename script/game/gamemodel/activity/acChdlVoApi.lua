acChdlVoApi={
	name="chdl"
}

function acChdlVoApi:getAcVo()
	return activityVoApi:getActivityVo("chdl")
end

function acChdlVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acChdlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acChdlVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acChdlVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acChdlVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acChdlVoApi:canReward()
	local isfree=true
	if self:isToday()==true then
		isfree=false
	end
	return isfree
end

function acChdlVoApi:getAllGroup()
	local vo=self:getAcVo()
	local allTb={}
	for k1,v1 in pairs(vo.groupA) do
		table.insert(allTb,v1)
	end
	for k2,v2 in pairs(vo.groupB) do
		table.insert(allTb,v2)
	end
	for k3,v3 in pairs(vo.groupC) do
		table.insert(allTb,v3)
	end
	return allTb
end

function acChdlVoApi:getExchangeGroup(selectId)
	local vo=self:getAcVo()
	local groupTb={}
	local selectIdx=1
	for k1,v1 in pairs(vo.groupA) do
		if tonumber(selectId)==tonumber(v1) then
			groupTb=G_clone(vo.groupA)
			selectIdx=1
		end
	end
	for k2,v2 in pairs(vo.groupB) do
		if tonumber(selectId)==tonumber(v2) then
			groupTb=G_clone(vo.groupB)
			selectIdx=2
		end
	end
	for k3,v3 in pairs(vo.groupC) do
		if tonumber(selectId)==tonumber(v3) then
			groupTb=G_clone(vo.groupC)
			selectIdx=3
		end
	end
	for k4,v4 in pairs(groupTb) do
		if tonumber(selectId)==tonumber(v4) then
			table.remove(groupTb,k4)
		end
	end
	return groupTb,selectIdx
end

function acChdlVoApi:showSelectDialog(tType,layerNum,callBack,showTanksTb)
	local sd=acChdlSelectDialog:new()

	local params = {}
	params.layerNum = layerNum
    params.callBack = callBack
    if showTanksTb then
    	local xx,hasTb=tankVoApi:getAllTanksInByType(tType)
    	local keyTable={}
    	local shipTb={}
    	for k,v in pairs(showTanksTb) do
    		table.insert(keyTable,{key=tonumber(v)})
    		shipTb[tonumber(v)]={0}
    		for k2,v2 in pairs(hasTb) do
    			if tonumber(k2)==tonumber(v) then
    				shipTb[tonumber(v)]={v2[1]}
    			end
    		end
    	end
    	params.keyTable=keyTable
    	params.shipTb=shipTb
    else
    	params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(tType)
    end

	sd:init(params)
end

function acChdlVoApi:getCost(selectId,num)
	if selectId==nil or num==nil then
		return 0,0
	end
	local vo=self:getAcVo()
	local a1,groupIdx=self:getExchangeGroup(selectId)
	local minNum=vo.exCost[groupIdx]--基础消耗
	local maxNum=vo.upLimit[groupIdx]--消耗封顶
	local useNumTb={vo.A,vo.B,vo.C}
	local exchageNum=vo.exUpNum[groupIdx]--兑换多少次涨价
	local addNum=vo.upValue[groupIdx]--每次涨价的幅度
	local costGoldNum=0
	for i=0,num-1 do
		local useNum=useNumTb[groupIdx]+i--已经兑换次数
		local leiNum=math.floor(useNum/exchageNum)*addNum--累计增加的价格
		costGoldNum=costGoldNum+math.min(minNum+leiNum,maxNum)
	end

	local costTickNum=vo.ticketNeed[groupIdx]*num
	return costGoldNum,costTickNum
end

function acChdlVoApi:dispose()
end

