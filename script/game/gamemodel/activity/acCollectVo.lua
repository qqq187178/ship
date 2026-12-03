acCollectVo=activityVo:new()
function acCollectVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.version=1
    self.curSJ=0
	return nc
end

function acCollectVo:updateSpecialData(data)
    if data~=nil then
        if data.showList then
            self.showList=data.showList
        end
        if data.flash then
            self.flickTb=data.flash
        end
        if data.shopList then
            self.shopList=data.shopList
        end
        if data.cost1 then
            self.cost1=data.cost1
        end
        if data.cost2 then
            self.cost2=data.cost2
        end
        if data.shop then
            self.buyNumTb=data.shop
        end
        if data.s then
            self.curSJ=data.s
        end
    end
end