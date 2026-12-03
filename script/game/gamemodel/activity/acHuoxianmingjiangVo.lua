acHuoxianmingjiangVo = activityVo:new()

function acHuoxianmingjiangVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.costItem={p={p4814=1,index=1}}
	return nc
end


function acHuoxianmingjiangVo:updateSpecialData(data)
	if data~=nil then
    	if data.cost then
    		self.cost = data.cost
    	end
    	if data.value then
    		self.value = data.value
    	end
    	if data.t then
    		self.lastTime = data.t
    	end 
        if data.mustGetHero then
            self.mustGetHero = data.mustGetHero
        end
        if data.s then 
            self.star = data.s
        end  
        
        if data.version then
            self.version =data.version
        end 	
        if data.costGems then
            self.costGems=data.costGems
        end

        if data.point2 then
            self.point2=data.point2
        end
        if data.e1 then
            self.e1=data.e1
        end
        if data.point1 then
            self.point1=data.point1
        end
        if data.e2 then
            self.e2=data.e2
        end
        if data.e3 then
            self.e3=data.e3
        end
        if data.heroexp then
            self.heroexp=data.heroexp
        end
        if data.props then
            self.props=data.props
        end
    end
end
