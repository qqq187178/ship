seaDrillWarBattleDialog = commonDialog:new()

function seaDrillWarBattleDialog:new(enemy,zk,ships)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    self.enemy = enemy
    self.zk = zk
    self.ships = ships    
    G_ap("boatImage/pressedPkg/newBattleImage", 1)
    G_ap("public/boatRace/boatRaceImage2", 1)
    return nc
end

function seaDrillWarBattleDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.closeBtn:setVisible(false)
    self:initTitle()
end

function seaDrillWarBattleDialog:initTitle()
    self:showScriptAction()

    local mask = G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_battleMask.png",ccp(0,0),{anchorCcp=ccp(0,0)})
    if G_SH > 1136 then
        mask:setScaleY(G_SH/1136)
    end
    self.battleNode = CCNode:create()
    self.battleNode:setPosition(0,0)
    self.bgLayer:addChild(self.battleNode,10)

    self.blueBg = G_addSp(self.battleNode,ccp(75,G_SH-412),"seaDrillWar_battle2.png",{anchorCcp=ccp(0.5,0.5),childNum=5,scaleX=-1})
    self.redBg = G_addSp(self.battleNode,ccp(574,G_SH-428),"seaDrillWar_battle1.png",{anchorCcp=ccp(0.5,0.5),childNum=5,scaleX=-1})

    local head = playerVoApi:getPlayerPhotoSpGroup(playerVo.pic,playerVo.pic2,"unionDrill_picBg.png",nil)
    head:setPosition(ccp(114,112))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    head:setScaleX(-0.6)
    head:setScaleY(0.6)
    self.blueBg:addChild(head,6)

    local name1 = G_addLb(self.blueBg,ccp(125,21),playerVoApi:getPlayerName(),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),childNum=6})
    name1:setScaleX(-1)

    local head2 = playerVoApi:getPlayerPhotoSpGroup(self.enemy[2],{self.enemy[3],self.enemy[4]},"unionDrill_picBg.png",nil)
    head2:setPosition(ccp(425,161))
    head2:setAnchorPoint(ccp(0.5,0.5))
    head2:setScaleX(-0.6)
    head2:setScaleY(0.6)
    self.redBg:addChild(head2,6)
    
    local name2 = G_addLb(self.redBg,ccp(434,239),self.enemy[1],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),childNum=6})
    name2:setScaleX(-1)
    -- self.battleSp = G_addSp(self.bgLayer,ccp(320,500),"seaDrillWar_battle.png",{anchorCcp=ccp(0.5,0.5),scaleX=2,childNum=5})

    local vsLight = G_addSp(self.battleNode,ccp(320,G_SH-428),"seaDrillWar_vsLight.png",{anchorCcp=ccp(0.5,0.5),scaleX=-1})
    local vs = G_addSp(self.battleNode,ccp(320,G_SH-428),"seaDrillWar_vs.png",{anchorCcp=ccp(0.5,0.5),childNum=7})

    local vsDelay = CCDelayTime:create(0.1)
    local vsScale = CCScaleTo:create(0.3,2)
    local vsFade = CCFadeOut:create(0.3)
    local vsSpw = CCSpawn:createWithTwoActions(vsScale,vsFade)
    local vsSeq = CCSequence:createWithTwoActions(vsDelay,vsSpw)
    vs:runAction(vsSeq)

    G_dayin(self.zk)
    local actionList = CCArray:create()
    local nodeDelay = CCDelayTime:create(0.4)
    actionList:addObject(nodeDelay)

    local addBgEff = CCCallFunc:create(function ()
        G_addOneEff(self.redBg,ccp(-6,13),10,"seaDrillWar_redEff",{anchorCcp=ccp(0,0),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(self.redBg,ccp(0,0),7,"seaDrillWar_glow",{anchorCcp=ccp(0,0),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        G_addOneEff(self.blueBg,ccp(0,0),10,"seaDrillWar_blueEff",{anchorCcp=ccp(0,0),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(self.blueBg,ccp(0,0),7,"seaDrillWar_glow",{anchorCcp=ccp(0,0),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
    end)

    actionList:addObject(addBgEff)
    local nodeDelay2 = CCDelayTime:create(0.7)
    actionList:addObject(nodeDelay2)

    local addBgAct = CCCallFunc:create(function ()
        local jump1_1 = CCMoveTo:create(1.5,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()+10))
        local jump1_2 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()-20))
        local jump1_3 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()+10))
        local del1 = CCDelayTime:create(1)
        local jump1_4 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()+10))
        local jump1_5 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()-10))
        local jump1_6 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()-10))
        local jump1_7 = CCMoveTo:create(1/6,ccp(self.redBg:getPositionX(),self.redBg:getPositionY()+10))
        self.redBg:runAction(G_getActionSequence({jump1_1,jump1_2,jump1_3,del1,jump1_4,jump1_5,jump1_6,jump1_7}))
        local jump2_1 = CCMoveTo:create(1.5,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()-10))
        local jump2_2 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()+20))
        local jump2_3 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()-10))
        local del2 = CCDelayTime:create(1)
        local jump2_4 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()-10))
        local jump2_5 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()+10))
        local jump2_6 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()+20))
        local jump2_7 = CCMoveTo:create(1/6,ccp(self.blueBg:getPositionX(),self.blueBg:getPositionY()-20))
        self.blueBg:runAction(G_getActionSequence({jump2_1,jump2_2,jump2_3,del2,jump2_4,jump2_5,jump2_6,jump2_7}))
    end)
    actionList:addObject(addBgAct)
    local move1 = CCMoveTo:create(1.5,ccp(-100,0))
    local move2 = CCMoveTo:create(1/6,ccp(-90,0))
    local move3 = CCMoveTo:create(1/6,ccp(-105,0))
    local move4 = CCMoveTo:create(1/6,ccp(-90,0))
    local move5 = CCMoveTo:create(1/6,ccp(-120,0))
    local move6 = CCMoveTo:create(2/3,ccp(100,0))
    local move7 = CCMoveTo:create(1/6,ccp(115,0))
    local move8 = CCMoveTo:create(1/6,ccp(100,0))
    local move9 = CCMoveTo:create(1/6,ccp(115,0))
    local move10 = CCMoveTo:create(1/6,ccp(100,0))
    local move11 = CCMoveTo:create(1/6,ccp(0,0))

    actionList:addObject(move1)
    actionList:addObject(move2)
    actionList:addObject(move3)
    actionList:addObject(move4)
    actionList:addObject(move5)
    actionList:addObject(move6)
    actionList:addObject(move7)
    actionList:addObject(move8)
    actionList:addObject(move9)
    actionList:addObject(move10)
    actionList:addObject(move11)

    for k,v in pairs(self.zk) do
        local hpA,hpB = v[1],v[2]
        local posX = 640 * hpA / (hpA+hpB) - 320
        local move = CCMoveTo:create(1,ccp(posX,0))
        actionList:addObject(move)
    end
    local closeCb = CCCallFunc:create(function ()
        print("战斗结束")
        local winTimes = seaDrillWarVoApi:getData("curWin")
        local loseTimes = seaDrillWarVoApi:getData("curLose")
        if winTimes >= seaDrillWarVoApi:getCfg("finishWinNums") or seaDrillWarVoApi:getLife() <= 0 then
            print("演习结束")
            seaDrillWarVoApi:showEnd(self.layerNum+1,self)
            self:close()
            do return end
        end
        if winTimes <= seaDrillWarVoApi:getCfg("changeModeWin") or seaDrillWarVoApi:getData("reportr") == -1 then
            seaDrillWarVoApi:showEvent(self.layerNum+1,self,self.ships,self.enemy[5])
        else
            seaDrillWarVoApi:showDFWin(self.layerNum+1,self,self.enemy[5])
        end
        self:close()
    end)
    actionList:addObject(closeCb)

    local seq = CCSequence:create(actionList)
    self.battleNode:runAction(seq)
