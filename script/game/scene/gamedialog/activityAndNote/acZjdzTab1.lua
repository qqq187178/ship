-- 初始活动 重金打造 第一页 换皮过: 特级献礼
acZjdzTab1 ={}
function acZjdzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acZjdzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg = CCSprite:create("public/aczjdz_new_bg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(bkg)

    self:initTableView()
    return self.bgLayer
end

function acZjdzTab1:initTableView()
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22))
    endLab:setAnchorPoint(ccp(0.5,0.5))
    endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(endLab)

    self:initTitle()
end

function acZjdzTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, 160))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-145))
    backSprie:setOpacity(0)
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),23)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acZjdzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt-24*3600)
      local timeLb=GetTTFLabel(timeStr,23)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_zjdz_desc"),G_getLS(20,16),kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 0))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_zjdz_tab1_info2"),"\n",getlocal("ac_zjdz_tab1_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 30, titileH - 35))
    backSprie:addChild(menuDesc,1)

    self.cellH=backSprie:getPositionY()-backSprie:getContentSize().height-35
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.cellH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.bgLayer:addChild(self.tv)
end

function acZjdzTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acZjdzVoApi:getAcVo()

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(9, 9, 1, 1),function()end)
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 366))
    bkg:setPosition(G_VisibleSizeWidth/2, self.cellH)
    bkg:setOpacity(0)
    cell:addChild(bkg)

    local diffY = 10

    local posTb1={ccp(300, 300.5),ccp(534, 182.5-diffY),ccp(67, 182.5-diffY),ccp(300, 65.5-diffY)}
    local posTb2={ccp(61.5, 309.5-diffY),ccp(174.5, 309.5-diffY),ccp(423.5, 309.5-diffY),ccp(536.5, 309.5-diffY),ccp(61.5, 56.5-diffY),ccp(174.5, 56.5-diffY),ccp(423.5, 56.5-diffY),ccp(536.5, 56.5-diffY)}
    local rdTb1=FormatItem(vo.showList[2],true,true)
    for k2,v2 in pairs(rdTb1) do
        local iconBgSp = CCSprite:createWithSpriteFrameName("aczjdz_new_iconBg.png")
        iconBgSp:setAnchorPoint(ccp(0.5,0.5))
        iconBgSp:setPosition(posTb1[k2])
        iconBgSp:setScale(0.8)
        bkg:addChild(iconBgSp)

        local icon,iconScale
        icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(posTb1[k2])
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setScale(1/iconScale)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    --yyyyyyyyyy

    local rdTb3=FormatItem(vo.showList[1],true,true)
    for k3=1,8 do
        local v3=rdTb3[k3]
        local icon,iconScale
        icon,iconScale=G_getItemIcon(v3,70,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(posTb2[k3])
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v3.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setScale(1/iconScale)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    --xxxxxxxx
    local tickSp = CCSprite:createWithSpriteFrameName("aczjdz_new_ticket.png")
    tickSp:setAnchorPoint(ccp(1,0.5))
    tickSp:setScale(0.63)
    tickSp:setPosition(ccp(bkg:getContentSize().width*0.5-15,bkg:getContentSize().height*0.5+30-diffY))
    bkg:addChild(tickSp,2)

    local numBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
    numBkg:setContentSize(CCSizeMake(95,27))
    numBkg:setAnchorPoint(ccp(0,0.5))
    numBkg:setOpacity(150)
    numBkg:setPosition(tickSp:getPositionX()-15,tickSp:getPositionY()-2)
    bkg:addChild(numBkg)

    local tickLb=GetTTFLabel(vo.nums.."/"..vo.itemNeed[2],20)
    tickLb:setAnchorPoint(ccp(0.5,0.5))
    tickLb:setPosition(getCenterPoint(numBkg))
    numBkg:addChild(tickLb)

    local function buyFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zjdz then
                local vo=acZjdzVoApi:getAcVo()
                local num=math.floor(tonumber(vo.nums)/tonumber(vo.itemNeed[2]))
                self:daDian(3,num)

                acZjdzVoApi:updateData(sData.data.zjdz)
                self:updateUI()
                -- FormatItem2(sData.data.zjdz.reward)
                local rdTb=sData.data.zjdz.reward
                if rdTb then
                    for k,v in pairs(rdTb) do
                        if v.se then
                            v.se2=v.se
                            v.se=nil
                        end
                    end
                end
                local awardTb=FormatItem2(rdTb,true,false)
                G_showRewardTip(awardTb,true,nil,nil,nil,self.bgLayer)
            end
        end
        socketHelper:zjdz_lottery(realSwitchSubTab)
    end
    local buyItem=GetButtonItem6("newUI_btn2.png",buyFun,getlocal("ac_zjdz_lab6"),G_getLS(22,18))
    buyItem:setAnchorPoint(ccp(0.5,1))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5+5-diffY))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    bkg:addChild(buyBtn)

    if vo.nums>=vo.itemNeed[2] then
        buyItem:setEnabled(true)
        tickLb:setColor(G_ColorWhite)
    else
        buyItem:setEnabled(false)
        tickLb:setColor(G_ColorRed)
    end
    --xxxxxxxx

    local bkgH=150
    local minH=0
    local posX = 55
    if G_isIphone5()==false and G_isIphoneX()==false then
        bkgH=120
        minH=-20
    end
    local iconScale1 = 0.65

    local bkg3 =LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
    bkg3:setAnchorPoint(ccp(0.5,0))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,35+minH*2))
    bkg3:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(bkg3)
    G_addSp(bkg3, ccp(G_getW(bkg3),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})
    local titleBgSp3=G_addSp(bkg3, ccp(0,G_getH(bkg3)), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})

    local iconSp3_bkg = CCSprite:createWithSpriteFrameName("blueBg.png")
    iconSp3_bkg:setAnchorPoint(ccp(0.5,0.5))
    iconSp3_bkg:setPosition(ccp(posX,50))
    iconSp3_bkg:setScale(iconScale1)
    bkg3:addChild(iconSp3_bkg)

    local iconSp3 = CCSprite:createWithSpriteFrameName("aczjdz_new_ticket.png")
    iconSp3:setAnchorPoint(ccp(0.5,0.5))
    iconSp3:setPosition(ccp(posX,50))
    iconSp3:setScale(iconScale1)
    bkg3:addChild(iconSp3)

    local numLb3=GetTTFLabel("x"..vo.lotteryNum[2],20)
    numLb3:setAnchorPoint(ccp(1,0))
    numLb3:setPosition(iconSp3:getContentSize().width-5,5)
    numLb3:setScale(1/iconScale1)
    iconSp3:addChild(numLb3)

    local bkg_lb3=GetTTFLabelWrap(getlocal("ac_zjdz_lab4",{vo.gems,vo.rechargeNum[2]}),G_getLS(20,16),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    bkg_lb3:setPosition(ccp(20,titleBgSp3:getContentSize().height*0.5))
    bkg_lb3:setAnchorPoint(ccp(0,0.5))
    -- bkg_lb3:setColor(ccc3(174,255,0))
    titleBgSp3:addChild(bkg_lb3)

    local drawLb3=GetTTFLabel(getlocal("ac_redbagback_lb5",{math.floor(vo.more/vo.lotteryNum[2])}),20)
    drawLb3:setAnchorPoint(ccp(0.5,0))
    drawLb3:setPosition(bkg3:getContentSize().width-100,bkgH*0.5+20)
    bkg3:addChild(drawLb3)

    local function gotoPay()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local function drawHandler(tag,object)
        local vo=acZjdzVoApi:getAcVo()
        local num=0
        local rwdTimes = 0
        if tag==1 then
            num=vo.sign
            rwdTimes = vo.sign
        else
            num=vo.more
            rwdTimes = math.floor(num/vo.lotteryNum[tag])
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.zjdz then
                acZjdzVoApi:updateData(sData.data.zjdz)
                self:updateUI()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zjdz_lab7",{rwdTimes}),28)
            end
        end
        self:daDian(tag,num)
        socketHelper:zjdz_welgift(tag,realSwitchSubTab)
    end

    local buyItem3
    if vo.more>0 then
        buyItem3=GetButtonItem6("newUI_btn2.png",drawHandler,getlocal("superEquipLimit_tab1_drawBtn"),G_getLS(22,18))
    else
        drawLb3:setString("")
        buyItem3=GetButtonItem6("newUI_btn2.png",gotoPay,getlocal("ac_anniversary2_btn_gocharge"),G_getLS(22,18))
    end
    buyItem3:setAnchorPoint(ccp(0.5,1))
    local buyBtn3 = CCMenu:createWithItem(buyItem3)
    buyBtn3:setPosition(ccp(drawLb3:getPositionX(),drawLb3:getPositionY()-10))
    buyBtn3:setTouchPriority(-(self.layerNum-1)*20-5)
    bkg3:addChild(buyBtn3,5)
    buyItem3:setTag(2)
    
    local bkg2=LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
    bkg2:setAnchorPoint(ccp(0.5,0))
    bkg2:setPosition(ccp(G_VisibleSizeWidth*0.5,bkg3:getPositionY()+bkg3:getContentSize().height+20+minH))
    cell:addChild(bkg2)
    G_addSp(bkg2, ccp(G_getW(bkg2),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})
    local titleBgSp2 = G_addSp(bkg2, ccp(0,G_getH(bkg2)), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})

    local iconSp2_bkg = CCSprite:createWithSpriteFrameName("blueBg.png")
    iconSp2_bkg:setAnchorPoint(ccp(0.5,0.5))
    iconSp2_bkg:setPosition(ccp(posX,50))
    iconSp2_bkg:setScale(iconScale1)
    bkg2:addChild(iconSp2_bkg)

    local iconSp2 = CCSprite:createWithSpriteFrameName("aczjdz_new_ticket.png")
    iconSp2:setAnchorPoint(ccp(0.5,0.5))
    iconSp2:setPosition(ccp(posX,50))
    iconSp2:setScale(iconScale1)
    bkg2:addChild(iconSp2)

    local numLb2=GetTTFLabel("x"..vo.lotteryNum[1],20)
    numLb2:setAnchorPoint(ccp(1,0))
    numLb2:setPosition(iconSp2:getContentSize().width-5,5)
    numLb2:setScale(1/iconScale1)
    iconSp2:addChild(numLb2)

    local bkg_lb2=GetTTFLabelWrap(getlocal("ac_zjdz_lab3",{vo.rechargeNum[1]}),G_getLS(20,16),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    bkg_lb2:setPosition(ccp(bkg_lb3:getPositionX(),titleBgSp2:getContentSize().height*0.5))
    bkg_lb2:setAnchorPoint(ccp(0,0.5))
    titleBgSp2:addChild(bkg_lb2)

    local drawLb2=GetTTFLabel(getlocal("ac_redbagback_lb5",{vo.sign/vo.lotteryNum[1]}),20)
    drawLb2:setAnchorPoint(ccp(0.5,0))
    drawLb2:setPosition(bkg2:getContentSize().width-100,bkgH*0.5+20)
    bkg2:addChild(drawLb2)

    local buyItem2
    if vo.sign>0 then
        buyItem2=GetButtonItem6("newUI_btn2.png",drawHandler,getlocal("superEquipLimit_tab1_drawBtn"),G_getLS(22,18))
    else
        drawLb2:setString("")
        buyItem2=GetButtonItem6("newUI_btn2.png",gotoPay,getlocal("ac_anniversary2_btn_gocharge"),G_getLS(22,18))
    end
    buyItem2:setAnchorPoint(ccp(0.5,1))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(ccp(drawLb2:getPositionX(),drawLb2:getPositionY()-10))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg2:addChild(buyBtn2,5)
    buyItem2:setTag(1)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acZjdzTab1:daDian(type,num)
    -- 单笔第一档充值领取的次数。（ac_zhongjindazao_1）
    -- 单笔第二档充值领取的次数（ac_ zhongjindazao_2）
    -- 抽奖次数（ac_ zhongjindazao_2）

    local events={}
    if type==1 then
        events={ac_zhongjindazao_1={type=2,value=num}}
    elseif type==2 then
        events={ac_zhongjindazao_2={type=2,value=num}}
    elseif type==3 then
        events={ac_zhongjindazao_3={type=2,value=num}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acZjdzTab1:tick()
    if acZjdzVoApi:acIsStop()==true then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acZjdzTab1:updateUI()
    local vo = acZjdzVoApi:getAcVo()
    local acVo = acZjdzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
end

function acZjdzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rj("public/aczjdz_new_bg1.jpg")
end
