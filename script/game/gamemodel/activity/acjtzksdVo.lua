acjtzksdVo = activityVo:new()

function acjtzksdVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acjtzksdVo:updateSpecialData(data)
    if data.cfg then
        self.cfg = data.cfg
    end
	if data.legion then
        self.legion=data.legion
    end
    if data.bnum1 then
        self.bnum1=data.bnum1
    end
    if data.bnum2 then
        self.bnum2=data.bnum2
    end
    if data.discount then
        self.discount=data.discount
    end
    if data.rebate then
        self.rebate=data.rebate
    end
    if data.shopRecharge then
        self.shopRecharge=data.shopRecharge
    end
    if data.rewardTb then
        self.giftList=data.rewardTb.giftList
        self.shopList1=data.rewardTb.shopList1
        self.shopList2=data.rewardTb.shopList2
    end
    if data.task then
        self.task=data.task
    end
    if data.giftList then
        self.giftList=data.giftList
    end

    if data.rlimit then
        self.rlimit=data.rlimit
    end
    if data.rGetLimit then
        self.rGetLimit=data.rGetLimit
    end

end