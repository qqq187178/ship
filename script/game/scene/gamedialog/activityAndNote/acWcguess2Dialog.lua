acWcguess2Dialog=commonDialog:new()

function acWcguess2Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acWcguess2Dialog:showDialog(layerNum)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wcguess then
            acWcguessVoApi:updata(sData.data.wcguess)
            self.isToday=acWcguessVoApi:isToday()

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSjb.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acup.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acWqyf.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local openDialog=acWcguess2Dialog:new()
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_Wcguess2_title"),true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end

    socketHelper:wcguess_refresh(realSwitchSubTab)
end

function acWcguess2Dialog:show()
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

function acWcguess2Dialog:initTableView()
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    self.bkgW=602
    self.bkgH=885
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_bg.png",CCRect(300, 80, 1, 1),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)
    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_wcguess_title"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW+20,self.bkgH+10)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(-20, self.bkgH+60))
    bkg:addChild(logoSp,10)

    self:initTitle()

    return self.bgLayer
end

function acWcguess2Dialog:initTitle()
    local vo=acWcguessVoApi:getAcVo()

    local award = FormatItem(vo.item,true,true)[1]
    local qiuPiaoSp = G_getItemIcon(award,100,true,self.layerNum)
    qiuPiaoSp:setScale(0.8)
    qiuPiaoSp:setAnchorPoint(ccp(0,0.5))
    qiuPiaoSp:setTouchPriority(-(self.layerNum-1)*20-3)
    qiuPiaoSp:setPosition(ccp(self.bkgW-220,self.bkgH-100))
    self.bkg:addChild(qiuPiaoSp)

    local pNum=bagVoApi:getItemNumId(vo.itemId)
    local hasLb = GetTTFLabel(pNum,22)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(ccp(qiuPiaoSp:getPositionX()+85, qiuPiaoSp:getPositionY()))
    self.bkg:addChild(hasLb)
    self.hasLb=hasLb

    local function dhFun()
        if playerVoApi:getGems()<1 then
            GemsNotEnoughDialog(nil,getlocal("backstage7005"),1,self.layerNum+1,1,nil)
            return
        end
        self:showDHPanel()
    end
    local plusSp = LuaCCSprite:createWithSpriteFrameName("acup_plus.png",dhFun)
    plusSp:setAnchorPoint(ccp(0,0.5))
    plusSp:setTouchPriority(-(self.layerNum-1)*20-3)
    plusSp:setPosition(ccp(hasLb:getPositionX()+hasLb:getContentSize().width+5, qiuPiaoSp:getPositionY()))
    self.bkg:addChild(plusSp)
    self.plusSp=plusSp

    ---------

    self.len=#vo.shop
    self.cellH=self.bkgH-130
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.cellH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,5))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bkg:addChild(tv)
    self.tv=tv

    self:update()
end

