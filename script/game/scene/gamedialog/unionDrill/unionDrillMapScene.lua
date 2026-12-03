unionDrillMapScene=commonDialog:new()

function unionDrillMapScene:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.uiLayerNum = 10
    nc.troopLineVo = {}
    nc.troopDetail = {}
    nc.lastRequestTime = 0
    nc.endFlag = false
    nc.touchArr = {}
    nc.maxScale = 2
    nc.minScale = 0.6
    nc.resultCellTb = {}
    nc.tickPauseTimes = 0

    spriteController:addPlist("public/unionDrill/unionDrillMapImage1.plist")
    spriteController:addTexture("public/unionDrill/unionDrillMapImage1.pvr.ccz")

    spriteController:addPlist("public/serverWarLocal/serverWarLocalCity.plist")
    spriteController:addTexture("public/serverWarLocal/serverWarLocalCity.png")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addTexture("public/unionDrill/unionDrill_mapBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

-- 初始化地图
function unionDrillMapScene:initMap()

    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)
    self.closeBtn = nil

    self.clayer=CCLayer:create()
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.clayer:setAnchorPoint(ccp(0,0))
    self.clayer:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.clayer,1)

    self.background=LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(20,20,10,10),function()end)
    self.background:setContentSize(CCSizeMake(2048,2048))
    self.background:setAnchorPoint(ccp(0,0))
    self.background:setPosition(ccp(0,0))
    self.background:setOpacity(0)
    self.clayer:addChild(self.background)

    local mapTexture=spriteController:getTexture("public/unionDrill/unionDrill_mapBg.jpg")
    local mapBg=CCSprite:createWithTexture(mapTexture)
    mapBg:setAnchorPoint(ccp(0,0))
    mapBg:setPosition(0,0)
    self.background:addChild(mapBg,1)

    self.mapSize = CCSizeMake(self.background:getContentSize().width,self.background:getContentSize().height)

    self.islandSpTb = {}
    self.islandLifeBar = {}
    self.islandFireSp = {}
    local memberList = unionDrillVoApi:getMemberList()
    local num = 1
    for k,v in pairs(memberList) do
        local function clickIsland()
            if self.isMoved==true then
                do return end
            end
            PlayEffect(audioCfg.mouseClick)
            if unionDrillVoApi:checkPartnerExit(k)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_partnerExitPrompt"),28)
                do return end
            end
            if unionDrillVoApi:checkMemberDead(k)==true then
                if unionDrillVoApi:checkIslandIsNpc(k)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_islandDeadPrompt"),28)
                else
                    if unionDrillVoApi:getReviveTimes()>0 then
                        local costItem = FormatItem(unionDrillCfg.main.resurgenceItem)
                        costItem = costItem[1]
                        local function confirm()
                            if bagVoApi:getItemNumId(costItem.id)>0 then
                                local function quitCallBack(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        if self:checkWarCanRefresh() == false then
                                            do return end
                                        end
                                        unionDrillVoApi:reviveSendMessage(k)
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_revivePrompt2"),28)
                                        self:reviveRefreshIsland(k)
                                        self:refreshIslandStatus(k)
                                        bagVoApi:useItemNumId(costItem.id,costItem.num)
                                    end
                                end
                                socketHelper:unionDrillRevive(quitCallBack,unionDrillVoApi:getMyRoomId(),k,0)
                            else
                                if unionDrillCfg.main.resurgenceGem>playerVoApi:getGems() then --钻石不足
                                    GemsNotEnoughDialog(nil,nil,unionDrillCfg.main.resurgenceGem-playerVoApi:getGems(),self.layerNum+2,unionDrillCfg.main.resurgenceGem)
                                else
                                    local function quitCallBack(fn,data)
                                        local ret,sData=base:checkServerData(data)
                                        if ret==true then
                                            if self:checkWarCanRefresh() == false then
                                                do return end
                                            end
                                            unionDrillVoApi:reviveSendMessage(k)
                                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_revivePrompt2"),28)
                                            self:reviveRefreshIsland(k)
                                            self:refreshIslandStatus(k)
                                            playerVoApi:setGems(playerVoApi:getGems()-unionDrillCfg.main.resurgenceGem)
                                        end
                                    end
                                    socketHelper:unionDrillRevive(quitCallBack,unionDrillVoApi:getMyRoomId(),k,1)
                                end
                            end
                        end
                        local promptStr = nil
                        if bagVoApi:getItemNumId(costItem.id)>0 then
                            promptStr = getlocal("unionDrill_islandReviveType",{costItem.num,costItem.name})
                        else
                            promptStr = getlocal("ac_cpkz_tab2_lab1",{unionDrillCfg.main.resurgenceGem})
                        end
                        if G_checkIsSameString(k,unionDrillVoApi:getMyIslandKey())==true then
                            promptStr = getlocal("unionDrill_islandDeadPrompt3",{promptStr})
                        else
                            promptStr = getlocal("unionDrill_islandDeadPrompt1",{promptStr})
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_islandDeadPrompt2"),28)
                    end
                end
            else
                unionDrillVoApi:showIslandInfoSmallDialog(self.layerNum+1,k)
            end
        end

        local picName,isShowSkin = unionDrillVoApi:getIslandPic(k)
        local islandSp = LuaCCSprite:createWithSpriteFrameName(picName,clickIsland)
        islandSp:setPosition(v[8][1],v[8][2])
        islandSp:setTouchPriority(-(self.layerNum-1)*20-3)
        self.background:addChild(islandSp,2)
        self.islandSpTb[k] = islandSp

        if k==unionDrillVoApi:getMyIslandKey() then
            self.noDefenseSp = CCSprite:createWithSpriteFrameName("unionDrill_noDefense.png")
            self.noDefenseSp:setAnchorPoint(ccp(0.5,0))
            self.noDefenseSp:setPosition(islandSp:getContentSize().width/2,islandSp:getContentSize().height)
            self.noDefenseSp:setVisible(false)
            islandSp:addChild(self.noDefenseSp,1)
        end

        if isShowSkin==true then
            G_getMainBuildAddSkin(v[15],islandSp)
        end
        local wallId = v[22]
        if wallId and wallId~=0 then
            local showScaleCfg = {w7=0.75, w12=0.65}
            local showScale = showScaleCfg["w"..wallId]
            G_getMainBuildAddWall(wallId, islandSp, {scale1 = showScale,isWorld = true})
        end
        AddProgramTimer(self.background,ccp(v[8][1],v[8][2]-65),110+num,120+num,nil,"unionDrill_lifeBarBg.png","unionDrill_lifeBar.png",130+num,1,1,nil,nil,5)
        local timerSpriteLv = self.background:getChildByTag(110+num)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(unionDrillVoApi:getEnemyLeftLifePercent(k)*100)
        self.islandLifeBar[k] = timerSpriteLv
        local timerSpriteBg = tolua.cast(self.background:getChildByTag(130+num),"CCSprite")
        self.islandLifeBar[k].bgSp = timerSpriteBg
        if unionDrillVoApi:checkMemberDead(k)==true or unionDrillVoApi:checkPartnerExit(k)==true then
            if self.islandLifeBar[k] then
                self.islandLifeBar[k]:setVisible(false)
            end
            if self.islandLifeBar[k].bgSp then
                self.islandLifeBar[k].bgSp:setVisible(false)
            end
        end
        local nameLb = GetTTFLabel(unionDrillVoApi:getNpcName(k,v[2]), G_getLS(20,18))
        local nameBgPic = unionDrillVoApi:checkIslandIsNpc(k)==true and "unionDrill_nameBkg2.png" or "world_scene_play_name_bkg.png"
        local nameBgSp = CCSprite:createWithSpriteFrameName(nameBgPic)
        local nameBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_scene_play_name_bkg.png", CCRect(80, 10, 1, 1), function()end)
        nameBgSp:setAnchorPoint(ccp(0.5,1))
        nameBgSp:setPosition(timerSpriteLv:getPositionX(),timerSpriteLv:getPositionY()-12)
        nameBgSp:setContentSize(CCSizeMake(math.max(G_getW(nameBgSp), nameLb:getContentSize().width + 66), 44))
        self.background:addChild(nameBgSp,2)

        nameLb:setAnchorPoint(ccp(0.5,0.5))
        nameLb:setPosition(nameBgSp:getContentSize().width/2+18,nameBgSp:getContentSize().height/2)
        nameBgSp:addChild(nameLb)

        G_addLb(nameBgSp, ccp(26, G_getH(nameBgSp)*0.5), v[3], 18, {anchorCcp=ccp(0.5,0.5)})

        if unionDrillVoApi:checkIslandIsNpc(k)==false then
            -- 气泡 需要复活
            local needReviveSp = CCSprite:createWithSpriteFrameName("unionDrill_needRevive.png")
            needReviveSp:setAnchorPoint(ccp(0.5,0))
            needReviveSp:setPosition(v[8][1],v[8][2]+islandSp:getContentSize().height/2)
            self.background:addChild(needReviveSp,2)
            self.islandLifeBar[k].needRevive = needReviveSp
            if unionDrillVoApi:checkMemberDead(k)==true and unionDrillVoApi:checkPartnerExit(k) == false then
                needReviveSp:setVisible(true)
            else
                needReviveSp:setVisible(false)
            end
        end
        num = num + 1
    end

    local function refreshListener(event,data)
        if self:checkWarCanRefresh() == false then
            do return end
        end
        if data then
            if data.flag==1 then -- 刷行军队列
                self:refreshTv()
                self:initTroopLine()
            elseif data.flag==2 then -- 别人行军路线刷新
                -- if (data.uid and G_checkIsSameNumber(data.uid,playerVoApi:getUid())==true) or (data.uid2 and G_checkIsSameNumber(data.uid2,playerVoApi:getUid())==true) then
                --     self:refreshTv()
                -- end
                self:initTroopLine()
            -- elseif data.flag==3 then -- 海岛状态更新
            --     if data.key then
            --         self:refreshIslandStatus(data.key)
            --         self:refreshFire(data.key)
            --         self:reviveRefreshIsland(data.key)
            --     end
            -- elseif data.flag==4 then -- 结算
            --     self.endFlag = true
            --     unionDrillVoApi:showResultSmallDialog(20,self,data)
            elseif data.flag==7 then -- 队友强制退出
                self:reviveRefreshIsland(data.ukey)
                self:refreshIslandStatus(data.ukey)
                if data.hero then
                    local reviverName = unionDrillVoApi:getMemberDataByKeyAndIdx(data.ukey,2)
                    local heroName = unionDrillVoApi:getMemberDataByKeyAndIdx(data.hero,2)
                    if data.ukey==unionDrillVoApi:getMyIslandKey() then -- 别人救自己
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("unionDrill_revivePrompt1",{unionDrillVoApi:getNpcName(data.hero,heroName),getlocal("you")}),nil,self.layerNum+5,nil,function()end)
                    else
                        -- 别人救别人
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_revivePrompt1",{unionDrillVoApi:getNpcName(data.hero,heroName),unionDrillVoApi:getNpcName(data.ukey,reviverName)}),28)
                    end
                end
            elseif data.flag==9 then -- 显示战斗结果
                self:showTroopResultCell(data.win,data.key,data.name)
                self:showNpcBoomAction(data.key)
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("unionDrill.map.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("unionDrill.map.refresh",refreshListener)
    end

    base:addNeedRefresh(self)

    self:focusMyIsland()
end

-- 显示所有基地的搬家特效
function unionDrillMapScene:showMoveEff()
    local memberList = unionDrillVoApi:getMemberList()
    for k,v in pairs(self.islandSpTb) do
        local moveEffId = memberList[k][23]
        if moveEffId and moveEffId~=0 and baseMoveVoApi then
            v:setVisible(false)
            baseMoveVoApi:playBaseMoveEffect(v,moveEffId,2,function() v:setVisible(true) end)
        end
    end
end

function unionDrillMapScene:initUI()

    -- 上部UI
    self.topBgSp = LuaCCSprite:createWithSpriteFrameName("unionDrill_topBg.png",function()end)
    self.topBgSp:setAnchorPoint(ccp(0.5,1))
    self.topBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    self.topBgSp:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(self.topBgSp,self.uiLayerNum)

    --头像
    local photoSp = playerVoApi:getPlayerPhotoSpById(playerVoApi:getPic())
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    photoSp:setScale(95/photoSp:getContentSize().height)
    photoSp:setPosition(55,60)
    self.topBgSp:addChild(photoSp,4)

    local function clickPhotoHandler()
        self:focusMyIsland()
    end
    local photoClickSp = LuaCCSprite:createWithSpriteFrameName("blueBg.png",clickPhotoHandler)
    photoClickSp:setAnchorPoint(ccp(0.5,0.5))
    photoClickSp:setPosition(55,60)
    photoClickSp:setTouchPriority(-(self.layerNum-1)*20-10)
    photoClickSp:setOpacity(0)
    self.topBgSp:addChild(photoClickSp)

    -- 稀土 钻石 
    local goldIconSp = CCSprite:createWithSpriteFrameName("resource_gold.png")
    goldIconSp:setAnchorPoint(ccp(0,0.5))
    goldIconSp:setPosition(118+13,17)
    goldIconSp:setScale(34/goldIconSp:getContentSize().height)
    self.topBgSp:addChild(goldIconSp)

    self.goldNumLb = GetTTFLabelWrap(FormatNumber(playerVoApi:getGold()),18,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.goldNumLb:setAnchorPoint(ccp(0,0.5))
    self.goldNumLb:setPosition(goldIconSp:getPositionX()+goldIconSp:getContentSize().width*goldIconSp:getScale()+3,goldIconSp:getPositionY())
    self.topBgSp:addChild(self.goldNumLb,4)

    -- 钻石
    local gemsIconSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemsIconSp:setAnchorPoint(ccp(0,0.5))
    gemsIconSp:setPosition(272+13,goldIconSp:getPositionY())
    gemsIconSp:setScale(34/gemsIconSp:getContentSize().height)
    self.topBgSp:addChild(gemsIconSp)

    self.gemsNumLb = GetTTFLabelWrap(FormatNumber(playerVoApi:getGems()),18,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.gemsNumLb:setAnchorPoint(ccp(0,0.5))
    self.gemsNumLb:setPosition(gemsIconSp:getPositionX()+gemsIconSp:getContentSize().width*gemsIconSp:getScale()+3,gemsIconSp:getPositionY())
    self.topBgSp:addChild(self.gemsNumLb,4)

    local posX = 110
    local posY = self.topBgSp:getContentSize().height-32.5
    self.targetSpTb = {}
    self.targetBarTb = {}
    for k=1,3 do -- 敌方势力
        
        local targetSp = CCSprite:createWithSpriteFrameName(unionDrillVoApi:getIslandPic("n"..k))
        targetSp:setAnchorPoint(ccp(0.5,0.5))
        targetSp:setPosition(posX+(k-0.5)*105,posY)
        targetSp:setScale(65/targetSp:getContentSize().height)
        self.topBgSp:addChild(targetSp)
        self.targetSpTb["n"..k] = targetSp

        local xFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_xFlag.png")
        xFlagSp:setPosition(targetSp:getPositionX(),targetSp:getPositionY())
        if unionDrillVoApi:checkMemberDead("n"..k)~=true then
            xFlagSp:setVisible(false)
        end
        self.topBgSp:addChild(xFlagSp)
        self.targetSpTb["n"..k].xFlagSp = xFlagSp

        AddProgramTimer(targetSp,ccp(targetSp:getContentSize().width/2,15),110,120,nil,"unionDrill_lifeBarBg.png","unionDrill_lifeBar.png",130,1,1)
        local timerSpriteLv = targetSp:getChildByTag(110)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(unionDrillVoApi:getEnemyLeftLifePercent("n"..k)*100)
        self.targetBarTb["n"..k] = timerSpriteLv

        if k==2 then
            self.killEnemyLb = GetTTFLabelWrap(getlocal("unionDrill_enemyFont",{unionDrillVoApi:getFubenNpcNum()-unionDrillVoApi:getFubenAlive(),unionDrillVoApi:getFubenNpcNum()}),16,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            self.killEnemyLb:setAnchorPoint(ccp(0.5,1))
            self.killEnemyLb:setPosition(targetSp:getPositionX(),targetSp:getPositionY()-targetSp:getContentSize().height*targetSp:getScale()/2+2)
            self.topBgSp:addChild(self.killEnemyLb)
        end
    end

    local leftTimeFontLb = GetTTFLabelWrap(getlocal("unionDrill_leftTime"),G_getLS(20,16),CCSizeMake(145,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    leftTimeFontLb:setAnchorPoint(ccp(1,0))
    leftTimeFontLb:setPosition(self.topBgSp:getContentSize().width,self.topBgSp:getContentSize().height-40+1)
    self.topBgSp:addChild(leftTimeFontLb)

    self.leftTimeLb = GetTTFLabelWrap(GetTimeStrForFleetSlot(unionDrillVoApi:getFubenEndTime()-base.serverTime),G_getLS(20,16),CCSizeMake(145,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.leftTimeLb:setAnchorPoint(ccp(1,1))
    self.leftTimeLb:setPosition(self.topBgSp:getContentSize().width,leftTimeFontLb:getPositionY()-6)
    self.topBgSp:addChild(self.leftTimeLb)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,5 do
            local params = {}
            if i==1 then    
                table.insert(params,unionDrillCfg.main.retreatFree)
            elseif i==4 then    
                table.insert(params,unionDrillCfg.main.accelerateRate*100)
                table.insert(params,unionDrillCfg.main.accelerateFree)
            elseif i==5 then
                table.insert(params,unionDrillVoApi:getCfgResurgenceNum(unionDrillVoApi:getFubenDifficultLv()))    
                table.insert(params,unionDrillCfg.main.resurgenceHp)
            end
            table.insert(tabStr,getlocal("unionDrill_desc"..i,params))
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(self.topBgSp:getContentSize().width-15,10)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0,0)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-10)
    self.topBgSp:addChild(infoBtn,2)

    -- 底部UI
    self.bottomBgSp = LuaCCSprite:createWithSpriteFrameName("unionDrill_bottomBg.png",function()end)
    self.bottomBgSp:setAnchorPoint(ccp(0.5,0))
    self.bottomBgSp:setPosition(G_VisibleSizeWidth/2,0)
    self.bottomBgSp:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(self.bottomBgSp,self.uiLayerNum)

    local chatBg,chatMenu = G_initChat(self.bottomBgSp,self.layerNum,true,3,17,70,nil,nil,nil)
    chatBg:setPosition(G_VisibleSizeWidth-chatBg:getContentSize().width,75)
    chatBg:setTouchPriority(-(self.layerNum-1)*20-10)
    chatMenu:setTouchPriority(-(self.layerNum-1)*20-10)
    self.chatBg = chatBg

    local funcMenu = CCMenu:create()
    funcMenu:setPosition(0,0)
    funcMenu:setTouchPriority(-(self.layerNum-1)*20-10)
    self.bottomBgSp:addChild(funcMenu)

    local function addFuncBtn(btnPic,handler,btnStr,posX,posY,btnTag)
        local btnItem = GetButtonItem6(btnPic,handler)
        btnItem:setAnchorPoint(ccp(0.5,0.5))
        btnItem:setPosition(posX,posY)
        funcMenu:addChild(btnItem)
        btnItem:setTag(btnTag)

        local btnNameLb = GetTTFLabelWrap(btnStr,G_getLS(20,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        btnNameLb:setAnchorPoint(ccp(0.5,0.5))
        btnNameLb:setPosition(btnItem:getContentSize().width/2,14)
        btnItem:addChild(btnNameLb)

        if btnTag==106 or btnTag==103 or btnTag==102 then

            local num = 0
            if btnTag==106 then
                self.actualTroopNum = unionDrillVoApi:getAllTroopQueue(true,true)
                num = self.actualTroopNum
            elseif btnTag==103 then
                self.reportUnReadNum = emailVoApi:getHasUnread(2)
                num = self.reportUnReadNum
            elseif btnTag==102 then
                local bRet = unionDrillVoApi:getNeedRepairFleets()
                self.needRepairFleetsNum = SizeOfTable(bRet)
                num = self.needRepairFleetsNum
            end
            
            local iconWidth=36
            local iconHeight=36
            local newsNumLabel = GetTTFLabel(num,18)
            newsNumLabel:setTag(11)
            if newsNumLabel:getContentSize().width+10>iconWidth then
                iconWidth=newsNumLabel:getContentSize().width+10
            end
            newsNumLabel:setColor(G_ColorWhite)

            local numRedBg = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
            numRedBg:setContentSize(CCSizeMake(iconWidth,iconHeight))
            numRedBg:setAnchorPoint(CCPointMake(0.5,0.5))
            numRedBg:setPosition(ccp(btnItem:getContentSize().width-5,btnItem:getContentSize().height-20))
            btnItem:addChild(numRedBg)
            numRedBg:addChild(newsNumLabel,1)
            newsNumLabel:setPosition(iconWidth/2,iconHeight/2)
            if btnTag==106 then
                self.actualNewNumBg = numRedBg
            elseif btnTag==103 then
                self.reportUnReadNumBg = numRedBg
            elseif btnTag==102 then
                self.needRepairFleetsNumBg = numRedBg
            end

            if num>0 then
                numRedBg:setVisible(true)
            else
                numRedBg:setVisible(false)
            end
        end
    end

    local function funcHandler(tag)
        PlayEffect(audioCfg.mouseClick)
        if tag==101 then
            self:close()
            unionDrillVoApi:checkShowWindow()
        elseif tag==102 then
            unionDrillVoApi:showDefenseTroopDialog(self.layerNum+1)
        elseif tag==103 then
            emailVoApi:showMainDialog(self.layerNum+1,1)
        elseif tag==104 then
            shopVoApi:showPropDialog(self.layerNum+1,true)
        elseif tag==105 then
            local tmpRoomId = unionDrillVoApi:getMyRoomId()
            local tmpIslandKey = unionDrillVoApi:getMyIslandKey()
            local function confirm()
                local function quitCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        unionDrillVoApi:sendSyncData(166, {id = tmpRoomId, ukey=tmpIslandKey})
                        self:close()
                    end
                end
                socketHelper:unionDrillQuitFuben(quitCallBack,tmpRoomId)  
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("unionDrill_quitPrompt"),nil,self.layerNum+1)
        elseif tag==106 then
            unionDrillVoApi:showActualSmallDialog(self.layerNum+1)
        end
    end
    addFuncBtn("unionDrill_return.png",funcHandler,getlocal("coverFleetBack"),70,52,101)
    addFuncBtn("unionDrill_shipBtn.png",funcHandler,getlocal("fleetInfoTitle2"),215,40,102)
    addFuncBtn("unionDrill_reportBtn.png",funcHandler,getlocal("allianceWar_battleReport"),335,40,103)
    addFuncBtn("unionDrill_bagBtn.png",funcHandler,getlocal("prop"),455,40,104)
    addFuncBtn("unionDrill_quitBtn.png",funcHandler,getlocal("exit"),575,40,105)
    addFuncBtn("unionDrill_actualBtn.png",funcHandler,getlocal("unionDrill_actualBtn"),575,180,106)

    self:initTroopQueue()
end

function unionDrillMapScene:refreshIslandStatus(islandKey)

    if self.islandLifeBar and self.islandLifeBar[islandKey] then
        self.islandLifeBar[islandKey]:setPercentage(unionDrillVoApi:getEnemyLeftLifePercent(islandKey)*100)
        if unionDrillVoApi:checkMemberDead(islandKey)==true or unionDrillVoApi:checkPartnerExit(islandKey)==true then
            if self.islandLifeBar[islandKey] then
                self.islandLifeBar[islandKey]:setVisible(false)
            end
            if self.islandLifeBar[islandKey].bgSp then
                self.islandLifeBar[islandKey].bgSp:setVisible(false)
            end
        end
    end

    if unionDrillVoApi:checkIslandIsNpc(islandKey)==true and self.targetBarTb and self.targetBarTb[islandKey] then
        self.targetBarTb[islandKey]:setPercentage(unionDrillVoApi:getEnemyLeftLifePercent(islandKey)*100)
        if unionDrillVoApi:checkMemberDead(islandKey)==true and self.targetSpTb[islandKey] then
            local picName = unionDrillVoApi:getIslandPic(islandKey)
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
            self.targetSpTb[islandKey]:setDisplayFrame(frame)
            if self.targetSpTb[islandKey].xFlagSp then
                self.targetSpTb[islandKey].xFlagSp:setVisible(true)
            end
        end
    end
end

function unionDrillMapScene:initTroopQueue()

    self.cellWidth = 300
    self.cellHeight = 65
    self.cellPartTb = {}
    self.troopQueue = unionDrillVoApi:getMyTroopQueueData()
    self.queueTvNum = #self.troopQueue
    self.showQueueFlag = self.queueTvNum>0 and 1 or 2 -- 1=显示 2=隐藏 0=正在执行
    local queuePosY = self.showQueueFlag==1 and (self.bottomBgSp:getContentSize().height+self.cellHeight*3+15) or (self.bottomBgSp:getContentSize().height+38)
    local queueBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_slotHeader.png",CCRect(0,40,294,5),function()end)
    queueBg:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight*3+15))
    queueBg:setAnchorPoint(ccp(0,1))
    queueBg:setPosition(0,queuePosY)
    self.bgLayer:addChild(queueBg,self.uiLayerNum-1)
    self.queueBgSp = queueBg

    self.arrowSp = CCSprite:createWithSpriteFrameName("unionDrill_slotArrow.png")
    self.arrowSp:setAnchorPoint(ccp(1,0.5))
    self.arrowSp:setPosition(queueBg:getContentSize().width-10,queueBg:getContentSize().height-20)
    queueBg:addChild(self.arrowSp)
    if self.showQueueFlag==1 then
        self.arrowSp:setFlipY(false)
    else
        self.arrowSp:setFlipY(true)
    end

    local function hideOrShowQueue()
        PlayEffect(audioCfg.mouseClick)
        self:clickQueueHideOrShow()
    end
    
    local clickSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),hideOrShowQueue)
    clickSp:setContentSize(CCSizeMake(self.cellWidth,38))
    clickSp:setAnchorPoint(ccp(0,1))
    clickSp:setPosition(0,queueBg:getContentSize().height)
    clickSp:setTouchPriority(-(self.layerNum-1)*20-9)
    clickSp:setOpacity(0)
    queueBg:addChild(clickSp,self.uiLayerNum-1)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.queueTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,queueBg:getContentSize().height-40),nil)
    self.queueTv:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.queueTv:setPosition(0,0)
    queueBg:addChild(self.queueTv)
    self.queueTv:setMaxDisToBottomOrTop(50)

    local queueFontLb = GetTTFLabel(getlocal("alienMines_troops"),G_getLS(20,16))
    queueFontLb:setAnchorPoint(ccp(0,0.5))
    queueFontLb:setPosition(G_getLS(30,15),queueBg:getContentSize().height-20)
    queueFontLb:setColor(G_PropertyColor21)
    queueBg:addChild(queueFontLb)

    self.queueNumLb = GetTTFLabel("("..self.queueTvNum.."/"..unionDrillCfg.main.queueMaxNum..")",G_getLS(20,16))
    self.queueNumLb:setAnchorPoint(ccp(0,0.5))
    self.queueNumLb:setPosition(queueFontLb:getPositionX()+queueFontLb:getContentSize().width+G_getLS(20,10),queueFontLb:getPositionY())
    queueBg:addChild(self.queueNumLb)
end

function unionDrillMapScene:clickQueueHideOrShow()
    local function moveHandler(flag)
        if self.queueBgSp then
            self.showQueueFlag = 0
            local moveToPos
            if flag==1 then
                moveToPos = ccp(0,self.bottomBgSp:getContentSize().height+38)
            else
                moveToPos = ccp(0,self.bottomBgSp:getContentSize().height+self.queueBgSp:getContentSize().height)
            end
            local moveTo = CCMoveTo:create(0.3,moveToPos)
            local function actionEndHandler()
                self.showQueueFlag = flag + 1
                if self.arrowSp then
                    if self.showQueueFlag==1 then
                        self.arrowSp:setFlipY(false)
                    else
                        self.arrowSp:setFlipY(true)
                    end
                end
            end
            local actionEndFunc = CCCallFunc:create(actionEndHandler)
            local seq = CCSequence:createWithTwoActions(moveTo,actionEndFunc)
            self.queueBgSp:runAction(seq)
        end    
    end
    if self.showQueueFlag==0 then
        do return end
    else
        moveHandler(self.showQueueFlag%2)
    end
end

function unionDrillMapScene:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.queueTvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local cellData = self.troopQueue[cellIdx]

        local status = unionDrillVoApi:getTroopStatus(cellData.tid)

        local function showTroopDetail()
            if self and self.queueTv and self.queueTv:getScrollEnable()==true and self.queueTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if status~=5 then
                    local function showTroopDetailSmallDialog(troopInfo)
                        if self:checkWarCanRefresh() == false then
                            do return end
                        end
                        local tmpData = G_clone(cellData)
                        tmpData.troop = troopInfo
                        unionDrillVoApi:showTroopDetailSmallDialog(self.layerNum+1,self,tmpData)
                    end
                    self:getTroopDetail(showTroopDetailSmallDialog,cellData)
                end
            end
        end

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),showTroopDetail)
        backSprie:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        backSprie:setOpacity(0)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-6)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local posX = 5
        if cellData then

            local statusIcon = CCSprite:createWithSpriteFrameName("unionDrill_slotIcon.png")
            statusIcon:setAnchorPoint(ccp(0,0.5))
            statusIcon:setPosition(posX,bgHeight/2)
            backSprie:addChild(statusIcon)

            local timerStr = nil
            if cellData.t2 and cellData.t2>0 then
                timerStr = GetTimeStrForFleetSlot(cellData.t2-base.serverTime)
            end
            AddProgramTimer(backSprie,ccp(posX+statusIcon:getContentSize().width+5+127/2,15),110,120,timerStr,"unionDrill_slotBarBg.png","unionDrill_slotBar.png",130,1,1,nil,16)
            local barSp = backSprie:getChildByTag(110)
            local tmp = { status=status }
            if barSp then
                barSp = tolua.cast(barSp,"CCProgressTimer")
                barSp:setPercentage((base.serverTime-cellData.t1)/(cellData.t2-cellData.t1)*100)
                tmp.bar = barSp

                local timeLb = barSp:getChildByTag(120)
                if timeLb then
                    timeLb = tolua.cast(timeLb,"CCLabelTTF")
                    if status==3 then
                        timeLb:setVisible(false)
                    end
                    tmp.label = timeLb
                end
            end
            self.cellPartTb[tostring(cellData.tid)] = tmp

            local statusLb = GetTTFLabel(unionDrillVoApi:getTroopStatusStr(cellData.tid),G_getLS(20,16))
            statusLb:setAnchorPoint(ccp(0.5,0.5))
            statusLb:setPosition(barSp:getPositionX(),bgHeight/2+10)
            backSprie:addChild(statusLb)

            local function speedHandler()
                if self and self.queueTv and self.queueTv:getScrollEnable()==true and self.queueTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if (cellData.status==1 or cellData.status==2) and cellData.attacker==unionDrillVoApi:getMyIslandKey() then
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_speedUpPrompt1"),28)
                        do return end
                    end
                    local costGems = unionDrillVoApi:getSpeedUpCostGems()
                    local function confirm()
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if self:checkWarCanRefresh() == false then
                                    do return end
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                self:refreshTv()
                                -- self:addOneTroopLine(cellData,true)
                                self:initTroopLine()
                                if costGems>0 then
                                    playerVoApi:setGems(playerVoApi:getGems() - costGems)
                                end
                            end
                        end
                        socketHelper:unionDrillTroopSpeedUp(requestCallBack,unionDrillVoApi:getMyRoomId(),cellData.tid,unionDrillVoApi:getSpeedUpCostGems())
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("unionDrill_speedUpPrompt",{costGems}),nil,self.layerNum+1)
                end
            end
            local speedItem = GetButtonItem4("unionDrill_btnSpeed.png","unionDrill_btnSpeedDown.png",nil,speedHandler,nil,true)
            speedItem:setAnchorPoint(ccp(1,0.5))
            speedItem:setPosition(bgWidth-5,bgHeight/2)
            speedItem:setEnabled(false)

            local function returnHandler()
                if self and self.queueTv and self.queueTv:getScrollEnable()==true and self.queueTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if cellData.status==3 then
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if self:checkWarCanRefresh() == false then
                                    do return end
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                self:refreshTv()
                                -- self:addOneTroopLine(cellData,true)
                                self:initTroopLine()
                            end
                        end
                        socketHelper:unionDrillTroopHelpBack(requestCallBack,unionDrillVoApi:getMyRoomId(),cellData.tid)
                    else
                        if cellData.status~=1 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_returnPrompt1"),28)
                            do return end
                        end
                        local costGems = unionDrillVoApi:getReturnCostGems()
                        local function confirm()
                            local function requestCallBack(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    if self:checkWarCanRefresh() == false then
                                        do return end
                                    end
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                    self:refreshTv()
                                    -- self:addOneTroopLine(cellData,true)
                                    self:initTroopLine()
                                    if costGems>0 then
                                        playerVoApi:setGems(playerVoApi:getGems() - costGems)
                                    end
                                end
                            end
                            socketHelper:unionDrillTroopReturn(requestCallBack,unionDrillVoApi:getMyRoomId(),cellData.tid,unionDrillVoApi:getReturnCostGems())
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("unionDrill_returnPrompt",{costGems}),nil,self.layerNum+1)
                    end
                end
            end
            local returnItem = GetButtonItem4("unionDrill_btnReturn.png","unionDrill_btnReturnDown.png",nil,returnHandler,nil,true)
            returnItem:setAnchorPoint(ccp(1,0.5))
            returnItem:setPosition(speedItem:getPositionX()-speedItem:getContentSize().width-3,speedItem:getPositionY())

            if (cellData.status==1 or cellData.status==2) and cellData.attacker==unionDrillVoApi:getMyIslandKey() then
                speedItem:setEnabled(true)
            end
            if status==2 or status==5 or (status==4 and cellData.attacker~=unionDrillVoApi:getMyIslandKey()) then
                returnItem:setEnabled(false)
            end

            local cellMenu = CCMenu:createWithItem(speedItem)
            cellMenu:addChild(returnItem)
            cellMenu:setPosition(0,0)
            cellMenu:setTouchPriority(-(self.layerNum-1)*20-7)
            backSprie:addChild(cellMenu)
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function unionDrillMapScene:focus(x,y)
    if self.clayer then
        self.clayer:setPosition(G_VisibleSizeWidth/2-x,75+G_VisibleSizeHeight/2-y)
        self:checkBound()
    end
