acShootTab1=commonDialog:new()

function acShootTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.award={}
    self.ships={}
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")

    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local originPosX,originPosY = G_VisibleSizeWidth/2,G_VisibleSizeHeight-310-250-yPosOffset/2
    self.pos = {
        {originPosX-65,originPosY+30},
        {originPosX+90,originPosY-50},
        {originPosX-115,originPosY+145},
        {originPosX,originPosY+85},
        {originPosX+105,originPosY+35},
        {originPosX+220,originPosY-30},
        {originPosX-200,originPosY-10},
        {originPosX+35,originPosY+155},
        {originPosX+140,originPosY+100},
        {originPosX+245,originPosY+50},
        {originPosX+110,originPosY-140},
        {originPosX+227,originPosY+150},
    }

    return nc
end 

function acShootTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acShootTab1:initView()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            for i=1,10 do
                for j=1,4 do
                    local sp = tolua.cast(self.bgLayer:getChildByTag(10000+i+j),"CCSprite")
                    if(sp)then
                        sp:removeFromParentAndCleanup(true)
                    end
                end
            end

            G_showRewardTip(self.award,true)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}

            self:initShips(1)
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    local function bgClick( ... )
        -- body
    end
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    backSprite:setContentSize(CCSizeMake(590,146))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160-yPosOffset/4))
    self.bgLayer:addChild(backSprite)

    local acVo=acShootVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t5)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-195-yPosOffset/4))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(520,75),getlocal("activity_shoot_desc"),G_t4,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60,G_VisibleSizeHeight-285-yPosOffset/4))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)

        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acShootVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr={" ",getlocal("sh_activity_shoot_notice4")," ",getlocal("sh_activity_shoot_notice3")," ",getlocal("sh_activity_shoot_notice2",{reward.name})," ",getlocal("sh_activity_shoot_notice1",{reward.name})," "}
        else
            tabStr={" ",getlocal("activity_shoot_notice3")," ",getlocal("activity_shoot_notice2")," ",getlocal("activity_shoot_notice1")," "}
        end
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-60,G_VisibleSizeHeight-200+10-yPosOffset/4))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local function clickBoxHandler()
        G_showReward2(acVo.pool1,self.layerNum+1,CCSizeMake(600,650),true,getlocal("activity_shoot_award_title"..acVo.colorPool[1]),"",nil,nil,getlocal("activity_shoot_award_title"..acVo.colorPool[2]),acVo.pool2,getlocal("activity_shoot_award_title"..acVo.colorPool[3]),acVo.pool3)
    end
    local boxSp=LuaCCSprite:createWithSpriteFrameName("giftBox.png",clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setAnchorPoint(ccp(0.5,0))
    boxSp:setPosition(G_VisibleSizeWidth-90,G_VisibleSizeHeight-760-yPosOffset/2)
    self.bgLayer:addChild(boxSp)
    boxSp:setScale(0.5)
    
    local awardLb=GetTTFLabel(getlocal("activity_bzdh_award"),G_getLS(20,16))
    awardLb:setAnchorPoint(ccp(0.5,1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)
    awardLb:setPosition(ccp(G_VisibleSizeWidth-90,G_VisibleSizeHeight-760-yPosOffset/2))

    local function clickLogHandler()
        local function getReportLogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        if v[3] and v[3]==1 then
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_shoot_one").."("..getlocal("activity_shoot_log",{v[4]})..")"
                            else
                                desc=getlocal("activity_shoot_one").."("..getlocal("activity_shoot_log",{v[4]})..")"
                            end
                        else
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_shoot_multi").."("..getlocal("activity_shoot_log",{v[4]})..")"
                            else
                                desc=getlocal("activity_shoot_multi").."("..getlocal("activity_shoot_log",{v[4]})..")"
                            end
                        end
                        reward={}
                        if v[5] then
                            table.insert(reward,FormatItem(v[5][1])[1])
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
        socketHelper:shoot_getReportLog(getReportLogCallback)
    end
    local logSp=LuaCCSprite:createWithSpriteFrameName("acCollect_history.png",clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5,0))
    logSp:setPosition(77,G_VisibleSizeHeight-400-yPosOffset/2)
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("activity_bzdh_log"),20)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb)
    logLb:setPosition(ccp(77,G_VisibleSizeHeight-400-yPosOffset/2))

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165,G_VisibleSizeHeight-832-yPosOffset*3/4))
    
    local oneCostLb=GetTTFLabel(tostring(acVo.cost1),22)
    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165,G_VisibleSizeHeight-832-yPosOffset*3/4))
    self.oneCostLb=oneCostLb

    local function oneCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function shootLottery()
            local free = 0
            if(acShootVoApi:isFree()==true)then
                free = 1
            end
            local function shootLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"shootLotteryCallback")
                if ret==true then
                    acShootVoApi:daDian(1)
                    acVo:updateSpecialData(sData.data.shoot)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.shoot.hReward then
                        local rd=FormatItem(sData.data.shoot.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.shoot.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        if obj.type=="h" then
                            heroVoApi:addSoul(obj.key,tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                    end
                    
                    if(free==0)then
                        playerVoApi:setGems(playerVoApi:getGems()-acVo.cost1)
                    end

                    local function callback( ... )
                        G_showRewardTip(self.award,true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end

                    self:play(1,sData.data.shoot.target,sData.data.shoot.reward,callback)
                end
            end
            socketHelper:shoot_lottery(free,1,shootLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            shootLottery()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acShootVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end  
    local oneCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",oneCost,6,getlocal("activity_shoot_one"),22,7)
    oneCostBtn:setAnchorPoint(ccp(0.5,0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn=oneCostBtn
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(170,G_VisibleSizeHeight-895-yPosOffset*3/4))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset*3/4))
    
    local tenCostLb=GetTTFLabel(tostring(acVo.cost2),22)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset*3/4))
    self.tenCostLb=tenCostLb

    local function multiCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function shootLottery()
            local function shootLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"shootLotteryCallback")
                if ret==true then
                    acShootVoApi:daDian(2)
                    acVo:updateSpecialData(sData.data.shoot)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.shoot.hReward then
                        local rd=FormatItem(sData.data.shoot.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.shoot.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        if obj.type=="h" then
                            heroVoApi:addSoul(obj.key,tonumber(obj.num))
                        else
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                    end

                    playerVoApi:setGems(playerVoApi:getGems()-acVo.cost2)
                    
                    local function finalCallback( ... )
                        G_showRewardTip(self.award,true)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end

                    self:play(10,sData.data.shoot.target,sData.data.shoot.reward,finalCallback)
                end
            end
            local free = 0
            if(acShootVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:shoot_lottery(free,10,shootLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            shootLottery()
        end

        local acVo=acShootVoApi:getAcVo()
        if acShootVoApi:isFree()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_Gqlh_has_free"),30)
            do return end
        end

        if playerVo.gems<tonumber(acVo.cost2) then
            local num=tonumber(acVo.cost2)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost2),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end
    local multiCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",multiCost,8,getlocal("activity_shoot_multi"),22,9)
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(480,G_VisibleSizeHeight-895-yPosOffset*3/4))
    self.bgLayer:addChild(multiCostMenu)
    -------------------------------------------------------------------
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acJzxlBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-310-yPosOffset/2)
    bg:setScaleY(500/bg:getContentSize().height)
    self.bgLayer:addChild(bg,-1)

    -------------------------------------------------------------------

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acShootVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb=GetTTFLabel(getlocal("sh_activity_shoot_shenHeDesc",{reward.name}),20)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-944-yPosOffset+13))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_shoot_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_shoot_multi"))

        oneGemsSp:setPositionY(oneGemsSp:getPositionY()+8)
        oneCostLb:setPositionY(oneCostLb:getPositionY()+8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY()+8)
        tenCostLb:setPositionY(tenCostLb:getPositionY()+8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY()+13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY()+13)
    end

    local pic = tankCfg[10004].iconBig
    local shipSp=CCSprite:createWithSpriteFrameName(pic)
    shipSp:setPosition(ccp(G_VisibleSizeWidth/2-100-100+50,G_VisibleSizeHeight-310-250-200+50-yPosOffset/2))
    shipSp:setScale(0.4)
    shipSp:setFlipX(true)
    self.bgLayer:addChild(shipSp,1)
    self.ship = shipSp

    local mzArr=CCArray:create()
    local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
    for kk=1,10 do
        local nameStr="newBoatDie_wave_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        mzArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(mzArr)
    animation:setDelayPerUnit(0.08)
    local animate=CCAnimate:create(animation)
    wave1:runAction(CCRepeatForever:create(animate))
    wave1:setAnchorPoint(ccp(0.5,0.5))
    wave1:setScale(1/0.4*2)
    wave1:setPosition(ccp(shipSp:getContentSize().width/2,shipSp:getContentSize().height/2))
    shipSp:addChild(wave1,-1)

    self:updateUI()
    self:initShips(1)
