acJewelfactoryTab1 ={}
function acJewelfactoryTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneCommonImage.plist")
    return nc;

end

function acJewelfactoryTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJewelfactoryTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local mainBgSp = CCSprite:create("public/acJewelfactoryBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBgSp:setAnchorPoint(ccp(0.5,1))
    mainBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-290))
    self.bgLayer:addChild(mainBgSp)
    self.mainBgSp=mainBgSp

    if G_isIphone5()==true or G_isIphoneX() == true then
        mainBgSp:setScaleY(1.2)
        mainBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-310))
    end

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-180))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(ccp(9999,20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg,30)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-15)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local function touchHandler()
        self:stopEff()
    end
    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchHandler)
    touchMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchMask:setAnchorPoint(ccp(0,0))
    touchMask:setPosition(ccp(9999,0))
    touchMask:setOpacity(0)
    self.bgLayer:addChild(touchMask,30)
    touchMask:setTouchPriority(-(self.layerNum-1)*20-15)
    touchMask:setIsSallow(true)
    self.touchMask=touchMask

    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height*0.5))
    maskBkg:addChild(maskLb)

    local leftMask=CCSprite:createWithSpriteFrameName("acJf_mask.png")
    leftMask:setAnchorPoint(ccp(0,0))
    leftMask:setPosition(ccp(0,300))
    self.bgLayer:addChild(leftMask,10)

    local rightMask=CCSprite:createWithSpriteFrameName("acJf_mask.png")
    rightMask:setAnchorPoint(ccp(0,0))
    rightMask:setFlipX(true)
    rightMask:setPosition(ccp(G_VisibleSizeWidth-20,300))
    self.bgLayer:addChild(rightMask,10)

    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:initCard()
    self:updateUI()
end

