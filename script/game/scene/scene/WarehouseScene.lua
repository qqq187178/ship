tankWarehouseScene=
{
	bgLayer=nil,
	clayer=nil,
	layerNum = nil,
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
	tanksSpTab={},
    classTb=nil,

    plistTb = {}, -- 舰队皮肤加载plist
    fleetSpInitTime = nil, -- 初始化船的时间戳

	-- dockRefitBuildSp = nil, -- 船坞改装厂建筑
}

function tankWarehouseScene:show()
	self.layerNum = 3
	self.bgLayer=CCLayer:create()
	self.clayer=CCLayer:create()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	self.sceneSp=CCSprite:create("scene/warehouseScene.jpg")
	self.sceneSp:setAnchorPoint(ccp(0,0))
	self.sceneSp:setPosition(ccp(0,0))
	local sceneSingleSize=self.sceneSp:getContentSize()
	for i=2,16 do
		local sceneSpTmp=CCSprite:create("scene/warehouseScene.jpg")
		sceneSpTmp:setAnchorPoint(ccp(0,0))
		sceneSpTmp:setPosition(ccp(math.floor((i-1)%4)*sceneSingleSize.width,math.floor((i-1)/4)*sceneSingleSize.height))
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

	self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
	self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
	
	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
	local closeBtnItem = GetButtonItem(btnPic1, btnPic2, btnPic2,close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	closeBtnItem:registerScriptTapHandler(close)

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	self.closeBtn:setPosition(ccp(G_VisibleSize.width-closeBtnItem:getContentSize().width,G_VisibleSize.height-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn,4)
    
	sceneGame:addChild(self.bgLayer,3)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-7)
	
	local function touch()
	end
	self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
	self.touchEnabledSp:setAnchorPoint(ccp(0,0))
	self.touchEnabledSp:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width*3,self.sceneSp:getContentSize().height*4))
	self.touchEnabledSp:setPosition(self.startPos)
	self.touchEnabledSp:setIsSallow(true)
	self.touchEnabledSp:setTouchPriority(0)
	self.bgLayer:addChild(self.touchEnabledSp,3)
	self.touchEnabledSp:setOpacity(0)

	self.isShowed=true
	self:initTanks()
	-- 初始化船坞改装厂
	-- self:initDockRefit()
end
function tankWarehouseScene:updateClassMark()
	local tanksTb = tankVoApi:getAllTanksInWarehouse()
	local maxLv = 0
	for k,v in pairs(tanksTb) do
		if v and v[1] > 0 then
            if homeCfg.tankPosition[k] and homeCfg.tankPosition[k].level then
                local showLv = tonumber(homeCfg.tankPosition[k].level)
                if showLv > maxLv then
               	   maxLv = showLv
               	end
            end
		end
	end
	local classNum = 0
	if maxLv == 7 then
        classNum = 4
    elseif maxLv == 6.5 then
        classNum = 3
    elseif maxLv == 6 then
        classNum = 2
    elseif maxLv == 5.5 then
        classNum = 1
    elseif maxLv == 7.5 then
        classNum = 5    
	elseif maxLv == 8 then
		classNum = 6
	end

	if self.classTb~=nil and type(self.classTb)=="table"  then
		for k,v in pairs(self.classTb) do
            if v then
                v:removeAllChildrenWithCleanup(true)
                v:removeFromParentAndCleanup(true)
                v = nil
            end
		end
	end
	self.classTb = {}

	
	local classPosition = {{162, 1994.5},{161, 1734.5},{161, 1476.5},{161, 1221.5},{162, 969.5},{161, 709.5}}
	local classType = {{"VI",ccc3(255,228,0)},{"VI",ccc3(255,228,0)},{"VII",ccc3(255,44,143)},{"VII",ccc3(255,44,143)},{"VIII",ccc3(1,255,240)},{"VIII",ccc3(1,255,240)}}
	for i=1,classNum do
		local classBg = CCSprite:create("scene/warehouseClass.png")
		classBg:setAnchorPoint(ccp(0.5,0.5))
		classBg:setPosition(ccp(classPosition[i][1],classPosition[i][2]))
		self.sceneSp:addChild(classBg)

		local txtLb = GetTTFLabel(classType[i][1],32)
		txtLb:setAnchorPoint(ccp(0.5,0.5))
		txtLb:setPosition(ccp(classBg:getContentSize().width/2 + 8, classBg:getContentSize().height/2 + 12))
	    classBg:addChild(txtLb)
	    txtLb:setRotationX(5)
	    txtLb:setRotationY(-27)
	    txtLb:setColor(classType[i][2])

	    table.insert(self.classTb, classBg)
	end
	classNum = nil
	classPosition = nil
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
			if self.clayer then
				local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
				self.clayer:setPosition(tmpPos)
			end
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
	elseif tmpPos.x<(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*4) then
		tmpPos.x=G_VisibleSize.width-self.sceneSp:boundingBox().size.width*4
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
	-- self.clayer:setPosition(ccp(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3,G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4))
	-- self:checkBound()
	-- self.clayer:setPosition(ccp(G_VisibleSize.width-self.sceneSp:boundingBox().size.width*3,G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4))
    self.clayer:setPosition(ccp(-50,G_VisibleSize.height-self.sceneSp:boundingBox().size.height*4))
