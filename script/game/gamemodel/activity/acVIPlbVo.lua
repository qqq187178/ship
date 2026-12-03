acVIPlbVo = activityVo:new()
function acVIPlbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acVIPlbVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acVIPlbVo")
        
        if data.rewardTb and data.rewardTb.shopList then -- 任务（标识，参数，奖励）
            self.shopList = data.rewardTb.shopList
        end
        
        if data.buyLimit then ----可购买最大次数
            self.buyLimit = data.buyLimit
        end

        --------------------------------------
        if data.vip then ----记录已经完成的VIP等级
            self.vip = data.vip
        end

        if data.times then ----最大购买次数
            self.times = data.times
        end

        if data.rd then ----最大购买次数
            self.rd = data.rd
        end
    end
end

function acVIPlbVo:resetData()
    self.v = 0
end
