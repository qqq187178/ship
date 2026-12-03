acHeroelectionTab1=commonDialog:new()

function acHeroelectionTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")

    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroHonor.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroUpgradeImages.plist")
    return nc
end 

function acHeroelectionTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initView()
    return self.bgLayer
end

function acHeroelectionTab1:initView()
    self.posY=G_VisibleSizeHeight - 160
    self:initShenHe()
    self:initMid()
    self:initInfo()
    self:initTrainBtns()
    self:updateUI()
end

function acHeroelectionTab1:moveHero(isRight)
    if self.isturn~=nil and self.isturn==true then
        do return end
    end
    self.isturn=true

    local sp1=self.heroBtnTb[1]
    local sp2=self.heroBtnTb[2]
    local sp3=self.heroBtnTb[3]
    local sp11=self.heroBtnSpTb[1]
    local sp22=self.heroBtnSpTb[2]
    local sp33=self.heroBtnSpTb[3]
    local sc1=0.7
    local sc2=1
    local sc3=0.7
    local ccp1=ccp(sp1:getPositionX(),sp1:getPositionY())
    local ccp2=ccp(sp2:getPositionX(),sp2:getPositionY())
    local ccp3=ccp(sp3:getPositionX(),sp3:getPositionY())

    local function callFun()
        self.isturn=false
    end
    if isRight then
       self:moveEffs(sp1,sp11,sc2,ccp2)
       self:moveEffs(sp2,sp22,sc3,ccp3)
       self:moveEffs(sp3,sp33,sc1,ccp1,callFun)
       self.heroBtnTb={sp3,sp1,sp2}
       self.heroBtnSpTb={sp33,sp11,sp22}
       self.bgLayer:removeChild(sp1,false)
       self.bgLayer:addChild(sp1,3)

       self.bgLayer:removeChild(sp2,false)
       self.bgLayer:addChild(sp2,2)

       self.bgLayer:removeChild(sp3,false)
       self.bgLayer:addChild(sp3,1)
    else
       self:moveEffs(sp3,sp33,sc2,ccp2)
       self:moveEffs(sp2,sp22,sc1,ccp1)
       self:moveEffs(sp1,sp11,sc3,ccp3,callFun)
       self.heroBtnTb={sp2,sp3,sp1}
       self.heroBtnSpTb={sp22,sp33,sp11}
       self.bgLayer:removeChild(sp1,false)
       self.bgLayer:addChild(sp1,1)

       self.bgLayer:removeChild(sp2,false)
       self.bgLayer:addChild(sp2,2)

       self.bgLayer:removeChild(sp3,false)
       self.bgLayer:addChild(sp3,3)
    end
    for k,v in pairs(self.heroBtnSpTb) do
        local sp=tolua.cast(v:getChildByTag(10),"CCSprite")
        if k==2 then
            sp:setVisible(false)
        else
            sp:setVisible(true)
        end
    end
end

function acHeroelectionTab1:moveEffs(sp,sp2,sc,ccp,callFun)
    local function callFun2()
        if callFun then
            callFun()
        end
    end
    local acCallFunc = CCCallFunc:create(callFun2)
    local moveTo=CCMoveTo:create(0.5,ccp)
    local scaleToSmall=CCScaleTo:create(0.5,sc)
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)

    local acArr2=CCArray:create()
    acArr2:addObject(scaleToSmall)
    local seq2=CCSequence:create(acArr2)
    sp2:runAction(seq2)

end

