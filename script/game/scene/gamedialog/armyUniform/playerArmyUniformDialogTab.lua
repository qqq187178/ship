-- 军装主界面 playerDialog第4页
playerArmyUniformDialogTab = {}

function playerArmyUniformDialogTab:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    spriteController:addPlist("public/armyUniform/armyUniformImage.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    return nc
end

function playerArmyUniformDialogTab:dispose()
    
    eventDispatcher:removeEventListener("armyUniform.plan.refresh", self.refreshListener)

    if self.comboBoxBtn and self.comboBoxBtn.dispose then
        self.comboBoxBtn:dispose()
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/armyUniform/armyUniformImage.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    
    spriteController:removeTexture("public/armyUniform/armyUniform_indexBg.jpg")
end

function playerArmyUniformDialogTab:init(layerNum)
    
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/armyUniform/armyUniform_indexBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 140)
    local jpgScale = (G_VisibleSizeHeight - 150) / jpgBgSp:getContentSize().height
    if jpgScale > 1 then
        jpgBgSp:setScale(jpgScale)
    end
    self.bgLayer:addChild(jpgBgSp)
    
    local sPosY = G_VisibleSizeHeight - 215
    local yDiff = G_is5x(190, 135)
    
    self.equipBgPos = {
        {80, sPosY - yDiff * 1}, -- 帽子
        {80, sPosY - yDiff * 2}, -- 衣服
        {80, sPosY - yDiff * 3}, -- 鞋子
        {G_VisibleSizeWidth - 80, sPosY - yDiff * 1}, -- 对讲机
        {G_VisibleSizeWidth - 80, sPosY - yDiff * 2}, -- 匕首
        {G_VisibleSizeWidth - 80, sPosY - yDiff * 3}, -- 手枪
        {G_VisibleSizeWidth / 2, sPosY - yDiff * 3 - G_is5x(170, 135)}, -- 步枪
        {80, sPosY}, -- 饰品
    }
    
    local clickLb = GetTTFLabelWrap(getlocal("armyUniform_imageClick"), 24, CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    clickLb:setAnchorPoint(ccp(0.5, 0))
    clickLb:setPosition(G_VisibleSizeWidth / 2, self.equipBgPos[7][2] + 70)
    self.bgLayer:addChild(clickLb, 2)
    
    local function showInfoHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {}
        for k = 1, 16 do
            table.insert(strTb, getlocal("armyUniform_infoDesc"..k))
        end
        if armyUniformTechVoApi:checkSwitchOpen() == true then
            table.insert(strTb, getlocal("armyUniform_infoDesc17", {getlocal("alienArms_shipColor"..armyUniformTechVoApi:getConfig("qualityNeed"))}))
        end
        if armyUniformVoApi:checkUpOpen() == true then
            table.insert(strTb, getlocal("armyUniform_infoDesc18", {getlocal("alienArms_shipColor"..armyUniformTechVoApi:getConfig("qualityNeed"))}))
        end
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("ladder_help_subtitle_1_2"), strTb, nil, 23)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
    infoItem:setPosition(self.equipBgPos[4][1], self.equipBgPos[8][2])
    
    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(btnMenu, 5)
    
    local function initCallBack()
        self:initImageContent()
        self:initPlanContent()
    end
    armyUniformVoApi:requestInit(initCallBack, true)
    
    local function refreshListener(event, data)
        if self.bgLayer ~= nil then
            if data then
                if data.rType == 1 then
                    self:initImageContent()
                end
            else
                self:initPlanContent()
            end
        end
    end
    self.refreshListener = refreshListener
    eventDispatcher:addEventListener("armyUniform.plan.refresh", refreshListener)
    
    return self.bgLayer
end

function playerArmyUniformDialogTab:initImageContent()

    if self.curImageId and G_checkIsSameString(armyUniformVoApi:getImageId(), self.curImageId) == true then
        do return end
    end

    self.curImageId = armyUniformVoApi:getImageId()

    if self.imageLayer then
        self.imageLayer:removeFromParentAndCleanup(true)
        self.imageLayer = nil
    end
    
    local function clickHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function closeCallFunc()
            self:initImageContent()
        end
        G_showPlayerPhotoDialog(self.layerNum, closeCallFunc)
    end
    
    self.imageLayer = LuaCCSprite:createWithSpriteFrameName("armyUniform_image_" .. self.curImageId .. ".png", clickHandler)
    if self.curImageId == "i15" then
        self.imageLayer:setScale(0.8)
    end
    self.imageLayer:setAnchorPoint(ccp(0.5, 1))
    self.imageLayer:setPosition(G_VisibleSizeWidth / 2, self.equipBgPos[8][2] - G_is5x(70, 40))
    self.imageLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(self.imageLayer, 1)
    
