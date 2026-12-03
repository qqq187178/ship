acDouble11Tab1 ={}
function acDouble11Tab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.isToday =nil
    self.isbeginS=true
    self.bgLayer=nil
    self.layerNum=nil
    self.isbeginSell=false
    self.tv =nil
    self.countDownTimeDec=nil
    self.countDownTimeStr=nil
    self.countDownTimeDec2=nil
    self.countDownTimeStr2=nil
    self.countDownNum=nil
    self.countDownNum2=nil
    self.td =nil
    self.upstartLab=nil
    
    self.groupStr=nil
    self.groupStr2=nil
    self.isHasBuy =false
    self.version =1

    return nc;

end

function acDouble11Tab1:init(layerNum)
    self.isToday =acDouble11VoApi:isToday()
    self.version =acDouble11VoApi:getVersion()
    
    if self.version and self.version~=1 then
        self.version=2
    end
    self:socketFirst()
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self:initTableView()
    
    local function forbidClick()
   
   end
   local rect2 = CCRect(0, 0, 50, 50);
   local capInSet = CCRect(20, 20, 10, 10);
   self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
   self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
   self.topforbidSp:setAnchorPoint(ccp(0,0))
   self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
   self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
   self.bottomforbidSp:setAnchorPoint(ccp(0,0))
   local topY
   local topHeight
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     topY=tvY+self.tv:getViewSize().height
     topHeight=G_VisibleSizeHeight-topY
   else
     topHeight=0
     topY=0
   end
   self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
   self.topforbidSp:setPosition(0,topY)
   self.bgLayer:addChild(self.topforbidSp)

   self.bgLayer:addChild(self.bottomforbidSp)
   self.topforbidSp:setVisible(false)
   self.bottomforbidSp:setVisible(false)
   self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tv:getPositionY()))

   -- print("topy:"..topY.."topHeight:"..topHeight.."bottomH:"..self.tv:getPositionY())

    return self.bgLayer
end

function acDouble11Tab1:socketFirst( )
    if acDouble11VoApi:isInTime( ) then
      local otherData,shop = acDouble11VoApi:returWhiPanicShop( ) --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
      local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.double11 then
                if sData.data.double11.qg then
                    acDouble11VoApi:setPanicedTab(sData.data.double11.qg )--设置本轮已抢购的tab
                end
                if sData.data.double11.t then
                    acDouble11VoApi:setLastTime(sData.data.double11.t)--最近一次动作时间戳
                end
                if sData.data.double11.dgem then
                    acDouble11VoApi:setNearScratchGold(sData.data.double11.dgem )--最近一次挂奖钱数
                end
                if sData.data.double11.shop then
                    acDouble11VoApi:setPanicedShopNums(sData.data.double11.shop)
                end
                if sData.data.double11.dg then
                    acDouble11VoApi:setScratchTb(sData.data.double11.dg)--更新刮刮奖 奖池的金币数量
                end
                if sData.data.double11.buyshop then
                    acDouble11VoApi:setbuyShopNums(sData.data.double11.buyshop)
                end
            end
               
              local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.double11 then
                        if sData.data.double11.buyshop then
                             acDouble11VoApi:setbuyShopNums(sData.data.double11.buyshop)
                        end
                    end
                end
              end
              socketHelper:double11PanicBuying( getRawardCallback,"getbuyShop")
            if self.tv then
                self.tv:reloadData()
            end
            
        end
      end
      socketHelper:double11PanicBuying( getRawardCallback,"getshop",shop)
    end
end

function acDouble11Tab1:initTableView( )
    self:socketFirst()

    self:initUpPanel()
    self:initDownPanel()
    self:tick()
end