end

function unionDrillMapScene:checkWarCanRefresh()
    if self.initFlag ~= true or self.endFlag == true or self:checkCanRefresh() == false then
        return false
    else
        return true
    end
end

function unionDrillMapScene:refreshTv()

    if self:checkWarCanRefresh() == false then
        do return end
    end

    if self.refreshTvFlag == true then
        do return end
    end

    self.refreshTvFlag = true

    self.troopQueue = unionDrillVoApi:getMyTroopQueueData()
    self.queueTvNum = #self.troopQueue
    if self.queueTv then
        self.cellPartTb = {}
        self.queueTv:reloadData()
    end
    if self.queueTvNum>0 and self.showQueueFlag==2 then
        self:clickQueueHideOrShow()
    elseif self.queueTvNum<=0 and self.showQueueFlag==1 then
        self:clickQueueHideOrShow()
    end
    if self.queueNumLb then
        self.queueNumLb:setString("("..self.queueTvNum.."/"..unionDrillCfg.main.queueMaxNum..")")
    end

    self.refreshTvFlag = false
end

-- 更新自己的行军队列信息
function unionDrillMapScene:refreshMyQueueInfo()
    -- local needRefresh = false
    if self.troopQueue and self.refreshTvFlag~=true then
        for k,v in pairs(self.troopQueue) do
            -- if v.t2 and (v.t2-base.serverTime)<=0 then
            --     needRefresh = true
            --     return needRefresh
            -- end
            if v.status==1 or v.status==2 or v.status==4 then
                local tmp = self.cellPartTb[tostring(v.tid)]
                if tmp then
                    if self.refreshTvFlag==true then
                        do return end
                    end
                    if tmp.bar then
                        tmp.bar:setPercentage((base.serverTime-v.t1)/(v.t2-v.t1)*100)
                    end
                    if tmp.label then
                        tmp.label:setVisible(true)
                        tmp.label:setString(GetTimeStrForFleetSlot(v.t2-base.serverTime))
                    end
                end
            else
                local tmp = self.cellPartTb[tostring(v.tid)]
                if tmp then
                    if self.refreshTvFlag==true then
                        do return end
                    end
                    if tmp.bar then
                        tmp.bar:setPercentage(100)
                    end
                    if tmp.label then
                        tmp.label:setVisible(false)
                    end
                end
            end
        end
    end
    -- return needRefresh
