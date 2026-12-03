acGermancardVo=activityVo:new()
function acGermancardVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acGermancardVo:updateSpecialData(data)
    if data~=nil then
        if data.gem then 
            self.gem = data.gem
        end
        if data.ot then
            self.ot=data.ot
        end
        if data.lt then
            self.lt=data.lt
        end
        if data.recharge then
            self.recharge=data.recharge
        end
        if data.dayCount then
            self.dayCount=data.dayCount
        end
        if data.backReward then
            self.backReward=data.backReward
        end
    end
end