local crazytankChatDialog = class("crazytankChatDialog", commonDialog:new())

function crazytankChatDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)
    self.layerNum = layerNum
    self.chatType = 5000
    self.isFirst = true
    self.cellBgTab = {}
end

function crazytankChatDialog:doUserHandler()

end

function crazytankChatDialog:initTableView()
    base.commonDialogOpened_WeakTb["crazytankChatDialog"] = self
    spriteController:addPlist("public/chat_image.plist")
    spriteController:addTexture("public/chat_image.png")
    self.panelLineBg:setVisible(false)
    self.panelShadeBg:setVisible(true)
    local titleBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_newCommonTitleBg.png", {anchorCcp = ccp(0.5, 1), zorder = 99})
    G_addSp3(self.bgLayer, ccp(G_SW, G_SH), "crazytank_newCommonCloseBtn.png", {anchorCcp = ccp(1, 1), zorder = 99})
    G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("chat"), 32, {anchorCcp = Anchor.MiddleCenter})

    self:initMessageEditBoxView()

    self:initMessageListView()
end

function crazytankChatDialog:initMessageListView()
    self.msgListWidth, self.msgListHeight = G_SW - 30, G_SH - 180

    local function callBack(...)
        return self:chatMsgHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.msgListWidth, self.msgListHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(15, 90))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    local recordPoint = self.tv:getRecordPoint()
    recordPoint.y = 0
    self.tv:recoverToRecordPoint(recordPoint)
end

