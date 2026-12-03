require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2BidDialog"
require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2Tab1Dialog"
allianceWar2Dialog=commonDialog:new()

function allianceWar2Dialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.layerNum=layerNum
    self.recordNewsIcon=nil
    self.timerSprite1=nil
    self.timerSprite2=nil
    self.timerLb1=nil
    self.timerLb2=nil
    self.getTime=0
    base.pauseSync=true
    self.statusFlag=nil
    self.callbackNum=0
    self.callbackNum1=0
    self.callbackExpiredTime=0
    self.barWidth=186
    return nc
end

--设置或修改每个Tab页签
function allianceWar2Dialog:initTableView()
    G_AllianceWarDialogTb["allianceWar2Dialog"]=self
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.closeBtn:setPosition(ccp(10000,0))

    self:initHeader()
    self:initFunctionBar()
    self.tacticsBar = G_addWarTacticIcon(1,self.layerNum+1,self.bgLayer,6,0,G_VisibleSizeHeight - 200,-(self.layerNum-1)*20-6)--战术公告栏
end

function allianceWar2Dialog:initHeader()
    local backSprie=G_addSp(self.bgLayer, ccp(G_SW/2,G_SH), "allianceWarNew_vs.png", {anchorCcp=ccp(0.5,1)})
    self.backSprie=backSprie
    local bgWidth=backSprie:getContentSize().width
    local bgHeight=backSprie:getContentSize().height

    local endLabelBg = G_addScale9Sp(backSprie, ccp(G_SW*0.5, -60), "serverWar_title_bg.png", CCRect(38, 19, 1, 1), CCSizeMake(320, 36), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(endLabelBg, G_getC(endLabelBg), getlocal("allianceWar2_battleEnd"), 20, {anchorCcp=ccp(0.5, 0.5)})
    

    local timeStr="--:--:--"
    local timeBkg = G_addSp(backSprie, ccp(G_SW*0.5, 10), "allianceWarNew_timeBkg.png", {anchorCcp=ccp(0.5,1), noTouch=true} )
    self.timeLb = G_addLb(timeBkg, G_getC(timeBkg), timeStr, 20, {anchorCcp=ccp(0.5, 0.5)})

    local allianceBg1 = G_addScale9Sp(backSprie, ccp(0, bgHeight*0.5), "iconBg_blue.png", CCRect(10, 10, 1, 1), CCSizeMake(250, bgHeight), {anchorCcp=ccp(0,0.5), opacity=0})
    local redIcon = G_addSp(allianceBg1, ccp(10, bgHeight-10), "IconWarRedFlage.png", {anchorCcp=ccp(0,1), noTouch=true, scale=0.8} )

    local allianceBg2 = G_addScale9Sp(backSprie, ccp(bgWidth, bgHeight*0.5), "iconBg_blue.png", CCRect(10, 10, 1, 1), CCSizeMake(250, bgHeight), {anchorCcp=ccp(1,0.5), opacity=0})
    local blueIcon = G_addSp(allianceBg2, ccp(G_getW(allianceBg2)-10, bgHeight-10), "IconWarBlueFlage.png", {anchorCcp=ccp(1,1), noTouch=true, scale=0.8} )
    
    local fadeOut=CCTintTo:create(0.5,130,130,130)
    local fadeIn=CCTintTo:create(0.5,255,255,255)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    local repeatForever=CCRepeatForever:create(seq)
    if allianceWar2VoApi.targetState==1 then
        redIcon:runAction(repeatForever)
    elseif allianceWar2VoApi.targetState==2 then
        blueIcon:runAction(repeatForever)
    end

    self:addProgram(allianceBg1,allianceBg2)

    local function callback(fn,data)
        if base:checkServerData(data)==true then
            allianceWar2VoApi:setInitFlag(1)
            allianceWar2VoApi:setCurHero(data)
            if self.playerTab1==nil then
                self.playerTab1=allianceWar2Tab1Dialog:new(self)
                self.layerTab1=self.playerTab1:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab1);
                self.layerTab1:setPosition(ccp(0,0))
                self.layerTab1:setVisible(true)
            else

            end
            G_isShowTip=true
        end
    end
    local status
    local cityID=allianceWar2VoApi:getTargetCity()
    if cityID then
        status=allianceWar2VoApi:getStatus(cityID)
    end
    self.statusFlag=status
    if status and status==30 then
        local initFlag=nil
        if allianceWar2VoApi:getInitFlag()==-1 then
            initFlag=true
        end
        socketHelper:alliancewarnewGet(allianceWar2VoApi:getTargetCity(),initFlag,callback)
    else
        if self.playerTab1==nil then
            self.playerTab1=allianceWar2Tab1Dialog:new(self)
            self.layerTab1=self.playerTab1:init(self.layerNum)
            self.bgLayer:addChild(self.layerTab1);
            self.layerTab1:setPosition(ccp(0,0))
            self.layerTab1:setVisible(true)
        end
    end

    self:tick()