function acHeroelectionTab1:initMid()
   local vo=acHeroelectionVoApi:getAcVo()

        local function leftPageHandler()
            self:moveHero(false)
        end

        local leftBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",leftPageHandler,11,nil,nil)
        leftBtn:setAnchorPoint(ccp(0.5,0.5))
        local leftMenu=CCMenu:createWithItem(leftBtn)
        -- leftMenu:setAnchorPoint(ccp(0.5,0.5))
        leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        leftMenu:setPosition(ccp(30,self.posY-250-120))
        self.bgLayer:addChild(leftMenu,10)

        local posX,posY=leftMenu:getPosition()
        local posX2=posX+20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        leftMenu:runAction(CCRepeatForever:create(seq))

        local function rightPageHandler()
            self:moveHero(true)
        end
        local rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",rightPageHandler,11,nil,nil)
        rightBtn:setRotation(180)
        rightBtn:setAnchorPoint(ccp(0.5,0.5))
        local rightMenu=CCMenu:createWithItem(rightBtn)
        -- rightMenu:setAnchorPoint(ccp(0.5,0.5))
        rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(rightMenu,10)
        rightMenu:setPosition(ccp(G_VisibleSizeWidth-30,leftMenu:getPositionY()))

        local posX,posY=rightMenu:getPosition()
        local posX2=posX-20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        rightMenu:runAction(CCRepeatForever:create(seq))

    local leftSp=CCSprite:createWithSpriteFrameName("heroelection_circle.png")
    leftSp:setAnchorPoint(ccp(1,1))
    leftSp:setPosition(ccp(G_VisibleSizeWidth*0.5,self.posY-250))
    self.bgLayer:addChild(leftSp)

    local rightSp=CCSprite:createWithSpriteFrameName("heroelection_circle.png")
    rightSp:setAnchorPoint(ccp(1,1))
    rightSp:setPosition(ccp(G_VisibleSizeWidth*0.5,leftSp:getPositionY()))
    rightSp:setScaleX(-1)
    self.bgLayer:addChild(rightSp)

    -- local function leftTouch(tag,object)
    --     self:moveHero(false)
    -- end
    -- local leftDesc=GetButtonItem("heroelection_arrow_left.png","heroelection_arrow_left.png","heroelection_arrow_left.png",leftTouch,nil,nil,0)
    -- leftDesc:setAnchorPoint(ccp(0.5,0.5))
    -- local leftItem=CCMenu:createWithItem(leftDesc)
    -- leftItem:setTouchPriority(-(self.layerNum-1)*20-2)
    -- leftItem:setPosition(ccp(80+leftDesc:getContentSize().width*0.5,leftSp:getPositionY()-160-leftDesc:getContentSize().height*0.5))
    -- self.bgLayer:addChild(leftItem)

    -- local scaleto = CCScaleTo:create(1,1.1)
    -- local scaleBack = CCScaleTo:create(1,0.9)
    -- local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
    -- local repeatRotate = CCRepeatForever:create(seq)
    -- leftDesc:runAction(repeatRotate)

    -- local function rightTouch(tag,object)
    --     self:moveHero(true)
    -- end
    -- local rightDesc=GetButtonItem("heroelection_arrow_right.png","heroelection_arrow_right.png","heroelection_arrow_right.png",rightTouch,nil,nil,0)
    -- rightDesc:setAnchorPoint(ccp(0.5,0.5))
    -- local rightItem=CCMenu:createWithItem(rightDesc)
    -- rightItem:setTouchPriority(-(self.layerNum-1)*20-2)
    -- rightItem:setPosition(ccp(G_VisibleSizeWidth-80-leftDesc:getContentSize().width*0.5,leftItem:getPositionY()-leftDesc:getContentSize().height*0.5))
    -- self.bgLayer:addChild(rightItem)

    -- local scaleto2 = CCScaleTo:create(1,1.1)
    -- local scaleBack2 = CCScaleTo:create(1,0.9)
    -- local seq2=CCSequence:createWithTwoActions(scaleto2,scaleBack2)
    -- local repeatRotate2 = CCRepeatForever:create(seq2)
    -- rightDesc:runAction(repeatRotate2)

    if G_isIphone5() == true or G_isIphoneX() == true then
        self.posY=self.posY-50
    end
   self.heroBtnTb={}
   self.heroBtnSpTb={}
   self.heroLbTb={}
   for i=1,3 do
        local heroId=vo.heroMatch[i].hero
        local scale=0.7
        local scTb={0.2,0.5,0.8}
        local sy=self.posY-150
        local bkgStr="heroelection_herobkg2.png"
        local maskStr="heroelection_herobkg33.png"
        if i==2 then
            scale=1
            sy=sy-60
        end
        if tonumber(RemoveFirstChar(heroId)) > 100 then
            bkgStr="heroelection_herobkg3.png"
            maskStr="heroelection_herobkg22.png"
        end

        local function heroTouch(tag,object)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
            local td = acHuoxianmingjiangHeroInfoDialog:new(vo.heroMatch[tag].hero,vo.heroMatch[tag].star)
            local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local heroDesc=GetButtonItem(bkgStr,bkgStr,bkgStr,heroTouch,i,nil,0)
        heroDesc:setAnchorPoint(ccp(0.5,0.5))
        heroDesc:setTag(i)
        heroDesc:setScale(scale)
        local heroItem=CCMenu:createWithItem(heroDesc)
        heroItem:setTouchPriority(-(self.layerNum-1)*20-2)
        heroItem:setPosition(ccp(G_VisibleSizeWidth*scTb[i],sy-heroDesc:getContentSize().height*scale))
        self.bgLayer:addChild(heroItem)
        self.heroBtnTb[i]=heroItem
        self.heroBtnSpTb[i]=heroDesc

        local heroIcon = CCSprite:createWithSpriteFrameName(heroListCfg[heroId].heroIcon)
        heroDesc:addChild(heroIcon)
        heroIcon:setAnchorPoint(ccp(0.5,0.5))
        heroIcon:setPosition(ccp(heroDesc:getContentSize().width*0.5,heroDesc:getContentSize().height-heroIcon:getContentSize().height*0.5-5))

        local maskSp = CCSprite:createWithSpriteFrameName(maskStr)
        heroDesc:addChild(maskSp,6)
        maskSp:setOpacity(180)
        maskSp:setTag(10)
        maskSp:setAnchorPoint(ccp(0.5,0.5))
        maskSp:setPosition(ccp(heroDesc:getContentSize().width*0.5,heroDesc:getContentSize().height*0.5))
        if i==2 then
            maskSp:setVisible(false)
        else
            maskSp:setVisible(true)
        end

        local star=vo.heroMatch[i].star
        for j=1,star do
            local starSize=18
            local starSp=CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setAnchorPoint(ccp(0,0))
            starSp:setScale(starSize/starSp:getContentSize().width)
            starSp:setPosition(ccp(20,heroDesc:getContentSize().height-18*j-10))
            heroDesc:addChild(starSp)
        end

        local heroInfo=vo.hero[i]
        local proLb = GetTTFLabel(heroInfo.c.."/"..heroInfo.t,25)
        proLb:setAnchorPoint(ccp(0.5,0.5))
        proLb:setPosition(ccp(heroDesc:getContentSize().width*0.5, 10+proLb:getContentSize().height*0.5))
        heroDesc:addChild(proLb)
        self.heroLbTb[i]=proLb

        if G_isLongLanguage()==false then
            local nameBkg=CCSprite:createWithSpriteFrameName("heroelection_herobkg1.png")
            nameBkg:setAnchorPoint(ccp(0.5,0))
            nameBkg:setPosition(ccp(heroDesc:getContentSize().width*0.5,40))
            heroDesc:addChild(nameBkg)

            local nameStr=heroListCfg[heroId].heroName
            local nameLb = GetTTFLabel(getlocal(nameStr),22)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(ccp(nameBkg:getContentSize().width*0.5, nameBkg:getContentSize().height*0.5))
            nameBkg:addChild(nameLb)
        end
   end

    local syh = 135
    if G_isIphone5()==true or G_isIphoneX() == true then
        syh=200
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,160))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,syh))
    self.bgLayer:addChild(backSprie)
    self.bkg=backSprie

    local function rewardRecordsHandler()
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
    local recordBtn=GetButtonItem("heroelection_history.png","heroelection_history.png","heroelection_history.png",rewardRecordsHandler,11,nil,nil)
    -- recordBtn:setScale(0.7)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(10+recordBtn:getContentSize().width*0.5,-recordBtn:getContentSize().height*0.5+backSprie:getContentSize().height-10))
    backSprie:addChild(recordMenu)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2-5,5)
    recordLb:setScale(1.2)
    recordBtn:addChild(recordLb)

    local shenHedescLb=GetTTFLabel(self.shenheLb,25)
    shenHedescLb:setAnchorPoint(ccp(0.5,0))
    shenHedescLb:setPosition(ccp(backSprie:getContentSize().width*0.5,5))
    shenHedescLb:setColor(G_ColorYellowPro)
    backSprie:addChild(shenHedescLb)

    local rewardBkg=CCSprite:createWithSpriteFrameName("heroelection_awardBkg.png")
    rewardBkg:setAnchorPoint(ccp(0.5,1))
    rewardBkg:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-10))
    backSprie:addChild(rewardBkg)
    self.rewardBkg=rewardBkg
