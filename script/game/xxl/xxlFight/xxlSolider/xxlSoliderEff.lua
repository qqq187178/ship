xxlSoliderEff={}

function xxlSoliderEff:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.effLayer=nil
    return nc
end

function xxlSoliderEff:setEffLayer(layer)
	self.effLayer=layer
end

function xxlSoliderEff:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlSoliderEff:fsEff(attVo, defVo, isMonster, callBack)
    local stPosTb=ccp(attVo.tCenterP.x+(isMonster and 0 or 20), attVo.tCenterP.y+(isMonster and 80 or -120))
    local endPosTb=ccp(defVo.tCenterP.x, defVo.tCenterP.y)
    local x1=stPosTb.x
    local y1=stPosTb.y
    local x2=endPosTb.x
    local y2=endPosTb.y
    local lenNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
    local zdSp=G_addOneEff(self.effLayer, stPosTb, 20, "xxl_zd_", {anchorCcp=ccp(0.5,1), delay=0.03, childNum=20})
    zdSp:setScaleY(lenNum/XXL_getH(zdSp))
    local rotation=self:getShellRotation(stPosTb, endPosTb)
    if isMonster then
        zdSp:setRotation(-1*rotation+90)
    else
        zdSp:setRotation(rotation+90)
    end

    local function callFun( ... )
        if zdSp then
            zdSp:stopAllActions()
            zdSp:removeFromParentAndCleanup(true)
            zdSp=nil
        end
        if callBack then
            callBack()
        end
    end
    local acArr=CCArray:create()
    local delayTime = CCDelayTime:create(0.03*15)
    local callFunc=CCCallFunc:create(callFun)
    acArr:addObject(delayTime)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    zdSp:runAction(seq)
    

    -- beShellSp:setScale(0.5)
    -- particleS= CCParticleSystemQuad:create("boatImage/Wave.plist")
    -- particleS:setScale(1)
    -- particleS:setPositionType(kCCPositionTypeFree)
    -- particleS:setAnchorPoint(ccp(0,0.5))
end

function xxlSoliderEff:getShellRotation(startPos,endPos)
  local rotation
  if self.area==1 then
       local radians = math.atan2(math.abs(endPos.y-startPos.y),(math.abs(endPos.x-startPos.x)))
       local angle = radians * (180/3.1415)
       if startPos.x <endPos.x then
            rotation=(180-angle)
       else
            rotation=(angle)
       end
   else
      local radians = math.atan2(math.abs(endPos.y-startPos.y),(math.abs(endPos.x-startPos.x)))
        local angle = radians * (180/3.1415)
        if startPos.x >endPos.x then
          rotation=((-angle))
        else
          rotation=(-(180-angle))
        end
   end
   return -1*rotation
end

function xxlSoliderEff:dispose( ... )
    self.instance=nil
    self=nil
end