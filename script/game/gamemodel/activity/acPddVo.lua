acPddVo = activityVo:new()
function acPddVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acPddVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acPddVo")
        
        --商店列表
        --type：限制类型，1-玩家等级，2-玩家VIP等级，3-活动期间消费X钻，4-活动期间充值X钻。
        --num：限制的参数。（注意限制条件只限制发起拼单和参与拼单，不限制直接购买）
        --limit：限购数量。index：排序。r：奖励。needNum：需要拼单的人数。
        --price1：直接购买价格。price2：拼单价格。
        if data.rewardTb and data.rewardTb.shopList then 
            self.shopList = data.rewardTb.shopList
        end
        
        if data.startLimit then ---同时可发起拼单数量限制
            self.startLimit = data.startLimit
        end

        if data.startCost then ---发起需要花费钻石
            self.startCost = data.startCost
        end

        if data.partCost then ---参与拼单需要花费钻石
            self.partCost = data.partCost
        end

        if data.lastTime then ---拼单有效时间
            self.lastTime = data.lastTime
        end

        ---发起&参与拼单花费的钻石是否随着一次性购买的次数增加而增加
        --（1-增加（消耗购买次数*10或5），0-不增加）
        if data.isUp then 
            self.isUp = data.isUp
        end

        ------------------------------------------
        if data.t then
            self.t = data.t
        end
        
        -- 当前可购买数量
        if data.ob then
            self.ob = data.ob
        end

        -- 拼单数据
        if data.list then
            self.list = data.list
        end
        if(self.list==nil)then self.list = {} end 

        -- 最大页数
        if data.bigpage then
            self.bigpage = data.bigpage
        end
        if(self.bigpage==nil)then self.bigpage = 1 end 

        -- 我发起的
        if data.fqnum then
            self.fqnum = data.fqnum
        end
        if(self.fqnum==nil)then self.fqnum = 0 end 

        -- 我参与的
        if data.cynum then
            self.cynum = data.cynum
        end
        if(self.cynum==nil)then self.cynum = 0 end 

        -- 已发起的拼单数量
        if data.cdt and data.cdt.sl then
            self.sl = data.cdt.sl
        end

        -- 发起的拼单
        if data.cdt and data.cdt.uidkey then
            self.uidkey = data.cdt.uidkey
        end

        -- 参与的拼单
        if data.cdt and data.cdt.uidkeys then
            self.uidkeys = data.cdt.uidkeys
        end

        -- 发起的已购买的订单
        if data.cdt and data.cdt.mykeys then
            self.mykeys = data.cdt.mykeys
        end

        -- 参与的已购买的订单
        if data.cdt and data.cdt.bykeys then
            self.bykeys = data.cdt.bykeys
        end
    end
end

function acPddVo:resetData()
    self.v = 0
end