end

function acHeroelectionTab1:initInfo()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height

    -- local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    -- lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    -- lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    -- backSprie:addChild(lineSp)

    local tipLb = GetTTFLabel(getlocal("ac_heroelection_tab1_tips1"),25)
    tipLb:setAnchorPoint(ccp(0.5,1))
    -- tipLb:setColor(G_ColorYellowPro)
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY-5))
    self.bgLayer:addChild(tipLb)
    self.posY=self.posY-tipLb:getContentSize().height-5

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHeroelectionVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_heroelection_desc_tab1"),25,kCCTextAlignmentLeft)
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

function acHeroelectionTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                    local addStr=""
                    if v[5] and v[5]>0 then
                        addStr=getlocal("ac_heroelection_tickets_log",{v[5]})
                    end
                  if v[3] and v[3]==1 then
                    desc=self.logStr1..addStr
                  else
                    desc=self.logStr2..addStr
                  end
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
    socketHelper:heroelection_getReportLog(callback)
end

function acHeroelectionTab1:initTrainBtns()
    local vo=acHeroelectionVoApi:getAcVo()
    local size=25
    local addY=0
    if base.harmonyversion==1 then
        size=20
        addY=10
    end
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage() ~="tw" then
        size=size-4
    end

    local strSize=25
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage() =="in" then
        strSize=22
    end
    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(1)
    end
    local oneTrainBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onceTrainHandler,nil,self.btnLab1,strSize,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.25,35))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn
    self.oneTrainMenu=oneTrainMenu

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCostLb=GetTTFLabel(vo.cost1,25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(2)
    end
    local tenTrainBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",tenTrainHandler,nil,self.btnLab2,strSize,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.75,35))
    self.bgLayer:addChild(tenTrainMenu)
    self.tenTrainBtn=tenTrainBtn
    self.tenTrainMenu=tenTrainMenu

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCostLb=GetTTFLabel(vo.cost2,25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))
end

