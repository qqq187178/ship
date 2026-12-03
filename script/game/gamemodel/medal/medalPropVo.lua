--指挥官勋章材料
medalPropVo={}
function medalPropVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function medalPropVo:initWithData(propId, propNum)
	self.id=propId or 0 				--指挥官勋章材料配置ID
	self.num=tonumber(propNum)		    --指挥官勋章材料数量,number
end

function medalPropVo:getNum()
	return self.num
end

function medalPropVo:getSortId()
	if self.id and self.id ~= 0 then
		local pType = string.sub(self.id,1,2)
		local index = string.sub(self.id,3)
		if pType == "mp" then
			return 2,index
		elseif pType == "xp" then
			return 1, index
		elseif pType=="bo" or pType=="ke" then
			return 3, index
		end
	end
	return 1,1
end

