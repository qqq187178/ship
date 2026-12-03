--疯狂小队邮件列表
local crazytankMailListDialog = class("crazytankMailListDialog", smallDialog:new())

function crazytankMailListDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankMailListDialog:showMailListDialog(layerNum)
    crazytankMailListDialog:create():initMailListDialog(layerNum)
end

function crazytankMailListDialog:initMailListDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.mailType = 5
    self.mailClick = 0

    base:addNeedRefresh(self)

    local fontSize, nameWidth = G_getLS(18, 16), 150

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_CreateCrazytank_SmallDialog1(CCSize(546, 760), {getlocal("mainMail")}, function ()

        self:close()

    end, self.layerNum,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.bgSize = self.bgLayer:getContentSize()

    local tvWidth, tvHeight = self.bgSize.width - 40, 586
    local cellHeight = 115

    local emptyEmailLb = GetTTFLabelWrap(getlocal("noEmails"), G_getLS(22, 20), CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    emptyEmailLb:setAnchorPoint(ccp(0.5, 0.5))
    emptyEmailLb:setPosition(ccp(self.bgSize.width * 0.5, self.bgSize.height - tvHeight * 0.5 - 55))
    emptyEmailLb:setColor(G_ColorGray)
    self.bgLayer:addChild(emptyEmailLb, 2)

    self.emptyEmailLb = emptyEmailLb

    self:refreshMailListData()

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), function (...)
        return self.cellNum
    end, function (idx)
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(20, 20, 10, 10)

        if self.cellNum > self.mailCount and (idx + 1) == self.cellNum then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png", capInSet, function (...)

                self:cellClick(idx)

            end)
            backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40, self.normalHeight - 2))
            backSprie:ignoreAnchorPointForPosition(false);
            backSprie:setAnchorPoint(ccp(0.5, 0));
            backSprie:setTag(idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            backSprie:setPosition(ccp((self.bgLayer:getContentSize().width - 40) / 2, 0));
            cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40, self.normalHeight))
            cell:addChild(backSprie, 1)

            local moreLabel = GetTTFLabel(getlocal("showMoreTen"), G_getLS(22, 20), true)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel, 2)

            return cell
        end

        local mail = self.mailList[idx + 1]

        local infoBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_mail_itemBg.png", {anchorCcp = ccp(0.5, 1), callFun = function (...)

            self:cellClick(idx)

        end, priority = -(self.layerNum - 1) * 20 - 2, clickWait = true})

        if mail.isRead == 1 then
            local blackMarkSp = G_addSp3(infoBg, getCenterPoint(infoBg), "crazytank_mail_itemBg.png", {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorBlack, opacity = 255 * 0.5, zorder = 5})
            local hasReadMarkSp = G_addSp3(blackMarkSp, getCenterPoint(blackMarkSp), "crazytank_mailRead.png", {anchorCcp = ccp(0.5, 0.5)})
            local hasReadLbWidth, hasReadLbStr, hasReadLbFontSize = 105, getlocal("crazytank_mail_hasRead"), G_getLS(25, 16)
            local hasReadLb = LabelTTFWrapWithOutline:create(hasReadLbStr, hasReadLbFontSize, true, G_ColorWhite, G_ColorBlack, CCSizeMake(hasReadLbWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
            hasReadLb:setAnchorPoint(ccp(0.5, 0.5))
            hasReadLb:setPosition(getCenterPoint(hasReadMarkSp))
            hasReadLb:setRotation(-20)
            hasReadMarkSp:addChild(hasReadLb)
        end

        local titleStr = mail.title
        if titleStr and titleStr ~= "" then
            local titleLabel = GetTTFLabelWrap(titleStr, G_getLS(22, 18), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
            titleLabel:setAnchorPoint(ccp(0, 0.5))
            titleLabel:setPosition(ccp(15, G_getH(infoBg) - 15))
            infoBg:addChild(titleLabel, 2)
        end

        if mail.reward and mail.reward then
            local rewardList = crazytankVoApi:FormatItem(mail.reward, nil, true)
            for k, v in pairs(rewardList) do
                local icon = G_getItemIcon2(v, 60, true, self.layerNum, nil, {priority = -(self.layerNum - 1) * 20 - 3})
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(20 + (k - 1) * (60 + 8), 40))
                infoBg:addChild(icon)
            end
        end

        local timeLabel = GetTTFLabel(emailVoApi:getTimeStr(mail.time), 16)
        timeLabel:setAnchorPoint(ccp(1, 0))
        timeLabel:setPosition(G_getW(infoBg) - 25, 10)
        infoBg:addChild(timeLabel, 2)

    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(ccp(20, self.bgSize.height - tvHeight - 55))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)

    local btnScale, btnFontSize, btnPosY = 1, G_getLS(22, 18), 68

    --一键领取
    self.onceGetRewardBtn, self.onceGetRewardMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 + 135, btnPosY), {getlocal("friend_newSys_gift_b2"), btnFontSize, G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

        self:rewardAllHandler()

    end, btnScale, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 0.5))

    self.onceGetRewardBtn:setEnabled(emailVoApi:getReadedAllFlag(self.mailType) == 1)

    --一键删除
    self.onceDeleteAllBtn, self.onceDeleteAllMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 - 135, btnPosY), {getlocal("friend_newSys_shield_b1"), btnFontSize, G_ColorBlack}, "crazytank_newBtn1.png", "crazytank_newBtn1_Down.png", "crazytank_newBtn1.png", function (...)

        self:deleteEmailHandler()

    end, btnScale, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 0.5))

    local emailDeleteState = emailVoApi:getCanDeleteStateByType(self.mailType)
    if emailDeleteState > 0 then
        self.onceDeleteAllBtn:setEnabled(true)
    else
        self.onceDeleteAllBtn:setEnabled(false)
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankMailListDialog:cellClick(idx)
    if self.tv and tolua.cast(self.tv, "LuaCCTableView") and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
        --PlayEffect(audioCfg.mouseClick)
        local num = emailVoApi:getNumByType(self.mailType)
        local hasMore = emailVoApi:hasMore(self.mailType)
        local nextHasMore = false
        if hasMore and tostring(idx) == tostring(num) then
            local function emailListCallback(fn, data)
                if base:checkServerData(data) == true then
                    self.canClick = true
                    local newNum = emailVoApi:getNumByType(self.mailType)
                    local diffNum = newNum - num
                    local nextHasMore = emailVoApi:hasMore(self.mailType)
                    if nextHasMore then
                        diffNum = diffNum + 1
                    end
                    local recordPoint = self.tv:getRecordPoint()
                    self:refresh()
                    recordPoint.y = -(diffNum - 1) * self.normalHeight + recordPoint.y
                    self.tv:recoverToRecordPoint(recordPoint)
                    emailVoApi:setFlag(self.selectedTabIndex + 1, 1)
                    self.canClick = false
                end
            end
            if self.canClick == false then
                local mineid, maxeid = emailVoApi:getMinAndMaxEid(self.mailType)
                socketHelper:emailList(self.mailType, mineid, maxeid, emailListCallback, 1, true)
            end
        else
            if self.mailClick == 0 then
                self.mailClick = 1
                local emailVoTab = emailVoApi:getEmailsByType(self.mailType)
                local emailVo = emailVoTab[idx + 1]
                local eid = emailVo.eid
                local ifCallBack = false
                if self.mailType == 2 then
                else
                    if emailVo.content == nil or emailVo.content == "" then
                        ifCallBack = true
                    end
                end
                if ifCallBack == true then
                    local function readEmailCallback(fn, data)
                        if base:checkServerData(data) == true then
                            self:showDetailDialog(emailVo)
                            if emailVo.isRead == 0 then
                                emailVoApi:setIsRead(self.mailType, eid)
                                if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
                                    local recordPoint = self.tv:getRecordPoint()
                                    self:refresh()
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end
                            end
                        end
                    end
                    socketHelper:readEmail(self.mailType, eid, readEmailCallback)
                else
                    self:showDetailDialog(emailVo)
                end
            end
        end
    end
