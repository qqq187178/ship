acDouble112019Tab1 ={}
function acDouble112019Tab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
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
    self.version =1

    return nc;

end

function acDouble112019Tab1:init(layerNum)
    local vo=acDouble112019VoApi:getAcVo()
    self.version =acDouble112019VoApi:getVersion()
    if self.version and self.version~=1 then
        self.version=2
    end
    if vo.appear and vo.appear == 2 or vo.version and vo.version == 8 then
        self.version = 3
    end
    if vo.appear and vo.appear == 3 then
        self.version = 3
    end
    if vo and (vo.version == 12 or vo.version == 13) then
        self.version=2
    end
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self:initTableView()
    local botDeco = G_addSp_noPlist(self.bgLayer, "public/acHygd/ac_hygd_newBkg.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0),childNum=0})
    if vo and vo.appear == 3 then
        botDeco:setOpacity(0)
    end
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
    if vo and vo.appear == 3 and acDouble112019VoApi:canPlay() == false then -- 活动领奖期的处理
        local bgH = G_SH-145
        local maskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,bgH), {anchorCcp=ccp(0.5, 0), childNum=100, opacity=255, touchNum=11, layerNum=self.layerNum})
        G_addLb(maskBg, getCenterPoint(maskBg), getlocal("acOver"), G_getLS(30, 24), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,180,0)})
    end

    return self.bgLayer
end

function acDouble112019Tab1:socketFirst( )
    if acDouble112019VoApi:isInTime( ) then
        local otherData,shop = acDouble112019VoApi:returWhiPanicShop( ) --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.double112019 then
                    acDouble112019VoApi:updateData(sData.data.double112019)
                end
                if self.tv then
                    self.tv:reloadData()
                end
            end
        end
        -- socketHelper:double112019PanicBuying( getRawardCallback,"getshop",shop)
        socketHelper:double112019Refresh(getRawardCallback,1,shop)
    end
end

function acDouble112019Tab1:initTableView( )
    -- self:socketFirst()

    self:initUpPanel()
    self:initDownPanel()
    self:tick()
end

