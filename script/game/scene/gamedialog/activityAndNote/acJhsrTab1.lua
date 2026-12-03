acJhsrTab1 = commonDialog:new()

function acJhsrTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.data = {}
    
    return nc
end

function acJhsrTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acJhsrTab1:initTableView()
    local vo=acJhsrVoApi:getAcVo()
    local acVo = acJhsrVoApi:getAcVo()

    local addH=0
    if G_isIphone5()==true or G_isIphoneX()==true then
        addH=35
    end

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,109))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY((120+addH) / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel").."\n"..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 190))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65+addH), getlocal("ac_jhsr_desc1"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275-addH))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("ac_jhsr_tb1_info3"), " ", getlocal("ac_jhsr_tb1_info2"), " ", getlocal("ac_jhsr_tb1_info1")}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 55, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)

    local bkg_desc2=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    bkg_desc2:setContentSize(CCSizeMake(580,60))
    bkg_desc2:setPosition(ccp(30,G_VisibleSizeHeight-360))
    bkg_desc2:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(bkg_desc2)

    local desclb2=GetTTFLabelWrap(getlocal("ac_jhsr_lb2"),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desclb2:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-360)
    desclb2:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(desclb2)

    local sy=desclb2:getPositionY()-80
    local descLb=GetTTFLabelWrap(getlocal("ac_jhsr_lb3",{vo.jhsr_a1,vo.useNum,vo.gemCost}),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(50,sy)
    descLb:setAnchorPoint(ccp(0,0.5));
    self.bgLayer:addChild(descLb)
    self.descLb=descLb

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local rtype=1
        local costNum=vo.gemCost
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret==true and sData.data.jhsr then
                acJhsrVoApi:updata(sData.data.jhsr)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhsr_lb7"),30)
                if rtype==1 then
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                end
                self:updateUI()
                G_dadian2("ac_jhsr_"..rtype,1)
            end
        end
        local function callFun()
            socketHelper:jhsr_refshop(1,realSwitchSubTab)
        end
        
        if vo.jhsr_a1<vo.useNum then
            rtype=1
            G_checkGem(costNum,getlocal("ac_jhsr_lb6",{costNum}),self.layerNum,callFun)
        else
            rtype=2
            socketHelper:jhsr_refshop(2,realSwitchSubTab)
        end
    
    end
    local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("dailyTaskFlush"), 25, 0)
    buyBtn:setAnchorPoint(ccp(1, 0.5))
    buyBtn:setScale(0.8)
    self.buyBtn=buyBtn
    local buyMenu = CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    buyMenu:setPosition(G_VisibleSizeWidth-35,descLb:getPositionY())
    self.bgLayer:addChild(buyMenu,5)

    local tvHeight=sy-50-35
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
    maskSp:setAnchorPoint(ccp(0,1))
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-180-tvHeight-35))
    maskSp:setPosition(0,G_VisibleSizeHeight-180)
    maskSp:setOpacity(0)
    self.bgLayer:addChild(maskSp,2)

    self.tvH=900
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvHeight),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(0,35))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
    
end

function acJhsrTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJhsrVoApi:getAcVo()
    local bkgW=G_VisibleSizeWidth-60
    local bkgH=315
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(25, 25, 5, 5),function () end)
    bkg:setContentSize(CCSizeMake(bkgW,bkgH))
    bkg:setPosition(ccp(30,self.tvH))
    bkg:setAnchorPoint(ccp(0,1))
    cell:addChild(bkg)

    local titleLb=GetTTFLabel(getlocal("ac_jhsr_lb4"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setPosition(bkgW*0.5,bkgH-10)
    bkg:addChild(titleLb)

    for i=1,3 do
        self:initItem(bkg,vo.shop2[i],5,bkgH-50,i,1,2)
    end

    if vo.gems<vo.openNeed then
        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
        maskSp:setTouchPriority(-(self.layerNum-1)*20-2)
        maskSp:setAnchorPoint(ccp(0,1))
        maskSp:setContentSize(CCSizeMake(bkg:getContentSize().width,bkg:getContentSize().height))
        maskSp:setPosition(bkg:getPositionX(),bkg:getPositionY())
        maskSp:setOpacity(180)
        cell:addChild(maskSp,10)

        local descLb3=GetTTFLabelWrap(getlocal("ac_jhsr_lb5",{vo.gems,vo.openNeed}),G_getLS(20,16),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb3:setPosition(ccp(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5))
        descLb3:setAnchorPoint(ccp(0.5,0.5))
        descLb3:setColor(G_ColorRed)
        maskSp:addChild(descLb3)
    end

    local sy=self.tvH-bkgH-35
    for jjs=1,2 do
        for iis=1,3 do
            self:initItem(cell,vo.shop1[iis+(jjs-1)*3],30,sy,iis,jjs,1)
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

function acJhsrTab1:initItem(cell,itemData,sx,sy,i,j,shopType)
    if itemData==nil then
        return
    end
    local acVo=acJhsrVoApi:getAcVo()
    local itemCfg={}

    local cfg=acVo.shopList[itemData[1]]
    itemCfg.proPrice=cfg.price
    itemCfg.nowPrice=math.floor(tonumber(cfg.price)*(itemData[2]))
    itemCfg.isBuy=tonumber(itemData[3])==1
    itemCfg.reward=cfg.reward

    local bkgW=180
    local bkgH=250
    local posx=sx+(i-0.5)*(bkgW+10)
    local posy=sy-(j-1)*(bkgH+10)

    local downBg = CCSprite:createWithSpriteFrameName("acJxyds_down_bg.png")
    downBg:setAnchorPoint(ccp(0.5, 1))
    downBg:setScaleX(bkgW / downBg:getContentSize().width)
    downBg:setScaleY(bkgH / downBg:getContentSize().height)
    cell:addChild(downBg)
    downBg:setPosition(posx,posy)
    self:setColorFor(downBg,itemData[2])

    local downBg_up = CCSprite:createWithSpriteFrameName("acCpkznew_item_bg.png")
    downBg_up:setAnchorPoint(ccp(0.5, 1))
    downBg_up:setScaleX( (bkgW-10) / downBg:getContentSize().width)
    downBg_up:setScaleY( (bkgH-10) / downBg:getContentSize().height)
    cell:addChild(downBg_up)
    downBg_up:setPosition(downBg:getPositionX(),downBg:getPositionY()-10)
    
    local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    originGemsSp:setAnchorPoint(ccp(1, 0.5))
    cell:addChild(originGemsSp)
    originGemsSp:setPosition(posx-20,posy-bkgH+110)
    
    local originPriceLb = GetTTFLabel(itemCfg.proPrice, 24)
    originPriceLb:setAnchorPoint(ccp(0, 0.5))
    cell:addChild(originPriceLb)
    originPriceLb:setColor(G_notOwnedColor)
    originPriceLb:setPosition(originGemsSp:getPositionX()+15,originGemsSp:getPositionY())
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
    spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
    lineSp:setAnchorPoint(ccp(0, 0.5))
    lineSp:setPosition(originPriceLb:getPositionX(),originPriceLb:getPositionY())
    cell:addChild(lineSp, 2)
    lineSp:setColor(G_ColorRed)
    lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
    -------------------------------------------------------------------
    local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    newGemsSp:setAnchorPoint(ccp(1, 0.5))
    cell:addChild(newGemsSp)
    newGemsSp:setPosition(originGemsSp:getPositionX(),originGemsSp:getPositionY()-30)
    
    local newPriceLb = GetTTFLabel(itemCfg.nowPrice, 28)
    newPriceLb:setAnchorPoint(ccp(0, 0.5))
    cell:addChild(newPriceLb)
    newPriceLb:setColor(G_ownedColor)
    newPriceLb:setPosition(originPriceLb:getPositionX(),originPriceLb:getPositionY()-30)
    -------------------------------------------------------------------
    local itemSp = G_getItemIcon(FormatItem(itemCfg.reward)[1], 90, true, self.layerNum + 1,nil,nil,nil,nil,nil,true)
    itemSp:setAnchorPoint(ccp(0.5, 0.5))
    cell:addChild(itemSp)
    itemSp:setPosition(posx,posy-80)
    itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local costNum=itemCfg.nowPrice

        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret==true and sData.data.jhsr then
                acJhsrVoApi:updata(sData.data.jhsr)
                playerVoApi:setGems(playerVoApi:getGems() - costNum)
                FormatItem2(sData.data.jhsr.r,true,true)
                self:updateUI()
                G_dadian2("ac_jhsr_gm_"..shopType.."_"..j.."_"..i,1)
            end
        end

        local function sureFun()
            socketHelper:jhsr_shop(itemData[1],shopType, realSwitchSubTab)
        end
        G_checkGem(costNum,getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,sureFun)
    end
    local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, itemIdx, getlocal("buy"), 25, 0)
    buyBtn:setAnchorPoint(ccp(0.5, 0.5))
    buyBtn:setScaleX(111 / buyBtn:getContentSize().width)
    buyBtn:setScaleY(48 / buyBtn:getContentSize().height)
    local buyMenu = CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    buyMenu:setPosition(posx,posy-bkgH+40)
    cell:addChild(buyMenu)

    local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
    sellIcon:setPosition(ccp(downBg:getPositionX()+downBg:getContentSize().width*0.5+10,downBg:getPositionY()+10))
    sellIcon:setAnchorPoint(ccp(1,1))
    cell:addChild(sellIcon,2)

    local saleNumStr = GetTTFLabel("-"..tostring((1-itemData[2])*100).."%",22)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(getCenterPoint(sellIcon))
    sellIcon:addChild(saleNumStr)

    if itemCfg.isBuy==true then
        buyBtn:setEnabled(false)

        local retimeBg =CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
        retimeBg:setScaleX(bkgW/retimeBg:getContentSize().width)
        retimeBg:setScaleY(bkgH/retimeBg:getContentSize().height)
        retimeBg:setAnchorPoint(ccp(0.5,1))
        retimeBg:setPosition(ccp(downBg:getPositionX(),downBg:getPositionY()))
        cell:addChild(retimeBg,2)

        local retimeBg =CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
        retimeBg:setScaleX(bkgW/retimeBg:getContentSize().width)
        retimeBg:setScaleY(bkgH/retimeBg:getContentSize().height)
        retimeBg:setAnchorPoint(ccp(0.5,1))
        retimeBg:setPosition(ccp(downBg:getPositionX(),downBg:getPositionY()))
        cell:addChild(retimeBg,2)

        local panicedOver=GetTTFLabelWrap(getlocal("hasBuy"),G_getLS(25,20),CCSizeMake(bkgW-20,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        panicedOver:setPosition(posx,posy-bkgH*0.5)
        panicedOver:setAnchorPoint(ccp(0.5,0.5));
        cell:addChild(panicedOver,3)
        panicedOver:setColor(G_ColorRed)
    end
end

function acJhsrTab1:setColorFor(bkg,zheNum)
    if bkg then
        -- 0.7及以上：绿色
        -- 0.5-0.69：蓝色
        -- 0.4-0.49：紫色
        -- 0.3-0.39：橙色
        -- 0.2-0.29：红色
        -- 0-0.19：黄色
        local colors = {ccc3(63,155,108),ccc3(43,128,175),ccc3(124,75,143),ccc3(158,98,60),ccc3(164,76,73),ccc3(195,158,42)}
        if zheNum>=0.7 then
            bkg:setColor(colors[1])
        elseif zheNum>=0.5 then
            bkg:setColor(colors[2])
        elseif zheNum>=0.4 then
            bkg:setColor(colors[3])
        elseif zheNum>=0.3 then
            bkg:setColor(colors[4])
        elseif zheNum>=0.2 then
            bkg:setColor(colors[5])
        else
            bkg:setColor(colors[6])
        end
    end
end

function acJhsrTab1:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local vo=acJhsrVoApi:getAcVo()
        self.descLb:setString(getlocal("ac_jhsr_lb3",{vo.jhsr_a1,vo.useNum,vo.gemCost}))
    end
end

function acJhsrTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
