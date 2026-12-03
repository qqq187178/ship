tankWarehouseScene=
{
	bgLayer=nil,
	clayer=nil,
	sceneSp=nil,
	touchArr={},
	multTouch=false,
	firstOldPos,
	secondOldPos,
	startPos=ccp(0,0),
	topPos=ccp(0,0),
	minScale=0.8,
	maxScale=1.3,
	isMoving=false,
	isZooming=false,
	autoMoveAddPos,
	zoomMidPosForWorld,
	zoomMidPosForSceneSp,
	touchEnable=true,
	isMoved=false, 
	
	closeBtn=nil,
	beforeHideIsShow=false, 
	isShowed=false,
	lastTouchDownPoint=ccp(0,0),
	touchEnabledSp=nil,
	tanksSpTab={}
}

function tankWarehouseScene:show()
	self.bgLayer=CCLayer:create()
	self.clayer=CCLayer:create()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	self.sceneSp=CCSprite:create("scene/warehouseScene.jpg")
	self.sceneSp:setAnchorPoint(ccp(0,0))
	self.sceneSp:setPosition(ccp(0,0))
	local sceneSingleSize=self.sceneSp:getContentSize()
	for i=2,12 do
		local sceneSpTmp=CCSprite:create("scene/warehouseScene.jpg")
		sceneSpTmp:setAnchorPoint(ccp(0,0))
		sceneSpTmp:setPosition(ccp((i-1)%3*sceneSingleSize.width,math.floor((i-1)/3)*sceneSingleSize.height))
		self.sceneSp:addChild(sceneSpTmp)
	end
	self.clayer:addChild(self.sceneSp,1)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	self.clayer:setContentSize(CCSizeMake(sceneSingleSize.width*3,sceneSingleSize.height*4))
	self.clayer:setPosition(self.startPos)
	self.bgLayer:addChild(self.clayer,3)
	
	self.clayer:setTouchEnabled(true)
	local function tmpHandler(...)
		return self:touchEvent(...)
	end

	self.clayer:registerScriptTouchHandler(tmpHandler,false,-52,true)
	self.clayer:setTouchPriority(-52)
	
	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	closeBtnItem:registerScriptTapHandler(close)

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-54)
	self.closeBtn:setPosition(ccp(G_VisibleSize.width-closeBtnItem:getContentSize().width,G_VisibleSize.height-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn,4)

	sceneGame:addChild(self.bgLayer,3)
	self.bgLayer:setTouchPriority(-51)
	
	local function touch()
	end
	self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
	self.touchEnabledSp:setAnchorPoint(ccp(0,0))
	self.touchEnabledSp:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width*3,self.sceneSp:getContentSize().height*4))
	self.touchEnabledSp:setPosition(self.startPos)
	self.touchEnabledSp:setIsSallow(true)
	self.touchEnabledSp:setTouchPriority(-50)
	self.bgLayer:addChild(self.touchEnabledSp,3)
	self.touchEnabledSp:setOpacity(0)

	self.isShowed=true
	self:initTanks()
end

function tankWarehouseScene:touchEvent(fn,x,y,touch)
	if fn=="began" then
		if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
			return 0
		end
		self.isMoved=false
		self.touchArr[touch]=touch
		local touchIndex=0
		for k,v in pairs(self.touchArr) do
			local temTouch= tolua.cast(v,"CCTouch")
			if self and temTouch then
				if touchIndex==0 then
					self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
				else
					self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
				end
			end
			touchIndex=touchIndex+1
		end
		if touchIndex==1 then
			self.secondOldPos=nil
			self.lastTouchDownPoint=self.firstOldPos
		end
		if SizeOfTable(self.touchArr)>1 then
			self.multTouch=true
		else
			self.multTouch=false
		end
		return 1
	elseif fn=="moved" then
		if self.touchEnable==false then
			do return end
		end
		self.isMoved=true
		if self.multTouch==true then --双点触摸

		else --单点触摸
			local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
			local moveDisPos=ccpSub(curPos,self.firstOldPos)
			local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
			if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
				self.isMoved=false
				do return end
			end
			self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
			local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
			self.clayer:setPosition(tmpPos)
			self:checkBound()
			self.firstOldPos=curPos
			self.isMoving=true
		end
	elseif fn=="ended" then
		if self.touchEnable==false then
			do
				return
			end
		end
		self.isMoved=false
		if self.touchArr[touch]~=nil then
			self.touchArr[touch]=nil
			local touchIndex=0
			for k,v in pairs(self.touchArr) do
				if touchIndex==0 then
					self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
				else
					self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
				end
				touchIndex=touchIndex+1
			end
			if touchIndex==1 then
				self.secondOldPos=nil
			end
			if SizeOfTable(self.touchArr)>1 then
				self.multTouch=true
			else
				self.multTouch=false
			end
		end
		if self.isMoving==true then
			self.isMoving=false
			local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
			tmpToPos=self:checkBound(tmpToPos)

			local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
			local cceaseOut=CCEaseOut:create(ccmoveTo,3)
			self.clayer:runAction(cceaseOut)
		end
	else
		self.touchArr=nil
		self.touchArr={}
	end
