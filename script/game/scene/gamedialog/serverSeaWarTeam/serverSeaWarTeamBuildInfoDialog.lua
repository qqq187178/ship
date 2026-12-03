
-- 海域争霸 建筑信息 显示驻守玩家的部队
serverSeaWarTeamBuildInfoDialog=newSmallDialog:new()

function serverSeaWarTeamBuildInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.currentShow = 0
    nc.troopType = G_troopType_serverSeaWarTeam_other

    return nc
end

function serverSeaWarTeamBuildInfoDialog:disposeOther()
    AITroopsFleetVoApi:clearAITroops()
    if G_editLayer and G_editLayer[self.troopType] and G_editLayer[self.troopType].dispose then
        G_editLayer[self.troopType]:dispose()
    end
end

function serverSeaWarTeamBuildInfoDialog:initOtherParams(params)
    if params then
        if params.sswtBuildInfo then
            self.tType = params.sswtBuildInfo.tType
            self.buildKey = params.sswtBuildInfo.buildKey
        end
    end
end

function serverSeaWarTeamBuildInfoDialog:init(params)

    -- 初始化参数
    self:initParams(params)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("seaWar_mapBuildBg.png",CCRect(0, 100, 568, 10),function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 2)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight - 75))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 75))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    self:refreshContent()

    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end

    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.dialogWidth - 35,self.dialogHeight - 37)
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(- (self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),params.noTouch and function()end or close)
    touchDialogBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()
end

