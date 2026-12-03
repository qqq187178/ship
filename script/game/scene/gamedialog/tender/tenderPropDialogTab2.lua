-- 补给品第2页
tenderPropDialogTab2={}

function tenderPropDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.contentBg = nil
    nc.oneRowNum = 5

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
	return nc
end

function tenderPropDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function tenderPropDialogTab2:initContent()
	
	if self.contentBg~=nil then
		self.contentBg:removeFromParentAndCleanup(true)
		self.contentBg = nil
	end

	self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,G_VisibleSizeHeight-350))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-168)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.contentBg,1)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    self.dataList = {}
    self.cellNum = {}
    self:refreshList(1)
    self:refreshList(2)
    self.tvList = {}
    self.noCellLbTb = {}
    local layerTb = {}
    for k=1,2 do
        local layerBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        layerBg:setContentSize(CCSize(bgWidth,bgHeight-55))
        layerBg:setAnchorPoint(ccp(0,0))
        layerBg:setOpacity(0)
        if k==1 then
            layerBg:setPosition(0,0)
            layerBg:setVisible(true)
        else
            layerBg:setPosition(-9999,-9999)
            layerBg:setVisible(false)
        end
        self.contentBg:addChild(layerBg)

        table.insert(layerTb,layerBg)

        local cellWidth,cellHeight = bgWidth,120
        local listTv
        local labelPosX = G_getIconSequencePosx(2,117,cellWidth/2,self.oneRowNum)
        -- 显示奖励
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(self.cellNum[k]/self.oneRowNum)
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for num=1,self.oneRowNum do
                    local cellIdx = idx*self.oneRowNum + num
                    local cellData = self.dataList[k][cellIdx]
                    if cellData then
                        if k==1 then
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
                                    tenderVoApi:showPropInfoSmallDialog(self.layerNum+1,self,cellIdx)
                                end
                            end
                            local tenderPropCfg = tenderVoApi:getPropCfg(cellData[1])
                            local iconSp = LuaCCSprite:createWithSpriteFrameName(tenderPropCfg.icon,touchIcon)
                            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                            iconSp:setPosition(labelPosX[num],cellHeight/2)
                            cell:addChild(iconSp,2)

                            local iconBgSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.iconbg)
                            iconBgSp:setPosition(iconSp:getPosition())
                            cell:addChild(iconBgSp,1)
                        else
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
                                    tenderVoApi:showMaterialInfoSmallDialog(self.layerNum+1,self.parent,cellData.key)
                                end
                            end
                            local iconSp = LuaCCSprite:createWithSpriteFrameName(cellData.pic,touchIcon)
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
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,layerBg:getContentSize().height),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(0,0)
        listTv:setMaxDisToBottomOrTop(80)
        layerBg:addChild(listTv,1)
        self.tvList[k] = listTv

        local noCellLb=GetTTFLabelWrap(getlocal("tender_prop_no_num"),25,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setPosition(CCPointMake(layerBg:getContentSize().width/2,layerBg:getContentSize().height/2))
        layerBg:addChild(noCellLb,2)
        self.noCellLbTb[k] = noCellLb
        if self.cellNum[k]>0 then
            noCellLb:setVisible(false)
        end

        if k==1 then
        	self.bagWeightLb = GetTTFLabelWrap(getlocal("tender_prop_weight",{tenderVoApi:getPropWeight().."/"..tenderVoApi:getMaxPropWeight()}),25,CCSizeMake(layerBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	        self.bagWeightLb:setPosition(CCPointMake(layerBg:getContentSize().width/2,-40))
	        layerBg:addChild(self.bagWeightLb,2)

	        local function saleHandler()
		    	PlayEffect(audioCfg.mouseClick)
                tenderVoApi:showBulkSaleDialog(self.layerNum+1)
		    end
		    local saleItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",saleHandler,nil,getlocal("bulksale"),25)
		    saleItem:setAnchorPoint(ccp(0.5,0.5))
		    saleItem:setPosition(layerBg:getContentSize().width/2,-115)
		    -- saleItem:setScale(0.85)

		    local saleMenu=CCMenu:createWithItem(saleItem)
		    saleMenu:setPosition(0,0)
		    saleMenu:setTouchPriority(-(self.layerNum-1)*20-5)
		    layerBg:addChild(saleMenu)
        else
        	self.expLb = GetTTFLabelWrap(getlocal("ownedXp",{FormatNumber(tenderVoApi:getExp())}),25,CCSizeMake(layerBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	        self.expLb:setPosition(CCPointMake(layerBg:getContentSize().width/2,-40))
	        layerBg:addChild(self.expLb,2)
        end
    end

    local tabTb = {}
    local function tabClick(tag)
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(tabTb) do
            local tabBtnLabel=tolua.cast(v:getChildByTag(11),"CCLabelTTF")
            if v:getTag()==tag then
                v:setEnabled(false)
                layerTb[k]:setPosition(0,0)
                layerTb[k]:setVisible(true)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(183,247,255))
                end
            else
                v:setEnabled(true)
                layerTb[k]:setPosition(-9999,-9999)
                layerTb[k]:setVisible(false)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(112,148,163))
                end
            end
        end
    end

    local tabItem1 = GetButtonItem4("newBigTabBtn.jpg","newBigTabBtn_donw.jpg",nil,tabClick)
    tabItem1:setAnchorPoint(ccp(0.5,1))
    tabItem1:setPosition(bgWidth/4,bgHeight-3)
    local itemScale = (bgWidth/2)/tabItem1:getContentSize().width
    tabItem1:setScaleX(itemScale)
    tabItem1:setEnabled(false)
    local titleLb=GetTTFLabelWrap(getlocal("tender_prop_name"),G_t5,CCSizeMake(tabItem1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setTag(11)
    titleLb:setPosition(ccp(tabItem1:getContentSize().width/2,tabItem1:getContentSize().height/2))
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setScaleX(1/itemScale)
    tabItem1:addChild(titleLb,6)

    local tabItem2 = GetButtonItem4("newBigTabBtn.jpg","newBigTabBtn_donw.jpg",nil,tabClick)
    tabItem2:setAnchorPoint(ccp(0.5,1))
    tabItem2:setPosition(bgWidth*3/4,bgHeight-3)
    tabItem2:setScaleX(itemScale)

    titleLb=GetTTFLabelWrap(getlocal("accessory_material"),G_t5,CCSizeMake(tabItem2:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setTag(11)
    titleLb:setPosition(ccp(tabItem2:getContentSize().width/2,tabItem2:getContentSize().height/2))
    titleLb:setScaleX(1/itemScale)
    tabItem2:addChild(titleLb,6)

    local tabMenu = CCMenu:create()
    tabMenu:addChild(tabItem1)
    tabMenu:addChild(tabItem2)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    tabMenu:setPosition(0,0)
    self.contentBg:addChild(tabMenu)

    tabItem1:setTag(1)
    tabItem2:setTag(2)
    table.insert(tabTb,tabItem1)
    table.insert(tabTb,tabItem2)

    local function refreshListener(event,data)
        if data and data.index then
            if self.bgLayer~=nil then
            	self:refreshTableView(data.index)
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tender.bag.refresh",refreshListener)
end

function tenderPropDialogTab2:refreshList(index)
    if index==1 then
        self.dataList[index] = tenderVoApi:getPropList()
        self.cellNum[index] = SizeOfTable(self.dataList[index])
    else
        self.dataList[index] = {}
        local tmpTb = {}
        tmpTb.ten = tenderVoApi:getMaterialList()
        self.dataList[index] = FormatItem(tmpTb)
        self.cellNum[index] = SizeOfTable(self.dataList[index])
    end
end

function tenderPropDialogTab2:refreshTableView(index)
    self:refreshList(index)
    if self.tvList[index] then
		self.tvList[index]:reloadData()
    end
    if self.noCellLbTb and self.noCellLbTb[index] then
	    if self.cellNum[index]<=0 then
	    	self.noCellLbTb[index]:setVisible(true)
	    else
	    	self.noCellLbTb[index]:setVisible(false)
	    end
	end
    if index==1 then
    	self.bagWeightLb:setString(getlocal("tender_prop_weight",{tenderVoApi:getPropWeight().."/"..tenderVoApi:getMaxPropWeight()}))
    else
    	self.expLb:setString(getlocal("ownedXp",{FormatNumber(tenderVoApi:getExp())}))
    end
end

function tenderPropDialogTab2:tick()
	
end

function tenderPropDialogTab2:dispose()
	eventDispatcher:removeEventListener("tender.bag.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.contentBg = nil
	self.dataList = nil
	self.cellNum = nil
	self.tvList = nil
	self.noCellLbTb = nil
	self.bagWeightLb = nil
	self.expLb = nil

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")
end