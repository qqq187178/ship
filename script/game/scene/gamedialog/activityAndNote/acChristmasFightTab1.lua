acChristmasFightTab1={}

function acChristmasFightTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.cPointLb=nil
    self.lotteryBtn=nil
    self.tenLotteryBtn=nil
    self.status=0
    self.iconTab={}
    self.maskSp=nil
    self.showIndex1=1
    self.showIndex2=1001
    self.showTab={}
    self.snowStatus=0
    self.barNum=0
    self.expireTime=0
    self.queIconTab={}
    self.quePointTab={}
    self.bottomY = 100
    self.iconScaleTab={}

    return nc
end

function acChristmasFightTab1:init(layerNum,selectedTabIndex,parentDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.selectedTabIndex=selectedTabIndex
    self.parentDialog=parentDialog
    -- self.tvWidth=G_VisibleSizeWidth - 40
    -- local acVo=acChristmasFightVoApi:getAcVo()
    -- if acVo and acVo.cost then
        self:initLayer()
        self:initHeader()
        self:initContent()

        self:tick()
        self:refresh()
    -- end
    return self.bgLayer
end

function acChristmasFightTab1:initLayer()
    local status,point,time=acChristmasFightVoApi:getSnowmanData()
    self.snowStatus=status
    self.barNum=point
    self.expireTime=base.serverTime+60

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    local spBg=CCSprite:create("public/acChirstmas/acChristmas_bkg.jpg")
    spBg:setAnchorPoint(ccp(0,1))
    spBg:setPosition(ccp(20,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(spBg)
    spBg:setScaleX((G_VisibleSizeWidth-40)/spBg:getContentSize().width)
    scaleY=(G_VisibleSizeHeight-190)/spBg:getContentSize().height
    spBg:setScaleY(scaleY)

    local spBg2=CCSprite:createWithSpriteFrameName("acChristmasFigth_topBkg.png")
    spBg2:setAnchorPoint(ccp(1,1))
    spBg2:setPosition(ccp(20,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(spBg2)
    spBg2:setScaleX(-1)

    local spBg3=CCSprite:createWithSpriteFrameName("acChristmasFigth_topBkg.png")
    spBg3:setAnchorPoint(ccp(1,1))
    spBg3:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(spBg3)

    local bgStr
    if status==1 then
        bgStr="public/acChirstmas/acChristmas_demonBg.png"
    else
        bgStr="public/acChirstmas/acChristmas_angelBg.png"
    end
    self.acBg=CCSprite:create(bgStr)
    self.acBg:setAnchorPoint(ccp(0.5,0))
    self.acBg:setPosition(ccp(G_VisibleSizeWidth*0.5-10,self.bottomY))
    self.bgLayer:addChild(self.acBg)
    self.status=status

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local infoBkg=CCSprite:createWithSpriteFrameName("acChristmasFigth_black_bkg.png")
    infoBkg:setAnchorPoint(ccp(0.5,1))
    infoBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170))
    infoBkg:setScaleY(1.2)
    self.bgLayer:addChild(infoBkg)

    local acVo=acChristmasFightVoApi:getAcVo()
    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local param={FormatNumber(acVo.addRes),1,FormatNumber(acVo.addBp),1}
        local strTab={" ",getlocal("activity_christmasfight_tip1",param)," "}
        smallDialog:showTableViewSure("TankInforPanel.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("shuoming"),getlocal("activity_christmasfight_tip1",param),true,self.layerNum+1,nil,nil,25)
    end
    local w = nil
    local h = G_VisibleSizeHeight - 170
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(G_VisibleSizeWidth/2, h))
    acLabel:setColor(G_ColorGreen)
    self.bgLayer:addChild(acLabel,1)

    w = G_VisibleSizeWidth - 60
    h = h - 30
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(w, h))
    self.bgLayer:addChild(menuDesc,2)

    h = h - 20
    local timeStr=acChristmasFightVoApi:getTimeStr()
    local timeLabel=GetTTFLabel(timeStr,28)
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_VisibleSizeWidth/2+20, h))
    self.bgLayer:addChild(timeLabel,3)
end

