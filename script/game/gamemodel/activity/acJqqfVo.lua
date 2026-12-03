acJqqfVo = activityVo:new()

function acJqqfVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acJqqfVo:updateSpecialData(data)
    if self.appear == nil then
        self.appear = 1
    end
    if data.cfg then
        self.appear = data.cfg
    end

	if data.cost1 then
        self.cost1 = data.cost1
    end
    if data.cost2 then
        self.cost2 = data.cost2
    end
    if data.costMul then
        self.costMul = data.costMul
    end
    if data.changeItem then
        self.changeItem = data.changeItem
    end

    if data.rewardTb then
        self.giftList=data.rewardTb.giftList
        self.shopList=data.rewardTb.shopList
        self.pool=data.rewardTb.pool
    end


    if data.ch then
        self.ch = data.ch
    end
    if data.jqqf_a1 then
        self.jqqf_a1 = data.jqqf_a1
    end
    if data.jqqf_a2 then
        self.jqqf_a2 = data.jqqf_a2
    end
    if data.shop then
        self.shop = data.shop
    end

end