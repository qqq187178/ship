acVipkhVo = activityVo:new()

function acVipkhVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acVipkhVo:updateSpecialData(data)
    if data.cfg then
        self.version=data.cfg
    end
	if data.rewardTb then
        self.shopList=data.rewardTb.shopList
    end
    if data.rechargeNum then
        self.rechargeNum=data.rechargeNum
    end
    if data.shop then
        self.shop=data.shop
    end
    if data.gems then
        self.gems=data.gems
    end
    
end