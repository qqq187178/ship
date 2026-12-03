acNszbVo = activityVo:new()

function acNszbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acNszbVo:updateSpecialData(data)
    if data ~= nil then
        -- print("~~~~~~女神装备： ")
        -- G_dayin(data)
        if data.cfg then
            self.cfgIndex = data.cfg
            require "luascript/script/config/gameconfig/nszbCfg"
            self.acCfg = nszbCfg[data.cfg]
            if self.acCfg then
                self.version = self.acCfg.version
            end
        end
		if data.score then
			self.point =data.score--所得积分
		end
        if self.point == nil then
            self.point = 0
        end

		if data.r then
			self.pointReward =data.r--积分奖励领取状态
		end
        if self.pointReward == nil then
            self.pointReward = {}
        end

        if data.gems then
            self.totalRecharge = data.gems--活动期间总充值额度
        end
        if self.totalRecharge == nil then
            self.totalRecharge = 0
        end

        --提升倍率后端未返回
        -- if data.prate then
        --     self.pointRebate = data.prate--积分获得提升倍率
        -- end
        -- if self.pointRebate == nil then
        --     self.pointRebate = 0
        -- end

        if data.shop then
            self.shopData = data.shop--商店消费数量集合
        end
        if self.shopData == nil then
            self.shopData = {}
        end
    end
end
