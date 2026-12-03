acAbjbVo = activityVo:new()

function acAbjbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.consumes = {}
    
    return nc
end

function acAbjbVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acAbjbVo")
        
        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end
        
        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end
        
        if data.t then
            self.t = data.t
        end
        
        if data.shipType then --三种船展示
            self.shipType = data.shipType
        end
        
        if data.consume1 then --组装配置
            self.consumes[1] = data.consume1
        end
        if data.consume2 then
            self.consumes[2] = data.consume2
        end
        if data.consume3 then
            self.consumes[3] = data.consume3
        end
        
        if data.rewardTb and data.rewardTb.failItem then --保底道具
            self.failItem = data.rewardTb.failItem
        end
        
        if data.rewardTb and data.rewardTb.prize then --奖励
            self.prize = data.rewardTb.prize
        end
    end
end
