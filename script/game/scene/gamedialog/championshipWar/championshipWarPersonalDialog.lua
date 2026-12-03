championshipWarPersonalDialog = commonDialog:new()

function championshipWarPersonalDialog:new(layerNum)
    local nc = {
        layerNum = layerNum
    }
    setmetatable(nc, self)
    self.__index = self

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/nbSkill.plist")--信息条背景（nbSkillBorder1.png）
    
    G_ap("public/aliencampsite2", 1)

    G_ap("public/killRace/killRaceImage")
    return nc
end

function championshipWarPersonalDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self:refreshUI()
    
    self.eventListener = function(evetn, data)
        if data and data.refreshType == 1 then
            self:refreshBestNum()
        elseif data and data.refreshType == 2 then
            self:refreshUI(2)
        else
            self:refreshUI()
        end

        if data and data.refreshType == 3 then
            local buffList = championshipWarVoApi:getPBattleBuff() -- 当前需要选择的属性
            if SizeOfTable(buffList) > 0 then
                championshipWarVoApi:showSelectBuffDialog(self.layerNum+1)
            end
            self:refreshBestNum()
            self:refreshUI()
        end
    end
    eventDispatcher:addEventListener("championshipWarPersonalDialog.refreshUI", self.eventListener)
end

function championshipWarPersonalDialog:refreshUI(initShowType)
    local showType = 1
    if initShowType then
        showType = initShowType
    else
        if championshipWarVoApi:isEndBattle() == true then
            showType = 3
        elseif championshipWarVoApi:isSelectBuff() == true then
            showType = 2
        end
    end
    self:initScore(showType)
    self:initTop(showType)
    self:initCenter(showType)
    self:initBottom(showType)
end

function championshipWarPersonalDialog:initTop(showType)
    if self.titleBg and tolua.cast(self.titleBg, "CCSprite") then
        self.titleBg:removeFromParentAndCleanup(true)
        self.titleBg = nil
    end
    local bgPosY = G_VisibleSizeHeight - 86
    if self.scoreBg then
        bgPosY = self.scoreBg:getPositionY() - self.scoreBg:getContentSize().height - 10
        if G_isIphone5() == true or G_isIphoneX() == true then
            bgPosY = bgPosY - 10
        end
    end

    self.titleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
    self.titleBg:setAnchorPoint(ccp(0.5, 1))
    self.titleBg:setPosition(G_VisibleSizeWidth / 2, bgPosY)
    self.bgLayer:addChild(self.titleBg)
    if showType == 1 or showType == 3 then
        local titleBgW = self.titleBg:getContentSize().width

        local state, time = championshipWarVoApi:getWarState()
        local tiemStr = ""
        if state == 10 then
            tiemStr = getlocal("championshipWar_personal_endTime") .. GetTimeForItemStrState(time)
        else
            tiemStr = getlocal("championshipWar_personal_endTips")
        end
        self.timeLb = GetTTFLabel(tiemStr, G_t5)
        self.timeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.timeLb:setPosition(self.titleBg:getContentSize().width / 2, self.titleBg:getContentSize().height/2)
        self.titleBg:addChild(self.timeLb)
        local function onTouchInfo()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local warCfg = championshipWarVoApi:getWarCfg()
            local args = {
                [6] = {warCfg.extraStageReward},
            }
            local textFormatTb = {
                [6] = {richFlag = true, richColor = {nil, G_ColorYellowPro, nil}},
            }
            local tabStr = {}
            for k = 1, 7 do
                local str = getlocal("championshipWar_personal_tip"..k, args[k])
                table.insert(tabStr, str)
            end
            local titleStr = getlocal("activity_baseLeveling_ruleTitle")
            require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
            tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, titleStr, tabStr, nil, 25, textFormatTb)
        end
        local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", onTouchInfo)
        local infoMenu = CCMenu:createWithItem(infoBtn)
        infoMenu:setPosition(ccp(self.titleBg:getContentSize().width + 10 + infoBtn:getContentSize().width / 2, self.titleBg:getContentSize().height / 2))
        infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.titleBg:addChild(infoMenu)
        if showType == 1 then
            local cfg = championshipWarVoApi:getWarCfg()
            local leftNumLb=GetTTFLabelWrap(getlocal("alienTower_leftNum",{championshipWarVoApi:getAttackNum(),cfg.singleWarTimes}),G_t5,CCSizeMake(G_getLS(150, 220),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            leftNumLb:setAnchorPoint(ccp(0,1))
            leftNumLb:setPosition(-(G_VisibleSizeWidth-titleBgW)/2+20,-5)
            self.titleBg:addChild(leftNumLb)

            -- 属性选择
            local function showAttInfo()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
                self:showBuffSD()
            end
            local btnScale = 1
            local attBtn = G_addBtn(self.titleBg, self.layerNum, ccp(leftNumLb:getPositionX()+G_getW(leftNumLb)+10, leftNumLb:getPositionY()-G_getH(leftNumLb)/2), getlocal("newhero_hero_detail"), "killRace_attBg.png", "killRace_attBg.png", showAttInfo, {anchorCcp=ccp(0, 0.5),touchNum=4, scale=btnScale, lbTag=11})
            local tabBtnLabel=tolua.cast(attBtn:getChildByTag(11),"CCLabelTTF")
            tabBtnLabel:setScale(1/btnScale)
        end
    elseif showType == 2 then
        local titleLb = GetTTFLabel(getlocal("championshipWar_selectProperty"), G_t5)
        titleLb:setPosition(self.titleBg:getContentSize().width / 2, self.titleBg:getContentSize().height / 2)
        self.titleBg:addChild(titleLb)
    end
end

function championshipWarPersonalDialog:refreshBestNum()
    local scoreNum = championshipWarVoApi:getBestScore()
    if scoreNum > self.prevBestScore then
        if self.scoreBg and tolua.cast(self.scoreBg, "CCSprite") then
            local scoreBg = tolua.cast(self.scoreBg, "CCSprite")
            local bestBg = scoreBg:getChildByTag(10)
            local bestNum = bestBg:getChildByTag(10)
            bestNum = tolua.cast(bestNum, "CCLabelTTF")
            -- local bestNumStrokeLb = tolua.cast(bestNum:getChildByTag(10), "CCLabelTTF")
            self.prevBestScore = scoreNum
            for i=1,2 do
                local particleSystem = CCParticleSystemQuad:create("public/textShine" ..  i .. ".plist")
                particleSystem:setScale(1)
                particleSystem:setPosition(ccp(bestBg:getContentSize().width / 2, 0))
                particleSystem:setAutoRemoveOnFinish(true)
                bestBg:addChild(particleSystem, 10)
            end
            local arr = CCArray:create()
            arr:addObject(CCDelayTime:create(0.3))
            arr:addObject(CCCallFunc:create(function()
                if bestNum then
                    bestNum:removeFromParentAndCleanup(true)
                    bestNum = nil
                end
                bestNum = GetBMLabel(self.prevBestScore,G_FontAlliance)
                bestNum:setScale(0.45)
                bestNum:setPosition(bestBg:getContentSize().width / 2, 90)
                bestNum:setTag(10)
                bestBg:addChild(bestNum, 2)

                -- bestNumStrokeLb:setString(bestNum:getString())
                -- bestNumStrokeLb:setPosition(bestNum:getContentSize().width / 2 + 2, bestNum:getContentSize().height / 2 - 2)
                bestNum:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.3, 0.8),CCScaleTo:create(0.3, 0.45)))
            end))
            bestBg:runAction(CCSequence:create(arr))
        end
    end
