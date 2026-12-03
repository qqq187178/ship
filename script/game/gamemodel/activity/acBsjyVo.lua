acBsjyVo = activityVo:new()
function acBsjyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acBsjyVo:updateSpecialData(data)
    if data ~= nil then
        -- print_r(data, "acBsjyVo")
        
        if data.cost then -- 单抽花费
            self.cost1 = data.cost
        end

        if data.mulc then -- 多抽花费
            self.cost2 = data.mulc
        end

        if data.mul then  --10倍连抽
            self.mul = data.mul
        end

        if data.vipCost then--{vip等级，消耗的金币，取第四个奖池,每日次数限制}
            self.vipCost = data.vipCost
        end

        if data.rewardlist then -- 前端说明显示
            self.rewardlist = data.rewardlist
        end

        if data.costNum then -- 商店需求抽奖消耗钻石数
            self.costNum = data.costNum
        end

        if data.shopList then -- 商店列表
            self.shopList = data.shopList
        end

        if data.rateUp then -- 异星宝石合成成功率上升
            self.rateUp = data.rateUp
        end

        ------------------------------------
        if data.gem then ---活动期间消耗的钻石
            self.gem = data.gem
        end

        if data.f then -----  当前vip次数
            self.f = data.f
        end

        if data.l then ----当前抽奖到哪个位置
            self.l = data.l
        end

        if data.s then ----商店 商品id对应的次数 i1,i2
            self.s = data.s
        end

        if data.t then
            self.t = data.t
        end

        if data.v then
            self.v = data.v
        end
    end
end
