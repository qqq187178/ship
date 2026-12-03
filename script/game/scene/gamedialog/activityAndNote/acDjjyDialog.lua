acDjjyDialog = commonDialog:new()

function acDjjyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    self.gboxSp = {{}, {}, {}, {}}
    self.boxSp = {{}, {}, {}, {}}
    self.boxSign = {{}, {}, {}, {}}
    self.lightSp = {{}, {}, {}, {}}
    self.lightSp1 = {{}, {}, {}, {}}
    self.dayDescLbs = {}
    self.frameSps = {}
    
    return nc;
end

function acDjjyDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acDjjyDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    -- self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    -- self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 96))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acDjjyVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. " "..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 130))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_djjy_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 208))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    -------------------------------------------------------------------
    
    local function djjyRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "djjyRefreshCallback")
        if ret == true then
            local acVo = acDjjyVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.djjy)
            self:initDjjyDialog()
        end
    end
    socketHelper:djjy_refresh(djjyRefreshCallback)
end

function acDjjyDialog:initDjjyDialog()
    local acVo = acDjjyVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function boxClickHandler(object, name, tag)
        local acVo = acDjjyVoApi:getAcVo()
        local dayIdx = math.floor((tag - 1000) / 10)
        local boxIdx = (tag - 1000) % 10
        print(dayIdx, boxIdx)
        local rewards = {}
        if(dayIdx <= 3)then
            rewards = acVo.taskList["day"..dayIdx][boxIdx].r
        else
            rewards = acVo.gift[boxIdx]
        end
        
        local function getBoxReward()
            local function djjyRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "getBoxReward")
                if ret == true then
                    acVo:updateSpecialData(sData.data.djjy)
                    
                    -- local award = {}
                    FormatItem2(sData.data.djjy.reward, true, true)
                    -- G_showRewardTip(award, true)
                    self:updateUI()
                    if(dayIdx == 1)then
                        self:daDian(1, 1)
                    elseif(dayIdx == 2)then
                        self:daDian(1 + boxIdx, 1)
                    elseif(dayIdx == 3)then
                        self:daDian(3 + boxIdx, 1)
                    elseif(dayIdx == 4)then
                        self:daDian(6 + boxIdx, 1)
                    end
                end
            end
            if(dayIdx <= 3)then
                socketHelper:djjy_reward("day"..dayIdx, boxIdx, djjyRewardCallback)
            else
                socketHelper:djjy_sreward(boxIdx, djjyRewardCallback)
            end
        end
        
        local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
        print("todayIdx", todayIdx)
        if(dayIdx <= 3 --[[and todayIdx == dayIdx]] and acVo.ch["day"..dayIdx] >= acVo.taskList["day"..dayIdx][boxIdx].num and acVo.r["day"..dayIdx][boxIdx] == 0)then
            G_showReward(rewards, self.layerNum + 1, CCSizeMake(600, 550), _, _, getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        elseif(dayIdx > 3 and acVo.score >= acVo.scoreNeed[boxIdx] and acVo.sr[boxIdx] == 0)then
            G_showReward(rewards, self.layerNum + 1, CCSizeMake(600, 550), _, _, getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        else
            G_showReward(rewards, self.layerNum + 1, CCSizeMake(600, 550), _, _, getlocal("alliance_rewardlist_pro"))
        end
    end
    
    local yInterval = self:getYPos(175, 212)
    local boxScale = {{1}, {0.7, 1}, {0.7, 0.85, 1}}
    for j = 1, 3 do
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 1, 1), function () end)
        backSprie:setAnchorPoint(ccp(0.5, 1))
        backSprie:setContentSize(CCSizeMake(598, self:getYPos(166, 196)))
        backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 228 - (j - 1) * yInterval))
        backSprie:setScaleX(-1)
        self.bgLayer:addChild(backSprie)
        
        local frameSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPjdhk_frame.png", CCRect(15, 15, 70, 70), function () end)
        frameSp:setAnchorPoint(ccp(0.5, 1))
        frameSp:setContentSize(CCSizeMake(598, self:getYPos(166, 196)))
        frameSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 228 - (j - 1) * yInterval))
        self.bgLayer:addChild(frameSp, 30)
        frameSp:setOpacity(100)
        frameSp:setScaleX(-1)
        frameSp:setVisible(false)
        self.frameSps[j] = frameSp
        
        local notOpenLb = GetTTFLabel(getlocal("activity_djjy_not_open"), G_t12)
        notOpenLb:setAnchorPoint(ccp(0.5, 0.5))
        notOpenLb:setScaleX(-1)
        notOpenLb:setPosition(ccp(frameSp:getContentSize().width / 2, frameSp:getContentSize().height / 2))
        frameSp:addChild(notOpenLb)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title" .. j .. ".png")
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setPosition(ccp(21, G_VisibleSizeHeight - 228 - (j - 1) * yInterval))
        self.bgLayer:addChild(titleBg)
        
        local dayTitleLb = GetTTFLabel(getlocal("activity_djjy_day_title", {j}), G_t5)
        dayTitleLb:setAnchorPoint(ccp(0, 0.5))
        dayTitleLb:setPosition(ccp(55, G_VisibleSizeHeight - 228 - titleBg:getContentSize().height / 2 - (j - 1) * yInterval))
        self.bgLayer:addChild(dayTitleLb, 3)
        
        local dayDescLb = GetTTFLabel(getlocal("activity_djjy_day_desc", {acVo.ch["day"..j]}), 18)
        dayDescLb:setAnchorPoint(ccp(0, 0.5))
        dayDescLb:setPosition(ccp(55, G_VisibleSizeHeight - 270 - titleBg:getContentSize().height / 2 - (j - 1) * yInterval))
        self.bgLayer:addChild(dayDescLb, 3)
        self.dayDescLbs[j] = dayDescLb
        
        AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(357,357+20) - (j - 1) * yInterval), j * 100 + 1, j * 100 + 2, "", "acDjjy_bar1.png", "acDjjy_bar2.png", j * 100 + 3)
        local timerSprite = tolua.cast(self.bgLayer:getChildByTag(j * 100 + 1), "CCProgressTimer")
        local timerLabel = tolua.cast(timerSprite:getChildByTag(j * 100 + 2), "CCLabelTTF")
        local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(j * 100 + 3), "CCProgressTimer")
        timerSprite:setPercentage(acVo.ch["day"..j] / acVo.rechargeMax[j] * 100)
        timerSprite:setScaleX(530 / timerSprite:getContentSize().width)
        -- timerSprite:setScaleY(8 / timerSprite:getContentSize().height)
        timerSpriteBg:setScaleX(530 / timerSpriteBg:getContentSize().width)
        -- timerSpriteBg:setScaleY(20 / timerSpriteBg:getContentSize().height)
        
        local dayData = acVo.taskList["day"..j]
        for i = 1, #dayData do
            local posX = 55 + dayData[i].num / acVo.rechargeMax[j] * (640 - 55 * 2)
            
            local gboxSp = GraySprite:createWithSpriteFrameName("daily_active_box_"..i..".png")
            gboxSp:setPosition(ccp(posX - 10, G_VisibleSizeHeight - self:getYPos(322,322+20) - (j - 1) * yInterval))
            gboxSp:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(gboxSp, 2)
            self.gboxSp[j][i] = gboxSp
            gboxSp:setScale(boxScale[j][i])
            
            local boxSp = LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..i..".png", boxClickHandler)
            boxSp:setTag(1000 + j * 10 + i)
            boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            boxSp:setAnchorPoint(ccp(0.5, 0.5))
            boxSp:setPosition(ccp(posX - 10, G_VisibleSizeHeight - self:getYPos(322,322+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(boxSp, 2)
            self.boxSp[j][i] = boxSp
            boxSp:setScale(boxScale[j][i])
            
            local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
            boxSign:setAnchorPoint(ccp(0.5, 0.5))
            boxSign:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(322,322+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(boxSign, 2)
            boxSign:setVisible(false)
            boxSign:setScale(0.7)
            self.boxSign[j][i] = boxSign
            
            local numBg = CCSprite:createWithSpriteFrameName("acDjjy_point.png")
            numBg:setAnchorPoint(ccp(0.5, 1))
            numBg:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(342,342+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(numBg, 2)
            
            local numLb = GetTTFLabel(dayData[i].num, 18)
            numLb:setAnchorPoint(ccp(0.5, 1))
            numLb:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(364,364+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(numLb, 3)
            -- numLb:setColor(ccc3(243, 209, 92))
            
            --可领取特效
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(322,322+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(lightSp, 1)
            -- 缩放
            local lightScale = (boxSp:getContentSize().width * boxScale[j][i]) / lightSp:getContentSize().width
            -- if i==5 then
            --     lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
            -- end
            lightSp:setScale(lightScale)
            local acRotate = CCRotateBy:create(1, 90)
            local acForever = CCRepeatForever:create(acRotate)
            lightSp:runAction(acForever)
            lightSp:setVisible(false)
            self.lightSp[j][i] = lightSp
            
            local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp1:setAnchorPoint(ccp(0.5, 0.5))
            lightSp1:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(322,322+20) - (j - 1) * yInterval))
            self.bgLayer:addChild(lightSp1, 1)
            lightSp1:setScale(lightScale)
            local acRotate1 = CCRotateBy:create(1, -90)
            local acForever1 = CCRepeatForever:create(acRotate1)
            lightSp1:runAction(acForever1)
            lightSp1:setVisible(false)
            self.lightSp1[j][i] = lightSp1
        end
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    titleBg:setAnchorPoint(ccp(0.5, 1))
    titleBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(755, 865)))
    self.bgLayer:addChild(titleBg)
    titleBg:setScaleX(600 / titleBg:getContentSize().width)
    titleBg:setScaleY(self:getYPos(185, 235) / titleBg:getContentSize().height)
    
    local pointLb = GetTTFLabel(getlocal("activity_djjy_point"), G_t5)
    pointLb:setAnchorPoint(ccp(0.5, 0.5))
    pointLb:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(815, 815 + 135)))
    self.bgLayer:addChild(pointLb, 3)
    
    local pointBgSp = CCSprite:createWithSpriteFrameName("acDjjy_point_bg.png")
    pointBgSp:setAnchorPoint(ccp(0.5, 0.5))
    pointBgSp:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(866,866+135)))
    self.bgLayer:addChild(pointBgSp, 3)
    
    local pointNumLb = GetTTFLabel(acVo.score, G_t5)
    pointNumLb:setAnchorPoint(ccp(0.5, 0.5))
    pointNumLb:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(866,866+135)))
    self.bgLayer:addChild(pointNumLb, 3)
    self.pointNumLb = pointNumLb
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(867,867+135)), 401, 402, "", "acDjjy_bar1.png", "acDjjy_bar2.png", 403)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    timerSprite:setPercentage(acVo.score / acVo.scoreNeed[#acVo.scoreNeed] * 100)
    
    for i = 1, #acVo.gift do
        local posX = 70 + acVo.scoreNeed[i] / acVo.scoreNeed[#acVo.scoreNeed] * (640 - 70 * 2)
        
        local gboxSp = GraySprite:createWithSpriteFrameName("daily_active_box_"..i..".png")
        gboxSp:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(820,820+135)))
        gboxSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(gboxSp, 2)
        self.gboxSp[4][i] = gboxSp
        -- gboxSp:setScale(0.7)
        
        local boxSp = LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..i..".png", boxClickHandler)
        boxSp:setTag(1000 + 4 * 10 + i)
        boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        boxSp:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(820,820+135)))
        self.bgLayer:addChild(boxSp, 2)
        self.boxSp[4][i] = boxSp
        -- boxSp:setScale(0.7)
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(posX + boxSp:getContentSize().width / 2.5, G_VisibleSizeHeight - self:getYPos(810,810+135) - boxSp:getContentSize().height / 2))
        self.bgLayer:addChild(boxSign, 2)
        boxSign:setVisible(false)
        self.boxSign[4][i] = boxSign
        
        local numBg = CCSprite:createWithSpriteFrameName("acDjjy_point.png")
        numBg:setAnchorPoint(ccp(0.5, 1))
        numBg:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(852,852+135)))
        self.bgLayer:addChild(numBg, 2)
        
        local numLb = GetTTFLabel(acVo.scoreNeed[i], 18)
        numLb:setAnchorPoint(ccp(0.5, 1))
        numLb:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(874,874+135)))
        self.bgLayer:addChild(numLb, 3)
        -- numLb:setColor(ccc3(243, 209, 92))
        
        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(820,820+135)))
        self.bgLayer:addChild(lightSp, 1)
        -- 缩放
        local lightScale = boxSp:getContentSize().width / lightSp:getContentSize().width
        -- if i==5 then
        --     lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
        -- end
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(1, 90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSp[4][i] = lightSp
        
        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5, 0.5))
        lightSp1:setPosition(ccp(posX, G_VisibleSizeHeight - self:getYPos(820,820+135)))
        self.bgLayer:addChild(lightSp1, 1)
        lightSp1:setScale(boxSp:getContentSize().width / lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1, -90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[4][i] = lightSp1
    end
    
    self:updateUI()
end

function acDjjyDialog:updateUI()
    local acVo = acDjjyVoApi:getAcVo()
    
    for j = 1, 3 do
        local timerSprite = tolua.cast(self.bgLayer:getChildByTag(j * 100 + 1), "CCProgressTimer")
        timerSprite:setPercentage(acVo.ch["day"..j] / acVo.rechargeMax[j] * 100)
        self.dayDescLbs[j]:setString(getlocal("activity_djjy_day_desc", {acVo.ch["day"..j]}))
    end
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    timerSprite:setPercentage(acVo.score / acVo.scoreNeed[#acVo.scoreNeed] * 100)
    self.pointNumLb:setString(acVo.score)
    
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    for j = 1, 4 do
        if(todayIdx < j and j <= 3)then
            self.frameSps[j]:setVisible(true)
        end
        
        local dayData = {}
        if(j <= 3)then
            dayData = acVo.taskList["day"..j]
        else
            dayData = acVo.gift
        end
        for i = 1, #dayData do
            local gboxSp = self.gboxSp[j][i]
            local boxSp = self.boxSp[j][i]
            local boxSign = self.boxSign[j][i]
            local lightSp = self.lightSp[j][i]
            local lightSp1 = self.lightSp1[j][i]
            
            if((j <= 3 and acVo.ch["day"..j] >= acVo.taskList["day"..j][i].num) or (j > 3 and acVo.score >= acVo.scoreNeed[i]))then
                gboxSp:setVisible(false)
                boxSp:setVisible(true)
            else
                gboxSp:setVisible(true)
                boxSp:setVisible(false)
            end
            
            if((j <= 3 and acVo.r["day"..j][i] == 0) or (j > 3 and acVo.sr[i] == 0))then
                boxSign:setVisible(false)
            else
                boxSign:setVisible(true)
            end
            
            if((j <= 3 and acVo.ch["day"..j] >= acVo.taskList["day"..j][i].num and acVo.r["day"..j][i] == 0) or (j > 3 and acVo.score >= acVo.scoreNeed[i] and acVo.sr[i] == 0))then
                local time = 0.1
                local rotate1 = CCRotateTo:create(time, 30)
                local rotate2 = CCRotateTo:create(time, -30)
                local rotate3 = CCRotateTo:create(time, 20)
                local rotate4 = CCRotateTo:create(time, -20)
                local rotate5 = CCRotateTo:create(time, 0)
                local delay = CCDelayTime:create(1)
                local acArr = CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                local seq = CCSequence:create(acArr)
                local repeatForever = CCRepeatForever:create(seq)
                boxSp:runAction(repeatForever)
                
                lightSp:setVisible(true)
                lightSp1:setVisible(true)
            else
                boxSp:stopAllActions()
                lightSp:setVisible(false)
                lightSp1:setVisible(false)
                boxSp:setRotation(0)
            end
        end
    end
end

function acDjjyDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acDjjyDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_duijinjiyu_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
