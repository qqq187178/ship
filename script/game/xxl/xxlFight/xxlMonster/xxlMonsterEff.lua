xxlMonsterEff={}

function xxlMonsterEff:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.effLayer=nil
    return nc
end

function xxlMonsterEff:setEffLayer(layer)
	self.effLayer=layer
end

function xxlMonsterEff:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlMonsterEff:dispose( ... )
    self.instance=nil
    self=nil
end