end

function acShootTab1:play(num,allTarget,reward,playCallback)
    local hit = {1,2,3,4,5,6,7,8,9,10}
    hit=self:shuffle(hit)
    self:initShips(2,allTarget)
    local flyTime = 0.4
    local intervalTime = 0.5

    local firstIdx = 1
    if(num==1)then
        firstIdx = math.random(#allTarget)
        while(allTarget[firstIdx]~=allTarget[1])do
            firstIdx = math.random(#allTarget)
        end
    end

    local pos=self.pos
    for i=1,num do
        local target = hit[i]
        if(num==1)then
            target = firstIdx
        end
        -- 发射
        local boomFrameName="newFire1_1.png"
        local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
        boomSp:setAnchorPoint(ccp(0.5,0.5))
        boomSp:setPosition(self.ship:getPositionX()+40,self.ship:getPositionY()+20)
        self.bgLayer:addChild(boomSp,3)
        boomSp:setFlipX(true)
        boomSp:setVisible(false)
        boomSp:setTag(10000+i+1)

        local  boomArr=CCArray:create()
        for kk=1,20 do
            local nameStr="newFire1_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            boomArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(boomArr)
        animation:setDelayPerUnit(0.08)
        local animate1=CCAnimate:create(animation)
        -- boomSp:runAction(animate1)

        local function callback()
            boomSp:removeFromParentAndCleanup(true)
        end
        local function setVisible()
            boomSp:setVisible(true)
        end
        local acArr=CCArray:create()
        local delay1=CCDelayTime:create(intervalTime*(i-1))
        acArr:addObject(delay1)
        local delay1=CCDelayTime:create(1)
        acArr:addObject(delay1)
        local callFunc2=CCCallFuncN:create(setVisible)
        acArr:addObject(callFunc2)
        acArr:addObject(animate1)
        local delay2=CCDelayTime:create(0.08*20)
        acArr:addObject(delay2)
        local callFunc1=CCCallFuncN:create(callback)
        acArr:addObject(callFunc1)
        local seq=CCSequence:create(acArr)
        boomSp:runAction(seq)

        -- 飞炮弹
        local boomFrameName="paodan.png"
        local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
        boomSp:setAnchorPoint(ccp(0.5,0.5))
        boomSp:setPosition(self.ship:getPositionX()+30,self.ship:getPositionY()+30)
        self.bgLayer:addChild(boomSp,3)
        boomSp:setVisible(false)
        boomSp:setRotation(-45)
        boomSp:setTag(10000+i+2)

        local function callback()
            boomSp:removeFromParentAndCleanup(true)
        end
        local function setVisible()
            boomSp:setVisible(true)
        end
        local acArr=CCArray:create()
        local delay=CCDelayTime:create(intervalTime*(i-1))
        acArr:addObject(delay)
        local delay1=CCDelayTime:create(1)
        acArr:addObject(delay1)
        local callFunc2=CCCallFuncN:create(setVisible)
        acArr:addObject(callFunc2)
        local delay1=CCMoveTo:create(flyTime,ccp(pos[target][1],pos[target][2]+20))
        acArr:addObject(delay1)
        local callFunc1=CCCallFuncN:create(callback)
        acArr:addObject(callFunc1)
        local seq=CCSequence:create(acArr)
        boomSp:runAction(seq)

        -- 目标爆炸
        local boomFrameName="newDestory2_1.png"
        local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
        boomSp:setAnchorPoint(ccp(0.5,0.5))
        boomSp:setPosition(pos[target][1],pos[target][2]+40)
        self.bgLayer:addChild(boomSp,3)
        boomSp:setFlipX(true)
        boomSp:setVisible(false)
        boomSp:setTag(10000+i+3)

        local  boomArr=CCArray:create()
        for kk=1,27 do
            local nameStr="newDestory2_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            boomArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(boomArr)
        animation:setDelayPerUnit(0.08)
        local animate1=CCAnimate:create(animation)
        -- boomSp:runAction(animate1)

        local function callback()
            boomSp:removeFromParentAndCleanup(true)
        end
        local function setVisible()
            boomSp:setVisible(true)
        end
        local acArr=CCArray:create()
        local delay=CCDelayTime:create(intervalTime*(i-1))
        acArr:addObject(delay)
        local delay1=CCDelayTime:create(1)
        acArr:addObject(delay1)
        local delay1=CCDelayTime:create(flyTime)
        acArr:addObject(delay1)
        local callFunc2=CCCallFuncN:create(setVisible)
        acArr:addObject(callFunc2)
        acArr:addObject(animate1)
        local delay2=CCDelayTime:create(0.08*27)
        acArr:addObject(delay2)
        local callFunc1=CCCallFuncN:create(callback)
        acArr:addObject(callFunc1)
        local seq=CCSequence:create(acArr)
        boomSp:runAction(seq)

        -- 目标变成废墟
        local function setRuins()
            self.ships[target]:removeFromParentAndCleanup(true)

            local shipSp=CCSprite:createWithSpriteFrameName("newBoatDie2.png")
            shipSp:setPosition(ccp(pos[target][1],pos[target][2]))
            shipSp:setScale(0.8)
            self.bgLayer:addChild(shipSp,1)
            self.ships[target] = shipSp
        end
        local acArr=CCArray:create()
        local delay=CCDelayTime:create(intervalTime*(i-1))
        acArr:addObject(delay)
        local delay1=CCDelayTime:create(1)
        acArr:addObject(delay1)
        local delay1=CCDelayTime:create(flyTime+0.08*1)
        acArr:addObject(delay1)
        local callFunc2=CCCallFuncN:create(setRuins)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        boomSp:runAction(seq)

        -- 图标出现
        -- local boomFrameName=FormatItem(reward[i])[1].pic
        -- local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
        local boomSp = G_getItemIcon(FormatItem(reward[i])[1],50,false)
        boomSp:setAnchorPoint(ccp(0.5,0.5))
        boomSp:setPosition(pos[target][1],pos[target][2]+10)
        self.bgLayer:addChild(boomSp,3)
        -- boomSp:setScale(50/boomSp:getContentSize().width)
        boomSp:setVisible(false)
        boomSp:setTag(10000+i+4)

        local function callback()
            boomSp:removeFromParentAndCleanup(true)
            if(playCallback and num==i)then
                playCallback()
                self:initShips(1)
            end
        end
        local function setVisible()
            boomSp:setVisible(true)
        end
        local acArr=CCArray:create()
        local delay=CCDelayTime:create(intervalTime*(i-1))
        acArr:addObject(delay)
        local delay1=CCDelayTime:create(1)
        acArr:addObject(delay1)
        local delay1=CCDelayTime:create(flyTime+0.08*10)
        acArr:addObject(delay1)
        local callFunc1=CCCallFuncN:create(setVisible)
        acArr:addObject(callFunc1)
        local move = CCMoveBy:create(1,CCPointMake(0,20))
        acArr:addObject(move)
        local fade = CCFadeOut:create(0.5)
        acArr:addObject(fade)
        local callFunc2=CCCallFuncN:create(callback)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        boomSp:runAction(seq)
    end
end

function acShootTab1:shuffle(t)
    if type(t)~="table" then
        return 
    end
    local l=#t
    local tab={}
    local index=1
    while #t~=0 do
        local n=math.random(0,#t)
        if t[n]~=nil then
            tab[index]=t[n]
            table.remove(t,n)
            index=index+1
        end
    end
    return tab
end

-- type 1靶子 2船
function acShootTab1:initShips(type,target)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    for i=1,12 do
        if(self.ships[i])then
            self.ships[i]:removeFromParentAndCleanup(true)
        end
    end

    local ships={10013,10023,10003,10043,10013,10023,10003,10043,10013,10023,10003,10043,}
    ships=self:shuffle(ships)

    local pos=self.pos
    for i=1,#ships do
        local pic,shipSp
        if(type==1)then
            pic = "acShoot_target.png"
            shipSp=CCSprite:createWithSpriteFrameName(pic)

            local moveUp = CCMoveBy:create(5,ccp(0,5))
            local moveDown = CCMoveBy:create(5,ccp(0,-5))
            local seq=CCSequence:createWithTwoActions(moveUp,moveDown)
            local repeatRotate = CCRepeatForever:create(seq)
            shipSp:runAction(repeatRotate)
        else
            pic = tankCfg[ships[i]].iconBig
            shipSp=CCSprite:createWithSpriteFrameName(pic)
            shipSp:setScale(0.3)
            shipSp:setFlipX(true)

            local sign=CCSprite:createWithSpriteFrameName("acShoot_sign".. target[i] ..".png")
            sign:setAnchorPoint(ccp(0.5,0.5))
            sign:setPosition(shipSp:getContentSize().width/2,shipSp:getContentSize().height/2-10)
            sign:setScale(1/0.35)
            shipSp:addChild(sign,-1)

            local scaleto = CCScaleTo:create(0.5,1/0.35+0.1)
            local scaleBack = CCScaleTo:create(0.5,1/0.35-0.1)
            local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
            local repeatRotate = CCRepeatForever:create(seq)
            sign:runAction(repeatRotate)
        end
        shipSp:setPosition(ccp(pos[i][1],pos[i][2]))
        self.bgLayer:addChild(shipSp,1)
        self.ships[i]=shipSp
    end
end

function acShootTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local acVo = acShootVoApi:getAcVo()

    if(acShootVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acShootTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end