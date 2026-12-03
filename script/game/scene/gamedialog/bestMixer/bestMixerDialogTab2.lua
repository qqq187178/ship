-- 极品融合器 珍品兑换
bestMixerDialogTab2={}

function bestMixerDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.propList = {}
	nc.tvNum = 0
	nc.leftTimeTb = {}
	nc.statusLbTb = {}
	nc.oneRowNum = 3

	nc.isRefreshing = false

	nc.blackBg = nil

	return nc
end

function bestMixerDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function bestMixerDialogTab2:initTableView()
	
	self.propList = bestMixerVoApi:getItemList()
	self.tvNum = SizeOfTable(self.propList)

	self.tvBgWidth = G_VisibleSizeWidth-50
	self.cellWidth = 195
	self.cellHeight = 230

	local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    topBg:setContentSize(CCSizeMake(self.tvBgWidth,140))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-175)
    topBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(topBg)

    local function showInfoHandler(hd, fn, idx)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("bestMixer_item_info7"),getlocal("bestMixer_item_info6"),getlocal("bestMixer_item_info5",{bestMixerCfg.main.buyTime/3600}),getlocal("bestMixer_item_info4",{bestMixerCfg.main.privilegeTime/3600}),getlocal("bestMixer_item_info3"),getlocal("bestMixer_item_info2",{bestMixerCfg.main.composeTime}),getlocal("bestMixer_item_info1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(25,18),nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local tipItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
    tipItem:setAnchorPoint(ccp(0.5,0.5))
    tipItem:setPosition(40,topBg:getContentSize().height/2)
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setPosition(0,0)
    tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topBg:addChild(tipMenu, 5)

    local posX = 80
    local posY = topBg:getContentSize().height/2

    local descLb = GetTTFLabelWrap(getlocal("bestMixer_shop_desc"),G_t15,CCSizeMake(topBg:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(posX,topBg:getContentSize().height-15)
    topBg:addChild(descLb)
    
    self.myDonateLb = GetTTFLabel(getlocal("sample_prop_name_974").."："..FormatNumber(bestMixerVoApi:getMyDonate()),G_t4)
    self.myDonateLb:setAnchorPoint(ccp(0,0.5))
    self.myDonateLb:setPosition(posX,posY)
    topBg:addChild(self.myDonateLb)

    self.myGemsLb = GetTTFLabel(getlocal("bestMixer_shop_gems").."："..FormatNumber(playerVoApi:getGems()),G_t4)
    self.myGemsLb:setAnchorPoint(ccp(0,0))
    self.myGemsLb:setPosition(posX,15)
    topBg:addChild(self.myGemsLb)

    local donateSp = CCSprite:createWithSpriteFrameName("alliance_donate_icon.png")
    donateSp:setAnchorPoint(ccp(0,0.5))
    donateSp:setPosition(self.myDonateLb:getPositionX()+self.myDonateLb:getContentSize().width+5,self.myDonateLb:getPositionY())
    topBg:addChild(donateSp)

    local gemSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp:setAnchorPoint(ccp(0,0.5))
    gemSp:setPosition(self.myGemsLb:getPositionX()+self.myGemsLb:getContentSize().width+2,self.myGemsLb:getPositionY()+self.myGemsLb:getContentSize().height/2)
    topBg:addChild(gemSp)

    local function recordHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
    	PlayEffect(audioCfg.mouseClick)
    	bestMixerVoApi:showItemRecordDialog(self.layerNum+1)
    end
    local recordItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",recordHandler,nil,getlocal("serverwar_point_record"),26)
    recordItem:setAnchorPoint(ccp(1,0.5))
    recordItem:setScale(0.8)
    recordItem:setPosition(topBg:getContentSize().width-25,posY)

    local recordMenu=CCMenu:createWithItem(recordItem)
    recordMenu:setPosition(0,0)
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    topBg:addChild(recordMenu)

	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
	contentBg:setContentSize(CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-175-topBg:getContentSize().height-38))
    contentBg:setAnchorPoint(ccp(0,0))
    contentBg:setIsSallow(false)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
	contentBg:setPosition(25,38)
    self.bgLayer:addChild(contentBg)

    self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.blackBg:setContentSize(contentBg:getContentSize())
    self.blackBg:setAnchorPoint(ccp(0,0))
    self.blackBg:setTouchPriority(-(self.layerNum-1)*20-5)
	self.blackBg:setPosition(-99999,38)
	self.blackBg:setVisible(false)
    self.bgLayer:addChild(self.blackBg,6)
    self:showBlackBg()

    local promptLb = GetTTFLabelWrap(getlocal("backstage8469"),G_t4,CCSizeMake(self.blackBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0.5,0.5))
    promptLb:setPosition(self.blackBg:getContentSize().width/2,self.blackBg:getContentSize().height/2)
    self.blackBg:addChild(promptLb)

	local function tvCallBack(...)
	   	return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(contentBg:getContentSize().width,contentBg:getContentSize().height),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(ccp(0,0))
	contentBg:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)

	if self.tvNum<=0 then
	    self.noRankLb = GetTTFLabelWrap(getlocal("bestMixer_item_no"),G_t4,CCSizeMake(contentBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.noRankLb:setAnchorPoint(ccp(0.5,0.5))
	    self.noRankLb:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height/2)
	    contentBg:addChild(self.noRankLb)
	end
end

function bestMixerDialogTab2:refreshTv()
	self.isRefreshing = true
	self.propList = bestMixerVoApi:getItemList()
	self.tvNum = SizeOfTable(self.propList)
	if self and self.bgLayer:isVisible()==true and self.tv then
		self.leftTimeTb = {}
		self.statusLbTb = {}
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
	self.isRefreshing = false
	if self.noRankLb then
		if self.tvNum>0 then
			self.noRankLb:setVisible(false)
		else
			self.noRankLb:setVisible(true)
		end
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bestMixerDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return math.ceil(self.tvNum/self.oneRowNum)
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.cellWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local function clickHandler(a,b,tag)
			if self and self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                 base.setWaitTime=G_getCurDeviceMillTime()
            end
			local pIdx = tag-1000
			local function closeCallBack()
				self:refreshTv()
			end
			bestMixerVoApi:showItemInfoSmallDialog(self.layerNum+1,closeCallBack,pIdx)
		end

		local iconHeight = 100
		for k=1,self.oneRowNum,1 do
			local pIdx = idx*self.oneRowNum+k
			local cellData = self.propList[pIdx]
			if cellData then
				local backSprie = LuaCCSprite:createWithSpriteFrameName("bm_icon_bg.png",clickHandler)
			    backSprie:setAnchorPoint(ccp(0.5,0.5))
			    backSprie:setTag(1000+pIdx)
			    backSprie:setIsSallow(false)
			    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
				backSprie:setPosition(self.cellWidth*(k-1)+self.cellWidth/2,self.cellHeight/2)
			    cell:addChild(backSprie,1)

			    local bgWidth = backSprie:getContentSize().width
			    local bgHeight = backSprie:getContentSize().height

			    local propData = bestMixerVoApi:getItemData(cellData[1])
			    local propConfig = bestMixerVoApi:getItemCfg(cellData[1])
			    propData = FormatItem(propData)
			    propData = propData[1]

			    local iconSp = G_getItemIcon(propData,iconHeight,nil,nil,nil,nil,nil,nil,nil,nil,iconHeight)
			    iconSp:setAnchorPoint(ccp(0.5,0.5))
			    iconSp:setPosition(bgWidth/2,bgHeight/2+10)
			    backSprie:addChild(iconSp,1)

			    local nameLb = GetTTFLabelWrap(propData.name,G_getLS(G_t5, 15),CCSizeMake(bgWidth-10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5,1))
                nameLb:setPosition(iconSp:getPositionX(), bgHeight-5)
                backSprie:addChild(nameLb,1)

			    local status,leftTime = bestMixerVoApi:getShopStatusAndLeftTime(pIdx)
			    local statusStr = getlocal("bestMixer_shop_status"..status)
			    local leftTimeLb = GetTTFLabelWrap(GetTimeStrForFleetSlot(leftTime),G_t11,CCSizeMake(bgWidth-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			    leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
			    leftTimeLb:setPosition(bgWidth/2,50)
			    backSprie:addChild(leftTimeLb,2)
			    table.insert(self.leftTimeTb,leftTimeLb)

			    local statusBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("bm_status_bg"..status..".png",CCRect(65, 12, 2, 2),function ( ) end)
			    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			    	statusBgSp:setContentSize(CCSizeMake(bgWidth-10,statusBgSp:getContentSize().height))
			    end

			    local statusLb = GetTTFLabelWrap(statusStr,G_t11,CCSizeMake(statusBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			    statusLb:setAnchorPoint(ccp(0.5,0.5))
			    statusBgSp:addChild(statusLb)
			    
			    statusBgSp:setContentSize(CCSizeMake(statusBgSp:getContentSize().width,statusLb:getContentSize().height+6))
			    statusBgSp:setAnchorPoint(ccp(0.5,0))
			    statusBgSp:setPosition(bgWidth/2,iconSp:getPositionY()-iconHeight/2)
			    backSprie:addChild(statusBgSp,2)

			    statusLb:setPosition(getCenterPoint(statusBgSp))
			    statusLb.statusFlag = status
			    table.insert(self.statusLbTb,statusLb)

			    local donateSp = CCSprite:createWithSpriteFrameName("alliance_donate_icon.png")
	            donateSp:setAnchorPoint(ccp(0,0.5))
	            donateSp:setPosition(5,20)
	            backSprie:addChild(donateSp)

			    local gemSp = CCSprite:createWithSpriteFrameName("IconGold.png")
	            gemSp:setAnchorPoint(ccp(0,0.5))
	            gemSp:setPosition(bgWidth/2+10,donateSp:getPositionY())
	            backSprie:addChild(gemSp)

	            -- 需要贡献
			    local donateLb = GetTTFLabelWrap(FormatNumber(propConfig.contriCost),20,CCSizeMake(gemSp:getPositionX()-10-donateSp:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			    donateLb:setAnchorPoint(ccp(0,0.5))
			    donateLb:setPosition(donateSp:getPositionX()+donateSp:getContentSize().width+5,donateSp:getPositionY())
			    backSprie:addChild(donateLb,2)

			    -- 需要钻石
			    local gemsLb = GetTTFLabelWrap(FormatNumber(propConfig.gemCost),20,CCSizeMake(bgWidth-gemSp:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			    gemsLb:setAnchorPoint(ccp(0,0.5))
			    gemsLb:setPosition(gemSp:getPositionX()+gemSp:getContentSize().width,donateSp:getPositionY())
			    backSprie:addChild(gemsLb,2)
			    
			end
		end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function bestMixerDialogTab2:tick()
	if self.isRefreshing==true then
		do return end
	end
	if self.leftTimeTb and self.propList then
		for k,v in pairs(self.leftTimeTb) do
			local data = self.propList[k]
			if data then
				local status,leftTime = bestMixerVoApi:getShopStatusAndLeftTime(k)
				if status==2 and leftTime<=0 then
					self:refreshTv()
					do return end
				end
				local statusStr = getlocal("bestMixer_shop_status"..status)
				v:setString(GetTimeStrForFleetSlot(leftTime))
				if self.statusLbTb and self.statusLbTb[k] then
					if status~=self.statusLbTb[k].statusFlag then
					    self.statusLbTb[k].statusFlag = status
					    self:refreshTv()
						do return end
					else
						self.statusLbTb[k]:setString(statusStr)
					end
				end
			end
		end
	end

	if self.myDonateLb then
		self.myDonateLb:setString(getlocal("sample_prop_name_974").."："..FormatNumber(bestMixerVoApi:getMyDonate()))
	end

	if self.myGemsLb then
		self.myGemsLb:setString(getlocal("bestMixer_shop_gems").."："..FormatNumber(playerVoApi:getGems()))
	end

	-- 0点核算的时候 屏蔽珍品站
	self:showBlackBg()
end

function bestMixerDialogTab2:showBlackBg()
	if self.blackBg then
		if bestMixerVoApi:checkIsLockStatus()==true then
			self.blackBg:setPositionX(25)
			self.blackBg:setVisible(true)
			self.blackBg:setOpacity(200)
		else
			self.blackBg:setPositionX(-99999)
			self.blackBg:setVisible(false)
		end
	end
end

function bestMixerDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.propList = nil
	self.tvNum = nil
	self.leftTimeTb = nil
	self.isRefreshing = nil
	self = nil
end
