acHljfVo = activityVo:new()

function acHljfVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.checkTb={}
    self.duiTb={}
    self.task={}
    self.curNumTb={2,2,2}
    return nc
end

function acHljfVo:updateSpecialData(data)
    if data.cost1 then
        self.cost1=data.cost1
    end
    if data.cost2 then
        self.cost2=data.cost2
    end
    if data.costMul then
        self.costMul=data.costMul
    end
    if data.scoreMul then
        self.scoreMul=data.scoreMul--三个数字一致时积分的翻倍数
    end
    if data.rewardTb then
        self.shopList=data.rewardTb.shopList
    end

    --------

    if data.score then
        self.score=data.score--积分
    end

    if data.task then
        self.task=data.task--已经兑换的次数
    end

    if data.lastnum then
        self.curNumTb=data.lastnum
    end

    if data.lknum then
        self.lknum=data.lknum
    end

    if data.se then
        self.se=data.se
    end

end