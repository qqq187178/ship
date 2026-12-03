greatRouteShopDialog=commonDialog:new()

function greatRouteShopDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = nil
    nc.listTv = nil
    nc.tvNum = 0

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/nbSkill.plist")--信息条背景
    return nc
end

function greatRouteShopDialog:refreshList()
    self.showData = G_clone(greatRouteCfg.shopList)
    local tmp = 0
    for k,v in pairs(self.showData) do
        if v.rankNeed~=tmp then
            v.showTitle = true 
            tmp = v.rankNeed
        end
    end
    self.tvNum = SizeOfTable(self.showData)
end

--设置对话框里的tableView
function greatRouteShopDialog:initTableView()

    self:refreshList()

    self.myScoreLb = GetTTFLabel(getlocal("greatRoute_point")..greatRouteVoApi:getMyPoint(),G_t4)
    self.myScoreLb:setAnchorPoint(ccp(0,1))
    self.myScoreLb:setPosition(25,G_VisibleSizeHeight-105-8)
    self.bgLayer:addChild(self.myScoreLb)

    self.myScoreIcon=CCSprite:createWithSpriteFrameName("greatRoute_pointIcon.png")
    self.myScoreIcon:setAnchorPoint(ccp(0,0.5))
    self.myScoreIcon:setPosition(self.myScoreLb:getPositionX()+self.myScoreLb:getContentSize().width+10,self.myScoreLb:getPositionY()-self.myScoreLb:getContentSize().height/2)
    self.myScoreIcon:setScale(45/self.myScoreIcon:getContentSize().height)
    self.bgLayer:addChild(self.myScoreIcon)

    local rankStr = getlocal("greatRoute_alliance_rank")
    if greatRouteVoApi:getStatus()<3 then
        rankStr = rankStr..getlocal("greatRoute_shop_rankNil")
    elseif greatRouteVoApi:getMyAllianceRank()>1000 then
        rankStr = rankStr.."100+"
    else
        rankStr = rankStr..greatRouteVoApi:getMyAllianceRank()
    end
    local allianceRankLb = GetTTFLabelWrap(rankStr,G_t4,CCSizeMake(280,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    allianceRankLb:setAnchorPoint(ccp(1,1))
    allianceRankLb:setPosition(G_VisibleSizeWidth-25,self.myScoreLb:getPositionY())
    self.bgLayer:addChild(allianceRankLb)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = G_VisibleSizeHeight-135-30-self.myScoreLb:getContentSize().height
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,25)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,tvHeight+10))

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,30+tvHeight)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function greatRouteShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        if self.showData[idx+1].showTitle==true then
            return CCSizeMake(self.tvBgWidth,self.cellHeight+50)
        else
            return CCSizeMake(self.tvBgWidth,self.cellHeight)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local shelfId = "i"..(idx+1)
        local shelfData = self.showData[idx+1]
        if shelfData then

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),function ()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth-8,self.cellHeight-6))
            backSprie:setOpacity(150)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(4,6))
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            if shelfData.showTitle==true then
                local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
                titleBg:setAnchorPoint(ccp(0,0))
                titleBg:setPosition(4,backSprie:getPositionY()+backSprie:getContentSize().height+5)
                cell:addChild(titleBg)
                
                local rankNeedStr = getlocal("greatRoute_shop_rank",{shelfData.rankNeed})
                if shelfData.rankNeed==0 then
                    rankNeedStr = getlocal("greatRoute_shop_rankNew")
                end
                local title1Lb = GetTTFLabelWrap(rankNeedStr, G_t5, CCSizeMake(bgWidth-50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                title1Lb:setAnchorPoint(ccp(0, 0.5))
                title1Lb:setPosition(20, titleBg:getContentSize().height/2)
                titleBg:addChild(title1Lb)
            end

            local propData = shelfData.get
            local propData1 = FormatItem(propData)
            propData = propData1[1]
            -- 货品icon
            local propIcon=propData.pic
            -- 货品名称
            local namestr=propData.name
            -- 货品数量
            local propNum=propData.num

            local propSp=G_getItemIcon(propData,80)
            local iconScale = 80/propSp:getContentSize().width
            propSp:setScale(iconScale)
            propSp:setAnchorPoint(ccp(0,0.5))
            propSp:setPosition(ccp(10,bgHeight*0.5))
            backSprie:addChild(propSp)

            local strPosx = 95
            -- 名称
            local lbName=GetTTFLabelWrap(namestr,G_t5,CCSizeMake(bgWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
            lbName:setAnchorPoint(ccp(0,0.5))
            lbName:setPosition(strPosx,bgHeight-30)
            backSprie:addChild(lbName)

            local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
            local descLb = GetTTFLabelWrap(getlocal(propData.desc),20,CCSizeMake(bgWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(strPosx,descMaxH*0.5)
            backSprie:addChild(descLb,2)
            descLb:setColor(G_subTitleColor)

            if descLb:getContentSize().height > descMaxH then
                lbName:setPosition(strPosx,lbName:getPositionY()+10)
                descLb:setPosition(strPosx,descMaxH * 0.5+10)
                descLb:setFontSize(18)
            end

            -- 兑换方法
            local function exchange()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if greatRouteVoApi:getStatus()~=3 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8492"),28)
                        do return end
                    end
                    if(shelfData.rankNeed>0 and greatRouteVoApi:getMyAllianceRank()>shelfData.rankNeed)then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_2"),28)
                        do return end
                    end
                    if(greatRouteVoApi:getMyPoint()<shelfData.scoreCost)then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_1"),28)
                        do return end
                    end
                    local leftNum = shelfData.limit-greatRouteVoApi:getShopBuyNum(shelfId)
                    if leftNum<=0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                        do return end
                    end
                    local function sureToBuyHandler(buyNum)
                        local function okHandler()
                            local function buyCallback()
                                for k,v in pairs(propData1) do
                                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                                end
                                G_showRewardTip(propData1)
                                if self.myScoreLb then
                                    self.myScoreLb:setString(getlocal("greatRoute_point")..greatRouteVoApi:getMyPoint())
                                    if self.myScoreIcon then
                                        self.myScoreIcon:setPositionX(self.myScoreLb:getPositionX()+self.myScoreLb:getContentSize().width+10)
                                    end
                                end
                                if self.listTv then
                                    self.listTv:reloadData()
                                end
                            end
                            greatRouteVoApi:requestShopBuy(buyCallback,shelfId,buyNum,shelfData.scoreCost*buyNum)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("greatRoute_shop_buy_prompt",{shelfData.scoreCost*buyNum}),nil,self.layerNum+1)
                    end
                    -- 可以批量购买
                    if shelfData.bulkbuy==1 then
                        local costTb = {}
                        costTb["serverwar_point"]=shelfData.scoreCost
                        smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,propData,costTb,sureToBuyHandler,leftNum,nil,getlocal("buy"))
                    else
                        sureToBuyHandler(1)
                    end
                end
            end
            local exchangeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",exchange,nil,nil,28)
            local btnScale = 0.72
            exchangeItem:setScale(btnScale)
            local exchangeBtn=CCMenu:createWithItem(exchangeItem)
            exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            exchangeBtn:setPosition(ccp(bgWidth - exchangeItem:getContentSize().width*0.5*btnScale - 10,bgHeight/3))
            backSprie:addChild(exchangeBtn)

            local priceIcon=CCSprite:createWithSpriteFrameName("greatRoute_pointIcon.png")
            priceIcon:setScale((35/priceIcon:getContentSize().width)/btnScale)
            exchangeItem:addChild(priceIcon)
            local priceLb=GetTTFLabel(FormatNumber(shelfData.scoreCost),20)
            if(greatRouteVoApi:getMyPoint()<shelfData.scoreCost)then
                priceLb:setColor(G_ColorRed)
            end
            priceLb:setAnchorPoint(ccp(0,0.5))
            exchangeItem:addChild(priceLb)
            priceIcon:setPosition(exchangeItem:getContentSize().width/2-40,exchangeItem:getContentSize().height/2)
            priceLb:setPosition(exchangeItem:getContentSize().width/2-11,priceIcon:getPositionY())
            priceLb:setScale(1/btnScale)

            local leftNum = shelfData.limit-greatRouteVoApi:getShopBuyNum(shelfId)
            if shelfData.limit<=0 then
                leftNum = getlocal("infinity")
            end
            local leftNumLb = GetTTFLabelWrap(getlocal("aw_stone_shop_left",{leftNum}),G_t5,CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            leftNumLb:setAnchorPoint(ccp(0.5,0.5))
            leftNumLb:setPosition(exchangeBtn:getPositionX(),bgHeight*2/3+10)
            backSprie:addChild(leftNumLb)
            if type(leftNum)=="number" and leftNum<=0 then
                leftNumLb:setColor(G_ColorRedFlower)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function greatRouteShopDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function greatRouteShopDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    G_displayAllCommonDialog()

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/nbSkill.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/nbSkill.pvr.ccz")
end