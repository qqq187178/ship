acGoodsproceVo = activityVo:new()

function acGoodsproceVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    return nc
end

function acGoodsproceVo:updateSpecialData(data)
    if data ~= nil then
        -- print_r(data, "acGoodsproceVo")

        if data.rewardTb and data.rewardTb.shopList then -- 
            self.shopList = data.rewardTb.shopList
        end

        if data.rewardTb and data.rewardTb.pool1 then -- 
            self.pool1 = data.rewardTb.pool1
        end
        if data.rewardTb and data.rewardTb.pool2 then -- 
            self.pool2 = data.rewardTb.pool2
        end
        if data.rewardTb and data.rewardTb.pool3 then -- 
            self.pool3 = data.rewardTb.pool3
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

        if data.shop then
            self.shop = data.shop
        end

        if data.scoreItem then
            self.scoreItem = data.scoreItem
        end
        if(data.scoreItem)then
            for k, v in pairs(data.scoreItem) do
                if(self[v] == nil)then
                    self[v] = 0
                end
            end
        end
        if(self.scoreItem)then
            for k, v in pairs(self.scoreItem) do
                if (data[v]) then
                    self[v]=data[v]
                end
            end
        end
    end
end