function acDouble112019Tab1:initUpPanel()
    local fsize = G_getLS(35,20)
    local fontSize = G_getLS(24,20)
    local acVo = acDouble112019VoApi:getAcVo()
    
    --活动时间
    local backSprie
    if acDouble112019VoApi:isVer2021() == true then
        backSprie = G_addSp_noPlist(self.bgLayer, "public/acDouble112021/ac_double112021_banner1.jpg", ccp(G_SW/2, G_VisibleSizeHeight-80), {anchorCcp=ccp(0.5,1)})
    elseif acVo and acVo.appear == 3 then
        backSprie = G_addSp_noPlist(self.bgLayer, "public/acDouble112022/acDouble112022_mainBg.jpg", ccp(G_SW/2, G_VisibleSizeHeight-80), {anchorCcp=ccp(0.5,1), childNum=0})
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("common_infoBg1.png",CCRect(46, 39, 1, 1),function()end)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 80))
        backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
        self.bgLayer:addChild(backSprie)
    end
    
    local rTime = acDouble112019VoApi:getRewardTimeDuring()
    
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0.5,0))
    acLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,backSprie:getPositionY()-backSprie:getContentSize().height*0.5+5))
    self.bgLayer:addChild(acLabel,2)

    local messageLabel=GetTTFLabel(activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-rTime*86400),fontSize)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()-10))
    self.bgLayer:addChild(messageLabel)
    

    local function touch33(...)
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,backSprie:getPositionY()-backSprie:getContentSize().height*0.5))
    self.bgLayer:addChild(menuDesc,55)
    if acDouble112019VoApi:isVer2021() == true then
        acLabel:setPosition(ccp(9999,9999))
        menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,G_SH-180))
        messageLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,G_SH-160))
        G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5-40,G_SH-200), getlocal("ac_d11_banner_desc1"), G_getLS(25,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254,246,206)})
        G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_SH-220), "ac_double112021_textX.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5+40,G_SH-240), getlocal("ac_d11_banner_desc2"), G_getLS(25,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254,246,206)})

        local function openDialog()
            local function cb()
                self:updateUI()
            end
            local td = acDouble112021BoxSDialog:new(cb)
            local params = {layerNum = self.layerNum+3, titleStr = getlocal("ac_double112021_sd_title"), width = 620, height = 750}
            td:init(params)
        end
        local numbg = G_addSp(backSprie, ccp(G_SW-100,30), "ac_double112021_Tab1_numBg.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum+1,callFun=openDialog})
        G_addBtn(numbg, self.layerNum+1, ccp(G_getW(numbg),G_getH(numbg)/2), nil, "ac_double112021_Tab1_plus.png", "ac_double112021_Tab1_plus.png", openDialog, {anchorCcp=ccp(0,0.5)})
        local tempItem = {double112019={{p0=1,index=1},{p1=1,index=2},{p2=1,index=3},{p3=1,index=4},{p4=1,index=5},{p5=1,index=6},{p6=1,index=7},{p7=1,index=8},{p8=1,index=9},{p9=1,index=10},{p10=1,index=11}}}
        local showItem = FormatItem(tempItem,nil,true)[1]
        showItem.num = acDouble112019VoApi:getG0Num()
        G_addItem(numbg, self.layerNum+1, ccp(15,G_getH(numbg)/2), 80, showItem, {isNoBg=true,anchorCcp=ccp(1,0.5)})
        -- G_addSp(numbg, ccp(12,G_getH(numbg)/2), "ac_double112021_p0.png", {anchorCcp=ccp(1,0.5),scale=0.4})
        self.g0Lb = G_addLb(numbg, getCenterPoint(numbg), FormatNumber(acDouble112019VoApi:getG0Num()), 18, {anchorCcp=ccp(0.5,0.5)})
    elseif acVo and acVo.appear == 3 then
        acLabel:setString(getlocal("activity_timeLabel").." "..activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-rTime*86400))
        acLabel:setAnchorPoint(ccp(0.5, 0.5))
        acLabel:setFontSize(G_getLS(20, 18))
        acLabel:setPosition(ccp(G_SW/2, G_SH-168))
        messageLabel:setString("")
        menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,G_SH-168))
    end

    local upStartY = backSprie:getPositionY()-backSprie:getContentSize().height-5
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvH=350
    local tvY = 315
    if G_isIphone5() == true then
        tvH = 500
    elseif G_isIphoneX() == true then
        tvH = 550
    end
    if acDouble112019VoApi:isVer2021() == true then
        tvH = tvH - 30
    elseif acVo and acVo.appear == 3 then
        upStartY = backSprie:getPositionY() - 130
        tvH = G_SH - 248 - tvY
    end

    local function nilFun()
    end
    local upBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),nilFun);
    upBg:setAnchorPoint(ccp(0,1))
    upBg:setPosition(ccp(20,upStartY))
    self.bgLayer:addChild(upBg)
    if acDouble112019VoApi:isVer2021() == true or (acVo and acVo.appear == 3) then
        upBg:setOpacity(0)
    end

    local picName = "common_bgTitle.png"
    if acDouble112019VoApi:isVer2021() == true or (acVo and acVo.appear == 3) then
        picName = "ac_double112021_titleBg.png"
    end
    local groupSelf = CCSprite:createWithSpriteFrameName(picName)--common_bgTitle
    groupSelf:setAnchorPoint(ccp(0.5,1))
    groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5,upStartY))
    groupSelf:setScaleX((G_VisibleSizeWidth-40)/groupSelf:getContentSize().width)
    self.bgLayer:addChild(groupSelf, 1)

    upBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,tvH+groupSelf:getContentSize().height+13))
    if acVo and acVo.appear == 3 then
        upBg:setPosition(ccp(0,upStartY))
        upBg:setContentSize(CCSizeMake(G_SW, tvH+groupSelf:getContentSize().height+13))
    end
    fontSize = G_getLS(25,18)
    self.groupStr = GetTTFLabel("",fontSize)
    self.groupStr:setAnchorPoint(ccp(0.5,0.5))
    self.groupStr:setPosition(ccp(G_VisibleSizeWidth*0.5,groupSelf:getPositionY()-groupSelf:getContentSize().height*0.5))
    self.groupStr:setColor(G_ColorBlue)
    self.bgLayer:addChild(self.groupStr, 2)

    local tvSize = CCSizeMake(G_VisibleSizeWidth-80,tvH)
    if acDouble112019VoApi:isVer2021() == true then
        tvSize = CCSizeMake(G_VisibleSizeWidth-5,tvH)
    elseif acVo and acVo.appear == 3 then
        tvSize = CCSizeMake(G_VisibleSizeWidth,tvH)
        self.groupStr:setColor(G_ColorWhite)
    end
    self.tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    if acDouble112019VoApi:isVer2021() == true then
        self.tv:setPosition(ccp(5/2,upStartY-upBg:getContentSize().height+10))
    elseif acVo and acVo.appear == 3 then
        self.tv:setPosition(ccp(0, tvY))
    else
        self.tv:setPosition(ccp(40,upStartY-upBg:getContentSize().height+10))
    end
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    if self.tv and self.topforbidSp then
        local tvX,tvY=self.tv:getPosition()
        topY=tvY+self.tv:getViewSize().height
        topHeight=G_VisibleSizeHeight-topY
        self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
        self.topforbidSp:setPosition(0,topY)
        self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tv:getPositionY()))
    end

    local shipeiH = G_is5x(30, 10)

    --下一场即将开始
    local upBgW = upBg:getContentSize().width
    local min,sec = acDouble112019VoApi:getCountdown( )
    self.countDownTimeStr = GetTTFLabel(getlocal("activity_double112019_countdown",{min,sec}),fsize)
    self.countDownTimeStr:setAnchorPoint(ccp(0.5,0))
    self.countDownTimeStr:setPosition(ccp(upBgW*0.5,20))
    self.countDownTimeStr:setColor(G_ColorYellow)
    upBg:addChild(self.countDownTimeStr,shipeiH)

    self.countDownTimeDec = GetTTFLabel(getlocal("activity_double112019_countdownStr"),fsize)
    self.countDownTimeDec:setAnchorPoint(ccp(0.5,0))
    self.countDownTimeDec:setPosition(ccp(upBgW*0.5,self.countDownTimeStr:getPositionY()+self.countDownTimeStr:getContentSize().height+20))
    self.countDownTimeDec:setColor(G_ColorYellow)
    upBg:addChild(self.countDownTimeDec,10)
    
    self.upGuagua,self.upGuaBtn,self.guaguaLab_up1,self.guaguaLab_up2 = self:getGuaGuaka(0)
    upBg:addChild(self.upGuagua)
    -- self.upGuagua:setPosition(ccp(upBgW*0.5,self.countDownTimeDec:getPositionY()+self.countDownTimeDec:getContentSize().height+20+shipeiH+self.upGuagua:getContentSize().height*0.5))
    self.upGuagua:setPosition(ccp(upBgW*0.5,self.countDownTimeDec:getPositionY()+self.countDownTimeDec:getContentSize().height+20+shipeiH))

    self.countDownNum = GetTTFLabelWrap("",fontSize,CCSizeMake(220,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.countDownNum:setAnchorPoint(ccp(0.5,0.5))
    self.countDownNum:setPosition(ccp(41+114.5,37))
    self.countDownNum:setColor(G_ColorYellow)
    self.upGuagua:addChild(self.countDownNum)

    local shipeiH2 = 90
    -- if G_isIphone5()==false and G_isIphoneX() == false then
    --     shipeiH2 = 10
    -- end
    --"{1}马上开启...."
    self.upstartLab=GetTTFLabel("",G_getLS(30,25))
    self.upstartLab:setAnchorPoint(ccp(0.5,0.5))
    self.upstartLab:setPosition(ccp(upBgW*0.5,self.upGuagua:getPositionY()+self.upGuagua:getContentSize().height*0.5+shipeiH2+shipeiH))
    -- self.upstartLab:setColor(G_ColorRed)
    upBg:addChild(self.upstartLab, 2)

    --"{1}活动即将结束"
    local showTitle = acDouble112019VoApi:getAcTitle()
    self.upOverLab=GetTTFLabel(getlocal("activity_double112019_buyEnd",{showTitle}),G_getLS(35,22))
    self.upOverLab:setAnchorPoint(ccp(0.5,0.5))
    self.upOverLab:setPosition(ccp(upBgW*0.5,self.upGuagua:getPositionY()+self.upGuagua:getContentSize().height*0.5+30+shipeiH))
    self.upOverLab:setColor(G_ColorRed)
    upBg:addChild(self.upOverLab)

    if acVo and acVo.appear == 3 then
        self.upGuagua:setPosition(ccp(G_SW-G_getW(self.upGuagua)/2, G_getH(upBg)-465))
        self.guaguaLab_up1:setFontSize(G_getLS(30, 24))
        self.guaguaLab_up2:setFontSize(G_getLS(26, 20))

        self.topDescBg = G_addScale9Sp(upBg, ccp(upBgW/2, G_getH(upBg)-85), "ac_double112022_topDescBg.png", CCRect(35,35,1,1), CCSizeMake(G_SW,69), {anchorCcp=ccp(0.5, 0.5), chilNum=1, opacity=255})
        self.upstartLab:setPosition(ccp(upBgW*0.5, G_getH(upBg)-70))
        self.upstartLab:setFontSize(G_getLS(24, 20))
        self.countDownTimeStr:setString(getlocal("activity_double112019_countdownStr").." "..getlocal("activity_double112019_countdown",{min,sec}))
        self.countDownTimeDec:setString("")
        self.countDownTimeStr:setPosition(ccp(upBgW*0.5,G_getH(upBg)-115))
        self.countDownTimeStr:setFontSize(G_getLS(26, 22))
        self.countDownTimeStr:setColor(G_ColorWhite)
    end

end

function acDouble112019Tab1:initDownPanel()

    local fsize = G_getLS(35,20)
    local fontSize = G_getLS(25,18)
    local vo=acDouble112019VoApi:getAcVo()
    
    local function nilFun()
    end

    self.countDownTimeDec2 = GetTTFLabel(getlocal("activity_double112019_closeTime"),fontSize)
    self.countDownTimeDec2:setAnchorPoint(ccp(0,1))
    self.countDownTimeDec2:setColor(G_ownedColor)
    self.bgLayer:addChild(self.countDownTimeDec2,10)

    local min,sec = acDouble112019VoApi:getCountdown( )
    self.countDownTimeStr2 = GetTTFLabel(getlocal("activity_double112019_countdown",{min-5,sec}),fontSize)
    self.countDownTimeStr2:setAnchorPoint(ccp(0,1))
    self.countDownTimeStr2:setColor(G_ownedColor)
    self.bgLayer:addChild(self.countDownTimeStr2,10) 
    if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
        self.countDownTimeDec2:setPosition(ccp(G_VisibleSizeWidth*0.5-(self.countDownTimeDec2:getContentSize().width+self.countDownTimeStr2:getContentSize().width)*0.5,self.tv:getPositionY()-5))
    else
        self.countDownTimeDec2:setPosition(ccp(G_VisibleSizeWidth*0.5-(self.countDownTimeDec2:getContentSize().width+self.countDownTimeStr2:getContentSize().width)*0.5,self.tv:getPositionY()-15))
    end
    self.countDownTimeStr2:setPosition(ccp(self.countDownTimeDec2:getPositionX()+self.countDownTimeDec2:getContentSize().width,self.countDownTimeDec2:getPositionY()))

    self.groupStr2 = GetTTFLabel("",fontSize)
    self.groupStr2:setAnchorPoint(ccp(0.5,1))
    if acDouble112019VoApi:isVer2021() == true then
        self.groupStr2:setPosition(ccp(G_VisibleSizeWidth*0.5,self.countDownTimeDec2:getPositionY()-28))
    else
        self.groupStr2:setPosition(ccp(G_VisibleSizeWidth*0.5,self.countDownTimeDec2:getPositionY()-40))
    end
    self.bgLayer:addChild(self.groupStr2, 2)

    local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),nilFun);
    downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,170))
    downBg:setAnchorPoint(ccp(0,0))
    downBg:setPosition(ccp(20,40))
    self.bgLayer:addChild(downBg,99)
    if acDouble112019VoApi:isVer2021() == true then
        downBg:setOpacity(0)
    elseif vo and vo.appear == 3 then
        downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,310))
        downBg:setPosition(0, 0)
        downBg:setOpacity(0)
    end

    self.downGuagua,self.downGuaBtn,self.guaguaLab_down1,self.guaguaLab_down2 = self:getGuaGuaka(1)
    downBg:addChild(self.downGuagua)
    self.downGuagua:setPosition(ccp(downBg:getContentSize().width*0.5,5))

    local showTitle = acDouble112019VoApi:getAcTitle()
    self.overLab = GetTTFLabel(getlocal("activity_double112019_buyEnd",{showTitle}),fsize)
    self.overLab:setAnchorPoint(ccp(0.5,0.5))
    self.overLab:setPosition(downBg:getContentSize().width*0.5, downBg:getContentSize().height*0.5)
    downBg:addChild(self.overLab)

    self.overLab2 = GetTTFLabel(getlocal("activity_double112019_tab1_ac_over"),fsize)
    self.overLab2:setAnchorPoint(ccp(0.5,0.5))
    self.overLab2:setPosition(downBg:getContentSize().width*0.5, downBg:getContentSize().height*0.5)
    downBg:addChild(self.overLab2)
    
    --代金券详情
    self.countDownNum2 = GetTTFLabelWrap("",fontSize,CCSizeMake(220,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.countDownNum2:setAnchorPoint(ccp(0.5,0.5))
    self.countDownNum2:setPosition(ccp(41+114.5,37))
    self.countDownNum2:setColor(G_ColorYellow)
    if acDouble112019VoApi:isVer2021() == true then
        self.countDownNum2:setPosition(ccp(240,67))
        self.countDownNum:setPosition(ccp(240,67))
    elseif vo and vo.appear == 3 then
        self.groupStr2:setPositionY(self.countDownTimeDec2:getPositionY()-40)
        self.countDownNum2:setPosition(ccp(197,76))
        self.countDownNum:setPosition(ccp(197,76))
        self.countDownNum2:setRotation(6.5)
        self.countDownNum:setRotation(6.5)
        self.countDownNum2:setColor(G_PropertyColor29)
        self.countDownNum:setColor(G_PropertyColor29)

        local bkgH = 203
        local bkgScale = bkgH/G_getH(downBg)
        self.downGuagua:setScale(bkgScale)
        self.downGuagua:setPosition(ccp(G_SW - G_getW(self.downGuagua)*bkgScale/2, 20))

        -- local fsize = G_getLS(20,16)
        self.guaguaLab_down1:setScale(1/bkgScale)
        self.guaguaLab_down2:setScale(1/bkgScale)

        G_addSp(downBg, ccp(0, 0), "ac_double112022_role.png", {anchorCcp=ccp(0,0)})
    end
    self.downGuagua:addChild(self.countDownNum2)
end

-- 界面底下刮刮卡的部分
function acDouble112019Tab1:getGuaGuaka(nexthang)
    local vo=acDouble112019VoApi:getAcVo()
    local fsize = G_getLS(20,16)

    local leftCenterX = 41+114.5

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

    local guaPic = "ac_double112019_guaBg.png"
    if acDouble112019VoApi:isVer2021() == true then
        guaPic = "ac_double112021_guaBg.png"
    elseif vo and vo.appear == 3 then
        guaPic = "ac_double112022_card.png"
    end
    local guaguaBkg =CCSprite:createWithSpriteFrameName(guaPic)
    guaguaBkg:setAnchorPoint(ccp(0.5,0))

    local rightLab = GetTTFLabelWrap("",fsize,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rightLab:setAnchorPoint(ccp(0.5,0.5))
    rightLab:setPosition(leftCenterX,75)
    guaguaBkg:addChild(rightLab)

    local temp = getlocal("activity_double112019_guaguaka_tip2")
    if acDouble112019VoApi:isVer2021() == true then
        temp = getlocal("ac_double112021_guaguaka_tip2")
    end
    local leftLab = GetTTFLabelWrap(temp,fsize,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftLab:setAnchorPoint(ccp(0.5,0.5))
    leftLab:setPosition(leftCenterX,99)
    guaguaBkg:addChild(leftLab)
    leftLab:setColor(G_PropertyColor29)
    

    local bkgW = guaguaBkg:getContentSize().width
    local guabkg = CCSprite:createWithSpriteFrameName("double11_bkg_guagua.png");
    guabkg:setScaleX(229/guabkg:getContentSize().width)
    guabkg:setScaleY(32/guabkg:getContentSize().height)
    guabkg:setAnchorPoint(ccp(0,0))
    guabkg:setPosition(ccp(41,21))
    guaguaBkg:addChild(guabkg)

    local btnPic = "double11_bkg_guagua1.png"
    if vo and vo.appear == 3 then
        btnPic = "ac_double112022_cardShadow.png"
    end

    local guaBtn=GetButtonItem(btnPic,btnPic,btnPic,touchCard,11)--------------假数据 用配置里的数据 
    guaBtn:setAnchorPoint(ccp(0.5,0.5))
    guaBtn:setScaleX(229/guaBtn:getContentSize().width)
    guaBtn:setScaleY(32/guaBtn:getContentSize().height)
    local guaMenu=CCMenu:createWithItem(guaBtn)
    guaMenu:setAnchorPoint(ccp(0.5,0.5))
    guaMenu:setPosition(ccp(leftCenterX,21+16))
    guaMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    guaguaBkg:addChild(guaMenu)
    if acDouble112019VoApi:isVer2021() == true then
        rightLab:setPosition(240,130)
        rightLab:setColor(G_PropertyColor29)
        leftLab:setPosition(240,105)
        leftLab:setColor(ccc3(255,255,255))
        guabkg:setOpacity(0)
        guaMenu:setPosition(ccp(240,70))
    elseif vo and vo.appear == 3 then
        guabkg:setOpacity(0)
        guaMenu:setPosition(ccp(193, 77))
        guaBtn:setScaleX(1)
        guaBtn:setScaleY(1)

        rightLab:setPosition(205,200)
        rightLab:setColor(ccc3(243, 209, 92))
        rightLab:setRotation(6.5)
        leftLab:setPosition(180,140)
        leftLab:setColor(ccc3(255,255,255))
        leftLab:setRotation(6.5)
    end

    return guaguaBkg,guaBtn,leftLab,rightLab
end

function acDouble112019Tab1:eventHandler( handler,fn,idx,cel)
    local vo=acDouble112019VoApi:getAcVo()

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local hangNum = acDouble112019VoApi:getShowAllNums()
        self.cellH = 250*hangNum
        if acDouble112019VoApi:isVer2021() == true then
            self.cellH = 190*hangNum
            return CCSizeMake(G_VisibleSizeWidth-5, self.cellH)
        elseif vo and vo.appear == 3 then
            self.cellH = 195*hangNum
            return CCSizeMake(G_VisibleSizeWidth-5, self.cellH)
        end
        return CCSizeMake(G_VisibleSizeWidth-80, self.cellH)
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

function acDouble112019Tab1:pushRes(inBglayer)
    local vo=acDouble112019VoApi:getAcVo()
    local strSize2 = G_getLS(20,18)
    local function showBuy(idx)        
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local isInTime,curTime = acDouble112019VoApi:isInTime( )
            if isInTime == true then
                local panicedTb = acDouble112019VoApi:getPanicedTab( )
                local showShopEnd =panicedTb["t"..curTime]
                if showShopEnd and SizeOfTable(showShopEnd)>0 then
                    for k,v in pairs(showShopEnd) do
                        if v =="i"..idx then
                            do return end
                        end
                    end
                end
                local subGold =nil
                local subGoldTb = acDouble112019VoApi:getScratchTb( )
                if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g0"] then
                    subGold = subGoldTb["g0"]
                end
                local costNum,halfNum,lastNum,rewardData,initRewardTb,rdData = acDouble112019VoApi:getPanicShopTbData(idx)
                local function panicBack( ... )
                    self:panicBack(idx,rewardData,costNum,halfNum,lastNum,curTime,initRewardTb, rdData,subGold)
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SellShowSureDialog"
                self.td=acDouble112019SellShowSureDialog:new()
                
                if acDouble112019VoApi:isVer2021() == true then
                    self.td:init(panicBack,nil,false,costNum,halfNum,true,subGold,sceneGame,rewardData[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
                else
                    self.td:init(panicBack,nil,false,costNum,halfNum,false,nil,sceneGame,rewardData[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
                end
            end
        end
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
        if tag > 100 then
            showBuy(tag - 100)
        end
    end
    local function clickRewardIcon(tag)
        if tag > 100 then
            showBuy(tag - 100)
        end
    end
    local isInTime,curTime = acDouble112019VoApi:isInTime()
    local panicedTb = acDouble112019VoApi:getPanicedTab( )
    local showShopEnd =panicedTb["t"..curTime]
    if isInTime ==false then
        acDouble112019VoApi:setPanicedShopNums(nil)
        acDouble112019VoApi:setPanicedTab(nil )
    end
    local picStr = "Icon_BG.png"
    local picNums = 10
    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"

    local hangNum,resNums = acDouble112019VoApi:getShowAllNums()
    local picShowPos = G_VisibleSizeWidth-80
    local spaceW = picShowPos/3
    local itemH = 250
    local m = 0
    local n = 100
    local iNum = 3
    if acDouble112019VoApi:isVer2021() == true then
        iNum = 4
        spaceW = (G_VisibleSizeWidth-5)/4
        itemH = 190
    elseif vo and vo.appear == 3 then
        iNum = 4
        spaceW = (G_VisibleSizeWidth-5)/4
        itemH = 195
    end
    for i=1,hangNum do
        for j=1,iNum do
            m=m+1
            n =n+1
            if  m <= resNums then
                local needWidth   = spaceW * (j - 0.5)--40+picShowPos*0.09*j+picShowPos*0.25*(j-1)
                local rewardData  = nil
                local strHeightPos=nil
                costNum,halfNum,lastNum,rewardData = acDouble112019VoApi:getPanicShopTbData(m)

                local panicNumsTb = acDouble112019VoApi:getPanicedShopNums( )
                
                --剩余可购买数量
                local lastNum2 = lastNum
                if panicNumsTb and SizeOfTable(panicNumsTb)>0 and panicNumsTb["i"..m] then 
                    -- print("lastNums - panicNumsTb[i..m]",lastNum , panicNumsTb["i"..m])
                    lastNum2 = lastNum - tonumber(panicNumsTb["i"..m])
                    if lastNum2 <0 then
                        lastNum2 =0
                    end
                end
                local picName1 = "vipshop2_cellBg.png"
                local picName2 = "vipshop2_btn2.png"
                local picName3 = "vipshop2_btn2_down.png"
                local picName4 = "common_zhe.png"
                local picW = 90
                if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
                    picName1 = "ac_double112021_shopBg.png"
                    picName2 = "ac_double112021_shopBtn.png"
                    picName3 = "ac_double112021_shopBtn.png"
                    picName4 = "ac_double112021_shopDiscount.png"
                    local discount = (costNum - halfNum)/costNum
                    if discount <= 0.2 then
                        picName4 = "ac_double112021_shopDiscount1.png"
                    elseif discount >= 0.2 and discount <= 0.5 then
                        picName4 = "ac_double112021_shopDiscount2.png"
                    end

                    if vo and vo.appear == 3 then
                        picW = 75
                        picName1 = "ac_double112022_itemBg.png"
                        picName2 = "ac_double112022_shopBtn.png"
                        picName3 = "ac_double112022_shopBtn.png"
                    end
                end
                
                local cellBkg = CCSprite:createWithSpriteFrameName(picName1)
                cellBkg:setAnchorPoint(ccp(0.5, 0.5))
                cellBkg:setPosition(needWidth,self.cellH-itemH*(i-0.5))
                inBglayer:addChild(cellBkg,1)

                local pic
                if rewardData and SizeOfTable(rewardData)>0 then
                    pic = G_getItemIcon(rewardData[1],100,false,self.layerNum,clickRewardIcon,nil,nil,nil,n)
                    pic:setTouchPriority(-(self.layerNum-1)*20-2)
                    picNums =rewardData[1].num
                    picNums =rewardData[1].num
                end
                if pic == nil then
                    pic = CCSprite:createWithSpriteFrameName("Icon_BG.png")
                end

                local picScale = picW/pic:getContentSize().width
                pic:setScale(picScale)
                pic:setAnchorPoint(ccp(0.5,0.5))
                pic:setPosition(ccp(needWidth,cellBkg:getPositionY()+40))
                inBglayer:addChild(pic,1)
                pic:setScale(85/pic:getContentSize().width)

                strHeightPos = cellBkg:getPositionY()-20 --pic:getPositionY()-pic:getContentSize().height*0.5-5
                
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


                local lastNumsStr = GetTTFLabel(getlocal("ac_qgjz_lb15",{lastNum2,lastNum}),strSize2-2)
                lastNumsStr:setAnchorPoint(ccp(0.5,0))
                lastNumsStr:setPosition(ccp(needWidth,cellBkg:getPositionY()+85))
                inBglayer:addChild(lastNumsStr,1)

                -- 原价
                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setScale(0.8)
                goldIcon:setAnchorPoint(ccp(1,0.5))
                goldIcon:setPosition(ccp(pic:getPositionX()-10,strHeightPos+2))
                inBglayer:addChild(goldIcon,9)
                
                local costStr = GetTTFLabel(costNum,22)
                costStr:setAnchorPoint(ccp(0,0.5))
                costStr:setPosition(ccp(goldIcon:getPositionX()+10,strHeightPos+2))
                inBglayer:addChild(costStr,9)
                costStr:setColor(G_ColorRed)

                local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                rline:setAnchorPoint(ccp(0,0.5))
                rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                rline:setPosition(ccp(costStr:getPositionX(),strHeightPos))
                inBglayer:addChild(rline,10)

                -- 现价
                local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon2:setAnchorPoint(ccp(1,0.5))
                goldIcon2:setPosition(ccp(goldIcon:getPositionX(),strHeightPos-20))
                inBglayer:addChild(goldIcon2,9)

                local costStr2 = GetTTFLabel(halfNum,22)
                costStr2:setAnchorPoint(ccp(0,0.5))
                costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-20))
                inBglayer:addChild(costStr2,9)
                costStr2:setColor(G_ownedColor)
                
                local sellIcon = CCSprite:createWithSpriteFrameName(picName4)
                sellIcon:setPosition(ccp(cellBkg:getPositionX()-48,cellBkg:getPositionY()+86))
                sellIcon:setAnchorPoint(ccp(0.5,0.5))
                inBglayer:addChild(sellIcon,2)

                local saleNum = string.format("%.2f",(costNum - halfNum)/costNum)*100
                local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                saleNumStr:setPosition(ccp(sellIcon:getContentSize().width*0.5-12,sellIcon:getContentSize().height*0.5+14))
                sellIcon:addChild(saleNumStr)
                saleNumStr:setRotation(-45)


                local btnLb = getlocal("buy")
                local canBuy = true
                if showShopEnd and SizeOfTable(showShopEnd)>0 then
                    for k,v in pairs(showShopEnd) do
                        if v =="i"..m then
                            btnLb =  getlocal("hasBuy")
                            canBuy = false
                        end
                    end
                end
                if canBuy == true and lastNum2 == 0 then
                    canBuy = false
                    btnLb = getlocal("ac_zlhk_sellOut")
                end
                if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
                    btnLb = nil
                end

                local sellBtn=GetButtonItem(picName2,picName3,picName3,touch,n,btnLb,strSize2)
                sellBtn:setEnabled(canBuy)
                local sellMenu=CCMenu:createWithItem(sellBtn)
                sellMenu:setAnchorPoint(ccp(0.5,0))
                sellMenu:setPosition(ccp(needWidth,cellBkg:getPositionY()-itemH*0.5+36))
                sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                inBglayer:addChild(sellMenu,2)

                if acDouble112019VoApi:isVer2021() == true or (vo and vo.appear == 3) then
                    picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-80))
                    strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-80))
                    costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-63))
                    costStr2:setColor(ccc3(255,255,255))
                    goldIcon2:setPosition(ccp(goldIcon:getPositionX(),strHeightPos-63))
                    rline:setPosition(ccp(costStr:getPositionX(),strHeightPos-40999))
                    costStr:setPosition(ccp(goldIcon:getPositionX()+10,strHeightPos-38999))
                    goldIcon:setPosition(ccp(pic:getPositionX()-10,strHeightPos-38999))
                    lastNumsStr:setPosition(ccp(pic:getPositionX(),cellBkg:getPositionY()-65))
                    pic:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()+0))
                    sellIcon:setPosition(ccp(cellBkg:getPositionX()-35,cellBkg:getPositionY()+70))
                    saleNumStr:setRotation(0)
                    saleNumStr:setScale(0.8)
                    saleNumStr:setPosition(ccp(sellIcon:getContentSize().width*0.5-12,sellIcon:getContentSize().height*0.5))
                    sellMenu:setPosition(ccp(needWidth,cellBkg:getPositionY()-itemH*0.5+10))
                    
                    if vo and vo.appear == 3 then
                        sellMenu:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()-70))
                        sellIcon:setPosition(ccp(cellBkg:getPositionX()-G_getW(cellBkg)/2+G_getW(sellIcon)/2,cellBkg:getPositionY()+G_getH(cellBkg)/2-G_getH(sellIcon)/2))
                        pic:setPosition(ccp(cellBkg:getPositionX(),cellBkg:getPositionY()+G_getH(cellBkg)/2-40-picW/2))
                        picNumsStr:setPosition(ccp(pic:getPositionX()+picW/2-5,pic:getPositionY()-picW/2+5))
                        picNumsStr:setFontSize(18)
                        strBg:setPosition(ccp(picNumsStr:getPositionX(),picNumsStr:getPositionY()))
                        lastNumsStr:setPosition(ccp(pic:getPositionX(),pic:getPositionY()-picW/2-25))
                        local oldPriceY = pic:getPositionY() - picW/2 - 36
                        goldIcon:setAnchorPoint(ccp(0.5, 0.5))
                        goldIcon2:setAnchorPoint(ccp(0.5, 0.5))
                        goldIcon:setScale(0.7)
                        goldIcon:setPosition(ccp(pic:getPositionX()-25,oldPriceY))
                        costStr:setPosition(ccp(goldIcon:getPositionX()+20,oldPriceY))
                        rline:setPosition(ccp(costStr:getPositionX(),oldPriceY))
                        costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-58))
                        goldIcon2:setPosition(ccp(goldIcon:getPositionX(),strHeightPos-58))
                    end

                end
            end
        end
    end
