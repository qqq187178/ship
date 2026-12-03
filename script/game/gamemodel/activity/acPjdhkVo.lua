acPjdhkVo = activityVo:new()
function acPjdhkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acPjdhkVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acPjdhkVo")
        
        if data.rewardTb and data.rewardTb.getItem then -- 体力消耗获得道具
            self.getItem = data.rewardTb.getItem
        end
        
        if data.rewardTb and data.rewardTb.shopList then -- 商店
            self.shopList = data.rewardTb.shopList
        end
        
        if data.rechargeNum then -- 充值解锁商店需求
            self.rechargeNum = data.rechargeNum
        end
        
        if data.energyNeed then -- 体力消耗需求
            self.energyNeed = data.energyNeed
        end
        
        --------------------------------------
        if data.slog then -- 购买记录 下标对应商品 数值为购买次数
            self.slog = data.slog
        end

        if data.gem then -- 充值
            self.gem = data.gem
        end

        if data.energy then -- 消耗体力
            self.energy = data.energy
        end

        if data.elog then -- 体力领取记录 1已领取0未领取
            self.elog = data.elog
        end
    end
end

function acPjdhkVo:resetData()
    self.v = 0
end