end

function championshipWarPersonalDialog:initScore(showType)
    if self.scoreBg and tolua.cast(self.scoreBg, "CCSprite") then
        self.scoreBg:removeFromParentAndCleanup(true)
        self.scoreBg = nil
    end
    
    if showType == 1 or showType == 2 then
        local bgH = 150
        if G_isIphone5() == true or G_isIphoneX() == true then
            bgH = 160
        end
        local function bgTouch()

        end
        self.scoreBg = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1), bgTouch)
        self.scoreBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, bgH))
        self.scoreBg:setAnchorPoint(ccp(0.5, 1))
        self.scoreBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 86)
        self.scoreBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        self.bgLayer:addChild(self.scoreBg)

        local scoreItemSpace = 20 --横向间距
        local bestBg = CCSprite:createWithSpriteFrameName("champ_personal_best.png")
        bestBg:setAnchorPoint(ccp(0,1))
        bestBg:setPosition(scoreItemSpace, self.scoreBg:getContentSize().height)
        bestBg:setTag(10)
        self.scoreBg:addChild(bestBg)

        local function iTouch()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            championshipWarVoApi:showLastResult(self.layerNum+1)
        end
        G_addSp(bestBg, ccp(G_getW(bestBg)-2, G_getH(bestBg)), "killRace_iBlue.png", {anchorCcp=ccp(1, 1), childNum=2, touchNum=4, layerNum=self.layerNum,callFun=iTouch})    

        local bestLb = GetTTFLabel(getlocal("championshipWar_personal_best"), 18, true)
        bestLb:setAnchorPoint(ccp(0.5,0.5))
        bestLb:setPosition(bestBg:getContentSize().width / 2, 38)
        bestBg:addChild(bestLb)
        if self.prevBestScore == nil then
            self.prevBestScore = championshipWarVoApi:getBestScore()
        end
        local bestNum = GetBMLabel(self.prevBestScore,G_FontAlliance)
        bestNum:setScale(0.45)
        bestNum:setPosition(bestBg:getContentSize().width / 2, 90)
        bestNum:setTag(10)
        bestBg:addChild(bestNum, 2)

        --添加描边效果
        -- local bestNumStrokeLb = GetTTFLabel(bestNum:getString(), bestNum:getFontSize(), bestNum:getFontName())
        -- bestNumStrokeLb:setPosition(bestNum:getContentSize().width / 2 + 2, bestNum:getContentSize().height / 2 - 2)
        -- bestNumStrokeLb:setColor(ccc3(0,0,0))
        -- bestNumStrokeLb:setTag(10)
        -- bestNum:addChild(bestNumStrokeLb, -1)
        
        local function onRewardBtn()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            -- print("cjl --------->>>  奖励")
            championshipWarVoApi:showFiveStageRewardDialog(false, self.layerNum + 1)
        end
        local rewardBtn = GetButtonItem("champ_giftBox.png","champ_giftBox.png","champ_giftBox.png", onRewardBtn)
        rewardBtn:setAnchorPoint(ccp(0.5, 0.5))
        local rewardMenu = CCMenu:createWithItem(rewardBtn)
        rewardMenu:setPosition(ccp(self.scoreBg:getContentSize().width - scoreItemSpace - rewardBtn:getContentSize().width / 2, self.scoreBg:getContentSize().height / 2))
        rewardMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.scoreBg:addChild(rewardMenu)

        local cfg = championshipWarVoApi:getWarCfg()
        local surplusNum = cfg.buffStageNum - ((championshipWarVoApi:getCurrentCheckpointId() - 1) % cfg.buffStageNum)
        
        local scoreLbX = bestBg:getPositionX() + bestBg:getContentSize().width + 10
        local lbW = self.scoreBg:getContentSize().width - scoreLbX - rewardBtn:getContentSize().width - scoreItemSpace - 10
        local lbStr = getlocal("championshipWar_personal_checkpoint_tips", {championshipWarVoApi:getCurrentCheckpointId() - 1, surplusNum})
        local scoreLb = GetTTFLabelWrap(lbStr, G_t4, CCSizeMake(lbW, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        scoreLb:setAnchorPoint(ccp(0, 0))
        scoreLb:setPosition(scoreLbX, self.scoreBg:getContentSize().height / 2)
        self.scoreBg:addChild(scoreLb)

        local ownStarNum = championshipWarVoApi:getStarNum(championshipWarVoApi:getAttackNum()) --已获得的星星数
        local surplusStarNum = ownStarNum - championshipWarVoApi:getCostStarNum(championshipWarVoApi:getAttackNum()) --剩余的星星数
        local lb1 = GetTTFLabel(getlocal("activity_vipAction_had") .. "：" .. ownStarNum, 20)
        lb1:setAnchorPoint(ccp(0, 1))
        lb1:setPosition(scoreLb:getPositionX(), scoreLb:getPositionY() - 10)
        self.scoreBg:addChild(lb1)
        local starSp1 = CCSprite:createWithSpriteFrameName("champ_juan.png")
        starSp1:setScale((lb1:getContentSize().height + 10) / starSp1:getContentSize().height)
        starSp1:setPosition(lb1:getPositionX() + lb1:getContentSize().width + starSp1:getContentSize().width * starSp1:getScale() / 2, lb1:getPositionY() - lb1:getContentSize().height / 2)
        self.scoreBg:addChild(starSp1)
        local lb2 = GetTTFLabel("，" .. getlocal("expeditionSurplus") .. "：" .. surplusStarNum, 20)
        lb2:setAnchorPoint(ccp(0, 1))
        lb2:setPosition(starSp1:getPositionX() + starSp1:getContentSize().width * starSp1:getScale() / 2, lb1:getPositionY())
        self.scoreBg:addChild(lb2)
        local starSp2 = CCSprite:createWithSpriteFrameName("champ_juan.png")
        starSp2:setScale((lb2:getContentSize().height + 10) / starSp2:getContentSize().height)
        starSp2:setPosition(lb2:getPositionX() + lb2:getContentSize().width + starSp2:getContentSize().width * starSp2:getScale() / 2, lb2:getPositionY() - lb2:getContentSize().height / 2)
        self.scoreBg:addChild(starSp2)
    end
end

function championshipWarPersonalDialog:initCenter(showType)
    if self.contentBg and tolua.cast(self.contentBg, "CCSprite") then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    if self.contentTv and tolua.cast(self.contentTv, "LuaCCTableView") then
        self.contentTv:removeFromParentAndCleanup(true)
        self.contentTv = nil
    end

    if showType == 1 or showType == 2 then
        local contentBgY = self.titleBg:getPositionY() - self.titleBg:getContentSize().height - 10
        if G_isIphone5() == true or G_isIphoneX() == true then
            contentBgY = contentBgY - 10
        end
        if showType == 1 then
            contentBgY = contentBgY - 20
        end
        self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function()end)
        self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, contentBgY - 200))
        self.contentBg:setAnchorPoint(ccp(0.5, 1))
        self.contentBg:setPosition(ccp(G_VisibleSizeWidth / 2, contentBgY))
        self.bgLayer:addChild(self.contentBg)
    end
    
    if showType == 1 then
        self:initCheckPointTv()
        do return end
        --[[下面是坦克的逻辑代码
        local troops = championshipWarVoApi:getCurrentCheckpointTroops()
        if troops then
            local space = 15
            local iconSize = 85
            local iconSpace = 12
            if G_isIphone5()==true then
                space, iconSpace = 20, 16
            elseif G_isIphoneX() == true then
                space, iconSpace = 25, 18
                iconSize = 100
            end
            local posY = self.contentBg:getContentSize().height - space - 3
            local titleStrTb = {getlocal("championshipWar_personal_easy"), getlocal("championshipWar_personal_medium"), getlocal("championshipWar_personal_difficulty")}
            local cfg = championshipWarVoApi:getWarCfg()
            local ratioCount = SizeOfTable(cfg.getStarRatio)
            local checkpointIconId = championshipWarVoApi:getCurrentCheckpointIconId()
            for k, v in ipairs(cfg.getStarRatio) do
                if troops[k] then
                    local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), function()end)
                    titleBg:setContentSize(CCSizeMake(self.contentBg:getContentSize().width - 55, titleBg:getContentSize().height))
                    titleBg:setAnchorPoint(ccp(0, 1))
                    titleBg:setPosition(10, posY)
                    self.contentBg:addChild(titleBg)
                    local titleLb = GetTTFLabel(titleStrTb[k], 24, true)
                    titleLb:setAnchorPoint(ccp(0, 0.5))
                    titleLb:setPosition(15, titleBg:getContentSize().height / 2)
                    titleLb:setColor(G_ColorYellowPro)
                    titleBg:addChild(titleLb)
                    posY = posY - titleBg:getContentSize().height - iconSpace
                    local iconId = checkpointIconId[k] or playerVoApi:getDefaultPic(1)
                    local iconFrameId = cfg.npcIconFrame[k] or {}
                    local iconSp = playerVoApi:getPlayerPhotoSpGroup(iconId,iconFrameId,nil,nil,nil,"playerPhoto_defaultBox.png")
                    iconSp:setScale(iconSize / iconSp:getContentSize().height)
                    iconSp:setPosition(30 + iconSp:getContentSize().width * iconSp:getScale() / 2, posY - iconSp:getContentSize().height * iconSp:getScale() / 2)
                    self.contentBg:addChild(iconSp)
                    local fight = championshipWarVoApi:getCheckpointFight(k)
                    local troopNum = 0
                    for m, n in pairs(troops[k]) do
                        if n[1] then
                            troopNum = troopNum + 1
                        end
                    end
                    local fightLb = GetTTFLabel(getlocal("alliance_info_power") .. FormatNumber(fight), 20)
                    local troopNumLb = GetTTFLabel(getlocal("championshipWar_personal_troopNum") .. troopNum, 20)
                    local rewardLb = GetTTFLabel(getlocal("donateReward"), 20)
                    local starSp = CCSprite:createWithSpriteFrameName("champ_juan.png")
                    local starNumLb = GetTTFLabel("x" .. v, 20)
                    fightLb:setAnchorPoint(ccp(0, 0))
                    troopNumLb:setAnchorPoint(ccp(0, 0.5))
                    rewardLb:setAnchorPoint(ccp(0, 1))
                    troopNumLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width * iconSp:getScale() / 2 + 20, iconSp:getPositionY())
                    fightLb:setPosition(troopNumLb:getPositionX(), troopNumLb:getPositionY() + troopNumLb:getContentSize().height / 2 + 10)
                    rewardLb:setPosition(troopNumLb:getPositionX(), troopNumLb:getPositionY() - troopNumLb:getContentSize().height / 2 - 10)
                    starSp:setScale((rewardLb:getContentSize().height + 10) / starSp:getContentSize().height)
                    starSp:setPosition(rewardLb:getPositionX() + rewardLb:getContentSize().width + starSp:getContentSize().width * starSp:getScale() / 2, rewardLb:getPositionY() - rewardLb:getContentSize().height / 2)
                    starNumLb:setAnchorPoint(ccp(0, 1))
                    starNumLb:setPosition(starSp:getPositionX() + starSp:getContentSize().width * starSp:getScale() / 2, rewardLb:getPositionY())
                    self.contentBg:addChild(fightLb)
                    self.contentBg:addChild(troopNumLb)
                    self.contentBg:addChild(rewardLb)
                    self.contentBg:addChild(starSp)
                    self.contentBg:addChild(starNumLb)
                    posY = iconSp:getPositionY() - iconSp:getContentSize().height * iconSp:getScale() / 2
                    if k ~= ratioCount then
                        posY = posY - iconSpace
                        local lineSp = CCSprite:createWithSpriteFrameName("LineCross.png")
                        --LuaCCScale9Sprite:createWithSpriteFrameName("modifiersLine2.png", CCRect(2, 0, 1, 2), function()end)
                        --lineSp:setContentSize(CCSizeMake(self.contentBg:getContentSize().width - 18, 2))
                        lineSp:setAnchorPoint(ccp(0.5, 1))
                        lineSp:setPosition(self.contentBg:getContentSize().width / 2, posY)
                        self.contentBg:addChild(lineSp)
                        posY = posY - lineSp:getContentSize().height
                    end
                    posY = posY - space
                    local function touchAttackHandler()
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local state = championshipWarVoApi:getWarState()
                        if state ~= 10 then
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                            do return end
                        end
                        if self.isQuickBattle == true then
                            -- print("cjl --------->>> 扫荡...", titleStrTb[k])
                            local tid = championshipWarVoApi:getCurrentCheckpointId()
                            print("tid----->>>", tid)
                            local function quickBattle(report)
                                local function battleResultHandler() --战斗结算页面关闭后弹出每五关的奖励页面
                                    local function refresh() --刷新一些页面
                                        eventDispatcher:dispatchEvent("championshipWarPersonalDialog.refreshUI", {refreshType = 1})
                                    end
                                    local warCfg = championshipWarVoApi:getWarCfg()
                                    if tid > 0 and tid % warCfg.extraStageReward == 0 then --达到5关标准
                                        championshipWarVoApi:showFiveStageRewardDialog(true, self.layerNum + 1, refresh)
                                    else
                                        refresh()
                                    end
                                end
                                -- print("k,report.star------->>>", k, report.star)
                                local result = {star = report.star / k, diffId = k}
                                championshipWarVoApi:showPersonalWarBattleResultDialog(true, result, true, self.layerNum + 1, battleResultHandler)
                            end
                            championshipWarVoApi:personalWarRaid(tid, k, quickBattle)
                        else
                            -- print("cjl --------->>> 去设置部队页面...", titleStrTb[k])
                            championshipWarVoApi:showPersonalWarTroopDialog(k, self.layerNum + 1)
                        end
                    end
                    local attackBtn = GetButtonItem("IconAttackBtn.png","IconAttackBtn_Down.png","IconAttackBtn.png", touchAttackHandler)
                    local attackMenu = CCMenu:createWithItem(attackBtn)
                    attackMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    attackMenu:setPosition(self.contentBg:getContentSize().width - 35 - attackBtn:getContentSize().width * attackBtn:getScale() / 2, iconSp:getPositionY())
                    self.contentBg:addChild(attackMenu)
                end
            end
        end
        ]]
    elseif showType == 2 then
        -- self.contentBg:setOpacity(0)
        local buffData = championshipWarVoApi:getSelectBuffData()
        if buffData then
            local fontSize = 20
            local buffSize = SizeOfTable(buffData)
            local itemSpace = 170
            local posY = self.contentBg:getContentSize().height
            for k, v in pairs(buffData) do
                local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("champ_attBg.png", CCRect(240, 10, 1, 1), function()end)
                bgSp:setContentSize(CCSizeMake(self.contentBg:getContentSize().width, itemSpace-10))
                bgSp:setAnchorPoint(ccp(0.5, 1))
                bgSp:setPosition(self.contentBg:getContentSize().width / 2, posY)
                self.contentBg:addChild(bgSp)

                local function touchSelectHandler()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local state = championshipWarVoApi:getWarState()
                    if state ~= 10 then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                        do return end
                    end
                    -- print("cjl --------->>> 选择属性", k)
                    local ownStarNum = championshipWarVoApi:getStarNum(championshipWarVoApi:getAttackNum()) --已获得的星星数
                    local surplusStarNum = ownStarNum - championshipWarVoApi:getCostStarNum(championshipWarVoApi:getAttackNum()) --剩余的星星数
                    if surplusStarNum < v.starNum then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_starNoEnough"), 30)
                        do return end
                    end
                    local pIndex = championshipWarVoApi:getPBattleBuffSelectNum()+1
                    championshipWarVoApi:selectProperty(k, function()
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_selectPropertySuccceed"), 30)
                        self:refreshUI()
                    end, pIndex)
                end
                local iconSize = 100
                local icon = CCSprite:createWithSpriteFrameName(v.icon)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setScale(iconSize / icon:getContentSize().height)
                icon:setPosition(10 + iconSize / 2, bgSp:getContentSize().height / 2)
                bgSp:addChild(icon)

                local btnScale = 0.8
                local selectBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png", touchSelectHandler, nil, getlocal("dailyAnswer_tab1_btn"), 24 / btnScale)
                selectBtn:setScale(btnScale)
                local selectMenu = CCMenu:createWithItem(selectBtn)
                selectMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                selectMenu:setPosition(bgSp:getContentSize().width - selectBtn:getContentSize().width * btnScale / 2 - 10, icon:getPositionY() - selectBtn:getContentSize().height * btnScale / 2)
                bgSp:addChild(selectMenu)

                local costLb = GetTTFLabel(getlocal("willLostNums",{""}), fontSize)
                local costNumLb = GetTTFLabel(tostring(v.starNum), fontSize)
                local starSp = CCSprite:createWithSpriteFrameName("champ_juan.png")
                starSp:setScale((costNumLb:getContentSize().height + 10) / starSp:getContentSize().height)
                starSp:setPosition(selectMenu:getPositionX() + 20, selectMenu:getPositionY() + selectBtn:getContentSize().height * btnScale / 2 + starSp:getContentSize().height * starSp:getScale() / 2 + 10)
                bgSp:addChild(starSp)

                costLb:setAnchorPoint(ccp(1, 0.5))
                costLb:setPosition(starSp:getPositionX() - starSp:getContentSize().width * starSp:getScale() / 2, starSp:getPositionY())
                bgSp:addChild(costLb)

                costNumLb:setAnchorPoint(ccp(0, 0.5))
                costNumLb:setPosition(starSp:getPositionX() + starSp:getContentSize().width * starSp:getScale() / 2, starSp:getPositionY())
                bgSp:addChild(costNumLb)

                local desclBWidth = bgSp:getContentSize().width - iconSize - selectBtn:getContentSize().width * btnScale - 50
                local descLb, descLbHeight = G_getRichTextLabel(v.desc, nil, fontSize, desclBWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
                descLb:setAnchorPoint(ccp(0, 1))
                descLb:setPosition(icon:getPositionX() + iconSize / 2 + 10, icon:getPositionY() + descLbHeight / 2)
                bgSp:addChild(descLb)

                posY = posY - itemSpace
            end
        end
    elseif showType == 3 then
        self:initPersonalResult()
    end
end

function championshipWarPersonalDialog:initCheckPointTv()
    local totalNum = championshipWarVoApi:getTotalStageNum()
    local singleNum = 5
    local cellNum = math.ceil(totalNum/singleNum)
    local function tvCallBack(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return cellNum
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(self.contentBg:getContentSize().width, 130)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local cellW, cellH = self.contentBg:getContentSize().width, 130
            local singleWidth = cellW/singleNum
            local pointIndex
            local starNum--关卡所得星数
            local starSingeW
            local checkpointIconId = championshipWarVoApi:getCurrentCheckpointId()
            local function clickPointHandler(hd,fn,idx)
                if self and self.contentTv and self.contentTv:getScrollEnable()==true then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if idx == checkpointIconId then
                        local state = championshipWarVoApi:getWarState()
                        if state ~= 10 then
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                            do return end
                        end
                        championshipWarVoApi:showEnemyInfoDialog(self.layerNum)
                    end
                end
            end
            for i=1,singleNum do
                pointIndex = index * singleNum + i
                if pointIndex <= totalNum then
                    local pointSp
                    local spPic = pointIndex%3==0 and "champ_personal_boss.png" or  "champ_personal_normal.png"
                    if pointIndex > checkpointIconId then
                        pointSp = GraySprite:createWithSpriteFrameName(spPic)
                    else
                        pointSp = LuaCCSprite:createWithSpriteFrameName(spPic,clickPointHandler)
                        pointSp:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
                    end
                    pointSp:setTag(pointIndex)  
                    pointSp:setAnchorPoint(ccp(0.5,1))
                    pointSp:setPosition(ccp(singleWidth/2+(i-1)*singleWidth,cellH-10))
                    cell:addChild(pointSp)

                    if pointIndex == checkpointIconId then
                        local curSp = CCSprite:createWithSpriteFrameName("champ_curIcon.png")
                        curSp:setAnchorPoint(ccp(0.5,0.5))
                        curSp:setPosition(ccp(pointSp:getContentSize().width * 0.5, pointSp:getContentSize().height * 0.5))
                        pointSp:addChild(curSp)
                        local delay=CCDelayTime:create(0.5)
                        local scaleTo=CCScaleTo:create(0.2,1.2)
                        local scaleTo1=CCScaleTo:create(0.2,1)

                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(scaleTo)
                        acArr:addObject(scaleTo1)
                        local seq=CCSequence:create(acArr)
                        local repeatForever=CCRepeatForever:create(seq)
                        curSp:runAction(repeatForever)
                    end

                    local lb=GetBMLabel(pointIndex,G_FontAlliance)
                    lb:setAnchorPoint(ccp(0.5,0.5))
                    lb:setScale(0.16)
                    lb:setPosition(pointSp:getContentSize().width*0.5,pointSp:getContentSize().height-18)
                    pointSp:addChild(lb)

                    starNum = championshipWarVoApi:getBattleStarNum(pointIndex)
                    starSingeW = (singleWidth-30)/3
                    for j=1,3 do
                        local starPic = j > starNum and "starIconEmpty.png" or "StarIcon.png"
                        local starSp = CCSprite:createWithSpriteFrameName(starPic)
                        starSp:setScale(0.9)
                        starSp:setAnchorPoint(ccp(0.5,0))
                        starSp:setPosition(ccp(pointSp:getPositionX() - (singleWidth-30)/2 + starSingeW/2 + (j-1)*starSingeW,8))
                        cell:addChild(starSp)
                    end
                end
            end
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.contentTv = LuaCCTableView:createWithEventHandler(hd,self.contentBg:getContentSize(), nil)
    self.contentTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.contentTv:setMaxDisToBottomOrTop(100)
    self.contentTv:setPosition(15, self.contentBg:getPositionY()-self.contentBg:getContentSize().height)
    self.bgLayer:addChild(self.contentTv)
end

function championshipWarPersonalDialog:initPersonalResult()
    local cellNum = 3
    local cellHeightTb = {}
    local lineSpace = 60
    for i = 1, cellNum do
        local height = 27
        if i == 1 then
            height = height + 20 + lineSpace * 2 + 20
        else
            height = height + 20
            local descTb
            if i == 2 then
                local maxStageNum, maxFirst = championshipWarVoApi:getMaxStageNumAndFirst()
                descTb = {
                    {getlocal("championshipWar_allianceCheckpointNum", {championshipWarVoApi:getAllianceStageNum(), maxStageNum}), {nil, G_ColorRed, nil}},
                    {getlocal("championshipWar_addFirstValue", {championshipWarVoApi:getFirst(), maxFirst}), {nil, G_ColorRed, nil}},
                }
            elseif i == 3 then
                descTb = championshipWarVoApi:getTotalBuffDescStr(true)
            end
            if descTb then
                for k, v in pairs(descTb) do
                    local lb, lbHeight = G_getRichTextLabel(v[1], nil, G_t6, (G_VisibleSizeWidth - 30) - 80, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
                    height = height + lbHeight + 10
                end
            end
            height = height + 20
        end
        cellHeightTb[i] = height
    end

    local function tvCallBack(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return cellNum
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(G_VisibleSizeWidth - 30, cellHeightTb[index + 1] + 20)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local cellW, cellH = G_VisibleSizeWidth - 30, cellHeightTb[index + 1]
            
            local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("aliencampsite_titleBkg_v2.png",CCRect(181,31,1,1), function()end)
            bgSp:setContentSize(CCSizeMake(cellW, cellH))
            bgSp:setPosition(cellW / 2, 20 + cellH / 2)
            cell:addChild(bgSp)

            local titleStr = ""
            if index == 0 then
                titleStr = getlocal("championshipWar_personal_score")
            elseif index == 1 then
                titleStr = getlocal("championshipWar_alliance_score")
            elseif index == 2 then
                titleStr = getlocal("battlebuff_overview")
            end
            local titleLb = GetTTFLabel(titleStr, G_t10)
            titleLb:setAnchorPoint(ccp(0.5,1))
            titleLb:setPosition(bgSp:getContentSize().width / 2, bgSp:getContentSize().height - 10)
            -- titleLb:setColor(G_ColorYellowPro)
            bgSp:addChild(titleLb)

            if index == 0 then
                local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2), function()end)
                nameBg:setContentSize(CCSizeMake(bgSp:getContentSize().width - 5, nameBg:getContentSize().height))
                nameBg:setAnchorPoint(ccp(0.5, 0))
                nameBg:setPosition(bgSp:getContentSize().width / 2, bgSp:getContentSize().height - 27- 20-lineSpace)
                bgSp:addChild(nameBg)
                local nameTb = {
                    -- {str = getlocal("championshipWar_round"), posX = nameBg:getContentSize().width * 0.1},
                    {str = getlocal("championshipWar_score"), posX = nameBg:getContentSize().width * 0.25},
                    {str = getlocal("serverwar_point"), posX = nameBg:getContentSize().width * 0.5},
                    {str = getlocal("championshipWar_getProperty"), posX = nameBg:getContentSize().width * 0.75},
                }
                for k, v in pairs(nameTb) do
                    local nameLb = GetTTFLabel(v.str, G_t4)
                    nameLb:setAnchorPoint(ccp(0.5,0.5))
                    nameLb:setPosition(v.posX, lineSpace/2)
                    nameBg:addChild(nameLb)
                end
                -- local cfg = championshipWarVoApi:getWarCfg()
                -- local bestAttackNum = championshipWarVoApi:getBestAttackNum() --最优轮次
                local posY = nameBg:getPositionY() - lineSpace
                local firstLbBg
                -- for i = 1, attackNum do
                    local attrRate = championshipWarVoApi:getAttrRate(i)
                    local starNum, checkpointNum = championshipWarVoApi:getStarNum(i)
                    local integral = championshipWarVoApi:getPersonalIntegral(i)
                    local valueTb = {
                        -- tostring(i),
                        getlocal("championshipWar_scoreDesc", {checkpointNum, starNum}),
                        tostring(integral),
                        "+" .. (attrRate * 100) .. "%",
                    }
                    local lbBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2), function()end)
                    lbBg:setContentSize(CCSizeMake(bgSp:getContentSize().width - 6, lbBg:getContentSize().height))
                    lbBg:setAnchorPoint(ccp(0.5, 0))
                    lbBg:setPosition(bgSp:getContentSize().width / 2, posY)
                    bgSp:addChild(lbBg)
                    -- if i == bestAttackNum and firstLbBg then
                    --     local tempPosY = lbBg:getPositionY()
                    --     lbBg:setPositionY(firstLbBg:getPositionY())
                    --     firstLbBg:setPositionY(tempPosY)
                    -- end
                    -- if firstLbBg == nil then
                    --     firstLbBg = lbBg
                    -- end
                    for k, v in pairs(valueTb) do
                        local lb = GetTTFLabel(v, G_t6)
                        lb:setAnchorPoint(ccp(0.5,0.5))
                        lb:setPosition(nameTb[k].posX, lineSpace/2)
                        -- if i == bestAttackNum then
                        --     lb:setColor(G_ColorYellowPro)
                        -- end
                        lbBg:addChild(lb)
                        -- if k == 2 then
                        if k==1 then
                            local starSp = CCSprite:createWithSpriteFrameName("champ_juan.png")
                            starSp:setScale((lb:getContentSize().height + 10) / starSp:getContentSize().height)
                            starSp:setPosition(lb:getPositionX() + lb:getContentSize().width / 2 + starSp:getContentSize().width * starSp:getScale() / 2, lb:getPositionY())
                            lbBg:addChild(starSp)
                        end
                    end
                    posY = posY - lineSpace
                -- end
            else
                local descTb
                if index == 1 then
                    local maxStageNum, maxFirst = championshipWarVoApi:getMaxStageNumAndFirst()
                    descTb = {
                        {getlocal("championshipWar_allianceCheckpointNum", {championshipWarVoApi:getAllianceStageNum(), maxStageNum}), {nil, G_ColorRed, nil}},
                        {getlocal("championshipWar_addFirstValue", {championshipWarVoApi:getFirst(), maxFirst}), {nil, G_ColorRed, nil}},
                    }
                elseif index == 2 then
                    descTb = championshipWarVoApi:getTotalBuffDescStr(true)
                end
                if descTb then
                    local lbPosY = bgSp:getContentSize().height - 27 - 20
                    for k, v in pairs(descTb) do
                        local lb, lbHeight = G_getRichTextLabel(v[1], nil, G_t6, bgSp:getContentSize().width - 80, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
                        lb:setAnchorPoint(ccp(0, 1))
                        lb:setPosition(40, lbPosY)
                        bgSp:addChild(lb)
                        lbPosY = lbPosY - lbHeight - 10
                    end
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.contentTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 30, self.titleBg:getPositionY() - self.titleBg:getContentSize().height - 180), nil)
    self.contentTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.contentTv:setMaxDisToBottomOrTop(100)
    self.contentTv:setPosition(15, 170)
    self.bgLayer:addChild(self.contentTv)
