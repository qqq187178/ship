acDresstreeAwardDialog=smallDialog:new()

function acDresstreeAwardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

-- isXiushi:是否有顶部的修饰
function acDresstreeAwardDialog:init(isTouch,isuseami,layerNum,titleStr1,bgSrc,dialogSize,bgRect,reward,isXiushi,btnStr,confirmCallback,hideDescLb,descStr,titleStr2,awardTb2,titleStr3,awardTb3,titleStr4,awardTb4,titleStr5,awardTb5,titleStr6,awardTb6,isHappyday)
	local strHeight2 = 25
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strHeight2 =40
    end
	self.layerNum=layerNum
	self.reward=reward or {}
	self.reward2=awardTb2 or {}
	self.reward3=awardTb3 or {}
	self.reward4=awardTb4 or {}
	self.reward5=awardTb5 or {}
	self.reward6=awardTb6 or {}
	self.titleStr1=titleStr1
	self.titleStr2=titleStr2
	self.titleStr3=titleStr3
	self.titleStr4=titleStr4
	self.titleStr5=titleStr5
	self.titleStr6=titleStr6
	self.isHappyday = isHappyday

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
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	-- self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(50, 50, 1, 1),function()end)
	descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-150))
	descBg:setPosition(ccp(15,115))
	descBg:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(descBg)

    local hangNum=math.ceil(SizeOfTable(self.reward)/2)+math.ceil(SizeOfTable(self.reward2)/2)+math.ceil(SizeOfTable(self.reward3)/2)
    				+math.ceil(SizeOfTable(self.reward4)/2)+math.ceil(SizeOfTable(self.reward5)/2)+math.ceil(SizeOfTable(self.reward6)/2)
    self.cellH=hangNum*90+180+200

	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-180),nil) 
    self.tv:setPosition(ccp(10+10,125))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,1)


    local function nilFunc()
    	self:close()
	end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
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
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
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

function acDresstreeAwardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sy=self.cellH
        sy=self:addItemTb(self.reward,cell,sy,self.titleStr1)
        sy=self:addItemTb(self.reward2,cell,sy,self.titleStr2,1)
        sy=self:addItemTb(self.reward3,cell,sy,self.titleStr3,2)
        sy=self:addItemTb(self.reward4,cell,sy,self.titleStr4,3)
        sy=self:addItemTb(self.reward5,cell,sy,self.titleStr5,4)
        sy=self:addItemTb(self.reward6,cell,sy,self.titleStr6,5)
  		
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acDresstreeAwardDialog:addItemTb(itemTb,cell,sy,titleStr,iconIdxForHappyday)
	local fontSize=30
    if G_isLongLanguage()==true then
        fontSize=20
    end

	if((self.isHappyday==1 or self.isHappyday==2) and iconIdxForHappyday)then
		-- title
		local titleLb=GetTTFLabel(titleStr,fontSize)
	    titleLb:setAnchorPoint(ccp(0.5,1))
		titleLb:setColor(G_ColorYellowPro)
		titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,sy-20))
		cell:addChild(titleLb,1)

		if(self.isHappyday==2)then
			local lineTop = CCSprite:createWithSpriteFrameName("acBzdh_pool_title.png")
		    lineTop:setScaleX((self.bgLayer:getContentSize().width-30)/lineTop:getContentSize().width)
		    lineTop:setScaleY((lineTop:getContentSize().height+20)/lineTop:getContentSize().height)
			lineTop:setPosition(self.bgLayer:getContentSize().width/2-30,sy-titleLb:getContentSize().height+10)
		    cell:addChild(lineTop)

		    titleLb:setPositionX(titleLb:getPositionX()-30)
		    titleLb:setPositionY(titleLb:getPositionY()+10)

		    local icons = {"1","2","3","4","5"}
		    local titleIcon = CCSprite:createWithSpriteFrameName("acBzdh_medal".. icons[iconIdxForHappyday] ..".png")
		    titleIcon:setScale(50/titleIcon:getContentSize().width)
		    titleIcon:setAnchorPoint(ccp(1,1))
		    titleIcon:setPosition(titleLb:getPositionX()-titleLb:getContentSize().width/2,sy)
		    cell:addChild(titleIcon)
		end

	    if(self.isHappyday==1)then
	    	local version = acHappydayVoApi:getVersion(  )
	    	local iconName,iconSize,gap
	    	if version>1 then
	    		iconSize = 40
	    		gap = 22
	    		if iconIdxForHappyday == 5 then
	    			iconName = "acHappyday_plane_icon_p"..iconIdxForHappyday..".png"
	    		else
	    			iconName = "plane_icon_p"..iconIdxForHappyday..".png"
	    		end
	    		local iconBg = CCSprite:createWithSpriteFrameName("acHappyday_boxBg_"..iconIdxForHappyday.."_v"..version..".png")
	    		iconBg:setScale(40/iconBg:getContentSize().width)
			    iconBg:setAnchorPoint(ccp(1,1))
			    iconBg:setPosition(titleLb:getPositionX()-titleLb:getContentSize().width/2,sy-15)
			    cell:addChild(iconBg)
	    	else
	    		local icons = {"A","B","C","D","E"}
	    		iconName = "acHappyday_".. icons[iconIdxForHappyday] ..".png"
	    		iconSize = 50
	    		gap = 15
	    	end
	    	local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
		    lineTop:setScaleX((self.bgLayer:getContentSize().width-30)/lineTop:getContentSize().width)
		    lineTop:setPosition(self.bgLayer:getContentSize().width/2-30,sy-10)
		    cell:addChild(lineTop)

	    	
		    local titleIcon = CCSprite:createWithSpriteFrameName(iconName)
		    titleIcon:setScale(iconSize/titleIcon:getContentSize().width)
		    titleIcon:setAnchorPoint(ccp(1,1))
		    titleIcon:setPosition(titleLb:getPositionX()-titleLb:getContentSize().width/2,sy-gap)
		    cell:addChild(titleIcon)
	    end
	else
		-- title
		local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    titleLb:setAnchorPoint(ccp(0.5,1))
		titleLb:setColor(G_ColorYellowPro)
		titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-30,sy-20))
		cell:addChild(titleLb,1)

		if(self.isHappyday==2)then
			local lineTop = CCSprite:createWithSpriteFrameName("acBzdh_pool_title.png")
		    lineTop:setScaleX((self.bgLayer:getContentSize().width-30)/lineTop:getContentSize().width)
		    lineTop:setScaleY((lineTop:getContentSize().height+20)/lineTop:getContentSize().height)
			lineTop:setPosition(self.bgLayer:getContentSize().width/2,sy-titleLb:getContentSize().height+10)
		    cell:addChild(lineTop)
		    titleLb:setPositionY(titleLb:getPositionY()+10)
		end
	end

	sy=sy-60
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
    for k,v in pairs(itemTb) do
    	local sx=10+((k-1)%2)*290

    	if v.type=="p" and v.id~=nil and (v.id>=446 and v.id<=450) then
            iconW = iconW + 10
        end

    	local icon = G_getItemIcon(v,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(icon)
		icon:setAnchorPoint(ccp(0,1))
		icon:setPosition(sx, sy)

		local nameStr=v.name
		local nameLb = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLb:setAnchorPoint(ccp(0,1))
		nameLb:setPosition(ccp(sx+iconW+10,sy))
		cell:addChild(nameLb,1)

		local numStr=v.num
		local numLb = GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(200-addW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		numLb:setAnchorPoint(ccp(0,0))
		numLb:setPosition(ccp(sx+iconW+10,sy-iconW))
		cell:addChild(numLb,1)

		if k%2==0 then
			sy=sy-(iconW+10)
		elseif k==SizeOfTable(itemTb) then
			sy=sy-(iconW+10)
		end
    end
    return sy
end

function acDresstreeAwardDialog:dispose()
end