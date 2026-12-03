acSuperEquipOffVo=activityVo:new()
function acSuperEquipOffVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.costGoldArr = {}
	self.costGold2Arr = {}
	self.costXiTuArr = {}
	self.costXiTu2Arr = {}
	self.goldZArr = {}
	self.goldZ2Arr = {}
	self.xituZArr = {}
	self.xituZ2Arr = {}
	self.saveGold = 0
	self.saveXiTu = 0
	self.costGoldCount = 0
	self.costXiTuCount = 0
	return nc
end

function acSuperEquipOffVo:updateSpecialData(data)
	--稀土节省数量
	if data.rv then
		self.saveXiTu = data.rv
	end

	--钻石节省数量
	if data.gv then
		self.saveGold = data.gv
	end

	--稀土抽取次数
	if data.rnum then
		self.costXiTuCount = data.rnum
	end

	--钻石抽取次数
	if data.gnum then
		self.costGoldCount = data.gnum
	end
	
	--稀土抽取
	if data.r5CostOff then
		self.costXiTuArr = data.r5CostOff
	end

	--钻石抽取
	if data.goldCostOff then
		self.costGoldArr = data.goldCostOff
	end

	--稀土5连抽
	if data.r5CostOff5 then
		self.costXiTu2Arr = data.r5CostOff5
	end

	--钻石5连抽
	if data.goldCostOff5 then
		self.costGold2Arr = data.goldCostOff5
	end

	--稀土抽奖折扣百分比
	if data.r5PointOff then
		self.xituZArr = data.r5PointOff
	end

	--钻石抽奖折扣百分比
	if data.goldPointOff then
		self.goldZArr = data.goldPointOff
	end

	--稀土5抽奖折扣百分比
	if data.r5PointOff5 then
		self.xituZ2Arr = data.r5PointOff5
	end

	--钻石5抽奖折扣百分比
	if data.goldPointOff5 then
		self.goldZ2Arr = data.goldPointOff5
	end

end
