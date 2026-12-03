platChatDialog = commonDialog:new()

function platChatDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.editMsgBox = nil
    self.messageBox = nil
    self.editBoxText = nil
    self.changeBtn = nil
    self.messageLabel = nil
    self.message = nil
    self.editReciverBox = nil
    self.reciverBox = nil
    self.reciverText = nil
    self.reciverLabel = nil
    self.reciver = nil
    self.reciverUid = nil
    self.toLabel = nil
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    
    self.chatTab1 = nil
    self.chatTab2 = nil
    
    self.langBtnTab = {}
    self.touchSp = nil
    self.isShowList = false
    self.languageLb = nil
    self.isAddFlick = false
    
    self.redSpTb = {}
    
    self.btnLayerNum = 10
    self.tvH = 0
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")
    require "luascript/script/game/scene/gamedialog/platWarDialog/platChatDialogTab1"
    require "luascript/script/game/scene/gamedialog/platWarDialog/platChatDialogTab2"
    require "luascript/script/game/scene/gamedialog/chatDialog/chatLookSmallDialog"
    
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimizeImage.plist")
    
    if G_curPlatName() == "9002002" then
        CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime", "true")
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime", "2")
        CCUserDefault:sharedUserDefault():flush()
    end
    return nc
end

function platChatDialog:getTabBtnPic(tabNum, idx)
    return "chat_tab"..idx.."2.png", "chat_tab"..idx..".png"
end

--设置或修改每个Tab页签
function platChatDialog:resetTab()
    local index = 0
    local btnY = 50
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(220, btnY)
        elseif index == 1 then
            tabBtnItem:setPosition(420, btnY)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
        local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
        lb:setFontSize(G_getLS(22, 18))
        lb:setPosition(ccp(G_getPx(lb), 20))
        
        local redSp = G_addSp(tabBtnItem, ccp(20, 20), "IconTip.png", {anchorCcp = ccp(0.5, 0.5)})
        redSp:setVisible(false)
        self.redSpTb[k] = redSp
    end
    self:tabClick(0)
end

function platChatDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 0) then
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 100))
        elseif (self.selectedTabIndex == 1) then
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        end
    end
end

function platChatDialog:showLanguageList()
    if self.langBtnTab == nil then
        self.langBtnTab = {}
    end
    if self.languageTab == nil then
        self.languageTab = {}
    end
    if SizeOfTable(self.languageTab) == 0 then
        local platLanCfg = platCfg.platCfgLanType[G_curPlatName()]
        if SizeOfTable(platLanCfg) > 1 then
            for k, v in pairs(platLanCfg) do
                table.insert(self.languageTab, k)
            end
        end
    end
    local function selectLanguage(tag, object)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if self then
            local language
            if self.languageTab[tag] then
                language = self.languageTab[tag]
            else
                language = "all"
            end
            chatVoApi:setSelectedLanguage(language)
            self:hideLanguageList()
            
            if self.languageLb then
                local languageStr = ""
                if language == "all" then
                    languageStr = getlocal("chat_all_language")
                elseif platCfg.platCfgLanDesc[language] then
                    languageStr = platCfg.platCfgLanDesc[language]
                end
                self.languageLb:setString(languageStr)
            end
            
            if self and self.chatTab1 then
                self.chatTab1:refresh()
            end
        end
    end
    local iScale = 1
    -- local platLanCfg=platCfg.platCfgLanType[G_curPlatName()]
    if SizeOfTable(self.langBtnTab) == 0 then
        -- if SizeOfTable(platLanCfg)>1 then
        local index = 1
        for k, v in pairs(self.languageTab) do
            local language = platCfg.platCfgLanDesc[v]
            
            local selectBtnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", selectLanguage, k, language, 25)
            selectBtnItem:setScale(iScale)
            local selectBtnmenu = CCMenu:createWithItem(selectBtnItem)
            selectBtnmenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            selectBtnmenu:setPosition(selectBtnItem:getContentSize().width / 2 * iScale, selectBtnItem:getContentSize().height / 2 * iScale + 15 + (selectBtnItem:getContentSize().height / 2 * iScale) * index)
            self.bgLayer:addChild(selectBtnmenu, 4)
            
            table.insert(self.langBtnTab, selectBtnItem)
            index = index + 1
        end
        
        local language = getlocal("chat_all_language")
        local selectBtnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", selectLanguage, index, language, 25)
        selectBtnItem:setScale(iScale)
        local selectBtnmenu = CCMenu:createWithItem(selectBtnItem)
        selectBtnmenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        selectBtnmenu:setPosition(selectBtnItem:getContentSize().width / 2 * iScale, selectBtnItem:getContentSize().height / 2 * iScale + 15 + (selectBtnItem:getContentSize().height / 2 * iScale) * index)
        self.bgLayer:addChild(selectBtnmenu, 4)
        table.insert(self.langBtnTab, selectBtnItem)
        index = index + 1
        -- end
    end
    for k, v in pairs(self.langBtnTab) do
        v:setVisible(true)
        v:setPosition(0, (v:getContentSize().height / 2 * iScale) * k)
        self.isShowList = true
    end
    
