-- 补给品第2页
alienArmsResDialogTab2={}

function alienArmsResDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.contentBg = nil
    nc.oneRowNum = 5

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
	return nc
end

function alienArmsResDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function alienArmsResDialogTab2:initContent()
	
	if self.contentBg~=nil then
		self.contentBg:removeFromParentAndCleanup(true)
		self.contentBg = nil
	end

	self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,G_VisibleSizeHeight-200))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.contentBg,1)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    self:refreshList()

    local cellWidth,cellHeight = bgWidth,120
    local listTv
    local labelPosX = G_getIconSequencePosx(2,117,cellWidth/2,self.oneRowNum)
    -- 显示奖励
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return math.ceil(self.cellNum/self.oneRowNum)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for num=1,self.oneRowNum do
                local cellIdx = idx*self.oneRowNum + num
                local cellData = self.dataList[cellIdx]
                if cellData then
                    local function touchIcon()
                        if self and listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            print("cellData.key",cellData.key)
                        end
                    end
                    local function checkTvScroll()
                        if listTv and listTv:getIsScrolled()==true then
                            return true
                        end
                    end
                    local iconSp = G_getItemIcon(cellData,100,true,self.layerNum+1,checkTvScroll)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    iconSp:setPosition(labelPosX[num],cellHeight/2)
                    cell:addChild(iconSp,2)

                    local iconBgSp = CCSprite:createWithSpriteFrameName(cellData.iconbg)
                    iconBgSp:setPosition(iconSp:getPosition())
                    cell:addChild(iconBgSp,1)

                    local numLb = GetTTFLabel("x"..FormatNumber(cellData.num),20)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(iconSp:getContentSize().width-5,5)
                    iconSp:addChild(numLb,2)
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,self.contentBg:getContentSize().height),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,0)
    listTv:setMaxDisToBottomOrTop(80)
    self.contentBg:addChild(listTv,1)
    self.tvList = listTv

    local noCellLb=GetTTFLabelWrap(getlocal("tender_prop_no_num"),25,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noCellLb:setPosition(CCPointMake(self.contentBg:getContentSize().width/2,self.contentBg:getContentSize().height/2))
    self.contentBg:addChild(noCellLb,2)
    self.noCellLb = noCellLb
    if self.cellNum>0 then
        noCellLb:setVisible(false)
    end

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:refreshTableView()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienArms.bag.refresh",refreshListener)
end

function alienArmsResDialogTab2:refreshList()
    self.dataList = {}
    self.dataList["alienArms"] = alienArmsVoApi:getResBag()
    self.dataList = FormatItem(self.dataList)
    self.cellNum = SizeOfTable(self.dataList)
end

function alienArmsResDialogTab2:refreshTableView()
    self:refreshList()
    if self.tvList then
		self.tvList:reloadData()
    end
    if self.noCellLb then
	    if self.cellNum<=0 then
	    	self.noCellLb:setVisible(true)
	    else
	    	self.noCellLb:setVisible(false)
	    end
	end
end

function alienArmsResDialogTab2:dispose()
	eventDispatcher:removeEventListener("alienArms.bag.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.contentBg = nil
	self.dataList = nil
	self.cellNum = nil
	self.tvList = nil
	self.noCellLb = nil

	-- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")
end