--战略回馈页面1
acZlhkTab1={}

function acZlhkTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    self.shopList = nil
    self.tv = nil

    return nc
end

function acZlhkTab1:init(layerNum,parent)
    local vo=acZlhkVoApi:getAcVo()
    if vo and vo.version then
        self.version = vo.version
    end
    if self.version==7 then
        self.version=1
    elseif self.version==8 then
        self.version=4
    elseif self.version==9 then
        self.version=6
    end

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    local function callback()
         
    end
    local startY = G_VisibleSizeHeight - 160
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mainBg=LuaCCSprite:createWithFileName("public/acZlhk/acZlhk_topBg.jpg",callback)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBg:setAnchorPoint(ccp(0.5,1))
    mainBg:setPosition(G_VisibleSizeWidth*0.5, startY)
    self.bgLayer:addChild(mainBg)
    mainBg:setTouchPriority(-(self.layerNum-1)*20-4)

    local bkgW=mainBg:getContentSize().width
    local bkgH=mainBg:getContentSize().height
    local fontSize = G_getLS(20,18)

    local timeLb=GetTTFLabel(acZlhkVoApi:getTimeStr(),fontSize)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    timeLb:setPosition(418, bkgH - 35)
    mainBg:addChild(timeLb)
    timeLb:setColor(G_ColorBlue)

    local lbLineSp = CCSprite:createWithSpriteFrameName("acZlhk_line.png")
    lbLineSp:setAnchorPoint(ccp(0.5,0.5))
    lbLineSp:setPosition(timeLb:getPositionX(),bkgH - 52)
    mainBg:addChild(lbLineSp)

    local goldCost = 0
    local needGold = 999999
    local gold = 0
    local pre = 0
    local params = acZlhkVoApi:getGemCostParmas()
    if params then
        goldCost = params[1]
        needGold = params[2]
        gold = params[3]
        pre = params[4]
    end
    
    local vo=acZlhkVoApi:getAcVo()
    local desLabel
    if self.version==1 then
        desLabel = G_LabelTableView(CCSizeMake(328,90),getlocal("ac_zlhk_tab1_desc",{needGold}),fontSize,kCCTextAlignmentLeft)
    elseif self.version>1 then
        desLabel = G_LabelTableView(CCSizeMake(328,90),getlocal("ac_zlhk_tab1_desc_v"..self.version,{needGold}),fontSize,kCCTextAlignmentLeft)
    end
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(254, 117))
    mainBg:addChild(desLabel)


    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local sd=smallDialog:new()
        local tabStr
        if self.version ~= nil and self.version == 1 then
            tabStr = {"\n",getlocal("ac_zlhk_tab1_tip3"),"\n",getlocal("ac_zlhk_tab1_tip2"),"\n",getlocal("ac_zlhk_tab1_tip1"),"\n"}
        elseif self.version and self.version > 1 then
            tabStr = {"\n",getlocal("ac_zlhk_tab1_tip3_v"..self.version),"\n",getlocal("ac_zlhk_tab1_tip2_v"..self.version),"\n",getlocal("ac_zlhk_tab1_tip1_v"..self.version,{vo.cfg.costNeed}),"\n"}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 50, bkgH - 25))
    mainBg:addChild(menuDesc)

    local lineSp = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(G_VisibleSizeWidth*0.5,0)
    mainBg:addChild(lineSp)

    startY = startY - mainBg:getContentSize().height + 55

    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth*0.5,startY),21,22,gold.."/"..needGold,"acPjdhk_bar2.png", "acPjdhk_bar1.png",23,nil,nil,nil,fontSize)
    local goldCostedBar = tolua.cast(self.bgLayer:getChildByTag(21),"CCProgressTimer")
    goldCostedBar:setPercentage(pre)

    local giftX = G_VisibleSizeWidth - 80
    local function getReward( ... )
        PlayEffect(audioCfg.mouseClick)
        if acZlhkVoApi:checkIsRankRewardTime() == true then
            if self.version ~= nil and self.version == 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
            elseif self.version and self.version > 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward_v"..self.version),30)
            end
            do return end
        end
        local params = acZlhkVoApi:getGemCostParmas()
        if params == nil then
            do return end
        end

        local rewardCfg = acZlhkVoApi:getCostGift()
        local awardTab=FormatItem(rewardCfg,true)
        local btnStr = getlocal("ok")
        if params and params[3] >= params[2] then
            btnStr = getlocal("daily_scene_get")
        end
        local sDialog

        local function successCallBack()
            self:update()
        end
        
        local function gotoGetReward()
            acZlhkVoApi:getGemReward(successCallBack)
            if sDialog then
                sDialog:close()
                sDialog = nil
            end
        end
        if self.version ~= nil and self.version == 1 then
            sDialog = smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("ac_zlhk_costRewardTip",{params[2]})},G_t5,awardTab,nil,btnStr,gotoGetReward) 
        elseif self.version and self.version > 1 then
            sDialog = smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("ac_zlhk_costRewardTip_v"..self.version,{params[2]})},G_t5,awardTab,nil,btnStr,gotoGetReward) 
        end
    end
    local giftBox = LuaCCSprite:createWithSpriteFrameName("acZlhk_boxIcon.png",getReward)
    local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(ccp(giftX,startY))
    self.bgLayer:addChild(lightSp,1)
    lightSp:setScale(giftBox:getContentSize().width/lightSp:getContentSize().width)
    lightSp:setTag(11)
    lightSp:setVisible(false)

    local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    lightSp1:setAnchorPoint(ccp(0.5,0.5))
    lightSp1:setPosition(ccp(giftX,startY))
    self.bgLayer:addChild(lightSp1,2)
    lightSp1:setScale(giftBox:getContentSize().width/lightSp1:getContentSize().width)
    lightSp1:setTag(12)
    lightSp1:setVisible(false)
    giftBox = LuaCCSprite:createWithSpriteFrameName("acZlhk_boxIcon.png",getReward)
    giftBox:setAnchorPoint(ccp(0.5,0.5))
    giftBox:setPosition(ccp(giftX, startY))
    giftBox:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(giftBox,3)
    giftBox:setTag(13)
    if gold >= needGold and acZlhkVoApi:checkIsRankRewardTime() == false then
        lightSp:setVisible(true)
        lightSp1:setVisible(true)
        self:addGiftFlicker(giftBox,lightSp,lightSp1)
    end

    local spaceW = G_VisibleSizeWidth-240

    local goldCostedLb=GetTTFLabelWrap(getlocal("ac_zlhk_costGold",{goldCost}),fontSize,CCSizeMake(spaceW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    goldCostedLb:setAnchorPoint(ccp(0,1))
    goldCostedLb:setPosition(ccp(G_VisibleSizeWidth * 0.5 -  203,startY-15))
    self.bgLayer:addChild(goldCostedLb)
    goldCostedLb:setTag(20)

    startY = startY - 55

    self.shopList = acZlhkVoApi:getShopList()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,startY - 40),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    return self.bgLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acZlhkTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.shopList then
            return  math.ceil(SizeOfTable(self.shopList)/3)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,250)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local tw = G_VisibleSizeWidth - 40
        local posTb={tw*0.18,tw*0.5,tw*0.82}
        local showIndex
        for i=1,3 do
            showIndex = idx * 3 + i
            if showIndex <= SizeOfTable(self.shopList) then
                local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
                cellSp:setAnchorPoint(ccp(0.5,0))
                cellSp:setPosition(posTb[i],0)
                cell:addChild(cellSp)
                self:initCell(cellSp,showIndex)
            end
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

