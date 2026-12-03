acZjzbTab1=commonDialog:new()

function acZjzbTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acZjzbTab1:init(layerNum,callBack)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.callBack=callBack

    self.sTb={0,0,0,0}
    self:initTableView()
    return self.bgLayer
end

function acZjzbTab1:initTableView()
    local vo=acZjzbVoApi:getAcVo()
    local acVo=acZjzbVoApi:getAcVo()
    local cfg=vo.acCfg

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/ac_zjzb_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(xxBkg)

    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp1:setAnchorPoint(ccp(0,1))
    lineSp1:setPosition(0,0)
    xxBkg:addChild(lineSp1)

    -- local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),G_getLS(22,18))
    -- timeTime:setAnchorPoint(ccp(0,1))
    -- timeTime:setColor(G_ColorYellowPro)
    -- timeTime:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-180)
    -- self.bgLayer:addChild(timeTime)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,24)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-165)
    self.bgLayer:addChild(timeLb)
    -- timeLb:setColor(G_ColorYellow)

    -- local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_hdlz_tab1_desc"),22,kCCTextAlignmentLeft)
    -- desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    -- desLabel:setMaxDisToBottomOrTop(70)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(10, 5))
    -- backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_zjzb_tab1_info3"),"\n",getlocal("ac_zjzb_tab1_info2"),"\n",getlocal("ac_zjzb_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(G_VisibleSizeWidth-40,G_VisibleSizeHeight-190)
    self.bgLayer:addChild(menuDesc,1)

    self.tvH=G_VisibleSizeHeight - 195
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 0))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acZjzbTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acZjzbVoApi:getAcVo()
    local cfg=vo.acCfg

    local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
    cellSp:setAnchorPoint(ccp(1,1))
    cellSp:setPosition(G_VisibleSizeWidth-50,self.tvH+12)
    cellSp:setScale(0.95)
    cell:addChild(cellSp)

    self:initCell(cellSp)

    local descLb = GetTTFLabelWrap(getlocal("ac_zjzb_lb5",{cfg.scoreNeed[1],cfg.scoreNeed[2],cfg.scoreNeed[3],cfg.scoreNeed[4],cfg.discountStep[#cfg.discountStep]*10}), G_getLS(20,14), CCSizeMake(620, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setPosition(G_VisibleSizeWidth*0.5, self.tvH-cellSp:getContentSize().height-10)
    cell:addChild(descLb)
    descLb:setColor(G_ColorYellowPro)

    if G_is5x(true,false)==false then
        cellSp:setScale(0.9)
    end

    ---add progress
    local sy=G_VisibleSizeHeight-500
    local numTb=vo.p or {0,0,0}
    for ii=1,3 do
        local proTLb1 = GetTTFLabel(getlocal("ac_zjzb_lb"..ii,{numTb[ii]}),22)
        proTLb1:setAnchorPoint(ccp(0,1))
        proTLb1:setPosition(15, sy)
        cell:addChild(proTLb1)

        sy=sy-G_is5x(50,38)
        AddProgramTimer(cell,ccp(G_VisibleSizeWidth*0.5,sy),100+ii,12,nil,"ac_zjzb_proBkg.jpg","ac_zjzb_pro"..ii..".jpg",110+ii,1,1)
        timerSprite1 = cell:getChildByTag(100+ii)
        timerSp1=tolua.cast(timerSprite1,"CCProgressTimer")

        local perNum=0
        local curNum=numTb[ii]
        local maxNum=cfg.scoreNeed[#cfg.scoreNeed]
        local p1=cfg.scoreNeed[1]
        local p2=(cfg.scoreNeed[2]-cfg.scoreNeed[1])
        local p3=(cfg.scoreNeed[3]-cfg.scoreNeed[2])
        local p4=(cfg.scoreNeed[4]-cfg.scoreNeed[3])
        if curNum<p1 then
            perNum=curNum/p1*0.25
            -- print(curNum..".....p1......"..perNum)
        else
            perNum=0.25
            curNum=curNum-p1
            if curNum<p2 then
                perNum=curNum/p2*0.25+perNum
                -- print(curNum..".....p2......"..perNum)
            else
                perNum=0.5
                curNum=curNum-p2
                if curNum<p3 then
                    perNum=curNum/p3*0.25+perNum
                    -- print(curNum..".....p3......"..perNum)
                else
                    perNum=0.75
                    curNum=curNum-p3
                    if curNum<p4 then
                        perNum=curNum/p4*0.25+perNum
                        -- print(curNum..".....p4......"..perNum)
                    else
                        perNum=1
                    end
                end
            end
        end
        timerSp1:setPercentage(perNum*100)

        for jj=1,3 do
            local lineSp = CCSprite:createWithSpriteFrameName("ac_zjzb_proLine.jpg")
            lineSp:setAnchorPoint(ccp(0,0.5))
            lineSp:setPosition(15+151.5*jj,sy)
            cell:addChild(lineSp,2)
        end

        local ppTb={p1,p2,p3,p4}
        for jj2=1,4 do
            local proLb = GetTTFLabel(ppTb[jj2],18)
            proLb:setAnchorPoint(ccp(0.5,0.5))
            proLb:setPosition(15+151.5*0.5+151.5*(jj2-1),sy)
            cell:addChild(proLb,3)
        end

        sy=sy-G_is5x(35,10)
    end

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        if self.sTb[tag]==0 and cfg.giftList[tag].r then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zjzb_lb9"),30)
            do return end
        end
        
        if vo.r[tag]==0 then
            if math.min(vo.p[1], vo.p[2], vo.p[3]) < cfg.scoreNeed[tag] then
                self.callBack()
            else
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zjzb then
                        acZjzbVoApi:updateData(sData.data.zjzb)
                        
                        FormatItem2(sData.data.zjzb.reward,true,true)
                        self:updateUI()
                    end
                end
                socketHelper:zjzb_get(tag,self.sTb[tag]==0 and 1 or self.sTb[tag],realSwitchSubTab)
            end
        end
    end
    
    local iconW=60
    for ii2=1,4 do
        local cellBkg = CCSprite:createWithSpriteFrameName("ac_zjzb_bkg2.png")
        cellBkg:setAnchorPoint(ccp(0,0))
        cellBkg:setPosition(28+150*(ii2-1),G_is5x(50,20))
        cell:addChild(cellBkg)

        local cW=cellBkg:getContentSize().width
        local cH=cellBkg:getContentSize().height
        local descLb = GetTTFLabelWrap(getlocal("ac_zjzb_lb6"), G_getLS(22,16), CCSizeMake(130, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5, 0.5))
        descLb:setPosition(cW*0.5, cH-25)
        cellBkg:addChild(descLb)

        local itemInfo=FormatItem(cfg.giftList[ii2].get,true,true)[1]
        local icon, iconScale = G_getItemIcon(itemInfo, iconW, true, self.layerNum)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setPosition(cW*0.5,cH-50)
        cellBkg:addChild(icon)

        G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum)

        local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
        picNumsStr:setAnchorPoint(ccp(0,0))
        picNumsStr:setPosition(ccp(icon:getPositionX()-iconW*0.5+5,icon:getPositionY()-iconW))
        cellBkg:addChild(picNumsStr,2)

        local descLb = GetTTFLabelWrap(getlocal("ac_zjzb_lb7"), G_getLS(22,16), CCSizeMake(130, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5, 0.5))
        descLb:setPosition(cW*0.5, cH-140)
        cellBkg:addChild(descLb)

        local r2=cfg.giftList[ii2].r
        if r2 then
            local function selectHandler()
                local function callFun(six)
                    self.sTb[ii2]=six
                    self:updateUI()
                end
                local td = acZjzbSelectDialog:new()
                td:init(self.layerNum+1,callFun,r2)
            end
            local icon,iconScale
            if self.sTb[ii2] and self.sTb[ii2]>0 then
                local itemInfo2=FormatItem(r2,true,true)[self.sTb[ii2]]
                icon, iconScale = G_getItemIcon(itemInfo2, iconW, false, self.layerNum,selectHandler)
                icon:setAnchorPoint(ccp(0.5,1))
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(cW*0.5,cH-160)
                cellBkg:addChild(icon)

                local picNumsStr = GetTTFLabel("x"..itemInfo2.num,25)
                picNumsStr:setAnchorPoint(ccp(1,0))
                picNumsStr:setPosition(ccp(icon:getPositionX()+iconW*0.5,icon:getPositionY()-iconW))
                cellBkg:addChild(picNumsStr,2)
            else
                icon = LuaCCSprite:createWithSpriteFrameName("blueBg.png",selectHandler)
                iconScale=iconW/icon:getContentSize().width
                icon:setAnchorPoint(ccp(0.5,1))
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(cW*0.5,cH-160)
                icon:setScale(iconScale)
                cellBkg:addChild(icon)

                local icon2 = LuaCCSprite:createWithSpriteFrameName("ac_zjzb_random.png",selectHandler)
                icon2:setAnchorPoint(ccp(0.5,0.5))
                icon2:setPosition(icon:getContentSize().width*0.5,icon:getContentSize().height*0.5)
                icon:addChild(icon2)
            end

            local selSp=CCSprite:createWithSpriteFrameName("ac_yhhz_turn.png")
            selSp:setAnchorPoint(ccp(0,0))
            selSp:setScale(1/iconScale*0.6)
            selSp:setPosition(5,5)
            icon:addChild(selSp,2)
        end

        local btnStr=""
        if vo.r[ii2]==1 then
            btnStr="ac_anniversary2_btn_got"
        else
            if math.min(vo.p[1], vo.p[2], vo.p[3]) < cfg.scoreNeed[ii2] then
                btnStr="ac_zjzb_lb8"
            else
                btnStr="ac_anniversary2_btn_get"
            end
        end
        local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,ii2,getlocal(btnStr),25)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        btnItem1:setScale(0.8)
        local btn1=CCMenu:createWithItem(btnItem1);
        btn1:setTouchPriority(-(self.layerNum-1)*20-2);
        btn1:setPosition(ccp(cW*0.5,5))
        cellBkg:addChild(btn1)

        if vo.r[ii2]==1 then
            btnItem1:setEnabled(false)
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

function acZjzbTab1:initCell(cell)
    local vo=acZjzbVoApi:getAcVo()
    local cfg=vo.acCfg
    local rd=cfg.specialItem
    local itemInfo=FormatItem(rd,true,true)[1]

    local jdNum=1
    local minNum=math.min(vo.p[1], vo.p[2], vo.p[3])
    if minNum < cfg.scoreNeed[1] then
        jdNum=1
    elseif minNum < cfg.scoreNeed[2] then
        jdNum=2
    elseif minNum < cfg.scoreNeed[3] then
        jdNum=3
    elseif minNum < cfg.scoreNeed[4] then
        jdNum=4
    else
        jdNum=5
    end

    local canBuyNum=vo.big==0 and 1 or 0
    local zheNum=cfg.discountStep[jdNum]*100
    local curPrice=cfg.priceStep[jdNum]

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.zjzb then
                acZjzbVoApi:updateData(sData.data.zjzb)
                
                local diffGems = playerVoApi:getGems()-curPrice
                playerVoApi:setValue("gems",diffGems)

                FormatItem2(sData.data.zjzb.reward,true,true)
                self:updateUI()
            end
        end
        local function callFun() 
            socketHelper:zjzb_buy(realSwitchSubTab)
        end
        G_checkGem(curPrice,getlocal("championshipWar_second_tip_des",{curPrice}),self.layerNum,callFun)
    end

    local bkgW=cell:getContentSize().width
    local bkgH=cell:getContentSize().height
    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(bkgW*0.5,bkgH-15)
    cell:addChild(icon,1)

    G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(0,0))
    picNumsStr:setPosition(ccp(8,5))
    icon:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,1}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(bkgW*0.5,sy-25)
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

    local btnItem1=GetButtonItem("acPdd_btn1.png","acPdd_btn2.png","acPdd_btn2.png",touch,1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(bkgW*0.5,8))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
    end

    local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
    sellIcon:setPosition(0,bkgH)
    sellIcon:ignoreAnchorPointForPosition(false)
    sellIcon:setAnchorPoint(ccp(0,1))
    cell:addChild(sellIcon,10)

    local saleNumStr = GetTTFLabel("-"..zheNum.."%",20)
    saleNumStr:setAnchorPoint(ccp(0.5,0.5))
    saleNumStr:setPosition(sellIcon:getContentSize().width-55,sellIcon:getContentSize().height-30)
    saleNumStr:setRotation(-45)
    sellIcon:addChild(saleNumStr)
end

function acZjzbTab1:updateUI()
    local acVo = acZjzbVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZjzbTab1:dispose()
end





