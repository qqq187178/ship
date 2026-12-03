acWcguessDialog=commonDialog:new()

function acWcguessDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acWcguessDialog:showDialog(layerNum)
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
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acWcguess.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acWqyf.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local openDialog=acWcguessDialog:new()
            local tabTb = {getlocal("ac_wcguess_tab1"),getlocal("ac_wcguess_tab2"),getlocal("ac_wcguess_tab3")}
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_Wcguess2_title"),true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end

    socketHelper:wcguess_refresh(realSwitchSubTab)
end

function acWcguessDialog:show()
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

function acWcguessDialog:getTabBtnPic(tabNum)
    return "wcguess_tab2.png","wcguess_tab1.png"
end

function acWcguessDialog:resetTab()
    local index=0
    local sx=(G_VisibleSizeWidth-580)*0.5+self.allTabs[1]:getContentSize().width*0.5+5
    local sy=G_VisibleSizeHeight-(G_VisibleSizeHeight-820)*0.5-55
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(sx,sy)
        elseif index==1 then
            tabBtnItem:setPosition(sx+193,sy)
        elseif index==2 then
            tabBtnItem:setPosition(sx+385,sy)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acWcguessDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        -- local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        -- tabBtnLabel:setColor(G_attributeColor)
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:update()
        else
            v:setEnabled(true)
        end
    end
end

function acWcguessDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,254,244))
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(87,182,236))

         end
    end
end

function acWcguessDialog:initTableView()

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
    logoSp:setPosition(ccp(self.bkg:getPositionX()-self.bkg:getContentSize().width*0.5-20, self.bkg:getPositionY()+self.bkg:getContentSize().height*0.5+50))
    self.bgLayer:addChild(logoSp,30)
    logoSp:setScale(0.9)

    self:initTitle()
    self:tabClickColor(0)

    return self.bgLayer
end

function acWcguessDialog:initTitle()
    self.cellH=self.bkgH-130
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.cellH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,5))
    self.bkg:addChild(tv)
    self.tv=tv
end

function acWcguessDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,self.cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWcguessVoApi:getAcVo()
    local sy=self.cellH
    self.tabBtnTb={}

    local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_down_bg.png", CCRect(10, 10, 90, 90), function () end)
    downBg:setContentSize(CCSizeMake(self.bkgW-20, sy-145))
    downBg:setAnchorPoint(ccp(0, 0))
    cell:addChild(downBg)
    downBg:setPosition(10,85)

    local lineSp = CCSprite:createWithSpriteFrameName("ac_wcx_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(self.bkgW*0.5, 240))
    lineSp:setScaleX(2.5)
    cell:addChild(lineSp)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr={" ", getlocal("ac_wcguess_tab1_info4")," ", getlocal("ac_wcguess_tab1_info3"), " ", getlocal("ac_wcguess_tab1_info2"), " ", getlocal("ac_wcguess_tab1_info1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("acSjb_info.png", "acSjb_info_Down.png", "acSjb_info.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    menuDesc:setPosition(80,sy-25)
    cell:addChild(menuDesc)

    local acLabel = GetTTFLabel(getlocal("ac_wcguess_timeLb"),22)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(self.bkgW*0.5, sy))
    cell:addChild(acLabel)
    acLabel:setColor(G_ColorGreen)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.time)
    if vo.time<base.serverTime then
        acLabel:setString(getlocal("ac_wcguess_lb21"))
        -- timeStr=G_getDataTimeStr()
        local stTmie=vo.stage[self.selectedTabIndex+1][1]
        local etTime=stTmie+48*3600
        timeStr=activityVoApi:getActivityTimeStr(stTmie,etTime)
    end
    local timeLb=GetTTFLabel(timeStr,22)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()-25))
    cell:addChild(timeLb)

    local function dzFun()
        self:showDZPanel()
    end
    local dzBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",dzFun,2,getlocal("ac_wcguess_lb11"),25)
    dzBtn:setAnchorPoint(ccp(1,0.5))
    dzBtn:setScale(0.6)
    local dzMenu=CCMenu:createWithItem(dzBtn);
    dzMenu:setTouchPriority(-(self.layerNum-1)*20-3);
    dzMenu:setPosition(ccp(self.bkgW-20,acLabel:getPositionY()-25))
    cell:addChild(dzMenu)

    self.ch=80
    local tvh=440
    local function callBack(...)
      return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,tvh-15),nil)
    tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv2:setAnchorPoint(ccp(0,0))
    tv2:setPosition(ccp(0,sy-tvh-60))
    tv2:setMaxDisToBottomOrTop(120)
    cell:addChild(tv2)
    self.tv2=tv2

    local mask2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    mask2:setTouchPriority(-(self.layerNum-1)*20-3)
    mask2:setAnchorPoint(ccp(0,0))
    mask2:setContentSize(CCSizeMake(self.bkgW,lineSp:getPositionY()))
    mask2:setOpacity(0)
    mask2:setPosition(ccp(0,0))
    self.bkg:addChild(mask2)

    local nullLb = GetTTFLabelWrap(getlocal("ac_wcguess_null_desc"..self.selectedTabIndex),22,CCSizeMake(self.bkgW-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    nullLb:setAnchorPoint(ccp(0.5,0.5))
    nullLb:setPosition(ccp(self.bkgW*0.5, lineSp:getPositionY()-80))
    cell:addChild(nullLb)

    local len=4
    local sx=self.bkgW*0.2
    local sy=sy-tvh-75
    if self.selectedTabIndex==0 then
        len=4
        sx=self.bkgW*0.2
    elseif self.selectedTabIndex==1 then
        len=2
        sx=self.bkgW*0.33
    else
        len=1
        sx=self.bkgW*0.5
    end
    
    local curSe=vo.se[self.selectedTabIndex+1]
    local ii1=0
    for k,v in pairs(curSe) do
        ii1=ii1+1
        local cix=k
        local pic=""
        local num=0
        local kix=0
        for k2,v2 in pairs(vo.guess) do
            if v2.key==k then
                pic=v2.pic
                num=v2.odds[self.selectedTabIndex+1]
                kix=k2
            end
        end
        self:setSelectCell(cell,{pic,num,v,kix},sx*ii1,sy)
    end

    local award = FormatItem(vo.item,true,true)[1]
    local qiuPiaoSp = G_getItemIcon(award,100,true,self.layerNum)
    qiuPiaoSp:setScale(0.8)
    qiuPiaoSp:setAnchorPoint(ccp(0,0.5))
    qiuPiaoSp:setTouchPriority(-(self.layerNum-1)*20-3)
    qiuPiaoSp:setPosition(ccp(30,40))
    cell:addChild(qiuPiaoSp)

    local pNum=bagVoApi:getItemNumId(vo.itemId)
    local hasLb = GetTTFLabel(pNum,22)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(ccp(qiuPiaoSp:getPositionX()+85, qiuPiaoSp:getPositionY()))
    cell:addChild(hasLb)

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
    if self:isOver()==false then
        cell:addChild(plusSp)
    end

    local isXZ=vo.con and vo.con[self.selectedTabIndex+1]==1
    local xzBtnStr="ac_wcguess_lb4"
    if isXZ then
        xzBtnStr="ac_wcguess_lb10"
    end
    local function xzFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wcguess then
                acWcguessVoApi:updata(sData.data.wcguess) 
                self:update()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wcguess_lb18"),30)
            end
        end
        local function goFun()
            socketHelper:wcguess_confirm(self.selectedTabIndex+1,realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFun,getlocal("dialog_title_prompt"),getlocal("ac_wcguess_lb19"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    local xzBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",xzFun,2,getlocal(xzBtnStr),25)
    xzBtn:setAnchorPoint(ccp(1,0.5))
    xzBtn:setScale(0.8)
    local xzMenu=CCMenu:createWithItem(xzBtn);
    xzMenu:setTouchPriority(-(self.layerNum-1)*20-3);
    xzMenu:setPosition(ccp(self.bkgW-20,qiuPiaoSp:getPositionY()))
    cell:addChild(xzMenu)

    if isXZ then
        xzBtn:setEnabled(false)
    end
    if vo.se and vo.se[self.selectedTabIndex+1] and SizeOfTable(vo.se[self.selectedTabIndex+1])>0 then
        nullLb:setString("")
    else
        xzBtn:setEnabled(false)
    end
    if self:isOver() then
        xzBtn:setEnabled(false)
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

function acWcguessDialog:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,(self.ch+2)*8)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWcguessVoApi:getAcVo()
    local sy=(self.ch+2)*8

    local cw=260
    local ch=self.ch
    local m2=0
    for m2,v1 in pairs(vo.guess) do
        local bgkstr="wcguess_cellBkg2.png"
        local curSe=vo.se[self.selectedTabIndex+1]
        local seLen=0
        for k2,v2 in pairs(curSe) do
            if v1.key==k2 then
                bgkstr="wcguess_cellBkg1.png"
                break
            end
            seLen=seLen+1
        end
        local cx=m2%2==1 and 20 or self.bkgW*0.5+20
        local cy=sy-(math.ceil(m2/2)-1)*(ch+2)
        local function selectCountryFun(a,b,tag)
            if self.tv2 and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==true then
                return
            end

            local isXZ=vo.con and vo.con[self.selectedTabIndex+1]==1
            if isXZ then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wcguess_lb20"),30)
                do return end
            end

            if self:isOver() then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wcguess_lb9"),30)
                do return end
            end

            local isFull1=seLen>=4 and self.selectedTabIndex==0
            local isFull2=seLen>=2 and self.selectedTabIndex==1
            local isFull3=seLen>=1 and self.selectedTabIndex==2
            if isFull1 or isFull2 or isFull3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wcguess_lb7"),30)
                do return end
            end

            local pNum=bagVoApi:getItemNumId(vo.itemId)
            if pNum<vo.minMoney then
                local function goFun()
                    self:showDHPanel()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFun,getlocal("dialog_title_prompt"),getlocal("ac_wcguess_lb15",{vo.minMoney}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                do return end
            end
            self:showXZPanel(tag,vo.guess[tag])
        end
        local cbkg = LuaCCSprite:createWithSpriteFrameName(bgkstr,selectCountryFun)
        cbkg:setTag(m2)
        cbkg:setTouchPriority(-(self.layerNum-1)*20-2)
        cbkg:setPosition(ccp(cx,cy))
        cbkg:setAnchorPoint(ccp(0,1))
        cell:addChild(cbkg)

        local winSp=LuaCCSprite:createWithSpriteFrameName("wcguess_gift.png",function()end)
        winSp:setAnchorPoint(ccp(1,1))
        winSp:setPosition(cbkg:getContentSize().width,cbkg:getContentSize().height)
        cbkg:addChild(winSp,20)
        winSp:setVisible(false)

        local overTime=vo.stage[self.selectedTabIndex+1][1]
        if base.serverTime>overTime then
            local winTb=vo.winteam[self.selectedTabIndex+1].r
            for s1,s2 in pairs(winTb) do
                if s2==v1.key then
                    winSp:setVisible(true)
                end
            end
        end

        local flagSp=LuaCCSprite:createWithSpriteFrameName(v1.pic,function()end)
        flagSp:setAnchorPoint(ccp(0,0.5))
        -- flagSp:setScale(0.6)
        flagSp:setPosition(10,ch*0.5-5)
        cbkg:addChild(flagSp)

        local cNameLb = GetTTFLabel(getlocal(v1.name),G_getLS(22,20))
        cNameLb:setAnchorPoint(ccp(0.5,1))
        cNameLb:setPosition(ccp(cw*0.6, ch-15))
        cbkg:addChild(cNameLb)

        local pLb = GetTTFLabel(getlocal("ac_wcguess_lb1",{v1.odds[self.selectedTabIndex+1]}),G_getLS(22,16))
        pLb:setAnchorPoint(ccp(0.5,0))
        pLb:setPosition(ccp(cNameLb:getPositionX(), 10))
        cbkg:addChild(pLb)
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

function acWcguessDialog:showXZPanel(tag,v1)
    local function closeFun1()
        self.p_leftLb=nil
        self.xzBkg1:removeFromParentAndCleanup(true)
        self.xzBkg1=nil
        self.xzBkg2:removeFromParentAndCleanup(true)
        self.xzBkg2=nil
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun1)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,20)
    self.xzBkg1=blackBkg

    local vo=acWcguessVoApi:getAcVo()
    local bw=600
    local bh=400
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    bkg1:setContentSize(CCSizeMake(bw,bh))
    bkg1:setTouchPriority(-(self.layerNum-1)*20-21)
    bkg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    bkg1:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(bkg1,21)
    self.xzBkg2=bkg1

    local flagSp=LuaCCSprite:createWithSpriteFrameName(v1.pic,function()end)
    flagSp:setAnchorPoint(ccp(0,1))
    flagSp:setPosition(150,bh-40)
    bkg1:addChild(flagSp)

    local cNameLb = GetTTFLabel(getlocal(v1.name),G_getLS(22,20))
    cNameLb:setAnchorPoint(ccp(0,1))
    cNameLb:setPosition(ccp(260, bh-40))
    bkg1:addChild(cNameLb)

    local pLb = GetTTFLabel(getlocal("ac_wcguess_lb1",{v1.odds[self.selectedTabIndex+1]}),G_getLS(22,20))
    pLb:setAnchorPoint(ccp(0,1))
    pLb:setPosition(ccp(cNameLb:getPositionX(), bh-70))
    bkg1:addChild(pLb)

    self.curSelectNum=vo.minMoney
    local pNum=bagVoApi:getItemNumId(vo.itemId)
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.p_leftLb then
            self.curSelectNum=count
            self.p_leftLb:setString(tostring(count or vo.minMoney))
            self.p_leftSp:setPosition(self.p_leftLb:getPositionX()-self.p_leftLb:getContentSize().width,self.p_leftLb:getPositionY())
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(vo.minMoney);
    slider:setMaximumValue(pNum);
    slider:setValue(vo.minMoney);
    slider:setPosition(ccp(bw*0.5,bh-180))
    bkg1:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>vo.minMoney then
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

    local plb1 = GetTTFLabel(vo.minMoney,22)
    plb1:setAnchorPoint(ccp(1,0.5))
    plb1:setPosition(ccp(bw*0.5,bh-230))
    bkg1:addChild(plb1)
    self.p_leftLb=plb1

    local award = FormatItem(vo.item,true,true)[1]
    local pSp1 = G_getItemIcon(award,100,true,self.layerNum)
    pSp1:setAnchorPoint(ccp(1,0.5))
    pSp1:setTouchPriority(-(self.layerNum-1)*20-23)
    pSp1:setPosition(plb1:getPositionX()-plb1:getContentSize().width,plb1:getPositionY())
    self.p_leftSp=pSp1
    pSp1:setScale(0.8)
    bkg1:addChild(pSp1)

    local plb2 = GetTTFLabel("/"..pNum,22)
    plb2:setAnchorPoint(ccp(0,0.5))
    plb2:setPosition(ccp(bw*0.5,bh-230))
    bkg1:addChild(plb2)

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
                self:update()
                closeFun1()
            end
        end
        socketHelper:wcguess_select(vo.guess[tag].key,self.curSelectNum,self.selectedTabIndex+1,realSwitchSubTab)
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("ac_wcguess_lb3"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(bw*0.5,20))
    bkg1:addChild(btn2)
end

function acWcguessDialog:showDHPanel()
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
                FormatItem2(sData.data.wcguess.reward,false,true)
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

function acWcguessDialog:setSelectCell(cell,data,sx,sy)
    local vo=acWcguessVoApi:getAcVo()
    local flagSp=LuaCCSprite:createWithSpriteFrameName(data[1],function()end)
    flagSp:setAnchorPoint(ccp(0.5,1))
    -- flagSp:setScale(0.6)
    flagSp:setPosition(sx,sy-15)
    cell:addChild(flagSp)

    local plb = GetTTFLabelWrap(getlocal("ac_wcguess_lb1",{data[2]}),G_getLS(22,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    plb:setAnchorPoint(ccp(0.5,1))
    plb:setPosition(ccp(sx, sy-flagSp:getContentSize().height-10))
    plb:setColor(ccc3(243,209,92))
    cell:addChild(plb)

    local yaLb = GetTTFLabel(getlocal("ac_wcguess_lb2",{data[3]}),G_getLS(22,20))
    yaLb:setAnchorPoint(ccp(0.5,1))
    yaLb:setPosition(ccp(sx, plb:getPositionY()-plb:getContentSize().height-5))
    yaLb:setColor(ccc3(103,237,113))
    cell:addChild(yaLb)

    local function cancelFun(a,b,tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wcguess then
                acWcguessVoApi:updata(sData.data.wcguess) 
                self:update()
            end
        end
        local function goFun()
            socketHelper:wcguess_cancel(vo.guess[tag].key,self.selectedTabIndex+1,realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFun,getlocal("dialog_title_prompt"),getlocal("ac_wcguess_lb8"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    local closeBtn=LuaCCSprite:createWithSpriteFrameName("wcguess_close1.png",cancelFun)
    closeBtn:setAnchorPoint(ccp(1,1))
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-5);
    closeBtn:setTag(data[4])
    closeBtn:setPosition(sx+flagSp:getContentSize().width*0.5+15,sy)
    cell:addChild(closeBtn)
    
    local isXZ=vo.con and vo.con[self.selectedTabIndex+1]==1
    if self:isOver() or isXZ then
        closeBtn:setVisible(false)
    end
end

function acWcguessDialog:showDZPanel()
    local vo=acWcguessVoApi:getAcVo()
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-30)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,30)

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_bg.png",CCRect(300, 80, 1, 1),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg,30)

    local tlb = GetTTFLabel(getlocal("ac_wcguess_lb11"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-10))
    bkg:addChild(tlb)

    local function cfun()
        blackBkg:removeFromParentAndCleanup(true)
        blackBkg=nil
        bkg:removeFromParentAndCleanup(true)
        bkg=nil
    end
    local cBtnItem=GetButtonItem("acSjb_exit.png","acSjb_exit.png","acSjb_exit.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW+20,self.bkgH+10)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-31)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(-20, self.bkgH+60))
    bkg:addChild(logoSp,10)

    --------

    local treeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("wcguess_dzTreeBkg.png",CCRect(5, 5, 1, 1),function()end)
    treeBkg:setAnchorPoint(ccp(0,0))
    treeBkg:setContentSize(CCSizeMake(self.bkgW-10,self.bkgH-65))
    treeBkg:setPosition(ccp(5,5))
    bkg:addChild(treeBkg)

    local treeSp = CCSprite:createWithSpriteFrameName("wcguess_dzTree.png")
    treeSp:setAnchorPoint(ccp(0.5,0.5))
    treeSp:setPosition(ccp(self.bkgW*0.5,self.bkgH*0.5-35))
    bkg:addChild(treeSp)

    local sx=treeSp:getPositionX()-treeSp:getContentSize().width*0.5
    local sy=treeSp:getPositionY()-treeSp:getContentSize().height*0.5
    local lbTb1={2,2,2,2,2,2,3,4,3,2,2,2,2,2,2}
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        lbTb1={2,2,2,2,2,2,2,4,2,2,2,2,2,2,2}
    end
    local rankTb1={8,8,8,8,4,4,2,1,2,4,4,8,8,8,8}
    local posTb1={ {38.5, 541},{186.5, 541},{336.5, 541},{484.5, 541},{113.5, 472},{411.5, 472},{263, 399},{263, 298},{263, 195},{113.5, 121},{411.5, 121},{38.5, 53},{189.5, 53},{336.5, 53},{484.5, 53} }
    for ii=1,15 do
        local tlb = GetTTFLabel(getlocal("ac_wcguess_lb1"..lbTb1[ii],{rankTb1[ii]}),16)
        tlb:setAnchorPoint(ccp(0.5,0.5))
        tlb:setPosition(sx+posTb1[ii][1],sy+posTb1[ii][2])
        bkg:addChild(tlb)
    end

    local posTb2={ 1.5, 76.5, 149.5, 224.5, 298.5, 373.5, 448.5, 523.5 }
    for i2=1,2 do
        local lsy=i2==1 and 610 or -15
        local lsy2=i2==1 and 50 or -45
       for i3=1,8 do
            local cData=vo.guess[i3+(i2-1)*8]
            local tlb2 = GetTTFLabel(getlocal(cData.name),G_getLS(18,14))
            tlb2:setAnchorPoint(ccp(0.5,0.5))
            tlb2:setPosition(sx+posTb2[i3],sy+lsy)
            bkg:addChild(tlb2)

            local cSp = CCSprite:createWithSpriteFrameName(cData.pic)
            cSp:setAnchorPoint(ccp(0.5,0.5))
            cSp:setPosition(ccp(tlb2:getPositionX(),tlb2:getPositionY()+lsy2))
            bkg:addChild(cSp)
            cSp:setScale(0.8)
       end
    end
end

function acWcguessDialog:isOver()
    local vo=acWcguessVoApi:getAcVo()
    local isOver=vo.st>base.serverTime or vo.time<base.serverTime
    return isOver
end

function acWcguessDialog:update()
    if self.tv then
        self.tv:reloadData()
    end
end

function acWcguessDialog:refreshUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wcguess then
            acWcguessVoApi:updata(sData.data.wcguess) 
            self:update()
        end
    end
    socketHelper:Wcguess2_refresh(realSwitchSubTab)
end

function acWcguessDialog:tick()
    local vo=acWcguessVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acWcguessVoApi:isToday() then
            self.isToday=acWcguessVoApi:isToday()
            self:refreshUI()
        end
    end
end

function acWcguessDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