end

function tankWarehouseScene:checkBound(pos)
	local tmpPos
	if pos==nil then
		tmpPos= ccp(self.clayer:getPosition())
	else
		tmpPos=pos
	end
	if tmpPos.x>0 then
		tmpPos.x=0
	elseif tmpPos.x<(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3) then
		tmpPos.x=G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3
	end
	if tmpPos.y>=0 then
		tmpPos.y=0
	elseif tmpPos.y<(G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4) then
		tmpPos.y=G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4
	end
	if pos==nil then
		self.clayer:setPosition(tmpPos)
	else
		return tmpPos
	end
end

function tankWarehouseScene:focusOn()
	self.clayer:setPosition(ccp(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3,G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4))
	self:checkBound()
	self.clayer:setPosition(ccp(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3,G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4))
end

function tankWarehouseScene:initTanks()
	if(self.bgLayer==nil)then
		do return end
	end
	if self.tanksSpTab==nil then
		self.tanksSpTab={}
	end
	local tanksTb = tankVoApi:getAllTanksInWarehouse()
	local newTanks={}
	for k,v in pairs(tanksTb) do
		if self.tanksSpTab[k]~=nil then
			local numLb=tolua.cast(self.tanksSpTab[k]:getChildByTag(3),"CCLabelTTF")
			local lbSpBg4=tolua.cast(self.tanksSpTab[k]:getChildByTag(4),"LuaCCScale9Sprite")
			if numLb~=nil then
				numLb:setString(v[1])
				lbSpBg4:setContentSize(CCSizeMake(numLb:getContentSize().width+12,numLb:getContentSize().height+6))
			end
		else
			newTanks[k]=v
		end
	end

	for k,v in pairs(self.tanksSpTab) do
		if tanksTb[k]==nil or tanksTb[k][1]==0 then
			v:removeFromParentAndCleanup(true)
			self.tanksSpTab[k]=nil
		end
	end

	for k,v in pairs(newTanks) do
		if v[1]~=0 then
			local strtank="t"..GetTankOrderByTankId(k).."_3.png"
			local strtank1="t"..GetTankOrderByTankId(k).."_1_1.png"
			if tolua.cast(self.clayer:getChildByTag(k),"CCNode")==nil then
				local function pbUIhandler()
					if self.isMoved==true or self.touchEnable==false then
						do
							return
						end
					end
					require "luascript/script/componet/tankInfoDialog"
                    tankInfoDialog:create(sceneGame,k,5)
				end
                print("strtank====",strtank)
				local tankSp =LuaCCSprite:createWithSpriteFrameName(strtank,pbUIhandler)
				tankSp:setTag(k)
				tankSp:setAnchorPoint(ccp(0.5,0.5));
				tankSp:setPosition(tonumber(tankCfg[k].homex),tonumber(tankCfg[k].homey));
				self.sceneSp:addChild(tankSp,base:getBuildingOrderIDByBid(tonumber(tankCfg[k].homey)))
				tankSp:setTouchPriority(-52)
				tankSp:setIsSallow(true)
				self.tanksSpTab[k]=tankSp

				--if GetTankOrderByTankId(k)<=15 and GetTankOrderByTankId(k)~=33 then
				local tankSp1=CCSprite:createWithSpriteFrameName(strtank1);
				if tankSp1~=nil then
					tankSp1:setPosition(getCenterPoint(tankSp))
					tankSp:addChild(tankSp1)
				end
				--end
					
				local numLb= GetTTFLabel(v[1],24);
				numLb:setAnchorPoint(ccp(0.5,0.5))
				numLb:setTag(3)
				numLb:setPosition(tankSp:getContentSize().width/2,tankSp:getContentSize().height+3)
				tankSp:addChild(numLb,3)
				
				local capInSet = CCRect(5, 5, 1, 1);
				local function touchClick()
				
				end
				local lbSpBg4 =LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",capInSet,touchClick)
				lbSpBg4:setContentSize(CCSizeMake(numLb:getContentSize().width+12,numLb:getContentSize().height+6))
				lbSpBg4:setPosition(ccp(tankSp:getContentSize().width/2,tankSp:getContentSize().height+3))
				tankSp:addChild(lbSpBg4,2)
				lbSpBg4:setTouchPriority(0)
				lbSpBg4:setTag(4)
			end
		end
	end