end

function crazytankMailListDialog:refreshMailListData()
    self.mailList = emailVoApi:getEmailsByType(self.mailType)
    self.mailCount = #self.mailList
    self.cellNum = self.mailCount

    local hasMore = emailVoApi:hasMore(self.mailType)

    if hasMore then
        self.cellNum = self.cellNum + 1
    end

    if self.mailCount == 0 then
        self.emptyEmailLb:setVisible(true)
    else
        self.emptyEmailLb:setVisible(false)
    end
end

function crazytankMailListDialog:refresh()
    if self ~= nil then
        self:refreshMailListData()

        if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
            self.tv:reloadData()
        end
    end

    self.onceGetRewardBtn:setEnabled(emailVoApi:getReadedAllFlag(self.mailType) == 1)

    local emailDeleteState = emailVoApi:getCanDeleteStateByType(self.mailType)
    if emailDeleteState > 0 then
        self.onceDeleteAllBtn:setEnabled(true)
    else
        self.onceDeleteAllBtn:setEnabled(false)
    end
end

function crazytankMailListDialog:showDetailDialog(mail)
    local crazytankMailDetailDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankMailDetailDialog")
    crazytankMailDetailDialog:showMailContentDialog(mail, self.layerNum + 1)
end

function crazytankMailListDialog:deleteEmailHandler()
    local num = emailVoApi:getNumByType(self.mailType)
    if num == 0 then
        G_showTipsDialog(getlocal("crazytank_mail_nodelete"))
        do return end
    end

    G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("email_clear_confirm"), false, function (...)

        local function deleteEmailCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                emailVoApi:deleteByType(self.mailType)

                local emails = sData.data.mail
                emailVoApi:formatData(emails)

                self:refresh(self.mailType)

                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("clear_email_normal"), 28)
            end
        end
        socketHelper:deleteEmail(self.mailType, nil, deleteEmailCallback)

    end, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, "crazyTank")