function acDouble11Tab1:initUpPanel()
    local fsize = 35
    local fontSize = 25
    local kqsize=30
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=25
        fontSize = 18
        kqsize=25
    end
    local timePosW =260
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        timePosW = 190
    end

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0,1))
    acLabel:setPosition(ccp(70,self.bgLayer:getContentSize().height-180))
    acLabel:setColor(G_ColorYellow)
    self.bgLayer:addChild(acLabel,2)

    local acVo = acDouble11VoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX()+acLabel:getContentSize().width, acLabel:getPositionY()))
    self.bgLayer:addChild(messageLabel)

    local function touch33(...)
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,acLabel:getPositionY()+30))
    self.bgLayer:addChild(menuDesc,55)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvH=550;
    if G_isIphone5()==false and G_isIphoneX()==false then
        tvH = 350
    end
    local upStartY = acLabel:getPositionY()-50

    local function nilFun()
    end
    local upBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),nilFun);
    upBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,tvH+80))
    upBg:setAnchorPoint(ccp(0,1))
    upBg:setPosition(ccp(30,upStartY+15))
    self.bgLayer:addChild(upBg)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local girlSp = CCSprite:create("public/acGirlImage.png")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- girlSp:setPosition(ccp(190,260))
    -- upBg:addChild(girlSp)

    local groupSelf = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5+20,upStartY))
    groupSelf:ignoreAnchorPointForPosition(false)
    groupSelf:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(groupSelf)

    self.groupStr = GetTTFLabel("",fontSize)
    self.groupStr:setAnchorPoint(ccp(0.5,0.5))
    self.groupStr:setPosition(ccp(G_VisibleSizeWidth*0.5,groupSelf:getPositionY()-groupSelf:getContentSize().height*0.5))
    -- self.groupStr:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.groupStr)

    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-80,tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40,groupSelf:getPositionY()-groupSelf:getContentSize().height-10-tvH))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local shipeiH = 30
    if G_isIphone5()==false and G_isIphoneX() == false then
        shipeiH = 10
    end

    --下一场即将开始
    local upBgW = upBg:getContentSize().width
    local min,sec = acDouble11VoApi:getCountdown( )
    self.countDownTimeStr = GetTTFLabel(getlocal("activity_double11_countdown",{min,sec}),fsize)
    self.countDownTimeStr:setAnchorPoint(ccp(0.5,0))
    self.countDownTimeStr:setPosition(ccp(upBgW*0.5,20))
    self.countDownTimeStr:setColor(G_ColorYellow)
    upBg:addChild(self.countDownTimeStr,shipeiH)

    self.countDownTimeDec = GetTTFLabel(getlocal("activity_double11_countdownStr"),fsize)
    self.countDownTimeDec:setAnchorPoint(ccp(0.5,0))
    self.countDownTimeDec:setPosition(ccp(upBgW*0.5,self.countDownTimeStr:getPositionY()+self.countDownTimeDec:getContentSize().height+20))
    self.countDownTimeDec:setColor(G_ColorYellow)
    upBg:addChild(self.countDownTimeDec,10)
    
    self.upGuagua,self.upGuaBtn,self.guaguaLab_up1,self.guaguaLab_up2 = self:getGuaGuaka(0)
    upBg:addChild(self.upGuagua)
    self.upGuagua:setPosition(ccp(upBgW*0.5,self.countDownTimeDec:getPositionY()+self.countDownTimeDec:getContentSize().height+20+shipeiH))

    self.countDownNum = GetTTFLabelWrap("",fontSize,CCSizeMake(350,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.countDownNum:setAnchorPoint(ccp(0.5,0))
    self.countDownNum:setPosition(ccp(self.upGuagua:getContentSize().width*0.5,35))
    self.countDownNum:setColor(G_ColorYellow)
    self.upGuagua:addChild(self.countDownNum)

    local shipeiH2 = 90
    if G_isIphone5()==false and G_isIphoneX() == false then
        shipeiH2 = 10
    end
    self.upstartLab=GetTTFLabel("",kqsize)
    self.upstartLab:setAnchorPoint(ccp(0.5,0.5))
    self.upstartLab:setPosition(ccp(upBgW*0.5,self.upGuagua:getPositionY()+self.upGuagua:getContentSize().height+shipeiH2+shipeiH))
    -- self.upstartLab:setColor(G_ColorRed)
    upBg:addChild(self.upstartLab)

    local lbSize=35
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        lbSize=22
    end
    local showTitle = getlocal("activity_double11_title_v"..self.version)
    self.upOverLab=GetTTFLabel(getlocal("activity_double11_buyEnd",{showTitle}),lbSize)
    self.upOverLab:setAnchorPoint(ccp(0.5,0.5))
    self.upOverLab:setPosition(ccp(upBgW*0.5,self.upGuagua:getPositionY()+self.upGuagua:getContentSize().height+30+shipeiH))
    self.upOverLab:setColor(G_ColorRed)
    upBg:addChild(self.upOverLab)

end

function acDouble11Tab1:initDownPanel()

    local fsize = 35
    local fontSize = 25
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=20
        fontSize=20
    end
    
    local function nilFun()
    end

    self.countDownTimeDec2 = GetTTFLabel(getlocal("activity_double11_closeTime"),fontSize)
    self.countDownTimeDec2:setAnchorPoint(ccp(0,1))
    self.countDownTimeDec2:setColor(G_ColorYellow)
    self.bgLayer:addChild(self.countDownTimeDec2,10)

    local min,sec = acDouble11VoApi:getCountdown( )
    self.countDownTimeStr2 = GetTTFLabel(getlocal("activity_double11_countdown",{min-5,sec}),fontSize)
    self.countDownTimeStr2:setAnchorPoint(ccp(0,1))
    self.countDownTimeStr2:setColor(G_ColorYellow)
    self.bgLayer:addChild(self.countDownTimeStr2,10)
    self.countDownTimeDec2:setPosition(ccp(G_VisibleSizeWidth*0.5-(self.countDownTimeDec2:getContentSize().width+self.countDownTimeStr2:getContentSize().width)*0.5,self.tv:getPositionY()-15))
    self.countDownTimeStr2:setPosition(ccp(self.countDownTimeDec2:getPositionX()+self.countDownTimeDec2:getContentSize().width,self.countDownTimeDec2:getPositionY()))

    self.groupStr2 = GetTTFLabel("",fontSize)
    self.groupStr2:setAnchorPoint(ccp(0.5,1))
    self.groupStr2:setPosition(ccp(G_VisibleSizeWidth*0.5,self.countDownTimeDec2:getPositionY()-40))
    self.bgLayer:addChild(self.groupStr2)

    local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),nilFun);
    downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,170))
    downBg:setAnchorPoint(ccp(0,0))
    downBg:setPosition(ccp(30,40))
    self.bgLayer:addChild(downBg)

    self.downGuagua,self.downGuaBtn,self.guaguaLab_down1,self.guaguaLab_down2 = self:getGuaGuaka(1)
    downBg:addChild(self.downGuagua)
    self.downGuagua:setPosition(ccp(downBg:getContentSize().width*0.5,5))

    local showTitle = getlocal("activity_double11_title_v"..self.version)
    self.overLab = GetTTFLabel(getlocal("activity_double11_buyEnd",{showTitle}),fsize)
    self.overLab:setAnchorPoint(ccp(0.5,0.5))
    self.overLab:setPosition(downBg:getContentSize().width*0.5, downBg:getContentSize().height*0.5)
    downBg:addChild(self.overLab)

    self.overLab2 = GetTTFLabel(getlocal("activity_double11_tab1_ac_over"),fsize)
    self.overLab2:setAnchorPoint(ccp(0.5,0.5))
    self.overLab2:setPosition(downBg:getContentSize().width*0.5, downBg:getContentSize().height*0.5)
    downBg:addChild(self.overLab2)

    self.countDownNum2 = GetTTFLabelWrap("",fontSize,CCSizeMake(350,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.countDownNum2:setAnchorPoint(ccp(0.5,0))
    self.countDownNum2:setPosition(ccp(self.downGuagua:getContentSize().width*0.5,35))
    self.countDownNum2:setColor(G_ColorYellow)
    self.downGuagua:addChild(self.countDownNum2)
end

function acDouble11Tab1:getGuaGuaka(nexthang)
    local fsize = 25
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=18
    end

    local function touchCard( tag,object )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        self:getScratchGold(nexthang)
    end 

    local guaguaBkg =CCSprite:createWithSpriteFrameName("double11_bkg_guagua2.png")
    guaguaBkg:setAnchorPoint(ccp(0.5,0))

    local rightLab = GetTTFLabel("",fsize)
    rightLab:setAnchorPoint(ccp(0.5,0))
    rightLab:setPosition(guaguaBkg:getContentSize().width*0.5,80)
    rightLab:setColor(G_ColorRed)
    guaguaBkg:addChild(rightLab)

    local leftLab = GetTTFLabel(getlocal("activity_double11_guaguaka_tip2"),fsize)
    leftLab:setAnchorPoint(ccp(0.5,0))
    leftLab:setPosition(guaguaBkg:getContentSize().width*0.5,110)
    guaguaBkg:addChild(leftLab)

    local bkgW = guaguaBkg:getContentSize().width
    local guabkg = CCSprite:createWithSpriteFrameName("double11_bkg_guagua.png");
    guabkg:setAnchorPoint(ccp(0.5,0))
    guabkg:setPosition(ccp(bkgW*0.5,30))
    guaguaBkg:addChild(guabkg)

    local guaBtn=GetButtonItem("double11_bkg_guagua1.png","double11_bkg_guagua1.png","double11_bkg_guagua1.png",touchCard,11)--------------假数据 用配置里的数据 
    guaBtn:setAnchorPoint(ccp(0.5,0))
    local guaMenu=CCMenu:createWithItem(guaBtn)
    guaMenu:setAnchorPoint(ccp(0.5,0))
    guaMenu:setPosition(ccp(bkgW*0.5,30))
    guaMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    guaguaBkg:addChild(guaMenu)

    return guaguaBkg,guaBtn,leftLab,rightLab
end

function acDouble11Tab1:eventHandler( handler,fn,idx,cel)
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        topY=tvY+self.tv:getViewSize().height
        topHeight=G_VisibleSizeHeight-topY
        self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
        self.topforbidSp:setPosition(0,topY)
        self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tv:getPositionY()))
    end

