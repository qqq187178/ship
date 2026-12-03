acGpsjVo = activityVo:new()

function acGpsjVo:new(type)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.type=type

    return nc
end

function acGpsjVo:updateSpecialData(data)
    if data ~= nil then

        if data.gpsj.plat then -- 平台ID
            self.plat = data.gpsj.plat
        end

        if data.gpsjp.score then
            self.scoreGroupCfgIndexData = data.gpsjp.score -- 积分各组的配置数据以及刷新开始时间
        end

        if data.gpsjp.shop then
            self.shopGroupCfgIndexData = data.gpsjp.shop -- 商城各组的配置数据以及刷新开始时间
        end

        if data.gpsjp.c then
            self.newCfgIndexData = data.gpsjp.c -- 最新的配置版本
        end

        if data.gpsj.info.score.page then -- 积分页签的总的详细数据
            self.totalScorePageData = data.gpsj.info.score.page
        end

        if data.gpsj.info.score.s then -- 积分页签的积分值tb
            self.totalScoreNumPageData = data.gpsj.info.score.s
        end

        if data.gpsj.info.shop.page then -- 商城页签的总的详细数据
            self.totalShopPageData = data.gpsj.info.shop.page
        end

        if data.gpsj.info.shop.s then -- 商城页签的狗牌数量值tb
            self.totalCoinNumPageData = data.gpsj.info.shop.s
        end

    end
end

function acGpsjVo:canReward()
	return false
end