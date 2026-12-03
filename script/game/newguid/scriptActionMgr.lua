-- 脚本动画 （第三版新手引导之前播放）
scriptActionMgr = {
    guideLayer = nil,
    chatTextIdx = 1,
    
    curStep = 1, --当前小步
    curTask = 1, --当前大步

    jpgList = {}, -- 已经加载过的jpg图片路径，用于结束释放内存
}

local shipSortCfg = {
    {"a10025", "a10027", "a20125", "a20065", "a10045", "a10026", },
    {"a20125", "a10095", "a10075", "a20065", "a20155", },
}
local showShipCfg = {
    {
        a10025 = {1374, 682, nil, 3},
        a10027 = {941, 423, nil, 3},
        a20125 = {1230, 781, "s45", 3.5},
        a20065 = {1099, 586, "s84", 4.5},
        a10045 = {943, 666, "s56", 5.5},
        a10026 = {1069, 900, "s8", 5},
    },
    {
        a20125 = {1631, 421, "s99", 3},
        a10095 = {1211, 198, "s98", 3},
        a10075 = {1641, 290, "s97", 3.5},
        a20065 = {1384, 134, "s111", 3},
        a20155 = {1641, 108, "s63", 3},
    },
}

local fireDelayCfg = { {0.5, 0.1, 0.3, 0.8, 0.6, 1}, {0.2, 0.4, 0.7, 0.9} }

-- person：人物形象id 1/2/3 (也是人物名称id)
-- direct：方向 1:人在右边 2:人在左边
-- text：对话内容id
local chatTextCfg = {
    {person = 1, direct = 2, text = 1, },
    {person = 2, direct = 1, text = 2, },
    {person = 1, direct = 2, text = 3, },
    {person = 1, direct = 2, text = 4, },
    {person = 1, direct = 2, text = 5, },
    {person = 2, direct = 1, text = 6, },
}

-- 显示新手引导第三版
function scriptActionMgr:showNewAction(endCallBack)
    
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")
    
    self:initLayer()

    self.endCallBack = endCallBack

    -- -- 显示假动画
    -- local function nextHandler4()
    --     self:resetOverFlag()
    --     self:showScriptAction()
    -- end

    -- -- 有CG版
    -- if G_checkCanShowVideo() == true then
        
    --     -- 黑屏打字机显示剧情文字4
    --     local function nextHandler2()
    --         self:showWords(4, nextHandler4)
    --     end
    --     --显示CG动画
    --     local function nextHandler1()
    --         self:showCGAction(nextHandler2)
    --     end
        
    --     -- 显示剧情文字0
    --     self:showStoryWords(0, nextHandler1)
    -- else
    --     -- 显示剧情文字3
    --     local function nextHandler3()
    --         self:showWords(3, nextHandler4)
    --     end
    --     -- 显示剧情文字2
    --     local function nextHandler2()
    --         self:showStoryWords(2, nextHandler3)
    --     end
    --     -- 显示剧情文字1
    --     local function nextHandler1()
    --         self:showStoryWords(1, nextHandler2)
    --     end
    --     -- 显示剧情文字0
    --     self:showStoryWords(0, nextHandler1)
    -- end

    -- 显示新手引导
    local function toNewGuide()
        self:resetOverFlag()
        self:toEndStep()
    end

    -- 显示剧情文字3
    local function nextHandler3()
        self:showWords(3, toNewGuide)
    end

    -- 显示剧情文字2
    local function nextHandler2()
        self:showStoryWords(2, nextHandler3)
    end
    -- 显示剧情文字1
    local function nextHandler1()
        self:showStoryWords(1, nextHandler2)
    end
    -- 显示剧情文字0
    self:showStoryWords(0, nextHandler1)
end

function scriptActionMgr:clear()

    self.isOver = true
    
    if self.guideLayer then
        self.guideLayer:removeAllChildrenWithCleanup(true)
        self.guideLayer:removeFromParentAndCleanup(true)
    end
    self.guideLayer = nil
    self.scriptLayer = nil
    self.skipLayer = nil
    self.skipItem = nil
    self.wordLayer = nil
    self.wordLbTb = nil
    self.storyLayer = nil
    self.mapSp = nil
    self.stopShipFire = nil
    self.allShipSp = nil
    self.allBuildingSp = nil
    self.chatLayer = nil
    self.chatTextIdx = 1
    self.btnLayer = nil
    self.chatBlackBg = nil

    self:removeRes()
    if self.loadPlist then
        for k, v in pairs(self.loadPlist) do
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
    self.loadPlist = nil

    if self.jpgList then
        for k, v in pairs(self.jpgList) do
            G_rj(k)
        end
    end
    self.jpgList = nil
    
    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")
    G_rp("public/boatRace/boatRaceImage2", 1)
    G_rp("boatImage/pressedPkg/newBattleImage", 1)

    self.isOver = true
end

function scriptActionMgr:initLayer()
    if self.guideLayer == nil then
        self.guideLayer = CCLayer:create()
        self.guideLayer:setPosition(0, 0)
        sceneGame:addChild(self.guideLayer)
    end
end

function scriptActionMgr:showSkipLayer(flag)
    
    self.showSkipFlag = false
    
    if self.skipLayer == nil then
        
        local function clickSkipLayer()
            if self.showSkipFlag ~= true then
                self.showSkipFlag = true
                do return end
            end
            self.skipItem:setVisible(self.showSkipFlag)
            self.skipItem:setOpacity(0)
        end
        
        self.skipLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), clickSkipLayer)
        self.skipLayer:setContentSize(G_VisibleSize)
        self.skipLayer:setAnchorPoint(ccp(0, 0))
        self.skipLayer:setPosition(-9999, -9999)
        self.skipLayer:setTouchPriority(-51)
        self.skipLayer:setVisible(false)
        self.guideLayer:addChild(self.skipLayer, 40)
        
        local function skipHandler()
            if self.showSkipFlag ~= true then
                do return end
            end
            local function checkOkHandler()
                self:toEndStep()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),checkOkHandler,getlocal("dialog_title_prompt"),getlocal("newGuide3_skip_prompt"),true,10)
        end
        self.skipItem = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), skipHandler)
        self.skipItem:setContentSize(CCSizeMake(120, 50))
        self.skipItem:setAnchorPoint(ccp(1, 1))
        self.skipItem:setPosition(G_VisibleSizeWidth - 5, G_VisibleSizeHeight - 5)
        self.skipItem:setVisible(false)
        self.skipItem:setOpacity(0)
        self.skipItem:setTouchPriority(-52)

        local nextSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
        nextSp:setAnchorPoint(ccp(1, 0.5))
        nextSp:setPosition(self.skipItem:getContentSize().width, self.skipItem:getContentSize().height - 15)
        self.skipItem:addChild(nextSp)

        local skipLb = GetTTFLabel(getlocal("newGuide3_btn_skip"), G_getLS(23, 21))
        skipLb:setAnchorPoint(ccp(1, 0.5))
        skipLb:setPosition(nextSp:getPositionX() - nextSp:getContentSize().width - 10, nextSp:getPositionY())
        self.skipItem:addChild(skipLb)
        
        self.skipLayer:addChild(self.skipItem)
    end
    
    self.skipLayer:setVisible(flag)
    if flag == true then
        self.skipLayer:setOpacity(0)
        self.skipLayer:setPosition(0, 0)
    else
        self.skipLayer:setPosition(-9999, -9999)
    end

    self.skipItem:setVisible(self.showSkipFlag)
    self.skipItem:setOpacity(0)