if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local hangNum = acDouble11VoApi:getShowAllNums()
    self.cellH = 200*hangNum+20
    return CCSizeMake(G_VisibleSizeWidth-80, self.cellH)

    -- local larNums   = acDouble11VoApi:getShowDiaAllNums(2)
    -- local needWidth = G_VisibleSizeWidth*0.33*larNums
    -- return  CCSizeMake(needWidth,G_VisibleSizeHeight*0.4)-- -100
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    self:pushRes(cell)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acDouble11Tab1:pushRes(inBglayer)
    local strSize2 = 16
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =24
    elseif G_getCurChoseLanguage() =="ru" then
        strSize2 =13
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
        -- print("here----tv----->")
        
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if tag >10 and tag <30 then
                local idx = tag -10

                local isInTime,curTime = acDouble11VoApi:isInTime( )
                local panicedTb = acDouble11VoApi:getPanicedTab( )
                local showShopEnd = nil
                if isInTime then
                    showShopEnd =panicedTb["t"..curTime]
                end
                if showShopEnd and SizeOfTable(showShopEnd)>0 then
                    for k,v in pairs(showShopEnd) do
                        if v =="i"..idx then
                            do return end
                        end
                    end
                end
                local costNum,halfNum,lastNum,rewardData,initRewardTb = acDouble11VoApi:getPanicShopTbData(idx,2)
                -- print("tag------>",idx)        
                --action  =grab     开始抢购      shop=1  是第几个抢购的商店   sid='i1'   是那个物品
                local otherData,upTime = acDouble11VoApi:isInTime( )
                if acDouble11VoApi:isInTime( ) then
                    local function panicBack( ... )
                        self:panicBack(idx,rewardData,costNum,halfNum,lastNum,upTime,initRewardTb)
                    end 
                    self.td=sellShowSureDialog:new()
                    self.td:init(panicBack,nil,false,costNum,halfNum,false,nil,sceneGame,rewardData[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
                end
            end
        end
    end
    local isInTime,curTime = acDouble11VoApi:isInTime( )
    local panicedTb = acDouble11VoApi:getPanicedTab( )
    local showShopEnd =panicedTb["t"..curTime]
    if isInTime ==false then
        acDouble11VoApi:setPanicedShopNums(nil)
        acDouble11VoApi:setPanicedTab(nil )
        acDouble11VoApi:setScratchTimeTb(nil)
    end
    local picStr = "Icon_BG.png"
    local picNums = 10
    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"
    -- local lastNums = 100

    local hangNum,resNums = acDouble11VoApi:getShowAllNums()
    local picShowPos = G_VisibleSizeWidth-80
    local itemH = 200
    local m = 0
    local n = 10
    for i=1,hangNum do
        for j=1,3 do
            m=m+1
            n =n+1
            if  m <= resNums then
                local needWidth   = 40+picShowPos*0.09*j+picShowPos*0.25*(j-1)
                local rewardData  = nil
                local strHeightPos=nil
                local picScale = nil
                costNum,halfNum,lastNum,rewardData = acDouble11VoApi:getPanicShopTbData(m,2)
                if rewardData and SizeOfTable(rewardData)>0 then
                    picStr =rewardData[1].pic
                    picNums =rewardData[1].num
                end
                local sellBtn=GetButtonItem("double11_bkg_default.png","double11_bkg_select.png","double11_bkg_default.png",touch,n)--------------假数据 用配置里的数据 
                local sellMenu=CCMenu:createWithItem(sellBtn)
                sellMenu:setAnchorPoint(ccp(0.5,0))
                sellMenu:setPosition(ccp(needWidth,self.cellH-itemH*(i-0.5)-20))
                sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                inBglayer:addChild(sellMenu,1)

                local pic = picStr--CCSprite:createWithSpriteFrameName(picStr)--------------假数据 用配置里的数据 
                pic:setAnchorPoint(ccp(0.5,0.5))
                pic:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()+28))
                inBglayer:addChild(pic,1)
                pic:setScale(85/pic:getContentSize().width)
                strHeightPos = sellMenu:getPositionY()-25 --pic:getPositionY()-pic:getContentSize().height*0.5-5
                
                local picNumsStr = GetTTFLabel("x"..picNums,22)
                picNumsStr:setAnchorPoint(ccp(1,0))
                picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(picNumsStr,2)

                local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
                strBg:setAnchorPoint(ccp(1,0))
                strBg:setOpacity(150)
                strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
                strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
                strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(strBg,1)

                local retimeBg =CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")----
                retimeBg:setScaleX((sellBtn:getContentSize().width-4)/retimeBg:getContentSize().width)
                retimeBg:setScaleY((sellBtn:getContentSize().height*0.85-4)/retimeBg:getContentSize().height)
                -- retimeBg:setOpacity(5)
                retimeBg:ignoreAnchorPointForPosition(false)
                retimeBg:setAnchorPoint(ccp(0.5,0.5))
                retimeBg:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
                inBglayer:addChild(retimeBg,2)
                retimeBg:setVisible(false)

                local panicedOver=GetTTFLabelWrap(getlocal("hasBuy"),strSize2,CCSizeMake(80,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                panicedOver:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
                panicedOver:setAnchorPoint(ccp(0.5,0.5));
                inBglayer:addChild(panicedOver,2)
                panicedOver:setColor(G_ColorGreen)
                panicedOver:setVisible(false)

                if showShopEnd and SizeOfTable(showShopEnd)>0 then
                    for k,v in pairs(showShopEnd) do
                        if v =="i"..m then
                            retimeBg:setVisible(true)
                            panicedOver:setVisible(true)
                        end
                    end
                end

                 local numSubWidth = 0
                 local numSubWidth2 = 0
                if costNum >9999 then
                    numSubWidth =-17

                elseif costNum>999 then
                    numSubWidth =-10
                end
                if halfNum > 1000 then
                    numSubWidth2 =-8
                elseif halfNum<10 and halfNum >-1 then
                    numSubWidth2 =10
                elseif (halfNum>99 and halfNum<1000) or halfNum <0 then
                    numSubWidth2 = -7
                end

                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setScale(0.8)
                goldIcon:setAnchorPoint(ccp(0,1))
                goldIcon:setPosition(ccp(pic:getPositionX()-50,strHeightPos))
                inBglayer:addChild(goldIcon,1)
                
                local costStr = GetTTFLabel(costNum,22)
                costStr:setAnchorPoint(ccp(0,0.5))
                costStr:setPosition(ccp(goldIcon:getPositionX()+35,strHeightPos+2))
                inBglayer:addChild(costStr,1)
                costStr:setColor(G_ColorRed)

                local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                rline:setAnchorPoint(ccp(0,0.5))
                rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                rline:setPosition(ccp(costStr:getPositionX(),strHeightPos))
                inBglayer:addChild(rline,1)

                local costStr2 = GetTTFLabel(halfNum,22)
                costStr2:setAnchorPoint(ccp(0,0.5))
                costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-20))
                inBglayer:addChild(costStr2,1)

                -- local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
                -- goldIcon2:setScale(0.8)
                -- goldIcon2:setPosition(ccp(costStr2:getPositionX()+costStr2:getContentSize().width+numSubWidth2,strHeightPos))
                -- inBglayer:addChild(goldIcon2,1)

                local lineSp=CCSprite:createWithSpriteFrameName("double11_line.png")
                lineSp:setAnchorPoint(ccp(0.5,0.5))
                lineSp:setScaleX((sellBtn:getContentSize().width-25)/lineSp:getContentSize().width)
                lineSp:setPosition(ccp(pic:getPositionX(),strHeightPos-33))
                inBglayer:addChild(lineSp,1)

                local panicNumsTb = acDouble11VoApi:getPanicedShopNums( )
                
                if panicNumsTb and SizeOfTable(panicNumsTb)>0 and panicNumsTb["i"..m] then 
                    -- print("lastNums - panicNumsTb[i..m]",lastNum , panicNumsTb["i"..m])
                    lastNum = lastNum - tonumber(panicNumsTb["i"..m])
                    if lastNum <0 then
                        lastNum =0
                    end
                end

                local lastNumsStr = GetTTFLabel(getlocal("activity_double11_lastNums",{lastNum}),strSize2-2)
                lastNumsStr:setAnchorPoint(ccp(0.5,0))
                lastNumsStr:setPosition(ccp(pic:getPositionX(),strHeightPos-60))
                inBglayer:addChild(lastNumsStr,1)

                local saleNum = string.format("%.2f",(costNum-halfNum)/costNum)*100
                local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
                sellIcon:setPosition(ccp(sellMenu:getPositionX()+50,sellMenu:getPositionY()+82))
                sellIcon:ignoreAnchorPointForPosition(false)
                sellIcon:setAnchorPoint(ccp(0.5,0.5))
                -- sellIcon:setScale(1)
                -- sellIcon:setRotation(0)
                inBglayer:addChild(sellIcon,2)

                local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                saleNumStr:setPosition(getCenterPoint(sellIcon))
                -- saleNumStr:setRotation(10)
                sellIcon:addChild(saleNumStr)
            end
        end
    end
