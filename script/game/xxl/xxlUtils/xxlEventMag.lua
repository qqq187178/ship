xxlScene={}

function acSqhxDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSqhxDialog:init()
    
    self:initScene()
    self:initMonster()
    self:initSolider()
    self:initCell()

    return self.scene
end

function xxlScene:initScene()
    self.scene = CCLayer:create()
end

function acSqhxDialog:initMonster()
    
end

function acSqhxDialog:initSolider()
    
end

function acSqhxDialog:initCell()
    
end


function acSqhxDialog:dispose()
end




