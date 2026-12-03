-- 国土保卫战之保卫国土
invaderDialogTab1={}

function invaderDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.endCd = 0
    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function invaderDialogTab1:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-120)
    self.bgLayer:setContentSize(self.bgSize)
    invaderVoApi:resetLastWantedTs()
    self:showContent()
    return self.bgLayer
end

function invaderDialogTab1:showContent()
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(ccp(self.bgSize.width/2,self.bgSize.height))
    self.bgLayer:addChild(contentBg)

    local function showInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local buff1Value = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_1) * 100
        local buff2Value = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_2) * 100
        local buff3Value = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_3) * 100
        local releaseValue =  invaderVoApi:getReleaseBuffCfg()

        local tabStr = {"\n",getlocal("invader_info1_3",{FormatNumber(invaderVoApi:getServerGiftLimit())}),getlocal("invader_info1_2",{invaderVoApi:getMultiKillBonus()}),getlocal("invader_info1_1"),"\n"}
        local startIndex = 3
        if invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_3,true) == true then
            startIndex = startIndex + 1
            table.insert(tabStr,2,startIndex..getlocal("invader_info1_4",{buff3Value.."%%",releaseValue.."%%"}))
        end
        if invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_1,true) == true then
            startIndex = startIndex + 1
            table.insert(tabStr,2,startIndex..getlocal("invader_info1_5",{buff1Value.."%%"}))
        end
        if invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_2,true) == true then
            startIndex = startIndex + 1
            table.insert(tabStr,2,startIndex..getlocal("invader_info1_6",{buff2Value.."%%"}))
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,16))
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setScale(0.8)
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    contentBg:addChild(infoMenu)
    
    self.endCd = invaderVoApi:getEndCd()


    local totalEnemy = invaderVoApi:getTotalEnemy()
    local killedNum = invaderVoApi:getKilledEnemy()
    local killedPercent = invaderVoApi:getKilledPercent()
    local perStr = 1
    if killedPercent > math.floor(killedPercent) then
        perStr = string.format("%.2f",killedPercent)
    else
        perStr = killedPercent
    end
    
    local bgH = 20
    local enemyStr
    if self.endCd == -1 then
        enemyStr = getlocal("invader_youhua_comingTip",{invaderVoApi:getBeginTime()})
    else
        enemyStr = getlocal("invader_fromAndNum",{totalEnemy,invaderVoApi:getFromServerName()})
    end
    local enemyLb=GetTTFLabelWrap(enemyStr,G_t5,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    enemyLb:setAnchorPoint(ccp(0.5,1))
    enemyLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height - bgH))
    self.bgLayer:addChild(enemyLb)

    bgH = bgH + enemyLb:getContentSize().height + 10
    
    local killedLb = GetTTFLabelWrap(getlocal("invader_killed",{killedNum,perStr}),G_t4,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    killedLb:setAnchorPoint(ccp(0.5,1))
    killedLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height - bgH))
    self.bgLayer:addChild(killedLb)

    bgH = bgH + killedLb:getContentSize().height + 10

    
    local endCdStr
    if self.endCd > 0 then
        endCdStr = getlocal("invader_overCd",{GetTimeStrForFleetSlot(self.endCd)})
    elseif self.endCd == -1 then
        endCdStr = getlocal("dailyAnswer_tab1_question_title1")
    else
        endCdStr = getlocal("serverwarteam_all_end")    
    end
    local endCdLb = GetTTFLabelWrap(endCdStr,G_t15,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    endCdLb:setAnchorPoint(ccp(0.5,1))
    endCdLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height - bgH))
    self.bgLayer:addChild(endCdLb)
    endCdLb:setTag(102)

    bgH = bgH + endCdLb:getContentSize().height + 10

    contentBg:setContentSize(CCSizeMake(self.bgSize.width-26, bgH))
    
    infoMenu:setPosition(ccp(self.bgSize.width-18,20))


    local buffEffected1 = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_1,true)
    local buffEffected2 = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_2,true)
    if buffEffected1 == true or buffEffected2 == true then
        local function clickBuffIcon( ... )
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local td=smallDialog:new()
            local tabStr = {"\n","\n"}
            local startIndex = 0
            if buffEffected1 == true then
                startIndex = startIndex + 1
                local buff1Value = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_1) * 100
                table.insert(tabStr,2,startIndex..getlocal("invader_info1_5",{buff1Value.."%%"}))
            end
            if buffEffected2 == true then
                startIndex = startIndex + 1
                local buff2Value = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_2) * 100
                table.insert(tabStr,2,startIndex..getlocal("invader_info1_6",{buff2Value.."%%"}))
            end
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local buffIcon = LuaCCSprite:createWithSpriteFrameName("invader_buff.png",clickBuffIcon)
        buffIcon:setAnchorPoint(ccp(0.5,0.5))
        buffIcon:setPosition(ccp(50,contentBg:getPositionY() - bgH - 50))
        self.bgLayer:addChild(buffIcon)
        buffIcon:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    
    if self.endCd > 0 or self.endCd == -1 then
        local function clickWantedIcon( ... )
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local endCd = invaderVoApi:getEndCd()
            if endCd > 0 then
                invaderVoApi:showWantedSmallDialog(self.layerNum+1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_youhua_noWanted"),30)
            end
        end
        self.wantedIcon = LuaCCSprite:createWithSpriteFrameName("invader_wanted_btn.png",clickWantedIcon)
        self.wantedIcon:setAnchorPoint(ccp(0.5,0.5))
        self.wantedIcon:setPosition(ccp(self.bgSize.width - 50,contentBg:getPositionY() - bgH - 50))
        self.bgLayer:addChild(self.wantedIcon)
        self.wantedIcon:setTouchPriority(-(self.layerNum-1)*20-6)
        G_addShake(self.wantedIcon)
    end



    local proLb = GetTTFLabelWrap(getlocal("invader_killedPercent"),G_getLS(20,18),CCSizeMake(150,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    proLb:setAnchorPoint(ccp(1,0.5))
    proLb:setPosition(ccp(160,180))
    self.bgLayer:addChild(proLb)

    --击杀进度条
    local timerSprite,progressSp = AddProgramTimer(self.bgLayer,ccp(self.bgSize.width/2+20,180),301,302,perStr.."%","TeamTravelBarBg.png","TeamTravelBar.png",303)
    local progress = tolua.cast(self.bgLayer:getChildByTag(301),"CCProgressTimer")
    progress:setPercentage(killedPercent)


    local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_3,true)
    if buffEffected == true then
        local buffValue = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_3)
        if buffValue > 0 then
            local releaseCfg = invaderVoApi:getReleaseBuffCfg()
            if releaseCfg then
                local buffLb1=GetTTFLabelWrap(getlocal("invader_releaseBuff2",{releaseCfg.."%%"}),G_t15,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                buffLb1:setAnchorPoint(ccp(0.5,0.5))
                buffLb1:setPosition(ccp(self.bgSize.width/2,220))
                self.bgLayer:addChild(buffLb1)

                local buffLb=GetTTFLabelWrap(getlocal("invader_releaseBuff",{(buffValue*100).."%%"}),G_t15,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                buffLb:setAnchorPoint(ccp(0.5,0.5))
                buffLb:setPosition(ccp(self.bgSize.width/2,buffLb1:getPositionY() + buffLb1:getContentSize().height/2 + buffLb:getContentSize().height/2+2))
                self.bgLayer:addChild(buffLb)                
            end
        end
    end

    self:showReward()
    self:update()
end

function invaderDialogTab1:update()

end

function invaderDialogTab1:showReward()
    if self.giftBgTb then
        for k,v in pairs(self.giftBgTb) do
            if v then
                v:removeAllChildrenWithCleanup(true)
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
    end
    self.giftBgTb = {}
    local killedRewardTb = invaderVoApi:getKilledRewardCfg()
    if killedRewardTb then
        local len = SizeOfTable(killedRewardTb)
        local rSpace = (self.bgSize.width - 40)/len

        local function showRewardDetail(object, name, tag)

            local sDialog
            local function afterGetReward()
                if sDialog and sDialog.close then
                    sDialog:close()
                end
            end

            local function getRewardHandler()
                self:gerKilledRewardByStall(tag,afterGetReward)
            end
            
            local rewardCfg = invaderVoApi:getRewardByStall(tag)
            if rewardCfg then
                local awardTab=FormatItem(rewardCfg,true)
                local btnStr
                local notEnabled = true--按钮不可点击
                if invaderVoApi:getKilledRewardHadState(tag) == 1 then
                    btnStr = getlocal("activity_hadReward")
                else
                    btnStr = getlocal("daily_scene_get")
                    if invaderVoApi:checkIfKilledRewardCanGet(tag) == true then
                        notEnabled = false
                    end
                end

                -- print("~~~~~~~~`showRewardDetail: ", btnStr, tag, notEnabled)

                sDialog = smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("invader_killed_reward")},G_t5,awardTab,nil,btnStr,getRewardHandler,notEnabled)
            end 
        end
        local function nilFun()
        end
        for i=1,len do
            local rewardCfg = killedRewardTb[i]
            if rewardCfg and rewardCfg.stall then
                local pic 
                if rewardCfg.stall == 1 then
                    pic = "daily_active_box_5.png"
                elseif rewardCfg.stall == 2 then
                    pic = "daily_active_box_4.png"
                else
                    pic = "daily_active_box_3.png"
                end
                local giftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFun)
                giftBg:setContentSize(CCSizeMake(20,20))
                giftBg:setAnchorPoint(ccp(0.5,0.5))
                giftBg:setPosition(self.bgSize.width - 20 - rSpace * (i-1) - rSpace/2, 100)
                self.bgLayer:addChild(giftBg)
                giftBg:setOpacity(0)
                table.insert(self.giftBgTb,giftBg)


                local rateStr
                if self.endCd == -1 then
                    rateStr = getlocal("invader_youhua_rewardDesc",{len-i+1})
                else
                    local stallRate = invaderVoApi:getStallRateByStall(rewardCfg.stall)
                    rateStr = stallRate .. "%"    
                end
                local killedLb=GetTTFLabel(rateStr,G_t9)
                killedLb:setAnchorPoint(ccp(0.5,0.5))
                killedLb:setPosition(ccp(giftBg:getPositionX(),40))
                self.bgLayer:addChild(killedLb)

                local giftSp = LuaCCSprite:createWithSpriteFrameName(pic,showRewardDetail)
                giftSp:setTouchPriority(-(self.layerNum-1)*20-5)
                giftSp:setAnchorPoint(ccp(0.5,0.5))
                giftSp:setPosition(getCenterPoint(giftBg))
                giftSp:setTag(rewardCfg.stall)
                giftBg:addChild(giftSp,2)

                if invaderVoApi:getKilledRewardHadState(rewardCfg.stall) == 1 then
                    local finishSp=CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
                    finishSp:setAnchorPoint(ccp(0.5,0.5))
                    finishSp:setPosition(ccp(10,10))
                    giftBg:addChild(finishSp,3)
                elseif invaderVoApi:checkIfKilledRewardCanGet(rewardCfg.stall) == true then
                    local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                    lightSp:setAnchorPoint(ccp(0.5,0.5))
                    lightSp:setPosition(getCenterPoint(giftBg))
                    giftBg:addChild(lightSp,1)

                    local acRotate = CCRotateBy:create(1,90)
                    local acForever = CCRepeatForever:create(acRotate)
                    lightSp:runAction(acForever)

                    local time = 0.07
                    local rotate1=CCRotateTo:create(time, 30)
                    local rotate2=CCRotateTo:create(time, -30)
                    local rotate3=CCRotateTo:create(time, 20)
                    local rotate4=CCRotateTo:create(time, -20)
                    local rotate5=CCRotateTo:create(time, 0)

                    local delay=CCDelayTime:create(1)
                    local acArr=CCArray:create()
                    acArr:addObject(rotate1)
                    acArr:addObject(rotate2)
                    acArr:addObject(rotate3)
                    acArr:addObject(rotate4)
                    acArr:addObject(rotate5)
                    acArr:addObject(delay)
                    local seq=CCSequence:create(acArr)
                    local repeatForever=CCRepeatForever:create(seq)
                    giftSp:runAction(repeatForever)
                end

            end
        end
    end
