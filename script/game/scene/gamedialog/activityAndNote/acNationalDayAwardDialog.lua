acNationalDayAwardDialog=smallDialog:new()

function acNationalDayAwardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellHight=120
	return nc
end

-- isXiushi:是否有顶部的修饰
function acNationalDayAwardDialog:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi,btnStr,confirmCallback,hideDescLb,descStr)
	local strHeight2 = 25
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strHeight2 =40
    end
	self.layerNum=layerNum
	self.reward=reward or {}

	self.dialogWidth=500
	self.dialogHeight=550
	self.isTouch=istouch
    self.isUseAmi=isuseami
    if bgSrc==nil then
    	bgSrc="TankInforPanel.png"
    end
    if dialogSize==nil then
    	dialogSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    end
    if bgRect then
    	bgRect=CCRect(130, 50, 1, 1)
    end
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	-- self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	
	local fontSize=30
	local fontSize2=25
    if G_isLongLanguage()==true then
        fontSize=20
        fontSize2=20
    end
	-- title
	local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,1))
	titleLb:setColor(G_ColorYellowPro)
	titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-strHeight2))
	self.bgLayer:addChild(titleLb,1)

	local descS=descStr or getlocal("activity_nationalDay_tab1_award_desc")
	local descLab=GetTTFLabelWrap(descS,fontSize2,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLab:setAnchorPoint(ccp(0.5,1))
	descLab:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-strHeight2-45))
	self.bgLayer:addChild(descLab,1)

	local function nilFunc()
	end
	local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(50, 50, 1, 1),nilFunc)
	descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-240))
	descBg:setPosition(ccp(15,115))
	descBg:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(descBg)

	if hideDescLb then
		descLab:setVisible(false)
	end

	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-260),nil) 
    self.tv:setPosition(ccp(10+10,125))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,1)

    local function nilFunc( ... )
    	self:close() 
    end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,descLab:getPositionY()-descLab:getContentSize().height-10))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)


	 --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if(confirmCallback)then
			confirmCallback()
		end
        self:close()
    end
    local str
    if(btnStr)then
    	str=btnStr
    else
    	str=getlocal("confirm")
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)

    local function nilFunc()
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acNationalDayAwardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/2)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx*2+1
        local item = self.reward[index]
        local iconW = 80
        local fontSize=22
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        	fontSize=15
		end

		local addW=20
		if G_getCurChoseLanguage()=="ar" then
			addW=40
		end

         -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local icon = G_getItemIcon(item,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(icon)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(10, self.cellHight/2)
		if item.type == "p" then
            G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,0)
        end

		local nameStr=item.name
		local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setPosition(ccp(100,self.cellHight/4*3))
		cell:addChild(nameLb,1)

		local numStr=item.num
		local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		numLb:setAnchorPoint(ccp(0,0.5))
		numLb:setPosition(ccp(100,self.cellHight/4))
		cell:addChild(numLb,1)

		local index = idx*2+2

        if self.reward[index] then
        	local item = self.reward[index]
        	local icon = G_getItemIcon(item,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
			icon:setTouchPriority(-(self.layerNum-1)*20-3)
			cell:addChild(icon)
			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(300, self.cellHight/2)
			if item.type == "p" then
				G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,0)
			end

			local nameStr=item.name
			local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			nameLb:setAnchorPoint(ccp(0,0.5))
			nameLb:setPosition(ccp(390,self.cellHight/4*3))
			cell:addChild(nameLb,1)

			local numStr=item.num
			local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			numLb:setAnchorPoint(ccp(0,0.5))
			numLb:setPosition(ccp(390,self.cellHight/4))
			cell:addChild(numLb,1)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acNationalDayAwardDialog:dispose()
	self.id = nil
	self.checkSp = nil
	self.item = nil
end