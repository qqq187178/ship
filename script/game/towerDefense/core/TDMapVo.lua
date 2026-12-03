TDMapVo = {}

function TDMapVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function TDMapVo:init()
	-- load map data
end