function acHeroelectionTab1:trainHandler(trainType)
    local cost
    local vo=acHeroelectionVoApi:getAcVo()
    local isFree=acHeroelectionVoApi:isFree()
    if tonumber(trainType)==1 then
        cost=vo.cost1
    elseif tonumber(trainType)==2 then
        cost=vo.cost2
    end
    if playerVoApi:getGems()<cost and isFree==false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then 
              local content={}
              local msgContent={}

              if isFree==false then
                local playerGem=playerVoApi:getGems()
                playerGem=playerGem - cost
                playerVoApi:setGems(playerGem)
              end

              if base.harmonyversion==1 and sData.data.heroelection and sData.data.heroelection.hReward then
                  local rd=FormatItem(sData.data.heroelection.hReward[1])[1]
                  table.insert(content,{award=rd})
                  local showStr=getlocal("congratulationsGet",{rd.name .. "*" .. rd.num})
                  table.insert(msgContent,{showStr,G_ColorWhite})
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
              end

                local vo=acHeroelectionVoApi:getAcVo()
                if sData.data.heroelection then
                    acHeroelectionVoApi:updata(sData.data.heroelection)
                end

              local rewardTb=sData.data.heroelection.reward
              if rewardTb then
                local existStr=""
                local showStr=""
                local color=G_ColorWhite

                  for k,v in pairs(rewardTb) do
                    local awardTb=FormatItem(rewardTb[k]) or {}
                    local reward=awardTb[1]
                    if reward.type=="h" and reward.eType=="h" then
                        local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,self.oldHeroList)
                        if heroIsExist==true then
                            if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                                existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                                if addNum and addNum>0 then
                                    local pid=heroCfg.getSkillItem
                                    local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                    bagVoApi:addBag(id,addNum)
                                end
                            else
                                if newProductOrder then
                                    existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                                else
                                    existStr=","..getlocal("alreadyHasDesc",{addNum})
                                end
                            end
                        elseif heroIsExist==false then
                            local vo=heroVo:new()
                            vo.hid=reward.key
                            vo.level=1
                            vo.points=0
                            vo.productOrder=reward.num
                            vo.skill={}
                            table.insert(self.oldHeroList,vo)
                            if vo.productOrder and vo.productOrder>=2 then
                                local star=heroVoApi:getHeroStars(vo.productOrder)
                                local name=heroVoApi:getHeroName(vo.hid)
                                local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_heroelection_title"),star,name}}
                                chatVoApi:sendSystemMessage(message)
                            end
                        end
                        showStr=getlocal("congratulationsGet",{reward.name})..existStr
                        color=G_ColorYellowPro
                    else
                        color=G_ColorWhite
                        showStr=getlocal("congratulationsGet",{reward.name .. "*" .. reward.num})
                    end
                    table.insert(content,{award=reward})
                    table.insert(msgContent,{showStr,color})
                    G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
              end
              local tickets=sData.data.heroelection.tickets
              if tickets and tickets>0 then
                  table.insert(content,{icon="heroelection_icon5.png",isOnlyText=true,text=getlocal("ac_heroelection_tickets_tips",{tickets}),color=G_ColorYellowPro,fontSize=22})
                  -- local showStr=getlocal("congratulationsGet",{rd.name .. "*" .. rd.num})
                  -- table.insert(msgContent,{showStr,G_ColorWhite})
              end

                if isFree==true then      
                    local vo=acHeroelectionVoApi:getAcVo()
                    if vo and vo.t then
                        vo.t=G_getWeeTs(base.serverTime)
                    end
                end    
                  
                  self.content=content
                  self.msgContent=msgContent
                  self:startEffs(trainType)
              end
        else
            self:removeForbidLayer()
        end
    end
    local freeNum=0
    if isFree==true then
        freeNum=1
    end
    self:addForbidLayer()
    local heroIdx=self.heroBtnSpTb[2]:getTag()
    self.oldHeroList=heroVoApi:getHeroList()
    socketHelper:heroelection_elect(heroIdx,trainType,freeNum,callback)