function acJewelfactoryTab1:initCard()
    local vo=acJewelfactoryVoApi:getAcVo()
    self.iconTb={}
    local sy=G_VisibleSizeHeight-360

    local sbkg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    sbkg:setAnchorPoint(ccp(0,0.5))
    sbkg:setContentSize(CCSizeMake(410, 35))
    sbkg:setOpacity(150)
    sbkg:setPosition(ccp(25, sy+20))
    self.bgLayer:addChild(sbkg)

    sbkg:setVisible(G_getLS(true,false))
    local tipLb=GetTTFLabelWrap(getlocal("ac_Jewelfactory_lab2"),20,CCSizeMake(G_getLS(400,580),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    tipLb:setAnchorPoint(ccp(0, 0.5))
    tipLb:setPosition(ccp(30, sy+20))
    self.bgLayer:addChild(tipLb)

    for k,v in pairs(vo.colorNeed) do
        local sp=CCSprite:createWithSpriteFrameName("alien_stone_small_icon_"..v..".png")
        sp:setAnchorPoint(ccp(0,1))
        sp:setPosition(ccp(k*35-5,sy))
        self.bgLayer:addChild(sp)

        local sp2=CCSprite:createWithSpriteFrameName("acJf_yin.png")
        sp2:setAnchorPoint(ccp(0.5,0.5))
        sp2:setPosition(ccp(sp:getContentSize().width*0.5,sp:getContentSize().height*0.5))
        sp:addChild(sp2)
        
        self.iconTb[k]=sp2
    end

    local lb_num=GetTTFLabel(getlocal("ac_Jewelfactory_lab1",{vo.myNum}),25)
    lb_num:setAnchorPoint(ccp(0.5, 0.5))
    lb_num:setPosition(ccp(G_VisibleSizeWidth*0.5, 200))
    self.bgLayer:addChild(lb_num)
    self.numLb=lb_num

    -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local addY=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        addY=30
    end

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,200+addY))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))


    local PosY2 = 20
    local function rewardShowHandler()
        local vo=acJewelfactoryVoApi:getAcVo()
        local award=vo.pool1
        local award2=vo.pool2
        local titleStr=getlocal("ac_Jewelfactory_lab5")
        local titleStr2=getlocal("ac_Jewelfactory_lab6")
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2)
    end
    local rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    rewardShowBtn:setScale(0.6)
    rewardShowBtn:setAnchorPoint(ccp(0.5,0))
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardShowMenu:setPosition(ccp(G_VisibleSizeWidth-65,200+addY))
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),G_getLS(20,16),CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardShowLb:setPosition(G_VisibleSizeWidth-70,rewardShowMenu:getPositionY())
    rewardShowLb:setAnchorPoint(ccp(0.5,1))
    rewardShowLb:setColor(ccc3(12,255,0))
    self.bgLayer:addChild(rewardShowLb)


    --xxxxx
    local addY2=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY2=-50
    end
    local bkg1 = CCSprite:createWithSpriteFrameName("acJf_bkg1.png")
    bkg1:setAnchorPoint(ccp(0.5,0.5))
    bkg1:setPosition(G_VisibleSizeWidth*0.5,500+addY2)
    self.bgLayer:addChild(bkg1,2)
    self.centerSp=bkg1

    local bkg1_sp1 = CCSprite:createWithSpriteFrameName("acJf_z1.png")
    bkg1_sp1:setAnchorPoint(ccp(0.5,0.5))
    bkg1_sp1:setPosition(bkg1:getContentSize().width*0.5,bkg1:getContentSize().height*0.5+15)
    bkg1:addChild(bkg1_sp1)
    self.bkg1_sp1=bkg1_sp1

    local bkg1_sp2 = CCSprite:createWithSpriteFrameName("acJf_z2.png")
    bkg1_sp2:setAnchorPoint(ccp(0.5,0.5))
    bkg1_sp2:setPosition(bkg1_sp1:getContentSize().width*0.5,bkg1_sp1:getContentSize().height*0.5)
    bkg1_sp1:addChild(bkg1_sp2)
    self.bkg1_sp2=bkg1_sp2
    bkg1_sp2:setOpacity(0)

    local bkg1_sp3 = CCSprite:createWithSpriteFrameName("acJf_qbkg.png")
    bkg1_sp3:setAnchorPoint(ccp(0.5,0.5))
    bkg1_sp3:setPosition(bkg1:getContentSize().width*0.5,bkg1:getContentSize().height*0.5+15)
    bkg1:addChild(bkg1_sp3)

    local bkg2 = CCSprite:createWithSpriteFrameName("acJf_bkg3.png")
    bkg2:setAnchorPoint(ccp(0,0.5))
    bkg2:setPosition(20,bkg1:getPositionY()-10)
    self.bgLayer:addChild(bkg2)
    self.leftGuangBkg=bkg2

    local bkg3 = CCSprite:createWithSpriteFrameName("acJf_bkg3.png")
    bkg3:setAnchorPoint(ccp(1,0.5))
    bkg3:setFlipX(true)
    bkg3:setPosition(G_VisibleSizeWidth-20,bkg1:getPositionY()-10)
    self.bgLayer:addChild(bkg3)
    self.rightGuangBkg=bkg3

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,18),nil)-- -200
    self.tv:setPosition(ccp(20,bkg1:getPositionY()+8))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- local pic = "alien_stone_small_icon_1.png"
    -- local stIcon = GetButtonItem(pic,pic,pic,function()end,nil,nil,0)
    -- stIcon:setAnchorPoint(ccp(0,0.5))
    -- stIcon:setScale(1.5)
    -- local menuDesc=CCMenu:createWithItem(stIcon)
    -- menuDesc:setPosition(30,bkg1:getPositionY()+50)
    -- self.bgLayer:addChild(menuDesc)
    -- self.stIcon=menuDesc
    -- stIcon:setEnabled(false)
    self.siconY=bkg1:getPositionY()+50
end

function acJewelfactoryTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,18)-- -100
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellSp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
        cellSp:setContentSize(CCSizeMake(61*30, 18))
        cellSp:setAnchorPoint(ccp(1,0))
        cellSp:setPosition(ccp(G_VisibleSizeWidth-20,0))
        cellSp:setOpacity(0)
        cell:addChild(cellSp)
        self.cellSp=cellSp

        for i=1,30 do
            local sp = CCSprite:createWithSpriteFrameName("acJf_bkg2.png")
            sp:setAnchorPoint(ccp(0,0))
            sp:setPosition((i-1)*61,0)
            cellSp:addChild(sp)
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

function acJewelfactoryTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
                  end
                  -- desc=desc..getlocal("ac_Jewelfactory_lab4",{v[6]})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:jewelfactory_getReportLog(callback)
end

function acJewelfactoryTab1:initTitle()
    local addY=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acJewelfactoryVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt-86400)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_jewelfactory_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acJewelfactoryTab1:initBtn()
    local vo=acJewelfactoryVoApi:getAcVo()

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local cost
        local num
        if tag==1 then
            cost = vo.cost1
            num = 1
        elseif tag==2 then
            cost = vo.cost2
            num=5
        else
            cost=0
            num=0
        end
        if cost>playerVoApi:getGems() and acJewelfactoryVoApi:isFree()==false then
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
            return
        end
        local isFree = 1
        if acJewelfactoryVoApi:isFree()==false then
            isFree = 0
            self:daDian(1,num)--点击直接抽奖次数。
        end

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                if sData and sData.data and sData.data.jewelfactory then
                    acJewelfactoryVoApi:updateData(sData.data.jewelfactory)
                end

                if sData and sData.data and sData.data.jewelfactory then
                    local showReward=G_clone(sData.data.jewelfactory.reward)
                    if base.harmonyversion==1  and sData.data.jewelfactory.hReward then
                        table.insert(showReward,sData.data.jewelfactory.hReward[1])
                    end

                    FormatItem2(showReward,true,false)--添加,不显示
                    self.showReward=showReward
                    self.showReward2=G_clone(sData.data.jewelfactory.reward)
                    self:playEff()

                    if sData.data.jewelfactory.isact and sData.data.jewelfactory.isact==1 then
                        self:daDian(2)--宝石集齐次数
                    end
                end
            end
        end

        socketHelper:jewelfactory_lottery(isFree,num,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,G_getLS(25,20),11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,35))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=12
    local cost1=vo.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,G_getLS(25,20))
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,35))
    self.bgLayer:addChild(btn2)

    local cost2=vo.cost2
    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
end

function acJewelfactoryTab1:playEff()
    self.touchMask:setPosition(ccp(0,0))

    local rdTb=FormatItem2(self.showReward2,false,false)
    local len=#rdTb
    local jgTime=0.8
    local totalT=jgTime*(len-1)+1.22*2
    self.metalSp1=self:playLRL(self.leftGuangBkg,totalT)
    self.metalSp2=self:playLRL(self.rightGuangBkg,totalT,true)

    local acArr2 = CCArray:create()
    local moveBy2 = CCMoveBy:create(5,ccp(20*61,0))
    acArr2:addObject(moveBy2)
    local seq2 = CCSequence:create(acArr2)
    self.cellSp:runAction(seq2)

    local pic = "alien_stone_small_icon_1.png"
    self.iconTb1={}
    self.iconTb2={}
    self.effSpTb={}
    for k,v in pairs(rdTb) do
        local sy=self.siconY

        local stIcon = GetButtonItem(pic,pic,pic,function()end,nil,nil,0)
        stIcon:setAnchorPoint(ccp(0,0.5))
        stIcon:setScale(1.5)
        local menuDesc=CCMenu:createWithItem(stIcon)
        menuDesc:setPosition(-50,sy)
        self.bgLayer:addChild(menuDesc)
        stIcon:setEnabled(false)
        self.iconTb1[k]=stIcon

        local function callFun2()
            local eff1,eff2=self:playLB(jgTime)
            table.insert(self.effSpTb,eff1)
            table.insert(self.effSpTb,eff2)
        end
        local callFunc2 = CCCallFunc:create(callFun2)
        local delayt1=jgTime*(k-1)
        local acArr1 = CCArray:create()
        local delayTime1 = CCDelayTime:create(delayt1)
        local moveTo1 = CCMoveTo:create(1.22,ccp(G_VisibleSizeWidth*0.5-50,0))
        acArr1:addObject(delayTime1)
        acArr1:addObject(moveTo1)
        acArr1:addObject(callFunc2)
        local seq1 = CCSequence:create(acArr1)
        stIcon:runAction(seq1)

        local sp=CCSprite:createWithSpriteFrameName(v.pic)
        sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(ccp(G_VisibleSizeWidth*0.5-10,sy))
        self.bgLayer:addChild(sp)
        self.iconTb2[k]=sp

        local function callFun1()
            self:stopEff()
        end
        local callFunc1 = CCCallFunc:create(callFun1)

        local acArr3 = CCArray:create()
        local delayTime3 = CCDelayTime:create(delayt1+1.22)
        local moveTo3 = CCMoveTo:create(1,ccp(G_VisibleSizeWidth+20,sy))
        acArr3:addObject(delayTime3)
        acArr3:addObject(moveTo3)
        if k==#rdTb then
            acArr3:addObject(callFunc1)
        end
        local seq3 = CCSequence:create(acArr3)
        sp:runAction(seq3)
    end

    local rotate51=CCRotateBy:create(0.8, 90)
    local rotate52=CCRotateBy:create(0.42, 110)
    local rotate53=CCRotateBy:create(jgTime*len, 720*len)
    local rotate54=CCRotateBy:create(0.42, 90)
    local rotate55=CCRotateBy:create(0.8, 90)
    local acArr5=CCArray:create()
    acArr5:addObject(rotate51)
    acArr5:addObject(rotate52)
    acArr5:addObject(rotate53)
    acArr5:addObject(rotate54)
    acArr5:addObject(rotate55)

    local seq5=CCSequence:create(acArr5)
    self.bkg1_sp1:runAction(seq5)
