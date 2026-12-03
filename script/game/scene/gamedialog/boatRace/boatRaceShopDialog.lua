-- 大洋牛仔 商店
boatRaceShopDialog=commonDialog:new()

function boatRaceShopDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.requestTimes = 0
        
    spriteController:addPlist("public/acDouble112018.plist")
    spriteController:addTexture("public/acDouble112018.png")

    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")

    spriteController:addPlist("public/killRace/killRaceImage.plist")
    spriteController:addTexture("public/killRace/killRaceImage.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/boatRace/boatRaceImage1.plist")
    spriteController:addTexture("public/boatRace/boatRaceImage1.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--设置或修改每个Tab页签
function boatRaceShopDialog:resetTab()

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+35))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

--设置对话框里的tableView
function boatRaceShopDialog:initTableView()
    self.propList = boatRaceVoApi:getShopPropList()
    self.tvNum = 1
    if self.propList[1] then
        local num = SizeOfTable(self.propList[1])
        self.tvNum = self.tvNum + math.ceil(num/3)
    end

    self.tvBgWidth = G_VisibleSizeWidth-50
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,self.panelLineBg:getContentSize().height-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(25,self.panelLineBg:getPositionY()-self.panelLineBg:getContentSize().height+5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    self:refreshLeftTime()

    local coinIcon=CCSprite:createWithSpriteFrameName("boatRaceCoinIcon.png")
    coinIcon:setAnchorPoint(ccp(1,0.5))
    coinIcon:setPosition(G_VisibleSizeWidth/4,45)
    coinIcon:setScale(60/coinIcon:getContentSize().height)
    self.bgLayer:addChild(coinIcon)

    self.coinLb=GetTTFLabel(FormatNumber(boatRaceVoApi:getLeftCoin()),23)
    self.coinLb:setAnchorPoint(ccp(0,0.5))
    self.coinLb:setPosition(coinIcon:getPositionX(),coinIcon:getPositionY())
    self.bgLayer:addChild(self.coinLb)

    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(G_VisibleSizeWidth*3/4,45)
    gemIcon:setScale(50/gemIcon:getContentSize().height)
    self.bgLayer:addChild(gemIcon)

    self.gemLb=GetTTFLabel(FormatNumber(playerVoApi:getGems()),23)
    self.gemLb:setAnchorPoint(ccp(0,0.5))
    self.gemLb:setPosition(gemIcon:getPositionX(),gemIcon:getPositionY())
    self.bgLayer:addChild(self.gemLb)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tv:getPositionY()))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0,0))
    bottomForbidSp:setPosition(0,0)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    base:addNeedRefresh(self)
end

function boatRaceShopDialog:refreshLeftTime()
    if self.leftTimeLb then
        local leftTime = boatRaceVoApi:getShopLeftTime(2)
        self.leftTimeLb:setString(getlocal("boatRace_shopRefresh",{GetTimeStrForFleetSlot(leftTime)}))
        if leftTime<0 then
            self.leftTimeLb:setVisible(false)
        else
            self.leftTimeLb:setVisible(true)
        end
    end
    if self.normalLeftTimeLb then
        local leftTime = boatRaceVoApi:getShopLeftTime(1)
        self.normalLeftTimeLb:setString(getlocal("boatRace_shopRefresh",{GetTimeStrForFleetSlot(leftTime)}))
        if leftTime<0 then
            self.normalLeftTimeLb:setVisible(false)
        else
            self.normalLeftTimeLb:setVisible(true)
        end
    end
end