end

function acDouble112019Tab1:panicBack(idx,rewardData,costNum,halfNum,lastNum,upTime,initRewardTb,rdData,subGold)
    local vo=acDouble112019VoApi:getAcVo()
    local halfNumOne=halfNum
    if subGold and subGold >0 and acDouble112019VoApi:isVer2021() == true then
        if halfNum-subGold >= math.floor(halfNum*vo.rate) then
            halfNumOne =halfNum-subGold
        else
            halfNumOne =halfNum -math.floor(halfNum*vo.rate)
        end
    end
    if playerVo.gems<halfNumOne then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem",{getlocal("notEnoughGem")}),30)
        do return end
    end
    local panicNumsTb = acDouble112019VoApi:getPanicedShopNums()
    if panicNumsTb and SizeOfTable(panicNumsTb)>0 and panicNumsTb["i"..idx] and lastNum and panicNumsTb["i"..idx]>=lastNum then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double112019_buyEndNums"),30)
        do return end
    end

    local isInTime,curTime = acDouble112019VoApi:isInTime( )
    if upTime ~=curTime then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double112019_buyEndNums"),30)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        do return end
    end
    local otherData,shop = acDouble112019VoApi:returWhiPanicShop( )      --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.double112019 then
                local gems = playerVoApi:getGems()
                playerVoApi:setGems(gems-halfNumOne)
                acDouble112019VoApi:updateData(sData.data.double112019)
                local qg = acDouble112019VoApi:getPanicedTab()
                if qg then
                    local rewarName = nil
                    for k,v in pairs(qg) do
                        if k == "t"..curTime then
                            for k,v in pairs(rewardData) do
                                rewarName = v.name
                                if v.type == "h" then
                                    heroVoApi:addSoul(v.key, tonumber(v.num))
                                else
                                    G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                end
                            end
                        end
                    end
                    G_showRewardTip(initRewardTb,true)
                    local showTitle = acDouble112019VoApi:getAcTitle()

                    local keyStr="activity_double112019_showAllBody"
                    local msg={isDouble11=true, key=keyStr,param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),showTitle,rdData}}
                    if rewarName ~=nil then
                        chatVoApi:sendSystemMessage(msg)
                    end
                end
                
            end
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            if self.g0Lb then
                self.g0Lb:setString(FormatNumber(acDouble112019VoApi:getG0Num()))
            end
        end
    end
    socketHelper:double112019PanicBuying( getRawardCallback,"grab",shop,'i'..idx,curTime ) --curTime: 用于后端校验当前购买时间是否相等
 end 

