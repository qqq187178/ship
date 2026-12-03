--异星科技重置小面板
alienTechResetSmallDialog=smallDialog:new()

function alienTechResetSmallDialog:new(selectIndex,tankIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogWidth=600
	nc.dialogHeight=560
	nc.tv = nil
	nc.propTb = nil
	nc.selectIndex = selectIndex
	nc.tankIndex = tankIndex
	nc.tankId = nil
	nc.callBackHandler = nil
	-- 新军团战的plist
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
	return nc
end

function alienTechResetSmallDialog:init(layerNum,callFun)
	local treeCfg = alienTechVoApi:getTreeCfg()
	local cfg = treeCfg[self.selectIndex]
	self.tankId=cfg.desc[self.tankIndex]
	self.tankId=(tonumber(self.tankId) or tonumber(RemoveFirstChar(self.tankId)))

	self.isTouch=nil
	self.layerNum=layerNum
	self.callBackHandler = callFun
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function nilFunc()
	end
	
	local titleLb=GetTTFLabel(getlocal("alienTechReset_title"),G_t4)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
	dialogBg:addChild(titleLb,1)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	self:showContent()
	return self.dialogLayer
end

function alienTechResetSmallDialog:showContent()
	local btnMenu = CCMenu:create()
	--确定
	local function sureHandler()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local needGemsNum = alienTechVoApi:getResetCost(self.selectIndex,self.tankIndex)
		if needGemsNum>playerVoApi:getGems() then --金币不足
            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
        else
	        if self.callBackHandler~=nil then
	            self.callBackHandler(self.selectIndex,self.tankIndex)
	        end
	        self:close()
	    end
    end
    
    --取消
    local function cancleHandler()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",sureHandler,nil,getlocal("ok"),25)
    btnMenu:addChild(sureItem)


    local cancelItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,nil,getlocal("cancel"),25)
    btnMenu:addChild(cancelItem)
    
    btnMenu:alignItemsHorizontallyWithPadding(100)
    btnMenu:setPosition(ccp(self.dialogWidth/2,60))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu)

    --重置钻石消耗
    local costNum = alienTechVoApi:getResetCost(self.selectIndex,self.tankIndex)
    local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setAnchorPoint(ccp(0.5,0.5))
    goldIcon:setPosition(ccp(self.dialogWidth/2-150 ,120))
    self.bgLayer:addChild(goldIcon)

    local gemsLb=GetTTFLabel(costNum,20)
    gemsLb:setAnchorPoint(ccp(0,0.5))
    gemsLb:setPosition(ccp(goldIcon:getPositionX() + 20,120))
    self.bgLayer:addChild(gemsLb)
    gemsLb:setColor(G_ColorYellowPro)

    local needGemsNum = alienTechVoApi:getResetCost(self.selectIndex,self.tankIndex)
	if needGemsNum>playerVoApi:getGems() then --金币不足
		gemsLb:setColor(G_ColorRed)
        sureItem:setEnabled(false)
	end

    --重置返还资源
	self.propTb = alienTechVoApi:resetGetProp(self.selectIndex,self.tankIndex)

	local tvHeight,tvY = 120,180

	local function touch()
        
    end
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_reward_bg.png",CCRect(40, 40, 10, 10),touch)
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setContentSize(CCSizeMake(self.dialogWidth - 30,tvHeight+20))
    tvBg:setPosition(ccp(15,tvY-10))
    self.bgLayer:addChild(tvBg,1)

	local function tvCallBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.dialogWidth - 80,tvHeight),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(40,tvY))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(5)

    
    local bgWidth = (G_VisibleSizeWidth- (self.dialogWidth - 40))/2
    local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	rightBg:setTouchPriority(-(self.layerNum-1)*20-5)
	rightBg:setContentSize(CCSizeMake(bgWidth,tvHeight))
	rightBg:setOpacity(0)
	rightBg:setAnchorPoint(ccp(0,0))
	rightBg:setPosition(ccp(self.dialogWidth - 20,tvY))
	self.bgLayer:addChild(rightBg,4)

    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	leftBg:setTouchPriority(-(self.layerNum-1)*20-5)
	leftBg:setContentSize(CCSizeMake(bgWidth,tvHeight))
	leftBg:setOpacity(0)
	leftBg:setAnchorPoint(ccp(1,0))
	leftBg:setPosition(ccp(20,tvY))
	self.bgLayer:addChild(leftBg,5)


    --重置描述文字
    if self.tankId and tankCfg[self.tankId] then
    	local returnRatio = alienTechVoApi:resetReturnRatio() * 100
	    local desLabelY = tvY + tvHeight + 20
	    local tankName = getlocal(tankCfg[self.tankId].name)
	    local desStr = getlocal("alienTechReset_desc",{tankName,returnRatio})

		local desTv, desLabel = G_LabelTableView(CCSizeMake(self.dialogWidth-40,self.dialogHeight - tvY - tvHeight - 80),desStr,G_subTitleSize,kCCTextAlignmentLeft)
	    desTv:setPosition(ccp(20,desLabelY))
	    self.bgLayer:addChild(desTv,1)
	    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	    desTv:setMaxDisToBottomOrTop(10)
	end
end

function alienTechResetSmallDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.propTb then
			return SizeOfTable(self.propTb)
		end
		return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(120,120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local item = self.propTb[idx+1]
        if item then
        	local iconSize = 100
	        local icon, iconScale = G_getItemIcon(item, iconSize, true, self.layerNum)
	        icon:setAnchorPoint(ccp(0,0.5))
	        icon:setTouchPriority(-(self.layerNum-1)*20-3)
	        icon:setPosition(ccp(0, 60))
	        icon:setTag(idx+1)
		    cell:addChild(icon)

		    if tostring(item.name)~=getlocal("honor") then
	            local numLabel=GetTTFLabel("x"..FormatNumber(item.num),G_t11)
	            numLabel:setAnchorPoint(ccp(1,0))
	            numLabel:setPosition(iconSize - 5,15)
	            cell:addChild(numLabel,1)
	        end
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

function alienTechResetSmallDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
	self.dialogWidth=nil
	self.dialogHeight=nil
	self.tv = nil
	self.propTb = nil
	self.tankId = nil
	self.callBackHandler = nil
	self = nil
end