--战机过载零件分解奖励小面板
planePartDecomposeSDialog=smallDialog:new()

function planePartDecomposeSDialog:new(partId,sureCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.partId = partId--分解的零件id
	nc.sureCallBack = sureCallBack
	nc.dialogWidth=550
	nc.dialogHeight=270
	return nc
end

function planePartDecomposeSDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

	local getLb=GetTTFLabelWrap(getlocal("plane2_decompose_get"),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	local getLb2=GetTTFLabelWrap(getlocal("plane2_decompose_get2",{planeOverLoadVoApi:getDecomposExpBack()*100}),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    local getLb1=GetTTFLabelWrap(getlocal("plane2_decompose_get1",{planeOverLoadVoApi:getDecomposFragmentBack()*100}),G_t5,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.dialogHeight = self.dialogHeight + getLb:getContentSize().height + getLb1:getContentSize().height + getLb2:getContentSize().height + 30
	local fontSize = G_getLS(24,20)
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function close()
		self:close()
	end
	self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("plane2_decompose_detail"),fontSize,nil,self.layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    getLb:setAnchorPoint(ccp(0.5,1))
    getLb:setPosition(self.dialogWidth*0.5,self.dialogHeight - 50)
    self.bgLayer:addChild(getLb)

    local partVo = planeOverLoadVoApi:getPartVoById(self.partId)
    if partVo then
	    local getRe = partVo:getDecomposReward()
	    local spaceX = (self.dialogWidth - 20)/SizeOfTable(getRe)
        local iconX = 10 + spaceX * 0.5
        local iconY = getLb:getPositionY() - getLb:getContentSize().height - 60
        for k,v in pairs(getRe) do
            local icon, iconScale = G_getItemIcon(v, 80,false,layerNum,nil,nil,nil,nil,nil,true)
            if icon then
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(iconX, iconY))
                self.bgLayer:addChild(icon)
                iconX = iconX + spaceX
            end
        end
	end

    getLb2:setAnchorPoint(ccp(0.5,0))
    getLb2:setPosition(self.dialogWidth*0.5,120)
    self.bgLayer:addChild(getLb2)

    getLb1:setAnchorPoint(ccp(0.5,0))
    getLb1:setPosition(self.dialogWidth*0.5,getLb2:getPositionY() + getLb2:getContentSize().height + 10)
    self.bgLayer:addChild(getLb1)

    --取消
	local function cancelHandler()
		PlayEffect(audioCfg.mouseClick)
		self:close()
	end
	local cancelItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",cancelHandler,nil,getlocal("cancel"),fontSize)
    
    --确定
    local function okHandler()
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)
		local function callback()
			if self.sureCallBack then
				self.sureCallBack()
			end
			self:close()
		end
		planeOverLoadVoApi:partDecompose(self.partId,callback)
	end
	local okItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",okHandler,nil,getlocal("ok"),fontSize)

	local btnMenu=CCMenu:create()
	btnMenu:addChild(cancelItem)
	btnMenu:addChild(okItem)
	btnMenu:alignItemsHorizontallyWithPadding(80)
	btnMenu:setPosition(ccp(self.dialogWidth*0.5,60))
	btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(btnMenu)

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

function planePartDecomposeSDialog:dispose()
	self.partId = nil
	self.sureCallBack = nil
	self.dialogWidth=nil
	self.dialogHeight=nil
end
