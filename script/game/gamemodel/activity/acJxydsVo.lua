acJxydsVo = activityVo:new()

function acJxydsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acJxydsVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acJxydsVo")
        
        if data.shopRecharge then -- 折扣商店折扣点
            self.shopRecharge = data.shopRecharge
        end
        
        if data.shopType then --商店折扣类型（只影响商店折扣描述，如果为1，则具体写明每次再减discount{1}%，最低discount{2}折，如果为2，则写明折上discount{次数}折）
            self.shopType = data.shopType
        end
        
        if data.discount then --折扣参数
            self.discount = data.discount
        end
        
        if data.rewardTb and data.rewardTb.rechargeList then --累计充值返利
            self.rechargeList = data.rewardTb.rechargeList
        end

        if data.rewardTb and data.rewardTb.shopList then --折扣商店
            self.shopList = data.rewardTb.shopList
        end

        ------------------------------------------

        if data.ch then --充值奖励领取记录 1已领取 0未领取
            self.ch = data.ch
        end

        if data.gem then ---累计充值
            self.gem = data.gem
        end

        if data.s then ---商店购买记录 ---商品下标的购买次数
            self.s = data.s
        end
    end
end