function boatRaceShopDialog:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.coinLb then
        self.coinLb:setString(FormatNumber(boatRaceVoApi:getLeftCoin()))
    end

    if self.gemLb then
        self.gemLb:setString(FormatNumber(playerVoApi:getGems()))
    end

    self:refreshLeftTime()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function boatRaceShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        if idx==0 then
            return CCSizeMake(self.tvBgWidth,400)
        else
            return CCSizeMake(self.tvBgWidth,250)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = self.tvBgWidth
        local cellHeight = 246

        local function addIconHandler(k,v,shopType,posX,posY)
            local bgPic
            local bgScale = 1
            local xDiff = 18
            if shopType==1 then
                bgPic = "boatRace_shopBlueBg.png"
            else
                bgPic = "boatRace_shopYellowBg.png"
            end
            local iconBgSp = CCSprite:createWithSpriteFrameName(bgPic)
            iconBgSp:setAnchorPoint(ccp(0,1))
            iconBgSp:setPosition(posX+(k-1)*(iconBgSp:getContentSize().width*bgScale+xDiff),posY)
            iconBgSp:setScale(bgScale)
            cell:addChild(iconBgSp)

            local rewardTb = FormatItem(v.get)
            local reward = rewardTb[1]

            local iconSp = G_getItemIcon(reward,100,true,self.layerNum+1)
            iconSp:setAnchorPoint(ccp(0.5,1))
            iconSp:setPosition(iconBgSp:getContentSize().width/2,iconBgSp:getContentSize().height-10)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            iconBgSp:addChild(iconSp)

            local buyTimes = boatRaceVoApi:getShopBuyTimes(shopType,v.key) 
            local leftNumLb = GetTTFLabelWrap((v.limit-buyTimes).."/"..v.limit,G_getLS(23,20),CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            leftNumLb:setAnchorPoint(ccp(0.5,1))
            leftNumLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-100)
            iconBgSp:addChild(leftNumLb)
            if (v.limit-buyTimes)<=0 then
                leftNumLb:setColor(G_ColorRed)
            end

            local numLb = GetTTFLabelWrap("x"..reward.num,G_t5,CCSizeMake(100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(iconSp:getPositionX()+50-6,leftNumLb:getPositionY()+5)
            iconBgSp:addChild(numLb,1)

            local price = v.price or v.gems
            local function buyHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function confirm()
                        local function buyHandler(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_ok_title"),28)
                                for k,v in pairs(rewardTb) do
                                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                                end
                                G_showRewardTip(rewardTb, true)
                                if v.gems then
                                    playerVoApi:setGems(playerVoApi:getGems()-v.gems)
                                end
                                self:refreshTv()
                            end
                        end
                        socketHelper:boatRaceShopBuy(buyHandler,v.key,shopType)
                    end
                    local costStr = price
                    if v.price then
                        costStr = costStr.." "..getlocal("boatRace_coinName")
                    else
                        costStr = costStr.." "..getlocal("gem")
                    end
                    local buyStr = reward.name.." x "..reward.num
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_shopPrompt",{costStr,buyStr}),nil,self.layerNum+1)
                end
            end
            local buyItem=GetButtonItem("ac_common_btn13.png","ac_common_btn14.png","ac_common_btn14.png",buyHandler,nil,getlocal("code_gift"),G_getLS(23,18))
            buyItem:setAnchorPoint(ccp(0.5,0))
            buyItem:setPosition(iconSp:getPositionX(),10)

            local cellMenu=CCMenu:createWithItem(buyItem)
            cellMenu:setPosition(0,0)
            cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            iconBgSp:addChild(cellMenu)

            local canBuy = true
            local coinPic = "boatRaceCoinIcon.png"
            local priceColor = G_ColorEquipGreen
            if v.gems then
                coinPic = "IconGold.png"
                if playerVoApi:getGems()<price then
                    canBuy = false
                    priceColor = G_ColorRed
                end
            else
                if boatRaceVoApi:getLeftCoin()<price then
                    canBuy = false
                    priceColor = G_ColorRed
                end
            end
            if (v.limit-buyTimes)<=0 then
                canBuy = false
            end

            buyItem:setEnabled(canBuy)

            local gemIcon=CCSprite:createWithSpriteFrameName(coinPic)
            gemIcon:setAnchorPoint(ccp(1,0.5))
            gemIcon:setPosition(buyItem:getPositionX()-5,buyItem:getPositionY()+buyItem:getContentSize().height+15)
            gemIcon:setScale(40/gemIcon:getContentSize().height)
            iconBgSp:addChild(gemIcon)

            local gemLb=GetTTFLabel(price,G_t4)
            gemLb:setAnchorPoint(ccp(0,0.5))
            gemLb:setPosition(gemIcon:getPositionX(),gemIcon:getPositionY())
            iconBgSp:addChild(gemLb)
            gemLb:setColor(priceColor)
        end

        if idx==0 then
            cellHeight = 400

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            local jpgBgSp =CCSprite:create("public/boatRace/boatRaceShopBg.jpg")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            jpgBgSp:setAnchorPoint(ccp(0.5,1))
            jpgBgSp:setPosition(cellWidth/2,cellHeight)
            cell:addChild(jpgBgSp)

            -- 限定商店
            local titleLb = GetTTFLabelWrap(getlocal("boatRace_shopTitle2"),G_getLS(25,16),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            titleLb:setAnchorPoint(ccp(0.5,1))
            titleLb:setPosition(cellWidth/2,cellHeight-8)
            cell:addChild(titleLb)
            
            self.leftTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(550,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            self.leftTimeLb:setAnchorPoint(ccp(0.5,1))
            self.leftTimeLb:setPosition(cellWidth/2,titleLb:getPositionY()-titleLb:getContentSize().height-3)
            self.leftTimeLb:setColor(ccc3(140,221,255))
            cell:addChild(self.leftTimeLb)
        
            if self.propList[2] then
                for k,v in pairs(self.propList[2]) do
                    addIconHandler(k,v,2,16,titleLb:getPositionY()-titleLb:getContentSize().height-40)
                end
            end

            -- 牛仔商店，写在第一行内，好算cell高度
            local shopTitleBg2 = CCSprite:createWithSpriteFrameName("ac_double112018_bkg3.png")
            shopTitleBg2:setAnchorPoint(ccp(0.5,1))
            shopTitleBg2:setPosition(cellWidth/2,jpgBgSp:getPositionY()-jpgBgSp:getContentSize().height)
            cell:addChild(shopTitleBg2)

            local shopTitleLb = GetTTFLabelWrap(getlocal("boatRace_shopTitle1"),G_getLS(25,20),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            shopTitleLb:setAnchorPoint(ccp(0.5,0.5))
            shopTitleLb:setPosition(getCenterPoint(shopTitleBg2))
            shopTitleBg2:addChild(shopTitleLb)

            self.normalLeftTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(550,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            self.normalLeftTimeLb:setAnchorPoint(ccp(0.5,1))
            self.normalLeftTimeLb:setPosition(cellWidth/2,shopTitleBg2:getPositionY()-shopTitleBg2:getContentSize().height-3)
            self.normalLeftTimeLb:setColor(ccc3(140,221,255))
            cell:addChild(self.normalLeftTimeLb)
        else
            if self.propList[1] then
                for k=1,3 do
                    local v = self.propList[1][(idx-1)*3+k]
                    if v then
                        addIconHandler(k,v,1,16,cellHeight-5)
                    end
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

function boatRaceShopDialog:tick()

    self:refreshLeftTime()

    if self.requestTimes<3 then
        local function callBack()
            if self.bgLayer and self.tv then
                self.tv:reloadData()
            end
        end
        self.requestTimes = boatRaceVoApi:checkRefreshShop(callBack,self.requestTimes)
    end
end

function boatRaceShopDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil  

    spriteController:removePlist("public/acDouble112018.plist")
    spriteController:removeTexture("public/acDouble112018.png")  

    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")

    spriteController:removePlist("public/killRace/killRaceImage.plist")
    spriteController:removeTexture("public/killRace/killRaceImage.pvr.ccz")

    spriteController:removePlist("public/boatRace/boatRaceImage1.plist")
    spriteController:removeTexture("public/boatRace/boatRaceImage1.png")
end