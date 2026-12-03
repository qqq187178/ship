--疯狂小队邮件详情
local crazytankMailDetailDialog = class("crazytankMailDetailDialog", smallDialog:new())

function crazytankMailDetailDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankMailDetailDialog:showMailContentDialog(mail, layerNum)
    crazytankMailDetailDialog:create():initMailContentDialog(mail, layerNum)
end

function crazytankMailDetailDialog:initMailContentDialog(mail, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.mailType = 5
    self.mail = mail

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgSize = CCSizeMake(371, 500)

    G_ap("public/crazytank/crazypet_imgs", nil, true)

    self.bgLayer = G_CreateCrazytank_SmallDialog2(self.bgSize, function ()

        self:close()

    end, self.layerNum,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local titleBg = G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, self.bgSize.height - 35), "crazypet_costbg.png", CCRect(22, 0, 2, 24), CCSizeMake(220, 24), {anchorCcp = Anchor.MiddleCenter})
    local titleLb = G_addWrapLb2(titleBg, getCenterPoint(titleBg), mail.title, G_getLS(18, 16), G_getW(titleBg), {anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    self.titleFontSize, self.descFontSize = G_getLS(22, 18), G_getLS(20, 16)
    self.descFontWidth = 300

    local tvWidth, tvHeight = self.bgSize.width - 34, 296

    --有奖励
    if self.mail.gift and self.mail.gift >= 1 then
        tvHeight = 296 - 10
    else
        tvHeight = 394 - 10
    end

    self.cellHeight = self:getMailContentHeight()

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), function (...)
        return 1
    end, function (idx)
        return CCSizeMake(tvWidth, self.cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local posY = self.cellHeight - 5
        if isHasUrl == true and self.messageTb and next(self.messageTb) then
            for k, v in pairs(self.messageTb) do
                local msgStr = v[1]
                local isUrl = v[2]
                if isUrl and isUrl == 1 then
                    local function jumpToHandler()
                        local tmpTb = {}
                        tmpTb["action"] = "openUrl"
                        tmpTb["parms"] = {}
                        tmpTb["parms"]["url"] = msgStr
                        local cjson = G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                    end
                    local contentLabel = GetTTFLabelWrap(msgStr, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    contentLabel:setColor(G_ColorOrange2)
                    local meunItem = CCMenuItemLabel:create(contentLabel)
                    meunItem:setAnchorPoint(ccp(0, 1))
                    meunItem:registerScriptTapHandler(jumpToHandler)
                    local menu = CCMenu:createWithItem(meunItem)
                    menu:setAnchorPoint(ccp(0, 1))
                    menu:setPosition(5, posY)
                    cell:addChild(menu, 2)
                    posY = posY - meunItem:getContentSize().height
                else
                    local contentLabel = GetTTFLabelWrap(msgStr, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    contentLabel:setAnchorPoint(ccp(0, 1))
                    contentLabel:setPosition(ccp(5, posY))
                    cell:addChild(contentLabel, 2)
                    posY = posY - contentLabel:getContentSize().height
                end
            end
        else
            local contentLabel = GetTTFLabelWrap(self.msgStr, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            contentLabel:setAnchorPoint(ccp(0, 1))
            contentLabel:setPosition(ccp(5, posY))
            cell:addChild(contentLabel, 2)
        end

    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, self.bgSize.height - tvHeight - 60 - 5))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 2)

    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, G_getPy(self.tv) - 5), "crazytank_newUIBg3.png", CCRect(75, 75, 1, 1), CCSizeMake(tvWidth + 10, tvHeight + 10), {anchorCcp = ccp(0.5, 0)})

    local btnScale, btnFontSize = 0.65, G_getLS(18, 16)

    local btnStr = getlocal("daily_scene_get")
    if self.mail.isReward == 1 then
        btnStr = getlocal("activity_hadReward")
    end
    self.getRewardBtn, self.getRewardMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5, 45), {btnStr, btnFontSize, G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

        if mail.isReward ~= 1 then
            if self.mail and self.mail.reward and next(self.mail.reward) then
                local rewardList = crazytankVoApi:FormatItem(self.mail.reward)
                for k, v in pairs(rewardList) do
                    if v.type == "pe" and v.eType == "t" and crazytankVoApi:getPetLeftGrid() == 0 then
                        G_showTipsDialog(getlocal("crazytank_pet_slotfull"))
                        do return end
                    elseif v.type == "ce" and crazytankVoApi:isHasLastLotteryEquip() then
                        G_showTipsDialog(getlocal("crazytank_notautotip"))
                        do return end
                    end
                end
            end
            
            local function rewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData.data.crazytank then
                        crazytankVoApi:formatData(sData.data.crazytank)
                        if sData.data.crazytank.active then
                            crazytankVoApi:updateActiveData(sData.data)
                        end
                    end
                    if self.mail and self.mail.reward and next(self.mail.reward) then
                        local rewardList = crazytankVoApi:FormatItem(self.mail.reward)
                        G_takeReward(rewardList, sData.data, true)
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                    end

                    emailVoApi:setFlag(self.mailType, 0)
                    emailVoApi:setIsReward(self.mailType, self.mail.eid)

                    if self.getRewardBtn then
                        self.getRewardBtn:setEnabled(false)
                        local lb = tolua.cast(self.getRewardBtn:getChildByTag(101), "CCLabelTTF")
                        lb:setString(getlocal("activity_hadReward"))
                    end
                    if self.mail.gift >= 1 and self.mail.isReward == 1 and self.deleteBtn then --奖励邮件已领取则可以删除
                        self.deleteBtn:setEnabled(true)
                    end
                end
            end
            socketHelper:mailReward(self.emailType, self.mail.eid, rewardCallback)
        end

    end, btnScale, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    if self.mail.isReward == 1 then
        self.getRewardBtn:setEnabled(false)
    end

    if self.mail and self.mail.reward then
        local rewardList = crazytankVoApi:FormatItem(self.mail.reward)
        local rw, rx = 60, 8
        local sx = G_getCenterSx(self.bgSize.width, rw, #rewardList, rx)
        for k, v in pairs(rewardList) do
            local icon = G_getItemIcon2(v, rw, true, self.layerNum,nil,{priority = -(self.layerNum - 1) * 20 - 5})
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(ccp(sx + (k - 1) * (rw + rx), 110))
            -- icon:setTouchPriority(-(self.layerNum - 0) * 20 - 4)
            self.bgLayer:addChild(icon)
        end
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankMailDetailDialog:getMailContentHeight()
    local msg = ""
    if self.mail and self.mail.content then
        if type(self.mail.content) == "table" and self.mail.content.content then
            msg = self.mail.content.content
        else
            msg = self.mail.content
        end
    end
    -- msg="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    while string.find(msg, "\\n") ~= nil do
        local startIdx, endIdx = string.find(msg, "\\n")
        msg = string.sub(msg, 1, startIdx - 1) .. "\n"..string.sub(msg, endIdx + 1)
    end

    local isHasUrl = false
    self.msgStr = ""
    self.messageTb = {}
    if (tostring(self.mail.sender) == "0" or tostring(self.mail.sender) == "1" or tostring(self.mail.sender) == "2") then
        local strLen = string.len(msg)
        local wz = msg
        local endMsg = ""
        while string.find(wz, "#(.-)#") ~= nil do
            isHasUrl = true
            local startIdx, endIdx = string.find(wz, "#(.-)#")

            local firstStr = ""
            local endStr = ""
            if startIdx > 1 then
                firstStr = string.sub(wz, 1, startIdx - 1)
            end
            if endIdx < strLen then
                endStr = string.sub(wz, endIdx + 1)
            end
            if endIdx - startIdx > 1 then
                local newKey = string.sub(wz, startIdx + 1, endIdx - 1)
                table.insert(self.messageTb, {firstStr, 0})
                table.insert(self.messageTb, {newKey, 1})
            end
            wz = endStr
            endMsg = endStr
        end
        if endMsg and endMsg ~= "" then
            table.insert(self.messageTb, {endMsg, 0})
        end
    end

    local height1 = 0
    if isHasUrl == true and self.messageTb and SizeOfTable(self.messageTb) > 0 then
        for k, v in pairs(self.messageTb) do
            local msgStr = v[1]
            local isUrl = v[2]
            if isUrl and isUrl == 1 then
                local function jumpToHandler()
                end
                local contentLabel = GetTTFLabelWrap(msgStr, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                local meunItem = CCMenuItemLabel:create(contentLabel)
                height1 = height1 + meunItem:getContentSize().height
            else
                local contentLabel = GetTTFLabelWrap(msgStr, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                height1 = height1 + contentLabel:getContentSize().height
            end
        end
    else
        local contentLabel = GetTTFLabelWrap(msg, self.descFontSize, CCSizeMake(self.descFontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        height1 = contentLabel:getContentSize().height
        self.msgStr = msg
    end

    self.cellHeight = height1 + 400

    return self.cellHeight
end

function crazytankMailDetailDialog:dispose()
    self.messageTb = {}
    self.cellHeight = 0
    G_rp("public/crazytank/crazypet_imgs")
end

return crazytankMailDetailDialog
