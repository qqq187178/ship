acFqdzzTab1 = commonDialog:new()

function acFqdzzTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    
    return nc
end

function acFqdzzTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acFqdzzVoApi:getAcVo()
    self.vStr=""
    if acVo.appear>1 then
        self.vStr=acVo.appear
    end
    self:initView()
    self:initTableView()
    
    self:updateUI()
    return self.bgLayer
end

function acFqdzzTab1:initView()
    local acVo = acFqdzzVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    if acVo.isNewUI then
        local bkg
        local lbType = 4
        local descWidth, descH, descX = 400, 120, 145
        if (acVo.appear == 5) or (acVo.appear == 6) then
            bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10),"acFqdzz_v5_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
        elseif acVo.appear == 7 then
            bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10),"acFqdzz_v7_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
        elseif acVo.appear == 8 then
            lbType = 3
            descWidth = 340
            descH = 80
            descX = 292
            bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80),"acFqdzz_v8_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
        else
            bkg = G_addSp_noPlist(self.bgLayer, "public/acFqdzz_v2_tab1_bkg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10), {anchorCcp=ccp(0.5,1)})
        end
        self.topBanner = bkg
        local bkgW=bkg:getContentSize().width
        local bkgH=bkg:getContentSize().height

        local timeLb1,timeLb2 = G_addAcTime(bkg, acVo.st, acVo.acEt-24*3600, ccp(320, bkgH - 20), {anchorCcp=ccp(0.5,0.5), type=lbType, fsize=G_t21,fColor=ccc3(255,255,255)})
        local descView = G_addLabelView(bkg, self.layerNum, ccp(descX, 5), CCSizeMake(descWidth, descH), getlocal("activity_fqdzz"..self.vStr.."_tab1_desc"), {fontsize=20, touchNum=4})
        local infoBtn, infoMenu = G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 25), 3, "activity_fqdzz"..self.vStr.."_tab1_notice",{touchNum=5})

        if acVo.appear == 8 then
            timeLb1:setAnchorPoint(ccp(1, 1))
            timeLb1:setPosition(ccp(G_getW(bkg)-70, G_getH(bkg)-80))
            timeLb1:setColor(G_subTitleColor)
            timeLb2:setAnchorPoint(ccp(1, 1))
            timeLb2:setPosition(ccp(timeLb1:getPositionX(), timeLb1:getPositionY()-G_getH(timeLb1)-2))

            infoMenu:setPosition(ccp(G_getW(bkg)-36, timeLb1:getPositionY()-G_getH(timeLb1)))
        end
    else
        local bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80),"acFqdzz_v"..self.vStr.."_tab1_bkg.png", {anchorCcp=ccp(0.5,1)})
        local bkgW=bkg:getContentSize().width
        local bkgH=bkg:getContentSize().height
        -- 描述
        local descPos = ccp(260, 35)
        local descH = 60
        local descWidth = bkgW-descPos.x-20
        local descView = G_addLabelView(bkg, self.layerNum, descPos, CCSizeMake(descWidth, descH), getlocal("activity_fqdzz"..self.vStr.."_tab1_desc"), {fontsize=20, touchNum=4})
        -- 时间
        local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt-24*3600)
        local time1 = G_addLb(bkg,ccp(bkgW-70,bkgH-80), getlocal("activity_timeLabel"),20,{anchorCcp=ccp(1,1), childNum=2})
        time1:setColor(ccc3(183, 247, 255))
        local timeLabel = G_addLb(bkg,ccp(time1:getPositionX(), time1:getPositionY()-G_getH(time1)-5),timeStr,20,{anchorCcp=ccp(1,1), childNum=2})
    
        -- i
        G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 104), 3, "activity_fqdzz"..self.vStr.."_tab1_notice",{touchNum=5})
        self.topBanner = bkg
    end

    

    
    ----------------------------------------------
    
    local function leftBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        local function getRewardCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "listBtnCallback")
            if ret == true then
                acVo:updateSpecialData(sData.data.fqdzz)
                
                local function smallDialogCallback()
                    self:updateUI()
                end
                
                local td = acFqdzzRewardInfoDialog:new()
                td:init(sData.data.report, self.layerNum + 1, smallDialogCallback)
            end
        end
        socketHelper:fqdzz_getdetails(getRewardCallback)
    end
    
    local leftBtnItem = nil
    if acVo.appear >= 4 then
        leftBtnItem = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", leftBtnCallback, nil, getlocal("activity_fqdzz_reward_info"), 22)
        leftBtnItem:setPosition(192, 56)
    else
        leftBtnItem = GetButtonItem6("adj_icon_rewardPreview.png", leftBtnCallback)
        leftBtnItem:setPosition(G_VisibleSizeWidth-35, G_VisibleSizeHeight-310)
    end
    local leftBtnMenu = CCMenu:createWithItem(leftBtnItem);
    leftBtnMenu:setPosition(0,0)
    leftBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 10);
    self.bgLayer:addChild(leftBtnMenu)
    
    local function rightBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(acVo.tomato <= 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_tab1_no_reward"), 30)
            return
        end
        
        local function getRewardCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "listBtnCallback")
            if ret == true then
                acVo:updateSpecialData(sData.data.fqdzz)
                FormatItem2(sData.data.fqdzz.reward, true, true)
                acVo.tomato = 0
                self:updateUI()
            end
        end
        socketHelper:fqdzz_areward(getRewardCallback)
    end
    local rightBtnItem = nil
    if (acVo.appear >= 4) then
        rightBtnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", rightBtnCallback, nil, getlocal("activity_fqdzz_one_key_reward"), G_getLS(22,16))
        rightBtnItem:setPosition(G_VisibleSizeWidth - 192, 50)
    else
        rightBtnItem = GetButtonItem6("newUI_btn4.png", rightBtnCallback, getlocal("activity_fqdzz_one_key_reward"), G_getLS(22,16))
        rightBtnItem:setPosition(G_VisibleSizeWidth/2,50)
    end
    local rightBtnMenu = CCMenu:createWithItem(rightBtnItem);
    rightBtnMenu:setPosition(0,0)
    rightBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 10);
    self.bgLayer:addChild(rightBtnMenu)

    local function touch()
        return
    end

    local forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
    forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
    forbidLayer:setContentSize(CCSizeMake(G_SW,100))
    forbidLayer:setOpacity(0)
    forbidLayer:setAnchorPoint(ccp(0.5,0))
    forbidLayer:setPosition(ccp(G_SW/2,0))
    self.bgLayer:addChild(forbidLayer,20);
    
    local tomatoNumBgSp = CCSprite:createWithSpriteFrameName("acFqdzz_item_icon"..self.vStr..".png")
    tomatoNumBgSp:setAnchorPoint(ccp(1, 0.5))
    tomatoNumBgSp:setPosition(ccp(rightBtnItem:getPositionX(), rightBtnItem:getPositionY()+40))
    self.bgLayer:addChild(tomatoNumBgSp, 1)
    tomatoNumBgSp:setScale(40 / tomatoNumBgSp:getContentSize().width)
    self.tomatoNumBgSp = tomatoNumBgSp
    
    local tomatoNumLb = GetTTFLabel(acVo.tomato, G_t5)
    tomatoNumLb:setAnchorPoint(ccp(0, 0.5))
    tomatoNumLb:setPosition(ccp(rightBtnItem:getPositionX()+2, rightBtnItem:getPositionY()+40))
    self.bgLayer:addChild(tomatoNumLb, 1)
    self.tomatoNumLb = tomatoNumLb
    -----------------------------------------------------
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 190))
    maskBkg:setAnchorPoint(ccp(0, 0))
    maskBkg:setPosition(ccp(9999, 20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg, 30)
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    maskBkg:setIsSallow(true)
    self.maskBkg = maskBkg
    
    local maskLb = GetTTFLabel(getlocal("activity_over"), 30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
    maskBkg:addChild(maskLb)
end

function acFqdzzTab1:initTableView()
    local tvY = 100
    local acVo = acFqdzzVoApi:getAcVo()
    local function callBack(...)
        -- if acVo.isNewUI then
        --     return self:eventHandler2(...)
        -- else
        --     return self:eventHandler(...)
        -- end

        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    if (acVo.appear == 5) or (acVo.appear == 6) then
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 530), nil)
    elseif acVo.appear == 7 then
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 530), nil)
    elseif self.topBanner then
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.topBanner:getPositionY() - G_getH(self.topBanner) - tvY - 3), nil)
    else
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth-14, G_VisibleSizeHeight - 460), nil)
    end
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(7, tvY))
    if (acVo.appear >= 4) then
        self.tv:setPosition(ccp(0, tvY))
    end
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)
end