function acZlhkTab1:initCell(cellSp,idx)
    local shopCfg = self.shopList[idx]
    if shopCfg and shopCfg.r then
        local reward = FormatItem(shopCfg.r)
        local showItem
        for k,v in pairs(reward) do
            if v then
                showItem = v
            end
        end

        local canBuyNum= math.max(0,shopCfg.limit - acZlhkVoApi:getShopItemBuyNum(shopCfg.index))
        local zheNum=math.ceil((shopCfg.price - shopCfg.value)/shopCfg.price *100)
        
        local posX = cellSp:getContentSize().width*0.5
        local fontSize = 20

        local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,shopCfg.limit}),fontSize)
        lastNumLb:setAnchorPoint(ccp(0.5,0))
        lastNumLb:setPosition(posX,cellSp:getContentSize().height-35)
        cellSp:addChild(lastNumLb)

        local function touch(tag,object)
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if acZlhkVoApi:checkIsRankRewardTime() == true then
                    if self.version ~= nil and self.version == 1 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
                    elseif self.version and self.version > 1 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward_v"..self.version),30)
                    end
                    do return end
                end
                local shopCfg = self.shopList[tag]
                if shopCfg == nil then
                    do return end
                end
                local leftNum = math.max(0,shopCfg.limit - acZlhkVoApi:getShopItemBuyNum(shopCfg.index))
                if leftNum==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                    do return end
                end
                -- 货币不足
                if playerVoApi:getGems()<shopCfg.value then
                    GemsNotEnoughDialog(nil,nil,shopCfg.value-playerVoApi:getGems(),self.layerNum+2,shopCfg.value)
                    do return end
                end
                -- local maxBuyNum = math.min(99,leftNum)
                local maxBuyNum = leftNum
                local reward = FormatItem(shopCfg.r)
                local buyItem
                for k,v in pairs(reward) do
                    if v then
                        buyItem = v
                    end
                end
                local function sureToBuy(buyNum)
                    local totalCost = shopCfg.value * buyNum
                    -- 货币不足
                    if playerVoApi:getGems()<totalCost then
                        GemsNotEnoughDialog(nil,nil,totalCost-playerVoApi:getGems(),self.layerNum+2,totalCost)
                        do return end
                    end

                    local function buyCallBack()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{buyItem.name}),30)
                        self:update()
                    end
                    acZlhkVoApi:buy(shopCfg.index,buyNum,buyCallBack)
                end

                local costTb = {}
                costTb["gem"] = shopCfg.value
                smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)
            end
        end
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local icon, iconScale = G_getItemIcon(showItem, 80, true, self.layerNum,checkTvScroll)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(posX,lastNumLb:getPositionY())
        cellSp:addChild(icon,1)

        if showItem.type=="p" then
            G_showPropDetail2(showItem.key,icon,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-3)--宝箱
        end

        local picNumsStr = GetTTFLabel("x"..showItem.num,fontSize)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(ccp(posX+40,icon:getPositionY()-80))
        cellSp:addChild(picNumsStr,2)

        local costStr2 = GetTTFLabel(shopCfg.value,fontSize)
        costStr2:setAnchorPoint(ccp(0,0.5))
        costStr2:setPosition(posX-10,78)
        cellSp:addChild(costStr2)
        costStr2:setColor(G_ColorGreenLine)

        local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon2:setScale(1.2)
        goldIcon2:setAnchorPoint(ccp(1,0.5))
        goldIcon2:setPosition(costStr2:getPositionX(),costStr2:getPositionY())
        cellSp:addChild(goldIcon2)

        local btnLb = getlocal("buy")
        if canBuyNum < 1 then
            if self.version ~= nil and self.version == 1 then
                btnLb =  getlocal("ac_zlhk_sellOut")
            elseif self.version and self.version > 1 then
                btnLb =  getlocal("ac_zlhk_sellOut_v"..self.version)
            end
        end
        local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx,btnLb,fontSize)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        local btn1=CCMenu:createWithItem(btnItem1)
        btn1:setTouchPriority(-(self.layerNum-1)*20-2)
        btn1:setPosition(ccp(posX,8))
        cellSp:addChild(btn1)

        if canBuyNum<1 then
            btnItem1:setEnabled(false)
        end

        if zheNum>0 then
            local costStr = GetTTFLabel(shopCfg.price,fontSize)
            costStr:setAnchorPoint(ccp(0,0.5))
            costStr:setPosition(posX-10,103)
            cellSp:addChild(costStr,1)
            costStr:setColor(G_ColorRed)

            local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
            goldIcon:setAnchorPoint(ccp(1,0.5))
            goldIcon:setPosition(costStr:getPositionX(),costStr:getPositionY())
            cellSp:addChild(goldIcon,1)

            local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
            rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
            rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
            rline:setAnchorPoint(ccp(0,0.5))
            cellSp:addChild(rline)

            local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
            sellIcon:setPosition(0,cellSp:getContentSize().height)
            sellIcon:ignoreAnchorPointForPosition(false)
            sellIcon:setAnchorPoint(ccp(0,1))
            cellSp:addChild(sellIcon,10)

            local saleNumStr = GetTTFLabel("-"..zheNum.."%",fontSize)
            saleNumStr:setAnchorPoint(ccp(0.5,0.5))
            saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
            saleNumStr:setRotation(-45)
            sellIcon:addChild(saleNumStr)
        else
            costStr2:setPositionY(90)
            goldIcon2:setPositionY(costStr2:getPositionY())
        end
    end