function acDouble112019Tab1:tick( )
    local isInTime,curTimeHour,curTimeMin = acDouble112019VoApi:isInTime( )
    local otherData,shopIdx = acDouble112019VoApi:returWhiPanicShop()
    local otherData,shopIdx2 = acDouble112019VoApi:returWhiPanicShop(true)
    local otherData,shopIdx3 = acDouble112019VoApi:returWhiPanicShop(false)
    local vo = acDouble112019VoApi:getAcVo()
    local strKey = "activity_double112019_shopName_"
    if acDouble112019VoApi:getDescVer() == 1 then
        strKey = "activity_double112022_tab2ShopName_"
    elseif acDouble112019VoApi:getDescVer() == 5 then
    elseif acDouble112019VoApi:getDescVer() == 6 then
        strKey = "activity_double112019_shopName_6_"
    end
    -- if vo.version >= 4 then
    --     strKey = "activity_double112019_shopName_new_"
    --     if vo.version == 12 or vo.version == 13 then
    --         strKey = "activity_double112019_shopName2023_"
    --     end
    -- end
    -- if acDouble112019VoApi:isVer2021() == true then
    --     strKey = "activity_double112021_shopName_"
    -- end
    -- if vo and vo.appear == 3 then
    --     strKey = "activity_double112022_tab2ShopName_"
        -- local descVer = acDouble112019VoApi:getDescVer()
        -- if vo.version >= 17 and descVer then
        --     strKey = "activity_double112024_tab2ShopNameV"..descVer.."_"
        -- end
    -- end
    if self.g0Lb then
        self.g0Lb:setString(FormatNumber(acDouble112019VoApi:getG0Num()))
    end
    if isInTime then
        local min,sec =acDouble112019VoApi:getCountdown()
        self.countDownTimeStr:setString(getlocal("activity_double112019_countdown",{min,sec}))
        self.countDownTimeStr2:setString(getlocal("activity_double112019_countdown",{min-5,sec}))

        -- print("~~~~~~~~~curTimeMin: ", curTimeMin)
        if tonumber(curTimeMin)> 54 then
            -- print("下一场将要开始")
            if self.td  then
                self.td:close()
                self.td =nil
            end
            self:hideAlls()
            self:updataGuaGuaState(curTimeHour+1)

            local showTitle = getlocal("activity_double112019_tab2_v"..self.version)
            local str = getlocal(strKey..shopIdx2)
            local str2 = getlocal("activity_double112019_buyBegin2",{str})
            self.upstartLab:setString(str2)
            self.groupStr:setString(str)

            local temp = getlocal("activity_double112019_guaguaka_tip2",{str})
            if acDouble112019VoApi:isVer2021() == true then
                temp = getlocal("ac_double112021_guaguaka_tip2",{str})
            end
            self.guaguaLab_up1:setString(getlocal("activity_double112019_guaguaka_tip1",{showTitle}))
            self.guaguaLab_up2:setString(temp)

            if acDouble112019VoApi:isLastTim() and curTimeHour==acDouble112019VoApi:getStEdTime()[2]-1 then
                -- print("活动即将结束")
                self.overLab:setVisible(true)
                self.upOverLab:setVisible(true)
            else
                -- print("正常循环切换")
                local str = getlocal(strKey..shopIdx3)
                local str2 = getlocal("activity_double112019_tab1_down_timeStr",{str})
                self.groupStr2:setString(str2)
                self.upstartLab:setVisible(true)
                local temp = getlocal("activity_double112019_guaguaka_tip2",{str})
                if acDouble112019VoApi:isVer2021() == true then
                    temp = getlocal("ac_double112021_guaguaka_tip2",{str})
                end
                self.guaguaLab_down1:setString(getlocal("activity_double112019_guaguaka_tip1",{showTitle}))
                self.guaguaLab_down2:setString(temp)
                self.upGuagua:setVisible(true)
                self.downGuagua:setVisible(true)
                self.groupStr2:setVisible(true)
                local endtime = acDouble112019VoApi:getStEdTime()
                -- print("curTimeHour: "..curTimeHour.."    ".."endtime:"..endtime[2])
                if curTimeHour~=acDouble112019VoApi:getStEdTime()[2]-1 then
                    self:updataGuaGuaState(curTimeHour+1)
                    self.countDownTimeDec:setVisible(true)
                    self.countDownTimeStr:setVisible(true)
                    if self.topDescBg then
                        self.topDescBg:setVisible(true)
                    end
                else
                    if min==4 and sec==59 then
                        self:socketFirst()
                    end
                    self:updataGuaGuaState(8)
                end

                if curTimeHour==acDouble112019VoApi:getStEdTime()[2]-2 then
                    self.downGuagua:setVisible(false)
                    self.overLab2:setVisible(true)
                end

                acDouble112019VoApi:setPanicedShopNums(nil)
                self.isbeginSell=true
            end
        else
            -- print("正在售卖")
            self:hideAlls()
            self:updataGuaGuaState(curTimeHour)

            local showTitle = getlocal("activity_double112019_tab2_v"..self.version)
            local str = getlocal(strKey..shopIdx)
            self.groupStr:setString(str)

            local str = getlocal(strKey..shopIdx2)
            local str2 = getlocal("activity_double112019_tab1_down_timeStr",{str})
            self.groupStr2:setString(str2)
            local temp = getlocal("activity_double112019_guaguaka_tip2",{str})
            if acDouble112019VoApi:isVer2021() == true then
                temp = getlocal("ac_double112021_guaguaka_tip2",{str})
            end
            self.guaguaLab_down1:setString(getlocal("activity_double112019_guaguaka_tip1",{showTitle}))
            self.guaguaLab_down2:setString(temp)

            self.tv:setVisible(true)
            self.groupStr:setVisible(true)
            self.groupStr2:setVisible(true)
            self.downGuagua:setVisible(true)
            self.countDownTimeDec2:setVisible(true)
            self.countDownTimeStr2:setVisible(true)

            if self.isbeginSell==true then
                self.isbeginSell=false
                acDouble112019VoApi:setPanicedTab(nil)
                self.tv:reloadData()
            end

            
            if acDouble112019VoApi:isLastTim()==true then
                -- print("没有下一场了")
                self.groupStr2:setVisible(false)
                self.downGuagua:setVisible(false)
                self.overLab:setVisible(true)
            else
                if curTimeHour==acDouble112019VoApi:getStEdTime()[2]-1 then
                    self.downGuagua:setVisible(false)
                    self.overLab2:setVisible(true)
                end
            end
        end
        
    else
        -- print("不在活动时间")
        self:hideAlls()

        local showTitle = getlocal("activity_double112019_tab2_v"..self.version)
        local str = getlocal(strKey..shopIdx)
        local str2 = getlocal("activity_double112019_buyBegin2",{str})
        self.upstartLab:setString(str2)
        self.groupStr:setString(str)
        local temp = getlocal("activity_double112019_guaguaka_tip2",{str})
        if acDouble112019VoApi:isVer2021() == true then
            temp = getlocal("ac_double112021_guaguaka_tip2",{str})
        end
        self.guaguaLab_up1:setString(getlocal("activity_double112019_guaguaka_tip1",{showTitle}))
        self.guaguaLab_up2:setString(temp)

        local str = getlocal(strKey..shopIdx2)
        local str2 = getlocal("activity_double112019_tab1_down_timeStr",{str})
        self.groupStr2:setString(str2)
        local temp = getlocal("activity_double112019_guaguaka_tip2",{str})
        if acDouble112019VoApi:isVer2021() == true then
            temp = getlocal("ac_double112021_guaguaka_tip2",{str})
        end
        self.guaguaLab_down1:setString(getlocal("activity_double112019_guaguaka_tip1",{showTitle}))
        self.guaguaLab_down2:setString(temp)

        self.upstartLab:setVisible(true)
        self.upGuagua:setVisible(true)
        self.downGuagua:setVisible(true)
        self.countDownTimeDec:setVisible(true)
        self.countDownTimeStr:setVisible(true)
        self.groupStr2:setVisible(true)
        if self.topDescBg then
            self.topDescBg:setVisible(true)
        end

        local stEdPanicTimeTb = acDouble112019VoApi:getStEdTime()
        local zeroTime=G_getWeeTs(base.serverTime)
        local hour=math.floor((base.serverTime - zeroTime)/3600)

        if hour <stEdPanicTimeTb[1] then
            self.countDownTimeStr:setString(acDouble112019VoApi:getScratchBeginOutTime())
        elseif hour >stEdPanicTimeTb[2] then
            self.countDownTimeStr:setString(acDouble112019VoApi:getScratchEndOutTime())
        end

        --不在活动时间内，显示当前场8点为起点的刮奖时段
        self:updataGuaGuaState(8)
    end 