end
function platChatDialog:hideLanguageList()
    if self.langBtnTab == nil then
        self.langBtnTab = {}
    end
    for k, v in pairs(self.langBtnTab) do
        if v then
            v:setVisible(false)
            v:setPosition(ccp(0, 9999))
            self.isShowList = false
        end
    end
end

function platChatDialog:getTvH(type)
    local msgNum = chatVoApi:getChatNum(type)
    self.tvH = 0
    for i = 1, msgNum do
        local chatVo = chatVoApi:getChatVo(i, type)
        if chatVo then
            local addH = 0
            if self:isShowTopBkg() then
                addH=60
            end
            local msgData = chatVo.msgData
            local height = msgData.height
            if chatVo.contentType == 3 then
                self.tvH = self.tvH + height + 10 + 10 + 45 + addH
            else
                self.tvH = self.tvH + height + 10 + 32 + 45 + addH
            end
        end
    end
    return self.tvH
end

--设置对话框里的tableView
function platChatDialog:initTableView()
    local btnY = 100
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function touchLuaSpr()
        if self and self.bgLayer then
            self:hideLanguageList()
        end
    end
    self.touchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    self.touchSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.touchSp:setIsSallow(false)
    local rect = CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight)
    self.touchSp:setContentSize(rect)
    self.touchSp:setOpacity(180)
    self.touchSp:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.touchSp)
    self.touchSp:setVisible(False)
    
    local function moreFun()
        print("moreFun....")
        
        local type = 1
        if self:getChatTabType() == 1 then
            type = 2
        end
        local tvH = self:getTvH(type)
        local tv = nil
        if self.selectedTabIndex == 0 and self.chatTab1 and self.chatTab1.tv then
            tv = self.chatTab1.tv
        elseif self.selectedTabIndex == 1 and self.chatTab2 and self.chatTab2.tv then
            tv = self.chatTab2.tv
        end
        
        if tv and tvH > G_SH - 248 then
            local recordPoint = tv:getRecordPoint()
            recordPoint.y = math.min(tv:getViewSize().height - tvH, 0)
            tv:recoverToRecordPoint(recordPoint)
        end
        
        local cType = self:getChatTabType() + 1
        local selectedLanguage = nil
        if cType == 1 then
            selectedLanguage = chatVoApi:getSelectedLanguage()
        end
        
        local selfUid = playerVoApi:getUid()
        local selfName = playerVoApi:getPlayerName()
        local language = G_getCurChoseLanguage()
        local content = {}
        content.from = chatVoApi:getFromShowNum(cType, selectedLanguage)
        content.to = content.from + 10
        content.moreType = "list"
        if cType == 3 then
            local aid = playerVoApi:getPlayerAid() + 1
            socketHelper:sendChatMsg(aid, selfUid, selfName, 0, "", content, false, false)
        else
            socketHelper:sendChatMsg(cType, selfUid, selfName, 0, "", content, false, false)
        end
    end
    self.topBkg = G_addScale9Sp(self.bgLayer, ccp(0, G_SH - 80), "chat_bkg6.png", CCRect(30, 30, 1, 1), CCSizeMake(G_SW, 60), {anchorCcp = ccp(0, 1), childNum = 88, callFun = moreFun, layerNum = self.layerNum + 1})
    G_addWrapLb(self.topBkg, ccp(18, G_getH(self.topBkg) * 0.5), getlocal("chatNew_lb4"), G_getLS(22, 18), G_getW(self.topBkg) - 36, {anchorCcp = ccp(0, 0.5), lbType = "center", fColor = G_ColorYellow})
    
    G_addScale9Sp(self.bgLayer, ccp(0, 0), "chat_bkg3.png", CCRect(45, 45, 1, 1), CCSizeMake(G_SW, 100), {anchorCcp = ccp(0, 0)})
    
    local function showBlackList()
        local function showBlackListDialog()
            local vrd = blacklistDialog:new()
            local vd = vrd:init(self.layerNum + 1)
        end
        require "luascript/script/game/gamemodel/friends/friendMailVoApi"
        friendMailVoApi:showFriendListDialog(showBlackListDialog)
    end
    local menuItemDesc = GetButtonItem("chatNoBtn.png", "chatNoBtn_Down.png", "chatNoBtn_Down.png", showBlackList, nil, nil, 0)
    local chatNoBtnPosY = 0
    menuItemDesc:setAnchorPoint(ccp(0, 1))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(0, self.bgLayer:getContentSize().height + chatNoBtnPosY))
    self.bgLayer:addChild(menuDesc, 1)
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    
    base.commonDialogOpened_WeakTb["platChatDialog"] = self
    G_AllianceDialogTb["platChatDialog"] = self
    
    local function tthandler()
    end
    local function sendHandler()
        PlayEffect(audioCfg.mouseClick)
        
        --检测是否被禁言
        if chatVoApi:canChat(self.layerNum) == false then
            do return end
        end
        
        local playerLv = playerVoApi:getPlayerLevel()
        local timeInterval = playerCfg.chatLimitCfg[playerLv] or 0
        local diffTime = 0
        if base.lastSendTime then
            diffTime = base.serverTime - base.lastSendTime
        end
        
        if diffTime > 0 and diffTime < timeInterval then
            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("time_limit_prompt",{timeInterval-diffTime}),30)
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("time_limit_prompt", {timeInterval - diffTime}), true, self.layerNum + 3)
            do return end
        end
        
        local msgStr = ""
        
        if self.message then
            msgStr = self.message
        end
        -- 检查信息内部是否含有无权限表情
        local chatLookCheck, chatLookStr = G_checkChatMsgForChatLook(msgStr)
        -- 返回值非负则代表有不可使用的表情
        if chatLookCheck >= 0 then
            -- 如果没权限，则提示充值
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            -- 使用此表情的vip等级
            local needVipLevel = G_getVipLevelForLook(chatLookCheck)
            chatLookStr = chatLookStr == nil and "" or chatLookStr
            chatLookStr = RemoveFirstAndLastChar(chatLookStr)
            chatLookStr = getlocal("char_bracke_useful", {chatLookStr})
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), jumpGemDlg, getlocal("dialog_title_prompt"), getlocal("chat_look_permission_not", {chatLookStr, needVipLevel}), nil, self.layerNum + 1, nil, nil, nil, getlocal("recharge"))
            do return end
        end
        
        if msgStr == nil or msgStr == "" or string.find(msgStr, "%S") == nil then
            --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("null_message_prompt"),30)
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("null_message_prompt"), true, self.layerNum + 3)
            do return end
        end
        
        --检测并替换屏蔽字，阿拉伯需求
        msgStr = keyWordCfg:keyWordsReplace(msgStr)
        
        if platCfg.platCfgKeyWord[G_curPlatName()] ~= nil then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(msgStr) == false then
                do
                    return
                end
            end
        end
        
        --local type=self.selectedTabIndex+1
        local type = self:getChatTabType() + 1
        local content = msgStr
        local reciverName = self.reciver
        local subType = 1
        local sender = playerVoApi:getUid()
        
        if type == 2 then
            if reciverName == nil or reciverName == "" then
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("whisper_message_prompt"), true, self.layerNum + 3)
                do return end
            end
            -- if tostring(reciverName)==tostring(playerVoApi:getPlayerName()) then
            if (self.reciverUid and self.reciverUid == playerVoApi:getUid()) or (self.reciverUid == nil and reciverName and tostring(reciverName) == tostring(playerVoApi:getPlayerName())) then
                smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("message_scene_whiper_prompt"), true, self.layerNum + 3)
                do return end
            end
            subType = 2
        else
            reciverName = ""
            if type == 3 then
                subType = 3
            end
        end
        
        local senderName = tostring(playerVoApi:getPlayerName())
        
        local contentType = 1
        local params = playerVoApi:getPlayerDataForChatMsg(subType, contentType, content)
        if type == 2 then
            local reciver
            if self.reciverUid and tonumber(self.reciverUid) > 0 then
                reciver = self.reciverUid
            else
                --玩家手动添加私聊对象名字的话，就从所有聊天界面中寻找最新的对象id
                reciver = chatVoApi:getReciverIdByName(reciverName)
            end
            chatVoApi:sendChatMessage(0, sender, senderName, reciver, reciverName, params)
            self:tick()
        elseif type == 3 then
            local alliance = allianceVoApi:getSelfAlliance()
            if alliance and alliance.aid then
                chatVoApi:sendChatMessage(alliance.aid + 1, sender, senderName, 0, reciverName, params)
            end
        else
            if self.chatType and self.chatType > 3 then
                chatVoApi:sendChatMessage(self.chatType, sender, senderName, 0, reciverName, params)
            else
                chatVoApi:sendChatMessage(type, sender, senderName, 0, reciverName, params)
            end
        end
        base.lastSendTime = base.serverTime
        
        self.editMsgBox:setText("")
        self.messageLabel:setString("")
        self.editBoxText = ""
        self.message = ""
        -- G_lastChatInfo = ""
    end
    self.sendBtn = GetButtonItem("chat_btn5.png", "chat_btn5.png", "chat_btn5.png", sendHandler, nil, nil, nil)
    self.sendBtn:setAnchorPoint(ccp(1, 0))
    local sendSpriteMenu = CCMenu:createWithItem(self.sendBtn)
    sendSpriteMenu:setPosition(ccp(G_SW - 12, btnY))
    sendSpriteMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(sendSpriteMenu, 2)
    
    -- 聊天不支持表情
    if G_isShowChatLook() == false then
        local function changeHandler()
            local platLanCfg = platCfg.platCfgLanType[G_curPlatName()]
            if platCfg.platCfgChatMultiLan[G_curPlatName()] and SizeOfTable(platLanCfg) > 1 then
                if self.changeBtn and G_isShowChatLook() == false then
                    self.changeBtn:setSelectedIndex(self.selectedTabIndex)
                end
                if self.selectedTabIndex == 0 then
                    if self.isShowList == true then
                        self:hideLanguageList()
                    else
                        self:showLanguageList()
                    end
                end
            else
                if G_isShowChatLook() == false then
                    local index = self.changeBtn:getSelectedIndex()
                    self:tabClick(index)
                end
            end
        end
        local tabBtn = CCMenu:create()
        local selectSp1 = CCSprite:createWithSpriteFrameName("chatBtnWorld.png")
        local selectSp2 = CCSprite:createWithSpriteFrameName("chatBtnWorld_Down.png")
        local menuItemSp1 = CCMenuItemSprite:create(selectSp1, selectSp2)
        local selectSp3 = CCSprite:createWithSpriteFrameName("chatBtnAlliance.png")
        local selectSp4 = CCSprite:createWithSpriteFrameName("chatBtnAlliance_Down.png")
        local menuItemSp2 = CCMenuItemSprite:create(selectSp3, selectSp4)
        local selectSp5 = CCSprite:createWithSpriteFrameName("chatBtnFriend.png")
        local selectSp6 = CCSprite:createWithSpriteFrameName("chatBtnFriend_Down.png")
        local menuItemSp3 = CCMenuItemSprite:create(selectSp5, selectSp6)
        self.changeBtn = CCMenuItemToggle:create(menuItemSp1)
        menuItemSp1:setScale(0.8)
        menuItemSp2:setScale(0.8)
        menuItemSp3:setScale(0.8)
        if SizeOfTable(self.allTabs) == 3 then
            self.changeBtn:addSubItem(menuItemSp2)
        end
        self.changeBtn:addSubItem(menuItemSp3)
        self.changeBtn:setAnchorPoint(CCPointMake(0, 0))
        self.changeBtn:setPosition(0, 0)
        self.changeBtn:registerScriptTapHandler(changeHandler)
        self.changeBtn:setSelectedIndex(self.selectedTabIndex)
        tabBtn:addChild(self.changeBtn)
        tabBtn:setPosition(ccp(0, 5))
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.bgLayer:addChild(tabBtn, 2)
    else
        -- 表情弹出面板
        local function chatLookFunc()
            -- 表情面板存在则不处理
            if self.bgLayer:getChildByTag(11011) == nil then
                local function selectChatLookFunc(handler, object, tag)
                    local chatLookMsg = "#"..getlocal("chat_look_name_"..tag) .. "#"
                    local curMsg = (self.message == nil) and chatLookMsg or (string.len(self.message..chatLookMsg) > 100 and self.message or self.message..chatLookMsg)
                    self.messageLabel:setString(curMsg)
                    --self.editMsgBox:setText(chatLookMsg)
                    self.message = curMsg
                    -- G_lastChatInfo = curMsg
                end
                -- 存储表情页签数据
                local tabTb = {}
                local chatLookVipCfg = chatVoApi:getChatLookCfg()
                for k, v in pairs(chatLookVipCfg) do
                    tabTb[k] = getlocal("chat_look_level_"..k)
                end
                local tb = chatLookSmallDialog:new()
                local dialog = tb:init(self.layerNum + 1, selectChatLookFunc, tabTb)
                dialog:setTag(11011)
                self.bgLayer:addChild(dialog, 10)
            end
        end
        self.changeBtn = CCMenuItemImage:create("chat_btn1.png", "chat_btn1.png", "chat_btn1.png")
        self.changeBtn:setAnchorPoint(CCPointMake(0, 0))
        self.changeBtn:setPosition(0, 0.5)
        self.changeBtn:registerScriptTapHandler(chatLookFunc)
        local tabBtn = CCMenu:createWithItem(self.changeBtn)
        tabBtn:setPosition(ccp(5, btnY))
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.bgLayer:addChild(tabBtn, 2)
    end
    
    local function maskFun()
        if self.otherPanel then
            self.otherPanel:setPosition(ccp(9999, 0))
        end
        if self.maskBkg then
            self.maskBkg:setPosition(ccp(9999, 0))
        end
    end
    local function redBagFun()
        chatVoApi2:showUseRedBag(self.layerNum)
        maskFun()
    end
    local function labaFun()
        maskFun()
        chatVoApi2:sendNote(self.layerNum)
    end
    local function otherFun()
        if self.otherPanel == nil then
            self.maskBkg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "ac_common_infoBkg2.png", CCRect(50, 40, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0, 0), callFun = maskFun, layerNum = self.layerNum + 1, opacity = 0})
            self.otherPanel = G_addSp(self.bgLayer, ccp(0, 0), "chat_bkg1.png", {anchorCcp = ccp(0.5, 0), childNum = 100})
            G_addSp(self.otherPanel, ccp(5, 15), "chat_btn3.png", {layerNum = self.layerNum + 1, touchNum = 5, callFun = redBagFun, anchorCcp = ccp(0, 0)})
            G_addSp(self.otherPanel, ccp(68, 15), "chat_btn4.png", {layerNum = self.layerNum + 1, touchNum = 5, callFun = labaFun, anchorCcp = ccp(0, 0)})
        end
        self.maskBkg:setPosition(ccp(0, 0))
        self.otherPanel:setPosition(ccp(76, btnY + 60))
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(50, btnY), "", "chat_btn2.png", "chat_btn2.png", otherFun, {touchNum = 5, anchorCcp = ccp(0, 0)})
    
    local language = chatVoApi:getSelectedLanguage()
    local languageStr = ""
    if language == "all" then
        languageStr = getlocal("chat_all_language")
    elseif platCfg.platCfgLanDesc[language] then
        languageStr = platCfg.platCfgLanDesc[language]
    end
    self.languageLb = GetTTFLabelWrap(languageStr, 20, CCSizeMake(self.changeBtn:getContentSize().width + 6, 200), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.languageLb:setAnchorPoint(ccp(0.5, 0.5))
    self.languageLb:setPosition(ccp(42, self.changeBtn:getContentSize().height / 2 + 10))
    self.bgLayer:addChild(self.languageLb, 5)
    self.languageLb:setColor(G_ColorRed)
    local idxType = self.selectedTabIndex + 1
    if self.chatType and self.chatType > 3 then
        idxType = self.chatType
    end
    if chatVoApi:isMultiLanguage(idxType) then
        self.languageLb:setVisible(true)
    else
        self.languageLb:setVisible(false)
    end
    
    local function callBackMsgHandler(fn, eB, str, type, realStr)
        if realStr == nil then
            realStr = ""
        end
        self.message = realStr
    end
    
    self.messageBox = LuaCCScale9Sprite:createWithSpriteFrameName("chat_bkg2.png", CCRect(25, 25, 5, 5), tthandler)
    self.messageBox:setContentSize(CCSizeMake(450, self.messageBox:getContentSize().height))
    self.messageBox:setIsSallow(false)
    self.messageBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.messageBox:setAnchorPoint(ccp(0, 0))
    self.messageBox:setPosition(ccp(110, btnY))
    
    if G_isIOS() then
        self.messageLabel = GetTTFLabel("", 30)
    else
        self.messageLabel = GetTTFLabelWrap("", 30, CCSizeMake(self.messageBox:getContentSize().width - 40, 35), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    end
    self.messageLabel:setAnchorPoint(ccp(0, 0.5))
    self.messageLabel:setPosition(ccp(10, self.messageBox:getContentSize().height / 2))
    
    local editBox = customEditBoxForShip:new()--这个的文本输入框用最新的（解决android聊天全部删除删不掉的问题）
    local length = 100
    local inputMode = CCEditBox.kEditBoxInputModeSingleLine
    local inputFlag = CCEditBox.kEditBoxInputFlagInitialCapsSentence
    local showLength = self.messageBox:getContentSize().width - 60
    self.editMsgBox, self.editBoxText = editBox:init(self.messageBox, self.messageLabel, "chat_bkg2.png", CCSizeMake(self.messageBox:getContentSize().width - 50, self.messageBox:getContentSize().height), -(self.layerNum - 1) * 20 - 4, length, callBackMsgHandler, inputFlag, inputMode, true, nil, G_isIOS() and showLength or nil, nil, true)
    -- 更改层次 编辑框在发言按钮下面
    self.bgLayer:addChild(self.messageBox, 1)
    
    local idxType = self.selectedTabIndex + 1
    if self.chatType and self.chatType > 3 then
        idxType = self.chatType
    end
    local selectedLanguage = chatVoApi:getSelectedLanguage()
    chatVoApi:setNoNewData(idxType, selectedLanguage)
    
    local lastTabIndex = chatVoApi:getLastTabIndex()
    self:setChatTabByType(lastTabIndex)
    if self.selectedTabIndex ~= 0 then
        self:tabClick(self.selectedTabIndex, nil, false)
        if G_isShowChatLook() == false then
            self.changeBtn:setSelectedIndex(self.selectedTabIndex)
        end
    end
    
    if littleHelperGuide and littleHelperGuide.isGuiding == true then
        littleHelperGuide:toNextStep()
    end
    
    local function downFun()
        if self.tabTv then
            local recordPoint = self.tabTv:getRecordPoint()
            self.tabTv:reloadData()
            recordPoint.y = 0
            self.tabTv:recoverToRecordPoint(recordPoint)
        end
    end
    self.downSp = G_addSp(self.bgLayer, ccp(9999, 220), "chat_btn8.png", {layerNum = self.layerNum + 1, touchNum = 5, callFun = downFun, anchorCcp = ccp(1, 0.5), childNum = 99})
end

function platChatDialog:clearReciver()
    if self.reciverLabel then
        self.reciverLabel:removeFromParentAndCleanup(true)
        self.reciverLabel = nil
    end
    if self.editReciverBox then
        self.editReciverBox:removeFromParentAndCleanup(true)
        self.editReciverBox = nil
    end
    if self.reciverBox then
        self.reciverBox:removeFromParentAndCleanup(true)
        self.reciverBox = nil
    end
    if self.toLabel ~= nil then
        self.toLabel:setVisible(false)
        self.okBtn:setVisible(false)
    end
end
function platChatDialog:initReciver()
    local addY = 80
    self:clearReciver()
    local function callBackReciverHandler(fn, eB, str, type)
        if str == nil then
            str = ""
        end
        if str ~= self.reciver then
            self.reciver = str
            self.reciverUid = nil
        end
    end
    local function tthandler()
    end
    self.reciverBox = LuaCCScale9Sprite:createWithSpriteFrameName("chat_bkg2.png", CCRect(25, 25, 5, 5), tthandler)
    --self.reciverBox:setContentSize(CCSizeMake(G_VisibleSizeWidth-self.changeBtn:getContentSize().width-self.sendBtn:getContentSize().width/2-3,self.messageBox:getContentSize().height))
    self.reciverBox:setContentSize(CCSizeMake(G_VisibleSizeWidth - self.changeBtn:getContentSize().width - 55, self.messageBox:getContentSize().height))
    self.reciverBox:setIsSallow(false)
    self.reciverBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.reciverBox:setAnchorPoint(ccp(0, 0))
    self.reciverBox:setPosition(ccp(self.changeBtn:getContentSize().width + 50, 10 + self.sendBtn:getContentSize().height + 25 + addY))
    
    self.reciverLabel = GetTTFLabel("", 30)
    self.reciverLabel:setAnchorPoint(ccp(0, 0.5))
    self.reciverLabel:setPosition(ccp(10, self.reciverBox:getContentSize().height / 2))
    self.reciverLabel:setColor(G_ColorPurple)
    if self.reciver ~= nil then
        self.reciverLabel:setString(self.reciver)
    end
    
    local editBox1 = customEditBox:new()
    local length1 = 20
    local inputMode1 = CCEditBox.kEditBoxInputModeSingleLine
    local inputFlag1 = CCEditBox.kEditBoxInputFlagInitialCapsSentence
    self.editReciverBox, self.reciverText = editBox1:init(self.reciverBox, self.reciverLabel, "chat_bkg2.png", nil, -(self.layerNum - 1) * 20 - 4, length1, callBackReciverHandler, inputFlag1, inputMode1)
    self.bgLayer:addChild(self.reciverBox, 2)
    self.editReciverBox:setFontColor(G_ColorPurple)
    
    if self.toLabel == nil then
        local function showMailList()
            require "luascript/script/game/scene/gamedialog/chatDialog/mailListDialog"
            local vrd = mailListDialog:new()
            local vd = vrd:init(1, self, self.layerNum + 1)
        end
        local okItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", showMailList, nil, "", 25)
        self.okBtn = CCMenu:createWithItem(okItem)
        self.okBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.okBtn:setPosition(ccp(50, 114 + addY))
        self.bgLayer:addChild(self.okBtn)
        okItem:setScale(0.5)
        
        self.toLabel = GetTTFLabel(getlocal("chatTo"), 40)
        self.toLabel:setScale(1.2)
        self.toLabel:setAnchorPoint(ccp(0.5, 0.5))
        self.toLabel:setPosition(getCenterPoint(okItem))
        okItem:addChild(self.toLabel, 2)
        -- self.toLabel:setColor(G_ColorPurple)
        
    end
    self.toLabel:setVisible(true)
    self.okBtn:setVisible(true)
end

function platChatDialog:isShowTopBkg()
    local curShowNum=chatVoApi:getFromShowNum(self.selectedTabIndex+1, selectedLanguage)
    local totalNum=math.max(base.chatTotalNumTb[self:getChatTabType()+1], curShowNum)
    if self:getChatTabType()~=1 and curShowNum<chatVoApi:getMaxShowNum() and curShowNum<totalNum then
        return true
    else
        return false
    end
end

--点击tab页签 idx:索引
function platChatDialog:tabClick(idx, isShowJoinDialog, isEffect)
    if isEffect == false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    
    if self.redSpTb[idx + 1] then
        self.redSpTb[idx + 1]:setVisible(false)
    end
    if self.downSp then
        self.downSp:setPosition(ccp(9999, 220))
    end
    self.tabTv = nil
    if self.selectedTabIndex == 0 and self.chatTab1 and self.chatTab1.tv then
        self.tabTv = self.chatTab1.tv
    elseif self.selectedTabIndex == 1 and self.chatTab2 and self.chatTab2.tv then
        self.tabTv = self.chatTab2.tv
    end

    if self.topBkg then
        if self:isShowTopBkg() then
            self.topBkg:setPosition(ccp(0, G_SH-80))
        else
            self.topBkg:setPosition(ccp(0, G_SH+800))
        end
    end
    
    chatVoApi:cleanNewMsgNum(idx + 1)
    self:tabClickColor(idx)
    for k, v in pairs(self.allTabs) do
        if v:getTag() == idx then
            v:setEnabled(false)
            self.selectedTabIndex = idx
            self:doUserHandler()
        else
            v:setEnabled(true)
        end
    end
    
    if self.chatTab1 == nil then
        self.chatTab1 = platChatDialogTab1:new()
        self.layerTab1 = self.chatTab1:init(self.layerNum, 0, self, self.chatType)
        self.bgLayer:addChild(self.layerTab1, 3)
    end
    if self.chatTab2 == nil then
        self.chatTab2 = platChatDialogTab2:new(self)
        self.layerTab2 = self.chatTab2:init(self.layerNum, 1, self)
        self.bgLayer:addChild(self.layerTab2, 4)
    end
    
    local function showChatLayer(isRefresh)
        if isRefresh == nil then
            isRefresh = true
        end
        if isRefresh == true then
            self:refreshJustTv()
        end
        if self:getChatTabType() == 0 then
            self.layerTab1:setPosition(ccp(0, 0))
            self.layerTab1:setVisible(true)
            self.layerTab2:setPosition(ccp(999333, 0))
            self.layerTab2:setVisible(false)
            if isRefresh ~= true then
                self.chatTab1:resetTvPos()
            end
        elseif self:getChatTabType() == 1 then
            self.layerTab1:setPosition(ccp(999333, 0))
            self.layerTab1:setVisible(false)
            self.layerTab2:setPosition(ccp(0, 0))
            self.layerTab2:setVisible(true)
            if isRefresh ~= true then
                self.chatTab2:resetTvPos()
            end
        end
        self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height / 2 - 35))
        self.panelLineBg:setContentSize(CCSizeMake(600, G_VisibleSize.height - 240))
        self:clearReciver()
    end
    showChatLayer(false)

    if self.changeBtn and G_isShowChatLook() == false then
        self.changeBtn:setSelectedIndex(idx)
    end
    
    if self.editMsgBox and self.messageLabel then
        local color = G_ColorWhite
        if self:getChatTabType() == 1 then
            color = ccc3(0, 180, 255)
            
        elseif self:getChatTabType() == 0 then
            color = G_ColorPurple
            
        end
        self.editMsgBox:setFontColor(color)
        self.messageLabel:setColor(color)
    end
    
    if self and self.languageLb then
        local idxType = self.selectedTabIndex + 1
        if self.chatType and self.chatType > 3 then
            idxType = self.chatType
        end
        if chatVoApi:isMultiLanguage(idxType) then
            self.languageLb:setVisible(true)
        else
            self.languageLb:setVisible(false)
        end
    end
    self:resetForbidLayer()