end

function allianceWar2Dialog:initFunctionBar()
    local function onBufferChange(event,data)
        self:tipSpIsVisible(data)
    end
    self.bufferChangeListener=onBufferChange
    eventDispatcher:addEventListener("allianceWar2.bufferChange",onBufferChange)



    self.functionBarHeight=100
    local function nilFunc()
    end
    local functionBarBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWarNew_btnBkg.png",CCRect(20,20,10,10),nilFunc)
    functionBarBg:setTouchPriority(-(self.layerNum-1)*20-7)
    functionBarBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.functionBarHeight))
    functionBarBg:setAnchorPoint(ccp(0.5,0))
    functionBarBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(functionBarBg,5)

    local bgWidth=functionBarBg:getContentSize().width-(self.functionBarHeight+30)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if (battleScene and battleScene.isBattleing==true) then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function onConfirm()
            self:close()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("allianceWar2_quit_battle"),nil,self.layerNum+1)
    end

    local returnItem=GetButtonItem("allianceWarNew_btn_back.png","allianceWarNew_btn_back.png","allianceWarNew_btn_back.png",close,nil,nil,nil)
    local returnBtn=CCMenu:createWithItem(returnItem)
    returnBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    returnBtn:setPosition(ccp(G_SW-47,self.functionBarHeight/2))
    functionBarBg:addChild(returnBtn,5)

    local function onSetTroops()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if (battleScene and battleScene.isBattleing==true) then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        allianceWar2VoApi:showTroopsDialog(self.layerNum+1)
    end
    local setTroopsItem=GetButtonItem("allianceWarNew_btn_troops.png","allianceWarNew_btn_troops.png","allianceWarNew_btn_troops.png",onSetTroops,nil,nil,nil)
    local setTroopsBtn=CCMenu:createWithItem(setTroopsItem)
    setTroopsBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    setTroopsBtn:setPosition(ccp(bgWidth/8,self.functionBarHeight/2 + 10))
    functionBarBg:addChild(setTroopsBtn)
    local setTroopsLb=GetTTFLabelWrap(getlocal("fleetInfoTitle2"),G_getLS(22,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    setTroopsLb:setColor(ccc3(173,148,113))
    setTroopsLb:setPosition(ccp(bgWidth/8,20))
    functionBarBg:addChild(setTroopsLb)
    self.troopAlert=CCSprite:createWithSpriteFrameName("IconTip.png")
    self.troopAlert:setAnchorPoint(CCPointMake(1,0.5))
    self.troopAlert:setPosition(ccp(G_VisibleSizeWidth/8 + 40,self.functionBarHeight/2 + 30))
    self.troopAlert:setTag(801)
    functionBarBg:addChild(self.troopAlert)
    self.troopAlert:setVisible(false)

    G_addSp(setTroopsItem, ccp(105, 36), "allianceWarNew_btnLine.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

    local function onBuff()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if (battleScene and battleScene.isBattleing==true) then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        allianceWar2VoApi:showBufferDialog(self.layerNum+1)
    end
    local buffItem=GetButtonItem("allianceWarNew_btn_tech.png","allianceWarNew_btn_tech.png","allianceWarNew_btn_tech.png",onBuff,nil,nil,nil)
    local buffBtn=CCMenu:createWithItem(buffItem)
    buffBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    buffBtn:setPosition(ccp(bgWidth/8*3,self.functionBarHeight/2 + 10))
    functionBarBg:addChild(buffBtn)
    local buffLb=GetTTFLabelWrap(getlocal("alliance_skill"),G_getLS(22,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    buffLb:setColor(ccc3(173,148,113))
    buffLb:setPosition(ccp(bgWidth/8*3,20))
    functionBarBg:addChild(buffLb)

    self.tipSp=CCSprite:createWithSpriteFrameName("IconTip.png")
    self.tipSp:setAnchorPoint(CCPointMake(1,0.5))
    self.tipSp:setPosition(ccp(buffItem:getContentSize().width+10,buffItem:getContentSize().height-23))
    -- self.tipSp:setVisible(false)
    buffItem:addChild(self.tipSp)

    G_addSp(buffItem, ccp(105, 36), "allianceWarNew_btnLine.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
    
    self:tipSpIsVisible()

    local function onReport()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if (battleScene and battleScene.isBattleing==true) then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        allianceWar2VoApi:showRecordDialog(self.layerNum+1)
    end
    local reportItem=GetButtonItem("allianceWarNew_btn_report.png","allianceWarNew_btn_report.png","allianceWarNew_btn_report.png",onReport,nil,nil,nil)
    local reportBtn=CCMenu:createWithItem(reportItem)
    reportBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    reportBtn:setPosition(ccp(bgWidth/8*5,self.functionBarHeight/2 + 10))
    functionBarBg:addChild(reportBtn)
    local reportLb=GetTTFLabelWrap(getlocal("allianceWar_battleReport"),G_getLS(22,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    reportLb:setColor(ccc3(173,148,113))
    reportLb:setPosition(ccp(bgWidth/8*5,20))
    functionBarBg:addChild(reportLb)

    G_addSp(reportItem, ccp(105, 36), "allianceWarNew_btnLine.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

    local function onGift()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if (battleScene and battleScene.isBattleing==true) then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        local resultcityID=allianceWar2VoApi:getTargetCity()
        local selectedCityData=allianceWar2VoApi:getCityDataByID(resultcityID)
        local type=allianceWar2Cfg.city[resultcityID].type
        allianceWar2VoApi:showRewardDialog(self.layerNum+1,selectedCityData,type)
        -- localWarVoApi:showHelpDialog(self.layerNum+1)
    end
    local giftItem=GetButtonItem("allianceWarNew_btn_reward.png","allianceWarNew_btn_reward.png","allianceWarNew_btn_reward.png",onGift,nil,nil,nil)
    local giftBtn=CCMenu:createWithItem(giftItem)
    giftBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    giftBtn:setPosition(ccp(bgWidth/8*7,self.functionBarHeight/2 + 10))
    functionBarBg:addChild(giftBtn)
    local helpLb=GetTTFLabelWrap(getlocal("local_war_help_title9"),G_getLS(22,20),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    helpLb:setColor(ccc3(173,148,113))
    helpLb:setPosition(ccp(bgWidth/8*7,20))
    functionBarBg:addChild(helpLb)
end

function allianceWar2Dialog:tipSpIsVisible()
    if self.tipSp then
        self.tipSp:setVisible(allianceWar2VoApi.tipFlag)
    end
end


function allianceWar2Dialog:setPoint()
    local pointTb = allianceWar2VoApi:getPoint()
    if pointTb~=nil then
        local barWidth=250
        if pointTb[1] and self.timerSprite1 then
            local point=pointTb[1]
            local per1=math.min(point/allianceWar2Cfg.winPointMax, 1)
            local pro1 = self.timerSprite1
            pro1:setScaleX(per1)

            local label=pro1:getParent():getChildByTag(1001)
            if label then
                label=tolua.cast(label,"CCLabelTTF")
                if label then
                    label:setString(point)
                end
            else
                label = G_addLb(pro1:getParent(), ccp(110, G_getPy(pro1)+G_getH(pro1)*0.5), point, 20, {anchorCcp=ccp(0.5,0.5), childNum=3, tag=1001})
            end
        end
        if pointTb[2] and self.timerSprite2 then
            local point=pointTb[2]
            local per2=math.min(point/allianceWar2Cfg.winPointMax, 1)
            local pro2=self.timerSprite2
            pro2:setScaleX(per2)

            local label2=pro2:getParent():getChildByTag(1002)
            if label2 then
                label2=tolua.cast(label2,"CCLabelTTF")
                if label2 then
                    label2:setString(point)
                end
            else
                label2 = G_addLb(pro2:getParent(), ccp(G_getPx(pro2)-self.barWidth*0.5, G_getPy(pro2)+G_getH(pro2)*0.5), point, 20, {anchorCcp=ccp(0.5,0.5), childNum=3, tag=1002})
            end
        end
    end
end

function allianceWar2Dialog:addProgram(leftBg,rightBg)
    if leftBg==nil or rightBg==nil then
        do return end
    end

    self.timerSprite1 = G_addSp(leftBg, ccp(13, 23), "allianceWarNew_proRed.png", {anchorCcp=ccp(0,0), noTouch=true, childNum=2, tag=101} )
    local loadingBk = G_addSp(leftBg, ccp(10, 20), "allianceWarNew_proBkg.png", {anchorCcp=ccp(0,0), noTouch=true, childNum=1, tag=102} )

    self.timerSprite2 = G_addSp(rightBg, ccp(G_getW(rightBg)-13, 23), "allianceWarNew_proBlue.png", {anchorCcp=ccp(1,0), noTouch=true, childNum=2, tag=103} )
    local loadingBk = G_addSp(rightBg, ccp(G_getW(rightBg)-10, 20), "allianceWarNew_proBkg.png", {anchorCcp=ccp(1,0), noTouch=true, childNum=1, tag=104} )

    local pointTb = allianceWar2VoApi:getPoint()
    if pointTb~=nil then
        local per1=pointTb[1]/allianceWar2Cfg.winPointMax
        local per2=pointTb[2]/allianceWar2Cfg.winPointMax
        self.timerSprite1:setScaleX(math.min(per1, 1))
        self.timerSprite2:setScaleX(math.min(per2, 1))
    end

    local nameTb=allianceWar2VoApi:getAllianceNameTb()
    local name1=""
    if nameTb and nameTb[1] and nameTb[1].name then
        name1=nameTb[1].name
    end
    local namePosY = 18
    local nameFontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        nameFontSize = 22
    end
    local nameLb1=G_addWrapLb(leftBg, ccp(66, G_getH(leftBg)-10), name1, 20, 200, {anchorCcp=ccp(0, 1), fColor=G_ColorRed})

    local name2=""
    if nameTb and nameTb[2] and nameTb[2].name then
        name2=nameTb[2].name
    end
    local nameLb2=G_addWrapLb(rightBg, ccp(G_getW(rightBg)-66, G_getH(rightBg)-10), name2, G_getLS(20,18), 200, {anchorCcp=ccp(1, 1), fColor=G_ColorBlue, lbType="right"})
    
    self.redPointLb=G_addWrapLb(leftBg, ccp(66, G_getH(leftBg)-32), getlocal("allianceWar2_per_point",{0}), G_getLS(20,16), 200, {anchorCcp=ccp(0, 1)})
    self.bluePointLb=G_addWrapLb(rightBg, ccp(G_getW(rightBg)-66, G_getH(rightBg)-32), getlocal("allianceWar2_per_point",{0}), G_getLS(20,16), 200, {anchorCcp=ccp(1, 1), lbType="right"})
    
end

function allianceWar2Dialog:tick()
    if self.tacticsBar then
        G_updateWarTacticIcon(self.tacticsBar,1)
    end
    if allianceWar2VoApi:getIsShowResult()==true then
        allianceWar2VoApi:setIsShowResult(false)
        allianceWar2VoApi:showResultDialog()
    end

    local status
    local cityID=allianceWar2VoApi:getTargetCity()
    if cityID then
        status=allianceWar2VoApi:getStatus(cityID)
    end
    
    if status==nil then
        do return end
    end
    if status<20 then
        do return end
    end
    if self.callbackNum==nil then
        self.callbackNum=0
    end
    if status and status==30 and self.statusFlag~=status and self.callbackNum<5 then
        local function callback(fn,data)
            if base:checkServerData(data)==true then
                allianceWar2VoApi:setInitFlag(1)
                allianceWar2VoApi:setCurHero(data) 
                self.statusFlag=status
                self.callbackNum=0
                if self.playerTab1==nil then
                    self.playerTab1=allianceWar2Tab1Dialog:new(self)
                    self.layerTab1=self.playerTab1:init(self.layerNum)
                    self.bgLayer:addChild(self.layerTab1);
                    self.layerTab1:setPosition(ccp(0,0))
                    self.layerTab1:setVisible(true)
                end
            end
        end
        local initFlag=nil
        if allianceWar2VoApi:getInitFlag()==-1 then
            initFlag=true
        end
        socketHelper:alliancewarnewGet(allianceWar2VoApi:getTargetCity(),initFlag,callback)
        self.callbackNum=self.callbackNum+1
        do return end
    end

    if self.troopAlert then
        local hasSetTroops=allianceWar2VoApi:isHasSetFleet()
        if(hasSetTroops==false)then
            self.troopAlert:setVisible(true)
        else
            self.troopAlert:setVisible(false)
        end
    end

    if self and self.playerTab1 and self.playerTab1.tick then
        self.playerTab1:tick()
    end


    if status<30 then
        do return end
    end

    if self.backSprie and self.timeLb then
        local cdTime=allianceWar2VoApi:getLeftWarTime()
        if cdTime<=0 then
            cdTime=0
        end
        self.timeLb:setString(G_getTimeStr(cdTime))
    end

    local perPointTb=allianceWar2VoApi:getPerPoint()
    if self.redPointLb then
        if perPointTb and perPointTb[1] then
            self.redPointLb:setString(getlocal("allianceWar2_per_point",{perPointTb[1]}))
        end
    end
    if self.bluePointLb then
        if perPointTb and perPointTb[2] then
            self.bluePointLb:setString(getlocal("allianceWar2_per_point",{perPointTb[2]}))
        end
    end
    
    self:setPoint()

    if allianceWar2VoApi.targetCity then
        local targetCity=allianceWar2VoApi.targetCity
        local isInWar = allianceWar2VoApi:getStatus(targetCity)
        local pointTb = allianceWar2VoApi:getPoint()
        if allianceWar2VoApi:getIsEnd()==false then
            if (isInWar>30 or (pointTb and ((pointTb[1] and pointTb[1]>=allianceWar2Cfg.winPointMax) or (pointTb[2] and pointTb[2]>=allianceWar2Cfg.winPointMax)))) and base.serverTime>self.callbackExpiredTime and self.callbackNum1<=3 then
                local function callback()
                    if self and self.close then
                        self:close()
                    end
                end
                allianceWar2VoApi:endBattle(callback)
                self.callbackNum1=self.callbackNum1+1
                self.callbackExpiredTime=base.serverTime+5
                if self.callbackNum1==3 then
                    allianceWar2VoApi:setIsEnd(true)
                    if self and self.close then
                        self:close()
                    end
                end
            end
        end
    end

end

function allianceWar2Dialog:dispose()
    eventDispatcher:removeEventListener("allianceWar2.bufferChange",self.bufferChangeListener)
    self.tacticsBar = nil
    self.recordNewsIcon=nil
    self.callbackNum=0
    self.callbackNum1=0
    self.callbackExpiredTime=0
    self=nil
    base.pauseSync=false
    G_isShowTip=false
    G_AllianceWarDialogTb["allianceWar2Dialog"]=nil    
end




