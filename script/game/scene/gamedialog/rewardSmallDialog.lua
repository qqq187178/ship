rewardSmallDialog=smallDialog:new()

function rewardSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function rewardSmallDialog:init(titleStr,rewardTb,btnStr,layerNum,callback)
	local function nilFunc()
		self:close()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	
	local size=CCSizeMake(550,450)
	self.bgSize=size
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);

	local titleLb=GetTTFLabelWrap(titleStr,G_getLS(30,24),CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-30))
	dialogBg:addChild(titleLb)

	local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp:setScale((size.width-100)/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height-50))
	self.bgLayer:addChild(lineSp)
    local tv
    -- 检查tableview是否滑动
    local function checkTvScroll()
        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
	local function tvCallBack(handler,fn,idx,cel)
	    if fn=="numberOfCellsInTableView" then
	        return SizeOfTable(rewardTb)
	    elseif fn=="tableCellSizeForIndex" then
	        local tmpSize=CCSizeMake(size.width,120)
	        return tmpSize
	    elseif fn=="tableCellAtIndex" then
	        local cell=CCTableViewCell:new()
	        cell:autorelease()

	        local cellHeight=120
	        local item=rewardTb[idx+1]
	        if item then
	            local sp,scale=G_getItemIcon(item,100,true,layerNum,checkTvScroll)
	            sp:setTouchPriority(-(layerNum-1)*20-2)
	            sp:setPosition(ccp(100,cellHeight/2))
	            cell:addChild(sp,1)

	            local nameLb=GetTTFLabelWrap(item.name,G_getLS(22,18),CCSizeMake(size.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	            nameLb:setAnchorPoint(ccp(0,0.5))
	            nameLb:setPosition(ccp(180,cellHeight/2+35-10))
	            cell:addChild(nameLb,1)

	            local numLb=GetTTFLabel(getlocal("propInfoNum",{item.num}),G_t6)
	            numLb:setAnchorPoint(ccp(0,0.5))
	            numLb:setPosition(ccp(180,cellHeight/2-35+15))
	            cell:addChild(numLb,1)
	        end
	        return cell
	    elseif fn=="ccTouchBegan" then
	        isMoved=false
	        return true
	    elseif fn=="ccTouchMoved" then
	        isMoved=true
	    elseif fn=="ccTouchEnded"  then

	    end
	end
	local hd= LuaEventHandler:createHandler(tvCallBack)
	tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(size.width,size.height-titleLb:getContentSize().height-170),nil)
	tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
	tv:setPosition(ccp(0,120))
	self.bgLayer:addChild(tv,2)
	tv:setMaxDisToBottomOrTop(120)

	local lineSp2=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp2:setScale((size.width-100)/lineSp2:getContentSize().width)
	lineSp2:setPosition(ccp(size.width/2,120))
	self.bgLayer:addChild(lineSp2)

    local function rewardHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if callback then
        	callback()
        end
        self:close()
    end

    local rewardItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rewardHandler,11,btnStr,G_getLS(24,20))
    local rewardMenu=CCMenu:createWithItem(rewardItem)
    rewardMenu:setPosition(ccp(size.width/2,65))
    rewardMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(rewardMenu)

	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1);

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end