end

--判断是哪个频道 0为本平台 1为跨平台
function platChatDialog:getChatTabType()
    return self.selectedTabIndex
end

--根据频道设置页签
--cType：0为本平台 1为跨平台
function platChatDialog:setChatTabByType(cType)
    if cType == nil then
        cType = 0
    end
    if cType == 0 then
        self.selectedTabIndex = 0
    elseif cType == 1 then
        self.selectedTabIndex = 1
    end
end

function platChatDialog:showCompleted()
    
end

function platChatDialog:tick()
    if self.chatTab1 then
        self.chatTab1:tick()
    end
    if self.chatTab2 then
        self.chatTab2:tick()
    end
    
    local selectedLanguage = nil
    if self.selectedTabIndex == 0 then
        selectedLanguage = chatVoApi:getSelectedLanguage()
    end
    
    if self.topBkg then 
        if self:isShowTopBkg() then
            self.topBkg:setPosition(ccp(0, G_SH-80))
        else
            self.topBkg:setPosition(ccp(0, G_SH+800))
        end
    end

    local hasNewMsg1 = chatVoApi:getNewMsgNum(1)
    local hasNewMsg2 = chatVoApi:getNewMsgNum(3)
    local ntb = {hasNewMsg1, hasNewMsg2}
    
    for k, v in pairs(self.allTabs) do
        self.redSpTb[k]:setVisible(ntb[k] > 0)
    end
    self.redSpTb[self.selectedTabIndex + 1]:setVisible(false)
    
    if self.tabTv and self.tabTv:getRecordPoint().y < -10 then
        self.downSp:setPosition(ccp(G_SW - 20, 220))
    else
        self.downSp:setPosition(ccp(9999, 220))
    end
