sioDropVo={}
function sioDropVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function sioDropVo:initData(x, y, item, scale)
    self.x=x
    self.y=y
    self.item=item
    local dropLayer=sioFightVoApi:getDropLayer()
    self.icon=G_addSp(dropLayer, ccp(x, y), item.pic, {anchorCcp = ccp(0.5, 0.5), scale=scale or 1})

    -- if item.type=="zjdmx" and item.key=="n2" then
    --     G_addOneEff(self.icon, G_getC(self.icon), 10, "zjdmx_fight_waterBoss", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, scale=0.15})
    -- end
    sioDropVoApi:addDropList(self)
    self.speed=0 --飞向玩家的速度
end

function sioDropVo:setPosition(x, y)
    self.x=x
    self.y=y
    self.icon:setPosition(x, y)
end

-- 销毁
function sioDropVo:dispose()
    if self.icon then
        self.icon:removeFromParentAndCleanup(true)
        self.icon=nil
    end
end