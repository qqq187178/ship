acCollectBox = {}

function acCollectBox:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCollectBox:init(bkg,pos,layerNum)
    self.pos=pos
	local boxSp=CCSprite:createWithSpriteFrameName("acCollect_box.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(pos)
    bkg:addChild(boxSp)
    self.boxSp=boxSp
    self.layerNum=layerNum
end

function acCollectBox:addFuDongEff()
	self:removeFuDongEff()
	local randomTime=math.random(15,20)*0.1
    local randomTime2=math.random(15,20)*0.1
    local up=CCMoveBy:create(randomTime,CCPointMake(0,10))
    local down=CCMoveBy:create(randomTime2,CCPointMake(0,-10))
    local seq=CCSequence:createWithTwoActions(up,down)
    self.boxSp:runAction(CCRepeatForever:create(seq))
end

function acCollectBox:removeFuDongEff()
	self.boxSp:stopAllActions()
	self.boxSp:setPosition(self.pos)
end

function acCollectBox:setPosition(pos)
	self.boxSp:setPosition(pos)
end

function acCollectBox:showAward(reward,callFun10)
	local baoTime=0.06
   self.baoZhaEff=CCSprite:createWithSpriteFrameName("acCollect_eff1.png")
   local dustArr=CCArray:create()
   for kk=1,16 do
        local nameStr="acCollect_eff"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        dustArr:addObject(frame)
   end
	local animation=CCAnimation:createWithSpriteFrames(dustArr)
	animation:setDelayPerUnit(baoTime)
	local animate=CCAnimate:create(animation)
	local acArr2=CCArray:create()
	acArr2:addObject(animate)
	local seq2=CCSequence:create(acArr2)
	self.baoZhaEff:runAction(seq2)
	self.baoZhaEff:setAnchorPoint(ccp(0.5,0.5))
	self.baoZhaEff:setPosition(ccp(self.boxSp:getContentSize().width*0.5,self.boxSp:getContentSize().height*0.5))
	self.boxSp:addChild(self.baoZhaEff,12)

	self:showAward2(reward)

    local tempSp = tolua.cast(self.boxSp:getChildByTag(111),"CCSprite")
    tempSp:setVisible(false)
	local function callFun()
        tempSp:setVisible(true)
        
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
		lightSp:setPosition(ccp(tempSp:getPositionX(),tempSp:getPositionY()))
		self.boxSp:addChild(lightSp,4)
		lightSp:setTag(222)
		lightSp:setScale(0.6)
		local rotateBy = CCRotateBy:create(4,360)
        lightSp:runAction(CCRepeatForever:create(rotateBy))
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local function callFun2()
    	if callFun10 then
    		callFun10()
    	end
    end
    local acCallFunc2 = CCCallFunc:create(callFun2)
    local acDelay = CCDelayTime:create(baoTime*16)
    local acDelay2 = CCDelayTime:create(0.5)
	local ccScaleTo = CCScaleTo:create(0.2,self.iconScale*2)
    local ccScaleTo1 = CCScaleTo:create(0.2,self.iconScale)
    local acArr=CCArray:create()
    acArr:addObject(acDelay)
    acArr:addObject(acCallFunc)
    acArr:addObject(ccScaleTo)
    acArr:addObject(ccScaleTo1)
    acArr:addObject(acDelay2)
    acArr:addObject(acCallFunc2)
    local seq=CCSequence:create(acArr)
    tempSp:runAction(seq)
end

function acCollectBox:showAward2(reward)
	self:removeFuDongEff()
	local tempSp = tolua.cast(self.boxSp:getChildByTag(111),"CCSprite")
	if tempSp==nil then
		local award=FormatItem(reward)[1]
		local icon=G_getItemIcon(award,100,true,self.layerNum)
	    icon:setAnchorPoint(ccp(0.5,0.5))
	    icon:setPosition(ccp(self.boxSp:getContentSize().width*0.5,self.boxSp:getContentSize().height*0.5))
	    icon:setTag(111)
	    icon:setTouchPriority(-(self.layerNum-1)*20-2)
	    self.iconScale=60/icon:getContentSize().width
	    icon:setScale(self.iconScale)
	    self.boxSp:addChild(icon,5)
	    local numLb=GetTTFLabel("x"..FormatNumber(award.num),20/self.iconScale)
	    numLb:setAnchorPoint(ccp(1,0))
	    numLb:setTag(88)
	    numLb:setPosition(icon:getContentSize().width-5,5)
	    icon:addChild(numLb)
	end
end

function acCollectBox:clean()
	local tempSp = tolua.cast(self.boxSp:getChildByTag(111),"CCSprite")
	if tempSp then
		tempSp:stopAllActions()
		tempSp:removeFromParentAndCleanup(true)
		tempSp=nil
	end
	local tempSp2 = tolua.cast(self.boxSp:getChildByTag(222),"CCSprite")
	if tempSp2 then
		tempSp2:stopAllActions()
		tempSp2:removeFromParentAndCleanup(true)
		tempSp2=nil
	end
	if self.baoZhaEff then
		self.baoZhaEff:removeFromParentAndCleanup(true)
		self.baoZhaEff=nil
	end
	self:addFuDongEff()
end