end

function scriptActionMgr:showWords(wordId, callBack)
    --打字效果
    local wordStr = getlocal("newGuide3_story_word_"..wordId)
    local arr = Split(wordStr, "/")
    local len = SizeOfTable(arr)
    local word
    local posX = 40
    local posY = G_VisibleSizeHeight / 2
    local showIndex = 1
    local lbSize = G_getLS(30, 25)
    if G_isArab() == true then
        posX = G_VisibleSizeWidth - 40
    end
    
    self.wordLbTb = {}
    
    local function removeWorldLayer()
        if self.wordLayer then
            self.wordLayer:stopAllActions()
            self.wordLayer:removeFromParentAndCleanup(true)
            self.wordLayer = nil
        end
        if callBack then
            callBack()
        else
            self:showCGAction()
        end
    end
    
    -- 隐藏文字
    local function hideWords()
        if self.wordLbTb then
            local wordNum = #self.wordLbTb
            for k, v in pairs(self.wordLbTb) do
                local fadeOut2 = CCFadeOut:create(1)
                if k >= wordNum then -- 最后一个字隐藏后，进入下一步
                    local endCallFunc = CCCallFuncN:create(removeWorldLayer)
                    v:runAction(G_getActionSequence({fadeOut2, endCallFunc}))
                else
                    v:runAction(fadeOut2)
                end
            end
        end
    end
    
    -- 显示文字 （打字机效果）
    local function showWord()
        if arr[showIndex] then
            word = tostring(arr[showIndex])
            local wordLb = GetTTFLabel(word, lbSize)
            self.wordLayer:addChild(wordLb, 1)
            table.insert(self.wordLbTb, wordLb)
            if G_isArab() == true then
                wordLb:setAnchorPoint(ccp(1, 1))
                if posX - wordLb:getContentSize().width < 40 then
                    posY = posY - 35
                    posX = G_VisibleSizeWidth - 40
                end
                wordLb:setPosition(ccp(posX, posY))
                posX = posX - wordLb:getContentSize().width
                if posX < 40 then
                    posY = posY - 35
                    posX = G_VisibleSizeWidth - 40
                end
            else
                wordLb:setAnchorPoint(ccp(0, 1))
                -- 对话需要换行显示
                if string.find(word, '“') == 1 then
                    posY = posY - 35
                    posX = 40
                end
                wordLb:setPosition(ccp(posX, posY))
                posX = posX + wordLb:getContentSize().width
                if posX > G_VisibleSizeWidth - 100 then
                    posY = posY - 35
                    posX = 40
                end
            end
            showIndex = showIndex + 1
            if showIndex > len then
                self.startWords = nil
                self.wordLayer:stopAllActions()
                
                local fadeOut = CCFadeOut:create(1.5)
                local callFunc = CCCallFuncN:create(hideWords)
                self.wordLayer:runAction(CCSequence:createWithTwoActions(fadeOut, callFunc))
            end
        end
    end
    
    local function clickLayer()
        if self.startWords == true then -- 正在打字，关闭动画，直接显示文字
            self.startWords = nil
            if self.wordLayer then
                self.wordLayer:stopAllActions()
                for k = showIndex, len do
                    showWord()
                end
            end
        end
    end
    
    self.wordLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), clickLayer)
    self.wordLayer:setContentSize(G_VisibleSize)
    self.wordLayer:setAnchorPoint(ccp(0, 0))
    self.wordLayer:setPosition(0, 0)
    self.wordLayer:setTouchPriority(-21)
    self.guideLayer:addChild(self.wordLayer, 3)
    
    local showFun = CCCallFunc:create(showWord)
    local seq = G_getActionSequence({showFun, CCDelayTime:create(0.1)})
    self.startWords = true
    self.wordLayer:runAction(CCRepeatForever:create(seq))
end

function scriptActionMgr:resetOverFlag()
    self.isOver = nil
end

-- 播放CG动画
function scriptActionMgr:showCGAction(callBack)
    local function cgEndCallBack()
        if callBack then
            callBack()
        else
            self:resetOverFlag()
            self:showScriptAction()
        end
    end
    G_playVideo("video/newGame.m4v", cgEndCallBack, sceneGame)
end

function scriptActionMgr:getMapViewWidth()
    return self.mapSp:getContentSize().width * self.mapSp:getScale()
end

function scriptActionMgr:getMapViewHeight()
    return self.mapSp:getContentSize().height * self.mapSp:getScale()
end