end


function acHeroelectionTab1:addForbidLayer()
    local function touch()
        if self.play == true then
            self:overEffs()
        end
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acHeroelectionTab1:startEffs(isOne)
    self.play=true
    self.effIdx=0
    self:addEffs(isOne)
end

function acHeroelectionTab1:overEffs()
    self.play=false
    if self.iconSpEffTb then
        for k,v in pairs(self.iconSpEffTb) do
            if v then
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                v=nil
            end
        end
    end
    if self.spEffTb then
        for k,v in pairs(self.spEffTb) do
            if v then
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                v=nil
            end
        end
    end
    self.rewardBkg:stopAllActions()
    self.bgLayer:stopAllActions()

    self:removeForbidLayer()
    self:updateUI()
    self:showAward(self.content)
end

function acHeroelectionTab1:addEffs(isOne)
    local vo=acHeroelectionVoApi:getAcVo()
    local speed = isOne==1 and 0.05 or 0.02
    local picLen=SizeOfTable(vo.itemShow)
    local allPicNum=30
    local allPicNum2=40
    local allPicNum3=50
    local allPicNumTb={allPicNum,allPicNum2,allPicNum3}

    local spTb={self.iconSp1,self.iconSp2,self.iconSp3}
    self.spEffTb={}
    for i=1,3 do
        local spEff=CCSprite:createWithSpriteFrameName("heroelection_icon5.png")
        spEff:setScale(0.7)
        local dustArr=CCArray:create()

        for i=1,allPicNumTb[i] do
            local nameStr="heroelection_icon"..math.random(1,picLen)..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            dustArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(dustArr)
        animation:setDelayPerUnit(speed)
        local animate=CCAnimate:create(animation)
        local acArr2=CCArray:create()
        acArr2:addObject(animate)
        local seq2=CCSequence:create(acArr2)
        spEff:runAction(seq2)
        spEff:setAnchorPoint(ccp(0,0))
        spEff:setPosition(ccp(spTb[i]:getPositionX(),spTb[i]:getPositionY()))
        self.rewardBkg:addChild(spEff,3)
        table.insert(self.spEffTb, spEff)
    end

    local function callFun()
        local iconSp1=CCSprite:createWithSpriteFrameName("heroelection_icon"..vo.randresult[1][1]..".png")
        iconSp1:setAnchorPoint(ccp(0,0))
        self.iconSp1:addChild(iconSp1)
        if self.spEffTb[1] then
            -- self.spEffTb[1]:stopAllActions()
            self.spEffTb[1]:removeFromParentAndCleanup(true)
            self.spEffTb[1]=nil
        end
        self:showEffs(1)
    end
    local function callFun2()
        local iconSp1=CCSprite:createWithSpriteFrameName("heroelection_icon"..vo.randresult[1][2]..".png")
        iconSp1:setAnchorPoint(ccp(0,0))
        self.iconSp2:addChild(iconSp1)
        if self.spEffTb[2] then
        --     self.spEffTb[2]:stopAllActions()
            self.spEffTb[2]:removeFromParentAndCleanup(true)
            self.spEffTb[2]=nil
        end
        self:showEffs(2)
    end
    local function callFun3()
        local iconSp1=CCSprite:createWithSpriteFrameName("heroelection_icon"..vo.randresult[1][3]..".png")
        iconSp1:setAnchorPoint(ccp(0,0))
        self.iconSp3:addChild(iconSp1)
        if self.spEffTb[3] then
        --     self.spEffTb[3]:stopAllActions()
            self.spEffTb[3]:removeFromParentAndCleanup(true)
            self.spEffTb[3]=nil
        end
        self:showEffs(3)
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local acCallFunc2 = CCCallFunc:create(callFun2)
    local acCallFunc3 = CCCallFunc:create(callFun3)
    local acDelay = CCDelayTime:create(speed*allPicNum)
    local acDelay2 = CCDelayTime:create(speed*allPicNum2)
    local acDelay3 = CCDelayTime:create(speed*allPicNum3)
    local acArr=CCArray:create()
    acArr:addObject(acDelay)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)
    self.spEffTb[1]:runAction(seq)

    local acArr2=CCArray:create()
    acArr2:addObject(acDelay2)
    acArr2:addObject(acCallFunc2)
    local seq2=CCSequence:create(acArr2)
    self.spEffTb[2]:runAction(seq2)

    local acArr3=CCArray:create()
    acArr3:addObject(acDelay3)
    acArr3:addObject(acCallFunc3)
    local seq3=CCSequence:create(acArr3)
    self.spEffTb[3]:runAction(seq3)