function acFqdzzTab1:eventHandler2(handler, fn, idx, cel)
    local cellHeight = 150
    if fn == "numberOfCellsInTableView" then
        local acVo = acFqdzzVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie
        
        local acVo = acFqdzzVoApi:getAcVo()
        local listData = acVo.taskList[idx + 1]

        if (acVo.appear == 5) or (acVo.appear == 6) then
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acSuperEquipLimit_cell.png",CCRect(25, 25, 5, 5),function()end)
            backSprie:setContentSize(CCSizeMake(G_SW,173))
            backSprie:setAnchorPoint(ccp(0,1))
            backSprie:setPosition(ccp(0,cellHeight))
            cell:addChild(backSprie)
            G_addSp(backSprie, ccp(0,G_getH(backSprie)), "ac_yxrq_task_titleBg.png", {anchorCcp=ccp(0,1)})
        elseif acVo.appear == 7 or acVo.appear == 8 then
            -- backSprie = G_addSp(cell, ccp(10,cellHeight), "acFqdzz_v"..self.vStr.."_task_list_bg.png", {anchorCcp=ccp(0,1)})
            backSprie = G_addScale9Sp(cell,ccp(G_SW/2, cellHeight),"acFqdzz_v"..self.vStr.."_task_list_bg.png",CCRect(311,60,1,1),CCSizeMake(620,cellHeight-5),{anchorCcp=ccp(0.5, 1),childNum=0})
        else
            backSprie = G_addScale9Sp(cell,ccp(G_SW/2, cellHeight),"bagItemBg2.png",CCRect(311,120,1,1),CCSizeMake(G_SW-15,cellHeight-5),{anchorCcp=ccp(0.5, 1),childNum=0})
        end
        
        local jumpMap = {gs = "gb", gb = "gb", fs = "pp", pp = "pp", pe = "pp", cn = "cn", cj = "pp"}
        local str = jumpMap[listData.type]
        local curNum=acVo.tk[idx + 1][3] + acVo.tk[idx + 1][1] * listData.num
        local maxNum=listData.num
        curNum = curNum>9999 and FormatNumber(curNum) or curNum
        maxNum = maxNum>9999 and FormatNumber(maxNum) or maxNum
        local strDesc = getlocal("activity_fqdzz_list_"..listData.type, {curNum, maxNum}) .. " ("..getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {listData.score}) .. ")"
        G_addWrapLb(backSprie, ccp(20, cellHeight-25), strDesc, G_getLS(22,18), G_SW-60, {anchorCcp=ccp(0, 0.5),  lbType="left"})--fColor=G_orangeBtnColor,
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local oneAward, allReward = {}, {}
        if(listData.r)then
            oneAward = FormatItem(listData.r, _, true)
        end
        if(listData.tr)then
            allReward = FormatItem(listData.tr, _, true)
        end
        
        if(next(oneAward) ~= nil) then
            
            for j = 1, #oneAward do
                local icon, iconScale = G_getItemIcon(oneAward[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(18 + (j - 1) * 90, 55))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(oneAward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
                if(next(oneAward) ~= nil and next(allReward) ~= nil)then
                    if (acVo.appear == 5) or (acVo.appear == 6) then
                        icon:setPosition(ccp(18 + (j - 1) * 90, 55))
                    elseif acVo.appear == 7 then
                        icon:setPosition(ccp(18 + (j - 1) * 90, 55))
                    end
                end
            end
        elseif(next(allReward) ~= nil)then
            
            for j = 1, #allReward do
                local icon, iconScale = G_getItemIcon(allReward[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(18 + (j - 1) * 90, 55))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(allReward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
        end

        if(next(oneAward) ~= nil and next(allReward) ~= nil)then
            if (acVo.appear == 5) or (acVo.appear == 6) then
                G_addLb(backSprie, ccp((18 + (#oneAward + #allReward - 1) * 90)/2, G_getH(backSprie)-40), getlocal("activity_fqdzz5_pRd"), 20, {anchorCcp=ccp(0.5,1),fColor=G_ColorYellowPro})
                G_addSp(backSprie, ccp((18 + (#oneAward + #allReward - 1) * 90)+7, G_getH(backSprie)/2-20), "acFqdzz_sp_v5.png", {anchorCcp=ccp(0.5,0.5)})
                G_addItem(backSprie, self.layerNum, ccp((18 + (#oneAward + #allReward - 1) * 90)+10+10, 55), 80, allReward[1], {anchorCcp=ccp(0,0.5),isShowNum=true})
                G_addLb(backSprie, ccp((18 + (#oneAward + #allReward - 1) * 90)+10+10+40, G_getH(backSprie)-40), getlocal("activity_fqdzz5_aRd"), 20, {anchorCcp=ccp(0.5,1),fColor=G_ColorYellowPro})
            elseif acVo.appear == 7 then
                G_addItem(backSprie, self.layerNum, ccp(backSprie:getContentSize().width  - 80, 20), 40, allReward[1], {anchorCcp=ccp(0,0.5),isNoBg = true, isShowNum=false})
                G_addLb(backSprie, ccp(backSprie:getContentSize().width  - 100, 20), getlocal("activity_fqdzz5_aRd"), 20, {anchorCcp=ccp(1,0.5),fColor=G_ColorYellowPro})
            else
                local numLb=G_addLb(backSprie, ccp(backSprie:getContentSize().width-20,20), "x"..allReward[1].num, 20, {anchorCcp=ccp(1,0.5)})
                local sp=G_addSp(backSprie, ccp(numLb:getPositionX()-numLb:getContentSize().width, numLb:getPositionY()), allReward[1].pic, {anchorCcp=ccp(1,0.5), scale=0.4})
                G_addLb(backSprie, ccp(sp:getPositionX()-sp:getContentSize().width*0.4, numLb:getPositionY()), getlocal("activity_fqdzz_share_can_get"), 20, {anchorCcp=ccp(1,0.5)})
            end
            
        end
        
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(acVo.tk[idx + 1][1] > 0)then -- 可领取
            btnStr = getlocal("activity_fqdzz_get", {acVo.tk[idx + 1][1]})
            btnType = 2
        elseif(listData.limit ~= 0 and acVo.tk[idx + 1][2] >= listData.limit)then -- 有完成限制且已经全部完成
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        if(listData.limit > 0)then
            local processLb = GetTTFLabel(acVo.tk[idx + 1][2] .. "/" .. listData.limit, G_t5)
            processLb:setAnchorPoint(ccp(0.5, 0.5))
            processLb:setPosition(G_SW-100, 100)
            backSprie:addChild(processLb, 1)
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_goToDialog(str, self.layerNum + 1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        local oldNum = acVo.tk[idx + 1][2]
                        acVo:updateSpecialData(sData.data.fqdzz)
                        FormatItem2(sData.data.fqdzz.reward, true, true)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {listData.score * (acVo.tk[idx + 1][2] - oldNum)}), 30)
                        self:updateUI()
                    end
                end
                socketHelper:fqdzz_treward(idx + 1, getRewardCallback)
            end
        end
        local btnItem
        if (acVo.appear == 5) or (acVo.appear == 6) or (acVo.appear == 7) then
            if(btnType == 1)then
                btnItem = GetButtonItem("newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", listBtnCallback, nil, " ", G_t8)
            else
                btnItem = GetButtonItem("newUI_btn3.png", "newUI_btn3.png", "newUI_btn3.png", listBtnCallback, nil, " ", G_t8)
            end
        else
            if(btnType == 1)then
                btnItem = GetButtonItem6("newUI_btn5.png", listBtnCallback)
            else
                btnItem = GetButtonItem6("newUI_btn6.png", listBtnCallback)
            end
        end
        -- btnItem:setScaleX(140 / btnItem:getContentSize().width)
        -- btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(G_SW-100, 60))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(G_SW-100, 60)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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

function acFqdzzTab1:eventHandler(handler, fn, idx, cel)
    local cellHeight = 155
    if fn == "numberOfCellsInTableView" then
        local acVo = acFqdzzVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        
        local acVo = acFqdzzVoApi:getAcVo()
        local listData = acVo.taskList[idx + 1]

        -- 背景
        local backSprie
        if (acVo.appear == 5) or (acVo.appear == 6) then
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acSuperEquipLimit_cell.png",CCRect(25, 25, 5, 5),function()end)
            backSprie:setContentSize(CCSizeMake(G_SW,173))
            backSprie:setAnchorPoint(ccp(0,1))
            backSprie:setPosition(ccp(0,cellHeight))
            cell:addChild(backSprie)
            G_addSp(backSprie, ccp(0,G_getH(backSprie)), "ac_yxrq_task_titleBg.png", {anchorCcp=ccp(0,1)})
        elseif acVo.appear == 7 or acVo.appear == 8 then
            -- backSprie = G_addSp(cell, ccp(10,cellHeight), "acFqdzz_v"..self.vStr.."_task_list_bg.png", {anchorCcp=ccp(0,1)})
            backSprie = G_addScale9Sp(cell,ccp(G_SW/2, cellHeight),"acFqdzz_v"..self.vStr.."_task_list_bg.png",CCRect(311,60,1,1),CCSizeMake(620,cellHeight-5),{anchorCcp=ccp(0.5, 1),childNum=0})
        else
            backSprie = G_addScale9Sp(cell,ccp(G_SW/2, cellHeight),"bagItemBg2.png",CCRect(311,120,1,1),CCSizeMake(G_SW-15,cellHeight-5),{anchorCcp=ccp(0.5, 1),childNum=0})
            G_addSp(backSprie, ccp(3,G_getH(backSprie)-4), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,1), childNum=0})
        end
        local bkgH = G_getH(backSprie)
        local bkgW = G_getH(backSprie)
        
        -- 任务描述
        local jumpMap = {gs = "gb", gb = "gb", fs = "pp", pp = "pp", pe = "pp", cn = "cn", cj = "pp"}
        local str = jumpMap[listData.type]
        local curNum=acVo.tk[idx + 1][3] + acVo.tk[idx + 1][1] * listData.num
        local maxNum=listData.num
        curNum = curNum>9999 and FormatNumber(curNum) or curNum
        maxNum = maxNum>9999 and FormatNumber(maxNum) or maxNum
        local strDesc = getlocal("activity_fqdzz_list_"..listData.type, {curNum, maxNum}) .. " ("..getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {listData.score}) .. ")"
        local descLb = G_addWrapLb(backSprie, ccp(20, bkgH-22), strDesc, G_getLS(22,18), G_SW-60, {anchorCcp=ccp(0, 0.5),  lbType="left", childNum=2})

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local oneAward, allReward = {}, {}
        if(listData.r)then
            oneAward = FormatItem(listData.r, _, true)
        end
        if(listData.tr)then
            allReward = FormatItem(listData.tr, _, true)
        end
        local rLbY = bkgH-50
        local iconSize = 80
        local iconInterval = 95
        if(next(oneAward) ~= nil and next(allReward) ~= nil)then
            local iconY = 6+iconSize/2

            local oneRewardLb = GetTTFLabel(getlocal("activity_fqdzz_one_reward"), G_getLS(20,16))
            oneRewardLb:setAnchorPoint(ccp(0.5, 0.5))
            oneRewardLb:setPosition(ccp(156, rLbY))
            oneRewardLb:setColor(ccc3(101, 227, 254))
            backSprie:addChild(oneRewardLb)
            

            for j = 1, #oneAward do
                local icon, iconScale = G_getItemIcon(oneAward[j], iconSize, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(18 + (j - 1) * iconInterval, iconY))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(oneAward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
            
            local lineSp = CCSprite:createWithSpriteFrameName("acFqdzz_line1.png")
            lineSp:setPosition(ccp(318, iconY))
            lineSp:setAnchorPoint(ccp(0.5, 0.5))
            lineSp:setScaleY(94/G_getH(lineSp))
            backSprie:addChild(lineSp, 1)
            
            local allRewardLb = GetTTFLabel(getlocal("activity_fqdzz_all_reward"), G_getLS(20,16))
            allRewardLb:setAnchorPoint(ccp(0.5, 0.5))
            allRewardLb:setPosition(ccp(380, rLbY))
            allRewardLb:setColor(ccc3(101, 227, 254))
            backSprie:addChild(allRewardLb)
            
            for j = 1, #allReward do
                local icon, iconScale = G_getItemIcon(allReward[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(340 + (j - 1) * iconInterval, iconY))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(allReward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
        elseif(next(oneAward) ~= nil) then
            -- local oneRewardLb = GetTTFLabel(getlocal("activity_fqdzz_one_reward"), G_t17)
            -- oneRewardLb:setAnchorPoint(ccp(0.5, 0.5))
            -- oneRewardLb:setPosition(ccp(105, 126))
            -- backSprie:addChild(oneRewardLb)
            
            for j = 1, #oneAward do
                local icon, iconScale = G_getItemIcon(oneAward[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(18 + (j - 1) * iconInterval, 57))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(oneAward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
        elseif(next(allReward) ~= nil)then
            -- local oneRewardLb = GetTTFLabel(getlocal("activity_fqdzz_all_reward"), G_t17)
            -- oneRewardLb:setAnchorPoint(ccp(0.5, 0.5))
            -- oneRewardLb:setPosition(ccp(105, 126))
            -- backSprie:addChild(oneRewardLb)
            
            for j = 1, #allReward do
                local icon, iconScale = G_getItemIcon(allReward[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(18 + (j - 1) * iconInterval, 57))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(allReward[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
        end
        
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(acVo.tk[idx + 1][1] > 0)then -- 可领取
            btnStr = getlocal("activity_fqdzz_get", {acVo.tk[idx + 1][1]})
            btnType = 2
        elseif(listData.limit ~= 0 and acVo.tk[idx + 1][2] >= listData.limit)then -- 有完成限制且已经全部完成
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        -- local secondNum = acVo.tk[idx + 1][1] + acVo.tk[idx + 1][2]
        -- if(listData.limit > 0)then
        --     secondNum = listData.limit
        -- end
        -- local processLb = GetTTFLabel(acVo.tk[idx + 1][2] .. "/" .. secondNum, G_t5)
        -- processLb:setAnchorPoint(ccp(0.5, 0.5))
        -- processLb:setPosition(490, 110)
        -- backSprie:addChild(processLb, 1)
        
        if(listData.limit > 0)then
            local processLb = GetTTFLabel(acVo.tk[idx + 1][2] .. "/" .. listData.limit, G_t5)
            processLb:setAnchorPoint(ccp(0.5, 0.5))
            processLb:setPosition(540, 85)
            backSprie:addChild(processLb, 1)
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_goToDialog(str, self.layerNum + 1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        local oldNum = acVo.tk[idx + 1][2]
                        acVo:updateSpecialData(sData.data.fqdzz)
                        FormatItem2(sData.data.fqdzz.reward, true, true)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {listData.score * (acVo.tk[idx + 1][2] - oldNum)}), 30)
                        self:updateUI()
                    end
                end
                socketHelper:fqdzz_treward(idx + 1, getRewardCallback)
            end
        end
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem6("newUI_btn5.png", listBtnCallback)
        else
            btnItem = GetButtonItem6("newUI_btn6.png", listBtnCallback)
        end
        -- btnItem:setScaleX(140 / btnItem:getContentSize().width)
        -- btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(540, 42))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 18))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(540, 42)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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

function acFqdzzTab1:updateUI()
    local acVo = acFqdzzVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    self.tomatoNumLb:setString(acVo.tomato)
    if(acVo.tomato > 0)then
        self.tomatoNumLb:setVisible(true)
        self.tomatoNumBgSp:setVisible(true)
    else
        self.tomatoNumLb:setVisible(false)
        self.tomatoNumBgSp:setVisible(false)
    end
    
    local isStop = acFqdzzVoApi:isOver()
    if isStop == true then
        self.maskBkg:setPosition(ccp(0, 20))
    else
        self.maskBkg:setPosition(ccp(9999, 20))
    end
end

function acFqdzzTab1:tick()
    local acVo = acFqdzzVoApi:getAcVo()
    if(G_getWeeTs(base.serverTime) ~= acVo.t)then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fqdzz then
                acFqdzzVoApi:updateData(sData.data.fqdzz)
                self:updateUI()
            end
        end
        socketHelper:fqdzz_refresh(realSwitchSubTab)
        acVo.t = G_getWeeTs(base.serverTime)
    end
end

function acFqdzzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

-------------------------------------------------------------------
acFqdzzRewardInfoDialog = smallDialog:new()

function acFqdzzRewardInfoDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acFqdzzRewardInfoDialog:init(info, layerNum, callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(532, 666)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local acVo = acFqdzzVoApi:getAcVo()
    self.vStr=""
    if acVo.appear>1 then
        self.vStr=acVo.appear
    end
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    self.info = info
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("activity_fqdzz_reward_info"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 23))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local nameTitleLb = GetTTFLabel(getlocal("activity_fqdzz_reward_info_name"), G_t4)
    nameTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(nameTitleLb)
    nameTitleLb:setColor(G_ColorWhite)
    nameTitleLb:setPosition(ccp(160, visibleSizeHeight - 94))
    
    local numTitleLb = GetTTFLabel(getlocal("activity_fqdzz_reward_info_num"), G_t4)
    numTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(numTitleLb)
    numTitleLb:setColor(G_ColorWhite)
    numTitleLb:setPosition(ccp(385, visibleSizeHeight - 94))
    
    ---------------------------------------------------
    local acVo = acFqdzzVoApi:getAcVo()
    local function rightBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(acVo.tomato <= 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_tab1_no_reward"), 30)
            return
        end
        
        local function getRewardCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "fqdzz_areward")
            if ret == true then
                acVo:updateSpecialData(sData.data.fqdzz)
                FormatItem2(sData.data.fqdzz.reward, true, true)
                acVo.tomato = 0
                callback()
                self:close()
            end
        end
        socketHelper:fqdzz_areward(getRewardCallback)
    end
    local rightBtnItem = GetButtonItem6("newUI_btn4.png", rightBtnCallback, getlocal("activity_fqdzz_one_key_reward"), 20)
    -- rightBtnItem:setScaleX(148 / rightBtnItem:getContentSize().width)
    -- rightBtnItem:setScaleY(64 / rightBtnItem:getContentSize().height)
    local rightBtnMenu = CCMenu:createWithItem(rightBtnItem);
    rightBtnMenu:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 610))
    rightBtnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(rightBtnMenu)
    
    local tomatoNumBgSp = CCSprite:createWithSpriteFrameName("acFqdzz_item_icon"..self.vStr..".png")
    tomatoNumBgSp:setAnchorPoint(ccp(1, 0.5))
    tomatoNumBgSp:setPosition(ccp(rightBtnMenu:getPositionX(), rightBtnMenu:getPositionY()+40))
    self.bgLayer:addChild(tomatoNumBgSp, 1)
    tomatoNumBgSp:setScale(40 / tomatoNumBgSp:getContentSize().width)
    self.tomatoNumBgSp = tomatoNumBgSp
    
    local tomatoNumLb = GetTTFLabel(acVo.tomato, G_t5)
    tomatoNumLb:setAnchorPoint(ccp(0, 0.5))
    tomatoNumLb:setPosition(ccp(rightBtnMenu:getPositionX()+2, rightBtnMenu:getPositionY()+40))
    self.bgLayer:addChild(tomatoNumLb, 1)
    self.tomatoNumLb = tomatoNumLb
    
    if(acVo.tomato > 0)then
        self.tomatoNumLb:setVisible(true)
        self.tomatoNumBgSp:setVisible(true)
    else
        self.tomatoNumLb:setVisible(false)
        self.tomatoNumBgSp:setVisible(false)
    end
    ---------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(532, 430), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 110))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    if(next(self.info) == nil)then
        local noShareLb = GetTTFLabel(getlocal("activity_fqdzz"..self.vStr.."_no_share"), G_t5)
        noShareLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(noShareLb)
        noShareLb:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight / 2))
    end
end

function acFqdzzRewardInfoDialog:eventHandler(handler, fn, idx, cel)
    local cellHeight = 80
    if fn == "numberOfCellsInTableView" then
        return #self.info
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 50, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local idxLb = GetTTFLabel(idx + 1, 18)
        idxLb:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(idxLb)
        idxLb:setPosition(ccp(44, cellHeight / 2))
        
        local nameLb = GetTTFLabel(self.info[idx + 1][2], 18)
        nameLb:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(nameLb)
        nameLb:setPosition(ccp(160, cellHeight / 2))
        
        local reward = {}
        for k, v in pairs(self.info[idx + 1][3]) do
            local item = FormatItem(v)
            table.insert(reward, item[1])
        end
        local rewardStr = getlocal("activity_fqdzz_reward_info_desc1", {reward[1].num, reward[1].name})
        if(#reward > 1)then
            rewardStr = getlocal("activity_fqdzz_reward_info_desc2", {reward[1].num, reward[1].name, reward[2].num, reward[2].name})
        end
        local numLb = GetTTFLabelWrap(rewardStr, G_getLS(18,16), CCSizeMake(240, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        numLb:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(numLb)
        numLb:setPosition(ccp(270, cellHeight / 2))
        
        local lineSp = CCSprite:createWithSpriteFrameName("acFqdzz_line.png")
        lineSp:setPosition(ccp(532 / 2, cellHeight))
        lineSp:setAnchorPoint(ccp(0.5, 0.5))
        lineSp:setScaleX(480 / lineSp:getContentSize().width)
        cell:addChild(lineSp, 1)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end
