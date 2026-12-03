acGerrecall2Tab2 ={}
function acGerrecall2Tab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acGerrecall2Tab2:init(layerNum,parent,bkgW,bkgH)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bkgW=bkgW
    self.bkgH=bkgH

    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    self:initTitle()
    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acGerrecall2Tab2:initTitle()
    local addy=50
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(self.bkgW*0.5, self.bkgH-60-addy))
    self.bgLayer:addChild(timeTime,3)
    local vo = acGerrecallVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), self.bkgH - 85-addy)
      self.bgLayer:addChild(timeLb,3)
      -- timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(380,68),getlocal("ac_movgazh2_tab2_desc"),22,kCCTextAlignmentLeft)
    llb:setColor(ccc3(101,227,254))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setPosition(ccp((self.bkgW-380)*0.5+10, self.bkgH-180-addy))
    self.bgLayer:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_movgazh1_tab2_info2"),"\n",getlocal("ac_movgazh1_tab2_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 50, self.bkgH - 110-addy))
    self.bgLayer:addChild(menuDesc,1)
end

function acGerrecall2Tab2:initTableView()
	local vo=acGerrecallVoApi:getAcVo()

    -- if vo.bind==nil or vo.bind=={} then
	   self:addTextField("",self.bkgH-235)
    -- end

    self.cellH = 220+#vo.returnList*100
	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.bkgH-360),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,5))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local zhBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    zhBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    zhBkg:setAnchorPoint(ccp(0,0))
    zhBkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH-350))
    zhBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(zhBkg,10)
    self.zhBkg=zhBkg

    local zhLb=GetTTFLabelWrap(getlocal("ac_movgazh1_tab2_lb6"),25,CCSizeMake(self.bkgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    zhLb:setAnchorPoint(ccp(0.5,0.5))
    zhLb:setColor(G_ColorYellow)
    zhLb:setPosition(ccp(zhBkg:getContentSize().width*0.5,zhBkg:getContentSize().height*0.5))
    zhBkg:addChild(zhLb)
end

function acGerrecall2Tab2:eventHandler( handler,fn,idx,cel)
    
if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(self.bkgW, self.cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local vo=acGerrecallVoApi:getAcVo()
    local sy=self.cellH

    local tbkg1=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function () end)
    tbkg1:setAnchorPoint(ccp(0.5,1))
    tbkg1:setContentSize(CCSizeMake(self.bkgW-20,40))
    tbkg1:setPosition(ccp(self.bkgW*0.5,sy))
    cell:addChild(tbkg1)

    local tlb1=GetTTFLabel(getlocal("ac_movgazh1_tab2_lb3"),G_getLS(25,20))
    tlb1:setAnchorPoint(ccp(0,0.5))
    tlb1:setPosition(20,tbkg1:getContentSize().height*0.5)
    tbkg1:addChild(tlb1)

    local itemBkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_list_bkg1.png",CCRect(80, 36, 1, 1),function () end)
    itemBkg1:setContentSize(CCSizeMake(self.bkgW-20,37))
    itemBkg1:setPosition(tbkg1:getPositionX(),tbkg1:getPositionY()-tbkg1:getContentSize().height-100)
    itemBkg1:setAnchorPoint(ccp(0.5,0))
    cell:addChild(itemBkg1)

    local iconW=50
    local iconSy=itemBkg1:getPositionY()+40
    local rdTb1=FormatItem(vo.bindGift,true,true)
    for k1,v1 in pairs(rdTb1) do
        local icon1,scale1=G_getItemIcon(v1,iconW,true,self.layerNum)
        icon1:setTouchPriority(-(self.layerNum-1)*20-2)
        icon1:setAnchorPoint(ccp(0,0))
        icon1:setPosition(35+(iconW+10)*(k1-1),iconSy)
        cell:addChild(icon1)

        local numLb1=GetTTFLabel("x"..v1.num,20)
        numLb1:setAnchorPoint(ccp(0.5,1))
        numLb1:setPosition(icon1:getPositionX()+iconW*0.5,iconSy)
        -- numLb1:setScale(1/scale1)
        cell:addChild(numLb1)
    end

    local function clkHandler()
        local function callFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.gerrecall then
                acGerrecallVoApi:updata(sData.data.gerrecall) 
                FormatItem2(sData.data.gerrecall.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:gerrecall_bdreward(callFun)
    end
    local btnStr1="ac_anniversary2_btn_get"
    if vo.bd==1 then
        btnStr1="ac_anniversary2_btn_got"
    end
    local btn1=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,6,getlocal(btnStr1),22,7)
    btn1:setAnchorPoint(ccp(1,0.5))
    btn1:setScale(0.8)
    local menu1=CCMenu:createWithItem(btn1)
    menu1:setTouchPriority(-(self.layerNum-1)*20-4)
    menu1:setPosition(ccp(560,itemBkg1:getPositionY()+40))
    cell:addChild(menu1)

    if vo.bd==1 then
        btn1:setEnabled(false)
    end

    --222222
    local tbkg2=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function () end)
    tbkg2:setAnchorPoint(ccp(0.5,1))
    tbkg2:setContentSize(CCSizeMake(self.bkgW-20,40))
    tbkg2:setPosition(ccp(self.bkgW*0.5,itemBkg1:getPositionY()-10))
    cell:addChild(tbkg2)

    local tlb2=GetTTFLabel(getlocal("ac_movgazh1_tab2_lb4"),G_getLS(25,20))
    tlb2:setAnchorPoint(ccp(0,0.5))
    tlb2:setPosition(20,tbkg2:getContentSize().height*0.5)
    tbkg2:addChild(tlb2)

    local tlb3_gold=GetTTFLabel(getlocal("ac_movgazh1_tab2_lb5",{vo.gem2}),G_getLS(25,20))
    tlb3_gold:setAnchorPoint(ccp(1,0.5))
    tlb3_gold:setPosition(tbkg2:getContentSize().width-20,tbkg2:getContentSize().height*0.5)
    tbkg2:addChild(tlb3_gold)

    sy=tbkg2:getPositionY()-tbkg2:getContentSize().height
    for k2,v2 in pairs(vo.returnList) do
        local itemBkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_list_bkg2.png",CCRect(80, 36, 1, 1),function () end)
        itemBkg2:setContentSize(CCSizeMake(self.bkgW-20,37))
        itemBkg2:setPosition(self.bkgW*0.5,sy-100*k2)
        itemBkg2:setAnchorPoint(ccp(0.5,0))
        cell:addChild(itemBkg2)

        local iconW=50
        local iconSy2=itemBkg2:getPositionY()+40
        local rdTb2=FormatItem(v2.reward,true,true)

        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setAnchorPoint(ccp(0,0.5))
        goldIcon:setPosition(ccp(35,iconSy2+25))
        cell:addChild(goldIcon)

        local goldLb=GetTTFLabel(v2.num,25)
        goldLb:setAnchorPoint(ccp(0,0.5))
        goldLb:setPosition(goldIcon:getPositionX()+30,goldIcon:getPositionY())
        cell:addChild(goldLb)

        for k3,v3 in pairs(rdTb2) do
            local iconSx2=goldLb:getPositionX()+goldLb:getContentSize().width+20
            local icon2,scale2=G_getItemIcon(v3,iconW,true,self.layerNum)
            icon2:setTouchPriority(-(self.layerNum-1)*20-2)
            icon2:setAnchorPoint(ccp(0,0))
            icon2:setPosition(iconSx2+(iconW+10)*(k3-1),iconSy2)
            cell:addChild(icon2)
            icon2:setScale(iconW/icon2:getContentSize().width)

            local numLb2=GetTTFLabel("x"..v3.num,20)
            numLb2:setAnchorPoint(ccp(0.5,1))
            numLb2:setPosition(icon2:getPositionX()+iconW*0.5,iconSy2)
            -- numLb2:setScale(1/scale2)
            cell:addChild(numLb2)
        end

        local function clkHandler(tag)
            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.gerrecall then
                    acGerrecallVoApi:updata(sData.data.gerrecall) 
                    FormatItem2(sData.data.gerrecall.reward,true,true)
                    self:updateUI()
                end
            end
            socketHelper:gerrecall_lscharge(tag,callFun)
        end
        local btnStr2="ac_anniversary2_btn_get"
        if vo.ch[k2]==1 then
            btnStr2="ac_anniversary2_btn_got"
        end
        local btn2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,k2,getlocal(btnStr2),22,7)
        btn2:setAnchorPoint(ccp(1,0.5))
        btn2:setScale(0.8)
        local menu2=CCMenu:createWithItem(btn2)
        menu2:setTouchPriority(-(self.layerNum-1)*20-4)
        menu2:setPosition(ccp(560,itemBkg2:getPositionY()+40))
        cell:addChild(menu2)

        if vo.gem2>=v2.num and vo.ch[k2]==0 then
            btn2:setEnabled(true)
        else
            btn2:setEnabled(false)
        end
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGerrecall2Tab2:addTextField(text,sy)
    local vo=acGerrecallVoApi:getAcVo()
    local titleBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(20, 20, 1, 1),function()end)
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setContentSize(CCSizeMake(self.bkgW-20,40))
    titleBkg:setPosition(ccp(self.bkgW*0.5,sy))
    self.bgLayer:addChild(titleBkg)

    local titleLb=GetTTFLabel(getlocal("ac_movgazh1_lb5"),G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
    titleBkg:addChild(titleLb)

    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_txt_bkg.png",CCRect(50,24,1,1),function()end)
    editTargetBox:setContentSize(CCSizeMake(250, 48))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(self.layerNum-1)*20-4)
    editTargetBox:setPosition(ccp(180, sy-80))
    local targetBoxLabel=GetTTFLabel(text or "",25)
    targetBoxLabel:setAnchorPoint(ccp(0.5,0.5))
    targetBoxLabel:setPosition(ccp(editTargetBox:getContentSize().width*0.5,editTargetBox:getContentSize().height/2))
    local customEditBox=customEditBoxForShip:new()
    local length=20
    customEditBox:init(editTargetBox,targetBoxLabel,"acGerrecall_txt_bkg.png",nil,-(self.layerNum-1)*20-4,length,function()end,nil,nil)
    self.bgLayer:addChild(editTargetBox,2)
    self.inputLb=targetBoxLabel
    self.editTargetBox=editTargetBox

    local function clkHandler()
        local inputStr=self.inputLb:getString()
        if(inputStr=="" or inputStr==nil)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_callback_nobody"),30)
            return 
        end

        local function callFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.gerrecall then
                acGerrecallVoApi:updata(sData.data.gerrecall) 
                -- FormatItem2(sData.data.gerrecall.reward,true,true)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_tab2_lb1"),30)
                self:updateUI()
            end
        end
        socketHelper:gerrecall_bind(inputStr,callFun)
    end
    local oneCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,6,getlocal("ac_movgazh1_tab2_lb2"),22,7)
    oneCostBtn:setAnchorPoint(ccp(0,0.5))
    oneCostBtn:setScale(0.8)
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(400,sy-80))
    self.bgLayer:addChild(oneCostMenu)
    self.callBtn=oneCostBtn

    local nameStr=vo.bind and vo.bind[3] or ""
    local nameLb=GetTTFLabel(getlocal("ac_movgazh1_tab2_lb7",{nameStr}),G_getLS(25,20))
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setColor(ccc3(254,246,206))
    nameLb:setPosition(self.bkgW*0.5,sy-80)
    self.bgLayer:addChild(nameLb)
    self.nameLb=nameLb
end

function acGerrecall2Tab2:updateUI()
    local vo = acGerrecallVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
                self.tv:reloadData()
            end
            if vo.bind==nil or #vo.bind<1 then
                self.callBtn:setVisible(true)
                self.inputLb:setVisible(true)
                self.editTargetBox:setVisible(true)
                self.nameLb:setVisible(false)
                self.zhBkg:setPosition(0,0)
                self.inputLb:setString("")
            else
                self.callBtn:setVisible(false)
                self.inputLb:setVisible(false)
                self.editTargetBox:setVisible(false)
                self.nameLb:setVisible(true)
                local nameStr=vo.bind and vo.bind[3] or ""
                self.nameLb:setString(getlocal("ac_movgazh1_tab2_lb7",{nameStr}))
                self.zhBkg:setPosition(9999,0)
            end
        end
    end
end

function acGerrecall2Tab2:dispose()
    -- if self.bgLayer then
    --     self.bgLayer:removeFromParentAndCleanup(true)
    --     self.bgLayer=nil
    -- end
end
