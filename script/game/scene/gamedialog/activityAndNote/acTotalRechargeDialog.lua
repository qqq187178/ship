acTotalRechargeDialog=commonDialog:new()

function acTotalRechargeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.totalMoneyLabel = nil
    self.goldIcon = nil
    self.rechargeLabel = nil
    self.moneyX = nil
    self.rewardBtn = nil

    spriteController:addPlist("public/acTotalRecharge/acTotalRecharge.plist")
    spriteController:addTexture("public/acTotalRecharge/acTotalRecharge.pvr.ccz")
    spriteController:addPlist("public/acAllianceLevel/acAllianceLevel.plist")
    spriteController:addTexture("public/acAllianceLevel/acAllianceLevel.pvr.ccz")
    return nc
end

function acTotalRechargeDialog:initTableView()
    self.panelLineBg:setVisible(false)
    local sy = G_SH - 80
    local function callFun()
        local function callBack(...)
             return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
       
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, sy - self.bannerHeight - self.botHeight + 10),nil)
        self.bgLayer:addChild(self.tv)
        self.tv:setPosition(ccp(0, self.botHeight))
        self.tv:setAnchorPoint(ccp(0, 0))
        self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setMaxDisToBottomOrTop(120)
  
  
        local acCfg = acTotalRechargeVoApi:getAcCfg()
        if acCfg ~= nil and acCfg.reward ~= nil then
            if 120 * SizeOfTable(acCfg.reward) + 20 > G_VisibleSizeHeight - 460 then
                local recordPoint = self.tv:getRecordPoint()
                recordPoint.y = 0
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end 
    end
  
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.totalRecharge then
            acTotalRechargeVoApi:updateData(sData.data.totalRecharge)
            callFun()
        end
    end
    socketHelper:getTotalRechargeReward(2, realSwitchSubTab)
  
end

function acTotalRechargeDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local acCfg = acTotalRechargeVoApi:getAcCfg()
        if acCfg ~= nil and acCfg.reward ~= nil then
            return CCSizeMake(G_VisibleSizeWidth - 20,120 * SizeOfTable(acCfg.reward) + 20)
        end
        return  CCSizeMake(G_VisibleSizeWidth - 20,120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
  
        local fontSize = G_getLS(20, 18)
        local rewardLabelH = 20
        local rewardBtnH = 0
        local barH = 120
    
        local totalH  -- 总高度
    
        local acCfg = acTotalRechargeVoApi:getAcCfg()
        if acCfg ~= nil and acCfg.reward ~= nil then
            totalH = barH * SizeOfTable(acCfg.reward)
        else
            totalH = barH
        end
  
        local totalW = G_VisibleSizeWidth - 20
        local leftW = 115 -- 道具图标开始的位置
        local rightW = totalW * 0.7
       
      
        local totalMoney = acTotalRechargeVoApi:getTotalMoney()
    
    
        local per = 0
        local perWidth = 0
        local addContinue = true
        if acCfg ~= nil and acCfg.reward ~= nil then
            local rewardLen = SizeOfTable(acCfg.reward)
            if rewardLen ~= nil and rewardLen > 0 then
                for i=1,rewardLen do
                    local h = barH * (rewardLen - i) + rewardBtnH -- 每条奖励信息的y坐标起始位置
                    local award=FormatItem(acTotalRechargeVoApi:getRewardById(rewardLen - i + 1),true)
                
                    -- 奖励背景图路径
                    local bkgStr = "ac_totalRecharge_unAchive.png"
                    -- 奖励
                    if award ~= nil then
                        for k,v in pairs(award) do
                            local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)
                            icon:ignoreAnchorPointForPosition(false)
                            icon:setAnchorPoint(ccp(0,0.5))
                            icon:setPosition(ccp((k-1) * 100 + leftW ,h+barH/2))
                            icon:setIsSallow(false)
                            icon:setTouchPriority(-(self.layerNum-1)*20-2)
                            cell:addChild(icon, 2)
                            icon:setTag(k)
        
                            if tostring(v.name)~=getlocal("honor") then
                                local numLabel=GetTTFLabel("x"..v.num, 20/iconScale)
                                numLabel:setAnchorPoint(ccp(1,0))
                                numLabel:setPosition(icon:getContentSize().width-10,0)
                                icon:addChild(numLabel,1)
                                numLabel:setScaleX(1/iconScale)
                                numLabel:setScaleY(1/iconScale)
                            end
                        end
                    end
                
    
                    local canReward = acTotalRechargeVoApi:checkIfCanRewardById(rewardLen - i + 1)
                    if canReward == true then
                        bkgStr = "ac_totalRecharge_achived.png"
                        -- 对勾背景
                        local gouBg = G_addSp(cell, ccp(60, h+barH/2), "ac_totalRecharge_selectBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 6})

                        local hadReward = acTotalRechargeVoApi:checkIfHadRewardById(rewardLen - i + 1)
                        if hadReward == true then -- 已经领取的对勾
                            local gouIcon=CCSprite:createWithSpriteFrameName("ac_totalRecharge_gou.png")
                            gouIcon:setAnchorPoint(ccp(0.5, 0.5))
                            gouIcon:setPosition(ccp(60, h+barH/2))
                            cell:addChild(gouIcon, 7)
                        else
                            local rewardLabel = GetTTFLabel(getlocal("canReward"),fontSize)
                            rewardLabel:setAnchorPoint(ccp(1,0.5))
                            rewardLabel:setPosition(ccp(totalW - 20,h+barH/2))
                            rewardLabel:setColor(G_ColorGreen)
                            cell:addChild(rewardLabel, 2)
                        end
    
                    else
                        local gouBg = G_addSp(cell, ccp(60, h+barH/2), "ac_totalRecharge_unSelectBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 6})

                        -- 条件不足的lb
                        local noLabel = GetTTFLabelWrap(getlocal("activity_totalRecharge_no"),fontSize,CCSizeMake(28*7,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        noLabel:setAnchorPoint(ccp(1,0.5))
                        noLabel:setPosition(ccp(G_SW - 35, h+barH/2))
                        cell:addChild(noLabel, 2)
                    end
    
                    -- 需要的钻石数量
                    local needMoney = self:initNeedMoney(rewardLen - i + 1)
        
                    needMoney:setAnchorPoint(ccp(0.5, 1))
                    needMoney:setPosition(ccp(60, h+barH/2 - 15))
                    cell:addChild(needMoney, 3)
                
    
                    -- 奖励背景图
                    G_addSp(cell, ccp(G_SW/2, h+barH/2), bkgStr, {anchorCcp=ccp(0.5, 0.5), childNum = 1})

                    -- 两条不知名的线 todo
                    -- local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
                    -- lineSprite:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
                    -- lineSprite:setPosition(ccp((totalW + 30)/2 + 30,h + barH))
                    -- cell:addChild(lineSprite,5)
                    -- if i == rewardLen then
                    --     local lineSprite2 = CCSprite:createWithSpriteFrameName("LineCross.png")
                    --     lineSprite2:setScaleX((totalW + 30)/lineSprite:getContentSize().width)
                    --     lineSprite2:setPosition(ccp((totalW + 30)/2 + 30,h))
                    --     cell:addChild(lineSprite2,5)
                    -- end
    
                end
            end
  
            for j=1,rewardLen do
                local money = acTotalRechargeVoApi:getNeedMoneyById(j) -- 当前需要的金币
                if addContinue == true then
                    if tonumber(totalMoney) >= tonumber(money) then
                        perWidth = perWidth + barH
                    else
                        local lastMoney
                        if j == 1 then
                            lastMoney = 0
                        else
                            lastMoney = acTotalRechargeVoApi:getNeedMoneyById(j - 1)
                        end
                        perWidth = perWidth + barH * ((totalMoney - lastMoney) / (money - lastMoney))
                        addContinue = false
                    end
                end
            end
  
        end    
  
        -- 进度条
        local barWidth = totalH
  
        AddProgramTimer(cell,ccp(60,barWidth/2),11,12,nil,"ac_totalRecharge_propBg.png","ac_totalRecharge_pro.png",13,1,1)
        local per = tonumber(perWidth)/tonumber(barWidth) * 100
        local timerSpriteLv = cell:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        timerSpriteLv:setRotation(-90)
        timerSpriteLv:setScaleX((barWidth - 10)/timerSpriteLv:getContentSize().width)
        local bg = cell:getChildByTag(13)
        bg:setScaleX((barWidth - 10)/timerSpriteLv:getContentSize().width)
        bg:setRotation(-90)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
     
    end
end

function acTotalRechargeDialog:getReward()
    if acTotalRechargeVoApi:canReward() == true then
        local function getRawardCallback(fn,data)
            if base:checkServerData(data)==true then
                if self==nil or self.tv==nil then
                    do return end
                end
                local currentCanGetReward,index = acTotalRechargeVoApi:getCurrentCanGetReward()
                local reward = FormatItem(currentCanGetReward, true)
                for k,v in pairs(reward) do
                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num), nil, true)
                end
                G_showRewardTip(reward,true)
    
                acTotalRechargeVoApi:afterGetReward(index)
                
                -- 刷新tv后tv仍然停留在当前位置
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            
            end
        end
        socketHelper:getTotalRechargeReward(1,getRawardCallback)
    end
end

function acTotalRechargeDialog:getAwardStr(reward)
    local awardTab = reward
    local str = getlocal("daily_lotto_tip_10")
    if awardTab then
        for k,v in pairs(awardTab) do
            if k==SizeOfTable(awardTab) then
                str = str .. v.name .. "x" .. v.num
            else
                str = str .. v.name .. "x" .. v.num .. ","
            end
        end
    end
    return str
end

function acTotalRechargeDialog:initNeedMoney(id)
    local needMoney = acTotalRechargeVoApi:getNeedMoneyById(id)
    local needMoneyLabel=GetTTFLabel(tostring(needMoney),20)
    -- needMoneyLabel:setColor(G_ColorGreen)
    return needMoneyLabel
end
  
function acTotalRechargeDialog:doUserHandler()
    -- 底下领取按钮部分的高度
    self.botHeight = 80
    local sy=G_SH-80
    local fontSize = G_getLS(20, 18)
    local function cellClick(hd,fn,index)
    end
    

    -- banner
    local bkgStr = "public/acTotalRecharge/ac_totalRecharge_banner.png"
    local backSprie = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_SW*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=2, callFun=cellClick})
    local bgW = G_getW(backSprie)
    local bgH = G_getH(backSprie)
    self.bannerHeight = bgH
    -- i
    local function touch(tag,object)
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bgW - 10, bgH - 10))
    backSprie:addChild(menuDesc, 2)

    -- 活动时间
    local acVo = acTotalRechargeVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local acLabel = G_addWrapLb(backSprie, ccp(435, menuDesc:getPositionY() + 5), getlocal("activity_timeLabel"), fontSize, 340, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 2})
    local messageLabel = G_addWrapLb(backSprie, ccp(acLabel:getPositionX(), acLabel:getPositionY() - G_getH(acLabel)), timeStr, fontSize, 340, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 2})

    -- 活动描述
    local boxSp = G_addSp(backSprie, ccp(265, 35), "ac_allianceLevel_descBg.png", {anchorCcp=ccp(0, 0), childNum = 1})
    G_addLabelView(backSprie, self.layerNum, ccp(270, 45), CCSizeMake(343, 116), getlocal("activity_totalRecharge_des"), {fontsize=G_getLS(20,16), lbType="left",fColor=ccc3(255,255,255), childNum=2, verticalTextAlignment=kCCVerticalTextAlignmentTop})
    
    -- 已充值钻石数量
    local moneyY = 15
    self.moneyX = G_getW(backSprie) - 30
    self.totalMoneyLabel = G_addLb(backSprie, ccp(self.moneyX, moneyY), tostring(acTotalRechargeVoApi:getTotalMoney()), fontSize, {anchorCcp=ccp(1, 0.5), childNum=1})
    
    -- 钻石图标
    self.goldIcon = G_addSp(backSprie, ccp(self.totalMoneyLabel:getPositionX() - G_getW(self.totalMoneyLabel) - 5, moneyY), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1})

    -- 已充值钻石lb
    self.rechargeLabel = G_addLb(backSprie, ccp(self.goldIcon:getPositionX() - G_getW(self.goldIcon) - 5, moneyY), getlocal("activity_totalRecharge_totalMoney"), fontSize, {anchorCcp=ccp(1, 0.5), childNum=1})

    -- 钻石箱子图标
    G_addSp(backSprie, ccp(20, bgH/2), "ac_totalRecharge_box.png", {anchorCcp=ccp(0, 0.5), childNum=1})

    -- 动画
    ----------------------
    local effSp = G_addOneEff(backSprie, ccp(0, 25), 10, "ac_totalRecharge_bannerGold_eff_",{delay=0.07,isblend=false,anchorCcp=ccp(0, 0),childNum=1})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    effSp:setScale(1.25)


    local goldSp = CCSprite:createWithSpriteFrameName("ac_totalRecharge_gold_eff_1.png")
    goldSp:setAnchorPoint(ccp(0, 0))
    goldSp:setPosition(ccp(20, 25))
    goldSp:setScale(1.25)
    backSprie:addChild(goldSp, 2)

    local goldDelay = CCDelayTime:create(2)
    local goldFadeIn = CCFadeIn:create(0.01)
    local goldAction = G_getImageSequenceAnimate("ac_totalRecharge_gold_eff_", 1, 13, 0.07, nil, nil, true)
    local goldFadeOut = CCFadeOut:create(0.5)
    local goldSeq = G_getActionSequence({goldFadeIn, goldAction, goldFadeOut, goldDelay})
    local goldRepeatForever = CCRepeatForever:create(goldSeq)
    goldSp:runAction(goldRepeatForever)


    local startX = 0
    local startY = bgH/2

    local saoguangSp=CCSprite:createWithSpriteFrameName("ac_totalRecharge_eff.png")
    local targetX = bgW + G_getW(saoguangSp)
    saoguangSp:setAnchorPoint(ccp(1, 0.5))
    saoguangSp:setPosition(ccp(startX, startY))
    saoguangSp:setScale(bgH/G_getH(saoguangSp))
    backSprie:addChild(saoguangSp, 5)


    local function moveFunc()
        if saoguangSp then
            saoguangSp:setPositionX(startX)
        end
    end
    local bgMove = CCMoveTo:create(3, ccp(targetX, startY))
    local callFunc = CCCallFuncN:create(moveFunc)
    local acArr = CCArray:create()
    acArr:addObject(bgMove)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    saoguangSp:runAction(repeatForever)
    -----------------------

    -- 领奖按钮
    local function rewardHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self:getReward()
    end

    self.rewardBtn=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",rewardHandler,0,getlocal("daily_scene_get"), fontSize)
    self.rewardBtn:setAnchorPoint(ccp(0.5, 0.5))
    local menuAward=CCMenu:createWithItem(self.rewardBtn)
    menuAward:setPosition(ccp(G_SW/2, self.botHeight/2))
    menuAward:setTouchPriority(-(self.layerNum-1)*20-4)
    self.rewardBtn:setScale(1.2)
    if acTotalRechargeVoApi:canReward() == true then
        self.rewardBtn:setEnabled(true)
    else
        self.rewardBtn:setEnabled(false)
    end  
  
    self.bgLayer:addChild(menuAward,1) 