end

function seaDrillWarBattleDialog:showScriptAction()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mapSp = CCSprite:create("public/seaDrillWar/seaDrillWar_battleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    self.focusScale = 1
    self.allMapScale = G_VisibleSizeHeight / self.mapSp:getContentSize().height
    self.mapSp:setAnchorPoint(ccp(0.5, 0.5))
    self.mapSp:setOpacity(0)
    self.mapSp:setScale(self.allMapScale)
    self.mapSp:setPosition(G_SW / 2, G_SH / 2)
    self.bgLayer:addChild(self.mapSp)
    
    -- 显示我方舰队
    self:initShipSp(1)
    -- 显示敌方舰队
    self:initShipSp(2)
    
    local function startHandler()
        self:startScriptAction()
    end
    local fadeTime = 0.5
    self.mapSp:runAction(G_getActionSequence({CCFadeIn:create(fadeTime), CCCallFunc:create(startHandler)}))
    self:showShip(1)
end

function seaDrillWarBattleDialog:initShipSp(shipType)
    local showShipCfg = {
        {
            a10025 = {163, 456.5, nil, 3},
            a10027 = {255, 289.5, nil, 3},
            a20125 = {416, 323.5, "s45", 3.5},
            a20065 = {124, 239.5, "s84", 4.5},
            a10045 = {165, 98.5, "s56", 5.5},
            a10026 = {355, 119.5, "s8", 5},
        },
        {
            a20125 = {215, G_SH-414, "s99", 3},
            a10095 = {374, G_SH-378, "s98", 3},
            a10075 = {450, G_SH-536, "s97", 3.5},
            a20065 = {303, G_SH-225, "s111", 3},
            a20155 = {454, G_SH-180, "s63", 3},
            a10025 = {526, G_SH-339, nil, 3},
        },
    }
    if G_isIphoneX() then
        for k,v in pairs(showShipCfg[2]) do
            v[2] = v[2] - 114
        end
    end
    if self.allShipSp == nil then
        self.allShipSp = {}
    end
    if self.allShipSp[shipType] == nil then
        self.allShipSp[shipType] = {}
    end
    for shipKey, cfg in pairs(showShipCfg[shipType]) do
        self:addRes(shipKey)
        local strtank, showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(shipType, shipKey, cfg[3], nil, cfg[3] ~= nil and true or nil)
        if showSkinFlag == true then
            if self.loadPlist == nil then
                self.loadPlist = {}
            end
            self.loadPlist[shipKey] = boatSkinVoApi:loadBattleSkinPlist(shipKey)
        end
        local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
        particleS:setPositionType(kCCPositionTypeGrouped)
        particleS:setPosition(cfg[1], cfg[2])
        self.mapSp:addChild(particleS, 1)
        local shipSp = CCSprite:createWithSpriteFrameName(strtank)
        shipSp:setPosition(cfg[1], cfg[2])

        local shipSortCfg = {
            {"a10025", "a10027", "a20125", "a20065", "a10045", "a10026", },
            {"a20125", "a10095", "a10075", "a20065", "a20155", "a10025"},
        }
        shipSp:setScale(0.7)
        self.mapSp:addChild(shipSp, 2)
        self.allShipSp[shipType][shipKey] = shipSp
        
        local posx, posy = shipSp:getPosition()
        local delay = CCDelayTime:create(math.random() * 5)
        local moveto = CCMoveTo:create(1.0, ccp(posx, posy + 3))
        local moveback = CCMoveTo:create(1.0, ccp(posx, posy))
        local moveSeq = G_getActionSequence({delay, moveto, moveback})
        shipSp:runAction(CCRepeatForever:create(moveSeq))
    end
end

function seaDrillWarBattleDialog:startScriptAction()
    
    local function showNextStep3()
        self:startShipWar()
    end

    showNextStep3()
end


function seaDrillWarBattleDialog:bomb(bType, pos, delayTime, endCallBack)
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

function seaDrillWarBattleDialog:playHitAudiooEffect(isMiss)
    PlayEffect(isMiss == true and audioCfg.miss or audioCfg.tankHit)
end

function seaDrillWarBattleDialog:showShip(shipType)
    if self.allShipSp and self.allShipSp[shipType] then
        for k, v in pairs(self.allShipSp[shipType]) do
            v:runAction(CCFadeIn:create(0.01))
        end
    end
end

function seaDrillWarBattleDialog:addRes(key)
    if self.addResPathTb == nil then
        self.addResPathTb = {}
    end
    local id = tonumber(RemoveFirstChar(key))
    local tid = GetTankOrderByTankId(id)
    local str = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
    table.insert(self.addResPathTb, str)
    G_ap(str, 1)
end

function seaDrillWarBattleDialog:startShipWar()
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

function seaDrillWarBattleDialog:fire(shipSp, shipType, shipKey, shipIdx)
    local fireNode = tolua.cast(shipSp:getChildByTag(11), "CCNode")
    local fireSp = nil
    local showShipCfg = {
        {
            a10025 = {163, 456.5, nil, 3},
            a10027 = {255, 289.5, nil, 3},
            a20125 = {416, 323.5, "s45", 3.5},
            a20065 = {124, 239.5, "s84", 4.5},
            a10045 = {165, 98.5, "s56", 5.5},
            a10026 = {355, 119.5, "s8", 5},
        },
        {
            a20125 = {215, G_SH-414, "s99", 3},
            a10095 = {374, G_SH-378, "s98", 3},
            a10075 = {450, G_SH-536, "s97", 3.5},
            a20065 = {303, G_SH-225, "s111", 3},
            a20155 = {454, G_SH-180, "s63", 3},
            a10025 = {526, G_SH-339, nil, 3},
        },
    }
    if G_isIphoneX() then
        for k,v in pairs(showShipCfg[2]) do
            v[2] = v[2] - 114
        end
    end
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
            -- fireSp:setFlipX(true)
            fireSp:setAnchorPoint(ccp(1, 0))
            fireSp:setRotation(106)
            fireSp:setPosition(fireNode:getContentSize().width * 0.5, fireNode:getContentSize().height * 0.5)
        else
            -- 从右下打左上
            fireSp:setAnchorPoint(ccp(1, 0))
            fireSp:setRotation(-74)
            fireSp:setPosition(fireNode:getContentSize().width * 0.5, fireNode:getContentSize().height * 0.5)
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
    local fireDelayCfg = { {0.5, 0.1, 0.3, 0.8, 0.6, 1}, {0.2, 0.4, 0.7, 0.9,0.3,0.6} }
    fireSp:runAction(G_getActionSequence({CCDelayTime:create(0.5 + fireDelayCfg[shipType][shipIdx]), CCRepeat:create(seq, 15)}) )
end

function seaDrillWarBattleDialog:playFireAudioEffect(isShip)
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


function seaDrillWarBattleDialog:shipBomb(shipType, shipKey, delayTime)
    local enmeyShipType = 3 - shipType
    local shipSortCfg = {
        {"a10025", "a10027", "a20125", "a20065", "a10045", "a10026", },
        {"a20125", "a10095", "a10075", "a20065", "a20155", "a10025"},
    }
    local showShipCfg = {
        {
            a10025 = {163, 456.5, nil, 3},
            a10027 = {255, 289.5, nil, 3},
            a20125 = {416, 323.5, "s45", 3.5},
            a20065 = {124, 239.5, "s84", 4.5},
            a10045 = {165, 98.5, "s56", 5.5},
            a10026 = {355, 119.5, "s8", 5},
        },
        {
            a20125 = {215, G_SH-414, "s99", 3},
            a10095 = {374, G_SH-378, "s98", 3},
            a10075 = {450, G_SH-536, "s97", 3.5},
            a20065 = {303, G_SH-225, "s111", 3},
            a20155 = {454, G_SH-180, "s63", 3},
            a10025 = {526, G_SH-339, nil, 3},
        },
    }
    if G_isIphoneX() then
        for k,v in pairs(showShipCfg[2]) do
            v[2] = v[2] - 114
        end
    end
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

function seaDrillWarBattleDialog:getShipSortIdx(shipType, shipKey)
    local shipSortCfg = {
        {"a10025", "a10027", "a20125", "a20065", "a10045", "a10026", },
        {"a20125", "a10095", "a10075", "a20065", "a20155", "a10025"},
    }
    if shipSortCfg[shipType] then
        for k, v in pairs(shipSortCfg[shipType]) do
            if v == shipKey then
                return k
            end
        end
    end
    return 1
end

function seaDrillWarBattleDialog:dispose()
    if self.addResPathTb and SizeOfTable(self.addResPathTb) > 0 then
        for k, v in pairs(self.addResPathTb) do
            G_rp(v, 1)
        end
        self.addResPathTb = nil
    end
    G_rp("boatImage/pressedPkg/newBattleImage", 1)
    G_rp("public/boatRace/boatRaceImage2", 1)
end