end

function platChatDialog:refreshJustTv()
    if self.chatTab1 and self.chatTab1.refreshJustTv then
        self.chatTab1:refreshJustTv()
    end
    if self.chatTab2 and self.chatTab2.refreshJustTv then
        self.chatTab2:refreshJustTv()
    end
end

--用户处理特殊需求,没有可以不写此方法
function platChatDialog:doUserHandler()
    
end

function platChatDialog:dispose()
    if G_curPlatName() == "9002002" then
        CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime", "true")
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime", "1")
        CCUserDefault:sharedUserDefault():flush()
    end
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")
    
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimizeImage.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimizeImage.pvr.ccz")
    -- chatVoApi:setLastTabIndex(self:getChatTabType())
    
    base.commonDialogOpened_WeakTb["platChatDialog"] = nil
    G_AllianceDialogTb["platChatDialog"] = nil
    
    base.allShowedSmallDialog = 0
    for k, v in pairs(G_SmallDialogDialogTb) do
        if v and v.close then
            v:close()
        end
        v = nil
        G_SmallDialogDialogTb[k] = nil
    end
    
    if self.chatTab1 ~= nil then
        self.chatTab1:dispose()
    end
    if self.chatTab2 ~= nil then
        self.chatTab2:dispose()
    end
    self.layerTab1 = nil
    self.layerTab2 = nil
    
    self.chatTab1 = nil
    self.chatTab2 = nil
    
    self.editMsgBox = nil
    self.messageBox = nil
    self.editBoxText = nil
    self.changeBtn = nil
    self.messageLabel = nil
    self.message = nil
    self.editReciverBox = nil
    self.reciverBox = nil
    self.reciverText = nil
    self.reciverLabel = nil
    self.reciver = nil
    self.reciverUid = nil
    self.toLabel = nil
    self.langBtnTab = nil
    self.touchSp = nil
    self.isShowList = nil
    self.languageLb = nil
    self.isAddFlick = false
    self = nil
end
