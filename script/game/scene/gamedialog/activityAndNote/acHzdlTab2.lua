acHzdlTab2 = commonDialog:new()

function acHzdlTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acHzdlTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acHzdlTab2:initTableView()
    local vo = acHzdlVoApi:getAcVo()

    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create("public/acZyscTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acHzdlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)

    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp1:setAnchorPoint(ccp(0,0))
    lineSp1:setPosition(0,0)
    backSprite:addChild(lineSp1)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_hzdl_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={self.tabStr,"\n",getlocal("ac_hzdl_tab2_info4"),getlocal("ac_hzdl_tab2_info3"),"\n",getlocal("ac_hzdl_tab2_info2"),"\n",getlocal("ac_hzdl_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
    backSprite:addChild(menuDesc,1) 

    local vo=acHzdlVoApi:getAcVo()
    self.tvLen1=SizeOfTable(vo.acCfg.changeList1)
    self.tvW1=180
    self.tvH1=250
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth-20,self.tvH1), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(10, G_VisibleSizeHeight-320-self.tvH1))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local sy=G_VisibleSizeHeight-320-self.tvH1-20
    local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
    titleBg:setPosition(18, sy)
    titleBg:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(titleBg)

    local xxlb = GetTTFLabel(getlocal("ac_hzdl_lb14"),22)
    xxlb:setAnchorPoint(ccp(0,0.5))
    xxlb:setPosition(15,titleBg:getContentSize().height*0.5)
    titleBg:addChild(xxlb)

    local scale=0.6
    local goldIcon2 = CCSprite:createWithSpriteFrameName("ac_hzdl_item_icon.png")
    goldIcon2:setScale(scale)
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(G_VisibleSizeWidth-60,sy)
    self.bgLayer:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(vo.coin, 30)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(goldIcon2:getPositionX(),goldIcon2:getPositionY())
    self.bgLayer:addChild(costLb2)
    self.hasLb=costLb2

    self.tvH2=160
    self.tvLen2=SizeOfTable(vo.acCfg.changeList2)
    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2 = LuaEventHandler:createHandler(callBack2)
    self.tv2 = LuaCCTableView:createWithEventHandler(hd2, CCSizeMake(640,sy-titleBg:getContentSize().height-15), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv2:setAnchorPoint(ccp(0, 0))
    self.tv2:setPosition(ccp(20, 30))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2)
end

function acHzdlTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvW1,self.tvH1)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acHzdlVoApi:getAcVo()
        local cfg=vo.acCfg.changeList1[idx+1]
        local itemInfo=FormatItem(cfg.r,true,true)[1]
        local buiesNum=vo.bnum[idx+1]
        local canBuyNum=cfg.limit-buiesNum

        local function touch(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
            end
            PlayEffect(audioCfg.mouseClick)
            

            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local function getRawardCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.hzdl then
                        acHzdlVoApi:updateData(sData.data.hzdl)
                        playerVoApi:setGems(playerVoApi:getGems()-cfg.price)
                        FormatItem2(sData.data.hzdl.r,true,true)
                        self:updateUI()
                        G_dadian2("ac_hzbz_gm_"..(idx+1))
                    end
                end
                local function callFun() 
                    socketHelper:hzdl_shop(idx+1,1,getRawardCallback)
                end
                G_checkGem(cfg.price,getlocal("championshipWar_second_tip_des",{cfg.price}),self.layerNum,callFun)
            end
        end

        local cardUpbg = "acjtzksd_bkg.png"
        local sellBtn=GetButtonItem(cardUpbg,cardUpbg,cardUpbg,function()end,idx+1)
        local sellMenu=CCMenu:createWithItem(sellBtn)
        sellMenu:setPosition(self.tvW1*0.5,self.tvH1*0.5)
        sellMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        cell:addChild(sellMenu)

        local icon, iconScale = G_getItemIcon(itemInfo, 90, true, self.layerNum+1)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setPosition(self.tvW1*0.5,self.tvH1-15)
        cell:addChild(icon,1)

        local picNumsStr = GetTTFLabel("x"..itemInfo.num,22)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(ccp(icon:getContentSize().width - 10, 10))
        icon:addChild(picNumsStr,2)

        local sy=135
        local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.limit}),22)
        lastNumLb:setAnchorPoint(ccp(0.5,0.5))
        lastNumLb:setPosition(self.tvW1*0.5,sy)
        cell:addChild(lastNumLb)
        
        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setScale(0.8)
        goldIcon:setAnchorPoint(ccp(0,0.5))
        goldIcon:setPosition(icon:getPositionX()-50,sy-50)
        cell:addChild(goldIcon,1)

        local costStr = GetTTFLabel(cfg.price,25)
        costStr:setAnchorPoint(ccp(0,0.5))
        costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
        cell:addChild(costStr,1)
        costStr:setColor(G_ColorGreen)

        local btnItem1=GetButtonItem("acPdd_btn3.png","acPdd_btn4.png","acPdd_btn4.png",touch,idx+1,getlocal("buy"),25)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        -- btnItem1:setScale(0.6)
        local btn1=CCMenu:createWithItem(btnItem1);
        btn1:setTouchPriority(-(self.layerNum-1)*20-4);
        btn1:setPosition(ccp(self.tvW1*0.5,15))
        cell:addChild(btn1)

        if canBuyNum<1 then
          btnItem1:setEnabled(false)
        end

        if vo.times<cfg.unlock then
            local bkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            bkgSp:setContentSize(CCSizeMake(self.tvW1,self.tvH1))
            -- bkgSp:setOpacity(0)
            bkgSp:setTouchPriority(-(self.layerNum-1)*20-4)
            bkgSp:setAnchorPoint(ccp(0,0))
            bkgSp:setPosition(0,0)
            cell:addChild(bkgSp,20)

            local lockLb = GetTTFLabelWrap(getlocal("ac_hzdl_lb11",{cfg.unlock}),22, CCSizeMake(self.tvW1-20, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            lockLb:setAnchorPoint(ccp(0.5,0.5))
            lockLb:setPosition(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height*0.5)
            bkgSp:addChild(lockLb,2)
            lockLb:setColor(G_ColorRed)
        end

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHzdlTab2:eventHandler2(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen2
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH2)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vo=acHzdlVoApi:getAcVo()
        local cfg=vo.acCfg.changeList2[idx+1]
        local rd=FormatItem(cfg.r)[1]
        local drawEdNum=vo.cnum[idx+1]
        local maxENum=cfg.limit
        local canDrawNum=math.min( math.floor(vo.coin/cfg.num2), maxENum-drawEdNum )
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.tvH2))
        backSprie:setPosition(ccp(0, 0))
        backSprie:setAnchorPoint(ccp(0, 0))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie)
        backSprie:setOpacity(0)
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH2 - 5))
        itemBg:setPosition(0, 5)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, self.tvH2 - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setOpacity(0)
        backSprie:addChild(titleBg)
        
        local icon, iconScale = G_getItemIcon(rd, 80, true, self.layerNum+1)
        icon:setScale(0.1)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(15, self.tvH2*0.5))
        icon:setScale(1.2)
        backSprie:addChild(icon)

        local itemNumLb = GetTTFLabel("x"..rd.num,22)
        itemNumLb:setAnchorPoint(ccp(1,0))
        itemNumLb:setPosition(ccp(icon:getContentSize().width - 10, 10))
        icon:addChild(itemNumLb,2)

        local descLb = GetTTFLabelWrap(rd.name, G_getLS(25,18), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0, 1))
        descLb:setPosition(140, titleBg:getContentSize().height-15)
        titleBg:addChild(descLb)
        descLb:setColor(ccc3(101, 227, 254))

        local limitLb = GetTTFLabelWrap(getlocal("activity_jnbsd_list_desc",{maxENum-drawEdNum,maxENum}), G_getLS(25,18), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        limitLb:setAnchorPoint(ccp(0,0))
        limitLb:setPosition(140, 15)
        backSprie:addChild(limitLb)
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.hzdl then
                    acHzdlVoApi:updateData(sData.data.hzdl)
                    FormatItem2(sData.data.hzdl.r,true,true)
                    self:updateUI()
                    G_dadian2("ac_hzbz_dh_"..(idx+1))
                end
            end
            
            local function gotoChargeFun() 
                socketHelper:hzdl_exchange(idx+1,1,getRawardCallback)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_hzdl_lb15",{cfg.num2}), nil, self.layerNum + 1)
        end
        local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, getlocal("activity_loversDay_tab2"), 25)
        btnItem:setScale(0.8)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        if canDrawNum>0 then
            btnItem:setEnabled(true)
        else
            btnItem:setEnabled(false)
        end

        local scale=0.6
        local goldIcon1 = CCSprite:createWithSpriteFrameName("ac_hzdl_item_icon.png")
        goldIcon1:setScale(scale)
        goldIcon1:setAnchorPoint(ccp(1,0.5))
        goldIcon1:setPosition(btnItem:getContentSize().width/2-10,btnItem:getContentSize().height+20)
        btnItem:addChild(goldIcon1)

        local costLb1 = GetTTFLabel(cfg.num2, 30)
        costLb1:setAnchorPoint(ccp(0,0.5))
        costLb1:setPosition(goldIcon1:getPositionX(),goldIcon1:getPositionY())
        btnItem:addChild(costLb1)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHzdlTab2:updateUI()
    local vo = acHzdlVoApi:getAcVo()
    
    self.tv:reloadData()

    local recordPoint2 = self.tv2:getRecordPoint()
    self.tv2:reloadData()
    self.tv2:recoverToRecordPoint(recordPoint2)

    self.hasLb:setString(vo.coin)
end

function acHzdlTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
