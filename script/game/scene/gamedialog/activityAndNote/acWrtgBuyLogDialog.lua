-- 万人团购购买记录的界面
acWrtgBuyLogDialog=smallDialog:new()

function acWrtgBuyLogDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acWrtgBuyLogDialog:init(layerNum,dialogSize,logList)
    self.layerNum = layerNum
    
    self.buyLog = {}
    if logList then
        self.buyLog = logList
    end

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

    -- 标题
    local tfs = G_getLS(24,20)
    local titleStr = getlocal("ac_pfzm_lb2")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    local blackBgPosY = 100

    -- 底下的黑背景
    local blackBgHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 20 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    self.tvH = blackBgHeight - 10

    self:initContent() -- 主体内容

    -- 关闭
    local menuItem=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",close,1000,getlocal("fight_close"),G_getLS(20,16))
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    menu:setTouchPriority(-(self.layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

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

function acWrtgBuyLogDialog:initContent()
    local fontSize = G_getLS(20,18)
    local noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.tvH/2 + 100), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5)})
    noDataLb:setVisible(#self.buyLog <= 0)

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgSize.width, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(self.bgSize.width/2, 0))
    self.tv:setPosition(ccp(0.5, 105))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
end

function acWrtgBuyLogDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.buyLog
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgSize.width,145)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIndex = idx + 1
        local cellData = self.buyLog[idx + 1]
        local cellHeight = 145
        -- 背景
        local cellBkg = G_addScale9Sp(cell, ccp(self.bgSize.width/2, cellHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 20, cellHeight - 10), {anchorCcp=ccp(0.5, 1)} )
        cellBkg:setOpacity(0)
        -- 标题背景
        local titleBg = G_addScale9Sp(cell, ccp(10, cellHeight), "ac_wxtm_taskTitleBg2.png", CCRect(280, 21, 1, 1), CCSizeMake(G_getW(cellBkg), 42), {anchorCcp=ccp(0, 1), childNum=1})
        -- 标题（购买次数以及花费的钻石数量）
        local gemCost = cellData[4]
        local itemNum = cellData[3]
        local titleLb = G_addWrapLb(titleBg, ccp(10, G_getH(titleBg)/2), getlocal("ac_wrtg_lb8", {gemCost, itemNum}), G_getLS(20,16), G_getW(titleBg) - 20, {anchorCcp=ccp(0, 0.5), lbType="left"})
        -- 道具图标
        local itemInfo = cellData[5]
        local itemData = FormatItem(itemInfo)[1]

        local icon, iconScale = G_getItemIcon(itemData, 80, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(10, 10))
        cellBkg:addChild(icon, 1)

        -- 数量标签
        local numLabel = GetTTFLabel("x"..FormatNumber(itemData.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)

        if itemData.type == "p" then
            G_showPropDetail2(itemData.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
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

function acWrtgBuyLogDialog:dispose()
    self.buyLog = nil
	self.layerNum = nil
	self.bgSize = nil
    self.tv = nil
    self.noDataLb = nil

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