end

-- 更新今日充值金额
function acTotalRechargeDialog:updatetotalMoneyLabel()
    if self == nil then
        do 
            return
        end
    end
  
    if self.totalMoneyLabel ~= nil then
        self.totalMoneyLabel:setString(tostring(acTotalRechargeVoApi:getTotalMoney()))
        if self.moneyX ~= nil and self.goldIcon ~= nil and self.rechargeLabel ~= nil then
            self.goldIcon:setPositionX(self.moneyX - G_getW(self.totalMoneyLabel) - 5)
            self.rechargeLabel:setPositionX(self.goldIcon:getPositionX() - G_getW(self.goldIcon) - 5)
        end
    end
    if self.rewardBtn ~= nil then
        if acTotalRechargeVoApi:canReward() == true then
            self.rewardBtn:setEnabled(true)
        else
            self.rewardBtn:setEnabled(false)
        end
    end
  
end
  
function acTotalRechargeDialog:openInfo()
    local td=smallDialog:new()
    local tabStr = {"\n",getlocal("activity_totalRecharge_detail3"),"\n",getlocal("activity_totalRecharge_detail2"),"\n", getlocal("activity_totalRecharge_detail1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function acTotalRechargeDialog:tick()
  
end

function acTotalRechargeDialog:update()
    local acVo = acTotalRechargeVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            self:updatetotalMoneyLabel()
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acTotalRechargeDialog:dispose()
    spriteController:removePlist("public/acTotalRecharge/acTotalRecharge.plist")
    spriteController:removeTexture("public/acTotalRecharge/acTotalRecharge.pvr.ccz")
    spriteController:removePlist("public/acAllianceLevel/acAllianceLevel.plist")
    spriteController:removeTexture("public/acAllianceLevel/acAllianceLevel.pvr.ccz")
    self.botHeight = nil
    self.totalMoneyLabel = nil
    self.goldIcon = nil
    self.rechargeLabel = nil
    self.moneyX = nil
    self.rewardBtn = nil
    self.bannerHeight = nil
    self=nil
end