end

function unionDrillMapScene:tickRefreshTime()
    if self.leftTimeLb then
        local time = unionDrillVoApi:getFubenEndTime()
        if time>0 then
            self.leftTimeLb:setString(GetTimeStrForFleetSlot(time-base.serverTime))
        end
    end
    if self.killEnemyLb then
        self.killEnemyLb:setString(getlocal("unionDrill_enemyFont",{unionDrillVoApi:getFubenNpcNum()-unionDrillVoApi:getFubenAlive(),unionDrillVoApi:getFubenNpcNum()}))
    end
    if self.goldNumLb then
        self.goldNumLb:setString(FormatNumber(playerVoApi:getGold()))
    end
    if self.gemsNumLb then
        self.gemsNumLb:setString(FormatNumber(playerVoApi:getGems()))
    end
end

function unionDrillMapScene:tick()

    if self:checkWarCanRefresh() == false then
        do return end
    end

    if self.tickPause == true then
        -- 每次暂停只会持续15秒，防止请求超时，无法重置flag
        if self.tickPauseTimes > 15 then
            self.tickPauseTimes = 0
            self.tickPause = nil
        else
            self.tickPauseTimes = self.tickPauseTimes + 1
        end
        do return end
    end

    self.tickPause = true

    -- print("tick 111")

    self:tickRefreshTime()

    self:refreshActualTroopNum()

    self:checkShowPrepare()

    self:checkShowNoDefenseSp()

    if self.chatBg then
        G_setLastChat(self.chatBg,false,3,17)
    end

    self:refreshMyQueueInfo()

    local needRefreshTroopQueue = self:checkTroopQueueNeedRefresh()

    if needRefreshTroopQueue==true then
        -- print("troopQueueRefresh 111")
        -- 在此方法内重置tickPause
        self:troopQueueRefresh()
    else
        -- 在此方法内重置tickPause
        self:checkBattleEnd()
    end
