--战机过载零件突破小面板
planePartBreakSDialog=smallDialog:new()

function planePartBreakSDialog:new(partId,sureCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.partId = partId--零件id
	nc.sureCallBack = sureCallBack
	nc.dialogWidth=550
	nc.dialogHeight=350
	return nc
end

function planePartBreakSDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

    local partVo = planeOverLoadVoApi:getPartVoById(self.partId)
    if partVo then
    	local highId,highPartCfg = partVo:getHigeCfg()
    	local highColor = planeOverLoadVoApi:getPartColorById(highId)

    	local tipLb1=GetTTFLabelWrap(getlocal("plane2_break_tip1",{partVo:rankAfterEvolution()}),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		local tipLb2=GetTTFLabelWrap(getlocal("plane2_break_tip2"),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	    self.dialogHeight = self.dialogHeight + tipLb1:getContentSize().height + tipLb2:getContentSize().height + 30
		local fontSize = G_getLS(24,20)
		self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
		local function close()
			self:close()
		end
		self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("plane2_part_break_info"),fontSize,nil,self.layerNum,true,close)
		self.dialogLayer=CCLayer:create()
		self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
		self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
		self.dialogLayer:addChild(self.bgLayer,1)
		self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
		self.dialogLayer:setBSwallowsTouches(true)

	    tipLb1:setAnchorPoint(ccp(0.5,1))
	    tipLb1:setPosition(self.dialogWidth*0.5,self.dialogHeight - 50)
	    self.bgLayer:addChild(tipLb1)

	    tipLb2:setAnchorPoint(ccp(0.5,0))
	    tipLb2:setPosition(self.dialogWidth*0.5,20)
	    self.bgLayer:addChild(tipLb2)

    	local iconSize = 120
		local iconX = self.dialogWidth * 0.25
        local iconY = self.dialogHeight * 0.5
    	local partIcon = partVo:getIcon()
	    if partIcon then
	        partIcon:setAnchorPoint(ccp(0.5,0.5))
	        partIcon:setPosition(ccp(iconX,iconY))
	        self.bgLayer:addChild(partIcon)
	        partIcon:setScale(iconSize/math.max(partIcon:getContentSize().width,partIcon:getContentSize().height))
	    end

        local strongStr = getlocal("superEquip_infoStrong",{partVo:getStrong()})
        local strongLb = GetTTFLabel(strongStr,G_t5)
        if strongLb:getContentSize().width > 200 then
            strongLb = GetTTFLabelWrap(strongStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        end
        strongLb:setAnchorPoint(ccp(0.5,0.5))
        strongLb:setPosition(ccp(iconX, iconY-iconSize*0.5 - 30))
        self.bgLayer:addChild(strongLb)

        local directSp = CCSprite:createWithSpriteFrameName("killRace_grade_direct_1.png")
		directSp:setAnchorPoint(ccp(0.5,0.5))
		directSp:setPosition(ccp(self.dialogWidth/2,iconY))
		directSp:setScale(0.85)
		self.bgLayer:addChild(directSp)

    	iconX = self.dialogWidth * 0.75
        local partIcon = planeOverLoadVoApi:getPartIcon(highId,partVo:getLv(),partVo:rankAfterEvolution())
	    if partIcon then
	        partIcon:setAnchorPoint(ccp(0.5,0.5))
	        partIcon:setPosition(ccp(iconX,iconY))
	        self.bgLayer:addChild(partIcon)
	        partIcon:setScale(iconSize/math.max(partIcon:getContentSize().width,partIcon:getContentSize().height))
	    end
        
        local strongStr = getlocal("superEquip_infoStrong",{partVo:getHigeStrong()})
        local strongLb = GetTTFLabel(strongStr,G_t5)
        if strongLb:getContentSize().width > 200 then
            strongLb = GetTTFLabelWrap(strongStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        end
        strongLb:setAnchorPoint(ccp(0.5,0.5))
        strongLb:setPosition(ccp(iconX, iconY-iconSize*0.5 - 30))
        self.bgLayer:addChild(strongLb)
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

function planePartBreakSDialog:dispose()
	self.partId = nil
	self.sureCallBack = nil
	self.dialogWidth=nil
	self.dialogHeight=nil
end
