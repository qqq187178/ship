acHeartDialog=commonDialog:new()

function acHeartDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.boxs = {}
    self.boxLbs = {}
    self.boxMasks={}
    self.award={}

    return nc;

end

function acHeartDialog:initTableView()
    local function HeartRefreshCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        print_r(sData,"HeartRefreshCallback")
        if ret==true then
            local acVo=acHeartVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.heart)
            self:initHeartDialog()
        end
    end
    socketHelper:heart_refresh(HeartRefreshCallback)
    
end

function acHeartDialog:initHeartDialog()
    self.panelLineBg:setVisible(false)
    local acVo=acHeartVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local function bgClick( ... )
        -- body
    end
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),bgClick)
    backSprite:setContentSize(CCSizeMake(590,125))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-75))
    self.bgLayer:addChild(backSprite)

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.bgLayer:stopAllActions()
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            
            G_showRewardTip(self.award,true)
            self:updateUI()
            self.award={}

            for i=1,16 do
                local sp=tolua.cast(self.bgLayer:getChildByTag(i+200),"CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
                end
                self.boxs[i]:stopAllActions()
                self.boxs[i]:setScale(1)
                self.boxLbs[i]:stopAllActions()
                self.boxLbs[i]:setScale(1)

                local acVo=acHeartVoApi:getAcVo()
                self.boxMasks[i]:stopAllActions()
                if(acVo.post[i]>0)then
                    self.boxMasks[i]:setScaleX(0)
                else
                    self.boxMasks[i]:setScaleX(1)
                end
            end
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

    local acVo=acHeartVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t15)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-105))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(480,50),getlocal("activity_heart_desc"),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(45,G_VisibleSizeHeight-178))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(254,246,206))

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acHeartVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr={" ",getlocal("sh_activity_heart_notice4")," ",getlocal("sh_activity_heart_notice3")," ",getlocal("sh_activity_heart_notice2",{reward.name})," ",getlocal("sh_activity_heart_notice1",{reward.name})," "}
        else
            tabStr={" ",getlocal("activity_heart_notice3")," ",getlocal("activity_heart_notice2")," ",getlocal("activity_heart_notice1")," "}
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
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-69,G_VisibleSizeHeight-130))
    self.bgLayer:addChild(menuDesc)

    local function clickBoxHandler()
        G_showReward(acVo.pool[1],self.layerNum+1,CCSizeMake(600,650),true,getlocal("activity_heart_award"),"",nil,nil)
    end
    local boxSp=LuaCCSprite:createWithSpriteFrameName("giftBox.png",clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setAnchorPoint(ccp(0.5,0))
    boxSp:setPosition(570,G_VisibleSizeHeight-293-yPosOffset*(1/4))
    self.bgLayer:addChild(boxSp)
    boxSp:setScale(0.6)

    local lbSize=20
    if G_isLongLanguage() then
        lbSize=18
    end
    
    local awardLb=GetTTFLabelWrap(getlocal("activity_heart_award"),lbSize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardLb:setAnchorPoint(ccp(0.5,1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb,30)
    awardLb:setPosition(ccp(570,G_VisibleSizeHeight-293-yPosOffset*(1/4)))

    local function clickAllRewardHandler()
        local acVo = acHeartVoApi:getAcVo()
        local function getBoxReward()
            local function sprewardRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"getBoxReward")
                if ret==true then
                    -- local award={}
                    -- for k,v in pairs(sData.data.heart.reward) do
                    --     local obj=FormatItem(v)[1]
                    --     table.insert(award,obj)
                    --     G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    -- end
                    local award = FormatItem(sData.data.heart.reward)
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(award,true)
                    acVo:updateSpecialData(sData.data.heart)
                    self:updateUI()
                    acHeartVoApi:daDian(3)
                end
            end
            socketHelper:heart_gift(sprewardRewardCallback) 
        end
        
        if(acVo.count<acVo.rewardLimit and self:getBigRewardNum()>0)then
            G_showReward(acVo.pool[2],self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_heart_all_award"),nil,getlocal("ac_Gqlh_reward_title"),getBoxReward)
        else
            G_showReward(acVo.pool[2],self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_heart_all_award"))
        end
    end
    local allRewardSp=LuaCCSprite:createWithSpriteFrameName("acHeart_heart.png",clickAllRewardHandler)
    allRewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
    allRewardSp:setAnchorPoint(ccp(0.5,0))
    allRewardSp:setPosition(570,G_VisibleSizeHeight-765-yPosOffset-10)
    self.bgLayer:addChild(allRewardSp,10)
    -- allRewardSp:setScale(0.6)
    self.allRewardSp = allRewardSp

    local rewardLb = GetTTFLabel("0/0",20)
    rewardLb:setAnchorPoint(ccp(1,0))
    self.bgLayer:addChild(rewardLb,10)
    rewardLb:setPosition(ccp(allRewardSp:getPositionX()+allRewardSp:getContentSize().width/2-10,allRewardSp:getPositionY()+10))
    self.rewardLb = rewardLb

    local allRewardLb=GetTTFLabelWrap(getlocal("activity_heart_all_award"),lbSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    allRewardLb:setAnchorPoint(ccp(0.5,1))
    -- allRewardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(allRewardLb,30)
    allRewardLb:setPosition(ccp(570,G_VisibleSizeHeight-765-yPosOffset))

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
                                desc=getlocal("sh_activity_heart_one").."("..getlocal("activity_heart_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_heart_one").."("..getlocal("activity_heart_big_reward_num",{v[5]})..")"
                            end
                        else
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_heart_multi").."("..getlocal("activity_heart_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_heart_multi").."("..getlocal("activity_heart_big_reward_num",{v[5]})..")"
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
        socketHelper:heart_getReportLog(getReportLogCallback)
    end
    local logSp=LuaCCSprite:createWithSpriteFrameName("acCollect_history.png",clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setAnchorPoint(ccp(0.5,0))
    logSp:setPosition(85,G_VisibleSizeHeight-293-yPosOffset*(1/4))
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("activity_heart_log"),lbSize)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb,30)
    logLb:setPosition(ccp(85-15,G_VisibleSizeHeight-293-yPosOffset*(1/4)))

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165,G_VisibleSizeHeight-832-yPosOffset))
    
    local oneCostLb=GetTTFLabel(tostring(acVo.cost1),22)
    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165,G_VisibleSizeHeight-832-yPosOffset))
    self.oneCostLb=oneCostLb

    local function getIdx(oldTable,newTable)
        local idx = {}
        for k,v in pairs(oldTable) do
            if(v~=newTable[k])then
                table.insert(idx,k)
            end
        end
        print_r(idx)
        return idx
    end

    local function oneCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function heartLottery()
            local free = 0
            if(acHeartVoApi:isFree()==true)then
                free = 1
            end
            local function heartLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"heartLotteryCallback")
                if ret==true then
                    local idx = getIdx(acVo.post,sData.data.heart.post)
                    acVo:updateSpecialData(sData.data.heart)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.heart.hReward then
                        local rd=FormatItem(sData.data.heart.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.heart.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    
                    acHeartVoApi:daDian(1)
                    if(free==0)then
                        playerVoApi:setGems(playerVoApi:getGems()-acVo.cost1)
                    end
                    self:startPlay(idx)
                end
            end
            socketHelper:heart_lottery(free,1,heartLotteryCallback)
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
            heartLottery()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acHeartVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end  
    local oneCostBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",oneCost,6,getlocal("activity_heart_one"),22,7)
    oneCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.oneCostBtn=oneCostBtn
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(170,G_VisibleSizeHeight-895-yPosOffset))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset))
    
    local tenCostLb=GetTTFLabel(tostring(acVo.cost2),22)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset))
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

        local function heartLottery()
            local function heartLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"heartLotteryCallback")
                if ret==true then
                    local idx = getIdx(acVo.post,sData.data.heart.post)
                    acVo:updateSpecialData(sData.data.heart)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.heart.hReward then
                        local rd=FormatItem(sData.data.heart.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.heart.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end

                    acHeartVoApi:daDian(2)
                    playerVoApi:setGems(playerVoApi:getGems()-acVo.cost2)
                    self:startPlay(idx) 
                end
            end
            local free = 0
            if(acHeartVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:heart_lottery(free,5,heartLotteryCallback)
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
            heartLottery()
        end

        local acVo=acHeartVoApi:getAcVo()
        if acHeartVoApi:isFree()==true then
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
    local multiCostBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",multiCost,8,getlocal("activity_heart_multi"),22,9)
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(480,G_VisibleSizeHeight-895-yPosOffset))
    self.bgLayer:addChild(multiCostMenu)

    self:initHeart()
    self:updateUI()

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acHeartVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb=GetTTFLabel(getlocal("sh_activity_heart_shenHeDesc",{reward.name}),20)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-944-yPosOffset+13))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_heart_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_heart_multi"))

        oneGemsSp:setPositionY(oneGemsSp:getPositionY()+8)
        oneCostLb:setPositionY(oneCostLb:getPositionY()+8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY()+8)
        tenCostLb:setPositionY(tenCostLb:getPositionY()+8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY()+13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY()+13)
    end