end

-- 舰队需要刷新
function tankWarehouseScene:needRefreshFleet(fleetId)
	if self.tanksSpTab then
		if fleetId~=nil then
			if self.tanksSpTab[fleetId] then
		        self.tanksSpTab[fleetId]:stopAllActions()
		        self.tanksSpTab[fleetId]:removeFromParentAndCleanup(true)
		        self.tanksSpTab[fleetId] = nil
		    end
	    else
	    	for k,v in pairs(self.tanksSpTab) do
	    		v:removeFromParentAndCleanup(true)
	    		v = nil
	    		self.tanksSpTab[k] = nil
	    	end
	    end
    end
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
			local strtank,showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(3,"a"..k)
            if showSkinFlag==true then
                self.plistTb["a"..k] = boatSkinVoApi:loadInfoSkinPlist("a"..k)
            end
			-- local strtank1="t"..GetTankOrderByTankId(k).."_1_1.png"
			if tolua.cast(self.clayer:getChildByTag(k),"CCNode")==nil then
				local function tmpFunc()
                end
				local function pbUIhandler()
					if self.isMoved==true or self.touchEnable==false then
						do
							return
						end
					end
					if G_checkClickEnable()==false then
	                    do
	                        return
	                    end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
					require "luascript/script/componet/tankInfoDialog"
                    tankInfoDialog:create(sceneGame,k,self.layerNum + 1)
				end
                print("strtank====",strtank)
				local tankSp =LuaCCSprite:createWithSpriteFrameName(strtank,tmpFunc)
				tankSp:setTag(k)
				tankSp:setAnchorPoint(ccp(0.5,0.5));
				-- tankSp:setPosition(tonumber(tankCfg[k].homex),tonumber(tankCfg[k].homey));
				tankSp:setPosition(tonumber(homeCfg.tankPosition[k].homex),tonumber(homeCfg.tankPosition[k].homey));
				self.sceneSp:addChild(tankSp,base:getBuildingOrderIDByBid(tonumber(tankCfg[k].homey)))
				tankSp:setTouchPriority(0)
				tankSp:setIsSallow(true)
				self.tanksSpTab[k]=tankSp
				tankSp:setScale(0.6)
				if k == 10028 or k == 10038 then
					tankSp:setScale(0.58)
				elseif k == 10008 or k == 10018 then
					tankSp:setScale(0.59)
				end
	            local plist = boatSkinVoApi:addSkinEffect("a"..k,3,tankSp)
	            if self.effectPlist == nil then
	            	self.effectPlist = {}
	            end
	            table.insert(self.effectPlist,plist)

				for i=0,4 do
                    local tankClickSp = LuaCCSprite:createWithSpriteFrameName("Opacity.png",pbUIhandler)
                    tankClickSp:setAnchorPoint(ccp(0.5,0.5))
                    tankClickSp:setPosition(getCenterPoint(tankSp))
                    tankClickSp:setScale(2.2)
                    tankClickSp:setTouchPriority(-(self.layerNum-1)*20-5)
                    tankClickSp:setOpacity(0)
                    tankClickSp:setVisible(false)
                    tankClickSp:setIsSallow(false)
                    local posx,posy = tankSp:getPosition()
                    tankClickSp:setPosition(posx-70+i*35,posy-40+i*18)
                    if k == 10006 then
                       tankClickSp:setPosition(posx-65+i*35,posy-55+i*18)
                    end
                    self.sceneSp:addChild(tankClickSp)
                end
					
				local numLb= GetTTFLabel(v[1],24);
				numLb:setAnchorPoint(ccp(0.5,0.5))
				numLb:setTag(3)
				numLb:setPosition(tankSp:getContentSize().width/2,tankSp:getContentSize().height/2)
				tankSp:addChild(numLb,3)
				local posCfg = homeCfg.tankPosition[k]
				if posCfg and posCfg.level then
					local lbColor
	                local tLevel = tonumber(posCfg.level)
	                if tLevel == 5.5 then
	                    lbColor = ccc3(202,180,2)
	                elseif tLevel == 6 then
	                    lbColor = ccc3(202,180,2)
	                elseif tLevel == 6.5 then
	                    lbColor = ccc3(233,76,128)
	                elseif tLevel == 7 then
	                    lbColor = ccc3(233,76,128)
	                elseif tLevel == 7.5 or tLevel == 8 then
	                    lbColor = ccc3(53,195,193)
	                end
	                if lbColor then
	                  numLb:setColor(lbColor)
	                end
	            end
				
				local capInSet = CCRect(5, 5, 1, 1);
				local function touchClick()
				
				end
				local lbSpBg4 =LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",capInSet,touchClick)
				lbSpBg4:setContentSize(CCSizeMake(numLb:getContentSize().width+12,numLb:getContentSize().height+6))
				lbSpBg4:setPosition(ccp(tankSp:getContentSize().width/2,tankSp:getContentSize().height/2))
				tankSp:addChild(lbSpBg4,2)
				lbSpBg4:setTouchPriority(0)
				lbSpBg4:setTag(4)

				local posx,posy = tankSp:getPosition()
                local delay=CCDelayTime:create(math.random() * 5)
                local moveto = CCMoveTo:create(1.0,ccp(posx,posy + 3))
                local moveback = CCMoveTo:create(1.0,ccp(posx,posy))
                local moveArr = CCArray:create()
                moveArr:addObject(delay)
                moveArr:addObject(moveto)
                moveArr:addObject(moveback)
                local moveSeq = CCSequence:create(moveArr)
                tankSp:runAction(CCRepeatForever:create(moveSeq))
                
			end
		end
	end

	self.fleetSpInitTime = base.serverTime
