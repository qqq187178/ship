serverSeaWarTeamMapDialog=commonDialog:new()

function serverSeaWarTeamMapDialog:new(initData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mapSize = CCSizeMake(2000,2048)
    nc.uiLayerNum = 10
    nc.troopDetail = {}
    nc.lastRequestTime = 0
    nc.endFlag = false
    nc.touchArr = {}
    nc.maxScale = 2
    nc.minScale = 0.6 -- 初始化默认缩放到最小
    nc.resultCellTb = {}
    nc.tickPauseTimes = 0
    nc.initData = initData
    nc.skillFlag = nil -- 进入选择目标状态 保存使用技能的skillkey

    nc.headLayerNum = 10 -- 玩家头像的层级

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage4")

    return nc
end

function serverSeaWarTeamMapDialog:getRealRoad()
    local t, r = serverSeaWarTeamVoApi:getTypeByRoad(self.initData.road)
    return r
end

function serverSeaWarTeamMapDialog:getMapPicType()
    if self:getRealRoad() < 4 then
        return 2
    else
        return 3
    end
end

function serverSeaWarTeamMapDialog:getPicType()
    return serverSeaWarTeamVoApi:getTypeByRoad(self.initData.road)
end

-- 初始化地图
function serverSeaWarTeamMapDialog:initMap()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    G_aj("public/serverSeaWarTeam/sswt_map"..self:getMapPicType()..".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    if self.closeBtn and tolua.cast(self.closeBtn,"CCMenu") ~= nil then
        deviceHelper:luaPrint("self.closeBtn:removeFromParentAndCleanup")
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end
    self.titleLabel:setVisible(false)

    self.clayer=CCLayer:create()
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.clayer:setAnchorPoint(ccp(0,0))
    self.clayer:setPosition(-130, 60)
    self.bgLayer:addChild(self.clayer,1)

    self.background=LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(20,20,10,10),function()end)
    self.background:setContentSize(self.mapSize)
    self.background:setAnchorPoint(ccp(0,0))
    self.background:setPosition(ccp(0,0))
    self.background:setOpacity(0)
    self.background:setScale(self.minScale)
    self.clayer:addChild(self.background)

    local mapTexture=spriteController:getTexture("public/serverSeaWarTeam/sswt_map"..self:getMapPicType()..".jpg")
    local mapBg=CCSprite:createWithTexture(mapTexture)
    mapBg:setAnchorPoint(ccp(0,0))
    mapBg:setPosition(0,0)
    self.background:addChild(mapBg,1)

    self.mapSize = CCSizeMake(self.background:getContentSize().width,self.background:getContentSize().height)

    self:initBuild()

    local function refreshListener(event,data)
        if self:checkWarCanRefresh() == false then
            do return end
        end
        if data then
            if data.flag==1 and self:checkNeedRefreshBuild(data.buildList) then -- 刷新地图建筑
                self:refreshBuild(data.buildList) -- data.buildKey为空，就刷新所有建筑
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("sswt.map.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("sswt.map.refresh",refreshListener)
    end

    base:addNeedRefresh(self)
end

function serverSeaWarTeamMapDialog:initUI()

    self.uiBg = G_addScale9Sp(self.bgLayer, ccp(0,0), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=10, opacity=0} )  

    local topBkg=G_addScale9Sp(self.uiBg, ccp(0,G_SH), "seaWar_mapTopBg.png", CCRect(0, 0, 280, 110), CCSizeMake(G_SW, 110), {layerNum=self.layerNum, touchNum=10, anchorCcp=ccp(0,1), childNum=11,} )
    local function quitFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addSp(topBkg, ccp(G_SW-10, G_getH(topBkg)/2), "seaWar_quitBtn.png", {anchorCcp=ccp(1,0.5), childNum=101, layerNum=self.layerNum, touchNum = 11, callFun=quitFun})

    local cfg=serverSeaWarTeamVoApi:getCfg()
    local len=cfg.fightDays+1
    local curNum=0.5
    local maxNum=len

    local barPosX, barPosY = 20+253, G_getH(topBkg)-50
    AddProgramTimer(topBkg,ccp(barPosX, barPosY),211,222,"","seaWar_proBkg1.png","seaWar_pro1.png",233)
    self.proSp = tolua.cast(topBkg:getChildByTag(211),"CCProgressTimer")
    self.proSp:setPercentage(serverSeaWarTeamVoApi:getTimeSchedule()*100)

    local total = serverSeaWarTeamVoApi:getTimeScheduleTotal()
    local posXTb = G_getIconSequencePosx(2,101,barPosX,total)
    for i=1,total,1 do
        local str = ""
        if i==1 then
            str = getlocal("serverSeaWarTeam_main_timeLb1")
        elseif i == total then
            str = getlocal("serverSeaWarTeam_main_timeLb2")
        else
            str = getlocal("serverSeaWarTeam_main_timeLb4",{i-1})
        end

        local pic = "seaWar_main_arrow2.png"
        if serverSeaWarTeamVoApi:checkShow() and (serverSeaWarTeamVoApi:getTimeSchedule()*total) >= (i-1) then
            pic = "seaWar_main_arrow1.png"
        end
        
        G_addSp(topBkg, ccp(posXTb[i],barPosY+5), pic, {anchorCcp=ccp(0.5,0), childNum=10})
        G_addWrapLb(topBkg, ccp(posXTb[i],barPosY+25), str, G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0), childNum=3, lbType="center", lbTypeV="bottom"})
    end

    self.leftTimeLb = G_addLb(topBkg, ccp(20, G_getPy(self.proSp)-35), serverSeaWarTeamVoApi:getStatusStr(), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local bottomBg = G_addSp(self.uiBg, ccp(0,0), "seaWar_main_btnBkg.png", {layerNum=self.layerNum, touchNum=10, anchorCcp=ccp(0,0), childNum=1})
    -- 战报
    local function reprotFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self:checkCanTouch() ~= 0 then
            do return end
        end
        if serverSeaWarTeamVoApi:checkShow() == false then
            do return end
        end
        serverSeaWarTeamVoApi:showReportPanel(self.layerNum+1)
    end
    -- 设置部队
    local function setTroopsFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self:checkCanTouch() ~= 0 then
            do return end
        end
        if serverSeaWarTeamVoApi:checkShow() == false then
            do return end
        end
        serverSeaWarTeamVoApi:showSetTroopDialog(self.layerNum+1)
    end
    --  自动设置
    local function rewardFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self:checkCanTouch() ~= 0 then
            do return end
        end
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_autoDefenderPrompt"),28)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    base:setNetWait()
                    self:refreshBuild()
                    base:cancleNetWait()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                end
            end
            socketHelper:serverSeaWarMapAuto(requestCallBack,self:getRealRoad())
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_autoSetPrompt"),nil,self.layerNum+1)
    end
    -- 技能
    local function shopFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self:checkCanTouch() ~= 0 then
            do return end
        end
        local function useSkillCallBack(skillKey)
            self:showSkillSelectTarget(skillKey)
        end
        serverSeaWarTeamVoApi:showSkillPanel(self.layerNum+1,useSkillCallBack,self.initData.road)
    end

    local function showBuff( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showSelfAllBuffSD(self.layerNum+1)
    end
    local setTroopsBtn=G_addSp(bottomBg, ccp(G_SW*0.2, 15), "seaWar_main_troops.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=11, callFun=setTroopsFun, childNum=11})
    local reportBtn=G_addSp(bottomBg, ccp(G_SW*0.4, 15), "seaWar_main_report.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=11, callFun=reprotFun, childNum=11})
    local shopBtn=G_addSp(bottomBg, ccp(G_SW*0.6, 15), "seaWar_mapFuncSkill.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=11, callFun=shopFun, childNum=11})
    if serverSeaWarTeamVoApi:checkIsPrepare() == true then
        local rewardBtn=G_addSp(bottomBg, ccp(G_SW*0.8, 15), "seaWar_mapFuncAuto.png", {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=11, callFun=rewardFun, childNum=11})
    else
        setTroopsBtn:setPositionX(G_SW*0.25)
        reportBtn:setPositionX(G_SW*0.5)
        shopBtn:setPositionX(G_SW*0.75)
    end
    local buffBtn=G_addSp(bottomBg, ccp(20, G_SH-120), "seaWar_mapBuffBtn.png", {anchorCcp=ccp(0, 1), layerNum=self.layerNum, touchNum=11, callFun=showBuff, childNum=11})
    self.buffBtnNum = serverSeaWarTeamVoApi:getSelfBuffNum()
    self.buffBtnNameLb = G_addWrapLb(buffBtn, ccp(161,G_getH(buffBtn)/2), getlocal("serverSeaWarTeam_buffBtn",{self.buffBtnNum}), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
end

function serverSeaWarTeamMapDialog:initBuild()

    self.buildBatchNode = CCSpriteBatchNode:create("public/serverSeaWarTeam/serverSeaWarTeamImage4.pvr.ccz")
    self.background:addChild(self.buildBatchNode,1)

    self.buildSpTb = {}

    local buildCfg = serverSeaWarTeamVoApi:getCfg("buildingList")
    local lineCfg = serverSeaWarTeamVoApi:getCfg("lineList")
    local roadCfg = serverSeaWarTeamVoApi:getCfg("overviewMap")[self:getRealRoad()]
    for k, v in pairs(roadCfg.buildings) do
        local cfg = buildCfg[v]
        local function clickBuild()
            if self.isMoved == true then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            print("clickBuild,",k,v)
            if self.skillFlag ~= nil then
                self:selectSkillTargetHandler(v)
                do return end
            end
            serverSeaWarTeamVoApi:showBuildInfoSD(self.layerNum+1,self:getPicType(),v)
        end
        local buildSp = serverSeaWarTeamVoApi:getBuildSp(v,clickBuild)
        buildSp:setPosition(cfg.pos[1],cfg.pos[2])
        buildSp:setTouchPriority(-(self.layerNum-1)*20-3)
        self.buildBatchNode:addChild(buildSp,5)

        local buildStatus = serverSeaWarTeamVoApi:getBuildStatus(v)

        local headBgPosY = G_getH(buildSp)+25
        if cfg.bType == 3 then
            headBgPosY = headBgPosY - 30
        end
        local headBgSp = CCSprite:createWithSpriteFrameName("seaWar_mapHeadBg"..serverSeaWarTeamVoApi:getMapHeadBgType(v)..".png")
        headBgSp:setAnchorPoint(ccp(0.5,0.5))
        headBgSp:setPosition(G_getW(buildSp)/2,headBgPosY)
        buildSp:addChild(headBgSp,1)
        buildSp.headBgSp = headBgSp

        G_addSp(headBgSp, getCenterPoint(headBgSp), "seaWar_mapHeadNull.png", {scale=0.5,anchorCcp=ccp(0.5,0.5)})

        local headBgArrowSp = CCSprite:createWithSpriteFrameName("seaWar_mapHeadArrow.png")
        headBgArrowSp:setAnchorPoint(ccp(0.5,1))
        headBgArrowSp:setPosition(G_getW(headBgSp)/2,0)
        headBgSp:addChild(headBgArrowSp,1)

        local nameBgPosY = -10
        if cfg.bType == 1 then
            nameBgPosY = 50
        end
        if v == "b17" then
            nameBgPosY = 10
        end

        local nameBgSp = CCSprite:createWithSpriteFrameName("seaWar_mapNameBg"..self:getPicType()..".png")
        nameBgSp:setAnchorPoint(ccp(0.5,0.5))
        nameBgSp:setPosition(G_getW(buildSp)/2,nameBgPosY)
        buildSp:addChild(nameBgSp,1)

        local worldPos = self:getBackgroundPos(buildSp,nameBgSp)
        local nameLb = G_addWrapLb(self.background, ccp(worldPos.x+G_getW(nameBgSp)/2-157/2,worldPos.y+G_getH(nameBgSp)/4), "", G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
        local numLb = G_addWrapLb(self.background, ccp(G_getPx(nameLb),worldPos.y-G_getH(nameBgSp)/4), "", G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
        buildSp.nameLb = nameLb
        buildSp.numLb = numLb

        local flagId = 2
        if buildStatus == 2 or buildStatus == 0 then
            flagId = 1
        end
        local flagSp = CCSprite:createWithSpriteFrameName("seaWar_mapBuildFlag"..flagId..".png")
        flagSp:setPosition(25,24)
        nameBgSp:addChild(flagSp,1)
        buildSp.flagSp = flagSp

        local buildNameBgSp = CCSprite:createWithSpriteFrameName("seaWar_mapNameBuildBg"..self:getPicType()..".png")
        buildNameBgSp:setAnchorPoint(ccp(0.5,0.5))
        buildNameBgSp:setPosition(G_getPx(nameBgSp)+12,G_getPy(nameBgSp)-G_getH(nameBgSp)/2+2-G_getH(buildNameBgSp)/2)
        buildSp:addChild(buildNameBgSp,1)

        G_addSp(buildNameBgSp, ccp(16, 27), "seaWar_mapBuildType"..cfg.bType..".png", {scale=0.5,anchorCcp=ccp(0.5,0.5)})
        worldPos = self:getBackgroundPos(buildSp,buildNameBgSp)
        G_addWrapLb(self.background, ccp(worldPos.x+G_getW(buildNameBgSp)/2-134/2,worldPos.y), serverSeaWarTeamVoApi:getBuildName(v), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})

        if cfg.lines then
            buildSp.lines = {}
            for kk, vv in pairs(cfg.lines) do
                local cfg2 = lineCfg[vv]
                local lineSp = CCSprite:createWithSpriteFrameName("seaWar_mapLine_"..vv..".png")
                lineSp:setPosition(cfg2[1],cfg2[2])
                lineSp:setVisible(serverSeaWarTeamVoApi:getLineShow(v))
                self.buildBatchNode:addChild(lineSp,3)
                buildSp.lines[vv] = lineSp
            end
        end

        self.buildSpTb[v] = buildSp
    end

    self:refreshBuild()
end

function serverSeaWarTeamMapDialog:refreshBuildShow(buildKey)
    if self:checkCanRefresh() == false then
        do return end
    end
    local buildSp = self.buildSpTb[buildKey]
    if buildSp then

        local buildData = serverSeaWarTeamVoApi:getBuildData(buildKey)

        if buildData == nil then
            do return end
        end

        local function addFire()
            if self:checkCanRefresh() == false then
                do return end
            end
            local fireNode = CCSprite:createWithSpriteFrameName("seaWar_mapLock.png")
            fireNode:setPosition(getCenterPoint(buildSp))
            fireNode:setOpacity(0)
            buildSp:addChild(fireNode)
            buildSp.fireNode = fireNode

            if serverSeaWarTeamVoApi:getBuildType(buildKey) == 3 then -- 城门
                G_addOneEff(fireNode, ccp(G_getW(fireNode)*0.9, G_getH(fireNode)*1.2), 10, "seaWar_mapFire", {delay = 0.07, rotation=-30, scale = 1, })
            else
                G_addOneEff(fireNode, ccp(G_getW(fireNode)*0.85, G_getH(fireNode)*0.4), 10, "seaWar_mapFire", {delay = 0.07, scale = 0.5, })
                G_addOneEff(fireNode, ccp(-G_getW(fireNode)*0.2, G_getH(fireNode)*0.8), 10, "seaWar_mapFire", {delay = 0.07, scale = 0.3, })
                G_addOneEff(fireNode, ccp(G_getW(fireNode)*2.1, G_getH(fireNode)*0.7), 10, "seaWar_mapFire", {delay = 0.07, rotation=-60, scale = 0.3, })
            end
        end

        local buildStatus = serverSeaWarTeamVoApi:getBuildStatus(buildKey)

        -- 已经摧毁
        if buildStatus == 4 then
            buildSp:setColor(G_ColorGray)
            if buildSp.fireNode ~= nil and tolua.cast(buildSp, "LuaCCSprite") ~= nil and tolua.cast(buildSp.fireNode, "CCSprite") ~= nil then
                deviceHelper:luaPrint("buildSp.fireNode:removeFromParentAndCleanup")
                buildSp.fireNode:removeFromParentAndCleanup(true)

                -- 刚从燃烧变成摧毁，则需要解锁路线亮光
                if buildSp.lines then
                    for k,v in pairs(buildSp.lines) do
                        if tolua.cast(v, "CCSprite") ~= nil then
                            v:setVisible(serverSeaWarTeamVoApi:getLineShow(buildKey))
                        end
                    end
                end
            end
            buildSp.fireNode = nil
        elseif buildStatus == 3 and buildSp.fireNode == nil then -- 着火
            addFire()
        end

        local function addPhoto()
            if self:checkCanRefresh() == false then
                do return end
            end
            if tolua.cast(self.background, "LuaCCScale9Sprite") == nil then
                do return end
            end
            local worldPos = self:getBackgroundPos(buildSp,buildSp.headBgSp)
            local params = {}
            params.headWidth = buildSp.headBgSp:getContentSize().height-8

            local photoContainer = G_addSp(self.background, worldPos, "unionDrill_picBg.png", {anchorCcp=ccp(0.5,0.5), childNum=self.headLayerNum, noTouch=true, opacity=0})
            photoContainer:setScale(params.headWidth/G_getW(photoContainer))
            -- G_addScale9Sp(self.background, worldPos, "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(params.headWidth, params.headWidth), {anchorCcp=ccp(0.5,0.5), childNum=self.headLayerNum, opacity=0} )  

            params.posX = 0
            params.posY = photoContainer:getContentSize().height
            params.parent = photoContainer
            params.headWidth = photoContainer:getContentSize().height
            params.pic = buildData[6]
            params.border = buildData[7]
            params.add = buildData[8]
            local photoBg,photoSp,photoBoxSp,addSp = G_addPhotoCommon(params)
            buildSp.uid = buildData[2]
            buildSp.photoContainer = photoContainer
            if buildStatus == 4 then
                if photoBg then
                    photoBg:setColor(G_ColorGray)
                end
                if photoSp then
                    photoSp:setColor(G_ColorGray)
                end
                if photoBoxSp then
                    photoBoxSp:setColor(G_ColorGray)
                end
                if addSp then
                    addSp:setColor(G_ColorGray)
                end
            end
        end

        -- 判断是否已经有头像了
        if buildSp.photoContainer ~= nil then
            if buildData[2] == 0 then -- 没人了，移除头像
                if buildSp.photoContainer ~= nil and tolua.cast(buildSp, "LuaCCSprite") ~= nil and tolua.cast(buildSp.photoContainer, "CCSprite") ~= nil then
                    deviceHelper:luaPrint("buildSp.photoContainer 222 removeFromParentAndCleanup")
                    buildSp.photoContainer:removeFromParentAndCleanup(true)
                end
                buildSp.photoContainer = nil
            elseif buildSp.uid ~= buildData[2] then -- 换人了，移除头像再添加
                if buildSp.photoContainer ~= nil and tolua.cast(buildSp, "LuaCCSprite") ~= nil and tolua.cast(buildSp.photoContainer, "CCSprite") ~= nil then
                    deviceHelper:luaPrint("buildSp.photoContainer 111 removeFromParentAndCleanup")
                    buildSp.photoContainer:removeFromParentAndCleanup(true)
                end
                buildSp.photoContainer = nil
                addPhoto()
            end
        else
            if buildData[2] ~= 0 then -- 没头像，但是有人了，添加头像
                addPhoto()
            end
        end

        if buildSp.nameLb then
            if serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 2 or serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 0 then
                buildSp.nameLb:setString(getlocal("serverSeaWarTeam_mapBuildStatus2"))
            elseif serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 3 then
                buildSp.nameLb:setString(getlocal("serverSeaWarTeam_mapBuildStatus3"))
            elseif serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 4 then
                buildSp.nameLb:setString(getlocal("serverSeaWarTeam_mapBuildStatus4"))
            elseif serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 1 then
                buildSp.nameLb:setString(buildData[3])
            end
        end

        if buildSp.numLb then
            if buildStatus == 2 then
                buildSp.numLb:setString(getlocal("ac_redbagback_lb3",buildData[4]))
            elseif buildStatus == 1 then
                buildSp.numLb:setString(buildData[4][1])
            elseif buildStatus == 3 then
                local leftTime = buildData[4][1] - base.serverTime
                if leftTime > 0 then
                    buildSp.numLb:setString(GetTimeStrForFleetSlot(leftTime))
                end
            elseif buildStatus == 4 then
                buildSp.numLb:setString("")
            end
        end

        if buildSp.flagSp then
            local flagId = 2
            if buildStatus == 2 or buildStatus == 0 then
                flagId = 1
            end
            if tolua.cast(buildSp.flagSp,"CCSprite") ~= nil then
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_mapBuildFlag"..flagId..".png")
                buildSp.flagSp:setDisplayFrame(frame)
            end
        end
    end
end

-- 每秒刷新燃烧中的倒计时
function serverSeaWarTeamMapDialog:refreshBuildFire()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.buildSpTb then
        for buildKey,v in pairs(self.buildSpTb) do
            -- 燃烧中
            if serverSeaWarTeamVoApi:getBuildStatus(buildKey) == 3 then
                local buildData = serverSeaWarTeamVoApi:getBuildData(buildKey)
                if buildData == nil or buildData[4] == nil or tonumber(buildData[4][1]) == nil then
                    do return end
                end
                local time = tonumber(buildData[4][1])
                if time then
                    local leftTime = time - base.serverTime
                    if leftTime > 0 then
                        v.numLb:setString(GetTimeStrForFleetSlot(leftTime))
                    else
                        serverSeaWarTeamVoApi:fireEndToDestroy(buildKey)
                        local needRefresh = serverSeaWarTeamVoApi:getTargetUnlockBuilds(buildKey)
                        table.insert(needRefresh, buildKey)
                        self:refreshBuild(needRefresh)
                        do return end
                    end
                end
            end
        end
    end
end

function serverSeaWarTeamMapDialog:refreshBuild(buildKeyList)
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.refreshFlag == true then
        do return end
    end
    self.refreshFlag = true
    if buildKeyList then
        for k,v in pairs(buildKeyList) do
            self:refreshBuildShow(v)
        end
    else
        for k,v in pairs(self.buildSpTb) do
            self:refreshBuildShow(k)
        end
    end
    self.refreshFlag = nil
end

function serverSeaWarTeamMapDialog:getBackgroundPos(parent,target)
    -- local worldPos = parent:convertToWorldSpace(ccp(target:getPositionX(),target:getPositionY()))
    -- local x, y = worldPos.x, self.mapSize.height/2 + worldPos.y + (parent:getContentSize().height-target:getContentSize().height)/2
    local x,y = parent:getPositionX(),parent:getPositionY()
    x = x - parent:getContentSize().width/2
    y = y - parent:getContentSize().height/2
    x = x + target:getPositionX()
    y = y + target:getPositionY()
    return ccp(x, y)
end

function serverSeaWarTeamMapDialog:checkWarCanRefresh()
    if self.initFlag ~= true or self.endFlag == true or self:checkCanRefresh() == false then
        return false
    else
        return true
    end
end

function serverSeaWarTeamMapDialog:topRefresh()
    if self.proSp then
        self.proSp:setPercentage(serverSeaWarTeamVoApi:getTimeSchedule()*100)
    end

    if self.leftTimeLb then
        self.leftTimeLb:setString(serverSeaWarTeamVoApi:getStatusStr())
    end
end

function serverSeaWarTeamMapDialog:tick()

    if self:checkWarCanRefresh() == false then
        do return end
    end

    self:topRefresh()

    self:refreshBuffBtn()

    -- 燃烧中需要走倒计时
    self:refreshBuildFire()

    -- if self.tickPause == true then
    --     -- 每次暂停只会持续15秒，防止请求超时，无法重置flag
    --     if self.tickPauseTimes > 15 then
    --         self.tickPauseTimes = 0
    --         self.tickPause = nil
    --     else
    --         self.tickPauseTimes = self.tickPauseTimes + 1
    --     end
    --     do return end
    -- end

    -- self.tickPause = true


end

function serverSeaWarTeamMapDialog:touchEvent(fn,x,y,touch)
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

function serverSeaWarTeamMapDialog:checkBound(pos)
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
    if tmpPos.y>=61 then
        tmpPos.y=61
    elseif tmpPos.y<G_VisibleSizeHeight-110-self.mapSize.height*self.background:getScale() then
        tmpPos.y=G_VisibleSizeHeight-110-self.mapSize.height*self.background:getScale()
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

--设置对话框里的tableView
function serverSeaWarTeamMapDialog:initTableView()
    self:initUI()
    self:initMap()
    self.initFlag = true
end

function serverSeaWarTeamMapDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function serverSeaWarTeamMapDialog:checkCanTouch()
    if self.skillFlag ~= nil then 
        return 1 -- 正在为技能选择目标
    end
    return 0
end

-- 使用技能，进入选择目标建筑状态
function serverSeaWarTeamMapDialog:showSkillSelectTarget(skillKey)
    G_ap("boatImage/newUI2/newUI_build")

    self.skillFlag = skillKey

    if self.cancelSkillBg == nil then
        self.cancelSkillBg = G_addScale9Sp(self.bgLayer, ccp(0, -182), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 182), {childNum=30, touchNum=5, layerNum=self.layerNum+1, anchorCcp=ccp(0,0)} )
        local function cancelHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:cancelSkillSelect()
        end
        G_addBtn(self.cancelSkillBg, self.layerNum+1, ccp(G_getW(self.cancelSkillBg)/2, G_getH(self.cancelSkillBg)-30), getlocal("serverSeaWarTeam_skillCancelUse"), "newUI_btn5.png","newUI_btn5.png", cancelHandler, {touchNum=6,anchorCcp=ccp(0.5,1)})
    else
        self.cancelSkillBg:setVisible(true)
    end

    local moveTo1 = CCMoveTo:create(0.4,ccp(0,-80))
    self.cancelSkillBg:runAction(moveTo1)

    self:showSkillArrow()
end

function serverSeaWarTeamMapDialog:cancelSkillSelect()
    if self:checkCanRefresh() == false then
        do return end
    end
    self.cancelSkillBg:stopAllActions()
    local moveTo2 = CCMoveTo:create(0.3,ccp(0,-182))
    local function moveEndHandler()
        self.cancelSkillBg:setVisible(false)
        self.skillFlag = nil
    end
    local callFunc=CCCallFunc:create(moveEndHandler)
    local seq = G_getActionSequence({moveTo2, callFunc})
    if self:checkCanRefresh() and self.cancelSkillBg then
        self.cancelSkillBg:runAction(seq)
    end
    self:hidSkillArrow()
end

function serverSeaWarTeamMapDialog:selectSkillTargetHandler(buildKey)
    if serverSeaWarTeamVoApi:checkCanBeSkilled(buildKey) == false then
        do return end
    end
    local function confirm()
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:cancelSkillSelect()
        end
        serverSeaWarTeamVoApi:requestSkill(requestCallBack, self.skillFlag, 2, buildKey, self.initData.road)
    end
    local skillKey = "s"..self.skillFlag
    local skillCfg = serverSeaWarTeamVoApi:getSkillCfg(skillKey)
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_skillPrompt",{serverSeaWarTeamVoApi:getBuildName(buildKey), serverSeaWarTeamVoApi:getSkillNameStr(skillKey), skillCfg.needEnergy}),nil,self.layerNum+1)
end

function serverSeaWarTeamMapDialog:showSkillArrow()
    if self:checkCanRefresh() == false then
        do return end
    end

    local function addSkillArrow(parent)
        local sp = G_addSp(parent, ccp(G_getW(parent)/2, G_getH(parent)), "seaWar_mapSkillArrow.png", {anchorCcp=ccp(0.5,0.5), childNum=20, noTouch=true})
        sp:setRotation(90)
        local move1 = CCMoveTo:create(0.2, ccp(G_getPx(sp),G_getPy(sp)-12))
        local move2 = CCMoveTo:create(0.2, ccp(G_getPx(sp),G_getPy(sp)))
        local seq = G_getActionSequence({move1,move2})
        sp:runAction(CCRepeatForever:create(seq))
        return sp
    end

    if self.buildSpTb then
        for k, v in pairs(self.buildSpTb) do
            if serverSeaWarTeamVoApi:checkCanBeSkilled(k) == true then
                if v.skillArrow == nil then
                    local arrowSp = addSkillArrow(v)
                    v.skillArrow = arrowSp
                else
                    v.skillArrow:setVisible(true)
                end
            end
        end
    end
end

function serverSeaWarTeamMapDialog:hidSkillArrow()
    if self:checkCanRefresh() == false then
        do return end
    end

    if self.buildSpTb then
        for k, v in pairs(self.buildSpTb) do
            if v.skillArrow then
                v.skillArrow:setVisible(false)
            end
        end
    end
end

-- 判断刷新的建筑是否在当前地图中
function serverSeaWarTeamMapDialog:checkNeedRefreshBuild(buildList)
    local need = false
    if buildList then
        for k,v in pairs(buildList) do
            local cfg = serverSeaWarTeamVoApi:getBuildCfg(v)
            if cfg.route == self:getRealRoad() then
                need = true
            end
        end
    end
    return need
end

function serverSeaWarTeamMapDialog:refreshBuffBtn()
    if self.buffBtnNum ~= serverSeaWarTeamVoApi:getSelfBuffNum() then
        self.buffBtnNum = serverSeaWarTeamVoApi:getSelfBuffNum()
        self.buffBtnNameLb:setString(getlocal("serverSeaWarTeam_buffBtn",{self.buffBtnNum}))
    end
end

function serverSeaWarTeamMapDialog:close(hasAnim)
    if self:checkCanTouch() ~= 0 then
        do return end
    end
    self:close2(hasAnim)
end

function serverSeaWarTeamMapDialog:dispose()

    self.initFlag = nil
    self.endFlag = nil

    eventDispatcher:removeEventListener("sswt.map.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)
    G_displayAllCommonDialog()

    if self.buildSpTb then
        for k,v in pairs(self.buildSpTb) do
            v.headBgSp = nil
            v.nameLb = nil
            v.numLb = nil
            v.flagSp = nil
            v.lines = nil
            v.fireNode = nil
            v.uid = nil
            v.photoContainer = nil
            v:removeFromParentAndCleanup(true)
        end
        self.buildSpTb = nil
    end

    if self.buildBatchNode then
        deviceHelper:luaPrint("self.buildBatchNode:removeFromParentAndCleanup")
        self.buildBatchNode:removeFromParentAndCleanup(true)
        self.buildBatchNode = nil
    end

    if self.background then
        deviceHelper:luaPrint("self.background:removeFromParentAndCleanup")
        self.background:removeFromParentAndCleanup(true)
        self.background = nil
    end
    
    if self.bgLayer then
        deviceHelper:luaPrint("self.bgLayer:removeFromParentAndCleanup")
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end


    G_rj("public/serverSeaWarTeam/sswt_map"..self:getMapPicType()..".jpg")
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage4")
    G_rp("boatImage/newUI2/newUI_build")

    self = nil
end