function crazytankChatDialog:chatMsgHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        local msgNum = chatVoApi:getChatNum(self.chatType)
        if msgNum <= 0 then
            do return end
        end
        return msgNum
    elseif fn == "tableCellSizeForIndex" then
        local chatVo = chatVoApi:getChatVo(idx + 1, self.chatType)
        if chatVo == nil then
            do return end
        end
        local msgData = chatVo.msgData
        local height = msgData.height
        if chatVo.params and chatVo.params.emojiId then --动态表情
            height = 140 + 37
        end
        height = 136 / 2 - 40 + height + 13
        if height < 146 then
            height = 156
        end
        tmpSize = CCSizeMake(self.msgListWidth, height + 5)
        if(base.ifChatTransOpen == 1 and chatVo.params.language ~= G_getCurChoseLanguage()) and chatVo.contentType ~= 3 then
            tmpSize = CCSizeMake(self.msgListWidth, height + 70)
        end
        if chatVo.timeVisible then
            tmpSize.height = tmpSize.height + 40
        end

        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local msgNum = chatVoApi:getChatNum(self.chatType)
        if msgNum <= 0 then
            do return end
        end
        local chatVo = chatVoApi:getChatVo(idx + 1, self.chatType)
        if chatVo == nil then
            do return end
        end
        local msgData = chatVo.msgData
        local msgType = chatVo.type
        local content = chatVo.content
        if(chatVo.showTranslate == true and chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()])then
            content = chatVo.translateContent[G_getCurChoseLanguage()]
        end
        local params = chatVo.params
        if msgType == nil then
            do return end
        end

        local cell = CCTableViewCell:new()
        cell:autorelease()

        local vip = 0
        if params and params.vip then
            vip = params.vip or 0
        end

        local isUserSelf = false -- 是否是当前玩家发送的消息
        if chatVo.sender == playerVoApi:getUid() and chatVo.contentType ~= 3 then
            isUserSelf = true
        end

        local wSpace = 5
        local hSpace = 5
        if(base.ifChatTransOpen == 1 and chatVo.params.language ~= G_getCurChoseLanguage()) and chatVo.contentType ~= 3 then
            hSpace = 60
        end
        local width = msgData.width
        local height = msgData.height
        if params and params.emojiId then --动态表情
            height = 140 + 37
        end
        height = 136 / 2 - 40 + height + 13
        if height < 146 then
            height = 156
        end
        local jiange = 0
        if params.cfid == "c3008" then
            jiange = jiange + 15
        end
        local totalHeight = height + hSpace + jiange
        local timeLbH = 0
        if chatVo.timeVisible then
            timeLbH = 40
            local timeStr = G_chatTime(chatVo.time, true)
            local timeLabel = GetTTFLabel(timeStr, 26)
            timeLabel:setAnchorPoint(ccp(0.5, 0.5))
            timeLabel:setPosition(ccp(300, totalHeight + timeLbH - 30))
            cell:addChild(timeLabel, 3)
            timeLabel:setColor(G_ColorYellowPro)
        end

        local typeStr, color, icon = chatVoApi:getTypeStr(chatVo.subType, self.chatType, params.allianceRole, vip, chatVo)
        local typeWidth = 55

        local typeSp
        if msgType == self.chatType and chatVo.contentType ~= 3 then
            --玩家头像信息
            local pic, bpic = "h1", "f1"
            if params and params.pic then
                pic = params.pic
            end
            if params and params.bpic then
                bpic = params.bpic
            end
            typeSp = crazytankVoApi:createPlayerHead(pic, bpic, params.rank, function (...)

            end)
        else
            --系统消息图标显示
            typeSp = CCSprite:createWithSpriteFrameName("crazytank_syschat_icon.png")
            -- local icon = CCSprite:createWithSpriteFrameName("chat_system.png")
            -- icon:setPosition(getCenterPoint(typeSp))
            -- typeSp:addChild(icon)
        end

        --类型图标
        local spSize = 98
        local spaceX = 10

        typeSp:setAnchorPoint(ccp(0.5, 0.5))
        typeSp:setScale(spSize / G_getW(typeSp))
        cell:addChild(typeSp, 3)

        if isUserSelf then
            typeSp:setPosition(ccp(self.msgListWidth - wSpace - spSize / 2, totalHeight - spSize / 2 - 27))
        else
            typeSp:setPosition(ccp(wSpace + spSize / 2, totalHeight - spSize / 2 - 27))
        end

        local timeStr = G_chatTime(chatVo.time, true)
        local timeLabel = GetTTFLabel(timeStr, 26)
        timeLabel:setAnchorPoint(ccp(1, 1))
        timeLabel:setPosition(ccp(590, height + hSpace - 3))
        timeLabel:setColor(color)
        timeLabel:setVisible(false)
        cell:addChild(timeLabel, 3)

        -- 聊天信息背景
        local bgImage, robeImage--robeImage 装饰图
        if isUserSelf then
            bgImage = "chat_bg_right.png"
        else
            bgImage = "chat_bg_left.png"
        end
        local cdis = 0
        local rect = CCRect(30, 25, 1, 1)
        if params and params.cfid then
            local cfCfg = chatFrameCfg.list[tostring(params.cfid)]
            if isUserSelf then
                bgImage = cfCfg.pic[2]
                if bgImage ~= "chat_bg_right.png" then
                    rect = CCRect(37, 25, 1, 1)
                end
                robeImage = cfCfg.pic2 and cfCfg.pic2[2] or nil
            else
                bgImage = cfCfg.pic[1]
                if bgImage ~= "chat_bg_left.png" then
                    rect = CCRect(48, 25, 1, 1)
                end
                robeImage = cfCfg.pic2 and cfCfg.pic2[1] or nil
            end
            if params.cfid == "c3008" then
                rect = CCRect(37, 43, 1, 1)
            end
        end

        local function msgBgClick(...)

        end
        local msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage, rect, msgBgClick)
        msgBg:setContentSize(CCSizeMake(100, 50))
        if isUserSelf then
            msgBg:setAnchorPoint(ccp(1, 1))
            msgBg:setPosition(ccp(self.msgListWidth - wSpace - spSize - cdis - 10, totalHeight - spSize / 2 - 15))
        else
            msgBg:setAnchorPoint(ccp(0, 1))
            msgBg:setPosition(ccp(wSpace + spSize + cdis + 10, totalHeight - spSize / 2 - 15))
        end
        if params and params.emojiId then --动态表情
            msgBg:setVisible(false)
        else
            cell:addChild(msgBg)
        end

        local messageLabel
        local msgX = 0
        local msgY = -1

        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(20, 20, 10, 10)
        local senderLabel

        if msgType == self.chatType and chatVo.contentType ~= 3 then
            if chatVo.sender and chatVo.senderName then--普通聊天和战报
                --军团名称
                local lbSize = G_getLS(24, 22)
                local lbSpace = 0
                if platCfg.platCfgBMImage[G_curPlatName()] ~= nil then
                    lbSpace = 8
                    lbSize = 22
                end

                --玩家名称和称号
                local nameStr = chatVoApi:getNameStr(type, chatVo.subType, chatVo.senderName, chatVo.reciverName, chatVo.sender)

                local _posX, _posY = 0, 0
                senderLabel = GetTTFLabel(nameStr, lbSize)
                senderLabel:setAnchorPoint(ccp(0, 0))
                senderLabel:setPosition(ccp(wSpace + spSize + 5, totalHeight - spSize / 2 + lbSpace))
                senderLabel:setColor(color)
                cell:addChild(senderLabel, 3)

                _posY = senderLabel:getPositionY() + senderLabel:getContentSize().height / 2

                if isUserSelf then
                    _posX = (self.msgListWidth - wSpace - spSize - 5) - _posX
                    senderLabel:setAnchorPoint(ccp(1, 0))
                    senderLabel:setPositionX(_posX)
                    _posX = senderLabel:getPositionX() + senderLabel:getContentSize().width
                end

            end
            if (not (params and params.emojiId)) and chatVo.contentType == 1 and base.ifChatTransOpen == 1 and chatVo.params.language ~= G_getCurChoseLanguage() then
                local switchLb
                if(chatVo.showTranslate == true)then
                    switchLb = GetTTFLabel("【"..getlocal("translate_origin") .. "】", 25)
                else
                    switchLb = GetTTFLabel("【"..getlocal("translate") .. "】", 25)
                end
                switchLb:setTag(823)
                switchLb:setColor(G_ColorGreen)
                local transBtn
                local function onTranslate(hd, fn, tag)
                    if(chatVo.showTranslate == true)then
                        chatVo.showTranslate = false
                    else
                        chatVo.showTranslate = true
                    end
                    if(chatVo.showTranslate == false or (chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()]))then
                        if(self.tv and tolua.cast(self.tv, "LuaCCTableView"))then
                            local recordPoint = self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                            local msgNum = chatVoApi:getChatNum(self.chatType)
                            if(idx == msgNum - 1)then
                            end
                        end
                    else
                        local function translateCallback(result)
                            if(self.tv and tolua.cast(self.tv, "LuaCCTableView"))then
                                if(chatVo and chatVo.updateTransData)then
                                    chatVo:updateTransData(result, G_getCurChoseLanguage())
                                end
                                local recordPoint = self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                                local msgNum = chatVoApi:getChatNum(self.chatType)
                                if(idx == msgNum - 1)then
                                end
                            end
                        end
                        switchLb:setString(getlocal("translating"))
                        chatVoApi:translate(content, translateCallback, chatVo.params.language)
                    end
                end
                transBtn = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(0, 0, 10, 10), onTranslate)
                transBtn:setTag(chatVo.index)
                transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 20, 60))
                transBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                transBtn:setOpacity(0)
                transBtn:setAnchorPoint(ccp(0, 0))
                transBtn:setPosition(wSpace, 0)
                cell:addChild(transBtn)
                switchLb:setPosition(transBtn:getContentSize().width / 2, 40)
                transBtn:addChild(switchLb)

                if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" and G_getCurChoseLanguage() ~= "ja" and G_getCurChoseLanguage() ~= "ko" then
                    switchLb:setAnchorPoint(ccp(0, 0.5))
                    switchLb:setPosition(0, 40)
                end

                if chatVo and chatVo.params and chatVo.params.language then
                    local fromLb = GetTTFLabel(getlocal("translate_from", {getlocal("language_name_"..chatVo.params.language)}), 25)
                    fromLb:setColor(G_ColorOrange)
                    fromLb:setAnchorPoint(ccp(1, 0.5))
                    fromLb:setPosition(590, 40)
                    cell:addChild(fromLb)
                end
            end
        else--系统公告
            local noticeLabel = GetTTFLabel(getlocal("chat_system_notice"), 24)
            cell:addChild(noticeLabel, 3)
            noticeLabel:setColor(color)

            noticeLabel:setAnchorPoint(ccp(0, 0))
            noticeLabel:setPosition(ccp(wSpace + spSize, totalHeight - spSize / 2))
        end

        local msgFont = nil
        --处理ios表情在安卓不显示问题
        if G_isIOS() == false then
            if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
                local tmpTb = {}
                tmpTb["action"] = "EmojiConv"
                tmpTb["parms"] = {}
                tmpTb["parms"]["str"] = tostring(content)
                local cjson = G_Json.encode(tmpTb)
                content = G_accessCPlusFunction(cjson)
                msgFont = G_EmojiFontSrc
            end
            if G_getCurChoseLanguage() == "en" then
                width = width + 20
            end
        end
        if params.cfid == "c3008" then
            width = width - 30
        end

        local lbHeight
        local lbColor
        local richAdd = 0
        if chatVo.contentType and chatVo.contentType == 2 then --战报
            lbColor = G_ColorYellow
        else
            local isChangeColor = false
            if isChangeColor == false then
                lbColor = color
            end
        end
        if chatVo.params and chatVo.params.code then
            lbColor = G_ColorYellow
        end

        if lbColor == nil then
            lbColor = color
        end
        local showMsg = ""
        if params.paramTab and params.paramTab.addStr then
            if params.paramTab.noRich and tostring(params.paramTab.noRich) == "1" then
                showMsg = content .. " " .. getlocal(params.paramTab.addStr)
                showMsg = string.gsub(showMsg, "<rayimg>", "")
                messageLabel = GetTTFLabelWrap(showMsg, 26, CCSizeMake(width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, msgFont)
                messageLabel:setColor(lbColor)
                lbHeight = messageLabel:getContentSize().height
            else
                showMsg = content .. " " .. "<rayimg>" .. getlocal(params.paramTab.addStr) .. "<rayimg>"
                local colorTb = {G_ColorWhite}
                if params.paramTab.colorStr then
                    local colorArr = Split(params.paramTab.colorStr, ",")
                    for k, v in pairs(colorArr) do
                        if v == "w" then
                            table.insert(colorTb, lbColor)
                        elseif v == "y" then
                            table.insert(colorTb, G_ColorYellowPro)
                        elseif v == "b" then
                            table.insert(colorTb, G_ColorBlue)
                        elseif v == "g" then
                            table.insert(colorTb, G_ColorGreen2)
                        end
                    end
                    table.insert(colorTb, G_ColorBlue)
                else
                    colorTb = {lbColor, G_ColorYellowPro}
                end
                messageLabel, lbHeight = G_getRichTextLabel(showMsg, colorTb, 26, width, kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                if G_isShowRichLabel() then
                    richAdd = lbHeight * 0.5
                else
                    messageLabel:setColor(lbColor)
                end
            end
        elseif params and params.catype and tonumber(params.catype) >= 1 then --聊天公告
            local showMsg, colorTb = crazytankVoApi:getChatAnnouncementInfo(params.catype, params)
            messageLabel, lbHeight = G_getRichTextLabel(showMsg, colorTb, 26, width, kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            if G_isShowRichLabel() then
                richAdd = lbHeight * 0.5
            end

            -- local function cellClick1(hd, fn, idx)
            --     if G_checkClickEnable() == false then
            --         do
            --             return
            --         end
            --     end
            --     if self.tv:getIsScrolled() == true then
            --         do return end
            --     end
            --     base:setWait()
            --     if self.cellBgTab and self.cellBgTab[idx] then
            --         local function touchCallback()
            --             if params and params.catype and tonumber(params.catype) >= 1 then
            --                 if crazytankVoApi:chatAnnouncementHandle(params.catype, params, self.layerNum) then
            --                     self:close(false)
            --                 end
            --             end
            --             base:cancleWait()
            --         end
            --         local fadeIn = CCFadeIn:create(0.2)
            --         local fadeOut = CCFadeOut:create(0.2)
            --         local callFunc = CCCallFuncN:create(touchCallback)
            --         local acArr = CCArray:create()
            --         acArr:addObject(fadeIn)
            --         acArr:addObject(fadeOut)
            --         acArr:addObject(callFunc)
            --         local seq = CCSequence:create(acArr)
            --         self.cellBgTab[idx]:runAction(seq)
            --     end
            -- end
            -- local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png", CCRect(20, 20, 10, 10), cellClick1)
            -- backSprie:ignoreAnchorPointForPosition(false)
            -- backSprie:setAnchorPoint(ccp(0, 0))
            -- backSprie:setTag(chatVo.index)
            -- backSprie:setIsSallow(false)
            -- backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            -- backSprie:setPosition(ccp(2, 0))
            -- cell:addChild(backSprie, 1)
            -- backSprie:setContentSize(CCSizeMake(596, height + hSpace))
            -- backSprie:setOpacity(0)
            -- table.insert(self.cellBgTab, chatVo.index, backSprie)
        else
            showMsg = string.gsub(content, "<rayimg>", "")
            messageLabel = GetTTFLabelWrap(showMsg, 26, CCSizeMake(width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, msgFont)
            messageLabel:setColor(lbColor)
            lbHeight = messageLabel:getContentSize().height
        end

        msgX = msgX + typeWidth + wSpace
        if chatVo.contentType == 1 and base.ifChatTransOpen == 1 and chatVo.params.language ~= G_getCurChoseLanguage() then
            msgY = height + hSpace - 40
        else
            msgY = msgY + lbHeight + hSpace
        end

        messageLabel:setPosition(ccp(msgX, msgY))
        messageLabel:setAnchorPoint(ccp(0, 0.5))
        showMsg = string.gsub(showMsg, "<rayimg>", "")
        local widLb = GetTTFLabel(showMsg, 26)
        if widLb:getContentSize().width <= width then
            local msgBgW = widLb:getContentSize().width + 25
            if widLb:getContentSize().width < 50 then
                msgBgW = 90
            end
            if widLb:getContentSize().width == 0 and width and lbHeight then
                msgBg:setContentSize(CCSizeMake(width + 35, lbHeight + 20))
            else
                msgBg:setContentSize(CCSizeMake(msgBgW, widLb:getContentSize().height + 20))
            end
        else
            msgBg:setContentSize(CCSizeMake(width + 35, lbHeight + 20))
        end
        if params.cfid == "c3008" then
            msgBg:setContentSize(CCSizeMake(G_getW(msgBg) + 30, G_getH(msgBg)))
        end
        if isUserSelf then
            messageLabel:setPosition(ccp(5, msgBg:getContentSize().height / 2 + richAdd))
        else
            messageLabel:setPosition(ccp(20, msgBg:getContentSize().height / 2 + richAdd))
        end

        msgBg:addChild(messageLabel, 2)

        if G_getCurChoseLanguage() == "ar" then
            messageLabel:setAnchorPoint(ccp(1, 0.5))
            if isUserSelf then
                messageLabel:setPosition(ccp(msgBg:getContentSize().width - 17, msgBg:getContentSize().height / 2 + richAdd))
            else
                messageLabel:setPosition(ccp(msgBg:getContentSize().width - 10, msgBg:getContentSize().height / 2 + richAdd))
            end
        end

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then

    end
end

function crazytankChatDialog:initMessageEditBoxView()
    self.messageBox = LuaCCScale9Sprite:createWithSpriteFrameName("cin_mainChatBgSmall.png", CCRect(4, 25, 2, 4), function (...) end)
    self.messageBox:setContentSize(CCSizeMake(G_SW - 160, G_getH(self.messageBox)))
    self.messageBox:setIsSallow(false)
    self.messageBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.messageBox:setAnchorPoint(ccp(0, 0.5))
    self.messageBox:setPosition(ccp(20, 50))
    self.bgLayer:addChild(self.messageBox, 2)

    self.sendMsgBtn, self.sendMsgMenu = G_createBotton(self.bgLayer, ccp(G_SW - 80, 50), {}, "crazytank_sendMsgBtn.png", "crazytank_sendMsgBtn_Down.png", "crazytank_sendMsgBtn.png", function ()

        self:sendChatMessage()

    end, 1, -(self.layerNum - 1) * 20 - 4)

    local _messageStr = ""

    if G_isIOS() then
        self.messageLabel = GetTTFLabel(_messageStr, 30)
    else
        self.messageLabel = GetTTFLabelWrap(_messageStr, 30, CCSizeMake(G_getW(self.messageBox), 35), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    end
    self.messageLabel:setAnchorPoint(ccp(0, 0.5))
    self.messageLabel:setPosition(ccp(10, self.messageBox:getContentSize().height / 2))

    local length = 100
    local inputMode = CCEditBox.kEditBoxInputModeSingleLine
    local inputFlag = CCEditBox.kEditBoxInputFlagInitialCapsSentence
    local showLength = G_getW(self.messageBox) - 60

    local function MsgInputHandler(fn, eB, str, type)
        -- 正在输入...
        if str == nil then
            str = ""
        end
        self.message = str
    end

    local editBox = customEditBox:new()
    self.editMsgBox, self.editBoxText = editBox:init(self.messageBox, self.messageLabel, "cin_mainChatBgSmall.png", CCSizeMake(G_getW(self.messageBox), G_getH(self.messageBox)), -(self.layerNum - 1) * 20 - 5, length, MsgInputHandler, inputFlag, inputMode, true, nil, G_isIOS() and showLength or nil)

    self:setEditBoxString(_messageStr)
    if showLength and self.messageLabel then
        if G_getW(self.messageLabel) > showLength then
            local textStr = self.messageLabel:getString()
            local strLength = string.len(textStr)
            for i = 15, strLength do
                local showStr = string.sub(textStr, 1, i) .. "..."
                self.messageLabel:setString(showStr)
                if G_getW(self.messageLabel) > showLength then
                    break
                end
            end
        end
    end
end

function crazytankChatDialog:sendChatMessage()
    if base.shutChatSwitch == 1 then
        G_showTipsDialog(getlocal("chat_sys_notopen"))
        do return end
    end

    --检测是否被禁言
    if chatVoApi:canChat(self.layerNum + 1) == false then
        do return end
    end

    local vo = crazytankVoApi:getVo()
    local level = vo.level or 1
    if level < 3 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("crazytank_chat_lvlimit"), 28)
        do return end
    end

    local msgStr = ""

    local playerLv = playerVoApi:getPlayerLevel()
    local timeInterval = 5 --5秒钟时间间隔
    local diffTime = 0
    if base.lastSendTime then
        diffTime = base.serverTime - base.lastSendTime
    end
    if diffTime > 0 and diffTime < timeInterval and GM_UidCfg[playerVoApi:getUid()] == nil then
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("time_limit_prompt", {timeInterval - diffTime}), true, 
                self.layerNum+1, nil,nil, nil,nil,nil,nil, {isCrazyTank = true})
        do return end
    end
    if self.message then
        msgStr = self.message
    end
    if msgStr == nil or msgStr == "" or string.find(msgStr, "%S") == nil then
        smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("null_message_prompt"), true, 
                self.layerNum+1, nil,nil, nil,nil,nil,nil, {isCrazyTank = true})
        do return end
    end

    local GameKeyword = G_requireLua("global/GameKeyword")
    if GameKeyword and GameKeyword:isGameKeyWord(msgStr) then
        --游戏内的关键字不需要过滤屏蔽字
    else
        --检测并替换屏蔽字，阿拉伯需求
        msgStr = keyWordCfg:keyWordsReplace(msgStr)

        if platCfg.platCfgKeyWord[G_curPlatName()] ~= nil then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(msgStr) == false then
                do
                    return
                end
            end
        end
    end

    local vo = crazytankVoApi:getVo()
    
    local reciverName = ""
    local sender = playerVoApi:getUid()
    local senderName = tostring(playerVoApi:getPlayerName())
    local level = vo.level or 1
    local rank = crazytankVoApi:getMilitaryRank()
    local power = vo.power or 0
    local pic = crazytankVoApi:getHead()
    local bpic = crazytankVoApi:getHfid()
    local content = msgStr
    local contentType = 1
    local language = G_getCurChoseLanguage()

    local params = {contentType = contentType, message = content, level = level, rank = rank, power = power, uid = sender, name = senderName, pic = pic, bpic = bpic, ts = base.serverTime, language = language, cfid = playerVoApi:getCfid()}

    chatVoApi:sendChatMessage(self.chatType, sender, senderName, 0, reciverName, params)

    base.lastSendTime = base.serverTime

    self.editMsgBox:setText("")
    self.messageLabel:setString("")
    self.editBoxText = ""
    self.message = ""
end

function crazytankChatDialog:setEditBoxString(_msgStr)
    _msgStr = _msgStr or ""
    if self.editMsgBox then
        self.editMsgBox:setText(_msgStr)
    end
    if self.messageLabel then
        self.messageLabel:setString(_msgStr)
    end
    self.editBoxText = _msgStr
    self.message = _msgStr
end

function crazytankChatDialog:refresh()
    if self and self.tv then
        self.tv:reloadData()
        local selectedLanguage = chatVoApi:getSelectedLanguage()
        chatVoApi:setNoNewData(self.chatType, selectedLanguage)
        self:resetTvPos()
        self.isFirst = true
    end
end

function crazytankChatDialog:tick()
    local selectedLanguage = chatVoApi:getSelectedLanguage()
    if chatVoApi:getHasNewData(self.chatType, selectedLanguage) == true then
        if(self.tv == nil or tolua.cast(self.tv, "LuaCCTableView") == nil)then
            do return end
        end
        local recordPoint = self.tv:getRecordPoint()
        --self:resetData()
        local isMaxMore = chatVoApi:getMaxMore(self.chatType, selectedLanguage)
        if isMaxMore == true then
            self.tv:removeCellAtIndex(0)
            chatVoApi:setMaxMore(self.chatType, false, selectedLanguage)
        end
        local msgNum = chatVoApi:getChatNum(self.chatType, selectedLanguage)
        self.tv:insertCellAtIndex(msgNum - 1)

        chatVoApi:setNoNewData(self.chatType, selectedLanguage)
        -- chatVoApi:setNoNewData(self.chatType)

        if self.isFirst then
            self.isFirst = false
        else
            self.tv:recoverToRecordPoint(recordPoint)
        end

    end
end

function crazytankChatDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
    base.commonDialogOpened_WeakTb["crazytankChatDialog"] = nil
    spriteController:removePlist("public/chat_image.plist")
    spriteController:removeTexture("public/chat_image.png")

    self.cellBgTab = {}
end

return crazytankChatDialog
