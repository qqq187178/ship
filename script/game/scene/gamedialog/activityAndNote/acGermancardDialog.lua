acGermancardDialog=commonDialog:new()

function acGermancardDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.isToday=false
    return nc
end

function acGermancardDialog:initTableView()
  if self.panelLineBg then
    self.panelLineBg:setVisible(false)
  end

    local addH=0
    if G_isIphone5()==false then
        addH=25
    end

    self.cellH=G_VisibleSizeHeight-110-20+addH+5
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-110+addH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,20))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acGermancardDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initProgress(cell)
    self:initState_draw(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGermancardDialog:initProgress(cell)
    local vo=acGermancardVoApi:getAcVo()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,300))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setOpacity(0)
    backSprie:setPosition(ccp(20,self.cellH))
    cell:addChild(backSprie)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5))
    backSprie:addChild(bkg)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_germancard_info4"),"\n",getlocal("ac_germancard_info3"),"\n",getlocal("ac_germancard_info2"),"\n",getlocal("ac_germancard_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("acHappyday_info.png","acHappyday_info_down.png","acHappyday_info.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    menuDesc:setPosition(ccp(bkg:getContentSize().width-15,bkg:getContentSize().height-10))
    bkg:addChild(menuDesc,1)

    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local minSize=0
    if G_isLongLanguage() then
        minSize=-5
    end
    local descLb=GetTTFLabelWrap(getlocal("ac_germancard_desc"),25+minSize,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setColor(ccc3(243,209,92))
    descLb:setPosition(ccp(bkgW*0.46,bkg:getContentSize().height-25))
    bkg:addChild(descLb)

    local descLb2=GetTTFLabelWrap(getlocal("ac_germancard_lb12"),21+minSize,CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0,0))
    descLb2:setColor(ccc3(101,227,254))
    descLb2:setPosition(ccp(20,15))
    bkg:addChild(descLb2)

    local gemSp=LuaCCSprite:createWithSpriteFrameName("ac_germancard_gold.png",function()end)
    gemSp:setAnchorPoint(ccp(0,0))
    gemSp:setPosition(ccp(10,85))
    bkg:addChild(gemSp)

    local curNum1 = math.min(vo.gem,vo.recharge[1])
    local curNum2 = math.min(vo.gem,vo.recharge[2])
    local maxNum = vo.recharge[2]
    local percentStr = curNum2.."/"..maxNum
    local percent = curNum2/maxNum*100
    AddProgramTimer(bkg,ccp(110,100),225,226,percentStr,"ac_germancard_pro2.png","ac_germancard_pro1.png",227,1,1)--225 前面图片 226 数字 227 背景图片
    local progress =bkg:getChildByTag(225)
    local progressBg = bkg:getChildByTag(227)
    progress:setAnchorPoint(ccp(0,0.5)) 
    progressBg:setAnchorPoint(ccp(0,0.5))
    progress =tolua.cast(progress,"CCProgressTimer")
    progress:setPercentage(percent)
    tolua.cast(progress:getChildByTag(226),"CCLabelTTF"):setString(percentStr)

    local prW=406
    local sx1=110+prW*vo.recharge[1]/maxNum
    local sx2=110+prW*vo.recharge[2]/maxNum
    local arrSp1=LuaCCSprite:createWithSpriteFrameName("ac_germancard_a1.png",function()end)
    arrSp1:setAnchorPoint(ccp(0.5,0))
    arrSp1:setPosition(ccp(sx1,120))
    bkg:addChild(arrSp1)

    local arrLb1 = GetTTFLabel(getlocal("ac_germancard_t1"),18)
    arrLb1:setAnchorPoint(ccp(0.5,0))
    arrLb1:setColor(ccc3(101,227,254))
    arrLb1:setPosition(ccp(sx1, arrSp1:getPositionY()+arrSp1:getContentSize().height))
    bkg:addChild(arrLb1)

    local numLb1 = GetTTFLabel(vo.recharge[1],18)
    numLb1:setAnchorPoint(ccp(0.5,1))
    numLb1:setColor(ccc3(101,227,254))
    numLb1:setPosition(ccp(sx1, arrSp1:getPositionY()+arrSp1:getContentSize().height-70))
    bkg:addChild(numLb1)

    local arrSp2=LuaCCSprite:createWithSpriteFrameName("ac_germancard_a2.png",function()end)
    arrSp2:setAnchorPoint(ccp(0.5,0))
    arrSp2:setPosition(ccp(sx2,120))
    bkg:addChild(arrSp2)

    local minSize2=18
    if G_isLongLanguage() then
        minSize2=16
    end
    local arrLb2 = GetTTFLabel(getlocal("ac_germancard_t2"),minSize2)
    arrLb2:setAnchorPoint(ccp(0.5,0))
    arrLb2:setColor(ccc3(243,209,92))
    arrLb2:setPosition(ccp(sx2, arrSp2:getPositionY()+arrSp2:getContentSize().height))
    bkg:addChild(arrLb2)

    local numLb2 = GetTTFLabel(vo.recharge[2],18)
    numLb2:setAnchorPoint(ccp(0.5,1))
    numLb2:setColor(ccc3(243,209,92))
    numLb2:setPosition(ccp(sx2, arrSp2:getPositionY()+arrSp2:getContentSize().height-70))
    bkg:addChild(numLb2)

    local function payHandler(tag,object)
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end

    local btnItem1=GetButtonItem("ac_germancard_btn2.png","ac_germancard_btn22.png","ac_germancard_btn22.png",payHandler,2,getlocal("recharge"),25+minSize)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(bkg:getContentSize().width-90,15))
    bkg:addChild(btn1)