end

function acHeroelectionTab1:flyEff(idx)
    local vo=acHeroelectionVoApi:getAcVo()
    local function callFun()
        if self.effIdx==3 then
            if vo.randresult and SizeOfTable(vo.randresult)>1 then
                for k,v in pairs(self.iconSpEffTb) do
                    v:setScale(2)
                    v:setVisible(false)
                end
                self.effIdx=0
                table.remove(vo.randresult,1)

                local function goHandler()
                    self:addEffs(2)
                end
                local acCallFunc = CCCallFunc:create(goHandler)
                local acDelay = CCDelayTime:create(0.2)
                local acArr=CCArray:create()
                acArr:addObject(acDelay)
                acArr:addObject(acCallFunc)
                local seq=CCSequence:create(acArr)
                self.bgLayer:runAction(seq)
            else
                self.play=false
                local function goHandler()
                    self:overEffs()
                end
                local acCallFunc = CCCallFunc:create(goHandler)
                local acDelay = CCDelayTime:create(0.2)
                local acArr=CCArray:create()
                acArr:addObject(acDelay)
                acArr:addObject(acCallFunc)
                local seq=CCSequence:create(acArr)
                self.bgLayer:runAction(seq)
            end
        end
    end
    local curIdx=vo.randresult[1][idx]
    if curIdx==5 then
        local sx=G_VisibleSizeWidth*0.5
        if idx==1 then
            sx=sx-91
        elseif idx==3 then
            sx=sx+91
        end    
        local sy=self.bkg:getPositionY()+self.rewardBkg:getPositionY()-self.rewardBkg:getContentSize().height*0.5
        local ex=self.heroBtnTb[2]:getPositionX()
        local ey=self.heroBtnTb[2]:getPositionY()-70

        local iconSp1=CCSprite:createWithSpriteFrameName("heroelection_eff2.png")
        iconSp1:setAnchorPoint(ccp(0.5,0.5))
        iconSp1:setPosition(ccp(sx,sy))
        iconSp1:setOpacity(0)
        self.bgLayer:addChild(iconSp1)

        local function callFun2()
            iconSp1:stopAllActions()
            iconSp1:removeFromParentAndCleanup(true)
            iconSp1=nil

            local lbIdx=self.heroBtnSpTb[2]:getTag()
            local heroInfo=vo.randtickets[1]
            if heroInfo then
                self.heroLbTb[lbIdx]:setString(heroInfo[1].."/"..heroInfo[2])
                self.heroLbTb[lbIdx]:stopAllActions()
                self.heroLbTb[lbIdx]:setScale(1)
                table.remove(vo.randtickets,1)
            end

            if self.play==false then
                for k,v in pairs(self.heroLbTb) do
                    local heroInfo=vo.hero[k]
                    v:setString(heroInfo.c.."/"..heroInfo.t)
                end
            end

            local ccScaleTo2 = CCScaleTo:create(0.1,1.5)
            local ccScaleTo3 = CCScaleTo:create(0.1,1)
            local acArr2=CCArray:create()
            acArr2:addObject(ccScaleTo2)
            acArr2:addObject(ccScaleTo3)
            local seq2=CCSequence:create(acArr2)
            self.heroLbTb[lbIdx]:runAction(seq2)
            callFun()
        end
        local fadeIn=CCFadeIn:create(0.1)
        local ccScaleTo = CCScaleTo:create(0.1,0.1)
        local mvTo=CCMoveTo:create(0.2,ccp(ex,ey))
        local callback=CCCallFunc:create(callFun2)
        local acArr=CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(ccScaleTo)
        acArr:addObject(mvTo)
        acArr:addObject(callback)
        local seq=CCSequence:create(acArr)
        iconSp1:runAction(seq)
    else
        callFun()
    end
