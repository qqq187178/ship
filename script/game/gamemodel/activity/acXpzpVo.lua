acXpzpVo = activityVo:new()

function acXpzpVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acXpzpVo:updateSpecialData(data)
	if data~=nil then
        -- print_r(data,"acXpzpVo")

        if data.flickReward then -- 
            self.flickReward = data.flickReward
        end

        if data.normalReward then -- 
            self.normalReward = data.normalReward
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

        if data.buyItem then
            self.buyItem = data.buyItem
        end

        if data.l then -- 已装配芯片数量
            self.l = data.l
        end

        if data.buyLimit then -- 可购买数量
            self.buyLimit = data.buyLimit 
        end

        if data.buynum then -- 剩余购买数量
            self.buynum = data.buynum 
        end

        if data.rlog then 
            self.rlog = data.rlog 
        end
        if self.rlog==nil then self.rlog = {} end

        if data.poolNum then -- 芯片数量
            self.poolNum = data.poolNum 
        end

        if data.gems then -- 已充值
            self.gems = data.gems 
        end

        if data.rechargeNum then -- 充值额度
            self.rechargeNum = data.rechargeNum 
        end
        
        if data.price then -- 原价
            self.price = data.price 
        end
        if data.value then -- 售价
            self.value = data.value 
        end
    end
end