-- 开始脚本动画
function scriptActionMgr:showScriptAction()

    if self:checkIsOver() then
        do return end
    end
    
    if self.scriptLayer then
        self.scriptLayer:removeFromParentAndCleanup(true)
        self.scriptLayer = nil
    end

    -- SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(1)
    PlayBackGroundEffect(audioCfg.battleGround2)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mapSp = CCSprite:create("boatImage/newUI/homeMap.jpg")
    local rightBgSp = CCSprite:create("boatImage/newUI/homeMap2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    self.scriptLayer = CCLayer:create()
    self.scriptLayer:setContentSize(G_VisibleSize)
    self.scriptLayer:setPosition(0, 0)
    self.guideLayer:addChild(self.scriptLayer, 3)
    
    -- local function againHandler(...)
    --     self.chatTextIdx = 1
    --     self:showScriptAction()
    -- end
    -- local btn = GetButtonItem6("ac_common_btn12.png", againHandler, "再来", 22)
    -- btn:setPosition(G_VisibleSizeWidth - 100, G_VisibleSizeHeight - 100)
    
    -- local menu = CCMenu:createWithItem(btn)
    -- menu:setPosition(0, 0)
    -- menu:setTouchPriority(-91)
    -- self.scriptLayer:addChild(menu, 100)
    
    self.focusScale = 1
    self.allMapScale = G_VisibleSizeHeight / self.mapSp:getContentSize().height
    self.mapSp:setAnchorPoint(ccp(0.5, 0.5))
    self.mapSp:setOpacity(0)
    self.mapSp:setScale(self.allMapScale)
    self.mapSp:setPosition(self:getMapViewWidth() / 2, self:getMapViewHeight() / 2)
    self.scriptLayer:addChild(self.mapSp)
    
    rightBgSp:setAnchorPoint(ccp(0, 0))
    rightBgSp:setPosition(self.mapSp:getContentSize().width, 0)
    rightBgSp:setOpacity(0)
    self.mapSp:addChild(rightBgSp)
    
    -- 显示建筑
    self.allBuildingSp = {}
    for k, v in pairs(homeCfg.buildingUnlock) do
        if (k < 15 or k > 100) and k ~= 10 then
            local cfg = buildingCfg[v.type]
            local buildSp = CCSprite:createWithSpriteFrameName(cfg.style)
            buildSp:setPosition(v.pos[1], v.pos[2])
            buildSp:setOpacity(0)
            self.mapSp:addChild(buildSp, 1)
            self.allBuildingSp[tostring(k)] = buildSp

            if k ~= 102 then
                local buildRuinsSp = homeCfg:getRuinsSp(k, self.mapSp, 2)
                if buildRuinsSp then

                    buildRuinsSp:setVisible(false)
                    buildSp.ruins = buildRuinsSp

                    -- 废墟冒火特效
                    local ruinsEffectSp = homeCfg:getRuinsEffectSp(k, self.mapSp, 3)
                    ruinsEffectSp:setVisible(false)
                    buildSp.effectSp = ruinsEffectSp
                end
            end
        end
    end
    
    -- 显示我方舰队
    self:initShipSp(1)
    -- 显示敌方舰队
    self:initShipSp(2)
    
    self:showSkipLayer(true)
    
    local function startHandler()
        self:startScriptAction()
    end
    
    local function showEndHandler()
        if self:checkIsOver() then
            do return end
        end
        local mapSpawn = G_getActionSpawn({CCMoveTo:create(1, ccp(-900, self.mapSp:getContentSize().height / 2)), CCScaleTo:create(1, 1, 1)})
        self.mapSp:runAction(G_getActionSequence({CCDelayTime:create(1), mapSpawn, CCCallFunc:create(startHandler)}))
    end
    
    local fadeTime = 0.5
    self.mapSp:runAction(G_getActionSequence({CCFadeIn:create(fadeTime), CCCallFunc:create(showEndHandler)}))
    rightBgSp:runAction(CCFadeIn:create(fadeTime))
    
    for k, v in pairs(self.allBuildingSp) do
        v:runAction(CCFadeIn:create(fadeTime - 0.07))
    end
    
    self:showShip(1)
end

function scriptActionMgr:initShipSp(shipType)
    if self.allShipSp == nil then
        self.allShipSp = {}
    end
    if self.allShipSp[shipType] == nil then
        self.allShipSp[shipType] = {}
    end
    for shipKey, cfg in pairs(showShipCfg[shipType]) do
        self:addRes(shipKey)
        local strtank, showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(3, shipKey, cfg[3], nil, cfg[3] ~= nil and true or nil)
        if showSkinFlag == true then
            if self.loadPlist == nil then
                self.loadPlist = {}
            end
            self.loadPlist[shipKey] = boatSkinVoApi:loadInfoSkinPlist(shipKey)
        end
        local shipSp = CCSprite:createWithSpriteFrameName(strtank)
        shipSp:setPosition(cfg[1], cfg[2])
        shipSp:setOpacity(0)
        if shipKey == shipSortCfg[2][#shipSortCfg[2]] then
            shipSp:setScale(0.9)
        else
            shipSp:setScale(0.55)
        end
        self.mapSp:addChild(shipSp, 1)
        self.allShipSp[shipType][shipKey] = shipSp
        
        local posx, posy = shipSp:getPosition()
        local delay = CCDelayTime:create(math.random() * 5)
        local moveto = CCMoveTo:create(1.0, ccp(posx, posy + 3))
        local moveback = CCMoveTo:create(1.0, ccp(posx, posy))
        local moveSeq = G_getActionSequence({delay, moveto, moveback})
        shipSp:runAction(CCRepeatForever:create(moveSeq))

        -- local lb = GetTTFLabel(shipType.."__"..shipKey, 40)
        -- shipSp:addChild(lb)
    end
end

function scriptActionMgr:showShip(shipType)
    if self:checkIsOver() then
        do return end
    end
    if self.allShipSp and self.allShipSp[shipType] then
        for k, v in pairs(self.allShipSp[shipType]) do
            v:runAction(CCFadeIn:create(0.01))
        end
    end
end

function scriptActionMgr:startScriptAction()

    if self:checkIsOver() then
        do return end
    end
    
    G_ap("public/boatRace/boatRaceImage2", 1)
    
    local shipKey = "a10054"
    local strtank, showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(2, shipKey, "s48", nil, true)
    if showSkinFlag == true then
        self.loadPlist[shipKey] = boatSkinVoApi:loadBattleSkinPlist(shipKey)
    end
    local runShipSp = CCSprite:createWithSpriteFrameName(strtank)
    runShipSp:setPosition(2800, -runShipSp:getContentSize().height / 2)
    self.mapSp:addChild(runShipSp, 2)
    
    local waveNode = CCNode:create()
    waveNode:setContentSize(runShipSp:getContentSize())
    waveNode:setAnchorPoint(ccp(0.5, 0.5))
    waveNode:setPosition(runShipSp:getContentSize().width / 2, runShipSp:getContentSize().height / 2)
    waveNode:setScaleY(0.67)
    runShipSp:addChild(waveNode, -1)
    
    local shipWaveSp1 = G_addOneEff(waveNode, ccp(G_getW(waveNode) * 0.5, G_getH(waveNode) * 0.35), 9, "boatRace_upAcHead", {anchorCcp = ccp(0.5, 0.5), delay = 0.1, rotation = -50, startIdx = 0, scale = 1.18})
    local shipWaveSp2 = G_addOneEff(waveNode, ccp(G_getW(waveNode) * 0.6, G_getH(waveNode) * 0.22), 9, "boatRace_upAcEnd", {anchorCcp = ccp(0.5, 1), delay = 0.1, rotation = -54, startIdx = 0, scale = 1.18})
    
    local function showNextStep3()
        local function startWarHandler()
            self:startPlaneAttack()
        end
        G_playVideo("video/newGuide_ship_attack.m4v", startWarHandler, sceneGame)
        self:startShipWar()
    end
    
    local function showNextStep2()
        self:showShip(2)
        local mapSpawn = G_getActionSpawn({CCMoveTo:create(0.5, ccp(self.mapSp:getPositionX() + 60, G_VisibleSizeHeight / 2)), CCScaleTo:create(0.5, self.allMapScale, self.allMapScale)})
        self.mapSp:runAction(G_getActionSequence({mapSpawn, CCCallFunc:create(showNextStep3)}))
    end
    
    local function showNextStep1()
        local function nextChatHandler()
            self:showChatDialog(showNextStep2)
        end
        self:showChatDialog(nextChatHandler)
    end
    
    local function removeSelf()
        if runShipSp then
            runShipSp:removeFromParentAndCleanup(true)
            runShipSp = nil
        end
    end
    
    runShipSp:runAction(G_getActionSequence({CCMoveTo:create(0.7, ccp(2400, 180)), CCDelayTime:create(0.2), CCMoveTo:create(2, ccp(1225, 1026)), CCDelayTime:create(0.2), CCFadeOut:create(0.3), CCCallFunc:create(removeSelf)}))
    self.mapSp:runAction(G_getActionSequence({CCDelayTime:create(0.9), CCMoveTo:create(2, ccp(100, 500)), CCDelayTime:create(0.7), CCCallFunc:create(showNextStep1)}))

    G_ap("boatImage/pressedPkg/newBattleImage", 1)

    local bombNum = 1
    -- 追击潜艇的敌人 攻击的爆炸水花
    local function showAttackBomb()
        if runShipSp then
            local pos = ccp(runShipSp:getPositionX() + math.pow(-1, bombNum) * math.random(30, 45), runShipSp:getPositionY() + math.pow(-1, bombNum) * math.random(30, 45))
            bombNum = bombNum + 1
            self:bomb(2, pos, 0)
        end
    end
    local showBombFunc = CCCallFunc:create(showAttackBomb)
    waveNode:runAction(G_getActionSequence({CCDelayTime:create(0.7), CCRepeat:create(G_getActionSequence({showBombFunc, CCDelayTime:create(0.4)}), 3)}))
end

function scriptActionMgr:startShipWar()

    if self:checkIsOver() then
        do return end
    end
    
    for shipType, list in pairs(self.allShipSp) do
        local numIdx = 1
        for shipKey, shipSp in pairs(list) do
            if shipType == 2 and shipKey == "a20155" then
            else
                self:fire(shipSp, shipType, shipKey, numIdx)
                numIdx = numIdx + 1
            end
        end
    end

end

function scriptActionMgr:startPlaneAttack()
    local function showNextAttack()
        self:showPlaneAttack()
    end
    local attackFunc = CCCallFunc:create(showNextAttack)
    local focusSpawn = G_getActionSpawn({CCMoveTo:create(0.5, ccp(-250, self.mapSp:getContentSize().height / 2)), CCScaleTo:create(0.5, 1, 1)})
    self.mapSp:runAction(G_getActionSequence({CCDelayTime:create(2), focusSpawn, attackFunc}))
end

-- 战舰互殴
function scriptActionMgr:fire(shipSp, shipType, shipKey, shipIdx)
    if self:checkIsOver() then
        do return end
    end
    local fireNode = tolua.cast(shipSp:getChildByTag(11), "CCNode")
    local fireSp = nil
    if fireNode == nil then -- 未初始化
        fireNode = CCNode:create()
        fireNode:setContentSize(shipSp:getContentSize())
        fireNode:setAnchorPoint(ccp(0.5, 0.5))
        fireNode:setPosition(getCenterPoint(shipSp))
        fireNode:setTag(11)
        shipSp:addChild(fireNode, 1)
        
        fireSp = CCSprite:createWithSpriteFrameName("newDaoDan_1.png")
        fireSp:setAnchorPoint(ccp(1, 0.5))
        fireSp:setPosition(getCenterPoint(fireNode))
        fireSp:setTag(21)
        fireSp:setOpacity(0)
        fireNode:addChild(fireSp)
        
        fireSp:setScaleY(1.5)
        fireSp:setScaleX(showShipCfg[shipType][shipKey][4] + (math.random(1, 5) * 0.1 * math.pow(-1, math.random(1, 10))))
        
        if shipType == 1 then -- 从左上打右下
            fireSp:setFlipX(true)
            fireSp:setRotation(30)
            fireSp:setAnchorPoint(ccp(0, 0))
            fireSp:setPosition(fireNode:getContentSize().width * 0.35, fireNode:getContentSize().height * 0.3)
        else
            -- 从右下打左上
            fireSp:setRotation(45)
        end
    end
    if fireSp == nil then
        fireSp = tolua.cast(fireNode:getChildByTag(21), "CCSprite")
    end
    local fireFrameTime = 0.07
    local fireFrameNum = 21
    local fireAction = G_getImageSequenceAnimate("newDaoDan_", 1, fireFrameNum, fireFrameTime)
    local function fireEndHandler()
        self:playFireAudioEffect(true)
        self:shipBomb(shipType, shipKey, (fireFrameNum - 9) * fireFrameTime)
        if self.stopShipFire == true then
            fireSp:stopAllActions()
        end
    end
    local fireEndFunc = CCCallFunc:create(fireEndHandler)
    local seq = G_getActionSequence({CCFadeIn:create(0.01), fireEndFunc, fireAction, CCFadeOut:create(0.01)})
    fireSp:runAction(G_getActionSequence({CCDelayTime:create(0.5 + fireDelayCfg[shipType][shipIdx]), CCRepeat:create(seq, 15)}) )
end

function scriptActionMgr:playFireAudioEffect(isShip)
    local flag = true
    if isShip == true then -- 舰船有一半的几率不产生音效 防止太乱
        local num = math.random(1, 1000)
        if num <= 250 or num >= 751 then
            flag = false
        end
    end
    if flag then
        PlayEffect(isShip == true and audioCfg.tank_3 or audioCfg.tank_4)
    end
end

function scriptActionMgr:playHitAudiooEffect(isMiss)
    PlayEffect(isMiss == true and audioCfg.miss or audioCfg.tankHit)
end

-- 航母上小飞机起飞，飞出屏幕
function scriptActionMgr:showPlaneAttack()
    if self:checkIsOver() then
        do return end
    end
    local shipSp = self.allShipSp[2]["a20155"]
    if shipSp then
        for k = 1, 6 do
            local planeSp = CCSprite:createWithSpriteFrameName("plane1_1.png")
            planeSp:setPosition(shipSp:getPositionX() - 10, shipSp:getPositionY() - 30)
            planeSp:setScale(0.1)
            planeSp:setRotation(10)
            planeSp:setTag(100 + k)
            self.mapSp:addChild(planeSp, 20 - k)
            
            local fadeSpawn = G_getActionSpawn({CCScaleTo:create(0.2, 0.7, 0.7), CCMoveTo:create(0.2, ccp(shipSp:getPositionX() + 120, shipSp:getPositionY() + 80))})
            local flyAc = CCMoveTo:create(0.5, ccp(shipSp:getPositionX() + G_VisibleSizeWidth, planeSp:getPositionY() + G_VisibleSizeWidth * 0.67))
            local function removeSelfHandler(...)
                if k >= 6 then
                    local function showNextStep()
                        self.stopShipFire = true
                        self:showAttackBuild()
                    end
                    local mapSpawn = G_getActionSpawn({CCMoveTo:create(0.5, ccp(self.mapSp:getContentSize().width * self.allMapScale / 2 - 100, G_VisibleSizeHeight / 2)), CCScaleTo:create(0.5, self.allMapScale, self.allMapScale)})
                    self.mapSp:runAction(G_getActionSequence({mapSpawn, CCCallFunc:create(showNextStep)}))
                end
            end
            local removeSelf = CCCallFunc:create(removeSelfHandler)
            planeSp:runAction(G_getActionSequence({CCDelayTime:create(0.1 * (k - 1)), fadeSpawn, flyAc, removeSelf}))
        end
    end
end

function scriptActionMgr:showAttackBuild()
    if self:checkIsOver() then
        do return end
    end
    for k = 1, 6 do
        local planeSp = tolua.cast(self.mapSp:getChildByTag(100 + k), "CCSprite")
        planeSp:setScale(2)
        planeSp:setRotation(-15)
        planeSp:setFlipX(true)
        planeSp:setPosition(1450 + math.pow(-1, k) * k * 50, 1000 + math.pow(-1, k) * k * 125)
        
        self:playFireAudioEffect()
        local move1 = CCMoveTo:create(1.2, ccp(planeSp:getPositionX() - 2000, planeSp:getPositionY() + 700))
        planeSp:runAction(move1)
    end
    self.bombDelay = 0.5
    for shipKey, shipSp in pairs(self.allShipSp[1]) do
        local pos = CCPointMake(shipSp:getPositionX(), shipSp:getPositionY())
        local function endShowDestroy()
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newBoatDie.png")
            shipSp:setDisplayFrame(frame)
        end
        self:bomb(2, pos, self.bombDelay)
        local endShowDestroyFunc = CCCallFunc:create(endShowDestroy)
        shipSp:runAction(G_getActionSequence({CCDelayTime:create(0.5 + self.bombDelay), endShowDestroyFunc}))
    end
    self:buildBomb()
end

function scriptActionMgr:shipBomb(shipType, shipKey, delayTime)
    if self:checkIsOver() then
        do return end
    end
    local enmeyShipType = 3 - shipType
    if self.allShipSp and self.allShipSp[shipType] then
        local idx = self:getShipSortIdx(shipType, shipKey)
        local shipKey = shipSortCfg[enmeyShipType][idx] or shipSortCfg[enmeyShipType][idx - 1]
        if shipKey then
            local pos = CCPointMake(showShipCfg[enmeyShipType][shipKey][1], showShipCfg[enmeyShipType][shipKey][2])
            local isMiss = (math.random(1, 1000) > 850 and 3 or 2)
            if isMiss == 3 then
                pos.x = pos.x + math.pow(-1, math.random(1, 10)) * 20
                pos.y = pos.y + math.pow(-1, math.random(1, 10)) * 20
            end
            self:bomb(isMiss, pos, delayTime)
        end
    end
end

function scriptActionMgr:buildBomb()
    if self:checkIsOver() then
        do return end
    end
    local buildSortCfg = {107, 109, 11, 12, 13, 106, 104, 105, 108, 101, 3, 14, 8, 7, 103, 9, 4, 102, 5, 2, 6, 1}
    local buildNum = #buildSortCfg
    for k, v in pairs(buildSortCfg) do
        local buildSp = self.allBuildingSp[tostring(v)]
        local function endShowDestroy()

            if buildSp.ruins and buildSp.effectSp then
                buildSp:setVisible(false)
                buildSp.ruins:setVisible(true)
                buildSp.effectSp:setVisible(true)
            else
                local ruinsEffectSp = CCSprite:createWithSpriteFrameName("newGuide3_build_ruins3_1.png")
                ruinsEffectSp:setPosition(getCenterPoint(buildSp))
                if v == 102 then
                    ruinsEffectSp:setScale(1.1)
                    ruinsEffectSp:setPositionX(ruinsEffectSp:getPositionX() - 10)
                    ruinsEffectSp:setPositionY(ruinsEffectSp:getPositionY() - 15)
                elseif v == 1 then
                    ruinsEffectSp:setScale(1.6)
                else
                    ruinsEffectSp:setScale(1.4)
                end
                buildSp:addChild(ruinsEffectSp, 1)

                local fireAction = G_getImageSequenceAnimate("newGuide3_build_ruins3_", 1, 10, 0.1, true)
                ruinsEffectSp:runAction(fireAction)
            end

            if k >= buildNum then -- 最后一个建筑，进入下一步
                self:toNextChatStep()
            end
        end
        local pos = ccp(buildSp:getPositionX(), buildSp:getPositionY())
        self:bomb(1, pos, self.bombDelay + 0.08 * k)
        local endShowDestroyFunc = CCCallFunc:create(endShowDestroy)
        buildSp:runAction(G_getActionSequence({CCDelayTime:create(0.5 + self.bombDelay + 0.08 * k), endShowDestroyFunc}))
    end
end

function scriptActionMgr:bomb(bType, pos, delayTime, endCallBack)
    if self:checkIsOver() then
        do return end
    end
    local pic = "newDestory1_"
    local endIdx = 22
    if bType == 2 then
        pic = "newHitShip4_"
        endIdx = 16
    elseif bType == 3 then
        pic = "newMiss_"
        endIdx = 23
    end
    
    local sp = CCSprite:createWithSpriteFrameName(pic .. "1.png")
    sp:setPosition(pos)
    sp:setOpacity(0)
    self.mapSp:addChild(sp, 10)
    
    local bombAction = G_getImageSequenceAnimate(pic, 1, endIdx, 0.05)
    local fadeOut = CCFadeOut:create(0.07)
    local function removeSelfHandler()
        if endCallBack then
            endCallBack()
        end
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    local removeSelf = CCCallFunc:create(removeSelfHandler)
    local function playAudioHandler()
        self:playHitAudiooEffect(bType == 3)
    end
    local playAudioFunc = CCCallFunc:create(playAudioHandler)
    sp:runAction(G_getActionSequence({CCDelayTime:create(delayTime - 0.01), CCFadeIn:create(0.01), playAudioFunc, bombAction, fadeOut, removeSelf}))
end

function scriptActionMgr:toNextChatStep()
    if self:checkIsOver() then
        do return end
    end
    -- 是否显示塔防引导
    local checkShowTdGuide = false

    if TDSelectChapterVoApi:isOpen() and TDGuideMgr:isOver() == false then
        notShowTdGuide = true
    end

    if G_checkSwitchOpen("chapterTaskTD")==true then
        checkShowTdGuide=false
    end

    if notShowTdGuide then
        local function toEndHandler()
            self:toEndStep()
        end
        local function nextChat2()
            -- local function btnCallBack()
                if self:checkIsOver() then
                    do return end
                end
                newGuidMgr:showChapterAction({chapterId = 1, bgLayerNum = 100, callBack = toEndHandler, parent = self.guideLayer})
            -- end
            -- self:showSpecialBtn(btnCallBack, 1, getlocal("newGuide3_btnName_2"))
        end
        local function nextChat1()
            self:showChatDialog(nextChat2)
        end
        self:showChatDialog(nextChat1)
    else
        self:toEndStep()
    end
end

function scriptActionMgr:toEndStep()
    if self:checkIsOver() then
        do return end
    end
    self:clear()
    if self.endCallBack then
        self.endCallBack()
    end
end

function scriptActionMgr:addRes(key)
    if self.addResPathTb == nil then
        self.addResPathTb = {}
    end
    local id = tonumber(RemoveFirstChar(key))
    local tid = GetTankOrderByTankId(id)
    local str = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
    table.insert(self.addResPathTb, str)
    G_ap(str, 1)
end

function scriptActionMgr:removeRes()
    if self.addResPathTb and SizeOfTable(self.addResPathTb) > 0 then
        for k, v in pairs(self.addResPathTb) do
            G_rp(v, 1)
        end
        self.addResPathTb = nil
    end
end

function scriptActionMgr:getShipSortIdx(shipType, shipKey)
    if shipSortCfg[shipType] then
        for k, v in pairs(shipSortCfg[shipType]) do
            if v == shipKey then
                return k
            end
        end
    end
    return 1
end

-- 显示对话
-- nextCallBack：点击屏幕回调事件
function scriptActionMgr:showChatDialog(nextCallBack)
    if self:checkIsOver() then
        do return end
    end
    self:showSkipLayer(false)
    local cfg = chatTextCfg[self.chatTextIdx]
    if cfg == nil then
        do return end
    end

    statisticsHelper:scriptAction(self.chatTextIdx, self.chatTextIdx - 1)
    
    self.chatTextIdx = self.chatTextIdx + 1
    
    local person = cfg.person
    local direct = cfg.direct
    local name = getlocal("newGuide3_person_name" .. cfg.person)
    local text = getlocal("newGuide3_text_" .. cfg.text)
    
    local lbStartPosX = 15
    local lbWidth = 350
    
    if self.chatLayer == nil then
        
        self.chatLayer = CCLayer:create()
        self.chatLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        self.chatLayer:setPosition(0, 0)
        self.guideLayer:addChild(self.chatLayer, 20)
        
        self.chatBlueBg = CCSprite:createWithSpriteFrameName("guide3_panel_bg.png")
        self.chatBlueBg:setAnchorPoint(ccp(0.5, 0.5))
        self.chatBlueBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2 - 120)
        self.chatLayer:addChild(self.chatBlueBg, 2)
        
        self.chatPersonSp = CCSprite:createWithSpriteFrameName("guide3_hero_man"..person..".png")
        self.chatPersonSp:setTag(20 + person)
        self.chatPersonSp:setScale(420 / self.chatPersonSp:getContentSize().height)
        self.chatLayer:addChild(self.chatPersonSp, 3)
        
        self.chatNameLb = GetTTFLabelWrap(name, G_getLS(24, 20), CCSizeMake(lbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        self.chatNameLb:setAnchorPoint(ccp(0, 0.5))
        self.chatBlueBg:addChild(self.chatNameLb)
        
        self.chatTextLb = GetTTFLabelWrap(text, G_getLS(22, 18), CCSizeMake(lbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        self.chatTextLb:setAnchorPoint(ccp(0, 1))
        self.chatTextLb:setColor(G_littleBtnColor)
        self.chatBlueBg:addChild(self.chatTextLb)
        
        self.chatNextSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
        self.chatNextSp:setAnchorPoint(ccp(1, 0))
        self.chatBlueBg:addChild(self.chatNextSp)
        
        local function chatSkipHandler()
            local function checkOkHandler()
                self:toEndStep()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),checkOkHandler,getlocal("dialog_title_prompt"),getlocal("newGuide3_skip_prompt"),true,3)
        end
        self.chatCloseItem = GetButtonItem6("guide3_close_btn.png", chatSkipHandler)
        self.chatCloseItem:setAnchorPoint(ccp(1, 0.5))
        
        local menuBtn = CCMenu:createWithItem(self.chatCloseItem)
        menuBtn:setPosition(0, 0)
        menuBtn:setTouchPriority(-22)
        self.chatBlueBg:addChild(menuBtn)
    end
    
    if self.chatBlackBg ~= nil then
        self.chatBlackBg:removeFromParentAndCleanup(true)
        self.chatBlackBg = nil
    end
    local function clickLayer()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.chatTextIdx == 3 or self.chatTextIdx == 7 then
            do return end
        end
        if self.chatLayer then
            self.chatLayer:setVisible(false)
            self.chatLayer:setPositionY(999)
        end
        self:showSkipLayer(true)
        if nextCallBack then
            nextCallBack()
        end
    end
    
    self.chatBlackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), clickLayer)
    self.chatBlackBg:setContentSize(G_VisibleSize)
    self.chatBlackBg:setAnchorPoint(ccp(0, 0))
    self.chatBlackBg:setPosition(0, 0)
    self.chatBlackBg:setTouchPriority(-21)
    self.chatBlackBg:setOpacity(0)
    self.chatLayer:addChild(self.chatBlackBg, 1)
    
    self.chatLayer:setVisible(true)
    self.chatLayer:setPositionY(0)
    
    self.chatPersonSp:setFlipX(false)
    self.chatPersonSp:setFlipX(false)
    
    local personLast = self.chatPersonSp:getTag()
    if personLast ~= person then
        local personFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("guide3_hero_man"..person..".png")
        self.chatPersonSp:setDisplayFrame(personFrame)
        self.chatPersonSp:setScale(420 / self.chatPersonSp:getContentSize().height)
    end
    
    self.chatNameLb:setString(name)
    self.chatTextLb:setString(text)
    
    if direct == 1 then
        self.chatPersonSp:setFlipX(true)
        self.chatPersonSp:setAnchorPoint(ccp(1, 0))
        self.chatPersonSp:setPosition(G_VisibleSizeWidth, self.chatBlueBg:getPositionY() - self.chatBlueBg:getContentSize().height / 2)
        
        self.chatNameLb:setPosition(lbStartPosX, self.chatBlueBg:getContentSize().height - 20)
        self.chatTextLb:setPosition(lbStartPosX, self.chatBlueBg:getContentSize().height - 45)
        self.chatNextSp:setPosition(self.chatBlueBg:getContentSize().width - lbStartPosX - self.chatPersonSp:getContentSize().width*self.chatPersonSp:getScale(), 10)
        self.chatCloseItem:setPosition(self.chatBlueBg:getContentSize().width - lbStartPosX - self.chatPersonSp:getContentSize().width*self.chatPersonSp:getScale(), self.chatNameLb:getPositionY())
    else
        self.chatBlueBg:setFlipX(true)
        
        self.chatPersonSp:setAnchorPoint(ccp(0, 0))
        self.chatPersonSp:setPosition(0, self.chatBlueBg:getPositionY() - self.chatBlueBg:getContentSize().height / 2)
        
        self.chatNameLb:setPosition(lbStartPosX + self.chatPersonSp:getContentSize().width*self.chatPersonSp:getScale(), self.chatBlueBg:getContentSize().height - 20)
        self.chatTextLb:setPosition(self.chatNameLb:getPositionX(), self.chatBlueBg:getContentSize().height - 45)
        self.chatNextSp:setPosition(self.chatBlueBg:getContentSize().width - lbStartPosX, 10)
        self.chatCloseItem:setPosition(self.chatBlueBg:getContentSize().width - lbStartPosX, self.chatNameLb:getPositionY())
    end
    if self.chatTextIdx == 3 or self.chatTextIdx == 7 then

        local menuBtn = CCMenu:create()

        local function btnHandler(tmpTag)
            if tmpTag == 3 then
                self:showChatDialog(nextCallBack)
            else
                nextCallBack()
            end
            if menuBtn then
                menuBtn:removeFromParentAndCleanup(true)
                menuBtn = nil
            end
        end

        local btnStr1 = getlocal("newGuide3_selectBtnName_1")
        if self.chatTextIdx == 7 then
            btnStr1 = getlocal("newGuide3_selectBtnName_3")
        end

        local function btn1Handler()
            btnHandler(self.chatTextIdx)
            self.chatTextIdx = self.chatTextIdx + 1
        end
        local btn1 = GetButtonItem6("guide3_selectBtn_1.png", btn1Handler, btnStr1, G_getLS(22, 18))
        btn1:setAnchorPoint(ccp(0, 0))
        btn1:setPosition(lbStartPosX, 20)
        menuBtn:addChild(btn1)

        if self.chatTextIdx == 3 then
            local function btn2Handler()
                self.chatTextIdx = self.chatTextIdx + 1
                btnHandler(self.chatTextIdx - 1)
            end
            local btn2 = GetButtonItem6("guide3_selectBtn_2.png", btn2Handler, getlocal("newGuide3_selectBtnName_2"), G_getLS(22, 18))
            btn2:setAnchorPoint(ccp(0, 0))
            btn2:setPosition(btn1:getPositionX() + btn1:getContentSize().width + 50, btn1:getPositionY())
            menuBtn:addChild(btn2)
        else
            btn1:setPosition(btn1:getPositionX() + btn1:getContentSize().width + 50, btn1:getPositionY())
        end

        menuBtn:setPosition(0, 0)
        menuBtn:setTouchPriority(-22)
        self.chatBlueBg:addChild(menuBtn)

        self.chatNextSp:setVisible(false)

        self.chatTextLb:setColor(G_newGuideFontColor)
    else
        self.chatNextSp:setVisible(true)
        self.chatTextLb:setColor(G_littleBtnColor)
    end
end

-- 显示特殊按钮
function scriptActionMgr:showSpecialBtn(nextCallBack, btnType, btnText)
    -- if self:checkIsOver() then
    --     do return end
    -- end
    -- self:showSkipLayer(false)
    
    -- if self.btnLayer ~= nil then
    --     self.btnLayer:removeFromParentAndCleanup(true)
    --     self.btnLayer = nil
    -- end
    
    -- self.btnLayer = CCLayer:create()
    -- self.btnLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    -- self.btnLayer:setPosition(0, 0)
    -- self.guideLayer:addChild(self.btnLayer, 30)

    -- local blackBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    -- blackBgSp:setContentSize(G_VisibleSize)
    -- blackBgSp:setAnchorPoint(ccp(0, 0))
    -- blackBgSp:setPosition(0, 0)
    -- blackBgSp:setTouchPriority(-31)
    -- blackBgSp:setOpacity(150)
    -- self.btnLayer:addChild(blackBgSp)
    
    -- local selectN = CCSprite:createWithSpriteFrameName("guide3_btn_"..btnType.."1.png")
    -- local selectS = CCSprite:createWithSpriteFrameName("guide3_btn_"..btnType.."2.png")
    -- local selectD = CCSprite:createWithSpriteFrameName("guide3_btn_"..btnType.."1.png")
    
    -- local actionSpN = CCSprite:createWithSpriteFrameName("guide3_btn"..btnType.."_1.png")
    -- actionSpN:setPosition(selectN:getContentSize().width / 2, selectN:getContentSize().height / 2 + 12)
    -- actionSpN:setScale(2)
    -- G_setBlendFunc(actionSpN, GL_SRC_ALPHA, GL_ONE)
    -- selectN:addChild(actionSpN, 1)
    -- local action1 = G_getImageSequenceAnimate("guide3_btn"..btnType.."_", 1, 15, 0.1, true)
    -- actionSpN:runAction(action1)

    -- local bigBtnItem
    -- local function btnHandler()
    --     if G_checkClickEnable() == false then
    --         do return end
    --     else
    --         base.setWaitTime = G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local function endCallBack()
    --         if self.btnLayer then
    --             self.btnLayer:removeFromParentAndCleanup(true)
    --             self.btnLayer = nil
    --         end
    --         self:showSkipLayer(true)
    --         if nextCallBack then
    --             nextCallBack()
    --         end
    --     end
        
    --     if bigBtnItem then
    --         local actionSp = CCSprite:createWithSpriteFrameName("guide3_btnClick_1.png")
    --         actionSp:setPosition(bigBtnItem:getContentSize().width / 2, bigBtnItem:getContentSize().height / 2 + 12)
    --         actionSp:setScale(2)
    --         G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)
    --         bigBtnItem:addChild(actionSp, 1)
    --         local clickAction = G_getImageSequenceAnimate("guide3_btnClick_", 1, 13, 0.07)
    --         actionSp:runAction(G_getActionSequence({clickAction, CCCallFunc:create(endCallBack)}))
    --     else
    --         endCallBack()
    --     end
    -- end
    
    -- bigBtnItem = CCMenuItemSprite:create(selectN, selectS, selectD)
    -- bigBtnItem:registerScriptTapHandler(btnHandler)
    -- bigBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    -- bigBtnItem:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 3)
    -- bigBtnItem:setOpacity(0)

    -- bigBtnItem:runAction(G_getActionSequence({CCDelayTime:create(0), CCFadeIn:create(0.15)}))
    
    -- if btnText then
    --     local btnLb = GetTTFLabelWrap(getlocal(btnText), 26, CCSizeMake(bigBtnItem:getContentSize().width + 75, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    --     btnLb:setAnchorPoint(ccp(0.5, 1))
    --     btnLb:setPosition(bigBtnItem:getContentSize().width / 2, 0)
    --     bigBtnItem:addChild(btnLb)
    --     btnLb:setOpacity(0)

    --     btnLb:runAction(G_getActionSequence({CCDelayTime:create(0), CCFadeIn:create(0.15)}))
    -- end
    
    -- local menuBtn = CCMenu:createWithItem(bigBtnItem)
    -- menuBtn:setPosition(0, 0)
    -- menuBtn:setTouchPriority(-32)
    -- self.btnLayer:addChild(menuBtn)
end

function scriptActionMgr:checkIsOver()
    return self.isOver
end

function scriptActionMgr:showStoryWords(storyId, callBack)

    if self.storyLayer then
        do return end
    end

    local canClickFlag = false

    local function toNextHandler()
        if canClickFlag == true then
            canClickFlag = false
            if self.storyLayer then
                self.storyLayer:removeFromParentAndCleanup(true)
                self.storyLayer = nil
            end
            if callBack then
                callBack()
            end
        end
    end

    self.storyLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), toNextHandler)
    self.storyLayer:setContentSize(G_VisibleSize)
    self.storyLayer:setAnchorPoint(ccp(0, 0))
    self.storyLayer:setPosition(0, 0)
    self.storyLayer:setTouchPriority(-21)
    self.guideLayer:addChild(self.storyLayer, 3)

    local picName = storyId == 0 and "scene/newguid_start.jpg" or "boatImage/newUI2/newGuide/newjpg/guide3_story_"..storyId..".jpg"

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create(picName)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0, 0))
    bgSp:setPosition(0, 0)
    bgSp:setOpacity(0)
    if G_VisibleSizeHeight > bgSp:getContentSize().height then
        bgSp:setScaleY(G_VisibleSizeHeight / bgSp:getContentSize().height)
    end
    self.storyLayer:addChild(bgSp, 1)
    if self.jpgList == nil then
        self.jpgList = {}
    end
    self.jpgList[picName] = true

    local storyLb = GetTTFLabelWrap(getlocal("newGuide3_story_word_" .. storyId), G_getLS(26, 22), CCSizeMake(G_VisibleSizeWidth - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom, "Helvetica-Bold")
    storyLb:setAnchorPoint(ccp(0.5, 0))
    storyLb:setPosition(G_VisibleSizeWidth / 2, 25)
    storyLb:setOpacity(0)
    self.storyLayer:addChild(storyLb, 2)

    local nextSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
    nextSp:setAnchorPoint(ccp(1, 0.5))
    nextSp:setPosition(self.storyLayer:getContentSize().width, self.storyLayer:getContentSize().height - 15)
    self.storyLayer:addChild(nextSp, 3)

    local skipLb = GetTTFLabel(getlocal("activity_shengdanbaozang_nextBtn"), G_getLS(23, 21))
    skipLb:setAnchorPoint(ccp(1, 0.5))
    skipLb:setPosition(nextSp:getPositionX() - nextSp:getContentSize().width - 10, nextSp:getPositionY())
    self.storyLayer:addChild(skipLb, 4)

    bgSp:runAction(CCFadeIn:create(0.3))

    local function setClick()
        canClickFlag = true
    end
    local setClickFunc = CCCallFunc:create(setClick)
    storyLb:runAction(G_getActionSequence({CCFadeIn:create(0.3),setClickFunc}))
end

function scriptActionMgr:showStoryChatImage(callBack)

    if self.storyChatLayer then
        do return end
    end

    -- local canClickFlag = false

    local function toNextHandler()
        -- if canClickFlag == true then
        --     canClickFlag = false
            
        -- end
    end

    self.storyChatLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), toNextHandler)
    self.storyChatLayer:setContentSize(G_VisibleSize)
    self.storyChatLayer:setAnchorPoint(ccp(0, 0))
    self.storyChatLayer:setPosition(0, 0)
    self.storyChatLayer:setTouchPriority(-21)
    self.guideLayer:addChild(self.storyChatLayer, 3)

    local leftHscale = 0.6 --左边的遮盖点在全屏高度的0.7位置处
    local rightHscale = 0.4 --右边的遮盖点在全屏高度的0.3位置处

    local leftPosScale = rightHscale
    local rightPosScale = leftHscale

    local imgPath1 = "scene/newguid_1.jpg"
    local imgPath2 = "scene/newguid_2.jpg"
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local picLeft = CCSprite:create(imgPath1)
    local picRight = CCSprite:create(imgPath2)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local lbSize=28
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" then
        lbSize=22
    end
    picLeft:setAnchorPoint(ccp(0,0))
    picLeft:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight * leftPosScale))
    self.storyChatLayer:addChild(picLeft,4)

    local leftLabel = GetTTFLabelWrap(getlocal("newguide_word1"),lbSize,CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    picLeft:addChild(leftLabel)
    leftLabel:setPosition(ccp(160,490))--480
    leftLabel:setColor(ccc3(0, 0, 0))

    local leftMoveTo1 = CCMoveTo:create(0.3, ccp(0, G_VisibleSizeHeight * leftPosScale))
    local leftMoveTo2 = CCMoveTo:create(2.0, ccp(G_VisibleSizeWidth - picLeft:getContentSize().width, G_VisibleSizeHeight * leftPosScale))
    local seq1 = G_getActionSequence({leftMoveTo1, leftMoveTo2})

    picRight:setAnchorPoint(ccp(1,1))
    picRight:setPosition(ccp(0,G_VisibleSizeHeight * rightPosScale))

    local rightLabel = GetTTFLabelWrap(getlocal("newguide_word2"),lbSize,CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    picRight:addChild(rightLabel)
    rightLabel:setPosition(ccp(540,520))
    rightLabel:setColor(ccc3(0, 0, 0))

    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight*rightPosScale))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)

    local stencil=CCDrawNode:getAPolygon(G_VisibleSize,leftHscale,rightHscale)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(picRight) --被遮罩
    self.storyChatLayer:addChild(clipper,5)

    if self.jpgList == nil then
        self.jpgList = {}
    end
    self.jpgList[imgPath1] = true
    self.jpgList[imgPath2] = true

    local function endFun()
        -- canClickFlag = true
        if self.storyChatLayer then
            self.storyChatLayer:removeFromParentAndCleanup(true)
            self.storyChatLayer = nil
        end
        if callBack then
            callBack()
        end
    end

    local function toShowThirdScene()
        self.storyChatLayer:setOpacity(0)

        local leftMoveTo3 = CCMoveTo:create(0.2, ccp(-picLeft:getContentSize().width, G_VisibleSizeHeight * leftPosScale))
        picLeft:runAction(leftMoveTo3)

        local endCallRight = CCCallFuncN:create(endFun)
        local rightMoveTo3 = CCMoveTo:create(0.2, ccp(G_VisibleSizeWidth + picRight:getContentSize().width, G_VisibleSizeHeight * rightPosScale))
        picRight:runAction(G_getActionSequence({rightMoveTo3, endCallRight})) 
    end
    local rightMoveTo1 = CCMoveTo:create(0.3, ccp(G_VisibleSizeWidth, G_VisibleSizeHeight * rightPosScale))
    local rightMoveTo2 = CCMoveTo:create(2.0, ccp(picRight:getContentSize().width, G_VisibleSizeHeight * rightPosScale))
    local delay1 = CCDelayTime:create(0.1)
    local nextScene = CCCallFuncN:create(toShowThirdScene)
    local seq2 = G_getActionSequence({rightMoveTo1, rightMoveTo2, delay1, nextScene})
    
    picLeft:runAction(seq1)
    picRight:runAction(seq2)
end