function acWcguess2Dialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellH=145
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function ()end)
    bkg1:setContentSize(CCSizeMake(self.bkgW-20,cellH))
    bkg1:setAnchorPoint(ccp(0.5,0))
    bkg1:setPosition(ccp(self.bkgW*0.5,0))
    cell:addChild(bkg1)

    --bn,限购次数,p,需要的球票数量,flash,客户端闪光,con,条件 5赢 5场,4赢4场...0为无条件
    -- shop={
    --     {key="i1",bn=1,p=200,flash=1,con=5,r={p={p4759=1}},sr={props_p4759=1},},

    local vo=acWcguessVoApi:getAcVo()
    local shopTb=vo.shop[idx+1]
    local reward = FormatItem(shopTb.r,true,true)[1]

    local picIcon,scale =G_getItemIcon(reward,80,true,self.layerNum,function()end)
    picIcon:setAnchorPoint(ccp(0,0.5))
    picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon:setPosition(20,cellH*0.5)
    cell:addChild(picIcon)
    local iconNum = reward.num
    local iconLabel = GetTTFLabel("x"..iconNum,25)
    iconLabel:setAnchorPoint(ccp(1,0))
    iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
    picIcon:addChild(iconLabel,1)
    iconLabel:setScale(1/scale)

    local fsize=G_getLS(22,18)
    local nameStr=reward.name..getlocal("ac_allianceshare_lab11",{vo.slog[shopTb.key] or 0,shopTb.bn})
    local titleLb1 =GetTTFLabelWrap(nameStr,fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb1:setAnchorPoint(ccp(0,0.5))
    titleLb1:setPosition(120, cellH*0.7)
    titleLb1:setColor(ccc3(112,148,163))
    cell:addChild(titleLb1)

    local descStr=shopTb.con==0 and getlocal(reward.desc) or getlocal("ac_wcguess_lb16",{vo.gt,shopTb.con})
    local descLb1 =GetTTFLabelWrap(descStr,fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0,0.5))
    descLb1:setPosition(120, cellH*0.35)
    cell:addChild(descLb1)

    ---------------

    local award = FormatItem(vo.item,true,true)[1]
    local qiuPiaoSp = G_getItemIcon(award,100,false,self.layerNum)
    qiuPiaoSp:setScale(0.6)
    qiuPiaoSp:setAnchorPoint(ccp(1,0.5))
    -- qiuPiaoSp:setTouchPriority(-(self.layerNum-1)*20-3)
    qiuPiaoSp:setPosition(ccp(self.bkgW-95,cellH*0.7))
    cell:addChild(qiuPiaoSp)

    local hasLb = GetTTFLabel(shopTb.p,22)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(ccp(qiuPiaoSp:getPositionX(), qiuPiaoSp:getPositionY()))
    cell:addChild(hasLb)

    local function buyHandler(tag)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            local vo=acWcguessVoApi:getAcVo()
            local pNum=bagVoApi:getItemNumId(vo.itemId)
            local shopTb=vo.shop[tag]

            local function sendFun(key,needCost)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.wcguess and self and self.bgLayer then
                        acWcguessVoApi:updata(sData.data.wcguess)

                        local diffGems = playerVoApi:getGems()-needCost
                        playerVoApi:setValue("gems",diffGems)

                        FormatItem2(sData.data.wcguess.reward,true,true)

                        bagVoApi:useItemNumId(vo.itemId,math.min(shopTb.p,pNum))
                        
                        self:update()
                    end
                end
                socketHelper:wcguess_shop(1,key,needCost,realSwitchSubTab)
            end

            if pNum<shopTb.p then
                local needCost=math.ceil((shopTb.p-pNum)/vo.ratio)
                local function goFun()
                    sendFun(shopTb.key,needCost)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFun,getlocal("dialog_title_prompt"),getlocal("ac_wcguess_lb17",{needCost}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                do return end
            end

            sendFun(shopTb.key,0)
        end
    end
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",buyHandler,idx+1,getlocal("activity_loversDay_tab2"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setPosition(ccp(self.bkgW-20,10))
    cell:addChild(buyBtn)

    if vo.gt<shopTb.con then
        buyItem:setEnabled(false)
        descLb1:setColor(G_ColorRed)
    end
    local dnum=vo.slog[shopTb.key] or 0
    if dnum>=shopTb.bn then
        buyItem:setEnabled(false)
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

function acWcguess2Dialog:showDHPanel()
    local function closeFun1()
        self.buyLb1=nil
        self.dhBkg1:removeFromParentAndCleanup(true)
        self.dhBkg1=nil
        self.dhBkg2:removeFromParentAndCleanup(true)
        self.dhBkg1=nil
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun1)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,20)
    self.dhBkg1=blackBkg

    local vo=acWcguessVoApi:getAcVo()
    local bw=600
    local bh=500
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    bkg1:setContentSize(CCSizeMake(bw,bh))
    bkg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    bkg1:setAnchorPoint(ccp(0.5,0.5))
    bkg1:setTouchPriority(-(self.layerNum-1)*20-21)
    self.bgLayer:addChild(bkg1,21)
    self.dhBkg2=bkg1

    local bLb = GetTTFLabel(getlocal("ac_wcguess_lb5"),G_getLS(22,20))
    bLb:setAnchorPoint(ccp(0.5,1))
    bLb:setPosition(ccp(bw*0.25, bh-40))
    bkg1:addChild(bLb)

    local zspScale1=2
    local zSp1=LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    zSp1:setAnchorPoint(ccp(0,0.5))
    zSp1:setScale(zspScale1)
    zSp1:setPosition(50,bLb:getPositionY()-65)
    bkg1:addChild(zSp1)
    local zspW1=zSp1:getContentSize().width*zspScale1
    local zspX1=zSp1:getPositionX()
    local zspY1=zSp1:getPositionY()

    local zLb1 = GetTTFLabel("1",22)
    zLb1:setAnchorPoint(ccp(0.5,0.5))
    zLb1:setPosition(ccp(zspX1+zspW1*0.5, zspY1-zspW1*0.5-5))
    bkg1:addChild(zLb1)

    local dSp=LuaCCSprite:createWithSpriteFrameName("acWqyf_deng.png",function()end)
    dSp:setScale(0.5)
    dSp:setAnchorPoint(ccp(0,0.5))
    dSp:setPosition(zspX1+zspW1,zspY1)
    bkg1:addChild(dSp)

    local award = FormatItem(vo.item,true,true)[1]
    local pSp1 = G_getItemIcon(award,100,true,self.layerNum)
    pSp1:setAnchorPoint(ccp(0,0.5))
    pSp1:setTouchPriority(-(self.layerNum-1)*20-23)
    pSp1:setPosition(dSp:getPositionX()+30,zspY1)
    bkg1:addChild(pSp1)

    local pLb1 = GetTTFLabel(vo.ratio or 0,22)
    pLb1:setAnchorPoint(ccp(0.5,1))
    pLb1:setPosition(ccp(pSp1:getPositionX()+pSp1:getContentSize().width*0.5, pSp1:getPositionY()-pSp1:getContentSize().height*0.5+20))
    bkg1:addChild(pLb1)

    --------------

    local dLb = GetTTFLabel(getlocal("ac_wcguess_lb6"),G_getLS(22,20))
    dLb:setAnchorPoint(ccp(0.5,1))
    dLb:setPosition(ccp(bw*0.75, bh-40))
    bkg1:addChild(dLb)

    local zspScale2=1.5
    local zSp2=LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    zSp2:setAnchorPoint(ccp(0,0.5))
    zSp2:setScale(zspScale2)
    zSp2:setPosition(380,dLb:getPositionY()-50)
    bkg1:addChild(zSp2)
    local zspW2=zSp2:getContentSize().width*zspScale2
    local zspX2=zSp2:getPositionX()
    local zspY2=zSp2:getPositionY()

    local zLb2 = GetTTFLabel(playerVoApi:getGems(),22)
    zLb2:setAnchorPoint(ccp(0,0.5))
    zLb2:setPosition(ccp(zspX2+zspW2, zspY2))
    bkg1:addChild(zLb2)

    local award = FormatItem(vo.item,true,true)[1]
    local pSp2 = G_getItemIcon(award,100,true,self.layerNum)
    pSp2:setAnchorPoint(ccp(0,0.5))
    pSp2:setTouchPriority(-(self.layerNum-1)*20-23)
    pSp2:setScale(0.7)
    pSp2:setPosition(zSp2:getPositionX()-10,zspY2-zspW2+10)
    bkg1:addChild(pSp2)

    local pNum=bagVoApi:getItemNumId(vo.itemId)
    local pLb2 = GetTTFLabel(pNum,22)
    pLb2:setAnchorPoint(ccp(0,0.5))
    pLb2:setPosition(ccp(pSp2:getPositionX()+pSp2:getContentSize().width-15, pSp2:getPositionY()))
    bkg1:addChild(pLb2)

    --------------------

    self.curBuyNum=1
    local hasNum=playerVoApi:getGems()
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.buyLb1 then
            self.curBuyNum=count
            self.buyLb1:setString( getlocal("ac_redbagback_lb3",{count,hasNum}) )
            self.buyLb2:setString( count*vo.ratio )
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(1);
    slider:setMaximumValue(hasNum);
    slider:setValue(1);
    slider:setPosition(ccp(bw*0.5,bh-230))
    bkg1:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-5,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    bkg1:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+5,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    bkg1:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local buy_zsp=LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    buy_zsp:setAnchorPoint(ccp(0,0.5))
    buy_zsp:setScale(1.5)
    buy_zsp:setPosition(200,dy-50)
    bkg1:addChild(buy_zsp)

    local buy_plb = GetTTFLabel(getlocal("ac_redbagback_lb3",{1,hasNum}),22)
    buy_plb:setAnchorPoint(ccp(0,0.5))
    buy_plb:setPosition(ccp(buy_zsp:getPositionX()+buy_zsp:getContentSize().width+15,buy_zsp:getPositionY()))
    bkg1:addChild(buy_plb)
    self.buyLb1=buy_plb

    local award = FormatItem(vo.item,true,true)[1]
    local buy_psp = G_getItemIcon(award,100,true,self.layerNum)
    buy_psp:setAnchorPoint(ccp(0,0.5))
    buy_psp:setScale(0.7)
    buy_psp:setTouchPriority(-(self.layerNum-1)*20-23)
    buy_psp:setPosition(buy_zsp:getPositionX()-10,buy_zsp:getPositionY()-40)
    bkg1:addChild(buy_psp)

    local buy_plb2 = GetTTFLabel("1",22)
    buy_plb2:setAnchorPoint(ccp(0,0.5))
    buy_plb2:setPosition(ccp(buy_psp:getPositionX()+buy_psp:getContentSize().width-20,buy_psp:getPositionY()))
    bkg1:addChild(buy_plb2)
    self.buyLb2=buy_plb2

    ----------------

    local closeBtn1=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",closeFun1,2)
    closeBtn1:setAnchorPoint(ccp(1,1))
    local closeMenu1=CCMenu:createWithItem(closeBtn1);
    closeMenu1:setTouchPriority(-(self.layerNum-1)*20-22);
    closeMenu1:setPosition(ccp(bw,bh))
    bkg1:addChild(closeMenu1)

    local function sureFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wcguess then
                acWcguessVoApi:updata(sData.data.wcguess)
                playerVoApi:setGems(playerVoApi:getGems()-self.curBuyNum)
                self:update()
                closeFun1()
            end
        end
        socketHelper:wcguess_exchange(self.curBuyNum,realSwitchSubTab)
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("activity_loversDay_tab2"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(bw*0.5,20))
    bkg1:addChild(btn2)
end

function acWcguess2Dialog:update()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.hasLb then
        local vo=acWcguessVoApi:getAcVo()
        local pNum=bagVoApi:getItemNumId(vo.itemId)
        self.hasLb:setString(pNum)
        self.curBuyNum=pNum
        
        if self:isOver() then
            self.plusSp:setPosition(9999,0)
        else
            self.plusSp:setPosition(ccp(self.hasLb:getPositionX()+self.hasLb:getContentSize().width+5, self.hasLb:getPositionY()))
        end
    end
end

function acWcguess2Dialog:isOver()
    local vo=acWcguessVoApi:getAcVo()
    local isOver=vo.st>base.serverTime or vo.time<base.serverTime
    return isOver
end

function acWcguess2Dialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





