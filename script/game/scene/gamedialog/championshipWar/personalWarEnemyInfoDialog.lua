--军团锦标赛个人战 查看NPC对手
personalWarEnemyInfoDialog=commonDialog:new()

function personalWarEnemyInfoDialog:new(enemyInfo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.enemyInfo = enemyInfo
    nc.type = 1005
    return nc
end

--用户处理特殊需求,没有可以不写此方法
function personalWarEnemyInfoDialog:doUserHandler()
    if self.panelLineBg then
        if(G_isIphone5()==true or G_isIphoneX() == true)then
            self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,800))
        else
            self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,690))
        end
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-100))
    end
    self:initMainDialog()
end

-- 初始化主页
function personalWarEnemyInfoDialog:initMainDialog()
    -- 玩家基础信息
    if self.enemyInfo then
        local topDiffY = 10
        if(G_isIphone5()==true or G_isIphoneX() == true)then
            topDiffY=20
        end
        local headPicName = self.enemyInfo.npcIcon
        local photoBoxAdd = self.enemyInfo.picBoxAdd

        local photoBg = playerVoApi:getPlayerPhotoSpGroup(headPicName,photoBoxAdd,"player_photoBg.png",nil,nil,"playerPhoto_defaultBox.png")
        photoBg:setAnchorPoint(ccp(0.5,0.5))
        photoBg:setPosition(35+photoBg:getContentSize().width/2,self.panelLineBg:getPositionY()-topDiffY-photoBg:getContentSize().height/2)
        self.bgLayer:addChild(photoBg)
        photoBg:setOpacity(0)

        local contentBgWidth = self.panelLineBg:getContentSize().width - (photoBg:getPositionX()+photoBg:getContentSize().width/2+20)

        local checkPointId = championshipWarVoApi:getCurrentCheckpointId()
        local checkpointLb = GetTTFLabelWrap(getlocal("championshipWar_checkpoint_numth", {checkPointId}),G_t4,CCSizeMake(contentBgWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        checkpointLb:setAnchorPoint(ccp(0,1))
        checkpointLb:setPosition(ccp(photoBg:getPositionX()+photoBg:getContentSize().width/2+15,photoBg:getPositionY()+photoBg:getContentSize().height/2-10))
        self.bgLayer:addChild(checkpointLb)

        -- 类型
        local typeStr
        if checkPointId % 3 == 0 then
            typeStr = getlocal("championshipWar_personal_difficulty")
        else
            typeStr = getlocal("championshipWar_personal_easy")
        end
        local typeLb = GetTTFLabelWrap(getlocal("alien_tech_type",{typeStr}),G_t5,CCSizeMake(contentBgWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        typeLb:setAnchorPoint(ccp(0,1))
        typeLb:setPosition(ccp(checkpointLb:getPositionX(),checkpointLb:getPositionY()-checkpointLb:getContentSize().height-15))
        self.bgLayer:addChild(typeLb)

        -- 战斗力
        local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{FormatNumber(self.enemyInfo.fight)}),G_t5,CCSizeMake(contentBgWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        powerLb:setAnchorPoint(ccp(0,1))
        powerLb:setPosition(ccp(checkpointLb:getPositionX(),typeLb:getPositionY()-typeLb:getContentSize().height-15))
        self.bgLayer:addChild(powerLb)

        -- 可获兑换券
        local getLb = GetTTFLabelWrap(getlocal("championshipWar_canGetJuan",{self.enemyInfo.star}),G_t5,CCSizeMake(contentBgWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        getLb:setAnchorPoint(ccp(0,1))
        getLb:setPosition(ccp(checkpointLb:getPositionX(),powerLb:getPositionY()-powerLb:getContentSize().height-15))
        self.bgLayer:addChild(getLb)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local tvBg =CCSprite:create("public/player/player_tvBg.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        tvBg:setAnchorPoint(ccp(0.5,0))
        local tvBgScaleY = 0.86
        if(G_isIphone5()==true or G_isIphoneX() == true)then
            tvBgScaleY = 1
        end
        tvBg:setScaleY(tvBgScaleY)
        tvBg:setPosition(ccp(G_VisibleSizeWidth/2,self.panelLineBg:getPositionY() - self.panelLineBg:getContentSize().height+10))
        self.bgLayer:addChild(tvBg)

        -- 部队
        if self.enemyInfo.troop then

            local troopsInfo = self.enemyInfo.troop
            local posY = tvBg:getPositionY() +  tvBg:getContentSize().height*tvBgScaleY - 46 * tvBgScaleY * 0.5
            
            -- 敌人数量
            local lbX = G_VisibleSizeWidth/2 - 132
            local enemyNumLb = GetTTFLabelWrap(getlocal("championshipWar_enemyNum"),G_t11,CCSizeMake(lbX-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            local enemyNumLb2 = GetTTFLabel(getlocal("championshipWar_enemyNum"),G_t11)
            if enemyNumLb2:getContentSize().width < enemyNumLb:getContentSize().width then
                enemyNumLb2:setAnchorPoint(ccp(1,0.5))
                enemyNumLb2:setPosition(ccp(lbX,posY))
                self.bgLayer:addChild(enemyNumLb2)
            else
                enemyNumLb:setAnchorPoint(ccp(0,0.5))
                enemyNumLb:setPosition(ccp(20,posY))
                self.bgLayer:addChild(enemyNumLb)
            end



            local totalEnemy = troopsInfo.num[1]
            local leftEnemy  = troopsInfo.num[2]
            local per = leftEnemy/totalEnemy
            if per < 0 then
                per = 0
            end

            if per > 1 then
                per = 1
            end
            AddProgramTimer(self.bgLayer,ccp(self.bgLayer:getContentSize().width/2,posY),21,22,leftEnemy.."/"..totalEnemy,"player_barBgGreen.png","player_barGreen.png",23,1,1,nil,22)
            local timerSpriteLv = self.bgLayer:getChildByTag(21)
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            timerSpriteLv:setPercentage(per * 100)

            local troopInfo
            -- 排列舰队
            for i=0,1,1 do
                for j=0,2,1 do
                    local index=((j+1)+(i*3))
                    local shipPosX = self.bgLayer:getContentSize().width/2+2
                    local shipPosY = tvBg:getPositionY() +  tvBg:getContentSize().height*tvBgScaleY - 46 * tvBgScaleY - 10
                    -- 舰队背景
                    local tankBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("killRace_troop_cell_bg.png",CCRect(42, 42, 5, 5),function()end)
                    tankBgSp:setContentSize(CCSizeMake(260,130))
                    tankBgSp:setAnchorPoint(ccp(0,1))
                    tankBgSp:setPosition(ccp(shipPosX-(tankBgSp:getContentSize().width+4)*i,shipPosY-tankBgSp:getContentSize().height*j-20*j))
                    self.bgLayer:addChild(tankBgSp)
                    -- -- 数字标记
                    local numberSp = CCSprite:createWithSpriteFrameName("troops_pos_"..index..".png")
                    numberSp:setAnchorPoint(ccp(1,0))
                    numberSp:setPosition(ccp(tankBgSp:getContentSize().width-8,8))
                    tankBgSp:addChild(numberSp)
                    -- 该玩家护航舰队数据
                    troopInfo = troopsInfo.tank[index]
                    if troopInfo and troopInfo ~= 0 and SizeOfTable(troopInfo) > 0 then
                        local shipId = RemoveFirstChar(troopInfo[1]) 
                        shipId = tonumber(shipId)

                        local shipIconSp=CCSprite:createWithSpriteFrameName(tankCfg[shipId].icon)
                        local shipIconScale = 0.6
                        shipIconSp:setScale(shipIconScale)
                        shipIconSp:setAnchorPoint(ccp(0,0.5))
                        shipIconSp:setPosition(ccp(tankBgSp:getPositionX()+10,tankBgSp:getPositionY()-tankBgSp:getContentSize().height/2))
                        self.bgLayer:addChild(shipIconSp)
                        
                        local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipId].name),G_t5,CCSizeMake(tankBgSp:getContentSize().width-shipIconSp:getContentSize().width*shipIconScale-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        soldiersLbName:setAnchorPoint(ccp(0,1))
                        soldiersLbName:setPosition(ccp(shipIconSp:getPositionX()+shipIconSp:getContentSize().width*shipIconScale+5,shipIconSp:getPositionY()+shipIconSp:getContentSize().width*shipIconScale/2))
                        self.bgLayer:addChild(soldiersLbName)
                        
                        local soldiersLbNum = GetTTFLabel(troopInfo[2],G_t5)
                        soldiersLbNum:setAnchorPoint(ccp(0,0))
                        soldiersLbNum:setPosition(ccp(soldiersLbName:getPositionX(),shipIconSp:getPositionY()-shipIconSp:getContentSize().width*shipIconScale/2+5))
                        self.bgLayer:addChild(soldiersLbNum)
                    else
                        -- 没有tank的时候显示标记
                        local signSp=CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                        signSp:setAnchorPoint(ccp(0.5,0.5))
                        signSp:setPosition(ccp(tankBgSp:getContentSize().width/2,tankBgSp:getContentSize().height/2-15))
                        tankBgSp:addChild(signSp,1)
                    end
                end
            end
        end

        self:showButton()
    end
end

function personalWarEnemyInfoDialog:showButton()
    local btnBgSp=tolua.cast(self.bgLayer:getChildByTag(111),"LuaCCScale9Sprite")
    if btnBgSp then
        btnBgSp:removeFromParentAndCleanup(true)
        btnBgSp = nil
    end
    local bgH = self.panelLineBg:getPositionY()-self.panelLineBg:getContentSize().height
    btnBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
    btnBgSp:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,bgH))
    btnBgSp:setAnchorPoint(ccp(0.5,0))
    btnBgSp:setPosition(ccp(self.panelLineBg:getPositionX(),0))
    btnBgSp:setOpacity(0)
    btnBgSp:setTag(111)
    self.bgLayer:addChild(btnBgSp)

    local btnDiffY = bgH - 80
    if(G_isIphone5()==true or G_isIphoneX() == true)then
        btnDiffY = bgH - 100
    end
    -- 挑战
    if championshipWarVoApi:isEndBattle() == true then
        local cfg = championshipWarVoApi:getWarCfg()
        local price = cfg.singleWarCost[championshipWarVoApi:getAttackNum() + 1] or 0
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
                    self:showButton()
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_success_str"), 30)
                    championshipWarVoApi:showPersonalWarTroopDialog(self.enemyInfo.diff, self.layerNum + 1, self)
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
        local resetBtn = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png", touchResetHandler, nil, getlocal("championshipWar_personal_resetBattle"), G_t8)
        local resetMenu = CCMenu:createWithItem(resetBtn)
        resetMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        resetMenu:setPosition(btnBgSp:getContentSize().width-100,btnDiffY)
        btnBgSp:addChild(resetMenu)
        if championshipWarVoApi:getAttackNum() == cfg.singleWarTimes then
            resetBtn:setEnabled(false)
        end
        local goldLb = GetTTFLabel(tostring(price), 20)
        goldLb:setAnchorPoint(ccp(1, 0.5))
        goldLb:setPosition(resetMenu:getPositionX(), resetMenu:getPositionY() + resetBtn:getContentSize().height / 2 + 20)
        btnBgSp:addChild(goldLb)
        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setAnchorPoint(ccp(0, 0.5))
        goldSp:setPosition(goldLb:getPosition())
        btnBgSp:addChild(goldSp)
        local countLb = GetTTFLabel(getlocal("championshipWar_lottery_num", {championshipWarVoApi:getAttackNum() .. "/" .. cfg.singleWarTimes}), 22)
        countLb:setAnchorPoint(ccp(0.5, 1))
        countLb:setPosition(resetMenu:getPositionX(), resetMenu:getPositionY() - resetBtn:getContentSize().height / 2)
        btnBgSp:addChild(countLb)
    else
        local function attackHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local state = championshipWarVoApi:getWarState()
            if state ~= 10 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                do return end
            end
            championshipWarVoApi:showPersonalWarTroopDialog(self.enemyInfo.diff, self.layerNum + 1, self)
        end
        local attackItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",attackHandler,nil,getlocal("alliance_challenge_fight"),G_t8)
        attackItem:setPosition(ccp(btnBgSp:getContentSize().width-100,btnDiffY))
        local menu = CCMenu:createWithItem(attackItem)
        menu:setPosition(ccp(0,0))
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        btnBgSp:addChild(menu)
    end
end


function personalWarEnemyInfoDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function personalWarEnemyInfoDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/player_tvBg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_displayAllCommonDialog()
end



