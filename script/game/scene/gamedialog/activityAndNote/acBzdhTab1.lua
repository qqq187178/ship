acBzdhTab1=commonDialog:new()

function acBzdhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.award={}

    self.goalMedal = {}
    self.showMedal = {}
    self.showMedalLight={}
    self.showMedalNo={}

    return nc
end 

function acBzdhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initView()
    return self.bgLayer
end

function acBzdhTab1:initView()
    -- self.panelLineBg:setVisible(false)
    local acVo=acBzdhVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acBzdh_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    -- xxBkg:setScaleX(600/xxBkg:getContentSize().width)
    -- xxBkg:setScaleY((xxBkg:getContentSize().height+yPosOffset)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-160-120-yPosOffset/2))
    self.bgLayer:addChild(xxBkg)

    -- local lineUp=CCSprite:createWithSpriteFrameName("acBzdh_line.png")
    -- lineUp:setAnchorPoint(ccp(0.5,0.5))
    -- self.bgLayer:addChild(lineUp)
    -- lineUp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-273-yPosOffset/2))

    -- local lineBottom=CCSprite:createWithSpriteFrameName("acBzdh_line.png")
    -- lineBottom:setAnchorPoint(ccp(0.5,0.5))
    -- self.bgLayer:addChild(lineBottom)
    -- lineBottom:setPosition(ccp(G_VisibleSizeWidth/2,xxBkg:getPositionY()-xxBkg:getContentSize().height))

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            self.bgLayer:stopAllActions()

            local posGoalX,posGoalY=G_VisibleSizeWidth-70,G_VisibleSizeHeight-460-20-yPosOffset/2
            local acVo=acBzdhVoApi:getAcVo()
            for i=1,3 do
                self.showMedal[i]:stopAllActions()
                if(self.goalMedal[i])then
                    self.goalMedal[i]:removeFromParentAndCleanup(true)
                end

                local goal=CCSprite:createWithSpriteFrameName("acBzdh_medal".. acVo.target[1][i] ..".png")
                goal:setScale(0.65)
                goal:setPosition(ccp(posGoalX,posGoalY-(i-1)*goal:getContentSize().height*0.65))
                self.bgLayer:addChild(goal)
                self.goalMedal[i]=goal

                self.showMedalLight[i]:setVisible(false)
                self.showMedalNo[i]:setVisible(false) 
            end

            G_showRewardTip(self.award,true)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}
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
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),bgClick)
    backSprite:setContentSize(CCSizeMake(590,120+yPosOffset/4))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-105-55-yPosOffset/4+yPosOffset/8))
    self.bgLayer:addChild(backSprite)

    local acVo=acBzdhVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t15)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-105-80-yPosOffset/4))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(480,50),getlocal("activity_bzdh_desc"),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(45,G_VisibleSizeHeight-178-80-yPosOffset/4))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(254,246,206))

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acBzdhVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr={" ",getlocal("sh_activity_bzdh_notice4")," ",getlocal("sh_activity_bzdh_notice3")," ",getlocal("sh_activity_bzdh_notice2",{reward.name})," ",getlocal("sh_activity_bzdh_notice1",{reward.name})," "}
        else
            tabStr={" ",getlocal("activity_bzdh_notice3")," ",getlocal("activity_bzdh_notice2")," ",getlocal("activity_bzdh_notice1")," "}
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
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-69,G_VisibleSizeHeight-130-80-yPosOffset/4))
    self.bgLayer:addChild(menuDesc)

    local function clickBoxHandler()
        G_showReward2(acVo.rewardTb.basePool,self.layerNum+1,CCSizeMake(600,650),true,getlocal("activity_bzdh_award_title1"),"",nil,nil,getlocal("activity_bzdh_award_title2"),acVo.rewardTb.pool_g1,getlocal("activity_bzdh_award_title3"),acVo.rewardTb.pool_g2,getlocal("activity_bzdh_award_title4"),acVo.rewardTb.pool_g3,getlocal("activity_bzdh_award_title5"),acVo.rewardTb.pool_g4,getlocal("activity_bzdh_award_title6"),acVo.rewardTb.pool_g5,2)
    end
    local boxSp=LuaCCSprite:createWithSpriteFrameName("giftBox.png",clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setAnchorPoint(ccp(0.5,0))
    boxSp:setPosition(570,G_VisibleSizeHeight-293-80+10-yPosOffset/2)
    self.bgLayer:addChild(boxSp)
    boxSp:setScale(0.5)
    
    local awardLb=GetTTFLabel(getlocal("activity_bzdh_award"),20)
    awardLb:setAnchorPoint(ccp(1,1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)
    awardLb:setPosition(ccp(600,G_VisibleSizeHeight-293-80+10-yPosOffset/2))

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
                                desc=getlocal("sh_activity_bzdh_one")--.."("..getlocal("activity_bzdh_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_bzdh_one")--.."("..getlocal("activity_bzdh_big_reward_num",{v[5]})..")"
                            end
                        else
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_bzdh_multi")--.."("..getlocal("activity_bzdh_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_bzdh_multi")--.."("..getlocal("activity_bzdh_big_reward_num",{v[5]})..")"
                            end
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
        socketHelper:bzdh_getReportLog(getReportLogCallback)
    end
    local logSp=LuaCCSprite:createWithSpriteFrameName("acCollect_history.png",clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5,0))
    logSp:setPosition(85,G_VisibleSizeHeight-293-80+10-yPosOffset/2)
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("activity_bzdh_log"),20)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb)
    logLb:setPosition(ccp(85,G_VisibleSizeHeight-293-80+10-yPosOffset/2))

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

        local function bzdhLottery()
            local free = 0
            if(acBzdhVoApi:isFree()==true)then
                free = 1
            end
            local function bzdhLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"bzdhLotteryCallback")
                if ret==true then
                    local target = acVo.target[1]
                    acVo:updateSpecialData(sData.data.bzdh)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.bzdh.hReward then
                        local rd=FormatItem(sData.data.bzdh.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.bzdh.reward) do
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

                    self:play(sData.data.bzdh.get[1],target,callback,acVo.target[1])
                end
            end
            socketHelper:bzdh_lottery(free,1,bzdhLotteryCallback)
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
            bzdhLottery()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acBzdhVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end  
    local oneCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",oneCost,6,getlocal("activity_bzdh_one"),22,7)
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

        local function bzdhLottery()
            local function bzdhLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"bzdhLotteryCallback")
                if ret==true then
                    local target = acVo.target[1]
                    acVo:updateSpecialData(sData.data.bzdh)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.bzdh.hReward then
                        local rd=FormatItem(sData.data.bzdh.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.bzdh.reward) do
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

                    local leftTime = 10
                    local curGetIdx = 1
                    local curTargetIdx = 1
                    local function callback()
                        leftTime = leftTime - 1
                        curGetIdx = curGetIdx + 1
                        curTargetIdx = curTargetIdx + 1

                        if(leftTime>1)then
                            self:play(sData.data.bzdh.get[curGetIdx],sData.data.bzdh.target[curTargetIdx],callback,sData.data.bzdh.target[curTargetIdx+1],1)
                        elseif(leftTime==1)then
                            self:play(sData.data.bzdh.get[curGetIdx],sData.data.bzdh.target[curTargetIdx],callback,sData.data.bzdh.target[1],1)
                        else
                            finalCallback()
                        end
                    end

                    self:play(sData.data.bzdh.get[curGetIdx],target,callback,acVo.target[1],1)
                end
            end
            local free = 0
            if(acBzdhVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:bzdh_lottery(free,10,bzdhLotteryCallback)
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
            bzdhLottery()
        end

        local acVo=acBzdhVoApi:getAcVo()
        if acBzdhVoApi:isFree()==true then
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
    local multiCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",multiCost,8,getlocal("activity_bzdh_multi"),22,9)
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(480,G_VisibleSizeHeight-895-yPosOffset*3/4))
    self.bgLayer:addChild(multiCostMenu)

    self:updateUI()

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acBzdhVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb=GetTTFLabel(getlocal("sh_activity_bzdh_shenHeDesc",{reward.name}),20)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-947-yPosOffset*3/4+5))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_bzdh_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_bzdh_multi"))

        oneGemsSp:setPositionY(oneGemsSp:getPositionY()-8)
        oneCostLb:setPositionY(oneCostLb:getPositionY()-8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY()-8)
        tenCostLb:setPositionY(tenCostLb:getPositionY()-8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY()+3)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY()+3)
    end

    local goalBg=CCSprite:createWithSpriteFrameName("acBzdh_midBg.png")
    goalBg:setAnchorPoint(ccp(1,1))
    self.bgLayer:addChild(goalBg)
    goalBg:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-385-20-yPosOffset/2))
    goalBg:setScaleY(260/goalBg:getContentSize().height)

    local goalLb=GetTTFLabel(getlocal("activity_bzdh_goal"),G_t15)
    goalLb:setAnchorPoint(ccp(1,0.5))
    goalLb:setPosition(ccp(G_VisibleSizeWidth-30, G_VisibleSizeHeight-410-20-yPosOffset/2))
    self.bgLayer:addChild(goalLb)
   
    self:initGoal()
    self:updateUI()
