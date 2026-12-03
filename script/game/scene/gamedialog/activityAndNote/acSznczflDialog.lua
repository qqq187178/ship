acSznczflDialog=commonDialog:new()

function acSznczflDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")
    spriteController:addPlist("public/acEaster2021/acEaster2021.plist")
    spriteController:addTexture("public/acEaster2021/acEaster2021.pvr.ccz")

    return nc
end

function acSznczflDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acSznczflDialog:showDialog(layerNum)
    local vo=acSznczflVoApi:getAcVo()
    local function callFun()
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acsznczfl.plist")
        G_ap("public/acsznczfl")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local openDialog=acSznczflDialog:new()
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_sznczfl_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum)

        local function payFun()
            self:update()
        end
        acSznczflVoApi.openDialog=openDialog
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sznczfl then
            acSznczflVoApi:updata(sData.data.sznczfl)

            if vo.rebateNum==nil then
                G_getActiveList(callFun)
            else 
                callFun()
            end
        end
    end
    socketHelper:sznczfl_refresh(realSwitchSubTab)
end

function acSznczflDialog:initTableView()

    local vo=acSznczflVoApi:getAcVo()
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    self.bkgW=608
    self.bkgH=810
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(303, 65, 2, 10),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg, 2)
    self.bkg=bkg
    self.bkg:setOpacity(0)

    -- 标题背景图
    local titleBgStr = "acGroup_XR2022_mainBG.jpg"
    -- if G_isGermony() then
    --     titleBgStr = "acGroup_DW2022_2_mainBG.jpg"
    -- end

    local titleBg = G_addSp(self.bkg, ccp(self.bkgW/2, self.bkgH), titleBgStr, {anchorCcp=ccp(0.5, 1), childNum = 1})
    -- 标题
    local tlb = GetTTFLabel(getlocal("ac_sznczfl_title_v10"),G_getLS(28,24))
    tlb:setAnchorPoint(ccp(0.5, 0.5))
    tlb:setPosition(ccp(G_getW(titleBg)*0.5, G_getH(titleBg)*0.5 - 3))
    tlb:setColor(ccc3(244, 216, 156))
    titleBg:addChild(tlb)

    -- 背景图
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acEaster2022/ac_easter2022_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,0.5))
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5 - 20))
    self.bgLayer:addChild(xxBkg, 1)

    -- 活动时间
    local acVo = activityVoApi:getActivityVo("sznczfl")
    local timeLb = nil
    if(acVo)then
        timeLb = GetTTFLabelWrap(getlocal("activity_timeLabel").." : "..activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt),20,CCSizeMake(550,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    end
    timeLb:setPosition(self.bkgW/2, self.bkgH - 360)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    timeLb:setColor(ccc3(252, 234, 158))
    self.bkg:addChild(timeLb,2)
    
    -- 活动时间底下的一个条
    local line = G_addScale9Sp(self.bkg, ccp(timeLb:getPositionX(), timeLb:getPositionY() - G_getH(timeLb)/2 - 5), "ac_sznczfl_title_dress.png", CCRect(198,7,1,1), CCSizeMake(360 , 13), {anchorCcp=ccp(0.5, 1), childNum=2})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("ac_easter2021_closeBtn.png","ac_easter2021_closeBtn_down.png","ac_easter2021_closeBtn_down.png",cfun)
    cBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-50,self.bkgH-35)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local function touch(tag,object)
        local param1=vo.rebateNum
        local param2=tostring(vo.rebateRate*100)
        print("......s.....",param1,param2,getlocal("ac_sznczfl_info1",{param1,param2}))
        local tabStr={"\n",getlocal("ac_sznczfl_info3"),"\n",getlocal("ac_sznczfl_info2"),"\n",getlocal("ac_sznczfl_info1",{param1,param2}),"\n"}
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 20, timeLb:getPositionY()))
    bkg:addChild(menuDesc)

    self.tvH=self.bkgH-90
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,10))
    self.bkg:addChild(tv)
    self.tv=tv

    return self.bgLayer
end

function acSznczflDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bkgW,self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acSznczflVoApi:getAcVo()

        local descStr = getlocal("ac_sznczfl_lb1",{5,vo.rebateNum,vo.rebateRate*100})
        -- if G_is3KwanPlat() then
        --     descStr = getlocal("ac_sznczfl_lb1_2",{"",vo.rebateNum,vo.rebateRate*100})
        -- end
        local lb1 = GetTTFLabelWrap(descStr, G_getLS(20,18),CCSizeMake(self.bkgW-90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lb1:setAnchorPoint(ccp(0, 1))
        lb1:setPosition(45, self.tvH/2 + 50)
        -- lb1:setColor(G_PropertyColor21)
        cell:addChild(lb1)

        local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_sznczfl_itemBg.png", CCRect(178, 66, 2, 2), function()end)
        descBg:setContentSize(CCSizeMake(555,205))
        descBg:setAnchorPoint(ccp(0.5,1))
        descBg:setPosition(self.bkgW/2,self.tvH-390)
        cell:addChild(descBg,1)

        local lb2 = GetTTFLabelWrap(getlocal("ac_sznczfl_lb2",{vo.rebateNum}),G_getLS(G_t5,16),CCSizeMake(290,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb2:setAnchorPoint(ccp(0.5,0.5))
        lb2:setPosition(descBg:getContentSize().width/2,descBg:getContentSize().height-16)
        descBg:addChild(lb2)

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSznczfl_cellBg"..(vo.gems>0 and 2 or 1)..".png", CCRect(68, 18, 2, 2), function()end)
        cellBg:setContentSize(CCSizeMake(G_getLS(300,450),cellBg:getContentSize().height))
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setPosition(descBg:getContentSize().width/2,descBg:getContentSize().height/2+20)
        descBg:addChild(cellBg,1)

        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setAnchorPoint(ccp(1,0.5))
        goldSp:setPosition(cellBg:getContentSize().width-25,cellBg:getContentSize().height/2)
        goldSp:setScale(1.1)
        cellBg:addChild(goldSp)

        local gemsFontLb = GetTTFLabelWrap(getlocal("ac_sznczfl_needGems"),G_getLS(G_t5,16),CCSizeMake(G_getLS(200,300),0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        gemsFontLb:setAnchorPoint(ccp(1,0.5))
        gemsFontLb:setPosition(goldSp:getPositionX()-goldSp:getContentSize().width*goldSp:getScale()-10,cellBg:getContentSize().height/2)
        cellBg:addChild(gemsFontLb)

        local numLb=GetBMLabel((vo.rebateRate*100).."%",G_FontAlliance,25)
        numLb:setAnchorPoint(ccp(1,0.5))
        numLb:setPosition(descBg:getContentSize().width/2,cellBg:getPositionY()-cellBg:getContentSize().height/2-45)
        numLb:setScale(0.35)
        descBg:addChild(numLb)

        local numLb2 = GetTTFLabel(getlocal("ac_sznczfl_lb5"),G_getLS(23,20))
        numLb2:setAnchorPoint(ccp(0,0.5))
        numLb2:setPosition(numLb:getPositionX()+10,numLb:getPositionY())
        descBg:addChild(numLb2)

        local function drawFun(tag,object)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sznczfl then
                    acSznczflVoApi:updata(sData.data.sznczfl)
                    FormatItem2(sData.data.sznczfl.reward,true,true)
                    self:update()
                end
            end
            socketHelper:sznczfl_rebate(realSwitchSubTab)
        end

        local function buyGems()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
        local buyItem
        local btnEnabled=true
        if vo.gems>0 then
            buyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),G_getLS(23,18))
        elseif vo.cn>=vo.rebateNum then
            btnEnabled=false
            buyItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",drawFun,1,getlocal("backstage30005"),G_getLS(23,18))
        else
            buyItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",buyGems,1,getlocal("ac_anniversary2_btn_gocharge"),G_getLS(23,18))
        end
        buyItem:setAnchorPoint(ccp(0.5,0))
        buyItem:setPosition(self.bkgW*0.5,42)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(0,0)
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        cell:addChild(buyBtn)
        buyItem:setEnabled(btnEnabled)

        local btnLb = GetTTFLabel(getlocal("ac_sznczfl_lb3",{vo.gems}),G_t5)
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(ccp(self.bkgW*0.5-10, buyItem:getPositionY() + G_getH(buyItem) + 5))
        cell:addChild(btnLb)

        local goldSp1 = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp1:setAnchorPoint(ccp(0,0.5))
        goldSp1:setPosition(btnLb:getPositionX()+btnLb:getContentSize().width/2+5,btnLb:getPositionY()+btnLb:getContentSize().height/2)
        cell:addChild(goldSp1)

        local btnLb2 = GetTTFLabelWrap(getlocal("ac_sznczfl_lb4"),G_getLS(22,16),CCSizeMake(self.bkgW-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        btnLb2:setAnchorPoint(ccp(0.5,0.5))
        btnLb2:setPosition(self.bkgW*0.5, 20)
        btnLb2:setColor(G_weakWarningColor)
        cell:addChild(btnLb2)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acSznczflDialog:update()
    if self.tv then
        self.tv:reloadData()
    end
end

function acSznczflDialog:hideMainUI()
end

function acSznczflDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
    G_rp("public/acsznczfl")
    spriteController:removeTexture("public/acTthq/acSznczfl_bigBg.jpg")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
    spriteController:removePlist("public/acEaster2021/acEaster2021.plist")
    spriteController:removeTexture("public/acEaster2021/acEaster2021.pvr.ccz")
end