end

function acDouble11Tab1:panicBack(idx,rewardData,costNum,halfNum,lastNum,upTime,initRewardTb)
    if playerVo.gems<halfNum then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem",{getlocal("notEnoughGem")}),30)
        do return end
    end
    local panicNumsTb = acDouble11VoApi:getPanicedShopNums()
    if panicNumsTb and SizeOfTable(panicNumsTb)>0 and panicNumsTb["i"..idx]>=lastNum then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_buyEndNums",{getlocal("activity_double11_buyEndNums")}),30)
        do return end
    end

    local isInTime,curTime = acDouble11VoApi:isInTime( )
    if upTime ~=curTime then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_buyEndNums"),30)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        do return end
    end
    local otherData,shop = acDouble11VoApi:returWhiPanicShop( )      --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.double11 then
                local gems = playerVoApi:getGems()
                playerVoApi:setGems(gems-halfNum)
                if sData.data.double11.qg then
                    local qg = sData.data.double11.qg
                    acDouble11VoApi:setPanicedTab(qg )
                    local rewarName = nil
                    for k,v in pairs(qg) do
                        if k == "t"..curTime then
                            for k,v in pairs(rewardData) do
                                rewarName =v.name
                                if v.type =="p" and v.key == "p601" then
                                else
                                    G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                end
                            end
                        end
                    end
                    G_showRewardTip(initRewardTb,true)
                    local showTitle = getlocal("activity_double11_title_v"..self.version)

                    local shwoMessage = getlocal("activity_double11_showAllBody",{G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),showTitle,rewarName})
                    if rewarName ~=nil then
                        chatVoApi:sendSystemMessage(shwoMessage)
                    end
                end
                if sData.data.double11.dgem then
                    acDouble11VoApi:setNearScratchGold(sData.data.double11.dgem )--最近一次挂奖钱数
                end
                if sData.data.double11.shop then
                    acDouble11VoApi:setPanicedShopNums(sData.data.double11.shop)
                end
                if sData.data.double11.dg then
                    acDouble11VoApi:setScratchTb(sData.data.double11.dg)--更新刮刮奖 奖池的金币数量
                end
                if sData.data.double11.buyshop then
                    acDouble11VoApi:setbuyShopNums(sData.data.double11.buyshop)
                end
            end
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        else
            if sData.data and sData.data.double11 then
                local gems = playerVoApi:getGems()
                playerVoApi:setGems(gems-halfNum)
                if sData.data.double11.qg then
                    local qg = sData.data.double11.qg
                    acDouble11VoApi:setPanicedTab(qg )
                end
                if sData.data.double11.dgem then
                    acDouble11VoApi:setNearScratchGold(sData.data.double11.dgem )--最近一次挂奖钱数
                end
                if sData.data.double11.shop then
                    acDouble11VoApi:setPanicedShopNums(sData.data.double11.shop)
                end
                if sData.data.double11.dg then
                    acDouble11VoApi:setScratchTb(sData.data.double11.dg)--更新刮刮奖 奖池的金币数量
                end
                if sData.data.double11.buyshop then
                    acDouble11VoApi:setbuyShopNums(sData.data.double11.buyshop)
                end
            end
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    socketHelper:double11PanicBuying( getRawardCallback,"grab",shop,'i'..idx,curTime ) --curTime: 用于后端校验当前购买时间是否相等

 end 

