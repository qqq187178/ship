--军团锦标赛赛季结算面板
championshipWarSettleDialog = smallDialog:new()

function championshipWarSettleDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function championshipWarSettleDialog:showSettlementDialog(layerNum)
    local sd = championshipWarSettleDialog:new()
    sd:initSettlementDialog(layerNum)
end

function championshipWarSettleDialog:initSettlementDialog(layerNum)
    self.isTouch = true
    self.isUseAmi = true
    self.layerNum = layerNum
    
    local warCfg = championshipWarVoApi:getWarCfg()
    local grade = championshipWarVoApi:getGrade() or 1 --当前阶位
    local lastGrade = championshipWarVoApi:getLastGrade() --历史阶位
    local rank = championshipWarVoApi:getRank() --本场战斗排行
    local minGrade, maxGrade = 1, warCfg.warGradeLevel
    
    local rewardSize = 80
    local dialogWidth, dialogHeight = G_VisibleSizeWidth - 90, rewardSize + 200
    local showNum, spaceY = 3, 40
    local showTb = {}
    if grade == minGrade or grade == maxGrade then
        showNum = 2
        if grade == minGrade then
            showTb = {grade + 1, grade}
        else
            showTb = {grade, grade - 1}
        end
    else
        showTb = {grade + 1, grade, grade - 1}
    end
    dialogHeight = dialogHeight + showNum * 74 + (showNum - 1) * spaceY
    
    local fontSize = 22
    local rankLb, rankLbheight = G_getRichTextLabel(getlocal("championshipWar_allianceRank", {rank}), nil, fontSize, dialogWidth - 80, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
    
    local gradeStr, upgradeFlag = "", 0
    if tonumber(grade) > tonumber(lastGrade) then --升阶
        gradeStr = getlocal("championshipWar_upgrade_allianceGrade", {grade})
        upgradeFlag = 1
    elseif tonumber(grade) == tonumber(lastGrade) then --无变化
        gradeStr = getlocal("championshipWar_nochange_allianceGrade")
        upgradeFlag = 0
        
    else --降阶
        gradeStr = getlocal("championshipWar_decrease_allianceGrade", {grade})
        upgradeFlag = -1
    end
    local gradeLb, gradeLbheight = G_getRichTextLabel(gradeStr, nil, fontSize, dialogWidth - 80, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
    
    dialogHeight = dialogHeight + rankLbheight + gradeLbheight + 10
    
    local function close()
        self:close()
    end
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    local size = CCSizeMake(dialogWidth, dialogHeight)
    self.bgSize = size

    self.bgLayer = G_getNewDialogBg(size, getlocal("championshipWar_warSettle"), 28, nil, layerNum, true, close)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function () end)
    self.bgLayer:addChild(tvBg)
    
    self:show()
    
    rankLb:setAnchorPoint(ccp(0, 1))
    rankLb:setPosition(40, size.height - 60)
    self.bgLayer:addChild(rankLb)
    
    gradeLb:setAnchorPoint(ccp(0, 1))
    gradeLb:setPosition(40, rankLb:getPositionY() - rankLbheight - 10)
    self.bgLayer:addChild(gradeLb)
    
    local showTbStartY = gradeLb:getPositionY() - gradeLbheight - 20
    local posY = showTbStartY - spaceY

    local showPic, changePic, arrowPos
    local gradeFontSize = G_t19
    for k, v in pairs(showTb) do
        if v == grade then
            showPic = "champ_titleBg2.png"
            gradeFontSize = G_t21
        else
            showPic = "champ_titleBg1.png"
            gradeFontSize = G_t19
        end
        local gradeBg = CCSprite:createWithSpriteFrameName(showPic)
        gradeBg:setPosition(dialogWidth / 2, posY - gradeBg:getContentSize().height / 2)
        self.bgLayer:addChild(gradeBg)
        local gradeLb = GetTTFLabelWrap("- " .. getlocal("championshipWar_grade", {v}) .. " -", gradeFontSize, CCSizeMake(gradeBg:getContentSize().width - 80, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, nil, true)
        gradeLb:setPosition(gradeBg:getContentSize().width / 2, gradeBg:getContentSize().height / 2)
        gradeBg:addChild(gradeLb)
        
        if v == grade then
            local iconSp = CCSprite:createWithSpriteFrameName("champ_hexagonBg.png")
            iconSp:setScale(0.8)
            iconSp:setPosition(20, gradeBg:getContentSize().height / 2)
            gradeBg:addChild(iconSp)
            if upgradeFlag == 1 then
                changePic = "champ_arrowUp.png"
                arrowPos = ccp(dialogWidth - 50, gradeBg:getPositionY())
            elseif upgradeFlag == -1 then
                changePic = "champ_arrowDown.png"
                arrowPos = ccp(dialogWidth - 50, gradeBg:getPositionY())
            else
                changePic = nil
            end
            if changePic then
                local arrowSp = CCSprite:createWithSpriteFrameName(changePic)
                if upgradeFlag == 1 then
                    arrowSp:setAnchorPoint(ccp(0.5,1))
                else
                    arrowSp:setAnchorPoint(ccp(0.5,0))
                end
                arrowSp:setPosition(arrowPos)
                self.bgLayer:addChild(arrowSp, 3)
            end
        end
        posY = posY - gradeBg:getContentSize().height - spaceY
    end

    tvBg:setContentSize(CCSizeMake(size.width-4,showTbStartY-posY))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(size.width/2,posY)
    
    posY = posY * 0.5
    
    local lb=GetTTFLabel(getlocal("donateReward"),G_t4)
    lb:setAnchorPoint(ccp(0,0.5))
    lb:setPosition(40, posY)
    self.bgLayer:addChild(lb)
    
    local rewardSp = CCSprite:createWithSpriteFrameName("champ_coin.png")
    rewardSp:setScale(rewardSize / rewardSp:getContentSize().height)
    rewardSp:setAnchorPoint(ccp(0, 0.5))
    rewardSp:setPosition(lb:getPositionX() + lb:getContentSize().width + 10, lb:getPositionY())
    self.bgLayer:addChild(rewardSp)
    
    local coin = championshipWarVoApi:getRankReward()
    local numLb = GetTTFLabel("x"..coin, 22)
    numLb:setAnchorPoint(ccp(0, 0.5))
    numLb:setPosition(ccp(rewardSp:getContentSize().width + 5, rewardSize/2))
    rewardSp:addChild(numLb, 4)
    
    local function rewardHandler()
        if championshipWarVoApi:isRestBattle(true) == true then
            do return end
        end
        local function callback()
            self:close()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("receivereward_received_success"), 30)
        end
        championshipWarVoApi:rankRewardRequest(callback) --领取结算奖励
    end
    local rewardBtn = G_createBotton(self.bgLayer, ccp(dialogWidth - 120, rewardSp:getPositionY()), {getlocal("activity_continueRecharge_reward"), 24}, "BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png", rewardHandler, 1, -(self.layerNum - 1) * 20 - 4)
    local flag, state = championshipWarVoApi:isCanReceiveAllianceWarReward()
    if flag ~= true then
        rewardBtn:setEnabled(false)
    end
    
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(250)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end
