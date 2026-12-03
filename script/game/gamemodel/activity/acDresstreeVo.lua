acDresstreeVo = activityVo:new()

function acDresstreeVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.s1=0
    self.s2=0
    self.s3=0
    self.c1=0
    self.c2=0
    self.c3=0
    self.single=0
    self.gn=0
    self.gem=0
    return nc
end

function acDresstreeVo:updateSpecialData(data)
	if data.dresstree_a1 then
        self.dresstree_a1=data.dresstree_a1----道具1
    end
    if data.dresstree_a2 then
        self.dresstree_a2=data.dresstree_a2
    end
    if data.dresstree_a3 then
        self.dresstree_a3=data.dresstree_a3
    end
    if data.s1 then
        self.s1=data.s1---积分1
    end
    if data.s2 then
        self.s2=data.s2
    end
    if data.s3 then
        self.s3=data.s3
    end
    if data.c1 then
        self.c1=data.c1---道具1使用的个数
    end
    if data.c2 then
        self.c2=data.c2
    end
    if data.c3 then
        self.c3=data.c3
    end
    if data.single then
        self.single=data.single-----单笔充值可领取的次数
    end
    if data.gn then
        self.gn=data.gn----累计充值已领取的奖励次数
    end
    if data.gem then
        self.gem=data.gem---累计充值的钻石
    end
    if data.giftlog then
        self.drawTb=data.giftlog--积分奖励 0未领取 1已领取[1,2,3,4]
    end
    if data.shop then
        self.shopTb=data.shop---商店兑换次数
    end
    if data.rewardTb then
        self.candyGet=data.rewardTb.candyGet--三种道具
        self.giftTb=data.rewardTb.gift--积分奖励[1,2,3,4]
        self.recharge1=data.rewardTb.recharge1--单次充值达到X钻时奖励
        self.recharge2=data.rewardTb.recharge2--累计充值达到X钻时奖励（循环）
        self.poolTb=data.rewardTb.pool--兑换奖池
        self.shopList=data.rewardTb.shopList--商店
        self.fbreward=data.rewardTb.fbreward
    end
    if data.rechargeNum then
        self.rechargeNumTb=data.rechargeNum--充值额度
    end
    if data.supportNeed then
        self.supportNeed=data.supportNeed----积分需求
    end
end