end

function tankWarehouseScene:setShow()
	base:setWait()
	if self.bgLayer==nil then
		self:show()
	else
		self:initTanks()
		self.bgLayer:setPositionX(0)
	end
	if self.touchEnabledSp then
		self.touchEnabledSp:setPosition(self.startPos)
	end
	self:focusOn()
	self.touchEnable=true
	self.isMoved=false 
	self.bgLayer:setVisible(false)
	self.isShowed=true
	local fadeIn=CCFadeOutDownTiles:create(0.5,CCSizeMake(16,12))
	local back=fadeIn:reverse()

	local function callBack()
		self.bgLayer:setVisible(true)
	end
	local callFunc=CCCallFunc:create(callBack)
	local carray=CCArray:create()
	carray:addObject(callFunc)
	local spawn=CCSpawn:create(carray)

	local function hideUIHandler()
		self.bgLayer:stopAllActions()
		if portScene.clayer~=nil then
			if sceneController.curIndex==0 then
				portScene:setHide()
			elseif sceneController.curIndex==1 then
				mainLandScene:setHide()
			elseif sceneController.curIndex==2 then
				worldScene:setHide()
			end
			mainUI:setHide()
		end
		base:cancleWait()
		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep==1)then
			otherGuideMgr:toNextStep()
		end
	end
	local hideUIFunc=CCCallFunc:create(hideUIHandler)
	local seq=CCSequence:createWithTwoActions(spawn,hideUIFunc)
	self.bgLayer:runAction(seq)
end

function tankWarehouseScene:setHide(hasAnim)
	self.isShowed=false
	if self.touchEnabledSp then
		self.touchEnabledSp:setPosition(ccp(0,10000))
	end
	if self.bgLayer~=nil then
		self.touchEnabledSp:setVisible(false)
		base:setWait()
		if self.touchEnable==false then
			self.beforeHideIsShow=false
		else
			self.beforeHideIsShow=true
		end
		self.touchEnable=false
		
		if hasAnim==false then
			self.bgLayer:setVisible(false)
			self.bgLayer:setPositionX(999333)
			base:cancleWait()
			base:cancleNetWait()
		else
			self.bgLayer:stopAllActions()
			self.bgLayer:setVisible(false)
			self.bgLayer:setPositionX(999333)
			base:cancleWait()
			if base.allShowedCommonDialog==0 then
				if portScene.clayer~=nil then
					if sceneController.curIndex==0 then
						portScene:setShow()
					elseif sceneController.curIndex==1 then
						mainLandScene:setShow()
					elseif sceneController.curIndex==2 then
						worldScene:setShow()
					end
					mainUI:setShow()
				end
			end
		end
	end
end

function tankWarehouseScene:close()
	self:setHide()
end

function tankWarehouseScene:realClose()
	self:setHide()
end

function tankWarehouseScene:dispose()
	if self.touchEnabledSp then
		self.touchEnabledSp:removeFromParentAndCleanup(true)
		self.touchEnabledSp=nil
	end
	self.bgLayer=nil
	self.clayer=nil
	self.sceneSp=nil
	self.touchArr={}
	self.multTouch=false
	self.firstOldPos=nil
	self.secondOldPos=nil
	self.startPos=ccp(0,0)
	self.topPos=ccp(0,0)
	self.minScale=0.8
	self.maxScale=1.3
	self.isMoving=false
	self.isZooming=false
	self.autoMoveAddPos=nil
	self.zoomMidPosForWorld=nil
	self.zoomMidPosForSceneSp=nil
	self.touchEnable=true
	self.isMoved=false
	self.closeBtn=nil
	self.pointerSp=nil
	self.beforeHideIsShow=false
	self.tanksSpTab={}
end
