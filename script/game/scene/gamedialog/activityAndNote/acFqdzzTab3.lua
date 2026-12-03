acFqdzzTab3 = commonDialog:new()

function acFqdzzTab3:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1

    G_ap("public/acBbw/acBbwImages2021")

    
    return nc
end

function acFqdzzTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self.lbXTb = {58, 200, 470}
    
    local acVo = acFqdzzVoApi:getAcVo()
    self.vStr=""
    if acVo.appear>1 then
        self.vStr=acVo.appear
    end
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acFqdzzTab3:initView()
    local acVo = acFqdzzVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function bgClick(...)
    end
    local backSprite
    local descWidth, descH, descX, descY = 520, 65, G_VisibleSizeHeight - 275 - 10
    if (acVo.appear == 5) or (acVo.appear == 6) then
        backSprite = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10),"acFqdzz_v5_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
    elseif acVo.appear == 7 then
        backSprite = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10),"acFqdzz_v7_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
    elseif acVo.appear == 8 then
        descWidth = 340
        descH = 80
        descX = 292
        descY = G_VisibleSizeHeight - 315
        backSprite = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80),"acFqdzz_v8_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
    else
        backSprite = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80),"acFqdzz_v"..self.vStr.."_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
        descX = 260
        descY = G_VisibleSizeHeight - 290
        descWidth = G_SW - descX - 20
        descH = 60
    end
    self.topBkg = backSprite
    
    
    local acVo = acFqdzzVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.acEt-24*3600, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("ac_jtzg_lab4"), G_t21)
    messageLabel:setAnchorPoint(ccp(1, 1))
    messageLabel:setPosition(ccp(G_SW-70, G_SH-160))
    messageLabel:setColor(G_subTitleColor)
    if acVo.appear == 4 then
        messageLabel:setColor(ccc3(183, 247, 255))
    end
    self.bgLayer:addChild(messageLabel,10)

    local timeLb2 = G_addLb(self.bgLayer, ccp(messageLabel:getPositionX(), messageLabel:getPositionY()-G_getH(messageLabel)-2), timeStr, 22, {anchorCcp=ccp(1, 1), childNum=10})
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(descWidth, descH), getlocal("activity_fqdzz"..self.vStr.."_tab3_desc", {acVo.rLimit}), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv,9)
    desTv:setPosition(ccp(descX, descY))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_fqdzz_tab3_notice3"), " ", getlocal("activity_fqdzz_tab3_notice2"), " ", getlocal("activity_fqdzz"..self.vStr.."_tab3_notice1", {acVo.rLimit}), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_SW-36, messageLabel:getPositionY()-G_getH(messageLabel)))
    self.bgLayer:addChild(menuDesc,9)

    ----------------------------------------------

    -- 自己排行信息的底
    G_addSp(self.bgLayer, ccp(G_SW/2, 5), "acFqdzz_selfRankBg.png", {anchorCcp=ccp(0.5, 0), childNum=0})
    
    local rankLb = GetTTFLabel(getlocal("activity_fqdzz_rank", {getlocal("activity_fqdzz_not_in_rank")}), G_getLS(G_t5,16))
    rankLb:setAnchorPoint(ccp(0, 0.5))
    rankLb:setPosition(ccp(30, 80))
    rankLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(rankLb, 1)
    self.rankLb = rankLb
    
    local pointLb = GetTTFLabel(getlocal("activity_fqdzz"..self.vStr.."_point", {acVo.score}), G_getLS(G_t5,16))
    pointLb:setAnchorPoint(ccp(0, 0.5))
    pointLb:setPosition(ccp(30, 38))
    pointLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(pointLb, 1)
    self.pointLb = pointLb
    
    local function leftBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fqdzz then
                acVo:updateData(sData.data.fqdzz)
                
                self:updateUI()
            end
        end
        socketHelper:fqdzz_rankingList(allianceVoApi:getSelfAlliance().aid, realSwitchSubTab)
    end
    local leftBtnItem = GetButtonItem6("newUI_btn5.png", leftBtnCallback, getlocal("activity_fqdzz_refresh_rank"), G_getLS(22,16))
    -- leftBtnItem:setScaleX(138 / leftBtnItem:getContentSize().width)
    -- leftBtnItem:setScaleY(65 / leftBtnItem:getContentSize().height)
    local leftBtnMenu = CCMenu:createWithItem(leftBtnItem);
    leftBtnMenu:setPosition(ccp(390, 45))
    leftBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(leftBtnMenu, 1)
    
    local numLb = GetTTFLabel(getlocal("activity_fqdzz_num", {acVo.rt, acVo.rGetLimit}), G_t5)
    numLb:setAnchorPoint(ccp(0.5, 0.5))
    numLb:setPosition(ccp(546, 80))
    self.bgLayer:addChild(numLb, 1)
    self.numLb = numLb
    
    local function rightBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(acFqdzzVoApi:isOver() == false)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("receivereward_nostart"), 30)
            return
        end
        
        if(acVo.r == 1)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_hadReward"), 30)
            return
        end
        
        if(acVo.rt >= acVo.rGetLimit)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz_no_time"), 30)
            return
        end
        
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fqdzz then
                acVo:updateSpecialData(sData.data.fqdzz)
                FormatItem2(sData.data.fqdzz.reward, true, true)
                self:updateUI()
            end
        end
        socketHelper:fqdzz_rankingReward(acVo.myrank, realSwitchSubTab)
    end
    local rightBtnItem = GetButtonItem6("newUI_btn4.png", rightBtnCallback, getlocal("activity_fqdzz_get_rank_reward"), G_getLS(22,16))
    -- rightBtnItem:setScaleX(138 / rightBtnItem:getContentSize().width)
    -- rightBtnItem:setScaleY(65 / rightBtnItem:getContentSize().height)
    local rightBtnMenu = CCMenu:createWithItem(rightBtnItem);
    rightBtnMenu:setPosition(ccp(546, 45))
    rightBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(rightBtnMenu, 1)