function acDouble11Tab1:tick( )
    local isInTime,curTimeHour,curTimeMin = acDouble11VoApi:isInTime( )
    local otherData,shopIdx = acDouble11VoApi:returWhiPanicShop()
    local otherData,shopIdx2 = acDouble11VoApi:returWhiPanicShop(true)
    local otherData,shopIdx3 = acDouble11VoApi:returWhiPanicShop(false)
    if isInTime then
        local min,sec =acDouble11VoApi:getCountdown()
        self.countDownTimeStr:setString(getlocal("activity_double11_countdown",{min,sec}))
        self.countDownTimeStr2:setString(getlocal("activity_double11_countdown",{min-5,sec}))

        if tonumber(curTimeMin)> 54 then
            -- print("下一场将要开始")
            if self.td  then
                self.td:close()
                self.td =nil
            end
            self:hideAlls()
            self:updataGuaGuaState(curTimeHour+1)

            local showTitle = getlocal("activity_double11_tab2_v"..self.version)
            local str = getlocal("activity_double11_shopName_"..shopIdx2)
            local str2 = getlocal("activity_double11_buyBegin2",{str})
            self.upstartLab:setString(str2)
            self.groupStr:setString(str)
            self.guaguaLab_up1:setString(getlocal("activity_double11_guaguaka_tip1",{showTitle}))
            self.guaguaLab_up2:setString(getlocal("activity_double11_guaguaka_tip2",{str}))

            if acDouble11VoApi:isLastTim() and curTimeHour==acDouble11VoApi:getStEdTime()[2]-1 then
                -- print("活动即将结束")
                self.overLab:setVisible(true)
                self.upOverLab:setVisible(true)
            else
                -- print("正常循环切换")
                local str = getlocal("activity_double11_shopName_"..shopIdx3)
                local str2 = getlocal("activity_double11_tab1_down_timeStr",{str})
                self.groupStr2:setString(str2)
                self.upstartLab:setVisible(true)
                self.guaguaLab_down1:setString(getlocal("activity_double11_guaguaka_tip1",{showTitle}))
                self.guaguaLab_down2:setString(getlocal("activity_double11_guaguaka_tip2",{str}))
                self.upGuagua:setVisible(true)
                self.downGuagua:setVisible(true)
                self.groupStr2:setVisible(true)
                local endtime = acDouble11VoApi:getStEdTime()
                -- print("curTimeHour: "..curTimeHour.."    ".."endtime:"..endtime[2])
                if curTimeHour~=acDouble11VoApi:getStEdTime()[2]-1 then
                    self:updataGuaGuaState(curTimeHour+1)
                    self.countDownTimeDec:setVisible(true)
                    self.countDownTimeStr:setVisible(true)
                else
                    if min==4 and sec==59 then
                        self:socketFirst()
                    end
                    self:updataGuaGuaState(8)
                end

                if curTimeHour==acDouble11VoApi:getStEdTime()[2]-2 then
                    self.downGuagua:setVisible(false)
                    self.overLab2:setVisible(true)
                end

                acDouble11VoApi:setPanicedShopNums(nil)
                self.isbeginSell=true
            end
        else
            --print("正在售卖")
            self:hideAlls()
            self:updataGuaGuaState(curTimeHour)

            local showTitle = getlocal("activity_double11_tab2_v"..self.version)
            local str = getlocal("activity_double11_shopName_"..shopIdx)
            self.groupStr:setString(str)

            local str = getlocal("activity_double11_shopName_"..shopIdx2)
            local str2 = getlocal("activity_double11_tab1_down_timeStr",{str})
            self.groupStr2:setString(str2)
            self.guaguaLab_down1:setString(getlocal("activity_double11_guaguaka_tip1",{showTitle}))
            self.guaguaLab_down2:setString(getlocal("activity_double11_guaguaka_tip2",{str}))

            self.tv:setVisible(true)
            self.groupStr:setVisible(true)
            self.groupStr2:setVisible(true)
            self.downGuagua:setVisible(true)
            self.countDownTimeDec2:setVisible(true)
            self.countDownTimeStr2:setVisible(true)

            if self.isbeginSell==true then
                self.isbeginSell=false
                acDouble11VoApi:setPanicedTab(nil)
                self.tv:reloadData()
            end

            
            if acDouble11VoApi:isLastTim()==true then
                print("没有下一场了")
                self.groupStr2:setVisible(false)
                self.downGuagua:setVisible(false)
                self.overLab:setVisible(true)
            else
                if curTimeHour==acDouble11VoApi:getStEdTime()[2]-1 then
                    self.downGuagua:setVisible(false)
                    self.overLab2:setVisible(true)
                end
            end
        end
        
    else
        print("不在活动时间")
        self:hideAlls()

        local showTitle = getlocal("activity_double11_tab2_v"..self.version)
        local str = getlocal("activity_double11_shopName_"..shopIdx)
        local str2 = getlocal("activity_double11_buyBegin2",{str})
        self.upstartLab:setString(str2)
        self.groupStr:setString(str)
        self.guaguaLab_up1:setString(getlocal("activity_double11_guaguaka_tip1",{showTitle}))
        self.guaguaLab_up2:setString(getlocal("activity_double11_guaguaka_tip2",{str}))

        local str = getlocal("activity_double11_shopName_"..shopIdx2)
        local str2 = getlocal("activity_double11_tab1_down_timeStr",{str})
        self.groupStr2:setString(str2)
        self.guaguaLab_down1:setString(getlocal("activity_double11_guaguaka_tip1",{showTitle}))
        self.guaguaLab_down2:setString(getlocal("activity_double11_guaguaka_tip2",{str}))

        self.upstartLab:setVisible(true)
        self.upGuagua:setVisible(true)
        self.downGuagua:setVisible(true)
        self.countDownTimeDec:setVisible(true)
        self.countDownTimeStr:setVisible(true)
        self.groupStr2:setVisible(true)

        local stEdPanicTimeTb = acDouble11VoApi:getStEdTime()
        local zeroTime=G_getWeeTs(base.serverTime)
        local hour=math.floor((base.serverTime - zeroTime)/3600)

        if hour <stEdPanicTimeTb[1] then
            self.countDownTimeStr:setString(acDouble11VoApi:getScratchBeginOutTime())
        elseif hour >stEdPanicTimeTb[2] then
            self.countDownTimeStr:setString(acDouble11VoApi:getScratchEndOutTime())
        end

        --不在活动时间内，显示当前场8点为起点的刮奖时段
        self:updataGuaGuaState(8)
    end 
