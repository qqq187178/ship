acAnniversaryVo=activityVo:new()
function acAnniversaryVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAnniversaryVo:updateSpecialData(data)
    if data~=nil then
        --兑换列表
        if data.exchange then
            self.exchange=data.exchange
        end
        --集字兑换次数
        if data.tbuy then
            self.tbuy=data.tbuy
        end
        --tab2奖励列表
        if data.career then
            self.career=data.career
        end
        --充值数量
        if data.cnum then
            self.cnum=data.cnum
        end
        --充值奖励状态 0未达到 1可以领取 2已经领取
        if data.cprz then
            self.cprz=data.cprz
        end
        --充值奖励列表
        if data.costMoney then
            self.costMoney=data.costMoney
        end
        --tab2领奖标题
        if data.carinfo then
            self.carinfo=data.carinfo
        end
        --tab2奖励领取状态
        if data.carprz then
            self.carprz=data.carprz
        end
    end
end