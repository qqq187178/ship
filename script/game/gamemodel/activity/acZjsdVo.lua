acZjsdVo = activityVo:new()
function acZjsdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acZjsdVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acZjsdVo")
        
        --任务列表（type：任务类型，num：任务参数）
        if data.rewardTb and data.rewardTb.taskList then
            self.taskList = data.rewardTb.taskList
        end
        
        --兑换商店列表（vip：限制VIP等级，需要大于等于该等级。Limit：可兑换的次数上限。Num：兑换需要的令牌数量）
        if data.rewardTb and data.rewardTb.shopList then
            self.shopList = data.rewardTb.shopList
        end
        
        ------------------------------------------
        if data.t then
            self.t = data.t
        end

        ------兑换道具
        if data.zjsd_a1 then
            self.zjsd_a1 = data.zjsd_a1
        end
        
        -- 商店 下标对应商品id 值对应已兑换次数
        if data.shop then
            self.shop = data.shop
        end

        -- --------任务数据
        -- [---------------下标对应任务id  
        --   10,---------当前值（进度）
        --   1--------领取状态  1已领取 0未领取
        -- ],
        if data.tk then
            self.tk = data.tk
        end
    end
end

function acZjsdVo:resetData()
    self.v = 0
end
