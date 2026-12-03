vipRewardSmallDialog=smallDialog:new()

function vipRewardSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellHight=120
	return nc
end

function vipRewardSmallDialog:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,btnStr,confirmCallback,isCloseBtn)
	local strHeight2 = 25
	if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strHeight2 =40
    end
	self.layerNum=layerNum
	self.reward=reward or {}

	self.dialogWidth=530
	self.dialogHeight=450
	self.isTouch=istouch
    self.isUseAmi=isuseami
    if bgSrc==nil then
    	bgSrc="vipSmallDialogBg.png"
    end
    if dialogSize==nil then
    	dialogSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    end
    if dialogSize~=nil then
    	if dialogSize.width <self.dialogWidth then
    		dialogSize.width = self.dialogWidth
    	end
    	if dialogSize.height <self.dialogHeight then
    		dialogSize.height = self.dialogHeight
    	end
    end
    if bgRect~=nil then
    	bgRect=CCRect(265, 230, 1, 1)
    end
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)
	-- self:show()
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	-- if isXiushi then
	-- 	local spriteTitle = CCSprite:createWithSpriteFrameName("ShapeTank.png");
	-- 	spriteTitle:setAnchorPoint(ccp(0.5,0.5));
	-- 	spriteTitle:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height+20)
	-- 	self.bgLayer:addChild(spriteTitle,1)

	-- 	local spriteTitle1 = CCSprite:createWithSpriteFrameName("ShapeGift.png");
	-- 	spriteTitle1:setAnchorPoint(ccp(0.5,0.5));
	-- 	spriteTitle1:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height+20)
	-- 	self.bgLayer:addChild(spriteTitle1,1)

	-- 	local spriteShapeAperture = CCSprite:createWithSpriteFrameName("ShapeAperture.png");
	-- 	spriteShapeAperture:setAnchorPoint(ccp(0.5,0.5));
	-- 	spriteShapeAperture:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height+20)
	-- 	self.bgLayer:addChild(spriteShapeAperture)
	-- end
	

	-- title
	local titleLb=GetTTFLabelWrap(titleStr,25,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,1))
	-- titleLb:setColor(G_ColorYellowPro)
	titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-5))
	self.bgLayer:addChild(titleLb,1)

	local function nilFunc()
	end
	local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("vipSmallDialog_tvBg.png",CCRect(14, 14, 1, 1),nilFunc)
	descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgSize.width-160))
	descBg:setPosition(ccp(15,115))
	descBg:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(descBg)


	--物品列表
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(descBg:getContentSize().width-10,descBg:getContentSize().height-20),nil) 
    self.tv:setPosition(ccp(10,125))
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv,2)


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
    local sureItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btn.png",sureHandler,2,str,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width*0.5,65))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    dialogBg:addChild(sureMenu)

    local function nilFunc()
    	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    self:close()
		end
    	
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	if isCloseBtn and isCloseBtn==false then

	else
		local closeItem = GetButtonItem("vipSmallDialog_closeBtn.png","vipSmallDialog_closeBtn.png","vipSmallDialog_closeBtn.png",nilFunc)
		local closeMenu=CCMenu:createWithItem(closeItem);
		closeMenu:setAnchorPoint(ccp(1,1))
	    closeMenu:setPosition(ccp(dialogBg:getContentSize().width-closeItem:getContentSize().width,dialogBg:getContentSize().height-closeItem:getContentSize().height/2))
	    closeMenu:setTouchPriority(-(self.layerNum-1)*20-2);
	    dialogBg:addChild(closeMenu)
	end

	self:show()


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function vipRewardSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local item = self.reward[idx+1]

        local function checkTvScroll()
	        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	            propInfoDialog:create(sceneGame,item,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
	        end
	        return false
	    end
        local icon = G_getItemIcon(item,100,true,self.layerNum+1,checkTvScroll,self.tv)
		icon:setTouchPriority(-(self.layerNum-1)*20-3)
		cell:addChild(icon)
		icon:setAnchorPoint(ccp(0,0.5))
		icon:setPosition(30, self.cellHight/2)

		local nameStr=item.name
		local nameLb = GetTTFLabelWrap(nameStr,G_getLS(25, 20),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setPosition(ccp(140,self.cellHight/4*3))
		cell:addChild(nameLb,1)

		local numStr=item.num
		local numLb = GetTTFLabelWrap(numStr,G_getLS(25, 20),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		numLb:setAnchorPoint(ccp(0,0.5))
		numLb:setPosition(ccp(140,self.cellHight/4))
		cell:addChild(numLb,1)

		local function nilFunc( ... )
			-- body
		end

		local cellGapBg = LuaCCScale9Sprite:createWithSpriteFrameName("vipSmallDialog_cellGapBg.png",CCRect(6, 2, 1, 1),nilFunc)
		local rect=CCSizeMake(self.bgLayer:getContentSize().width - 50,4)
		cellGapBg:setContentSize(rect)
		cellGapBg:setPosition(ccp((self.bgLayer:getContentSize().width - 20)/2,0))
		cell:addChild(cellGapBg)


        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function vipRewardSmallDialog:dispose()
	self.id = nil
	self.checkSp = nil
	self.item = nil
end