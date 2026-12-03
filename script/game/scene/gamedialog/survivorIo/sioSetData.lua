-- 游戏设置
sioSetData={}
function sioSetData:new(parent, mVoList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function sioSetData:init()
    self.a=0 --怪物移动检测间隔（如果每次移动小于5像素就不检测了
    self.b=0 --子弹灵检测碰撞间隔 同上
end