end

function acHeroelectionTab1:showEffs(idx)
    local vo=acHeroelectionVoApi:getAcVo()
    local function callFun()
        self.effIdx=self.effIdx+1
        self:flyEff(idx)
    end

    local sp1=self.iconSpEffTb[(idx-1)*2+1]
    local sp2=self.iconSpEffTb[(idx-1)*2+2]
    sp1:setVisible(true)

    
    local ccScaleTo = CCScaleTo:create(0.1,1.5)
    local acArr=CCArray:create()
    acArr:addObject(ccScaleTo)
    local seq=CCSequence:create(acArr)
    sp1:runAction(seq)

    local function callFun2()
        sp2:setVisible(true)
    end
    local function callFun3()
        callFun()
    end
    local delay=CCDelayTime:create(0.1)
    local ccScaleTo3 = CCScaleTo:create(0.1,1.5)
    local callback2=CCCallFunc:create(callFun2)
    local callback3=CCCallFunc:create(callFun3)
    local acArr3=CCArray:create()
    acArr3:addObject(delay)
    acArr3:addObject(callback2)
    acArr3:addObject(ccScaleTo3)
    acArr3:addObject(callback3)
    local seq3=CCSequence:create(acArr3)
    sp2:runAction(seq3)
end

function acHeroelectionTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acHeroelectionTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acHeroelectionVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.shenheLb=getlocal("sh_heroelection_tip",{reward.name})
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.tabStr={"",getlocal("sh_ac_heroelection_tab1_info5"),"\n",getlocal("sh_ac_heroelection_tab1_info4"),"\n",getlocal("sh_ac_heroelection_tab1_info3",{reward.name}),"\n",getlocal("sh_ac_heroelection_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_heroelection_tab1_info1",{reward.name})}
    else
        self.btnLab1=getlocal("ac_heroelection_btn1")
        self.btnLab2=getlocal("ac_heroelection_btn2")
        self.logStr1=getlocal("ac_heroelection_btn1")
        self.logStr2=getlocal("ac_heroelection_btn2")
        self.shenheLb=""
        self.tabStr={"",getlocal("ac_heroelection_tab1_info4"),"\n",getlocal("ac_heroelection_tab1_info3"),"\n",getlocal("ac_heroelection_tab1_info2"),"\n",getlocal("ac_heroelection_tab1_info1")}
    end
end

function acHeroelectionTab1:tick()
    if acHeroelectionVoApi:isToday()==false then
        if self.oneTrainBtn and self.tenTrainBtn then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        end
    end
end

