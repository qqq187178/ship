acOrgiasticdayVo=activityVo:new()
function acOrgiasticdayVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acOrgiasticdayVo:updateSpecialData(data)
    if data~=nil then
        if data.buyShop then
            self.buyShop=data.buyShop
        end
        if data.grabShop then
            self.grabShop=data.grabShop
        end
        if data.timeShow then
            self.timeShow=data.timeShow
        end
        if data.refreshTime then
            self.refreshTime=data.refreshTime
        end
    end
end