end

-- function tankWarehouseScene:initDockRefit()
-- 	if dockRefitVoApi:checkSwitch() and self.dockRefitBuildSp == nil then

-- 		G_ap("public/dockRefit/dockRefitBuildImage")
-- 		self.dockRefitBuildFlag = true

-- 		local function clickBuild()
-- 			if G_checkClickEnable()==false then
-- 				do return end
-- 			else
-- 				base.setWaitTime=G_getCurDeviceMillTime()
-- 			end
-- 			PlayEffect(audioCfg.mouseClick)
-- 			dockRefitVoApi:showMainDialog(self.layerNum+1)
-- 		end

-- 		self.dockRefitBuildSp = G_addSp(self.sceneSp, ccp(210, 240), "dockRefit_build.png", {isGray=dockRefitVoApi:checkBuildShowLv()==false, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})

-- 		if dockRefitVoApi:checkOpenLv() == true then
-- 			G_addOneEff(self.dockRefitBuildSp, getCenterPoint(self.dockRefitBuildSp), 18, "dockRefit_buildBox", {isblend = false, delay = 0.2, scale = 1, childNum=1})
-- 			G_addOneEff(self.dockRefitBuildSp, getCenterPoint(self.dockRefitBuildSp), 18, "dockRefit_buildHand", {isblend = false, delay = 0.2, scale = 1, childNum=1})
-- 			G_addOneEff(self.dockRefitBuildSp, getCenterPoint(self.dockRefitBuildSp), 18, "dockRefit_buildLeg", {isblend = false, delay = 0.2, scale = 1, childNum=1})
-- 			-- 灯光动画精灵
-- 			for i = 1, 7, 1 do
-- 				local lsp = G_addSp(self.dockRefitBuildSp, getCenterPoint(self.dockRefitBuildSp), "dockRefit_buildLight_"..i..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
-- 				G_setBlendFunc(lsp, GL_SRC_ALPHA, GL_ONE)
-- 				if i == 1 then
-- 					lsp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeOut:create(1.5), CCFadeIn:create(1.5))))
-- 				elseif i == 2 then
-- 					lsp:setOpacity(255*0.67)
-- 					lsp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(0.5,255), CCFadeIn:create(1.5), CCFadeTo:create(1,255*0.67)})))
-- 				elseif i == 3 then
-- 					lsp:setOpacity(0)
-- 					lsp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeIn:create(1.5), CCFadeOut:create(1.5))))
-- 				else
-- 					lsp:setOpacity(0)
-- 					local dt = 0.67*(i-4)
-- 					lsp:runAction(CCRepeatForever:create(G_getActionSequence({
-- 						CCDelayTime:create(dt),
-- 						CCFadeIn:create(0.5),
-- 						CCFadeOut:create(0.5),
-- 						CCDelayTime:create(4-dt-0.5-0.5),
-- 					})))
-- 				end
-- 			end

