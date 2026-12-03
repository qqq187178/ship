acQflx2018Vo=activityVo:new()
function acQflx2018Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acQflx2018Vo:updateSpecialData(data)
    if data~=nil then
        if data.maxVate then
            self.maxVate = data.maxVate
        end
    	if data.cost then
    		self.cost = data.cost
    	end
    	if data.cost10 then  -- 10连抽
    		self.cost10 = data.cost10
    	end

    	if data.reward then
    		self.reward = data.reward
    	end
    	if data.v then
    		self.free= data.v
    	end
        if data.rb then
            self.rb= data.rb
        end
        if self.cfg==nil then
            self.cfg=1
        end
        if data.cfg then
            self.cfg=data.cfg
        end
        if data.report then
            self.report=data.report
        end

        if data.baseNum then
            self.baseNum=data.baseNum
        end
        if data.drawNum then
            self.drawNum=data.drawNum
        end
        if data.ln then
            self.ln=data.ln
        end
        if data.bn then
            self.bn=data.bn
        end
        if data.showNum then
            self.showNum=data.showNum
        end
        if data.limintNum then
            self.limintNum=data.limintNum
        end
        if data.unlock then
            self.unlock=data.unlock
        end
        if data.report then
            self.report=data.report
        end

    end

end