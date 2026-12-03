acBeerfestivalVo=activityVo:new()
function acBeerfestivalVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acBeerfestivalVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg and data.cfg == 3 then
            self.appear = 2
        end
        if data.rn then
            self.drawEdNum=data.rn
        end
        if data.gems then
            self.payTotalNum=data.gems
        end
        if data.cost then
            self.maxNum=data.cost
            self:resetData()
        end
        if data.reward then
            self.payReward=data.reward.dayreward
            self.reward_t1=data.reward.t1
            self.reward_t2=data.reward.t2
            self.reward_big=data.reward.final
            self.fbreward=data.reward.fbreward
        end
        if data.allt1 then 
            self.t1=data.allt1
        end
        if data.allt2 then
            self.t2=data.allt2
        end
        if data.beer then
            self.beer=data.beer
        end
        if data.stages then
            self.stages=data.stages
        end
        if data.t1 then
            self.myT1=data.t1
        end
        if data.t2 then
            self.myT2=data.t2
        end
        if data.f then
            self.bigIsDraw=data.f
        end
    end
end

function acBeerfestivalVo:resetData()
    self.drawEdNum=self.drawEdNum or 0
    self.payTotalNum=self.payTotalNum or 0
    self.canDrawNum=math.floor(self.payTotalNum/self.maxNum)-self.drawEdNum
    self.payCurNum=self.payTotalNum%self.maxNum
end