end

function acBzdhTab1:play(get,target,playCallback,nextTarget,isFast)
    local acVo=acBzdhVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local frames = {{},{},{}}
    local frameNum = 9 -- 帧图片数量
    local frameStep = 6 -- 每个格子动画帧数差
    local frameInterval = 0.1 -- 帧间隔
    local showNum = 3 -- 显示的数量
    local flyTime = 1 -- 飞行时间
    local flyInterval = 0.5 -- 飞行时间差
    if(isFast==1)then
        frameInterval = frameInterval/2
        flyTime = flyTime/2
        -- flyInterval = flyInterval/2
    end

    print_r(get,"get")
    print_r(target,"target")
    local needMove = {0,0,0} -- 索引为飞行目标位置 值为起点位置
    for i=1,#get do -- 展示
        for j=1,#target do -- 目标
            if(get[i]==target[j])then
                needMove[i]=j
                break
            end
        end
    end
    print_r(needMove,"needMove")

    local notMatchMedal = {1,1,1} -- 0为未匹配的显示勋章位置(飞行目标)
    local notMatchGoal = {0,0,0} -- 0为未匹配的目标勋章位置(飞行起点)
    for k,v in pairs(needMove) do
        if(v<1)then
            notMatchMedal[k] = 0
        else
            notMatchGoal[v] = 1
        end
    end
    print_r(notMatchMedal,"notMatchMedal")
    print_r(notMatchGoal,"notMatchGoal")

    for i=1,#needMove do
        if(needMove[i]<1)then
            for j=1,#notMatchGoal do
                if(notMatchGoal[j]==0)then
                    needMove[i]=-j -- 负数为未匹配的飞行起点索引
                    notMatchGoal[j] = 1
                    break
                end
            end
        end
    end
    print_r(needMove,"needMove")

    for i=1,showNum do
        for j=1,i*frameStep do
            table.insert(frames[i],"acBzdh_medal".. math.random(frameNum)--[[j%frameNum+1]] ..".png")
        end
    end

    for i=1,showNum do
        frames[i][i*frameStep]="acBzdh_medal".. get[i] ..".png"
    end

    for i=1,showNum do
        local  boomArr=CCArray:create()
        for kk=1,(i*frameStep) do
            local nameStr=frames[i][kk]
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            boomArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(boomArr)
        animation:setDelayPerUnit(frameInterval)
        local animate1=CCAnimate:create(animation)
        self.showMedal[i]:runAction(animate1)
    end

    for i=1,showNum do
        local function callback()
            if(needMove[i]>0)then
                self.showMedalLight[i]:setVisible(true)
                self.showMedalNo[i]:setVisible(false)
            else
                self.showMedalLight[i]:setVisible(false)
                self.showMedalNo[i]:setVisible(true)
            end
        end

        local acArr=CCArray:create()
        local delay=CCDelayTime:create((showNum+(i-1)*flyInterval)*frameInterval*frameStep)
        acArr:addObject(delay)
        local move=CCMoveTo:create(flyTime,ccp(self.showMedal[i]:getPositionX(),self.showMedal[i]:getPositionY()))
        local scale=CCScaleTo:create(flyTime,1)
        local carray2=CCArray:create()
        carray2:addObject(move)
        carray2:addObject(scale)
        local spawn2=CCSpawn:create(carray2)
        acArr:addObject(spawn2)
        local callFunc1=CCCallFuncN:create(callback)
        acArr:addObject(callFunc1)
        local seq=CCSequence:create(acArr)
        if(needMove[i]>0)then
            self.goalMedal[needMove[i]]:runAction(seq)
        elseif(needMove[i]<0)then
            self.goalMedal[-needMove[i]]:runAction(seq)
        end
    end

    local function callback()
        local posGoalX,posGoalY=G_VisibleSizeWidth-70,G_VisibleSizeHeight-460-20-yPosOffset/2
        local acVo=acBzdhVoApi:getAcVo()

        for i=1,showNum do
            if(self.goalMedal[i])then
                self.goalMedal[i]:removeFromParentAndCleanup(true)
            end

            local goal=CCSprite:createWithSpriteFrameName("acBzdh_medal".. nextTarget[i] ..".png")
            goal:setScale(0.65)
            goal:setPosition(ccp(posGoalX,posGoalY-(i-1)*goal:getContentSize().height*0.65))
            self.bgLayer:addChild(goal)
            self.goalMedal[i]=goal

            self.showMedalLight[i]:setVisible(false)
            self.showMedalNo[i]:setVisible(false) 
        end
        playCallback()
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create((showNum+(showNum-1)*flyInterval)*frameInterval*frameStep+flyTime+1)
    acArr:addObject(delay)
    local callFunc1=CCCallFuncN:create(callback)
    acArr:addObject(callFunc1)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acBzdhTab1:initGoal()
    local acVo=acBzdhVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local posMedal={{210,G_VisibleSizeHeight-630-yPosOffset/2},{325,G_VisibleSizeHeight-745-yPosOffset/2},{444,G_VisibleSizeHeight-630-yPosOffset/2}}
    local posGoalX,posGoalY=G_VisibleSizeWidth-70,G_VisibleSizeHeight-460-20-yPosOffset/2

    for i=1,3 do
        if(self.showMedal[i])then
            self.showMedal[i]:removeFromParentAndCleanup(true)
        end

        local medalBg=CCSprite:createWithSpriteFrameName("acBzdh_box.png")
        medalBg:setPosition(ccp(posMedal[i][1],posMedal[i][2]))
        self.bgLayer:addChild(medalBg)

        local light=CCSprite:createWithSpriteFrameName("acBzdh_light.png")
        light:setPosition(ccp(posMedal[i][1],posMedal[i][2]))
        self.bgLayer:addChild(light)
        self.showMedalLight[i]=light
        light:setVisible(false)

        local fade1 = CCFadeTo:create(0.5,0)
        local fade2 = CCFadeTo:create(0.5,255)
        local seq = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatEver = CCRepeatForever:create(seq)
        light:runAction(repeatEver)

        local medal=CCSprite:createWithSpriteFrameName("acBzdh_medal".. acVo.target[1][i] ..".png")
        medal:setPosition(ccp(posMedal[i][1],posMedal[i][2]))
        self.bgLayer:addChild(medal)
        self.showMedal[i]=medal

        local no=CCSprite:createWithSpriteFrameName("acBzdh_no.png")
        no:setPosition(ccp(posMedal[i][1],posMedal[i][2]))
        self.bgLayer:addChild(no,5)
        self.showMedalNo[i]=no
        no:setVisible(false)

        local fade1 = CCFadeTo:create(0.5,255/2)
        local fade2 = CCFadeTo:create(0.5,255)
        local seq = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatEver = CCRepeatForever:create(seq)
        no:runAction(repeatEver)
    end

    for i=1,3 do
        if(self.goalMedal[i])then
            self.goalMedal[i]:removeFromParentAndCleanup(true)
        end

        local goalBg=CCSprite:createWithSpriteFrameName("acBzdh_box.png")
        goalBg:setScale(0.65)
        goalBg:setPosition(ccp(posGoalX,posGoalY-(i-1)*goalBg:getContentSize().height*0.65))
        self.bgLayer:addChild(goalBg)

        local goal=CCSprite:createWithSpriteFrameName("acBzdh_medal".. acVo.target[1][i] ..".png")
        goal:setScale(0.65)
        goal:setPosition(ccp(posGoalX,posGoalY-(i-1)*goal:getContentSize().height*0.65))
        self.bgLayer:addChild(goal)
        self.goalMedal[i]=goal
    end
end

function acBzdhTab1:tick()
end

function acBzdhTab1:updateUI()
    local acVo=acBzdhVoApi:getAcVo()
    if(acBzdhVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acBzdhTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end