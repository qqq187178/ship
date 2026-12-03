acVipkhDialog = commonDialog:new()

function acVipkhDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    require "luascript/script/config/gameconfig/vipkhCfg"
    local vo=acVipkhVoApi:getAcVo()
    local cfg=vipkhCfg["cfg"..vo.version]
    vo:updateSpecialData(cfg)
    return nc;
end

function acVipkhDialog:initTableView()
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.vipkh then
                acVipkhVoApi:updata(sData.data.vipkh)
            end
            
            self:initTitle()
        end
    end
    socketHelper:vipkh_refresh(getRawardCallback)
end

function acVipkhDialog:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-90))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acVipkhVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_vipkh_desc1"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_vipkh_info3"),"\n",getlocal("ac_vipkh_info2"),"\n",getlocal("ac_vipkh_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-11)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    local sy=G_VisibleSizeHeight-250
    local topH=260
    self:initCell0(self.bgLayer,sy,topH)

    self.btnTb={}
    sy=sy-topH-90
    self.sIx=1
    for i=1,4 do
        local function touch(ss,object,tag)
            self.sIx=tag
            self.cellH=self:getCellHByIdx(1)
            self:updateUI()
        end
        local tabBtns=LuaCCSprite:createWithSpriteFrameName("acPdd_btn1.png",touch)
        tabBtns:setAnchorPoint(ccp(0.5,0.5))
        tabBtns:setTag(i)
        tabBtns:setTouchPriority(-(self.layerNum-1)*20-3);
        tabBtns:setPosition(-35+140*i,sy+25)
        self.bgLayer:addChild(tabBtns)

        local tabBtns2=LuaCCSprite:createWithSpriteFrameName("acPdd_btn2.png",touch)
        tabBtns2:setAnchorPoint(ccp(0.5,0.5))
        tabBtns2:setTag(i)
        tabBtns2:setTouchPriority(-(self.layerNum-1)*20-3);
        tabBtns2:setPosition(-35+140*i,sy+25)
        self.bgLayer:addChild(tabBtns2)
        self.btnTb[i]=tabBtns2

        local btnStr=getlocal("ac_vipkh_shop"..i)
        local btnLb = GetTTFLabel(btnStr,G_getLS(22,18))
        btnLb:setAnchorPoint(ccp(0.5,0.5))
        btnLb:setPosition(tabBtns:getPositionX(),tabBtns:getPositionY())
        self.bgLayer:addChild(btnLb)
    end

    self.cellH=self:getCellHByIdx(1)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy-35),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acVipkhDialog:getCellHByIdx(idx)
    local vo=acVipkhVoApi:getAcVo()
    
    local cellH=0
    for i=1,idx do
        local len=#vo.shopList[self.sIx]
        local len1=math.ceil(len/3)
        local addH=80+len1*250
        cellH=cellH+addH
    end
    return cellH
end

function acVipkhDialog:getCellSize()
    return CCSizeMake(G_VisibleSizeWidth,self:getCellHByIdx(1))
end

function acVipkhDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    print(self:getCellSize().height)
    return self:getCellSize()
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    for i=1,4 do
        self.btnTb[i]:setVisible(false)
    end
    self.btnTb[self.sIx]:setVisible(true)

    self:initCellOther(cell,self.sIx)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acVipkhDialog:initCell0(cell,sy,bkgH)
    local vo=acVipkhVoApi:getAcVo()
    local bkgW=G_VisibleSizeWidth-40
    -- local vipLb = GetTTFLabel(getlocal("ac_vipkh_lb5",{playerVoApi:getVipLevel()}),G_getLS(25,20))
    -- vipLb:setAnchorPoint(ccp(0,1))
    -- vipLb:setPosition(20,sy)
    -- vipLb:setColor(G_ColorYellow)
    -- cell:addChild(vipLb)

    local gemsLb = GetTTFLabel(getlocal("ac_movgazh1_tab2_lb5",{vo.gems}),G_getLS(25,16))
    gemsLb:setAnchorPoint(ccp(0.5,1))
    gemsLb:setPosition(bkgW*0.5,sy)
    gemsLb:setColor(ccc3(103,237,113))
    cell:addChild(gemsLb)

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(bkgW, bkgH))
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setPosition(20,sy-35)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-10)
    cell:addChild(backSprie)

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("ac_double112018_bkg3.png",function()end)
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setPosition(bkgW*0.5,bkgH)
    backSprie:addChild(titleBkg,10)

    local titleLb = GetTTFLabelWrap(getlocal("ac_vipkh_lb4"),G_getLS(25,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
    titleLb:setColor(ccc3(227,139,105))
    titleBkg:addChild(titleLb)

    -- local gemsLb = GetTTFLabel(getlocal("ac_movgazh1_tab2_lb5",{vo.gems}),G_getLS(25,16))
    -- gemsLb:setAnchorPoint(ccp(0,0))
    -- gemsLb:setPosition(10,20)
    -- gemsLb:setColor(ccc3(103,237,113))
    -- backSprie:addChild(gemsLb)

    self.unlockLb=GetTTFLabelWrap("",G_getLS(25,20),CCSizeMake(440,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    self.unlockLb:setAnchorPoint(ccp(0,0))
    self.unlockLb:setPosition(ccp(10,10))
    backSprie:addChild(self.unlockLb)

    self.vipLb = GetTTFLabel(getlocal("ac_vipkh_lb5",{playerVoApi:getVipLevel()}),G_getLS(25,20))
    self.vipLb:setAnchorPoint(ccp(0,0))
    self.vipLb:setPosition(10,20)
    self.vipLb:setColor(G_ColorYellow)
    backSprie:addChild(self.vipLb)

    local function touch(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            G_goToDialog("gb",self.layerNum,true)
        end
    end
    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx,getlocal("ac_anniversary2_btn_gocharge"),25)
    btnItem1:setAnchorPoint(ccp(1,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-11);
    btn1:setPosition(bkgW-20,20)
    backSprie:addChild(btn1)

    self:initProgress(backSprie)
end

function acVipkhDialog:initProgress(bkg)
    local vo=acVipkhVoApi:getAcVo()
    local curNum = vo.gems
    local maxNum = vo.rechargeNum[#vo.rechargeNum]
    local bkgw=bkg:getContentSize().width*0.5
    local bkgh=bkg:getContentSize().height
    -- local percentStr = curNum.."/"..maxNum
    local percent = curNum/maxNum*100
    AddProgramTimer(bkg,ccp(bkgw*0.5+150,135),225,226,percentStr,"ac_germancard_pro2.png","ac_germancard_pro1.png",227,1,1)--225 前面图片 226 数字 227 背景图片
    local progress =bkg:getChildByTag(225)
    local progressBg = bkg:getChildByTag(227)
    progress:setAnchorPoint(ccp(0.5,0.5)) 
    progressBg:setAnchorPoint(ccp(0.5,0.5))
    progress =tolua.cast(progress,"CCProgressTimer")
    progress:setPercentage(percent)

    progress:setScaleX(1.3)
    progressBg:setScaleX(1.3)

    -- tolua.cast(progress:getChildByTag(226),"CCLabelTTF"):setString(percentStr)

    for k,v in pairs(vo.rechargeNum) do
        local posx=v/maxNum*progressBg:getContentSize().width
        local titleLb = GetTTFLabel(getlocal("ac_vipkh_shop"..k),G_getLS(22,16))
        titleLb:setAnchorPoint(ccp(0.5,0))
        titleLb:setPosition(posx,progressBg:getContentSize().height+30)
        titleLb:setScaleX(0.7)
        progressBg:addChild(titleLb)

        local lockStr="acVipkh_lockOpen.png"
        if vo.gems<v then
            lockStr="acVipkh_lock.png"
        end
        local lockSp = LuaCCSprite:createWithSpriteFrameName(lockStr,function()end)
        lockSp:setAnchorPoint(ccp(0.5,0))
        lockSp:setPosition(posx*1.3+progressBg:getPositionX()-progressBg:getContentSize().width*0.5*1.3,progressBg:getPositionY()-progressBg:getContentSize().height*0.5)
        -- lockSp:setScaleX(0.7)
        bkg:addChild(lockSp,10)

        local numLb = GetTTFLabel(v,22)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(posx,0)
        numLb:setScaleX(0.7)
        progressBg:addChild(numLb)
    end
end

function acVipkhDialog:initCellOther(cell,idx)
    local vo=acVipkhVoApi:getAcVo()
    local len=#vo.shopList[self.sIx]
    local len1=math.ceil(len/3)
    local sy=self.cellH - self:getCellHByIdx(0)

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("acDjjy_list_title1.png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(35,sy)
    cell:addChild(titleBkg,10)
    sy=sy-titleBkg:getContentSize().height-10

    local titleLb = GetTTFLabel(getlocal("ac_vipkh_lb1",{getlocal("ac_vipkh_shop"..idx)}),25)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(15,titleBkg:getContentSize().height*0.5)
    titleBkg:addChild(titleLb)

    for ss=1,len1 do
        local tw=G_VisibleSizeWidth-20
        local posTb={tw*0.2,tw*0.52,tw*0.83}
        for i=1,3 do
            local ixs=(ss-1)*3+i
            if ixs>len then
                return cell
            end

            local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
            cellSp:setAnchorPoint(ccp(0.5,1))
            cellSp:setPosition(posTb[i],sy-(ss-1)*250)
            cell:addChild(cellSp,10)

            local cfg=vo.shopList[idx][ixs]
            local buyNum=vo.shop[idx][ixs]
            self:initCell(cellSp,ixs,cfg,buyNum,idx)
        end
    end

    --[[
    local needGems=vo.rechargeNum[idx]
    if vo.gems<needGems then
        local bkgH=len1*250
        local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,bkgH))
        maskBkg:setAnchorPoint(ccp(0,1))
        maskBkg:setPosition(ccp(20,sy))
        maskBkg:setOpacity(200)
        cell:addChild(maskBkg,30)
        maskBkg:setTouchPriority(-(self.layerNum-1)*20-2)
        maskBkg:setIsSallow(true)
        self.maskBkg=maskBkg

        local maskLb=GetTTFLabelWrap(getlocal("ac_vipkh_lb3",{needGems}),25,CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maskLb:setAnchorPoint(ccp(0.5, 1))
        maskLb:setColor(G_ColorRed)
        maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height-100))
        maskBkg:addChild(maskLb)

        local function touch(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                G_goToDialog("gb",self.layerNum,true)
            end
        end
        local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,idx,getlocal("ac_anniversary2_btn_gocharge"),25)
        btnItem1:setAnchorPoint(ccp(0.5,1))
        local btn1=CCMenu:createWithItem(btnItem1);
        btn1:setTouchPriority(-(self.layerNum-1)*20-3);
        btn1:setPosition(maskLb:getPositionX(),maskLb:getPositionY()-50)
        maskBkg:addChild(btn1)
    end
    ]]
end

function acVipkhDialog:initCell(cell,ixs,cfg,boughtNum,idx)
    local vo=acVipkhVoApi:getAcVo()
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=cfg.limit-boughtNum
    local zheNum=math.floor(cfg.value/cfg.price*100)
    local curPrice=cfg.value
    local cellw=cell:getContentSize().width
    local cellh=cell:getContentSize().height

    local function touch(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local vo=acVipkhVoApi:getAcVo()
            if vo == nil then
                do return end
            else
                local needGems=vo.rechargeNum[self.sIx]
                if vo.gems<needGems then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_vipkh_lb3",{needGems}),30)
                    do return end
                end
            end     
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.vipkh then
                    G_dadian2("ac_vipkh_"..idx.."_"..ixs,1)
                    playerVoApi:setGems(playerVoApi:getGems()-curPrice)

                    acVipkhVoApi:updata(sData.data.vipkh)
                    FormatItem2(sData.data.vipkh.reward,true,true)
                    self:updateUI()
                end
            end

            local function sureFun()
                socketHelper:vipkh_shop(idx,ixs,1,realSwitchSubTab)
            end

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{curPrice}),nil,self.layerNum+1)
        end
    end

    -- itemInfo.pic="Icon_BG.png"
    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(cellw*0.5,cellh-15)
    cell:addChild(icon,1)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,20)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.limit}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(cellw*0.5,sy-25)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-60,sy-75)
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(cfg.price,25)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()+15)
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    rline:setAnchorPoint(ccp(0,0.5))
    cell:addChild(rline)

    local costStr2 = GetTTFLabel(curPrice,22)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY()-10)
    cell:addChild(costStr2,1)
    costStr2:setColor(G_ColorGreen)

    local btnItem1=GetButtonItem("acPdd_btn3.png","acPdd_btn4.png","acPdd_btn4.png",touch,idx,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(cellw*0.5,8))
    cell:addChild(btn1)

    if canBuyNum<1 then
        btnItem1:setEnabled(false)
    end

    if playerVoApi:getVipLevel()<cfg.vipNeed then
        btnItem1:setVisible(false)

        local vipLb = GetTTFLabelWrap(getlocal("ac_vipkh_lb2",{cfg.vipNeed}),G_getLS(22,18),CCSizeMake(cellw-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        vipLb:setAnchorPoint(ccp(0.5,0.5))
        vipLb:setPosition(cellw*0.5,35)
        cell:addChild(vipLb)
        vipLb:setColor(G_ColorRed)
    end

    local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
    sellIcon:setPosition(0,cellh-8)
    sellIcon:ignoreAnchorPointForPosition(false)
    sellIcon:setAnchorPoint(ccp(0,1))
    cell:addChild(sellIcon,10)

    local saleNumStr = GetTTFLabel("-"..(100-zheNum).."%",25)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
    saleNumStr:setRotation(-45)
    sellIcon:addChild(saleNumStr)
end

function acVipkhDialog:updateUI()
    if acVipkhVoApi:isOver()==true then
        self:close()
        do return end
    end
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(ccp(recordPoint.x,0))
    end
    if self.unlockLb then
        local vo=acVipkhVoApi:getAcVo()
        if vo then
            local needGems=vo.rechargeNum[self.sIx]
            if vo.gems<needGems then
                self.unlockLb:setString(getlocal("ac_vipkh_lb3",{needGems}))
                self.unlockLb:setColor(G_notOwnedColor)
            else
                self.unlockLb:setString(getlocal("command_finish_tip"))
                self.unlockLb:setColor(G_ownedColor)
            end
            if self.vipLb then
                self.vipLb:setPositionY(self.unlockLb:getPositionY() + self.unlockLb:getContentSize().height+10)
            end
        end
    end
end

function acVipkhDialog:dispose()
    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.unlockLb = nil
    self.vipLb = nil
end