end

function unionDrillMapScene:checkTroopQueueNeedRefresh()
    local queue = unionDrillVoApi:getAllTroopQueue()
    if queue then
        for k, v in pairs(queue) do
            if v.t2 and (v.t2 - base.serverTime) < 0 and unionDrillVoApi:checkTroopIsHelp(v) == false then
                -- print("troop Nend refresh",v.tid, G_getDateStr(v.t2),G_getDateStr(base.serverTime))
                return true
            end
        end
    end
    return false
end

function unionDrillMapScene:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 then
            return 0
        end
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        if self.multTouch==true then --双点触摸
            self.zoomMidPosForBackground=self.background:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
            self.zoomMidPosForLayer=ccpMidpoint(self.firstOldPos,self.secondOldPos)
            local beforeZoomDis=ccpDistance(self.firstOldPos,self.secondOldPos)
            local pIndex=0
            local curFirstPos
            local curSecondPos
            for k,v in pairs(self.touchArr) do
                if v==touch then
                    if pIndex==0 then
                        curFirstPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    else 
                        curSecondPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    end
                    do break end
                end
                pIndex=pIndex+1
            end
            local afterZoomDis
            if curFirstPos~=nil then
                afterZoomDis=ccpDistance(curFirstPos,self.secondOldPos)
                self.firstOldPos=curFirstPos
            elseif curSecondPos~=nil then
                afterZoomDis=ccpDistance(self.firstOldPos,curSecondPos)
                self.secondOldPos=curSecondPos
            end
            local subDis=0
            local sl=1
            if afterZoomDis==nil or beforeZoomDis==nil then
                afterZoomDis=0
                beforeZoomDis=0
            end
            if afterZoomDis>beforeZoomDis then --放大
                subDis=afterZoomDis-beforeZoomDis  
                sl=(subDis/200)*0.2
                self.background:setScale(math.min(self.maxScale,sl+self.background:getScale()))
            else --缩小
                subDis=afterZoomDis-beforeZoomDis  
                sl=(subDis/200)*0.2
                self.background:setScale(math.max(self.minScale,sl+self.background:getScale()))   
            end
            local newPosForBackgroundToLayer=self.background:convertToWorldSpace(self.zoomMidPosForBackground)
            local newAddPos=ccpSub(newPosForBackgroundToLayer,self.zoomMidPosForLayer)
            local newClayerPos=ccpSub(ccp(self.clayer:getPosition()),newAddPos)
            self.clayer:setPosition(newClayerPos)
            self:checkBound()
        else --单点触摸
            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
                self.isMoved=false
                do return end
            end
            self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
            local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
            self.clayer:setPosition(tmpPos)
            self:checkBound()
            self.firstOldPos=curPos
            self.isMoving=true
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        if self.touchArr[touch]~=nil then
            self.touchArr[touch]=nil
            local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.clayer:runAction(cceaseOut)
        end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function unionDrillMapScene:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
    elseif tmpPos.x<G_VisibleSizeWidth - self.mapSize.width*self.background:getScale() then
        tmpPos.x=G_VisibleSizeWidth - self.mapSize.width*self.background:getScale()
    end
    if tmpPos.y>=75 then
        tmpPos.y=75
    elseif tmpPos.y<G_VisibleSizeHeight-81-self.mapSize.height*self.background:getScale() then
        tmpPos.y=G_VisibleSizeHeight-81-self.mapSize.height*self.background:getScale()
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