-- 		end

-- 		local touchSp = G_addSp(self.dockRefitBuildSp, getCenterPoint(self.dockRefitBuildSp), "mainBuild_forSkin_11.png", {layerNum=self.layerNum, touchNum=8, callFun=clickBuild, anchorCcp=ccp(0.5,0.5), childNum=-1})
-- 		touchSp:setVisible(false)

-- 		local nameBg = G_addSp(self.dockRefitBuildSp, ccp(G_getW(self.dockRefitBuildSp)/2-15, G_getH(self.dockRefitBuildSp)/2-80), "building_name_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
-- 		nameBg:setScale(0.7)
-- 		G_addWrapLb(nameBg, getCenterPoint(nameBg), getlocal("dockRefit_title"), G_getLS(24,20), G_getW(nameBg), {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
-- 	end
-- end

function tankWarehouseScene:setShow()
	base:setWait()
	if self.bgLayer==nil then
		self:show()
	else
		if boatSkinVoApi:getLastSyncTime() and self.fleetSpInitTime and self.fleetSpInitTime<boatSkinVoApi:getLastSyncTime() then
			self:needRefreshFleet()
		end
		self:initTanks()
		self.bgLayer:setPositionX(0)
	end
	self:updateClassMark()--显示类标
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
	if self.effectPlist then
		for k,v in pairs(self.effectPlist) do
			if v and v.plist and v.png then
				spriteController:removePlist(v.plist)
			    spriteController:removeTexture(v.png)
			end
		end
      self.effectPlist = nil
    end
	CCTextureCache:sharedTextureCache():removeTextureForKey("scene/warehouseScene.jpg")
	CCTextureCache:sharedTextureCache():removeTextureForKey("scene/warehouseClass.png")

	-- if self.dockRefitBuildFlag == true then
	-- 	G_rp("public/dockRefit/dockRefitBuildImage")
	-- end

	if self.touchEnabledSp then
		self.touchEnabledSp:removeFromParentAndCleanup(true)
		self.touchEnabledSp=nil
	end
	self.bgLayer=nil
	self.clayer=nil
	self.layerNum=nil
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
    self.classTb=nil
    self.fleetSpInitTime = nil
	-- self.dockRefitBuildSp = nil

    if self.plistTb then
        for k,v in pairs(self.plistTb) do
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
            self.plistTb[k] = nil
        end
    end
end