end

--每次进入闪光
function acJewelfactoryTab1:playLB(jgTime)
    --底部
    local metalSp=CCSprite:createWithSpriteFrameName("acJf_yuan1.png")
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    metalSp:setBlendFunc(blendFunc)

    local pzArr=CCArray:create()
    for kk=1,8 do
        local nameStr="acJf_yuan"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    metalSp:setPosition(ccp(G_VisibleSizeWidth*0.5-20,135))
    self.mainBgSp:addChild(metalSp)

    if isRight then
        metalSp:setFlipX(true)
        metalSp:setPosition(ccp(25,-5))
    end

    local  function callFun()
        -- metalSp:removeFromParentAndCleanup(true)
        -- metalSp=nil
    end 
    local  subfunc=CCCallFunc:create(callFun);
    local aniArr=CCArray:create()
    aniArr:addObject(animate)
    aniArr:addObject(subfunc)
    local seq=CCSequence:create(aniArr)
    metalSp:runAction(seq)

    local quanSp=CCSprite:createWithSpriteFrameName("acJf_yl.png")
    local blendFunc2 = ccBlendFunc:new()
    blendFunc2.src = GL_ONE
    blendFunc2.dst = GL_ONE
    quanSp:setBlendFunc(blendFunc2)
    self.centerSp:addChild(quanSp)
    quanSp:setAnchorPoint(ccp(0.5,0.5))
    quanSp:setPosition(ccp(self.centerSp:getContentSize().width*0.5,self.centerSp:getContentSize().height*0.5+15))

    local  function callFun3()
        -- quanSp:removeFromParentAndCleanup(true)
        -- quanSp=nil
    end 
    local fadeIn3=CCFadeIn:create(jgTime*0.3)
    local fadeOut3=CCFadeOut:create(jgTime*0.5)
    local subfunc3=CCCallFunc:create(callFun3);
    local carray3=CCArray:create()
    carray3:addObject(fadeIn3)
    carray3:addObject(fadeOut3)
    carray3:addObject(subfunc3)
    local seq3=CCSequence:create(carray3)
    quanSp:runAction(seq3)

    local fadeIn4=CCFadeIn:create(jgTime*0.3)
    local fadeOut4=CCFadeOut:create(jgTime*0.5)
    local carray4=CCArray:create()
    carray4:addObject(fadeIn4)
    carray4:addObject(fadeOut4)
    local seq4=CCSequence:create(carray4)
    self.bkg1_sp2:runAction(seq4)

    return metalSp,quanSp
end

