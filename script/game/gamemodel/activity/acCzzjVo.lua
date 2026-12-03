acCzzjVo = activityVo:new()

function acCzzjVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCzzjVo:updateSpecialData(data)
	if data~=nil then
        -- print_r(data,"acCzzjVo")
        local cfg = data._activeCfg or {}
        if cfg.cost1 then -- 单抽花费
            self.cost1 = cfg.cost1
        end

        if cfg.cost2 then -- 多抽花费
            self.cost2 = cfg.cost2
        end

        if cfg.rechargeNum then -- 充值额度
            self.rechargeNum = cfg.rechargeNum 
        end

        if cfg.rewardTb and cfg.rewardTb.shopList then -- 商店
            self.shopList = cfg.rewardTb.shopList
        end

        if cfg.rewardTb and cfg.rewardTb.pool1 then -- 奖池
            self.pool1 = cfg.rewardTb.pool1
        end

        if cfg.rewardTb and cfg.rewardTb.choosePool then -- 奖池
            self.pool2 = cfg.rewardTb.choosePool
        end

        if cfg.rewardTb and cfg.rewardTb.shopList then -- 商店
            self.shopList = cfg.rewardTb.shopList
        end

        if cfg.rewardTb and cfg.rewardTb.numNeed then -- 部件需求数量
            self.numNeed = cfg.rewardTb.numNeed 
        end

        if cfg.rewardTb and cfg.rewardTb.numAdd then -- 每次增加数量
            self.numAdd = cfg.rewardTb.numAdd
        end

        if cfg.firstDiscount then -- 首次大奖折扣
            self.firstDiscount = cfg.firstDiscount 
        end

        if cfg.color then -- 中间颜色
            self.color = cfg.color
        end
        if(self.color==nil)then self.color = 5 end
        ------------------------------------------ 用户数据
        if data.buynum then -- 第二页 购买次数
            self.buynum = data.buynum 
        end

        if data.s then -- 积分
            self.s = data.s 
        end

        if data.gems then -- 钻石数
            self.gems = data.gems 
        end

        if data.wheel then -- 大奖已累计次数
            self.wheel = data.wheel 
        end

        if data.t then -- 
            self.t = data.t 
        end

        if data.cid then -- 选的大奖 choosePool里的下标
            self.cid = data.cid 
        end
    end
end