function unionDrillMapScene:addOneTroopLine(troopVo,removeFlag)

    if troopVo.status~=1 and troopVo.status~=2 then
        do return end
    end

    if self.troopLineVo[troopVo.tid]==nil then

        -- print("addOneTroopLine",troopVo.tid)

        if troopVo.t2<=base.serverTime then
            do return end
        end

        self.troopLineVo[troopVo.tid] = {}

        local attackerPos = unionDrillVoApi:getIslandPos(troopVo.attacker)
        local targetPos = unionDrillVoApi:getIslandPos(troopVo.targetid)
        local tankLineSp = LineSprite:create("public/unionDrill/unionDrill_troopLine.png")
        tankLineSp:setColor(unionDrillVoApi:getTroopLineColor(troopVo))
        tankLineSp:setSpeed(0.13)
        self.background:addChild(tankLineSp,6)
        local startPoint,endPoint
        if troopVo.status==1 then
            startPoint = attackerPos
            endPoint = targetPos
        else
            startPoint = targetPos
            endPoint = attackerPos
        end
        tankLineSp:setLine(startPoint,endPoint)

        local totalTime = troopVo.t2 - troopVo.t1
        local leftTime = troopVo.t2 - base.serverTime
        -- 航行距离
        local distance = worldScene:getDistance(startPoint,endPoint)
        -- 航行速度
        local speed = distance/totalTime
        -- 已经航行时间
        local passedTime = totalTime - leftTime
        -- 已经航行的距离
        local passedDistance = speed*passedTime
        -- 起始坐标
        local xOff = ((endPoint.x-startPoint.x)/distance)*passedDistance
        local yOff = ((endPoint.y-startPoint.y)/distance)*passedDistance

        local troopIconType,iconFlipX = unionDrillVoApi:getTroopIconPic(startPoint.x,startPoint.y,endPoint.x,endPoint.y)
        -- 图标背景
        local shipIconSp
        local usemSkinId = troopVo.skin
        if usemSkinId and G_checkSwitchOpen("tradeWorldSkinSwitch") then
            local directId = tradeWarVoApi:getWorldMapDirectId(startPoint, endPoint)
            shipIconSp = tradeWarVoApi:getWorldSkinSp(usemSkinId,directId)
            shipIconSp:setAnchorPoint(ccp(0.5,0.5))
            shipIconSp:setPosition(ccp(startPoint.x+xOff,startPoint.y+yOff))
            self.background:addChild(shipIconSp,6)
        else
            shipIconSp = CCSprite:createWithSpriteFrameName("unionDrill_troopIcon"..troopIconType..".png")
            shipIconSp:setAnchorPoint(ccp(0.5,0.5))
            shipIconSp:setPosition(ccp(startPoint.x+xOff,startPoint.y+yOff))
            shipIconSp:setFlipX(iconFlipX)
            self.background:addChild(shipIconSp,6)
        end
    
        -- 存储行军路线
        self.troopLineVo[troopVo.tid].line = tankLineSp
        -- 存储行军图标
        self.troopLineVo[troopVo.tid].icon = shipIconSp

        -- 前进动画
        local moveTo = CCMoveTo:create(leftTime,endPoint)
        -- local removeFunc = CCCallFunc:create(removeSelfCallBack)
        -- local fadeOut = CCFadeOut:create(0.1)
        -- local seq = CCSequence:createWithTwoActions(moveTo,fadeOut)
        shipIconSp:runAction(moveTo)



    end
