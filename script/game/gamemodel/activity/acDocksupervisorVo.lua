acDocksupervisorVo=activityVo:new()
function acDocksupervisorVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    self.version=1
	return nc
end

function acDocksupervisorVo:updateSpecialData(data)
    if data~=nil then
        if self.version==nil then
            self.version=1
        end
        if data.version then
            self.version = data.version
        end
    	if data.consume then --改装需要的道具
    		self.consume = data.consume
            for k,v in pairs(data.consume) do
                self.tankId = k
            end
    	end
        if data.combinItem then
            self.costTb=data.combinItem.cost
            self.needTb=data.combinItem.buyNum
        end
        if data.cost1 then
            self.cost1=data.cost1
        end
        if data.cost2 then
            self.cost2=data.cost2
        end
        if data.r then
            self.r=data.r
        end
    end

end