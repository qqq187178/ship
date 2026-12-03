oceanExpeditionMoraleDialogTab2={}

function oceanExpeditionMoraleDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
		
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverCompetition/serverCompetitionImage.plist")
	return nc
end

function oceanExpeditionMoraleDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTopContent()
	
	return self.bgLayer
end

function oceanExpeditionMoraleDialogTab2:initTopContent()

	if self.topLayer~=nil then
		self.topLayer:removeFromParentAndCleanup(true)
		self.topLayer = nil
	end

	self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer)

    local yDiff = 10
    if G_VisibleSizeHeight>960 then
    	yDiff = 25
    end

    local startTime,endTime = oceanExpeditionVoApi:getCheerTime()

    if base.serverTime<startTime or base.serverTime>endTime then
        local blackSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
        blackSp:setContentSize(CCSizeMake(self.parent.panelLineBg:getContentSize().width,self.parent.panelLineBg:getContentSize().height))
        blackSp:setAnchorPoint(ccp(0.5,1))
        blackSp:setPosition(self.parent.panelLineBg:getPositionX(),self.parent.panelLineBg:getPositionY())
        blackSp:setTouchPriority(-(self.layerNum-1)*20-9)
        self.bgLayer:addChild(blackSp,1) 
        
        local promptLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_prompt"),G_t4,CCSizeMake(blackSp:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        promptLb:setAnchorPoint(ccp(0.5,0.5))
        promptLb:setPosition(getCenterPoint(blackSp))
        blackSp:addChild(promptLb)
    end

    startTime = G_getDataTimeStr(startTime)
    endTime = G_getDataTimeStr(endTime)
    local dateFontLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_date",{startTime,endTime}),G_t15,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    dateFontLb:setAnchorPoint(ccp(0.5,1))
    dateFontLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160-yDiff)
    self.topLayer:addChild(dateFontLb)

    local posX = 60
    local moraleDescLb = GetTTFLabelWrap(getlocal("oceanExpedition_cheer_desc"),G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    moraleDescLb:setAnchorPoint(ccp(0,1))
    moraleDescLb:setPosition(posX+25,dateFontLb:getPositionY()-dateFontLb:getContentSize().height-yDiff+5)
    self.topLayer:addChild(moraleDescLb)

    self.showData = oceanExpeditionVoApi:getCheerAllMethod(self.layerNum+1,self)
    self.tvNum = SizeOfTable(self.showData)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 135
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-380),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionMoraleDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight-6))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setPosition(ccp(self.tvBgWidth/2,self.cellHeight/2))
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local iconBg = CCSprite:createWithSpriteFrameName(cellData.iconbg)
        iconBg:setAnchorPoint(ccp(0,0.5))
        iconBg:setPosition(25,bgHeight/2)
        backSprie:addChild(iconBg)

        if cellData.icon then
            local iconSp = CCSprite:createWithSpriteFrameName(cellData.icon)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(getCenterPoint(iconBg))
            iconBg:addChild(iconSp)
  
            if cellData.iconScale then
                iconSp:setScale(cellData.iconScale)
            end
        end

        local descWidth = bgWidth - 150
        if cellData.handler then
        	descWidth = bgWidth - 300
        end
        local descLb = GetTTFLabelWrap(cellData.desc,G_t5,CCSizeMake(descWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(iconBg:getPositionX()+iconBg:getContentSize().width+10,bgHeight/2)
        backSprie:addChild(descLb) 

        if cellData.handler then
        	local function operateHandler()
                if self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
    	            if G_checkClickEnable()==false then
    	                do
    	                    return
    	                end
    	            else
    	                base.setWaitTime=G_getCurDeviceMillTime()
    	            end
    	            PlayEffect(audioCfg.mouseClick)
                    local okHandler = cellData.handler
                    if okHandler then
                        okHandler()
                    end
                end
	        end
	        local operateItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,cellData.btnStr,25)
	        operateItem:setAnchorPoint(ccp(1,0.5))
	        operateItem:setPosition(bgWidth-15,bgHeight/2)
	        operateItem:setScale(0.85)

	        local operateMenu = CCMenu:createWithItem(operateItem)
	        operateMenu:setPosition(0,0)
	        operateMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	        backSprie:addChild(operateMenu)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function oceanExpeditionMoraleDialogTab2:tick()
   
end

function oceanExpeditionMoraleDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self.topLayer = nil


	self = nil

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverCompetition/serverCompetitionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverCompetition/serverCompetitionImage.pvr.ccz")
end