end

function unionDrillMapScene:initTroopLine()

    if self:checkWarCanRefresh() == false then
        do return end
    end

    if self.refreshLineFlag == true then
        do return end
    end

    self.refreshLineFlag = true

    if self.troopLineVo then
        for k, v in pairs(self.troopLineVo) do
            if v.line~=nil then
                v.line:removeFromParentAndCleanup(true)
                v.line = nil
            end
            if v.icon~=nil then
                v.icon:removeFromParentAndCleanup(true)
                v.icon = nil
            end
            self.troopLineVo[k] = nil
        end
    end

    self.troopLineVo = {}

    local troopQueue = unionDrillVoApi:getAllTroopQueue()
    for k,v in pairs(troopQueue) do
        self:addOneTroopLine(v)
    end

    self.refreshLineFlag = nil
end

--设置对话框里的tableView
function unionDrillMapScene:initTableView()
    self:initUI()
    self:initMap()
    self:checkShowPrepare()
    -- unionDrillVoApi:showIntroduce(self.layerNum+1)

    self.initFlag = true

    self:initTroopLine()
    self:refreshFire()
end

function unionDrillMapScene:showCompleted()
    G_hideAllCommonDialog(self)
end

function unionDrillMapScene:getOneTroopData(callBack,troopVo)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.cinfo then
                local detailKey = troopVo.tid.."_"..troopVo.status
                local troop = sData.data.cinfo.troop
                if troop then
                    -- 格式处理一下
                    if troop.troops then
                        for k,v in pairs(troop.troops) do
                            if v[1] and type(v[1])=="string" then
                                troop.troops[k][1] = tonumber(RemoveFirstChar(v[1]))
                            end
                        end
                    end
                    self.troopDetail[detailKey] = troop
                    callBack(self.troopDetail[detailKey])
                else
                    self.troopDetail[detailKey] = nil
                end
            end
        end
    end
    socketHelper:unionDrillTroopDetail(requestCallBack,unionDrillVoApi:getMyRoomId(),troopVo.tid)