--播放左右的闪光
function acJewelfactoryTab1:playLRL(parent,totalT,isRight)
    local metalSp=CCSprite:createWithSpriteFrameName("acbsjg_lg1.png")
    local pzArr=CCArray:create()
    for kk=1,38 do
        local nameStr="acbsjg_lg"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.06)
    local animate=CCAnimate:create(animation)
    metalSp:setAnchorPoint(ccp(0,0))
    metalSp:setPosition(ccp(-5,-5))
    parent:addChild(metalSp)

    if isRight then
        metalSp:setFlipX(true)
        metalSp:setPosition(ccp(25,-5))
    end

    metalSp:runAction(CCRepeatForever:create(animate))
    return metalSp
end

function acJewelfactoryTab1:stopEff()
    if self.bkg1_sp1 then
        self.bkg1_sp1:stopAllActions()
        self.bkg1_sp2:stopAllActions()
    end
    for k3,v3 in pairs(self.effSpTb) do
        if v3 then
            v3:stopAllActions()
            v3:removeFromParentAndCleanup(true)
            v3=nil
        end
    end
    self.effSpTb={}
    if self.metalSp1 then
        self.metalSp1:stopAllActions()
        self.metalSp1:removeFromParentAndCleanup(true)
        self.metalSp1=nil
    end
    if self.metalSp2 then
        self.metalSp2:stopAllActions()
        self.metalSp2:removeFromParentAndCleanup(true)
        self.metalSp2=nil
    end
    for k,v in pairs(self.iconTb1) do
        v:stopAllActions()
        v:removeFromParentAndCleanup(true)
        v=nil
    end
    for k1,v1 in pairs(self.iconTb2) do
        v1:stopAllActions()
        v1:removeFromParentAndCleanup(true)
        v1=nil
    end
    -- self.stIcon:setVisible(true)
    if self.cellSp then
        self.cellSp:stopAllActions()
    end
    self.touchMask:setPosition(ccp(9999,0))
    FormatItem2(self.showReward,false,true)
    self:updateUI()
end

function acJewelfactoryTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acJewelfactoryVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_ac_jjhd_one")
        self.btnLab2=getlocal("sh_ac_jjhd_multi")
        self.shenheLb=getlocal("sh_ac_jewelfactory_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_jewelfactory_info5"),"\n",getlocal("sh_ac_jewelfactory_info4",{reward.name}),"\n",getlocal("sh_ac_jewelfactory_info3"),"\n",getlocal("sh_ac_jewelfactory_info2",{reward.name}),getlocal("sh_ac_jewelfactory_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_Jewelfactory_btn1")
        self.btnLab2=getlocal("ac_Jewelfactory_btn2")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_jewelfactory_info4"),getlocal("ac_jewelfactory_info3"),getlocal("ac_jewelfactory_info2"),getlocal("ac_jewelfactory_info1"),"\n"}
    end
end

function acJewelfactoryTab1:updateUI()
    local vo = acJewelfactoryVoApi:getAcVo()
    local acVo = acJewelfactoryVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        else
            if self.btnItem1 then
                if acJewelfactoryVoApi:isFree()==true then
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                    self.costLb1:setVisible(false)
                    self.goldIcon1:setVisible(false)
                    self.btnItem2:setEnabled(false)
                else
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                    self.goldIcon1:setVisible(true)
                    self.costLb1:setVisible(true)
                    self.btnItem2:setEnabled(true)
                end
            end

            for k,v in pairs(vo.color) do
                self.iconTb[k]:setVisible(not(v and v>0))
            end

            local isStop=acJewelfactoryVoApi:acIsStop()
            if isStop==true then
                self.maskBkg:setPosition(ccp(0,20))
            else
                self.maskBkg:setPosition(ccp(9999,20))
            end

            self.numLb:setString(getlocal("ac_Jewelfactory_lab1",{vo.myNum}))
            if self.tv then
              self.tv:reloadData()
            end

            -- self.stIcon:setVisible(true)
            self.cellSp:setPosition(ccp(G_VisibleSizeWidth-20,0))
            self.bkg1_sp1:setRotation(0)
        end
    end
end

function acJewelfactoryTab1:daDian(type,num)
    -- 抽奖的次数。（ac_baoshijiagong_1）
    -- 攒齐宝石的次数（ac_baoshijiagong_2）
    local events={}
    if type==1 then
        events={ac_baoshijiagong_1={type=2,value=num}}
    elseif type==2 then
        events={ac_baoshijiagong_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acJewelfactoryTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