end

function acHeartDialog:startPlay(idx)
    local startPosX,startPosY = self.boxs[14]:getPositionX()+self.boxs[14]:getContentSize().width/2, self.boxs[14]:getPositionY()+self.boxs[14]:getContentSize().height/2-200
    local acVo=acHeartVoApi:getAcVo()

    local count = #idx
    for k,v in pairs(idx) do
        local sp=CCSprite:createWithSpriteFrameName("acHeart_flying.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(sp)
        sp:setPosition(ccp(startPosX,startPosY))
        sp:setTag(v+200)

        local function boom()
            sp:removeFromParentAndCleanup(true)

            local function callback()
                count = count - 1
                if(count==0)then
                    G_showRewardTip(self.award,true)
                    self:updateUI()
                    self.award={}

                    self.multiCostBtn:setEnabled(true)
                    self.oneCostBtn:setEnabled(true)
                end
            end
            if(acVo.post[v]==1)then -- 需要翻牌
                local acArr=CCArray:create()
                local scale1=CCScaleTo:create(0.5,0,1)
                local scale2=CCScaleTo:create(0.5,1,1)
                local callFunc1=CCCallFuncN:create(callback)
                acArr:addObject(scale1)
                acArr:addObject(scale2)
                acArr:addObject(callFunc1)
                local seq = CCSequence:create(acArr)
                self.boxs[v]:runAction(seq)

                local acArr1=CCArray:create()
                local scale11=CCScaleTo:create(0.5,0,1)
                local callFunc11=CCCallFuncN:create(callback)
                acArr1:addObject(scale11)
                acArr1:addObject(callFunc11)
                local seq1 = CCSequence:create(acArr1)
                self.boxMasks[v]:runAction(seq1)
            else -- 不需要翻牌
                local acArr=CCArray:create()
                local scale1=CCScaleTo:create(0.2,1.5)
                local scale2=CCScaleTo:create(0.2,1)
                local callFunc1=CCCallFuncN:create(callback)
                acArr:addObject(callFunc1)
                acArr:addObject(scale1)
                acArr:addObject(scale2)
                local seq = CCSequence:create(acArr)
                self.boxLbs[v]:runAction(seq)
            end 
        end

        sp:setScale(0.5)
        local move=CCMoveTo:create(0.5,ccp(self.boxs[v]:getPositionX(),self.boxs[v]:getPositionY()))
        local scale=CCScaleTo:create(0.5,1)
        local carray2=CCArray:create()
        carray2:addObject(move)
        carray2:addObject(scale)
        local spawn2=CCSpawn:create(carray2)

        local acArr=CCArray:create()
        local delay=CCDelayTime:create(0.2*(k-1))
        local callFunc1=CCCallFuncN:create(boom)
        acArr:addObject(delay)
        acArr:addObject(spawn2)
        acArr:addObject(callFunc1)
        local seq = CCSequence:create(acArr)
        sp:runAction(seq)
    end
end

function acHeartDialog:initHeart()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end

    local acVo=acHeartVoApi:getAcVo()
    local x,y,width,height,horizon,vertical =  120+50,G_VisibleSizeHeight-297-50-yPosOffset*(3/5),100,100,4,4
    local idx = 0
    for i=1,horizon do
        for j=1,vertical do
            idx = idx + 1
            local box=CCSprite:createWithSpriteFrameName("acHeart_piece".. idx ..".png")
            box:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(box)
            box:setPosition(ccp(x+(j-1)*width,y-(i-1)*height))
            self.boxs[idx]=box

            local boxMask=CCSprite:createWithSpriteFrameName("acHeart_mask.png")
            boxMask:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(boxMask)
            boxMask:setPosition(ccp(x+(j-1)*width,y-(i-1)*height))
            self.boxMasks[idx]=boxMask

            local boxLb=GetTTFLabel("-1",22)
            boxLb:setAnchorPoint(ccp(1,0))
            self.bgLayer:addChild(boxLb)
            boxLb:setPosition(ccp(box:getPositionX()+width/2,box:getPositionY()-height/2))
            self.boxLbs[idx] = boxLb
        end
    end

    local frame=LuaCCScale9Sprite:createWithSpriteFrameName("acHeart_frame.png",CCRect(79,79,2,2),function () end)
    frame:setContentSize(CCSizeMake(420,420))
    frame:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(frame)
    frame:setPosition(ccp(120+50+width*1.5,G_VisibleSizeHeight-297-50-yPosOffset*(3/5)-height*1.5-2))
end

function acHeartDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end
    local acVo=acHeartVoApi:getAcVo()
    
    local idx = 0
    self.rewardLb:setString(acVo.count.."/"..acVo.rewardLimit)
    for i=1,4 do
        for j=1,4 do
            idx = idx + 1
            if(acVo.post[idx]==0)then
                self.boxLbs[idx]:setString(" ")
            else
                self.boxLbs[idx]:setString("x"..acVo.post[idx])
            end
            if(acVo.post[idx]>0)then
                self.boxMasks[idx]:setScaleX(0)
            else
                self.boxMasks[idx]:setScaleX(1)
            end
        end
    end

    local scale = 1
    if(acVo.count<acVo.rewardLimit and self:getBigRewardNum()>0)then
        local scaleto = CCScaleTo:create(0.5,scale-0.1,scale-0.1)
        local scaleBack = CCScaleTo:create(0.5,scale+0.1,scale+0.1)
        local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
        local repeatRotate = CCRepeatForever:create(seq)
        self.allRewardSp:runAction(repeatRotate)
    else
        self.allRewardSp:stopAllActions()
        self.allRewardSp:setScale(scale)
    end

    if(acHeartVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acHeartDialog:getBigRewardNum()
    local acVo=acHeartVoApi:getAcVo()
    local min = 9999
    for i=1,16 do
        if(acVo.post[i]<min)then
            min = acVo.post[i]
        end
    end

    return min
end

function acHeartDialog:tick()
    if acHeartVoApi:isEnd()==true then
        self:close()
        do return end
    end
end
function acHeartDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end