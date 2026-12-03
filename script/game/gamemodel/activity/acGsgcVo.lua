acGsgcVo = activityVo:new()

function acGsgcVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acGsgcVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acGsgcVo")

        if data.cfg then
            self.version = data.cfg
        end
        
        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end
        
        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end
        
        if data.t then
            self.t = data.t
        end
        
        if data.costMul then----第二个按钮为X连抽
            self.costMul = data.costMul
        end
        
        if data.fruitRoutine then----N次获得一个果实（第N次获得第一个，第2N次获得第二个）
            self.fruitRoutine = data.fruitRoutine
        end
        
        if data.rewardTb and data.rewardTb.pool then --大奖奖池
            self.pool = data.rewardTb.pool
        end
        
        if data.rewardTb and data.rewardTb.giftList then --奖励（标识，参数，奖励）
            self.giftList = data.rewardTb.giftList
        end
        
        if data.rewardTb and data.rewardTb.shopList then --商店
            self.shopList = data.rewardTb.shopList
        end
        --------------------------------
        
        if data.gsgc_a1 then ---果实
            self.gsgc_a1 = data.gsgc_a1
        end

        if data.gsgc_a2 then ---树汁
            self.gsgc_a2 = data.gsgc_a2
        end
        
        if data.shop then --下标对应物品  记录的已购买次数
            self.shop = data.shop
        end
        
        if data.g then --果实奖励领取记录 下标对应奖励下标  1已领取 0未领取
            self.g = data.g
        end
    end
end