end

function championshipWarPersonalDialog:initBottom(showType)
    if self.bottomNode and tolua.cast(self.bottomNode, "CCNode") then
        self.bottomNode:removeAllChildrenWithCleanup(true)
    else
        self.bottomNode = CCNode:create()
        self.bgLayer:addChild(self.bottomNode)
    end
    local btnScale = 1
    local btnY = 100
    local pBattleEndFlag = championshipWarVoApi:checkIfEndPersonalBattle()
    if showType == 1 or showType == 3 then
        local cfg = championshipWarVoApi:getWarCfg()
        local hasLeftBtn = true
        local resetBtn, resetMenu, countLb
        if showType == 1 then
            self.isQuickBattle = nil
            local function touchRankHandler()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local state = championshipWarVoApi:getWarState()
                if state ~= 10 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                    do return end
                end
                -- print("cjl --------->>> 排行")
                championshipWarVoApi:showRankDialog(self.layerNum + 1, 1)
            end
            
            local rankBtn = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png", touchRankHandler, nil, getlocal("alienMines_rank"), 24 / btnScale)
            rankBtn:setScale(btnScale)
            local rankMenu = CCMenu:createWithItem(rankBtn)
            rankMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            rankMenu:setPosition(G_VisibleSizeWidth/2 - 180, btnY)
            self.bottomNode:addChild(rankMenu)

            -- 自动战斗
            local function atuoFightFunc()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                championshipWarVoApi:showAutoFightTroopsDialog(nil, self.layerNum+1, self)
            end
            local autoFightBtn = G_addBtn(self.bottomNode, self.layerNum, ccp(G_VisibleSizeWidth/2 + 180, btnY), getlocal("championshipWar_autoFight"), "newUI_btn4.png", "newUI_btn4.png", atuoFightFunc, {anchorCcp=ccp(0.5,0.5),touchNum=4})
            
            --[[舰队没有扫荡
            if championshipWarVoApi:getAttackNum() > 1 then --第一轮不显示扫荡
                local isCanQuickBattle = championshipWarVoApi:isCanQuickBattle(championshipWarVoApi:getAttackNum(), championshipWarVoApi:getCurrentCheckpointId())
                local checkBox
                local function operateHandler(...)
                    local state = championshipWarVoApi:getWarState()
                    if state ~= 10 then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                        do return end
                    end
                    if checkBox and checkBox:getSelectedIndex() == 1 then
                        if isCanQuickBattle == true then
                            self.isQuickBattle = true
                        else
                            self.isQuickBattle = nil
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_personal_unableQuickBattle"), 30)
                            checkBox:setSelectedIndex(0)
                        end
                    else
                        self.isQuickBattle = nil
                    end
                end
                local menu = CCMenu:create()
                local switchSp1 = CCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png")
                local switchSp2 = CCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png")
                local menuItemSp1 = CCMenuItemSprite:create(switchSp1, switchSp2)
                local switchSp3 = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
                local switchSp4 = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
                local menuItemSp2 = CCMenuItemSprite:create(switchSp3, switchSp4)
                checkBox = CCMenuItemToggle:create(menuItemSp1)
                checkBox:addSubItem(menuItemSp2)
                checkBox:setAnchorPoint(CCPointMake(0.5, 0.5))
                checkBox:registerScriptTapHandler(operateHandler)
                menu:addChild(checkBox)
                local checkBoxBottomSpace = 5
                if G_isIphone5()==true then
                    checkBoxBottomSpace = 25
                elseif G_isIphoneX() == true then
                    checkBoxBottomSpace = 40
                end
                menu:setPosition(55, rankMenu:getPositionY() + rankBtn:getContentSize().height * btnScale / 2 + checkBox:getContentSize().height / 2 + checkBoxBottomSpace)
                menu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                self.bottomNode:addChild(menu)
                local checkBoxLb = GetTTFLabel(getlocal("elite_challenge_raid_btn"), 22)
                checkBoxLb:setAnchorPoint(ccp(0, 0.5))
                checkBoxLb:setPosition(menu:getPositionX() + checkBox:getContentSize().width / 2, menu:getPositionY())
                self.bottomNode:addChild(checkBoxLb)
                if isCanQuickBattle == true then
                    checkBox:setSelectedIndex(1)
                    self.isQuickBattle = true
                end
            end
            ]]
        else
            if pBattleEndFlag == true then
                hasLeftBtn = false
            else
                -- local price = cfg.singleWarCost[championshipWarVoApi:getAttackNum() + 1] or 0
                local function touchResetHandler()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local state = championshipWarVoApi:getWarState()
                    if state ~= 10 then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                        do return end
                    end
                    -- print("cjl --------->>> 重置战斗")
                    self:refreshUI(1)
                    do return end
                    local function onSureLogic()
                        local ownGems = playerVoApi:getGems()
                        if ownGems < price then
                            local function buyGems()
                                vipVoApi:showRechargeDialog(self.layerNum + 1)
                            end
                            G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {price,ownGems,price - ownGems}), false, buyGems)
                            do return end
                        end
                        championshipWarVoApi:buyBuffOrTroops(2, function()
                            playerVoApi:setGems(playerVoApi:getGems() - price)
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_success_str"), 30)
                            self:refreshUI()
                        end)
                    end
                    local function secondTipFunc(sbFlag)
                        local sValue = base.serverTime .. "_" .. sbFlag
                        G_changePopFlag("cswPersonalDialog_resetBattle", sValue)
                    end
                    if G_isPopBoard("cswPersonalDialog_resetBattle") then
                        G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("championshipWar_second_tip_des", {price}), true, onSureLogic, secondTipFunc)
                    else
                        onSureLogic()
                    end
                end
                resetBtn = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png", touchResetHandler, nil, getlocal("championshipWar_personal_resetBattle"), 24 / btnScale)
                resetBtn:setScale(btnScale)
                resetMenu = CCMenu:createWithItem(resetBtn)
                resetMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                resetMenu:setPosition(G_VisibleSizeWidth / 2 - resetBtn:getContentSize().width * btnScale / 2 - 50, btnY)
                self.bottomNode:addChild(resetMenu)
                if championshipWarVoApi:getAttackNum() == cfg.singleWarTimes then
                    resetBtn:setEnabled(false)
                end
                -- local goldLb = GetTTFLabel(tostring(price), 20)
                -- goldLb:setAnchorPoint(ccp(1, 0.5))
                -- goldLb:setPosition(resetMenu:getPositionX(), resetMenu:getPositionY() + resetBtn:getContentSize().height * btnScale / 2 + 20)
                -- self.bottomNode:addChild(goldLb)
                -- local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                -- goldSp:setAnchorPoint(ccp(0, 0.5))
                -- goldSp:setPosition(goldLb:getPosition())
                -- self.bottomNode:addChild(goldSp)
                countLb = GetTTFLabel(getlocal("championshipWar_lottery_num", {championshipWarVoApi:getAttackNum() .. "/" .. cfg.singleWarTimes}), 22)
                countLb:setAnchorPoint(ccp(0.5, 0))
                countLb:setPosition(resetMenu:getPositionX(), resetMenu:getPositionY() + resetBtn:getContentSize().height * btnScale / 2)
                self.bottomNode:addChild(countLb)
            end
        end
        
        -- 增加带兵按钮
        local price = cfg.BuyTroopsCost[championshipWarVoApi:getBuyTroopsNum() + 1] or 0
        local function touchAddTroopHandler()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local state = championshipWarVoApi:getWarState()
            if state ~= 10 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                do return end
            end
            -- print("cjl --------->>> 增加带兵")
            local function onSureLogic()
                local ownGems = playerVoApi:getGems()
                if ownGems < price then
                    local function buyGems()
                        vipVoApi:showRechargeDialog(self.layerNum + 1)
                    end
                    G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {price,ownGems,price - ownGems}), false, buyGems)
                    do return end
                end
                championshipWarVoApi:buyBuffOrTroops(1, function()
                    playerVoApi:setGems(playerVoApi:getGems() - price)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_success_str"), 30)
                    self:refreshUI()
                end)
            end
            local function secondTipFunc(sbFlag)
                local sValue = base.serverTime .. "_" .. sbFlag
                G_changePopFlag("cswPersonalDialog_addTroops", sValue)
            end
            if G_isPopBoard("cswPersonalDialog_addTroops") then
                local topContent = {
                    getlocal("championshipWar_buyTroopsTips", {price, cfg.troopsAdd})
                }
                G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), topContent, true, onSureLogic, secondTipFunc, nil, nil, nil, nil, nil, true)
            else
                onSureLogic()
            end
        end
        local addTroopBtn = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png", touchAddTroopHandler, nil, getlocal("championshipWar_personal_addTroop"), 24 / btnScale)
        addTroopBtn:setScale(btnScale)
        local addTroopMenu = CCMenu:createWithItem(addTroopBtn)
        addTroopMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        if showType == 3 then
            -- 属性选择的入口
            local function showAttInfo()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self:showBuffSD()
            end
            local buffBtn, buffMenu = G_addBtn(self.bottomNode, self.layerNum, ccp(G_VisibleSizeWidth/2 - 180, btnY), getlocal("championshipWar_lbSelectAtt"), "newUI_btn5.png", "newUI_btn5.png", showAttInfo, {anchorCcp=ccp(0.5, 0.5),touchNum=4})

            if pBattleEndFlag == false then
                resetMenu:setPositionX(G_VisibleSizeWidth/2)
                countLb:setPosition(resetMenu:getPositionX(), resetMenu:getPositionY() + resetBtn:getContentSize().height * btnScale / 2)
                addTroopMenu:setPosition(G_VisibleSizeWidth/2 + 180, btnY)
            else
                addTroopMenu:setPosition(G_VisibleSizeWidth/2 + addTroopBtn:getContentSize().width * btnScale / 2 + 50, btnY)
                buffMenu:setPosition(G_VisibleSizeWidth/2 - buffBtn:getContentSize().width * btnScale / 2 - 50, btnY)
            end
        else
            addTroopMenu:setPosition(G_VisibleSizeWidth / 2, btnY)
        end
        self.bottomNode:addChild(addTroopMenu)
        if championshipWarVoApi:getBuyTroopsNum() == cfg.BuyTroopsNum then
            addTroopBtn:setEnabled(false)
        end
        local goldLb = GetTTFLabel(tostring(price), 20)
        goldLb:setAnchorPoint(ccp(1, 0.5))
        goldLb:setPosition(addTroopMenu:getPositionX(), addTroopMenu:getPositionY() + addTroopBtn:getContentSize().height * btnScale / 2 + 20)
        self.bottomNode:addChild(goldLb)
        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setAnchorPoint(ccp(0, 0.5))
        goldSp:setPosition(goldLb:getPosition())
        self.bottomNode:addChild(goldSp)
        local countLb = GetTTFLabel(getlocal("championshipWar_lottery_num", {championshipWarVoApi:getBuyTroopsNum() .. "/" .. cfg.BuyTroopsNum}), 22)
        countLb:setAnchorPoint(ccp(0.5, 1))
        countLb:setPosition(addTroopMenu:getPositionX(), addTroopMenu:getPositionY() - addTroopBtn:getContentSize().height * btnScale / 2)
        self.bottomNode:addChild(countLb)

    elseif showType == 2 then
        -- 属性总览按钮
        if G_isIphone5() == false and G_isIphoneX() == false then
            btnY = 60
        end
        local function onSwitchHandler()
            championshipWarVoApi:showAttTotalDialog(self.layerNum+1)
        end
        local attBtn = GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png", onSwitchHandler, nil, getlocal("battlebuff_overview"), 24 / btnScale)
        attBtn:setScale(btnScale)
        local attMenu = CCMenu:createWithItem(attBtn)
        attMenu:setPosition(G_VisibleSizeWidth / 2, btnY)
        attMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.bottomNode:addChild(attMenu)
        
        local descLb = GetTTFLabelWrap(getlocal("championshipWar_selectPropertyDesc"), G_t15, CCSizeMake(G_VisibleSizeWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        descLb:setAnchorPoint(ccp(0.5, 0))
        descLb:setPosition(attMenu:getPositionX(), attMenu:getPositionY() + attBtn:getContentSize().height * btnScale / 2 + 10)
        self.bottomNode:addChild(descLb)
    end
end

function championshipWarPersonalDialog:showBuffSD()
    local buffList = championshipWarVoApi:getPBattleBuff() -- 当前需要选择的属性
    if SizeOfTable(buffList) <= 0 then
        G_showTipsDialog(getlocal("championshipWar_tipsNoChooseAtt"))
    else
        championshipWarVoApi:showSelectBuffDialog(self.layerNum+1)
    end
end

function championshipWarPersonalDialog:tick()
    if self then
        if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
            local timeLb = tolua.cast(self.timeLb, "CCLabelTTF")
            local state, time = championshipWarVoApi:getWarState()
            if state == 10 then
                timeLb:setString(getlocal("championshipWar_personal_endTime") .. GetTimeForItemStrState(time))
            else
                timeLb:setString(getlocal("championshipWar_personal_endTips"))
            end
        end
    end
end

function championshipWarPersonalDialog:dispose()
    eventDispatcher:removeEventListener("championshipWarPersonalDialog.refreshUI", self.eventListener)
    self.eventListener = nil
    self.prevBestScore = nil
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/nbSkill.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/nbSkill.pvr.ccz")

    G_rp("public/killRace/killRaceImage")

    G_rp("public/aliencampsite2", 1)
end