end

function invaderDialogTab1:gerKilledRewardByStall(stall,callBack)
    if stall == nil then
        do return end
    end
    if invaderVoApi:getKilledRewardHadState(stall) == 1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8301"),30)
        do return end
    elseif invaderVoApi:checkIfKilledRewardCanGet(stall) == true then
        local function getRewardCallBack()
            -- print("~~~~~~~~~~getRewardCallBack")
            if callBack then
                callBack()
            end
            self:showReward()
        end
        invaderVoApi:getKilledReward(stall,getRewardCallBack)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8302"),30)
        do return end
    end
end

function invaderDialogTab1:tick()
    local endCd = invaderVoApi:getEndCd()
    if self.endCd ~= endCd then
        self.endCd = endCd
        local endCdStr
        if self.endCd > 0 then
            endCdStr = getlocal("invader_overCd",{GetTimeStrForFleetSlot(self.endCd)})
        else
            endCdStr = getlocal("serverwarteam_all_end")
            if self.wantedIcon then
                self.wantedIcon:stopAllActions()
                self.wantedIcon:setVisible(false)
            end
        end
        local endCdLb = tolua.cast(self.bgLayer:getChildByTag(102),"CCLabelTTF")
        endCdLb:setString(endCdStr)
    end
end


function invaderDialogTab1:dispose()
    if self.giftBgTb then
        for k,v in pairs(self.giftBgTb) do
            if v then
                v:removeAllChildrenWithCleanup(true)
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
    end
    self.giftBgTb = nil
    
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.bgSize = nil
    self.layerNum = nil
    self = nil
end