end

function acZlhkTab1:update()
    local goldCost = 0
    local needGold = 999999
    local gold = 0
    local pre = 0
    local params = acZlhkVoApi:getGemCostParmas()
    if params then
        goldCost = params[1]
        needGold = params[2]
        gold = params[3]
        pre = params[4]
    end

    local goldCostedLb = tolua.cast(self.bgLayer:getChildByTag(20),"CCLabelTTF")
    if goldCostedLb then
        goldCostedLb:setString(getlocal("ac_zlhk_costGold",{goldCost}))
    end
    local goldCostedBar = tolua.cast(self.bgLayer:getChildByTag(21),"CCProgressTimer")
    if goldCostedBar then
        goldCostedBar:setPercentage(pre)
        local goldCostedBarLb = tolua.cast(goldCostedBar:getChildByTag(22),"CCLabelTTF")
        if goldCostedBarLb then
            goldCostedBarLb:setString(gold.."/"..needGold)
        end
    end
    local giftBox = tolua.cast(self.bgLayer:getChildByTag(13),"CCSprite")
    local lightSp = tolua.cast(self.bgLayer:getChildByTag(11),"CCSprite")
    local lightSp1 = tolua.cast(self.bgLayer:getChildByTag(12),"CCSprite")
    if giftBox and lightSp and lightSp1 then
        giftBox:stopAllActions()
        lightSp:stopAllActions()
        lightSp1:stopAllActions()
        if gold >= needGold and acZlhkVoApi:checkIsRankRewardTime() == false then
            lightSp:setVisible(true)
            lightSp1:setVisible(true)
            self:addGiftFlicker(giftBox,lightSp,lightSp1)
        else
            lightSp:setVisible(false)
            lightSp1:setVisible(false)
        end
    end

    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZlhkTab1:addGiftFlicker(giftBox,lightSp,lightSp1)
    local acRotate = CCRotateBy:create(1,90)
    local acForever = CCRepeatForever:create(acRotate)
    lightSp:runAction(acForever)

    local acRotate1 = CCRotateBy:create(1,-90)
    local acForever1 = CCRepeatForever:create(acRotate1)
    lightSp1:runAction(acForever1)

    local time = 0.1
    local rotate1=CCRotateTo:create(time, 30)
    local rotate2=CCRotateTo:create(time, -30)
    local rotate3=CCRotateTo:create(time, 20)
    local rotate4=CCRotateTo:create(time, -20)
    local rotate5=CCRotateTo:create(time, 0)
    local delay=CCDelayTime:create(1)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    giftBox:runAction(repeatForever)
end

function acZlhkTab1:dispose()
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    self.shopList = nil
    self.tv = nil
end