function acChristmasFightTab1:initHeader()
    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(20, 20, 10, 10)
    local function onClick(hd,fn,idx)
    end
    local heady=self.bgLayer:getContentSize().height-250
    local headSp =LuaCCScale9Sprite:createWithSpriteFrameName("acChristmasFigth_bkg1.png",capInSet,onClick)
    headSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 230))
    headSp:ignoreAnchorPointForPosition(false)
    headSp:setAnchorPoint(ccp(0.5,1))
    headSp:setIsSallow(false)
    headSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,heady))
    self.bgLayer:addChild(headSp,1)

    local acVo=acChristmasFightVoApi:getAcVo()
    local bgWidth=headSp:getContentSize().width
    local bgHeight=headSp:getContentSize().height

    self.cPointLb=GetTTFLabel(getlocal("allianceShop_myDonate")..acVo.cPoint,25)
    self.cPointLb:setAnchorPoint(ccp(0.5,1))
    self.cPointLb:setPosition(ccp(bgWidth*0.5,bgHeight-10))
    self.cPointLb:setColor(G_ColorYellowPro)
    headSp:addChild(self.cPointLb,1)

    local pIcon=CCSprite:createWithSpriteFrameName("acChristmasFigth_icon1.png")
    pIcon:setAnchorPoint(ccp(0,1))
    pIcon:setPosition(ccp(self.cPointLb:getPositionX()+self.cPointLb:getContentSize().width*0.5+5,bgHeight-10))
    headSp:addChild(pIcon,1)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 20
    end
    local descLb=GetTTFLabelWrap(getlocal("activity_christmasfight_desc"),fontSize,CCSizeMake(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- local descLb=GetTTFLabelWrap(str,25,CCSizeMake(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(bgWidth/2,bgHeight-60))
    headSp:addChild(descLb,1)
    -- descLb:setColor(G_ColorYellowPro)
    
    
    local iconSize=100
    if acVo and acVo.pointRewardCfg then
        local len=SizeOfTable(acVo.pointRewardCfg)
        local spaceW=(G_VisibleSizeWidth-40)/len
        for i=1,len do
        if acVo.pointRewardCfg[i] then
            local cfg=acVo.pointRewardCfg[i]
            if cfg.p and cfg.reward and SizeOfTable(cfg.reward)>0 then
                local point=cfg.p or 0
                local rewardTb=FormatItem(cfg.reward,nil,true)
                local px,py=65+spaceW*(i-1),bgHeight/2-15
                if rewardTb and rewardTb[1] then
                    local item=rewardTb[1]
                    local function onClick()
                        local statusTab=acChristmasFightVoApi:getCRewardStatus()
                        local cStatus1=statusTab[i]
                        if cStatus1==1 then
                            local function callback(sData)
                                self:tick()
                                self:refresh()
                                if sData and sData.data and sData.data.reward then
                                    local award=FormatItem(sData.data.reward) or {}
                                    G_showRewardTip(award, true)
                                end
                            end
                            acChristmasFightVoApi:updateActiveData("devote",i,callback)
                            return false
                        else
                            return true
                        end
                    end
                    local icon,iconScale=G_getItemIcon(item,iconSize,true,self.layerNum,onClick)
                    icon:setPosition(ccp(px,py))
                    icon:setTouchPriority(-(self.layerNum-1)*20-4)
                    headSp:addChild(icon,1)
                    self.iconScaleTab[i]=iconScale
                    local statusTab=acChristmasFightVoApi:getCRewardStatus()
                    local cStatus=statusTab[i]
                    -- print("cStatus",cStatus)
                    if cStatus==2 then
                        local function touchLuaSpr()
                        end
                        local iconScale=1
                        if self.iconScaleTab[i] then
                            iconScale = 1/self.iconScaleTab[i]
                        end
                        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
                        maskSp:setTouchPriority(-(self.layerNum-1)*20-1)
                        local rect=CCSizeMake(iconSize*iconScale,iconSize*iconScale)
                        maskSp:setContentSize(rect)
                        maskSp:setOpacity(180)
                        maskSp:setPosition(getCenterPoint(icon))
                        maskSp:setTag(101)
                        icon:addChild(maskSp)
                        hadRewardLb= GetTTFLabelWrap(getlocal("activity_hadReward"),30,CCSizeMake(iconSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        hadRewardLb:setPosition(getCenterPoint(maskSp))
                        maskSp:addChild(hadRewardLb)
                        hadRewardLb:setColor(G_ColorYellow)
                    elseif cStatus==1 then
                        local iconScale=1.4
                        if self.iconScaleTab[i] then
                            iconScale = 1.4/self.iconScaleTab[i]
                        end
                        G_addRectFlicker(icon,iconScale,iconScale)
                    end
                    self.iconTab[i]=icon
                end
                local pointLb=GetTTFLabel(point,25)
                pointLb:setPosition(ccp(px-15,30))
                headSp:addChild(pointLb,1)
                -- local pIcon=CCSprite:createWithSpriteFrameName("contribution.png")
                local pIcon=CCSprite:createWithSpriteFrameName("acChristmasFigth_icon1.png")
                pIcon:setPosition(ccp(px+25,30))
                headSp:addChild(pIcon,1)
                -- pIcon:setScale(0.5)
            end
        end
    end
    end

    local capInSet = CCRect(20, 20, 10, 10)
    local function onClick(hd,fn,idx)
    end
    local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("acChristmasFigth_bkg1.png",capInSet,onClick)
    lbBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 100))
    lbBg:setAnchorPoint(ccp(0,0.5))
    lbBg:setPosition(ccp(35,G_VisibleSizeHeight-540))
    self.bgLayer:addChild(lbBg,1)

    local acVo=acChristmasFightVoApi:getAcVo()
    local status,point,time=acChristmasFightVoApi:getSnowmanData()
    local lbWidth=G_VisibleSizeWidth-80

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 20
    end
    local lbTb={
        {getlocal("activity_christmasfight_add_desc1",{(acVo.bpIncrease*100)}),fontSize,ccp(0,0.5),ccp(60,G_VisibleSizeHeight-525),self.bgLayer,1,G_ColorWhite,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
        {getlocal("activity_christmasfight_add_desc2",{(acVo.resIncrease*100)}),fontSize,ccp(0,0.5),ccp(60,G_VisibleSizeHeight-555),self.bgLayer,1,G_ColorWhite,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
    }
    for k,v in pairs(lbTb) do
        GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
    end
end
function acChristmasFightTab1:initContent()
    local acVo=acChristmasFightVoApi:getAcVo()
    local status,point,time=acChristmasFightVoApi:getSnowmanData()
    local cpy=self.bottomY+200
    local angelPoolCfg={}
    local demonPoolCfg={}
    if acVo.poolCfg and acVo.poolCfg.angel then
        angelPoolCfg=FormatItem(acVo.poolCfg.angel,nil,true) or {}
    end
    if acVo.poolCfg and acVo.poolCfg.demon then
        demonPoolCfg=FormatItem(acVo.poolCfg.demon,nil,true) or {}
    end
    local function onClick( ... )
    end
    self.iconBg=LuaCCSprite:createWithSpriteFrameName("blueBg.png",onClick)
    local function initIcon(showType)
        local awardTb={}
        if showType==0 then
            awardTb=angelPoolCfg
        else
            awardTb=demonPoolCfg
        end
        for k,v in pairs(awardTb) do
            if v and SizeOfTable(v)>0 then
                local item=v
                local function onClick()
                    local rewardTb={}
                    local status,point,time=acChristmasFightVoApi:getSnowmanData()
                    if status==0 then
                        rewardTb=angelPoolCfg
                    else
                        rewardTb=demonPoolCfg
                    end
                    -- print("SizeOfTable(rewardTb)",SizeOfTable(rewardTb))
                    if rewardTb and SizeOfTable(rewardTb)>0 then
                        -- smallDialog:showRewardDialog("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("activity_equipSearch_reward_include")},25,rewardTb) 
                        local titleStr=getlocal("activity_christmasfight_angel_title")
                        if status==1 then
                            titleStr=getlocal("activity_christmasfight_demon_title")
                        end
                        smallDialog:showTableViewRewardSure("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),titleStr,rewardTb,true,self.layerNum+1)
                    end
                    return false
                end
                local icon=G_getItemIcon(item,100,true,self.layerNum,onClick)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                local status,point,time=acChristmasFightVoApi:getSnowmanData()
                local index=(k+showType*1000)
                if (status==0 and self.showIndex1==index) or (status==1 and self.showIndex2==index) then
                    icon:setPosition(getCenterPoint(self.iconBg))
                else
                    icon:setPosition(ccp(100000,0))
                end
                -- print("index",index)
                icon:setTag(index)
                self.iconBg:addChild(icon,2)
            end
        end
    end
    for i=1,2 do
        initIcon(i-1)
    end
    self.iconBg:setPosition(ccp(G_VisibleSizeWidth/2-15,cpy))
    self.iconBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.iconBg,2)

    local snowSp=CCSprite:createWithSpriteFrameName("acChristmasFigth_icon_bkg.png")
    snowSp:setPosition(ccp(self.iconBg:getContentSize().width/2,self.iconBg:getContentSize().height-55))
    self.iconBg:addChild(snowSp)
    local function onChangeShow()
        local rNum=0
        local status,point,time=acChristmasFightVoApi:getSnowmanData()
        if status==0 then
            rNum=SizeOfTable(angelPoolCfg)
            self.showIndex1=self.showIndex1+1
            if self.showIndex1>rNum then
                self.showIndex1=1
            end
        else
            rNum=SizeOfTable(demonPoolCfg)
            self.showIndex2=self.showIndex2+1
            if self.showIndex2>rNum+1000 then
                self.showIndex2=1001
            end
        end
        -- print("self.showIndex1",self.showIndex1)
        -- print("self.showIndex2",self.showIndex2)
        for i=1,2 do
            local num=0
            if i==1 then
                num=SizeOfTable(angelPoolCfg)
            else
                num=SizeOfTable(demonPoolCfg)
            end
            for k=1,num do
                local index=k+1000*(i-1)
                local icon=tolua.cast(self.iconBg:getChildByTag(index),"LuaCCSprite")
                if icon then
                    if (status==0 and self.showIndex1==index) or (status==1 and self.showIndex2==index) then                    
                        icon:setPosition(getCenterPoint(self.iconBg))
                    else
                        icon:setPosition(ccp(100000,0))
                    end
                end
            end
        end
    end
    if acChristmasFightVoApi:acIsStop()==false then
        local delay=CCDelayTime:create(1)
        local callFunc=CCCallFunc:create(onChangeShow)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        self.iconBg:runAction(CCRepeatForever:create(seq))
    end

    cpy=cpy-85
    local proBkg=CCSprite:createWithSpriteFrameName("acChristmasFigth_prog_3.png")
    proBkg:setAnchorPoint(ccp(0.5,0.5))
    proBkg:setPosition(ccp(G_VisibleSizeWidth/2,cpy))
    self.bgLayer:addChild(proBkg,2)

    local maxPoint=acVo.maxPoint
    local perStr=point.."/"..maxPoint
    -- if status==1 then
        AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2,cpy),11,12,nil,"acChristmasFigth_prog_2.png","acChristmasFigth_prog_1.png",13,1,1,255,25,3)
    -- else
        -- AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2,cpy),11,12,nil,"acChristmasFigth_prog_2.png","acChristmasFigth_prog_1.png",13,1,1,255,25,3)
    -- end
    local per = point/maxPoint*100
    local timerSpriteLv = self.bgLayer:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    -- timerSpriteLv:setRotation(-90)
    -- timerSpriteLv:setScaleX(barWidth/timerSpriteLv:getContentSize().width)
    local bg = self.bgLayer:getChildByTag(13)
    -- local lb=timerSpriteLv:getChildByTag(12)
    -- lb=tolua.cast(lb,"CCLabelTTF")
    local num=SizeOfTable(acVo.bigRewardCfg)
    for k,v in pairs(acVo.bigRewardCfg) do
        if v and v.p and v.r then
            local bPoint=v.p
            local rTb=FormatItem(v.r,nil,true) or {}
            if rTb and rTb[1] then
                local item=rTb[1]
                -- local px,py=bgWidth/2-bg:getContentSize().width/2+bg:getContentSize().width/(num+1)*k,cpy
                local px,py=G_VisibleSizeWidth/2-bg:getContentSize().width/2+bPoint/maxPoint*bg:getContentSize().width,cpy
                local function showReward()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local status2,point2,time2=acChristmasFightVoApi:getSnowmanData()
                    if status2==1 then
                        local touchDialogBg=self:setTouchLayer(true)
                        local icon=G_getItemIcon(item,100,true,self.layerNum)
                        icon:setPosition(ccp(px,py+80))
                        icon:setTouchPriority(-(self.layerNum-1)*20-10)
                        icon:setIsSallow(true)
                        touchDialogBg:addChild(icon)
                    end
                end
                -- local qIcon=LuaCCSprite:createWithSpriteFrameName("questionIcon.png",showReward)
                local qIcon=CCSprite:createWithSpriteFrameName("acChristmasFigth_dot.png")
                qIcon:setPosition(ccp(px,py))
                -- qIcon:setTouchPriority(-(self.layerNum-1)*20-4)
                self.bgLayer:addChild(qIcon,5)
                table.insert(self.queIconTab,qIcon)
                table.insert(self.quePointTab,bPoint)
                print("px:"..px.."/py:"..py.."/state:"..status)
                if status==1 then
                    print(111111)
                    print(per)
                    print(bPoint)
                    if per*4 < bPoint then
                        qIcon:setColor(G_ColorGray)
                    else
                        qIcon:setColor(G_ColorWhite)
                    end
                else
                    qIcon:setVisible(false)
                end
                local qIconBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),showReward)
                qIconBg:setTouchPriority(-(self.layerNum-1)*20-4)
                local rect=CCSizeMake(50,50)
                qIconBg:setContentSize(rect)
                qIconBg:setOpacity(255)
                qIconBg:setPosition(ccp(px,py))
                self.bgLayer:addChild(qIconBg)
                qIconBg:setOpacity(0)
            end
        end
    end
    cpy=cpy-40
    local lbg=CCSprite:createWithSpriteFrameName("acChristmasFigth_black_bkg.png")
    lbg:setScale(0.6)
    lbg:setAnchorPoint(ccp(0.5,0.5))
    lbg:setPosition(ccp(G_VisibleSizeWidth/2,cpy))
    self.bgLayer:addChild(lbg,1)
    self.barLb=GetTTFLabel(perStr,40)
    self.barLb:setPosition(getCenterPoint(lbg))
    lbg:addChild(self.barLb,1)


    local btnHeight=70
    local clbHeight=125
    local function onLottery()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local acVo=acChristmasFightVoApi:getAcVo()
        local isFree=acChristmasFightVoApi:isFree()
        local function callback(sData)
            self:tick()
            self:refresh()
            if sData and sData.data and sData.data.report then
                local report=sData.data.report
                self:showAnimation(report)
            end
        end
        if isFree==true then
            acChristmasFightVoApi:updateActiveData("rand",1,callback)
        else
            local costGem=acVo.cost
            if(costGem>playerVoApi:getGems())then
                GemsNotEnoughDialog(nil,nil,costGem - playerVoApi:getGems(),self.layerNum+1,costGem)
                do return end
            end
            acChristmasFightVoApi:updateActiveData("rand",2,callback)
        end
    end
    self.lotteryBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onLottery,nil,getlocal("activity_wheelFortune_subTitle_1"),25)
    local lotteryMenu=CCMenu:createWithItem(self.lotteryBtn)
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    lotteryMenu:setAnchorPoint(ccp(0.5,0.5))
    lotteryMenu:setPosition(ccp(180,btnHeight))
    self.bgLayer:addChild(lotteryMenu,1)
    self.goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.goldSp:setPosition(ccp(180-35,clbHeight))
    self.bgLayer:addChild(self.goldSp,2)
    self.goldSp:setScale(1.5)
    self.lbBg=CCSprite:createWithSpriteFrameName("acChristmasFigth_black_bkg.png")
    self.lbBg:setAnchorPoint(ccp(0.5,0.5))
    self.lbBg:setPosition(ccp(180,clbHeight))
    self.bgLayer:addChild(self.lbBg,1)
    self.lbBg:setScale(0.5)
    self.costLb=GetTTFLabel(acVo.cost,25)
    self.costLb:setAnchorPoint(ccp(0,0.5))
    self.costLb:setPosition(ccp(180+5,clbHeight))
    self.bgLayer:addChild(self.costLb,1)
    self.freeLb=GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),25,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.freeLb:setAnchorPoint(ccp(0.5,0.5))
    self.freeLb:setPosition(ccp(180,clbHeight))
    self.bgLayer:addChild(self.freeLb,1)
    self.freeLb:setVisible(false)

    local function onTenLottery()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local acVo=acChristmasFightVoApi:getAcVo()
        local isFree=acChristmasFightVoApi:isFree()
        local function callback(sData)
            self:tick()
            self:refresh()
            if sData and sData.data and sData.data.report then
                local report=sData.data.report
                if report and SizeOfTable(report)>0 then
                    local content={}
                    for k,v in pairs(report) do
                        if v and v[1] then
                            local reward=FormatItem(v[1]) or {}
                            for m,n in pairs(reward) do
                                -- table.insert(content,{award=n,})
                                table.insert(content,{icon=n.pic,msg = n.name.."x"..n.num, addFlicker = false,item=n})
                            end
                        end
                    end
                    smallDialog:showSearchDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_tankjianianhua_awardContent"),content,nil,true,self.layerNum+1,nil,true,true)
                end
            end
        end
        if isFree==true then
        else
            local costGem=acVo.tenCost
            if(costGem>playerVoApi:getGems())then
                GemsNotEnoughDialog(nil,nil,costGem - playerVoApi:getGems(),self.layerNum+1,costGem)
                do return end
            end
            acChristmasFightVoApi:updateActiveData("rand",3,callback)
        end
    end
    self.tenLotteryBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onTenLottery,nil,getlocal("ten_roulette_btn"),25)
    local tenLotteryMenu=CCMenu:createWithItem(self.tenLotteryBtn)
    tenLotteryMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenLotteryMenu:setAnchorPoint(ccp(0.5,0.5))
    tenLotteryMenu:setPosition(ccp(G_VisibleSizeWidth-180,btnHeight))
    self.bgLayer:addChild(tenLotteryMenu,1)
    local goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp2:setPosition(ccp(G_VisibleSizeWidth-180-35,clbHeight))
    self.bgLayer:addChild(goldSp2,2)
    goldSp2:setScale(1.5)
    local lbBg2=CCSprite:createWithSpriteFrameName("acChristmasFigth_black_bkg.png")
    lbBg2:setAnchorPoint(ccp(0.5,0.5))
    lbBg2:setPosition(ccp(G_VisibleSizeWidth-180,clbHeight))
    self.bgLayer:addChild(lbBg2,1)
    lbBg2:setScale(0.5)
    local tenCostLb=GetTTFLabel(acVo.tenCost,25)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setPosition(ccp(G_VisibleSizeWidth-180+5,clbHeight))
    self.bgLayer:addChild(tenCostLb,1)
