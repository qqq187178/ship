TDBullet = {}

function TDBullet:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.isOver=false --是否结束
    return nc
end

function TDBullet:init(vo)
    self.vo=vo
    self.type=vo.type
    self.attNum=vo.dmg
    self.speed=vo.speed
    local parentSp=TDMapVoApi:getMapMainNode()
    self.bSp=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), "ac_hglx_bullet4.png", {anchorCcp=ccp(0.5,0.5), scale=0.3})
end

function TDBullet:fly(dt)
    if self.vo.mVo==nil then
        self.isOver=true
    end
    if isOver==true then
        return
    end
    local targetX=self.vo.mVo.sx
    local targetY=self.vo.mVo.sy
    local curX=self.vo.sx
    local curY=self.vo.sy
    local moveDis=self.speed*dt
    
    local x1,y1,x2,y2=curX,curY,targetX,targetY
    local r=math.atan2(y2-y1,x2-x1)*180/math.pi
    local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
    local r1=math.sin(math.rad(r))--y弧度
    local r2=math.cos(math.rad(r))--x
    local moveX=curX+moveDis*r2
    local moveY=curY+moveDis*r1

    self.vo:move(self.bSp, moveX, moveY, r)
    if disNum<moveDis then
        moveX=targetX
        moveY=targetY
        self:over()
    end

end

function TDBullet:over()
    self.isOver=true
    if self.vo.msp==nil then
        self:dispose()
        return
    end

    self.vo.msp:beAtt(self.vo.attNum)

    self:dispose()
end

function TDBullet:dispose()
    self.vo=nil
    self.bSp:removeFromParentAndCleanup(true)
    self.bSp=nil
    self=nil
end