end

function acGermancardDialog:initState_draw(cell)
    local vo=acGermancardVoApi:getAcVo()
    for k,v in pairs(vo.dayCount) do
        local addH=0
        local addH2=0
        if G_isIphone5()==false then
            addH=-50
            addH2=20
        end

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,300))
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setOpacity(0)
        backSprie:setPosition(ccp(20,self.cellH-(350+addH)*k+20+addH2))
        cell:addChild(backSprie)

        local bkg=LuaCCSprite:createWithSpriteFrameName("ac_germancard_bkg"..k..".png",function()end)
        bkg:setAnchorPoint(ccp(1,0))
        bkg:setPosition(ccp(backSprie:getContentSize().width,20))
        backSprie:addChild(bkg)

        local titleBkg=LuaCCSprite:createWithSpriteFrameName("achfdz_title_bkg.png",function()end)
        titleBkg:setAnchorPoint(ccp(0.5,0))
        titleBkg:setPosition(ccp(backSprie:getContentSize().width*0.5,bkg:getPositionY()+bkg:getContentSize().height+10))
        backSprie:addChild(titleBkg)

        local tlb = GetTTFLabel(getlocal("ac_germancard_t"..k),24)
        tlb:setAnchorPoint(ccp(0,0.5))
        tlb:setPosition(ccp(titleBkg:getContentSize().width*0.4, titleBkg:getContentSize().height*0.5))
        titleBkg:addChild(tlb)
        if k==1 then
            tlb:setColor(ccc3(101,227,254))
        else
            tlb:setColor(ccc3(243,209,92))
        end

        local girlSp=LuaCCSprite:createWithSpriteFrameName("ac_germancard_p"..k..".png",function()end)
        girlSp:setAnchorPoint(ccp(0,0))
        girlSp:setPosition(ccp(0,20))
        backSprie:addChild(girlSp)

        local arrowSp=LuaCCSprite:createWithSpriteFrameName("ac_germancard_pb.png",function()end)
        arrowSp:setAnchorPoint(ccp(0,0))
        arrowSp:setPosition(ccp(0,0))
        backSprie:addChild(arrowSp)

        local arrNum=math.floor(vo.dayCount[k]*vo.backReward[k])
        local arrLb=GetBMLabel(arrNum,G_FontAlliance,20)
        arrLb:setAnchorPoint(ccp(0,0.5))
        arrLb:setPosition(ccp(10,arrowSp:getContentSize().height*0.5-2))
        arrLb:setScale(0.3)
        arrowSp:addChild(arrLb)

        local arrLb2 = GetTTFLabel(getlocal("ac_germancard_lb13"),25)
        arrLb2:setAnchorPoint(ccp(0,0.5))
        arrLb2:setPosition(ccp(100, arrowSp:getContentSize().height*0.5))
        arrowSp:addChild(arrLb2)

        local bkgW=backSprie:getContentSize().width
        local bkgH=backSprie:getContentSize().height
        local openDay=G_getWeeTs(vo.ot[k])
        local curDay=G_getWeeTs(base.serverTime)
        local dayNum=(curDay-openDay)/3600/24+1
        local lastDay=math.max(0,vo.dayCount[k]-dayNum)

        local titleW=350
        local descW=200
        local titleLb
        local descLb
        local minSize=0
        if G_isLongLanguage() then
            minSize=-5
        end
        if vo.ot[k]>0 then
            titleLb=GetTTFLabelWrap(getlocal("ac_germancard_lb6",{dayNum}),24+minSize,CCSizeMake(titleW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            descLb = GetTTFLabelWrap(getlocal("ac_germancard_lb7",{lastDay}),22,CCSizeMake(descW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        else
            titleLb = GetTTFLabelWrap(getlocal("ac_germancard_lb2",{vo.backReward[k]}),24+minSize,CCSizeMake(titleW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            descLb = GetTTFLabelWrap(getlocal("ac_germancard_lb3",{vo.dayCount[k]}),22,CCSizeMake(descW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        end
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setColor(ccc3(101,227,254))
        titleLb:setPosition(ccp(bkgW*0.4,bkg:getContentSize().height-25))
        bkg:addChild(titleLb)

        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(bkgW*0.5,bkg:getContentSize().height-70))
        bkg:addChild(descLb)

        self:initBtn(backSprie,k)
    end
end

function acGermancardDialog:initBtn(backSprie,index)
    local vo=acGermancardVoApi:getAcVo()

    local function openHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.germancard then
                acGermancardVoApi:updateData(sData.data.germancard) 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_germancard_lb10"),30)  
                self:updateUI()
            end
        end
        self:daDian(index)
        socketHelper:germancard_open(index,realSwitchSubTab)
    end

    local function drawHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.germancard then
                acGermancardVoApi:updateData(sData.data.germancard)   
                FormatItem2(sData.data.reward,true,true)
                self:updateUI()
            end
        end
        self:daDian(index+2)
        socketHelper:germancard_reward(index,realSwitchSubTab)
    end

    local btnStr=""
    local btnEnabled=true
    local btnFun=function()end
    if acGermancardVoApi:canOpen(index)==true then
        btnStr="ac_germancard_lb9"
        btnFun=openHandler
        btnEnabled=true
    elseif acGermancardVoApi:canDraw(index)==true then
        btnStr="ac_anniversary2_btn_get"
        btnFun=drawHandler
        btnEnabled=true
    else
        local isOpen=(vo and vo.ot and vo.ot[index]~=0)--开启了
        if isOpen and acGermancardVoApi:canDraw()==false then
            btnStr="ac_anniversary2_btn_got"
            btnEnabled=false
        else
            btnStr="ac_germancard_lb11"
            btnEnabled=false
        end
    end

    local minSize=0
    if G_isLongLanguage() then
        minSize=-5
    end
    local btnItem1=GetButtonItem("ac_germancard_btn1.png","ac_germancard_btn11.png","ac_germancard_btn11.png",btnFun,2,getlocal(btnStr),25+minSize)
    btnItem1:setAnchorPoint(ccp(1,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(backSprie:getContentSize().width-90,35))
    backSprie:addChild(btn1)
    btnItem1:setEnabled(btnEnabled)
end

function acGermancardDialog:getCurDayNum(k)
    local vo=acGermancardVoApi:getAcVo()
    if vo.lt[k]>0 then
        return math.ceil((vo.lt[k]-vo.t)/24/3600)
    else
        return 0
    end
end

function acGermancardDialog:tick()
    local vo=acGermancardVoApi:getAcVo()
    if vo then
        local isOver,isStop=acGermancardVoApi:isOver()
        if isStop then
            self:close()
        else
            local curDay=G_getDate(base.serverTime).day
            if self.isToday~=curDay then
                self.isToday=curDay
                self:updateUI()
            end
        end
    end
end

function acGermancardDialog:update()
    self:updateUI()
end

function acGermancardDialog:updateUI()
    local acVo = acGermancardVoApi:getAcVo()
    if acVo ~= nil then
        if self.tv then
          local recordPoint=self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acGermancardDialog:daDian(type)
    -- 开启低级福利月卡次数。（ac_deguoyueka_1）；
    -- 开启高级福利月卡次数（ac_deguoyueka_2）
    -- 领取低级福利月卡数（ac_deguoyueka_3）
    -- 领取高级福利月卡数（ac_deguoyueka_4）

    local events={}
    if type==1 then
        events={ac_deguoyueka_1={type=1,value=1}}
    elseif type==2 then
        events={ac_deguoyueka_2={type=1,value=1}}
    elseif type==3 then
        events={ac_deguoyueka_3={type=1,value=1}}
    elseif type==4 then
        events={ac_deguoyueka_4={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acGermancardDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