end

-- 请求部队详情
function unionDrillMapScene:getTroopDetail(callBack,troopVo)
    local detailKey = troopVo.tid.."_"..troopVo.status
    if self.troopDetail[detailKey]==nil then
        self:getOneTroopData(callBack,troopVo)
    else
        callBack(self.troopDetail[detailKey])
    end
end

function unionDrillMapScene:refreshFire()

    if self:checkWarCanRefresh() == false then
        do return end
    end

    if self.refreshFireFlag == true then
        do return end
    end

    self.refreshFireFlag = true

    for k, v in pairs(self.islandFireSp) do
        v:removeFromParentAndCleanup(true)
        self.islandFireSp[k] = nil
    end

    self.islandFireSp = {}

    local memberList = unionDrillVoApi:getMemberList()
    for islandKey, v in pairs(memberList) do
        local showFireFlag = unionDrillVoApi:getIslandFireStatus(islandKey)
        if self.islandFireSp[islandKey]==nil then

            if showFireFlag>0 and self.islandSpTb[islandKey] then

                local fireSp = CCSprite:createWithSpriteFrameName("unionDrill_fire_1.png")
                fireSp:setAnchorPoint(ccp(0.5,0))
                fireSp:setPosition(self.islandSpTb[islandKey]:getContentSize().width/2+20,self.islandSpTb[islandKey]:getContentSize().height/2-20)
                fireSp:setScale(1.5)
                self.islandSpTb[islandKey]:addChild(fireSp)
                self.islandFireSp[islandKey] = fireSp

                local pzArr=CCArray:create()
                -- 随机动画第一帧
                local randIdx = math.random(1,8)
                for i=randIdx,8 do
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("unionDrill_fire_"..i..".png")
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                if randIdx>1 then
                    for i=1,randIdx-1 do
                        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("unionDrill_fire_"..i..".png")
                        if frame then
                            pzArr:addObject(frame)
                        end
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.1)
                local animate=CCAnimate:create(animation)
                local repeatEver = CCRepeatForever:create(animate)
                fireSp:runAction(repeatEver)
            end
        end
    end

    self.refreshFireFlag = nil
end

-- 刷新海岛状态
function unionDrillMapScene:reviveRefreshIsland(islandKey)
    if self.islandSpTb[islandKey] then
        local picName = unionDrillVoApi:getIslandPic(islandKey)
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.islandSpTb[islandKey]:setDisplayFrame(frame)
        if unionDrillVoApi:checkMemberDead(islandKey)==false and unionDrillVoApi:checkPartnerExit(islandKey)==false then
            if self.islandLifeBar[islandKey] then
                self.islandLifeBar[islandKey]:setVisible(true)
            end
            if self.islandLifeBar[islandKey].bgSp then
                self.islandLifeBar[islandKey].bgSp:setVisible(true)
            end
        end
        if self.islandLifeBar[islandKey].needRevive then
            if unionDrillVoApi:checkMemberDead(islandKey)==true and unionDrillVoApi:checkPartnerExit(islandKey)==false then
                self.islandLifeBar[islandKey].needRevive:setVisible(true)
            else
                self.islandLifeBar[islandKey].needRevive:setVisible(false)
            end
        end
    end
end

function unionDrillMapScene:focusMyIsland()
    local pos = unionDrillVoApi:getIslandPos(unionDrillVoApi:getMyIslandKey())
    self:focus(pos.x,pos.y)
end

function unionDrillMapScene:checkBattleEnd()
    if self.endFlag==true then
        do return end
    end
    local needGetResult = false
    if unionDrillVoApi:checkFubenIsEnd()==true then
        needGetResult = true
    else
        local userAliveNum = 0
        local npcAliveNum = 0
        local list = unionDrillVoApi:getMemberList()
        for k, v in pairs(list) do
            if v[13] and v[13] > 0 then
                if unionDrillVoApi:checkIslandIsNpc(k) == true then
                    npcAliveNum = npcAliveNum + 1
                else
                    userAliveNum = userAliveNum + 1
                end
            end
        end
        if userAliveNum <= 0 or npcAliveNum <= 0 then
            needGetResult = true
        end
    end
    if needGetResult then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.endFlag = true
                if sData.data.result then
                    unionDrillVoApi:showResultSmallDialog(20,self,sData.data.result)
                end
            end
            self.tickPause = nil
        end
        socketHelper:unionDrillTroopGetResult(requestCallBack,unionDrillVoApi:getMyRoomId())
    else
        self.tickPause = nil
    end
end

function unionDrillMapScene:refreshActualTroopNum()
    local function refreshHandler(parent,num)
        if num>0 then
            parent:setVisible(true)
        else
            parent:setVisible(false)
        end
        local numLb = tolua.cast(parent:getChildByTag(11),"CCLabelTTF")
        if numLb then
            numLb:setString(num)
            local iconWidth=36
            local iconHeight=36
            if numLb:getContentSize().width+10>iconWidth then
                iconWidth=numLb:getContentSize().width+10
            end
            parent:setContentSize(CCSizeMake(iconWidth,iconHeight))
        end
    end
    local num = unionDrillVoApi:getAllTroopQueue(true,true)
    if self.actualTroopNum~=num then
        self.actualTroopNum = num
        refreshHandler(self.actualNewNumBg,num or 0)
    end
    num = emailVoApi:getHasUnread(2)
    if self.reportUnReadNum~=num then
        self.reportUnReadNum = num
        refreshHandler(self.reportUnReadNumBg,num or 0)
    end
    num = SizeOfTable(unionDrillVoApi:getNeedRepairFleets())
    if self.needRepairFleetsNum~=num then
        self.needRepairFleetsNum = num
        refreshHandler(self.needRepairFleetsNumBg,num or 0)
    end
end

function unionDrillMapScene:checkShowPrepare()
    local isShow = false
    if base.serverTime<(unionDrillVoApi:getFubenStartTime()+unionDrillCfg.main.prepareTime) then
        isShow = true
    end
    local myPos = unionDrillVoApi:getIslandPos(unionDrillVoApi:getMyIslandKey())
    if isShow==true then
        if self.prepareBg==nil then
            self.prepareMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_start_tips"),30)
            end)
            self.prepareMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            self.prepareMask:setPosition(getCenterPoint(self.bgLayer))
            self.prepareMask:setTouchPriority(-(self.layerNum-1)*20-4)
            self.bgLayer:addChild(self.prepareMask,2)
            self.prepareMask:setOpacity(0)

            self.prepareBg = G_addSp(self.bgLayer, ccp(0, 100), "unionDrill_timeBkg.png", {anchorCcp=ccp(0, 0), childNum=1})
            local bkgW = G_getW(self.prepareBg)
            local bkgH = G_getH(self.prepareBg)
            G_addWrapLb(self.prepareBg, ccp(20, bkgH-50), getlocal("unionDrill_prepareTimePrompt"), 20, G_SW-40, {anchorCcp=ccp(0, 0.5),lbType="center", fColor=G_ColorEquipBlue})

            local time = GetTimeStrForFleetSlot(unionDrillVoApi:getFubenStartTime()+unionDrillCfg.main.prepareTime-base.serverTime)
            local timeLb = G_addLb(self.prepareBg, ccp(bkgW*0.5, bkgH-100), time, 20, {anchorCcp=ccp(0.5, 0.5), tag=1091})

            
            if self.clayer then
                E_scaleTo(self.clayer, self.minScale, 0.5)
                E_moveTo(self.clayer, ccp(G_SW*0.5-unionDrillVoApi:getMapMidX()*self.minScale, 36), 0.5)
            end

            self:showMoveEff()
        else
            local timeLb = tolua.cast(self.prepareBg:getChildByTag(1091),"CCLabelTTF")
            if timeLb then
                local time = GetTimeStrForFleetSlot(unionDrillVoApi:getFubenStartTime()+unionDrillCfg.main.prepareTime-base.serverTime)
                timeLb:setString(time)
            end
        end
    else
        if self.prepareBg~=nil then
            self.clayer:setScale(1)
            local pos = ccp(G_SW*0.5-myPos.x,G_SH*0.5-myPos.y)
            local pos2 = self:checkBound(pos)
            self.clayer:setScale(self.minScale)
            E_scaleTo(self.clayer, 1, 0.5)
            E_moveTo(self.clayer, ccp(pos2.x, pos2.y), 0.5)
            self.prepareBg:removeFromParentAndCleanup(true)
            self.prepareBg = nil
        end
        if self.prepareMask~=nil then
            self.prepareMask:removeFromParentAndCleanup(true)
            self.prepareMask = nil
        end
    end
