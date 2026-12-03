acHygdVo = activityVo:new()

function acHygdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hygdCfg"
    return nc
end

function acHygdVo:updateSpecialData(data)
    if data ~= nil then
        self.shopList={}
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hygdCfg["cfg"..data.cfg]
        end

        if data.loginReward then --登录奖励领取
            self.loginReward = data.loginReward
        end

        if data.shopList1 then --商店1领取
            self.shopList[1] = data.shopList1
        end

        if data.shopList2 then --商店2领取
            self.shopList[2] = data.shopList2
        end

        if data.chargeGem then --充值钻石总数
            self.chargeGem = data.chargeGem
        end

        if data.giftBuy then --礼包购买记录 [购买次数/领取次数]
            self.giftBuy = data.giftBuy
        end

        if data.task then --每日任务 【1，0】
            self.task = data.task
        end

        if data.giftGroup then --礼包显示组
            self.giftGroup = data.giftGroup
        end

        if data.chargeReward then --充值奖励
            self.chargeReward = data.chargeReward
        end

        if data.activeSt then --开始时间
            self.activeSt = data.activeSt
        end

        if data.activeEt then --结束时间
            self.activeEt = data.activeEt
        end

        if data.item then --道具数量
            if data.item.hygd_p1 then
                self.item1 = data.item.hygd_p1
            end
            if data.item.hygd_p2 then
                self.item2 = data.item.hygd_p2
            end
        end

    end
end