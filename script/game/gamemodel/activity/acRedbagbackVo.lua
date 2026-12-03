acRedbagbackVo=activityVo:new()

function acRedbagbackVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.gem=0
	return nc
end

function acRedbagbackVo:updateSpecialData(data)
    if data~=nil then
        if data.rewardTb then
            self.list1=data.rewardTb.redbag[1]
            self.list2=data.rewardTb.redbag[2]
        end
        if data.preGems then
        	self.preGems=data.preGems
        end
        if data.gem then 
        	self.gem=data.gem
        end
        if data.gem1 then 
        	self.gem1=data.gem1
        end
        if data.gem2 then 
        	self.gem2=data.gem2
        end
    end
end
