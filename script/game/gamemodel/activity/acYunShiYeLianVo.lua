acYunShiYeLianVo=activityVo:new()

function acYunShiYeLianVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acYunShiYeLianVo:updateSpecialData(data)
    if data then
    	if data.t then
	      self.lastTime=data.t
	    end
    	if data.cost then
    		self.Cost1=data.cost
    	end
    	if data.cost10 then
    		self.Cost2=data.cost10
    	end
        if data.flick then
            self.flick = data.flick
        end
        if data.showList then
            self.showList=data.showList
        end
        if data.f then
            self.free=data.f
        end
        if data.changedTask then
            self.task = data.changedTask
        end
        if data.tr then
            self.tr = data.tr
        end
        if data.rlog then
            self.rlog = data.rlog
        end

        if data.flickReward then -- 大奖，需要加闪框(对应奖池的index)
            self.flickReward=data.flickReward
        end
    end
end