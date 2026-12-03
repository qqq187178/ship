acPjyzVo=activityVo:new()
function acPjyzVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self


	return nc
end

function acPjyzVo:updateSpecialData(data)
    if data~=nil then
    	if data.cost1 then
    		self.cost1=data.cost1
    	end
    	if data.cost2 then
            self.cost2=data.cost2
        end
        if data.cost3 then
            self.cost3=data.cost3
        end
        if data.taskList then
            self.taskList=data.taskList
        end
        if data.taskDrawNum then
            self.taskDrawNum=data.taskDrawNum
        end
        if data.tk then
            self.tk=data.tk
        end
        if data.jd then
            self.jd=data.jd
        end
        if data.fn then
            self.fn=data.fn
        end
        if data.li then
            self.li=data.li
            if self.li>=5 then
                self.li=0
            end
        end
        if data.nextjd then
            self.nextjd=data.nextjd
        end
        if data.nextfn then
            self.nextfn=data.nextfn
        end
        if data.actone then
            self.actone=data.actone
        end
        if data.actall then
            self.actall=data.actall
        end
        if data.lr then
            self.lightRewardTb=data.lr
        end
        if data.faultRange then
            self.faultRange=data.faultRange
        end
        if data.showList then
            self.showList=data.showList
        end
        if data.times then
            self.times=data.times
        end
        if data.totalRange then
            self.totalRange=data.totalRange
        end
    end
end