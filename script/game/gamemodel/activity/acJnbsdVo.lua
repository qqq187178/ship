acJnbsdVo=activityVo:new()
function acJnbsdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJnbsdVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acJnbsdVo")
        
        if data.rewardTb and data.rewardTb.shopList then 
            self.shopList = data.rewardTb.shopList
        end

        if data.changeItem then -- 两种货币
            self.changeItem = data.changeItem
        end
        -------------------------------------------
        if data.shop then -- 购买次数记录
            self.shop = data.shop
        end
    end
end

function acJnbsdVo:resetData()
    self.v = 0
end