acSirenDialog=commonDialog:new()

function acSirenDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acSirenDialog:doUserHandler()
end

function acSirenDialog:updateUI()
    
end

function acSirenDialog:dispose()
    
end