end

function playerArmyUniformDialogTab:initPlanContent()

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
    end
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 2)
    
    self:refreshUniformMedalShow()
    
    local nameList, unlockList = armyUniformVoApi:getPlanNameUnlockList()
    local function selectHandler(selectIdx)
        if armyUniformVoApi:checkPlanUnlock(selectIdx) == 99 then -- 解锁方案
            local gemCostNum = armyUniformVoApi:getConfig("unlockSuitCost")[selectIdx]
            local function confirm()
                local function requestCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                        self:initPlanContent()
                        playerVoApi:setGems(playerVoApi:getGems() - gemCostNum)
                    end
                end
                socketHelper:armyUniformUnlockPlan(requestCallBack, selectIdx)
            end
            if gemCostNum > playerVoApi:getGems() then
                GemsNotEnoughDialog(nil, nil, gemCostNum - playerVoApi:getGems(), self.layerNum + 2, gemCostNum)
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("armyUniform_buyPrompt", {gemCostNum, selectIdx}), nil, self.layerNum + 1)
            end
        else
            local function requestCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    self:initPlanContent()
                end
            end
            socketHelper:armyUniformSelectPlan(requestCallBack, selectIdx)
        end
    end
    local selectPlanId = armyUniformVoApi:getPlanId()
    local listParams = {showProNum = 2, pos = {G_VisibleSizeWidth / 2 - 160, self.equipBgPos[8][2] - 19}, parent = self.contentBg}
    listParams.picName = {"comboBox_blackBg.png", "comboBox_flag.png", "comboBox_flag.png"}
    self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, selectPlanId == 0 and 1 or selectPlanId, unlockList, 320, nil, nil, 1, listParams)
    
    local function clickPowerHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        armyUniformVoApi:showUniformAttributeSD(self.layerNum + 1, self)
    end
    local planPowerBg = LuaCCSprite:createWithSpriteFrameName("aum_powerBg.png", clickPowerHandler)
    planPowerBg:setAnchorPoint(ccp(0.5, 0))
    planPowerBg:setPosition(G_VisibleSizeWidth / 2, self.equipBgPos[8][2] - 19 + 45)
    planPowerBg:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(planPowerBg, 2)
    
    local planPowerLb = GetTTFLabelWrap(getlocal("tactical_total_strong", {armyUniformVoApi:getPlanPower(selectPlanId)}), G_getLS(24, 20), CCSizeMake(planPowerBg:getContentSize().width - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-Bold")
    planPowerLb:setPosition(getCenterPoint(planPowerBg))
    planPowerBg:addChild(planPowerLb)
    
    local planPowerLookSp = CCSprite:createWithSpriteFrameName("aum_powerBtn1.png")
    planPowerLookSp:setAnchorPoint(ccp(0.5, 0.5))
    planPowerLookSp:setPosition(planPowerBg:getContentSize().width, planPowerLb:getPositionY())
    planPowerBg:addChild(planPowerLookSp)
    
    local function selectUniformHandler(p1, p2, tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function selectCallBack()
            self:initPlanContent()
        end
        armyUniformVoApi:showUniformSelectSD(self.layerNum + 1, self, {partId = tag, callBack = selectCallBack, showType = 2})
    end
    
    for k = 1, armyUniformVoApi:getConfig("equipNums") do
        
        local bgPic = "aum_posBg" .. (k < 7 and 1 or 2) .. ".png"
        
        local equipBgSp = LuaCCSprite:createWithSpriteFrameName(bgPic, selectUniformHandler)
        equipBgSp:setAnchorPoint(ccp(0.5, 0.5))
        equipBgSp:setPosition(self.equipBgPos[k][1], self.equipBgPos[k][2])
        equipBgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        equipBgSp:setTag(k)
        self.contentBg:addChild(equipBgSp)
        
        local id = armyUniformVoApi:getUniformKeyByPlanAndIndex(selectPlanId, k)
        local vo = armyUniformVoApi:getUniformVo(id)
        if vo then
            local iconSp, iconBgTmp = armyUniformVoApi:getIconSp(vo, {layerNum = self.layerNum + 1, lv = vo.lv, bg = 1, parent = self, showType = 3})
            iconSp:setPosition(getCenterPoint(equipBgSp))
            equipBgSp:addChild(iconSp, 1)
            
            iconBgTmp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            equipBgSp:setTouchPriority(1)
        else
            local iconSp = CCSprite:createWithSpriteFrameName("aum_posIcon_"..k..".png")
            iconSp:setPosition(getCenterPoint(equipBgSp))
            equipBgSp:addChild(iconSp, 1)
        end
    end
    
    local techOpenFlag = armyUniformTechVoApi:checkSwitchOpen()
    local bagBtnPic, bagBtnPicDown = "acWeChatPublic_btn.png", "acWeChatPublic_btnDown.png"
    local bagBtnX = G_SW/2
    if techOpenFlag == true then
        bagBtnPic, bagBtnPicDown = "newUI_btn4.png", "newUI_btn4.png"
        bagBtnX = G_SW/2 - 150
    end

    local btnPosY = self.equipBgPos[7][2] - 85
    local function showBagHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        armyUniformVoApi:showBagDialog(self.layerNum + 1, 1)
    end
    local bagItem = GetButtonItem(bagBtnPic, bagBtnPicDown, bagBtnPicDown, showBagHandler, nil, getlocal("armyUniform_bag"), G_getLS(23, 16))
    bagItem:setAnchorPoint(ccp(0.5, 1))
    bagItem:setPosition(bagBtnX, btnPosY)
    
    local btnMenu = CCMenu:createWithItem(bagItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(ccp(0, 0))
    self.contentBg:addChild(btnMenu)

    -- 军装制作技术入口
    if techOpenFlag == true then
        local function showProduct()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            if armyUniformTechVoApi:checkOpen(true) then
                local function callFunc()

                end
                armyUniformTechVoApi:showMainDialog(self.layerNum+1, callFunc)
            end 
        end
        local productItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",showProduct,1,getlocal("auProduct_lb_btnEnter"),24,11)
        productItem:setAnchorPoint(ccp(0.5, 1))
        productItem:setPosition(G_SW/2 + 150 ,btnPosY)
        btnMenu:addChild(productItem)

        -- 正在研究的状态的提示 todo
        self.studyingLb = G_addLb(productItem, ccp(G_getW(productItem)/2, G_getH(productItem)+5), "", G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=2})
    end
end

function playerArmyUniformDialogTab:tick()
    if self.studyingLb and tolua.cast(self.studyingLb, "CCLabelTTF") and armyUniformTechVoApi:checkSwitchOpen() == true then
        -- 军装制造技术的研究队列
        local timeLeft = armyUniformTechVoApi:getStudyLeftTime()
        if timeLeft and timeLeft > 0 then
            self.studyingLb:setString(getlocal("auProduct_lb_studying"))
        else
            self.studyingLb:setString("")
        end 
    end
end

function playerArmyUniformDialogTab:refreshUniformMedalShow()

    if self.medalEff then
        self.medalEff:stopAllActions()
        self.medalEff:removeFromParentAndCleanup(true)
        self.medalEff=nil
    end
    
    if self.medalBgSp then
        self.medalBgSp:removeFromParentAndCleanup(true)
        self.medalBgSp = nil
    end
    
    -- 点击选择徽章
    local function clickMedalHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function callBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyuniform_tips"),30)
            self:refreshUniformMedalShow()
        end
        -- local function callback()
            require "luascript/script/game/scene/gamedialog/playerDialog/playerAchievementSelectDialog"
            local dialog=playerAchievementSelectDialog:new(callBack)
            local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("achievement_lb4"),true,self.layerNum+1)
            sceneGame:addChild(layer,self.layerNum+1)
        -- end
        -- achievementVoApi:getAvtsData(callback,true)
    end
    
    -- 徽章底框
    self.medalBgSp = LuaCCSprite:createWithSpriteFrameName("aum_posBg3.png", clickMedalHandler)
    self.medalBgSp:setAnchorPoint(ccp(0.5, 0.5))
    self.medalBgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.medalBgSp:setPosition(self.equipBgPos[8][1], self.equipBgPos[8][2])
    self.bgLayer:addChild(self.medalBgSp, 2)
    
    -- 此处获取军装徽章，如果没有则显示默认底图
    local auId=achievementVoApi:getCJData().au
    if auId and tonumber(auId)~=-1 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local pic=achievementSelectVoApi:getIcon(auId)
        

        local medalSp = CCSprite:createWithSpriteFrameName(pic)
        medalSp:setPosition(getCenterPoint(self.medalBgSp))
        self.medalBgSp:addChild(medalSp)
        medalSp:setScale(0.8)

        self.medalEff=achievementSelectVoApi:addEffSp(medalSp, auId)
    else
        -- 徽章默认底图
        local medalSp = CCSprite:createWithSpriteFrameName("aum_posIcon_8.png")
        medalSp:setPosition(getCenterPoint(self.medalBgSp))
        self.medalBgSp:addChild(medalSp)
    end
    
end

