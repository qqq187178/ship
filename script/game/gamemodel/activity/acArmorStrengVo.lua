acArmorStrengVo=activityVo:new()
function acArmorStrengVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acArmorStrengVo:updateSpecialData(data)
	--稀土节省数量
	if data.rv then
		self.saveXiTu = data.rv
	end

	if data.addNum then
		self.addNum = data.addNum
	end

	if data.addexp then
		self.addExp = data.addexp
	end
end