end

function acDouble112019Tab1:updateUI()
    local isInTime,curTimeHour,curTimeMin = acDouble112019VoApi:isInTime( )
    if isInTime and self.isbeginSell == false then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            if self.g0Lb then
                self.g0Lb:setString(FormatNumber(acDouble112019VoApi:getG0Num()))
            end
        end
    end
end
function acDouble112019Tab1:updataGuaGuaState(curTimeHour)
    --更新刮奖状态
    local nearScratchGoldTb = acDouble112019VoApi:getNearScratchGold()
    local time1,time2
    if nearScratchGoldTb and SizeOfTable(nearScratchGoldTb)>0 then
        time1 = nearScratchGoldTb["t"..curTimeHour]
        time2 = nearScratchGoldTb["t"..(curTimeHour+1)]
    end

    if time1 and time1 >0 then
        self.countDownNum:setString(getlocal("activity_double112019_scratchGoldStr",{time1}))
        self.countDownNum:setVisible(true)
        self.upGuaBtn:setVisible(false)
    else
        self.upGuaBtn:setVisible(true)
        self.countDownNum:setVisible(false)
    end
    if time2 and time2 >0 then
        self.countDownNum2:setString(getlocal("activity_double112019_scratchGoldStr",{time2}))
        self.countDownNum2:setVisible(true)
        self.downGuaBtn:setVisible(false)
    else
        self.downGuaBtn:setVisible(true)
        self.countDownNum2:setVisible(false)
    end