end

function crazytankMailListDialog:rewardAllHandler()
    socketHelper:allrewardEmail(function (fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data.crazytank then
                crazytankVoApi:formatData(sData.data.crazytank)
                if sData.data.crazytank.active then
                    crazytankVoApi:updateActiveData(sData.data)
                end
            end
            if sData.data.reward and next(sData.data.reward) then
                --合并一下奖励
                local allr = {}
                for k, v in pairs(sData.data.reward) do
                    for ik, iv in pairs(v) do
                        for rtype, rlist in pairs(iv) do
                            for m, n in pairs(rlist) do
                                if type(n) == "table" then
                                    local r
                                    for i, j in pairs(n) do
                                        if i ~= "index" and i ~= "i" and i ~= "extend" then
                                            r = getRewardFromForServer(rtype, i)
                                            allr[r] = (allr[r] or 0) + j
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                local rewardList = {}
                for k, v in pairs(allr) do
                    local ritem = getItemFromServer(k, v)
                    if ritem.type == "u" and ritem.key == "b1" then
                        ritem.bgname = "crazytank_eq4.png"
                    end
                    table.insert(rewardList, ritem)
                end
                G_takeReward(rewardList, sData.data, true)

                emailVoApi:setIsRewardAll(self.mailType)
                emailVoApi:setReadedAllFlag(self.mailType, 0)
                emailVoApi:setCanDeleteStateByType(self.mailType, 1)

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
            end

            -- 刷新列表
            self:refresh(self.mailType)

            self.onceGetRewardBtn:setEnabled(emailVoApi:getReadedAllFlag(self.mailType) == 1)
        end
    end, self.mailType)
end

function crazytankMailListDialog:tick()
    if self.mailClick > 0 then
        self.mailClick = 0
    end
    local flag = emailVoApi:getFlag(self.mailType)
    if flag == 0 then
        self:refresh()
        emailVoApi:setFlag(self.mailType, 1)
    end
end

function crazytankMailListDialog:dispose()
    base:removeFromNeedRefresh(self)
    self.layerNum = nil
    self.mailClick = nil
    self.canClick = nil
    self.bgLayer = nil
    self.tv = nil
    self = nil
end

return crazytankMailListDialog