end

function acDouble11Tab1:updataGuaGuaState(curTimeHour)
    --更新刮奖状态
    local curScra = acDouble11VoApi:isGuaGua(curTimeHour)
    local nearScratchGoldTb = acDouble11VoApi:getNearScratchGold()
    -- print(curTimeHour)
    -- print(curScra)
    -- G_dayin(nearScratchGoldTb)
    if curScra then
        local time1 = nearScratchGoldTb["t"..curTimeHour]
        local time2 = nearScratchGoldTb["t"..(curTimeHour+1)]
        if nearScratchGoldTb and SizeOfTable(nearScratchGoldTb)>0 and time1 and time1 >0 then
            self.countDownNum:setString(getlocal("activity_double11_scratchGoldStr",{time1}))
            self.countDownNum:setVisible(true)
            self.upGuaBtn:setVisible(false)
        else
            self.upGuaBtn:setVisible(true)
            self.countDownNum:setVisible(false)
        end
        if nearScratchGoldTb and SizeOfTable(nearScratchGoldTb)>0 and time2 and time2 >0 then
            self.countDownNum2:setString(getlocal("activity_double11_scratchGoldStr",{time2}))
            self.countDownNum2:setVisible(true)
            self.downGuaBtn:setVisible(false)
        else
            self.downGuaBtn:setVisible(true)
            self.countDownNum2:setVisible(false)
        end
    else
        self.upGuaBtn:setVisible(true)
        self.countDownNum:setVisible(false)
        self.downGuaBtn:setVisible(true)
        self.countDownNum2:setVisible(false)
    end
