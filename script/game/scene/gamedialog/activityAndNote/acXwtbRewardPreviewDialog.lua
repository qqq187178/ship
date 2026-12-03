-- 旋涡探宝奖励预览弹板（展示本层中奖励剩余数量）
acXwtbRewardPreviewDialog=smallDialog:new()

function acXwtbRewardPreviewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self    
    return nc
end

function acXwtbRewardPreviewDialog:init(layerNum,dialogSize)
    local vo = acXwtbVoApi:getAcVo()
    self.layerNum=layerNum
    self.reward= vo.acCfg.poolRewardList-- 奖励配置

    self.cellHight = 140
    self.cellWidth = 135

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(dialogSize)

    self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("ac_xwtb_lb10")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)
    

    local strSize2 = G_getLS(20,16)

    local blackBgPosY = 100

    -- 底下的黑背景
    local blackBgHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 20 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width-20, blackBgHeight - 5),nil)
    self.tv1:setPosition(ccp(10, blackBgPosY + 5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setAnchorPoint(ccp(0,0))
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv1,1)

    -- 确定
    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    local function touchItem(tag,object)
        if tag == 1000 then
            close()
        end
    end
    local menuItem=GetButtonItem("ac_common_btn5.png","ac_common_btn6.png","ac_common_btn6.png",touchItem,1000,getlocal("confirm"),strSize2)
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    menu:setTouchPriority(-(layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height - 50))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
    
end

function acXwtbRewardPreviewDialog:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                return true
            else
                return false
            end
        end  

        local midW1=20
        local sx=G_getCenterSx(G_getW(self.bgLayer) - 20, 120, 4, midW1)
        
        for i=1, 4 do -- 1行放四个
            local itemIndex = idx*4+i
            local item = self.reward[itemIndex]
            local fontSize=22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
                fontSize=15
            end
            if self.reward["r"..itemIndex] then
                
                local posX = sx + (i-1)*(120 + midW1)
				local posY = self.cellHight/2 - 10

                local rewardCfg = self.reward["r"..itemIndex]
                local item = FormatItem(rewardCfg.r)[1]
				-- 图标
                local icon, iconScale = G_getItemIcon(item,100,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(posX, posY)
				cell:addChild(icon, 1)
				
				-- 数量
				local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20 / iconScale)
				numLabel:setAnchorPoint(ccp(1, 0))
				numLabel:setPosition(icon:getContentSize().width - 10, 5)
				icon:addChild(numLabel, 1)

                -- 当前抽到的数量
                local curGetNum = acXwtbVoApi:getCurGetNum(itemIndex)
                G_addLb(icon, ccp(G_getW(icon)*0.5, -5), getlocal("expeditionSurplus")..(rewardCfg.limit - curGetNum).."/"..rewardCfg.limit, strSize2/iconScale, {anchorCcp=ccp(0.5,1)})

            end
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

function acXwtbRewardPreviewDialog:dispose()
	self.reward = nil
	self.layerNum = nil
	self.cellWidth = nil
	self.cellHight = nil
	self.bgSize = nil
	self.tv1 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end