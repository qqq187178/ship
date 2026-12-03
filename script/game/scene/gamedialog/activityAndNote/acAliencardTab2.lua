acAliencardTab2=commonDialog:new()

function acAliencardTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAliencardTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acAliencardVoApi:getAcVo()
    local tankId=tonumber(RemoveFirstChar(vo.openId1))
    local tankName = acAliencardVoApi:getNameStr()
    local zheStr=tostring(acAliencardVoApi:getMinZheNum()*100).."%%"
    local zheStr2=tostring(acAliencardVoApi:getMinZheNum()*100).."%"

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-170))
    self.bgLayer:addChild(timeTime,3)
    local vo = acAliencardVoApi:getAcVo()
    if vo then
      local timeStr=acAliencardVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), G_VisibleSizeHeight-200)
      self.bgLayer:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_aliencard_tab2_info2"),"\n",getlocal("ac_aliencard_tab2_info1",{tankName,zheStr})}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight-200))
    self.bgLayer:addChild(menuDesc,1)



    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg=CCSprite:create("public/acAlienCardBkg2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-250))
    self.bgLayer:addChild(upBg)

    local titleLb = GetTTFLabel(getlocal("ac_aliencard_lab2"), G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(upBg:getContentSize().width*0.5,upBg:getContentSize().height-35))
    upBg:addChild(titleLb)

    local desLabel = G_LabelTableView(CCSizeMake(380,100),getlocal("ac_aliencard_lab3",{tankName}),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(200, 280))
    upBg:addChild(desLabel)

    local lab1 = GetTTFLabel(getlocal("ac_aliencard_lab1"), 50)
    lab1:setAnchorPoint(ccp(0.5, 0.5))
    lab1:setPosition(ccp(450,200))
    upBg:addChild(lab1)

    local lab2 = GetTTFLabel(getlocal("ac_aliencard_lab4"), G_getLS(25,20))
    lab2:setAnchorPoint(ccp(1, 0.5))
    lab2:setPosition(ccp(G_getLS(250,380),320))
    self.bgLayer:addChild(lab2)

    local lab21 = GetTTFLabel("100%",35)
    lab21:setAnchorPoint(ccp(0, 0.5))
    lab21:setPosition(ccp(lab2:getPositionX(),lab2:getPositionY()))
    self.bgLayer:addChild(lab21)
    lab21:setColor(ccc3(243,209,92))

    local arrowSp = CCSprite:createWithSpriteFrameName("acAliencard_arrow.png")
    arrowSp:setAnchorPoint(ccp(0, 0.5))
    arrowSp:setPosition(ccp(lab21:getPositionX()+lab21:getContentSize().width,lab2:getPositionY()))
    self.bgLayer:addChild(arrowSp)

    local lab22 = GetTTFLabel(zheStr2,45)
    lab22:setAnchorPoint(ccp(0, 0.5))
    lab22:setPosition(ccp(arrowSp:getPositionX()+arrowSp:getContentSize().width,lab2:getPositionY()))
    self.bgLayer:addChild(lab22)
    lab22:setColor(ccc3(243,209,92))

    local desLabel2 = G_LabelTableView(CCSizeMake(500,100),getlocal("ac_aliencard_lab5",{tankName,zheStr}),G_getLS(25,20),kCCTextAlignmentLeft,ccc3(101,227,254))
    desLabel2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel2:setMaxDisToBottomOrTop(70)
    desLabel2:setAnchorPoint(ccp(0,0))
    desLabel2:setPosition(ccp(70, 150))
    self.bgLayer:addChild(desLabel2)

    if G_isIphone5()==false and G_isIphoneX()==false then
        lab2:setPosition(ccp(G_getLS(250,380),210))
        lab21:setPosition(ccp(lab2:getPositionX(),lab2:getPositionY()))
        arrowSp:setPosition(ccp(lab21:getPositionX()+lab21:getContentSize().width,lab2:getPositionY()))
        lab22:setPosition(ccp(arrowSp:getPositionX()+arrowSp:getContentSize().width,lab2:getPositionY()))
        desLabel2:setPosition(ccp(70, 100))
    end
    
    local function touchGotoItem()
        if G_checkClickEnable()==false then
                do
                    return
                end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print("xxxxx..jjjjjj.....",self.layerNum)
        G_goToDialog("rc",self.layerNum+1,true)
    end
    local gotoItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchGotoItem,nil,getlocal("activity_heartOfIron_goto"),25)
    gotoItem:setAnchorPoint(ccp(0.5,0))
    local gotoMenu=CCMenu:createWithItem(gotoItem)
    gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    gotoMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2, 40))
    self.bgLayer:addChild(gotoMenu)    
    return self.bgLayer
end

function acAliencardTab2:dispose()
    if self.bgLayer and self.bgLayer.parent then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