end

function acDouble11Tab1:openInfo()
  local td=smallDialog:new()
  local openTimeTb=acDouble11VoApi:getStEdTime( )
  local tabTitle_1 = "activity_double11_tab1_v"..self.version
  local tabTitle_2 = "activity_double11_tab2_v"..self.version
  local tabStr = nil 
        tabStr ={"\n",getlocal("activity_double11_tip6",{getlocal(tabTitle_2)}),"\n",getlocal("activity_double11_tip5",{getlocal(tabTitle_1)}),"\n",getlocal("activity_double11_tip4"),"\n",getlocal("activity_double11_tip3",{getlocal(tabTitle_1)}),"\n",getlocal("activity_double11_tip2",{openTimeTb[1],openTimeTb[2],getlocal(tabTitle_1)}),"\n",getlocal("activity_double11_tip1",{getlocal(tabTitle_1)}),"\n"}
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acDouble11Tab1:getScratchGold(nexthang)
    local scratchTb = acDouble11VoApi:getScratchTb( )--action  =hang刮刮乐 shop=1  是第几个抢购的刮刮乐

    local shopNum = 1
    local inTime,curTime = acDouble11VoApi:isInTime()
    if inTime==false then
        -- print("不在活动时间")
        if nexthang==0 then
            -- print("刮第1场")
            shopNum=1
        elseif nexthang==1 then
            -- print("刮第2场")
            shopNum=2
        end
    else
        -- print("在活动时间")
        local otherData,shopNum1 = acDouble11VoApi:returWhiPanicShop(true)
        local otherData,shopNum2 = acDouble11VoApi:returWhiPanicShop(true)
        local otherData,shopNum3 = acDouble11VoApi:returWhiPanicShop(false)
        local isInTime,curTimeHour,curTimeMin = acDouble11VoApi:isInTime( )
        if tonumber(curTimeMin)<55 then
            -- print("售卖中")
            if nexthang==0 then
                -- print("刮第"..shopNum1.."场")
                shopNum=shopNum1
            elseif nexthang==1 then
                -- print("刮第"..shopNum2.."场")
                shopNum=shopNum2
            end
        else
            -- print("等待下一场")
            if nexthang==0 then
                -- print("刮第"..shopNum2.."场")
                shopNum=shopNum2
            elseif nexthang==1 then
                -- print("刮第"..shopNum3.."场")
                shopNum=shopNum3
            end
        end
    end
    
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.double11 then
                if sData.data.dgems then
                    local lastGold = sData.data.dgems
                    acDouble11VoApi:setLastScratchGold(lastGold)
                    local num = tonumber(sData.data.dgems)
                    if num >0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_scratchGoldTip1",{num,getlocal("activity_double11_shopName_"..shopNum)}),30)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_scratchGoldTip2"),30)
                    end
                end
                if sData.data.double11.dgem then
                    acDouble11VoApi:setNearScratchGold(sData.data.double11.dgem )--最近一次挂奖钱数
                end 
                 if sData.data.double11.gg then
                    acDouble11VoApi:setScratchTimeTb(sData.data.double11.gg )--挂奖所有小时时间
                end 
                if sData.data.double11.dg then
                    acDouble11VoApi:setScratchTb(sData.data.double11.dg)--更新刮刮奖 奖池的金币数量
                end
            end
        end
    end
    socketHelper:double11PanicBuying(getRawardCallback,"hang", shopNum, nil,nil,nexthang)
end

function acDouble11Tab1:hideAlls()
    self.tv:setVisible(false)
    self.upstartLab:setVisible(false)
    self.countDownTimeDec:setVisible(false)
    self.countDownTimeStr:setVisible(false)
    self.countDownTimeStr2:setVisible(false)
    self.countDownTimeDec2:setVisible(false)
    self.upGuagua:setVisible(false)
    self.downGuagua:setVisible(false)
    self.overLab:setVisible(false)
    self.upOverLab:setVisible(false)
    self.groupStr2:setVisible(false)
    self.overLab2:setVisible(false)
end

function acDouble11Tab1:dispose()
    self.layerNum=nil
    self.bgLayer=nil
    self.tv =nil
    
    self.countDownTimeDec=nil
    self.countDownTimeStr=nil
    self.countDownTimeStr2=nil
    self.countDownTimeDec2=nil
    self.countDownNum=nil
    self.countDownNum2=nil
    
    self.countPosHeight =nil
    self.upstartLab=nil
    self.groupStr=nil
    self.groupStr2=nil
    self.isHasBuy=nil
    self.isbeginS=nil
    self.td =nil
    self.version =nil
end