end

function acDouble112019Tab1:openInfo()
    local td=smallDialog:new()
    local openTimeTb=acDouble112019VoApi:getStEdTime( )
    local vo=acDouble112019VoApi:getAcVo()
    local tabTitle_1 = "activity_double112019_tab1_v"..self.version
    local tabTitle_2 = "activity_double112019_tab2_v"..self.version
    local tabStr = {"\n",getlocal("activity_double112019_tip6",{getlocal(tabTitle_2)}),"\n",getlocal("activity_double112019_tip5",{getlocal(tabTitle_1)}),"\n",getlocal("activity_double112019_tip4"),"\n",getlocal("activity_double112019_tip3",{getlocal(tabTitle_1)}),"\n",getlocal("activity_double112019_tip2",{openTimeTb[1],openTimeTb[2],getlocal(tabTitle_1)}),"\n",getlocal("activity_double112019_tip1",{getlocal(tabTitle_1)}),"\n"}
    if acDouble112019VoApi:isVer2021() == true then
        tabStr = {"\n",getlocal("ac_double112021_tab1_info7",{getlocal(tabTitle_2)}),"\n",getlocal("ac_double112021_tab1_info6",{getlocal(tabTitle_2)}),"\n",getlocal("ac_double112021_tab1_info5",{getlocal(tabTitle_1)}),"\n",getlocal("ac_double112021_tab1_info4"),"\n",getlocal("ac_double112021_tab1_info3",{getlocal(tabTitle_1)}),"\n",getlocal("ac_double112021_tab1_info2",{openTimeTb[1],openTimeTb[2],getlocal(tabTitle_1)}),"\n",getlocal("ac_double112021_tab1_info1",{getlocal(tabTitle_1)}),"\n"}
    elseif vo and vo.appear == 3 then
        tabStr = {"\n",getlocal("ac_double112022_tab1_info6"),"\n",getlocal("ac_double112022_tab1_info5"),"\n",getlocal("ac_double112022_tab1_info4"),"\n",getlocal("ac_double112022_tab1_info3"),"\n",getlocal("ac_double112021_tab1_info2"),"\n",getlocal("ac_double112021_tab1_info1"),"\n"}
    end
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function acDouble112019Tab1:getScratchGold(nexthang)
    local scratchTb = acDouble112019VoApi:getScratchTb( )--action  =hang刮刮乐 shop=1  是第几个抢购的刮刮乐

    local shopNum = 1
    local inTime,curTime = acDouble112019VoApi:isInTime()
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
        local otherData,shopNum1 = acDouble112019VoApi:returWhiPanicShop(true)
        local otherData,shopNum2 = acDouble112019VoApi:returWhiPanicShop(true)
        local otherData,shopNum3 = acDouble112019VoApi:returWhiPanicShop(false)
        local isInTime,curTimeHour,curTimeMin = acDouble112019VoApi:isInTime( )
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
    local vo = acDouble112019VoApi:getAcVo()
    local strKey = "activity_double112019_shopName_"
    if acDouble112019VoApi:getDescVer() == 1 then
        strKey = "activity_double112022_tab2ShopName_"
    elseif acDouble112019VoApi:getDescVer() == 5 then
    elseif acDouble112019VoApi:getDescVer() == 6 then
        strKey = "activity_double112019_shopName_6_"
    end
    -- if vo.version >= 4 then
    --     strKey = "activity_double112019_shopName_new_"
    --     if vo.version == 12 or vo.version == 13 then
    --         strKey = "activity_double112019_shopName2023_"
    --     end
    -- end
    -- if acDouble112019VoApi:isVer2021() == true then
    --     strKey = "activity_double112021_shopName_"
    -- end
    -- if vo and vo.appear == 3 then
    --     strKey = "activity_double112022_tab2ShopName_"
    --     -- local descVer = acDouble112019VoApi:getDescVer()
    --     -- if vo.version >= 17 and descVer then
    --     --     strKey = "activity_double112024_tab2ShopNameV"..descVer.."_"
    --     -- end
    -- end
    
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data then
                if sData.data.double112019 then
                    acDouble112019VoApi:updateData(sData.data.double112019)
                end
                if sData.data.dgems then
                    local num = tonumber(sData.data.dgems)
                    if num then
                        if num >0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double112019_scratchGoldTip1",{num,getlocal(strKey..shopNum)}),30)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double112019_scratchGoldTip2"),30)
                        end
                    end
                end
            end
        end
    end
    socketHelper:double112019PanicBuying(getRawardCallback,"hang", shopNum, nil,nil,nexthang)
end

function acDouble112019Tab1:hideAlls()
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
    if self.topDescBg then
        self.topDescBg:setVisible(false)
    end
end

function acDouble112019Tab1:dispose()
    self.layerNum=nil
    self.bgLayer=nil
    self.tv =nil
    
    self.countDownTimeDec=nil
    self.countDownTimeStr=nil
    self.countDownTimeStr2=nil
    self.countDownTimeDec2=nil
    self.countDownNum=nil
    self.countDownNum2=nil
    
    self.upstartLab=nil
    self.groupStr=nil
    self.groupStr2=nil
    self.td =nil
    self.version =nil
end
