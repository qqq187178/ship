-- 跨服军演 商店
crossDrillShopDialog=commonDialog:new()

function crossDrillShopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/crossDrill/crossDrillImage1")
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function crossDrillShopDialog:initTableView()
    self.panelLineBg:setVisible(false)
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    self:initContent()
    base:addNeedRefresh(self)
end

function crossDrillShopDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/crossDrill/banner/crossDrill_bannerShop.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
    self.contentBg:addChild(towerBg,1)

    local scoreSp = crossDrillVoApi:getCoinSp()
    scoreSp:setAnchorPoint(ccp(0,0.5))
    scoreSp:setPosition(G_VisibleSizeWidth-150,towerBg:getPositionY()-towerBg:getContentSize().height+60)
    scoreSp:setScale(40/scoreSp:getContentSize().height)
    self.contentBg:addChild(scoreSp,2)

    local scoreBgSp = CCSprite:createWithSpriteFrameName("crossDrill_black.png")
    scoreBgSp:setAnchorPoint(ccp(0,0.5))
    scoreBgSp:setPosition(scoreSp:getPositionX()+10,scoreSp:getPositionY())
    self.contentBg:addChild(scoreBgSp,1)

    self.scoreLb = GetTTFLabel(FormatNumber(crossDrillVoApi:getMyScore()),G_t5)
    self.scoreLb:setAnchorPoint(ccp(0,0.5))
    self.scoreLb:setPosition(scoreSp:getPositionX()+scoreSp:getContentSize().width*scoreSp:getScale()+5,scoreSp:getPositionY())
    self.contentBg:addChild(self.scoreLb,2)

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
            getlocal("crossDrill_shopInfo1"),
            getlocal("crossDrill_shopInfo2"),
            getlocal("crossDrill_shopInfo3"),
            getlocal("crossDrill_shopInfo4"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(self.contentBg:getContentSize().width-15,G_VisibleSizeHeight-125)

    local topContentBtn = CCMenu:createWithItem(infoItem)
    topContentBtn:setPosition(0,0)
    topContentBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(topContentBtn,2)

    self.endTimeLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.endTimeLb:setAnchorPoint(ccp(0.5,1))
    self.endTimeLb:setPosition(G_VisibleSizeWidth/2,towerBg:getPositionY()-towerBg:getContentSize().height)
    self.contentBg:addChild(self.endTimeLb)
    self:refreshTime()

    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 185
    self.oneRowNum = 4
    self.tvData = crossDrillVoApi:getShopPropList()
    self.tvNum = math.ceil(SizeOfTable(self.tvData) / self.oneRowNum)
    self.cellPosXTb = G_getIconSequencePosx(2,(self.cellWidth-10)/self.oneRowNum,self.cellWidth/2,self.oneRowNum)
    local posY1,posY2 = self.endTimeLb:getPositionY()-self.endTimeLb:getContentSize().height-10, 25
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,posY1-10-posY2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,posY2)
    self.contentBg:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(50)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function crossDrillShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for propIdx=1,self.oneRowNum,1 do

            local cellIdx = idx*self.oneRowNum + propIdx
            local key = "i"..cellIdx
            local cellData = self.tvData[cellIdx]

            if cellData  then

                local shopKey = cellData.iid

                local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("supplyShop_itemBg.png",CCRect(2, 2, 2, 2),function()end)
                backSprite:setAnchorPoint(ccp(0.5,0.5))
                backSprite:setPosition(self.cellPosXTb[propIdx],self.cellHeight/2)
                cell:addChild(backSprite)

                local bgWidth = backSprite:getContentSize().width
                local bgHeight = backSprite:getContentSize().height

                local propTb = FormatItem(cellData.r)
                local propItem = propTb[1]

                local function checkTvScroll()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end
                local iconHeight = 80
                local iconSize= 70
                local iconSp = G_getItemIcon(propItem,iconSize,true,self.layerNum,checkTvScroll)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(bgWidth/2,backSprite:getContentSize().height-75)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprite:addChild(iconSp)

                local leftNumLb = GetTTFLabelWrap(getlocal("ac_redbagback_lb3",{cellData.limit-crossDrillVoApi:getShopBuyTimes(shopKey),cellData.limit}),G_getLS(20,16),CCSizeMake(bgWidth-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                leftNumLb:setAnchorPoint(ccp(0.5,1))
                leftNumLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight/2)
                backSprite:addChild(leftNumLb)
                if cellData.limit-crossDrillVoApi:getShopBuyTimes(shopKey) <= 0 then
                    leftNumLb:setColor(G_ColorRed)
                end

                if propItem.type == "p" then
                    G_showPropDetail2(propItem.key,iconSp,nil,nil,self.layerNum,nil,-326)
                end

                -- 道具数量
                G_addLb(backSprite, ccp(iconSp:getPositionX()+iconSize*0.5-5, iconSp:getPositionY()-iconSize*0.5+5), "x"..propItem.num, 20, {anchorCcp=ccp(1,0)})

                local propCostValue = cellData.cost
                local function buyHandler()
                    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        -- 天梯科技处理
                        if cellData.warTech then
                            local canBuy = warTechVoApi:checkCanBuy(cellData.warTech)
                            if canBuy == false then
                                do return end
                            end
                        end

                        if cellData.limit-crossDrillVoApi:getShopBuyTimes(shopKey)<=0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),28)
                            do return end
                        end
                        local function confirmCallBack(selectNum)
                            self:refrestTv()
                            if self.scoreLb then
                                self.scoreLb:setString(FormatNumber(crossDrillVoApi:getMyScore()))
                            end
                        end
                        crossDrillVoApi:showShopBuySmallDialog(self.layerNum+2,propItem,confirmCallBack,cellData)
                    end
                end
                local buyItem = GetButtonItem6("supplyShop_btn_itemBuy.png",buyHandler)
                buyItem:setAnchorPoint(ccp(0.5,0))
                buyItem:setPosition(backSprite:getContentSize().width/2,0)

                local operatorBtn=CCMenu:createWithItem(buyItem)
                operatorBtn:setPosition(0,0)
                operatorBtn:setTouchPriority(-(self.layerNum-1)*20-3)
                backSprite:addChild(operatorBtn)

                local costSp = crossDrillVoApi:getCoinSp()
                costSp:setAnchorPoint(ccp(1,0.5))
                costSp:setPosition(buyItem:getPositionX()-5,buyItem:getPositionY()+buyItem:getContentSize().height/2)
                costSp:setScale(35/costSp:getContentSize().height)
                backSprite:addChild(costSp)
                
                local costNumLb = GetTTFLabel(FormatNumber(propCostValue),G_getLS(20,16))
                costNumLb:setAnchorPoint(ccp(0,0.5))
                costNumLb:setPosition(costSp:getPositionX()+5,costSp:getPositionY())
                backSprite:addChild(costNumLb)
                if propCostValue > crossDrillVoApi:getMyScore() then
                    costNumLb:setColor(G_ColorRed)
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

function crossDrillShopDialog:tick()
    self:refreshTime()
end

function crossDrillShopDialog:refreshTime()
    if self.endTimeLb then
        local startTime,endTime = crossDrillVoApi:getOpenTime()
        local leftTime = endTime - base.serverTime
        -- if leftTime < 0 then
            -- self:close()
        -- else
            self.endTimeLb:setString(getlocal("invader_overCd",{GetTimeStrForDayAndFleetSlot(leftTime)}))
        -- end
    end
end

function crossDrillShopDialog:refrestTv()
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function crossDrillShopDialog:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil 

    G_rp("public/crossDrill/crossDrillImage1")
    G_rp("public/supplyShop/supplyShopImages")
    G_rj("public/crossDrill/banner/crossDrill_bannerShop.jpg")
end
