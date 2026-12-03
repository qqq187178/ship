acLphmVo = activityVo:new()
function acLphmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLphmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
        end
        if data.giftLimit then
            self.giftLimit = data.giftLimit
        end
        if data.itemCost then
            self.itemCost = data.itemCost
        end
        if data.giftCost then
            self.giftCost = data.giftCost
        end
        if data.score then
            self.score = data.score
        end
        if data.rewardTb then
            self.taskShow = data.rewardTb.taskShow
            self.shopList = data.rewardTb.shopList
            self.pool = data.rewardTb.pool
            self.gift = data.rewardTb.gift
        end

        if data.shop then
            self.shop = data.shop
        end
        if data.xyd then
            self.xyd = data.xyd
        end
        if data.sscore then
            self.sscore = data.sscore
        end
        if data.lphm_a1 then
            self.lphm_a1 = data.lphm_a1
        end
        if data.lphm_a2 then
            self.lphm_a2 = data.lphm_a2
        end
        if data.lphm_a3 then
            self.lphm_a3 = data.lphm_a3
        end
        if data.gn then
            self.gn = data.gn
        end
        -- if data.sscore then
        --     self.sscore = data.sscore
        -- end
        -- if data.sscore then
        --     self.sscore = data.sscore
        -- end


    end
end