-- 初始化内容，继承之后重写这个方法就行
function serverSeaWarTeamBuildInfoDialog:initContent()

    local buildCfg = serverSeaWarTeamVoApi:getBuildCfg(self.buildKey)

    local buildSp = serverSeaWarTeamVoApi:getBuildSp(self.buildKey)
    buildSp:setPosition(80,self.conH+60)
    self.contentBg:addChild(buildSp,5)
    if buildCfg.bType == 3 then
        buildSp:setScale(0.5)
    elseif buildCfg.bType == 1 then
        buildSp:setScale(0.47)
    elseif buildCfg.bType == 2 then
        buildSp:setScale(0.8)
    end

    local buildData = serverSeaWarTeamVoApi:getBuildData(self.buildKey)
    local buildStatus = serverSeaWarTeamVoApi:getBuildStatus(self.buildKey)
    local nameTmpLb = GetTTFLabel(serverSeaWarTeamVoApi:getBuildName(self.buildKey),G_getLS(24,20))
    local nameLengthMax = G_getLS(180, 200)
    local buildNameLb
    local nameStartPosX = G_getLS(190, 170)
    if nameTmpLb:getContentSize().width > nameLengthMax then
        buildNameLb = G_addWrapLb(self.contentBg, ccp(nameStartPosX,self.conH+50), serverSeaWarTeamVoApi:getBuildName(self.buildKey), G_getLS(24,20), nameLengthMax, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
    else
        buildNameLb = G_addLb(self.contentBg, ccp(nameStartPosX,self.conH+50), serverSeaWarTeamVoApi:getBuildName(self.buildKey), G_getLS(24,20), {anchorCcp=ccp(0,0.5)})
    end
     
    local buildStatusLb = G_addWrapLb(self.contentBg, ccp(buildNameLb:getPositionX()+buildNameLb:getContentSize().width+5,buildNameLb:getPositionY()), getlocal("ac_zjdz_lab5",{serverSeaWarTeamVoApi:getBuildStatusStr(self.buildKey)}), G_getLS(24,20), 140, {fColor=G_ColorRed,anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
    local buildTypeSp = G_addSp(self.contentBg, ccp(nameStartPosX, self.conH+15), "seaWar_mapBuildType"..buildCfg.bType..".png", {scale=0.6,anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.contentBg, ccp(G_getPx(buildTypeSp)+G_getW(buildTypeSp)*buildTypeSp:getScale()+10,G_getPy(buildTypeSp)), serverSeaWarTeamVoApi:getBuildTypeStr(buildCfg.bType), G_getLS(22,18), 200, {fColor=G_newGoldColor, anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})

    local startPosX, startPosY = 20, self.conH - 20
    local headHeight = 80
    local userNameStr, userLvStr, userFightStr = "", getlocal("serverSeaWarTeam_nullDefender"), ""

    if buildData[2] > 0 then
        local params = {}
        params.headWidth = headHeight
        params.posX = startPosX
        params.posY = startPosY
        params.parent = self.contentBg
        params.pic = buildData[6]
        params.border = buildData[7] or ""
        params.add = buildData[8] or ""
        G_addPhotoCommon(params)

        userNameStr = buildData[3]
        if buildData[9] > 0 then
            userLvStr = G_LV()..buildData[9]
        end
        if buildData[10] ~= "" then
            userFightStr = getlocal("platWar_power",{FormatNumber(tonumber(buildData[10]))})
        end
    else
        local headNullSp = G_addSp(self.contentBg, ccp(startPosX, startPosY), "seaWar_mapHeadNull.png", {anchorCcp=ccp(0,1), childNum=1})
        headNullSp:setScale(headHeight/headNullSp:getContentSize().height)
    end

    local userNameLb = G_addWrapLb(self.contentBg, ccp(startPosX*2+headHeight,startPosY), userNameStr, G_getLS(20,16), 200, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
    local userLvLb = G_addWrapLb(self.contentBg, ccp(startPosX*2+headHeight,startPosY-headHeight/2), userLvStr, G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
    local userFightLv = G_addWrapLb(self.contentBg, ccp(startPosX*2+headHeight,startPosY-headHeight), userFightStr, G_getLS(20,16), 200, {anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})

    local troopData = buildData[11]
    serverSeaWarTeamVoApi:setDisplayTroopData(troopData)

    local troopBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    troopBg:setContentSize(CCSize(G_VisibleSizeWidth,600))
    troopBg:setAnchorPoint(ccp(0.5, 0))
    troopBg:setPosition(self.conW / 2, 80)
    troopBg:setOpacity(0)
    self.contentBg:addChild(troopBg)
    troopBg:setScale(0.86)

    local bkgSp=G_addSp_noPlist(troopBg, "public/newUI_troops/troops_bkg.jpg", ccp(0,G_getH(troopBg)), {anchorCcp=ccp(0,1), childNum=0})
    bkgSp:setOpacity(180)
    bkgSp:setScaleY(600/1051)

    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,troopBg,self.layerNum,switchTab,nil,nil,true,troopBg:getContentSize().height-5,{})

    local function buffHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- buildData[12] = { 进攻方buff（摧毁之后生效）, 防守方buff} 
        serverSeaWarTeamVoApi:showBuildBuffSD(self.layerNum+1,buildData[12])
    end
    local buffItem = GetButtonItem6("seaWar_mapBuffBtn2.png",buffHandler)
    buffItem:setPosition(self.conW-65,userLvLb:getPositionY())

    local function setHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function operateCallBack()
            self:refreshAll()
        end
        serverSeaWarTeamVoApi:showSelectDefenderSD(self.layerNum+1,self.buildKey,operateCallBack)
    end
    local setItem = GetButtonItem6("newUI_btn4.png",setHandler,getlocal("serverSeaWarTeam_setDefender"),G_getLS(20,16))
    setItem:setPosition(self.conW/4,40)

    local function cancelHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if buildData[2] == 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_nullDefender"),28)
            do return end
        end
        local function confirm()
            local function requestCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                self:refreshAll()
            end
            serverSeaWarTeamVoApi:requestSetDefender(requestCallBack,self.buildKey,buildData[2],0)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_selectPrompt1"),nil,self.layerNum+1)
    end
    local cancelItem = GetButtonItem6("newUI_btn5.png",cancelHandler,getlocal("serverSeaWarTeam_cancelDefender"),G_getLS(20,16))
    cancelItem:setPosition(self.conW*3/4,setItem:getPositionY())

    local function attackHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack()
        end
        local isOk = serverSeaWarTeamVoApi:requestAttack(requestCallBack,self.buildKey)
        if isOk == true then
            self:close()
        end
    end
    local attackItem = GetButtonItem6("newUI_btn5.png",attackHandler,getlocal("tankAtk"),G_getLS(20,16))
    attackItem:setPosition(self.conW/2,setItem:getPositionY())

    local function setTroopHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showSetTroopDialog(self.layerNum)
        self:close()
    end
    local setTroopItem = GetButtonItem6("newUI_btn5.png",setTroopHandler,getlocal("serverSeaWarTeam_cancelDefenderTroop"),G_getLS(20,16))
    setTroopItem:setPosition(self.conW/2,setItem:getPositionY())

    local btnMenu = CCMenu:create()

    if self.tType == 1 then -- 己方 
        if serverSeaWarTeamVoApi:checkIsPrepare() then -- 准备期
            if allianceVoApi:checkIsAllianceManager() then -- 正副军团长 
                btnMenu:addChild(setItem)
                btnMenu:addChild(cancelItem)
            end
            if G_checkIsSameNumber(buildData[2],playerVoApi:getUid()) then
                btnMenu:addChild(setTroopItem)
                setItem:setPositionX(self.conW/4-30)
                cancelItem:setPositionX(self.conW*3/4+30)
            end
        end
    else
        local targetStatus = serverSeaWarTeamVoApi:getBuildStatus(self.buildKey)
        if serverSeaWarTeamVoApi:checkIsBattle() and (targetStatus == 1 or targetStatus == 2) then -- 战斗期 据点解锁
            btnMenu:addChild(attackItem)
        end
    end

    if serverSeaWarTeamVoApi:checkShowBuffBtnForBuildInfo(buildData[12]) then
        btnMenu:addChild(buffItem)
    end

    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu)
end

function serverSeaWarTeamBuildInfoDialog:refreshAll()
    base:setWait()
    self:refreshContent()
    base:cancleWait()
end

-- 建筑内的部队信息是否展示
function serverSeaWarTeamBuildInfoDialog:checkBuildShowTroop()
    if self.tType == 1 then
        return true
    elseif serverSeaWarTeamVoApi:getBuildStatus(self.buildKey) > 0 then
        return true
    end
    return false
end