end

function unionDrillMapScene:showNpcBoomAction(islandKey)

    if self.boomActionFlag and self.boomActionFlag[islandKey] == true then
        do return end
    end

    if self.boomActionFlag == nil then
        self.boomActionFlag = {}
    end

    self.boomActionFlag[islandKey] = true

    if self.islandSpTb[islandKey] and self.islandSpTb[islandKey].boomBg then
        self.islandSpTb[islandKey].boomBg:removeFromParentAndCleanup(true)
        self.islandSpTb[islandKey].boomBg = nil
    end

    if self.islandSpTb[islandKey] then

        local boomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
        boomBg:setContentSize(self.islandSpTb[islandKey]:getContentSize())
        boomBg:setPosition(getCenterPoint(self.islandSpTb[islandKey]))
        boomBg:setOpacity(0)
        self.islandSpTb[islandKey]:addChild(boomBg,2)
        self.islandSpTb[islandKey].boomBg = boomBg

        local centerPosX = boomBg:getContentSize().width/2
        local centerPosY = boomBg:getContentSize().height/2

        for k=1,5 do
            local bombSp = CCSprite:createWithSpriteFrameName("story_bomb_1.png")
            bombSp:setOpacity(0)
            bombSp:setAnchorPoint(ccp(0.5,0.5))
            local posX = centerPosX+(k-3)*20*(k%2)-3
            local posY = centerPosY+30*(k%2)-10
            bombSp:setPosition(posX,posY)
            boomBg:addChild(bombSp,6)
            local pzArr = CCArray:create()
            for k=1,16 do
                local nameStr="story_bomb_"..k..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            local function removeSelfFunc()
                if boomBg then
                    boomBg:removeFromParentAndCleanup(true)
                    self.islandSpTb[islandKey].boomBg = nil
                end
            end
            local delayTime = CCDelayTime:create(0.15*(k-1))
            local fadeIn = CCFadeIn:create(0.1)
            local fadeOut = CCFadeOut:create(0.1)
            local callBack = CCCallFunc:create(removeSelfFunc)
            local function PlayEffectFunc()
                -- 播放爆炸音效
                PlayEffect(audioCfg.story_bomb)
            end
            local effectCallBack = CCCallFunc:create(PlayEffectFunc)
            local acArr = CCArray:create()
            acArr:addObject(delayTime)
            acArr:addObject(fadeIn)
            acArr:addObject(effectCallBack)
            acArr:addObject(animate)
            acArr:addObject(fadeOut)
            acArr:addObject(callBack)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            bombSp:runAction(repeatForever)
        end
    end

    self.boomActionFlag[islandKey] = false
end

function unionDrillMapScene:checkShowNoDefenseSp()
    if self.noDefenseSp then
        self.noDefenseSp:setVisible(unionDrillVoApi:checkShowNoDefense())
    end
end

function unionDrillMapScene:showTroopResultCell(resultFlag,islandKey,islandName)

    if resultFlag~=1 then
        resultFlag = 2
    end

    -- 将之前的cell往上移动
    for k,v in pairs(self.resultCellTb) do
        local move = CCMoveBy:create(0.2,ccp(0,80))
        v:runAction(move)
    end

    local cellBg = CCSprite:createWithSpriteFrameName("unionDrill_resultCell"..resultFlag..".png")
    cellBg:setAnchorPoint(ccp(0,0))
    cellBg:setPosition(G_VisibleSizeWidth,150)
    self.bgLayer:addChild(cellBg,self.uiLayerNum)
    table.insert(self.resultCellTb,cellBg)

    local iconSp = CCSprite:createWithSpriteFrameName("unionDrill_resultIcon"..resultFlag..".png")
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(20,cellBg:getContentSize().height/2)
    cellBg:addChild(iconSp)

    local resultStr = getlocal("report_optimize_fight_win")
    local resultColor = G_subTitleColor
    if resultFlag~=1 then
        resultStr = getlocal("report_optimize_fight_defeated")
        resultColor = G_PropertyColor23
    end
    local resultLb = GetTTFLabelWrap(resultStr,G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-40-iconSp:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    resultLb:setAnchorPoint(ccp(0,1))
    resultLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,cellBg:getContentSize().height-6)
    resultLb:setColor(resultColor)
    cellBg:addChild(resultLb)

    local descLb = GetTTFLabelWrap(getlocal("unionDrill_troopResultDesc",{unionDrillVoApi:getNpcName(islandKey,islandName)}),G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-40-iconSp:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(resultLb:getPositionX(),10)
    cellBg:addChild(descLb)

    local function removeSelf()
        for k,v in pairs(self.resultCellTb) do
            if v==cellBg then
                self.resultCellTb[k]:removeFromParentAndCleanup(true)
                self.resultCellTb[k] = nil
            end
        end
    end
    local move1 = CCMoveBy:create(0.3,ccp(-cellBg:getContentSize().width,0))
    local delayT = CCDelayTime:create(3)
    local move2 = CCMoveBy:create(0.3,ccp(cellBg:getContentSize().width,0))
    local endFunc = CCCallFunc:create(removeSelf)
    local acArray = CCArray:create()
    acArray:addObject(move1)
    acArray:addObject(delayT)
    acArray:addObject(move2)
    acArray:addObject(endFunc)
    local seq = CCSequence:create(acArray)
    cellBg:runAction(seq)
end

function unionDrillMapScene:refreshAllIsland()
    if self:checkWarCanRefresh() == false then
        do return end
    end
    if self.islandSpTb then
        for k, v in pairs(self.islandSpTb) do
            self:reviveRefreshIsland(k)
            self:refreshIslandStatus(k)
        end
    end
    self:refreshFire()
end

function unionDrillMapScene:troopQueueRefresh()
    local function requestCallBack()
        if self:checkWarCanRefresh() == false then
            do return end
        end
        self:refreshTv()
        self:refreshAllIsland()
        self:initTroopLine()
        self.tickPause = nil
        -- print("self.tickPause == ",self.tickPause)
    end
    unionDrillVoApi:requestTroopQueueRefresh(requestCallBack)
end

function unionDrillMapScene:checkMineIsDead()
    if self.mineIsDeadFlag == true then
        do return end
    end
    if unionDrillVoApi:getMyIslandKey() and unionDrillVoApi:checkMemberDead(unionDrillVoApi:getMyIslandKey())==true then
        self.mineIsDeadFlag = true
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("unionDrill_revivePrompt3"),nil,self.layerNum+5,nil,function()end)
        do return end
    end
end

function unionDrillMapScene:dispose()

    self.initFlag = nil
    self.endFlag = true

    eventDispatcher:removeEventListener("unionDrill.map.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_displayAllCommonDialog()

    spriteController:removePlist("public/unionDrill/unionDrillMapImage1.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillMapImage1.pvr.ccz")

    spriteController:removePlist("public/serverWarLocal/serverWarLocalCity.plist")
    spriteController:removeTexture("public/serverWarLocal/serverWarLocalCity.png")

    spriteController:removeTexture("public/unionDrill/unionDrill_mapBg.jpg")

    unionDrillVoApi:setRoomOrMapFlag(false)
end




