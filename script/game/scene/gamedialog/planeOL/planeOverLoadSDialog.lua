--战机过载零件小面板
planeOverLoadSDialog=smallDialog:new()

function planeOverLoadSDialog:new(showId,showNum,selectType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.showId=showId--id
	nc.showNum = showNum--num
	nc.selectType = selectType--类型 1 零件 2 装置 3 零件碎片
	nc.dialogWidth=550
	nc.dialogHeight=480
	nc.tipH = nil
	spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")
	return nc
end

function planeOverLoadSDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

	local fontSize = G_getLS(24,20)
    if self.selectType == 1 then
    	self.dialogHeight = self.dialogHeight + 100
    end
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function close()
		self:close()
	end
	local titleStr = ""
	if self.selectType==1 then
	    titleStr = getlocal("plane2_part") 
	elseif self.selectType == 2 then
	    titleStr = getlocal("plane2_device")
	elseif self.selectType == 3 then
		titleStr = getlocal("plane2_partF")
	end

	self.bgLayer=G_getNewDialogBg(self.bgSize,titleStr,fontSize,nil,self.layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

 --    local tipStr
 --    if tipStr then
	--     local tipLb=GetTTFLabelWrap(tipStr,G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	--     tipLb:setAnchorPoint(ccp(0.5,1))
	--     tipLb:setPosition(self.dialogWidth*0.5,120+tipLb:getContentSize().height)
	--     self.bgLayer:addChild(tipLb)
	--     self.tipH = tipLb:getPositionY() + 10
	-- else
		self.tipH = 10
	-- end

	local function clickContentLayer( ... )
		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==114)then
            otherGuideMgr:toNextStep(115)
        end
	end

    self.contentLayer=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),clickContentLayer)
    self.contentLayer:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-self.tipH-50))
    self.bgLayer:addChild(self.contentLayer)
    self.contentLayer:setAnchorPoint(ccp(0.5,0))
    self.contentLayer:setPosition(ccp(self.dialogWidth*0.5,self.tipH))
    self.contentLayer:setTouchPriority(-(layerNum-1)*20-3)

    if self.selectType == 1 then
        local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg1:setAnchorPoint(ccp(0, 0))
        barBg1:setPosition(20, self.tipH+300)
        self.bgLayer:addChild(barBg1)

        local tLb = GetTTFLabelWrap(getlocal("newhero_hero_detail"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg1:getContentSize().height*0.5)
        barBg1:addChild(tLb)

        local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg:setAnchorPoint(ccp(0.5,1))
	    attBg:setPosition(ccp(self.dialogWidth/2,barBg1:getPositionY()))
	    self.bgLayer:addChild(attBg)
	    attBg:setTag(11)

        local barBg2 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg2:setAnchorPoint(ccp(0, 0))
        barBg2:setPosition(20, self.tipH+200)
        self.bgLayer:addChild(barBg2)

        local tLb = GetTTFLabelWrap(getlocal("plane2_device"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg2:getContentSize().height*0.5)
        barBg2:addChild(tLb)
        
        local attBg2=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg2:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg2:setAnchorPoint(ccp(0.5,1))
	    attBg2:setPosition(ccp(self.dialogWidth/2,barBg2:getPositionY()))
	    self.bgLayer:addChild(attBg2)
	    attBg2:setTag(12)
    elseif self.selectType == 2 then
    	local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg1:setAnchorPoint(ccp(0, 0))
        barBg1:setPosition(20, self.tipH+150)
        self.bgLayer:addChild(barBg1)

        local tLb = GetTTFLabelWrap(getlocal("newhero_hero_detail"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg1:getContentSize().height*0.5)
        barBg1:addChild(tLb)

	    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg:setAnchorPoint(ccp(0.5,1))
	    attBg:setPosition(ccp(self.dialogWidth/2,barBg1:getPositionY()))
	    self.bgLayer:addChild(attBg)
	    attBg:setTag(11)
	elseif self.selectType == 3 then
		local tipLb=GetTTFLabelWrap("",G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    tipLb:setAnchorPoint(ccp(0.5,0))
	    tipLb:setPosition(self.dialogWidth*0.5,self.tipH+10)
	    self.bgLayer:addChild(tipLb)
	    tipLb:setTag(22)

    	local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        barBg1:setAnchorPoint(ccp(0, 0))
        barBg1:setPosition(20, self.tipH+150)
        self.bgLayer:addChild(barBg1)

        local tLb = GetTTFLabelWrap(getlocal("newhero_hero_detail"),G_t5,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,barBg1:getContentSize().height*0.5)
        barBg1:addChild(tLb)

	    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	    attBg:setContentSize(CCSizeMake(self.dialogWidth,100))
	    attBg:setAnchorPoint(ccp(0.5,1))
	    attBg:setPosition(ccp(self.dialogWidth/2,barBg1:getPositionY()))
	    self.bgLayer:addChild(attBg)
	    attBg:setTag(11)
	end
    
    local iconSp
    if self.selectType == 1 then
		iconSp = self:showPartIcon()
	elseif self.selectType == 2 then
		iconSp = self:showDeviceIcon()
	elseif self.selectType == 3 then
		iconSp = self:showPartFIcon()
	end
	iconSp:setAnchorPoint(ccp(0.5,0.5))
	iconSp:setPosition(ccp(self.dialogWidth*0.5, self.dialogHeight-120))
	self.bgLayer:addChild(iconSp)

    if self.selectType == 1 then
		self:showPartInfo()
	elseif self.selectType == 2 then
		self:showDeviceInfo()
	elseif self.selectType == 3 then
		self:showPartFInfo()
	end
	
	self:show()	
	local function closeHandler()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),closeHandler)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end

function planeOverLoadSDialog:showPartIcon()
	local partIcon = planeOverLoadVoApi:getPartIcon(self.showId,nil,nil,nil)
    local color = planeOverLoadVoApi:getPartColorById(self.showId)
	local partName = GetTTFLabelWrap(planeOverLoadVoApi:getPartNameById(self.showId),G_t5,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    partName:setAnchorPoint(ccp(0.5,1))
    partName:setPosition(partIcon:getContentSize().width * 0.5,-5)
    partIcon:addChild(partName)
	partName:setColor(planeOverLoadVoApi:getNameColorByIndex(color))

    return partIcon
end

function planeOverLoadSDialog:showPartInfo()
	local partCfg = planeOverLoadVoApi:getPartCfgById(self.showId)
	local curAtt = {}
	if partCfg then
		curAtt[partCfg.attType] = partCfg.att
	end
	local fontSize = G_getLS(24,20)
    local attBg = tolua.cast(self.bgLayer:getChildByTag(11),"LuaCCScale9Sprite")
	if attBg then
		attBg:removeAllChildrenWithCleanup(true)		
        if curAtt and SizeOfTable(curAtt) > 0 then
            local posY = attBg:getContentSize().height - 10
            local buffKey,buffStrTb,nextBuffStrTb
            for k,v in pairs(curAtt) do
                buffKey = G_getBuffKeyById(k)
                if buffKey then
                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
                        attLb:setAnchorPoint(ccp(0,0.5))
                        attBg:addChild(attLb)
                        attLb:setPosition(ccp(30,posY-attLb:getContentSize().height*0.5))

						buffStrTb[2] = "+"..buffStrTb[2]
                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setPosition(attLb:getPositionX() + attLb:getContentSize().width + 10,attLb:getPositionY())
                        attBg:addChild(attValueLb)
                        posY = posY - attLb:getContentSize().height - 10
                    end
                end
            end
        end
    end
    local partType = planeOverLoadVoApi:getPartTypeById(self.showId)
    local equipPosIndex
    if partType then
    	equipPosIndex = tonumber(RemoveFirstChar(partType))
    end
    if equipPosIndex then
	    local attBg2 = tolua.cast(self.bgLayer:getChildByTag(12),"LuaCCScale9Sprite")
		if attBg2 then
			attBg2:removeAllChildrenWithCleanup(true)
			local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(equipPosIndex)
			if placeCfg then
				local posY = attBg2:getContentSize().height - 10
			    for i=1,SizeOfTable(placeCfg) do
	    			local placeName = GetTTFLabel(getlocal("plane2_device_type"..placeCfg[i]),fontSize)
		            if placeName:getContentSize().width > 300 then
		                placeName = GetTTFLabelWrap(getlocal("plane2_device_type"..placeCfg[i]),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		            end
		            placeName:setAnchorPoint(ccp(0,1))
		            placeName:setPosition(60,posY)
		            attBg2:addChild(placeName)

		            local lockStr = partCfg.placeNum >= i and getlocal("command_finish_tip") or getlocal("plane2_placeUnlock",{getlocal("plane2_color_"..(i+1))})
		            local unlockLb = GetTTFLabelWrap(lockStr,fontSize,CCSizeMake(attBg2:getContentSize().width-(placeName:getPositionX() + placeName:getContentSize().width+10),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	                unlockLb:setAnchorPoint(ccp(0,0.5))
	                unlockLb:setPosition(placeName:getPositionX() + placeName:getContentSize().width+10,placeName:getPositionY()-placeName:getContentSize().height*0.5)
	                attBg2:addChild(unlockLb)
	                unlockLb:setColor(partCfg.placeNum >= i and G_ownedColor or G_notOwnedColor)

	                local picName,iconAlpha
		            if partCfg.placeNum < i then--未解锁
		                picName = "plane_OL_place_t"..placeCfg[i].."_lock.png"
		                iconAlpha = 1
		            else
		                picName = "plane_OL_place_t"..placeCfg[i]..".png"
		                iconAlpha = 0.5
		            end

		            placeIcon = CCSprite:createWithSpriteFrameName(picName)
		            placeIcon:setOpacity(255*iconAlpha)
		            
		            placeIcon:setAnchorPoint(ccp(0,0.5))
		            placeIcon:setPosition(30,posY - placeName:getContentSize().height*0.5)

		            attBg2:addChild(placeIcon)

		            posY = posY - math.max(placeName:getContentSize().height, unlockLb:getContentSize().height) - 10
	    		end
		    end
	    end
	end 
end

function planeOverLoadSDialog:showDeviceIcon()
	local cfgId,rank
    if string.find(self.showId,"_")~=nil then
    	local cfgArr = Split(self.showId,"_")
	    cfgId=cfgArr[1]
	    rank= tonumber(cfgArr[2])
	else
        cfgId = self.showId
        rank = 0
	end
    local color = planeOverLoadVoApi:getDeviceColorById(cfgId)
	local attType = string.sub(cfgId,1,-2)

	local deviceIcon = planeOverLoadVoApi:getDeviceIcon(cfgId,rank,nil,clickCallBack)
	local deviceName = GetTTFLabelWrap(getlocal("plane2_deviceName_quality"..color)..getlocal("plane2_deviceName_"..attType),G_t5,CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    deviceName:setAnchorPoint(ccp(0.5,1))
    deviceName:setPosition(deviceIcon:getContentSize().width * 0.5,-5)
    deviceIcon:addChild(deviceName)
    deviceName:setColor(planeOverLoadVoApi:getNameColorByIndex(color))
    return deviceIcon
end

function planeOverLoadSDialog:showDeviceInfo()
	local cfgId,rank
    if string.find(self.showId,"_")~=nil then
    	local cfgArr = Split(self.showId,"_")
	    cfgId=cfgArr[1]
	    rank= tonumber(cfgArr[2])
	else
        cfgId = self.showId
        rank = 0
	end
    local fontSize = G_getLS(24,20)
    local color = planeOverLoadVoApi:getDeviceColorById(cfgId)
	local attType = string.sub(cfgId,1,-2)
	local curAtt = {}
    local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(cfgId)
	if deviceCfg then
		local baseValue = deviceCfg.att
		local addValue = 0
		if rank > 0 then
			addValue = deviceCfg.enhanceUp[rank]
		end
		curAtt[deviceCfg.attType] = deviceCfg.att+addValue
	end
	local attBg = tolua.cast(self.bgLayer:getChildByTag(11),"LuaCCScale9Sprite")
	if attBg then
		attBg:removeAllChildrenWithCleanup(true)		
        if curAtt and SizeOfTable(curAtt) > 0 then
            local posY = attBg:getContentSize().height - 10
            local buffKey,buffStrTb,nextBuffStrTb
            for k,v in pairs(curAtt) do
                buffKey = G_getBuffKeyById(k)
                if buffKey then
                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
                        attLb:setAnchorPoint(ccp(0,0.5))
                        attBg:addChild(attLb)
                        attLb:setPosition(ccp(30,posY-attLb:getContentSize().height*0.5))

						buffStrTb[2] = "+"..buffStrTb[2]
                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setPosition(attLb:getPositionX() + attLb:getContentSize().width + 10,attLb:getPositionY())
                        attBg:addChild(attValueLb)
                        
                        posY = posY - attLb:getContentSize().height - 10
                    end
                end
            end
        end
    end
end

function planeOverLoadSDialog:showPartFIcon()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.showId)
	local partFIcon = planeOverLoadVoApi:getPartFragmentIcon(self.showId,self.showNum)
    local color = planeOverLoadVoApi:getPartColorById(partFragmentCfg.component)
	local partFName = GetTTFLabelWrap(planeOverLoadVoApi:getPartFragmentNameById(self.showId),G_t5,CCSizeMake(self.dialogWidth - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    partFName:setAnchorPoint(ccp(0.5,1))
    partFName:setPosition(partFIcon:getContentSize().width * 0.5,-5)
    partFIcon:addChild(partFName)
    partFName:setColor(planeOverLoadVoApi:getNameColorByIndex(color))

    return partFIcon
end

function planeOverLoadSDialog:showPartFInfo()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.showId)
	local curAtt = {}
	local partCfg = planeOverLoadVoApi:getPartCfgById(partFragmentCfg.component)
	if partCfg then
		curAtt[partCfg.attType] = partCfg.att
	end
	local fontSize = G_getLS(24,20)
    local attBg = tolua.cast(self.bgLayer:getChildByTag(11),"LuaCCScale9Sprite")
	if attBg then
		attBg:removeAllChildrenWithCleanup(true)		
        if curAtt and SizeOfTable(curAtt) > 0 then
            local posY = attBg:getContentSize().height - 10
            local buffKey,buffStrTb,nextBuffStrTb
            for k,v in pairs(curAtt) do
                buffKey = G_getBuffKeyById(k)
                if buffKey then
                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
                        attLb:setAnchorPoint(ccp(0,0.5))
                        attBg:addChild(attLb)
                        attLb:setPosition(ccp(30,posY-attLb:getContentSize().height*0.5))

						buffStrTb[2] = "+"..buffStrTb[2]
                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setPosition(attLb:getPositionX() + attLb:getContentSize().width + 10,attLb:getPositionY())
                        attBg:addChild(attValueLb)
                        
                        posY = posY - attLb:getContentSize().height - 10
                    end
                end
            end
        end
    end

    local tipLb = tolua.cast(self.bgLayer:getChildByTag(22),"CCLabelTTF")
	if tipLb then
        local partExpnum=math.floor(partFragmentCfg.decompose*0.8)
		tipLb:setString(getlocal("plane2_partF_decomposExp",{partExpnum}))
	end
end

function planeOverLoadSDialog:dispose()
	spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")
    self.showId = nil
	self.showNum = nil

	self.selectTb=nil--可选集合
	self.showIndex=nil--当前显示index
	self.placeIndex = nil
	self.selectType = nil
    self.list = nil
	self.dialogWidth=nil
	self.dialogHeight=nil
	self.tipH = nil
end