end

function acChristmasFightTab1:showAnimation(report)
    if report and report[1] and report[1][1] then
        local award=report[1][1]
        local rewardTb=FormatItem(award)
        local item=rewardTb[1]
        if item then
            local icon=G_getItemIcon(item,100)
            if icon and self.iconBg then
                local touchDialogBg=self:setTouchLayer()
                local px,py=self.iconBg:getPosition()
                local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(ccp(px,py))
                touchDialogBg:addChild(lightSp)
                icon:setPosition(getCenterPoint(lightSp))
                lightSp:addChild(icon)

                -- 按钮点击加粒子特效
                local bombParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
                bombParticleS.positionType=kCCPositionTypeFree
                bombParticleS:setAnchorPoint(getCenterPoint(lightSp))
                bombParticleS:setPosition(ccp(px,py))
                bombParticleS:setAutoRemoveOnFinish(true) -- 自动移除
                self.bgLayer:addChild(bombParticleS,10)

                local function playEndCallback()
                    local function btnCallback( ... )
                        self:cancleTouchLayer()
                    end
                    local confirmBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,4,getlocal("confirm"),25)
                    confirmBtn:setAnchorPoint(ccp(0.5,0.5))
                    local confirmMenu=CCMenu:createWithItem(confirmBtn)
                    confirmMenu:setPosition(ccp(touchDialogBg:getContentSize().width/2,100))
                    confirmMenu:setTouchPriority(-(self.layerNum-1)*20-9)
                    touchDialogBg:addChild(confirmMenu,2)

                    local nameLb=GetTTFLabelWrap(item.name.."x"..item.num,30,CCSizeMake(touchDialogBg:getContentSize().width-100,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    nameLb:setPosition(ccp(touchDialogBg:getContentSize().width/2,touchDialogBg:getContentSize().height/2-120))
                    touchDialogBg:addChild(nameLb,2)
                    local desc=getlocal(item.desc)
                    if item.type=="w" and (item.eType=="c" or item.eType=="f") then
                        desc=item.desc
                    end
                    local descLb=GetTTFLabelWrap(desc,25,CCSizeMake(touchDialogBg:getContentSize().width-100,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    descLb:setPosition(ccp(touchDialogBg:getContentSize().width/2,touchDialogBg:getContentSize().height/2-230))
                    touchDialogBg:addChild(descLb,2)
                end
                local delay=CCDelayTime:create(0.5)
                local mvTo0=CCMoveTo:create(0.3,getCenterPoint(touchDialogBg))
                local ms=2
                local scaleTo=CCScaleTo:create(0.1,ms)
                
                ms=1.5
                local scaleTo1=CCScaleTo:create(0.2,ms)
                local callFunc=CCCallFuncN:create(playEndCallback)

                local acArr=CCArray:create()
                acArr:addObject(delay)
                acArr:addObject(mvTo0)
                acArr:addObject(scaleTo)
                acArr:addObject(scaleTo1)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                lightSp:runAction(seq)
            end
        end

    end
end

function acChristmasFightTab1:setTouchLayer(isTouch)
    self.touchLayer=CCLayer:create()
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setBSwallowsTouches(true)
    self.touchLayer:setTouchPriority(-(self.layerNum-1)*20-8)
    self.touchLayer:setContentSize(G_VisibleSize)
    self.bgLayer:addChild(self.touchLayer,8)
    local function touchLuaSpr()
        if isTouch==true then
            self:cancleTouchLayer()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(255)
    touchDialogBg:setPosition(getCenterPoint(self.touchLayer))
    self.touchLayer:addChild(touchDialogBg)
    return touchDialogBg
end
function acChristmasFightTab1:cancleTouchLayer()
    if self.touchLayer~=nil then
        local temLayer=tolua.cast(self.touchLayer,"CCLayer")
        if temLayer~=nil then
            temLayer:removeFromParentAndCleanup(true)
            temLayer=nil
        end
        self.touchLayer=nil
    end
end

function acChristmasFightTab1:tick()
    if self then
        if acChristmasFightVoApi:acIsStop()==true then
            if self.maskSp==nil then
                local function nilFunc()
                end
                self.maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
                self.maskSp:setTouchPriority(-(self.layerNum-1)*20-10)
                local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-160)
                self.maskSp:setContentSize(rect)
                self.maskSp:setAnchorPoint(ccp(0,0))
                self.maskSp:setOpacity(220)
                self.maskSp:setPosition(ccp(0,0))
                self.bgLayer:addChild(self.maskSp,10)

                local endTimeLb=GetTTFLabelWrap(getlocal("activity_banzhangshilian_time_end"),30,CCSizeMake(G_VisibleSizeWidth-100,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                endTimeLb:setPosition(getCenterPoint(self.maskSp))
                self.maskSp:addChild(endTimeLb,1)
                endTimeLb:setColor(G_ColorYellowPro)
            end
        else
            local status,point,time=acChristmasFightVoApi:getSnowmanData()
            -- print("status,point,time",status,point,time)
            -- print("self.snowStatus",self.snowStatus)
            -- print("self.barNum",self.barNum)
            if self.snowStatus~=status or self.barNum~=point then
                local function callback()
                    self:tick()
                    self:refresh()
                end
                acChristmasFightVoApi:updateActiveData("get",nil,callback)
                self.snowStatus=status
                self.barNum=point
            elseif acChristmasFightVoApi:getFlag()==0 then
                acChristmasFightVoApi:setFlag(1)
                self:tick()
                self:refresh()
            end

            local clbHeight=125
            local isFree=acChristmasFightVoApi:isFree()
            if isFree==true then
                if self.goldSp then
                    self.goldSp:setVisible(false)
                end
                if self.costLb then
                    self.costLb:setVisible(false)
                end
                if self.freeLb then
                    self.freeLb:setVisible(true)
                end
                if self.lbBg then
                    self.lbBg:setPosition(ccp(180,clbHeight))
                end
                if self.tenLotteryBtn then
                    self.tenLotteryBtn:setEnabled(false)
                end
            else
                if self.goldSp then
                    self.goldSp:setVisible(true)
                end
                if self.costLb then
                    self.costLb:setVisible(true)
                end
                if self.freeLb then
                    self.freeLb:setVisible(false)
                end
                if self.lbBg then
                    self.lbBg:setPosition(ccp(180,clbHeight))
                end
                if self.tenLotteryBtn then
                    self.tenLotteryBtn:setEnabled(true)
                end
            end
        end
    end
end

function acChristmasFightTab1:refresh()
    if self then
        local acVo=acChristmasFightVoApi:getAcVo()
        local status,point,time=acChristmasFightVoApi:getSnowmanData()

        local maxPoint=acVo.maxPoint
        local per = point/maxPoint*100
        local timerSpriteLv = self.bgLayer:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)

        if self.queIconTab then
            for k,v in pairs(self.queIconTab) do
                local qIcon=tolua.cast(v,"LuaCCSprite")
                if qIcon then
                    if status==1 then
                        if per*4 < self.quePointTab[k] then
                            qIcon:setColor(G_ColorGray)
                        else
                            qIcon:setColor(G_ColorWhite)
                        end
                        qIcon:setVisible(true)
                    else
                        qIcon:setVisible(false)
                    end
                end
            end
        end

        if self.status~=status then
            if self.acBg then
                self.acBg:removeFromParentAndCleanup(true)
                self.acBg=nil
            end
            local bgStr
            if status==1 then
                bgStr="public/acChirstmas/acChristmas_demonBg.png"
            else
                bgStr="public/acChirstmas/acChristmas_angelBg.png"
            end
            self.acBg=CCSprite:create(bgStr)
            self.acBg:setAnchorPoint(ccp(0.5,0))
            self.acBg:setPosition(ccp(G_VisibleSizeWidth*0.5-10,self.bottomY))
            self.bgLayer:addChild(self.acBg)
            self.status=status
        end

        if self.cPointLb then
            self.cPointLb:setString(getlocal("allianceShop_myDonate")..acVo.cPoint)
        end
        local maxPoint=acVo.maxPoint
        local timerSpriteLv = self.bgLayer:getChildByTag(11)
        if timerSpriteLv then
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            if timerSpriteLv then
                local per = point/maxPoint*100
                timerSpriteLv:setPercentage(per)
            end
        end
        if self.barLb then
            local perStr=point.."/"..maxPoint
            self.barLb:setString(perStr)
        end

        if self.iconTab then
            for k,v in pairs(self.iconTab) do
                local icon=tolua.cast(v,"LuaCCSprite")
                if icon then
                    local iconSize=100
                    local statusTab=acChristmasFightVoApi:getCRewardStatus()
                    local cStatus=statusTab[k]
                    -- print("cStatus",cStatus)
                    if cStatus==2 then
                        G_removeFlicker(icon)
                        local maskSp=tolua.cast(icon:getChildByTag(101),"LuaCCScale9Sprite")
                        if maskSp==nil then
                            local function touchLuaSpr()
                            end
                            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
                            maskSp:setTouchPriority(-(self.layerNum-1)*20-1)

                            local iconScale=1
                            if self.iconScaleTab[k] then
                                iconScale = 1/self.iconScaleTab[k]
                            end
                            local rect=CCSizeMake(iconSize*iconScale,iconSize*iconScale)
                            maskSp:setContentSize(rect)
                            maskSp:setOpacity(180)
                            maskSp:setPosition(getCenterPoint(icon))
                            maskSp:setTag(101)
                            icon:addChild(maskSp)
                            hadRewardLb= GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSizeMake(iconSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            hadRewardLb:setPosition(getCenterPoint(maskSp))
                            maskSp:addChild(hadRewardLb)
                            hadRewardLb:setColor(G_ColorYellow)
                        end
                    elseif cStatus==1 then
                        G_removeFlicker(icon)
                        local iconScale=1.4
                        if self.iconScaleTab[k] then
                            iconScale = 1.4/self.iconScaleTab[k]
                        end
                        G_addRectFlicker(icon,iconScale,iconScale)
                    end
                end
            end
        end
        local status,point,time=acChristmasFightVoApi:getSnowmanData()
        self.snowStatus=status
        self.barNum=point
    end
end

function acChristmasFightTab1:dispose()
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.cPointLb=nil
    self.lotteryBtn=nil
    self.tenLotteryBtn=nil
    self.iconTab={}
    self.showIndex1=1
    self.showIndex2=1001
    self.showTab={}
    self.snowStatus=0
    self.barNum=0
    self.queIconTab={}
    self.quePointTab={}

    self:cancleTouchLayer()
    self.touchLayer=nil
    if self.maskSp then
        self.maskSp:removeFromParentAndCleanup(true)
    end
    self.maskSp=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
end





