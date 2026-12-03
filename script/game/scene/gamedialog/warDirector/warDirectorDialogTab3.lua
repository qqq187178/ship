-- 战争指挥部 第3页 战争储备
warDirectorDialogTab3={}

function warDirectorDialogTab3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function warDirectorDialogTab3:dispose()

    eventDispatcher:removeEventListener("warDirector.prop.refresh",self.refreshListener)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function warDirectorDialogTab3:refreshData()
    local list = warDirectorVoApi:getBagList()
    self.bagList = {}
    for k,v in pairs(list) do
        table.insert(self.bagList,k)
    end
    local tb = {f=1,b=2,c=3,r=4}
    local function sortAsc(a, b)
        local eTypeA = string.sub(a,1,1)
        local eTypeB = string.sub(b,1,1)
        local idA = tonumber(string.sub(a,2))
        local idB = tonumber(string.sub(b,2))
        if tb[eTypeA]==tb[eTypeB] then
            return idA>=idB
        else
            return tb[eTypeA]>=tb[eTypeB]
        end
    end
    table.sort(self.bagList,sortAsc)
end

function warDirectorDialogTab3:refreshTv()
    self:refreshData()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function warDirectorDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/warDirector/warDirect_bagBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(topBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
        	getlocal("warDirect_bagInfo1"),
            getlocal("warDirect_bagInfo2"),
            getlocal("warDirect_bagInfo3",{warDirectorCfg.main.rechargeNum,warDirectorCfg.main.buyLimit}),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-20,G_VisibleSizeHeight-200)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,5)

    local posY,posY1 = self:initContent()
    topBg:setScale((topBg:getPositionY()-posY1)/topBg:getContentSize().height)

    self.cellWidth = G_VisibleSizeWidth-40
	self.cellHeight = 120
    self.oneRowNum = 5
    self.tvNum = 8
    self:refreshData()

	local function tvCallBack(...)
	   	return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(tvCallBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,posY-25),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(20,25)
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:refreshTv()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("warDirector.prop.refresh",refreshListener)
    
	return self.bgLayer
end

