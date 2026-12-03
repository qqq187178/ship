acWaWaJiVo=activityVo:new()
function acWaWaJiVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self


	return nc
end

function acWaWaJiVo:updateSpecialData(data)
    if data~=nil then
    	if data.cost1 then
    		self.cost1=data.cost1
    	end
    	if data.cost2 then
    		self.cost2=data.cost2
    	end
        if data.showList then
            self.showList=data.showList
        end
        if data.flash then
            self.flickTb=data.flash
        end
        if data.decompose and data.decompose.colorChange then
            self.epScoureTb=data.decompose.sequipList[1].se2
            self.colorScoureTb=data.decompose.colorChange[1]
        end
    end
end