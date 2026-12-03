allianceFlagVo={}
function allianceFlagVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function allianceFlagVo:initWithData(sData)
	if sData~=nil then
		self.data = sData
   	end
end

function allianceFlagVo:resetData()
	self.data = nil
end