function acHeroelectionTab1:updateUI()
    local vo=acHeroelectionVoApi:getAcVo()
    if self.oneTrainBtn and self.tenTrainBtn then
        if acHeroelectionVoApi:isToday()==false then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        else
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
            if self.oneCostNode then
                self.oneCostNode:setVisible(true)
            end
            self.tenTrainBtn:setEnabled(true)
        end
    end

    for k,v in pairs(self.heroLbTb) do
        local heroInfo=vo.hero[k]
        v:setString(heroInfo.c.."/"..heroInfo.t)
    end

    local quanS=2
    local quanA=200
    local idxTb=vo.randresult and vo.randresult[SizeOfTable(vo.randresult)] or {5,5,5}
    if self.iconSp1 then
        self.iconSp1:removeFromParentAndCleanup(true)
        self.iconSp1=nil
    end
    local iconSp1=CCSprite:createWithSpriteFrameName("heroelection_icon"..idxTb[1]..".png")
    iconSp1:setAnchorPoint(ccp(0,0))
    iconSp1:setScale(0.7)
    iconSp1:setPosition(ccp(27,25))
    self.rewardBkg:addChild(iconSp1)
    self.iconSp1=iconSp1

    local iconSp11=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp11:setAnchorPoint(ccp(0.5,0.5))
    iconSp11:setScale(quanS)
    iconSp11:setOpacity(quanA)
    iconSp11:setVisible(false)
    iconSp11:setPosition(ccp(iconSp1:getContentSize().width*0.5,iconSp1:getContentSize().height*0.5))
    iconSp1:addChild(iconSp11,2)

    local iconSp111=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp111:setAnchorPoint(ccp(0.5,0.5))
    iconSp111:setScale(quanS)
    iconSp111:setOpacity(quanA)
    iconSp111:setVisible(false)
    iconSp111:setPosition(ccp(iconSp1:getContentSize().width*0.5,iconSp1:getContentSize().height*0.5))
    iconSp1:addChild(iconSp111,2)

    if self.iconSp2 then
        self.iconSp2:removeFromParentAndCleanup(true)
        self.iconSp2=nil
    end
    local iconSp2=CCSprite:createWithSpriteFrameName("heroelection_icon"..idxTb[2]..".png")
    iconSp2:setAnchorPoint(ccp(0,0))
    iconSp2:setScale(0.7)
    iconSp2:setPosition(ccp(iconSp1:getPositionX()+91,iconSp1:getPositionY()))
    self.rewardBkg:addChild(iconSp2)
    self.iconSp2=iconSp2

    local iconSp22=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp22:setAnchorPoint(ccp(0.5,0.5))
    iconSp22:setScale(quanS)
    iconSp22:setOpacity(quanA)
    iconSp22:setVisible(false)
    iconSp22:setPosition(ccp(iconSp2:getContentSize().width*0.5,iconSp2:getContentSize().height*0.5))
    iconSp2:addChild(iconSp22,2)

    local iconSp222=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp222:setAnchorPoint(ccp(0.5,0.5))
    iconSp222:setScale(quanS)
    iconSp222:setOpacity(quanA)
    iconSp222:setVisible(false)
    iconSp222:setPosition(ccp(iconSp2:getContentSize().width*0.5,iconSp2:getContentSize().height*0.5))
    iconSp2:addChild(iconSp222,2)

    if self.iconSp3 then
        self.iconSp3:removeFromParentAndCleanup(true)
        self.iconSp3=nil
    end
    local iconSp3=CCSprite:createWithSpriteFrameName("heroelection_icon"..idxTb[3]..".png")
    iconSp3:setAnchorPoint(ccp(0,0))
    iconSp3:setScale(0.7)
    iconSp3:setPosition(ccp(iconSp2:getPositionX()+91,iconSp1:getPositionY()))
    self.rewardBkg:addChild(iconSp3)
    self.iconSp3=iconSp3

    local iconSp33=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp33:setAnchorPoint(ccp(0.5,0.5))
    iconSp33:setScale(quanS)
    iconSp33:setOpacity(quanA)
    iconSp33:setVisible(false)
    iconSp33:setPosition(ccp(iconSp3:getContentSize().width*0.5,iconSp3:getContentSize().height*0.5))
    iconSp3:addChild(iconSp33,2)

    local iconSp333=CCSprite:createWithSpriteFrameName("heroelection_eff1.png")
    iconSp333:setAnchorPoint(ccp(0.5,0.5))
    iconSp333:setScale(quanS)
    iconSp333:setOpacity(quanA)
    iconSp333:setVisible(false)
    iconSp333:setPosition(ccp(iconSp3:getContentSize().width*0.5,iconSp3:getContentSize().height*0.5))
    iconSp3:addChild(iconSp333,2)

    self.iconSpEffTb={iconSp11,iconSp111,iconSp22,iconSp222,iconSp33,iconSp333}
end

function acHeroelectionTab1:showAward(item)
    if item and SizeOfTable(item)>0 then
        local tips=""
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),item,nil,true,self.layerNum+1,nil,true,true,nil,true,nil,self.msgContent,nil,nil,nil,nil,nil,nil,nil,tips)
    end
end

function acHeroelectionTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
