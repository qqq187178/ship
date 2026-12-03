-- 战机革新第二个页签
planeZjgxTab2={}

function planeZjgxTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function planeZjgxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function planeZjgxTab2:initTableView()

end

function planeZjgxTab2:dispose()
    
end