end

function acFqdzzTab3:initTableView()
    local tvY = 120
    local tvH = G_SH-tvY-360
    if self.topBkg then
        tvH = self.topBkg:getPositionY()-G_getH(self.topBkg)-40 - tvY
    end
    local acVo = acFqdzzVoApi:getAcVo()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    
    if(next(acVo.rankingList) == nil)then
        local maskLb = GetTTFLabel(getlocal("activity_fqdzz_no_rank"), G_getLS(30,25))
        maskLb:setAnchorPoint(ccp(0.5, 0.5))
        maskLb:setColor(G_ColorRed)
        maskLb:setVisible(false)
        maskLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
        self.bgLayer:addChild(maskLb)
        maskLb:setTag(50000)
    end

    -- 标题栏
    local titleBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-328), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(G_SW-20,30), {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleY = titleBg:getPositionY()-G_getH(titleBg)/2
    local titleFontSize = G_getLS(20, 18)
    -- 排名
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[1], titleY), getlocal("alliance_scene_rank"), titleFontSize, 100 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    -- 军团
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[2], titleY), getlocal("alliance_list_scene_name"), titleFontSize, 200 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    -- 奖励
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[3], titleY), getlocal("award"), titleFontSize, 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})

end

function acFqdzzTab3:eventHandler(handler, fn, idx, cel)
    local cellHeight = 115
    if fn == "numberOfCellsInTableView" then
        local acVo = acFqdzzVoApi:getAcVo()
        -- return #acVo.rankingList
        return acVo.section[#acVo.section][2]
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 50, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local acVo = acFqdzzVoApi:getAcVo()
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local backSprie
        local cellIdx = idx + 1
        
        local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
        if idx >= 3 then
            bgStr = "ac_bbw_rank_bkg4.png"
        end
        backSprie = G_addSp(cell, ccp(G_SW/2, cellHeight), bgStr, {anchorCcp=ccp(0.5, 1), childNum=1})

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = G_getH(backSprie)
        
        -- 排名值
        local rankSpX = self.lbXTb[1]
        local rankSpY = bgHeight/2
        if cellIdx >= 1 and cellIdx <= 3 then
            local rankicon = "common_rank"..cellIdx.."Icon.png"
            local rankNumIcon = G_addSp(cell, ccp(rankSpX, backSprie:getPositionY()-bgHeight/2), rankicon, {anchorCcp=ccp(0.5, 0.5), childNum=2})
        else
            local numBg = G_addSp(cell, ccp(rankSpX, backSprie:getPositionY()-bgHeight/2), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
            G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
        end

        -- 军团名
        local nameLbText = "------"
        if acVo.rankingList[idx + 1] then
            nameLbText = acVo.rankingList[idx + 1][1] .. "-"..acVo.rankingList[idx + 1][4]
        end
        local nameLb = GetTTFLabelWrap(nameLbText, G_t5, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        nameLb:setPosition(self.lbXTb[2], cellHeight - 55)
        nameLb:setAnchorPoint(ccp(0.5, 0))
        nameLb:setColor(ccc3(183, 247, 255))
        cell:addChild(nameLb, 2)
        
        -- 积分值
        local rankPoint = "------"
        if acVo.rankingList[idx + 1] then
            rankPoint = acVo.rankingList[idx + 1][3]
        end
        local pointLb = GetTTFLabel(getlocal("activity_fqdzz"..self.vStr.."_point", {rankPoint}), G_t17)
        pointLb:setAnchorPoint(ccp(1, 0.5))
        pointLb:setPosition(ccp(bgWidth - 10, bgHeight - 17))
        pointLb:setColor(G_ColorWhite)
        backSprie:addChild(pointLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = {}
        for k, v in pairs(acVo.section) do
            if(idx + 1 >= v[1] and idx + 1 <= v[2])then
                award = FormatItem(acVo.rank[k],nil,true)
                
                local descLb = GetTTFLabel(getlocal("activity_fqdzz_tab3_all_reward"), G_t23)
                descLb:setAnchorPoint(ccp(0.5, 1))
                descLb:setPosition(ccp(self.lbXTb[2], cellHeight-57))
                descLb:setColor(ccc3(249, 213, 95))

                cell:addChild(descLb, 2)

                break
            end
        end
        if(next(award)==nil)then
            local descLb = GetTTFLabel(getlocal("activity_fqdzz_tab3_no_reward"), G_t23)
            descLb:setAnchorPoint(ccp(0.5, 1))
            descLb:setPosition(ccp(self.lbXTb[2], cellHeight-57))
            descLb:setColor(ccc3(249, 213, 95))
            cell:addChild(descLb, 2)
        end
        
        -- local award = {}
        -- if(acVo.rank[idx + 1])then
        --     award = FormatItem(acVo.rank[idx + 1])
            
        --     local descLb = GetTTFLabel(getlocal("activity_fqdzz_tab3_all_reward"), G_t23)
        --     descLb:setAnchorPoint(ccp(0.5, 0.5))
        --     descLb:setPosition(ccp(155, 55))
        --     backSprie:addChild(descLb)
        -- else
        --     local descLb = GetTTFLabel(getlocal("activity_fqdzz_tab3_no_reward"), G_t23)
        --     descLb:setAnchorPoint(ccp(0.5, 0.5))
        --     descLb:setPosition(ccp(155, 55))
        --     backSprie:addChild(descLb)
        -- end
        for j = 1, #award do
            local rInfo = award[#award - (j - 1)]
            local icon, iconScale = G_getItemIcon(rInfo, 60, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(1, 0.5))
            icon:setPosition(ccp(bgWidth - 10 - (j - 1) * 65, 40))
            backSprie:addChild(icon)

            if rInfo.type == "p" then
                G_showPropDetail2(rInfo.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
            end
            
            local numLabel = GetTTFLabel("x"..FormatNumber(rInfo.num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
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

function acFqdzzTab3:updateUI()
    local acVo = acFqdzzVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    self.rankLb:setString(getlocal("activity_fqdzz_rank", {acVo.myrank}))
    if(acVo.score < acVo.rLimit or acVo.myrank < 1)then
        self.rankLb:setString(getlocal("activity_fqdzz_rank", {getlocal("activity_fqdzz_not_in_rank")}))
    end
    self.pointLb:setString(getlocal("activity_fqdzz"..self.vStr.."_point", {acVo.score}))
    self.numLb:setString(getlocal("activity_fqdzz_num", {acVo.rt, acVo.rGetLimit}))
end

function acFqdzzTab3:dispose()
    G_rp("public/acBbw/acBbwImages2021")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
