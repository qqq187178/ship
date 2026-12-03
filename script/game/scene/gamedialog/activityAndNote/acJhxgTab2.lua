acJhxgTab2 = commonDialog:new()

function acJhxgTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.data = {}
    
    return nc
end

function acJhxgTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acJhxgTab2:initTableView()
    local acVo = acJhxgVoApi:getAcVo()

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
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65+addH), getlocal("ac_jhxg_desc2"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275-addH))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local descLb=GetTTFLabelWrap(getlocal("ac_jhxg_lb1",{acVo.q,acVo.useNum}),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(50,G_VisibleSizeHeight-320-addH*2)
    descLb:setAnchorPoint(ccp(0,0.5));
    self.bgLayer:addChild(descLb)
    self.descLb=descLb
    if acVo.q<acVo.useNum then
        descLb:setColor(G_ColorRed)
    end

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret==true and sData.data.jhxg then
                acJhxgVoApi:updata(sData.data.jhxg)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhxg_lb3"),30)
                self:daDian(3,1)
                self:updateUI()
            end
        end
        socketHelper:jhxg_refshop(false,realSwitchSubTab)
    
    end
    local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("dailyTaskFlush"), 25, 0)
    buyBtn:setAnchorPoint(ccp(1, 0.5))
    buyBtn:setScale(0.8)
    self.buyBtn=buyBtn
    local buyMenu = CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    buyMenu:setPosition(G_VisibleSizeWidth-35,descLb:getPositionY())
    self.bgLayer:addChild(buyMenu)

    self.tvH=620+addH
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(0,35))
    self.tv:setAnchorPoint(ccp(0,0))
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(120)
    
end

function acJhxgTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local addH=0
    if G_isIphone5()==true or G_isIphoneX()==true then
        addH=20
    end

    local acVo = acJhxgVoApi:getAcVo()
    local startPointX = 134
    local intervalX = 185
    local startPointY = self.tvH-50
    local intervalY = 280+addH
    local itemIdx = 0
    for j = 1, 2 do
        for i = 1, 3 do
            itemIdx = itemIdx + 1
            local curItem=acVo.s[itemIdx]
            if curItem==nil then
                return
            end
            local itemCfg={}
            local cfg=acVo.shopList[curItem[1]]
            itemCfg.proPrice=cfg.price
            itemCfg.nowPrice=math.floor(tonumber(cfg.price)*(curItem[2]))
            itemCfg.isBuy=tonumber(curItem[3])==1
            itemCfg.reward=cfg.reward
            
            -- local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(20, 20, 10, 10), function () end)
            -- downBg:setContentSize(CCSizeMake(180, 270))
            -- downBg:setAnchorPoint(ccp(0.5, 1))
            -- cell:addChild(downBg)
            -- downBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1)))
            -- self:setColorFor(downBg,curItem[2])

            local bkgW=180
            local bkgH=280
            local downBg = CCSprite:createWithSpriteFrameName("acJxyds_down_bg.png")
            downBg:setAnchorPoint(ccp(0.5, 1))
            downBg:setScaleX(bkgW / downBg:getContentSize().width)
            downBg:setScaleY(bkgH / downBg:getContentSize().height)
            cell:addChild(downBg)
            downBg:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - intervalY * (j - 1)))
            self:setColorFor(downBg,curItem[2])

            local downBg_up = CCSprite:createWithSpriteFrameName("acCpkznew_item_bg.png")
            downBg_up:setAnchorPoint(ccp(0.5, 1))
            downBg_up:setScaleX( (bkgW-10) / downBg:getContentSize().width)
            downBg_up:setScaleY( (bkgH-10) / downBg:getContentSize().height)
            cell:addChild(downBg_up)
            downBg_up:setPosition(downBg:getPositionX(),downBg:getPositionY()-10)
            
            local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            originGemsSp:setAnchorPoint(ccp(1, 0.5))
            cell:addChild(originGemsSp)
            originGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            
            local originPriceLb = GetTTFLabel(itemCfg.proPrice, 24)
            originPriceLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(originPriceLb)
            originPriceLb:setColor(G_notOwnedColor)
            originPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
            spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0, 0.5))
            lineSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 161 - intervalY * (j - 1)))
            cell:addChild(lineSp, 2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(originPriceLb:getContentSize().width / lineSp:getContentSize().width)
            -------------------------------------------------------------------
            local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            newGemsSp:setAnchorPoint(ccp(1, 0.5))
            cell:addChild(newGemsSp)
            newGemsSp:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 189 - intervalY * (j - 1)))
            
            local newPriceLb = GetTTFLabel(itemCfg.nowPrice, 28)
            newPriceLb:setAnchorPoint(ccp(0, 0.5))
            cell:addChild(newPriceLb)
            newPriceLb:setColor(G_ownedColor)
            newPriceLb:setPosition(ccp(startPointX + (i - 1) * intervalX - 10, startPointY - 189 - intervalY * (j - 1)))
            -------------------------------------------------------------------
            local itemSp = G_getItemIcon(FormatItem(itemCfg.reward)[1], 90, true, self.layerNum + 1,nil,nil,nil,nil,nil,true)
            itemSp:setAnchorPoint(ccp(0.5, 0.5))
            cell:addChild(itemSp)
            itemSp:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 71 - intervalY * (j - 1)))
            itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            
            local function touch(tag, object)
                PlayEffect(audioCfg.mouseClick)

                local acVo=acJhxgVoApi:getAcVo()
                local curItem=acVo.s[tag]

                local acVo=acJhxgVoApi:getAcVo()
                local buyItem=acVo.s[tag]
                local buyCfg=acVo.shopList[buyItem[1]]
                local costNum=math.floor(tonumber(buyCfg.price)*buyItem[2])
                
                local function buyGems()
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum + 1)
                end
                
                -- 钻石是否够用
                if playerVo.gems < costNum then
                    local num = costNum - playerVo.gems
                    local smallD = smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {costNum, playerVo.gems, num}), nil, self.layerNum + 1)
                    return
                end
                
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret==true and sData.data.jhxg then
                        acJhxgVoApi:updata(sData.data.jhxg)
                        playerVoApi:setGems(playerVoApi:getGems() - costNum)
                        FormatItem2(sData.data.jhxg.reward,true,true)
                        self:daDian(4,1)
                        self:updateUI()
                    end
                end

                local function sureFun()
                    socketHelper:jhxg_shop(curItem[1],tag, realSwitchSubTab)
                end
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFun, getlocal("dialog_title_prompt"), getlocal("ac_jhxg_lb4", {costNum}), nil, self.layerNum + 1)
            end
            local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, itemIdx, getlocal("buy"), 25, 0)
            buyBtn:setAnchorPoint(ccp(0.5, 0.5))
            buyBtn:setScaleX(111 / buyBtn:getContentSize().width)
            buyBtn:setScaleY(48 / buyBtn:getContentSize().height)
            local buyMenu = CCMenu:createWithItem(buyBtn)
            buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            buyMenu:setPosition(ccp(startPointX + (i - 1) * intervalX, startPointY - 236 - intervalY * (j - 1)))
            cell:addChild(buyMenu)

            local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
            sellIcon:setPosition(ccp(downBg:getPositionX()+downBg:getContentSize().width*0.5+10,downBg:getPositionY()+10))
            sellIcon:setAnchorPoint(ccp(1,1))
            cell:addChild(sellIcon,2)

            local saleNumStr = GetTTFLabel(tostring(curItem[2]*100).."%",22)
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

                local panicedOver=GetTTFLabelWrap(getlocal("hasBuy"),G_getLS(25,20),CCSizeMake(intervalX-20,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                panicedOver:setPosition(ccp(downBg:getPositionX(),downBg:getPositionY()-downBg:getContentSize().height*0.5))
                panicedOver:setAnchorPoint(ccp(0.5,0.5));
                cell:addChild(panicedOver,3)
                panicedOver:setColor(G_ColorRed)
            end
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

function acJhxgTab2:setColorFor(bkg,zheNum)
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

function acJhxgTab2:updateUI()
    if self.tv then
        local acVo=acJhxgVoApi:getAcVo()
        self.descLb:setString(getlocal("ac_jhxg_lb1",{acVo.q,acVo.useNum}))
        if acVo.q<acVo.useNum then
            self.descLb:setColor(G_ColorRed)
            self.buyBtn:setEnabled(false)
        else
            self.descLb:setColor(G_ColorWhite)
            self.buyBtn:setEnabled(true)
        end

        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

-- 进行商店刷新的次数。（ac_ junhuoxiangou_3）
-- 购买道具的次数。（ac_ junhuoxiangou_4）

function acJhxgTab2:daDian(type,num)
    local events={}
    local oneKey="ac_junhuoxiangou_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acJhxgTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