function warDirectorDialogTab3:initContent()

	if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

	local titleBg = CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-169)
    self.contentBg:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("warDirect_bagTitle"),G_getLS(23,18),CCSizeMake(270,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(getCenterPoint(titleBg))
    titleBg:addChild(titleLb)

    local topDescLb = GetTTFLabelWrap(getlocal("warDirect_bagTopDesc",{warDirectorCfg.main.rechargeNum,warDirectorCfg.main.buyLimit}),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0,1))
    topDescLb:setPosition(25,titleBg:getPositionY()-titleBg:getContentSize().height-20)
    self.contentBg:addChild(topDescLb)

    local hasRechargeLb = GetTTFLabelWrap(getlocal("warDirect_recharge",{warDirectorVoApi:getWeekRecharge(),warDirectorCfg.main.rechargeNum}),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    hasRechargeLb:setAnchorPoint(ccp(0,1))
    hasRechargeLb:setPosition(topDescLb:getPositionX(),topDescLb:getPositionY()-topDescLb:getContentSize().height-20)
    self.contentBg:addChild(hasRechargeLb)

    local showReward = FormatItem(warDirectorCfg.main.starGift)
    local showNum = SizeOfTable(showReward)
    local posXTb = G_getIconSequencePosx(1,100,topDescLb:getPositionX(),showNum)
    local posY = hasRechargeLb:getPositionY()-hasRechargeLb:getContentSize().height-20
    for k,v in pairs(showReward) do
    	local iconSp = G_getItemIcon(v,80,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(posXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(iconSp)
    end

    local function getBtnStr( ... )
        local btnStr = getlocal("daily_scene_get")
        local canRewardTime = math.floor(warDirectorVoApi:getWeekRecharge()/warDirectorCfg.main.rechargeNum)
        if (warDirectorCfg.main.buyLimit-warDirectorVoApi:getWeekRewardTimes())<=0 then
            btnStr = getlocal("activity_jinjiezhuangbei_2")
        elseif canRewardTime<=warDirectorVoApi:getWeekRewardTimes() then
            btnStr = getlocal("recharge")
        end
        return btnStr
    end

    local canRewardTime = math.floor(warDirectorVoApi:getWeekRecharge()/warDirectorCfg.main.rechargeNum) - warDirectorVoApi:getWeekRewardTimes()
    local rewardItem
    local hasRewardLb
    local function rewardHandler()
        PlayEffect(audioCfg.mouseClick)
        local function rewardCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then

                -- 打点领了多少次
                G_dadian2("warDirect_weekReward_times",canRewardTime)

                if self.bgLayer then
                    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    local reward = G_clone(warDirectorCfg.main.starGift)
                    reward = FormatItem(reward)
                    for k,v in pairs(reward) do
                        v.num = v.num * canRewardTime
                        if v.type~="wardirect" then
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                        end
                    end
                    G_showRewardTip(reward,true)

                    local hasRewardTimes = warDirectorVoApi:getWeekRewardTimes()
                    if hasRewardLb then
                        hasRewardLb:setString((warDirectorCfg.main.buyLimit-hasRewardTimes).."/"..warDirectorCfg.main.buyLimit)
                    end
                    if hasRewardTimes>=warDirectorCfg.main.buyLimit then
                        if hasRewardLb then
                            hasRewardLb:setColor(G_ColorRedFlower)
                        end
                        if rewardItem then
                            rewardItem:setEnabled(false)
                        end
                    end
                    if rewardItem then
                        local btnLb = tolua.cast(rewardItem:getChildByTag(13),"CCLabelTTF")
                        btnLb:setString(getBtnStr())
                    end
                    self:refreshTv()
                end
            end
        end
        if canRewardTime>0 then
            socketHelper:warDirectorWeekReward(rewardCallBack)
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end
    rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rewardHandler,nil,getBtnStr(),G_getLS(25,18),13)
    rewardItem:setAnchorPoint(ccp(1,0.5))
    rewardItem:setPosition(G_VisibleSizeWidth-25,posY-40)
    rewardItem:setScale(0.9)

    local btnMenu = CCMenu:createWithItem(rewardItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu,5)

    local hasRewardTimes = warDirectorVoApi:getWeekRewardTimes()
    hasRewardLb = GetTTFLabelWrap((warDirectorCfg.main.buyLimit-hasRewardTimes).."/"..warDirectorCfg.main.buyLimit,G_getLS(22,18),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    hasRewardLb:setAnchorPoint(ccp(0.5,0))
    hasRewardLb:setPosition(rewardItem:getPositionX()-rewardItem:getContentSize().width/2*rewardItem:getScale(),rewardItem:getPositionY()+rewardItem:getContentSize().height/2*rewardItem:getScale()+7)
    self.contentBg:addChild(hasRewardLb)

    if (warDirectorCfg.main.buyLimit-hasRewardTimes)<=0 then
        hasRewardLb:setColor(G_ColorRedFlower)
        rewardItem:setEnabled(false)
    end

    posY = posY - 105

    local resetLb = GetTTFLabelWrap(getlocal("warDirect_resetRecharge"),G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    resetLb:setAnchorPoint(ccp(0,1))
    resetLb:setPosition(topDescLb:getPositionX(),posY)
    self.contentBg:addChild(resetLb)

    posY = posY - resetLb:getContentSize().height - 20

    self.leftTimeLb = GetTTFLabelWrap(getlocal("boatRace_shopRefresh",{GetTimeStrForFleetSlot(warDirectorVoApi:getWeekResetLeftTime())}),G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.leftTimeLb:setAnchorPoint(ccp(0,1))
    self.leftTimeLb:setPosition(topDescLb:getPositionX(),posY)
    self.contentBg:addChild(self.leftTimeLb)

    posY = posY - self.leftTimeLb:getContentSize().height - 20

    local bagTitleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    bagTitleBg:setAnchorPoint(ccp(0.5,1))
    bagTitleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(bagTitleBg)

    local bagTitleLb = GetTTFLabelWrap(getlocal("sample_build_name_10"),G_getLS(23,18),CCSizeMake(270,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    bagTitleLb:setAnchorPoint(ccp(0.5,0.5))
    bagTitleLb:setPosition(bagTitleBg:getContentSize().width/2,bagTitleBg:getContentSize().height/2+3)
    bagTitleBg:addChild(bagTitleLb)

    return (bagTitleBg:getPositionY()-bagTitleBg:getContentSize().height-10),posY
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warDirectorDialogTab3:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		for k=1,self.oneRowNum do

			local cellBg = CCSprite:createWithSpriteFrameName("warDirect_bagCellBg.png")
			cellBg:setAnchorPoint(ccp(0,0.5))
			cellBg:setPosition(10+(k-1)*self.cellHeight,self.cellHeight/2)
			cell:addChild(cellBg)

			local bgWidth = cellBg:getContentSize().width
			local bgHeight = cellBg:getContentSize().height

			local index = idx*self.oneRowNum + k
			local itemKey = self.bagList[index]
			if itemKey then

                local item = {wardirect={ [""..itemKey]=warDirectorVoApi:getPropNumFromBag(itemKey) }}
                item = FormatItem(item)
                item = item[1]
                if item.eType=="f" then
                    item.showDecompose = true 
                end
                local function clickHandler()
                    if self and self.tv and self.tv:getIsScrolled()==true then
                        return false
                    end
                end
				local itemIcon = G_getItemIcon(item,90,true,self.layerNum+1,clickHandler,nil,nil,nil,nil,true,nil,20,nil,true,1)
                itemIcon:setAnchorPoint(ccp(0.5,0.5))
                itemIcon:setPosition(getCenterPoint(cellBg))
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                cellBg:addChild(itemIcon)

			end
		end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end


function warDirectorDialogTab3:tick()
    if self.leftTimeLb then
        self.leftTimeLb:setString(getlocal("boatRace_shopRefresh",{GetTimeStrForFleetSlot(warDirectorVoApi:getWeekResetLeftTime())}))
    end
    if warDirectorVoApi:checkWeekNeedReset()==true then
        local function initCallBack()
            self:initContent()
        end
        warDirectorVoApi:requestInitData(initCallBack)
    end
end
