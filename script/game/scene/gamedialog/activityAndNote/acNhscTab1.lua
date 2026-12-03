acNhscTab1 = commonDialog:new()

function acNhscTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNhscTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acNhscTab1:initTableView()    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 140 - 25))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    -- backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acNhscVoApi:getAcVo()
    -- local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    -- local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") ..timeStr, G_t21)
    -- messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    -- messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170 - 25))
    -- self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(500, 100), getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(67, G_VisibleSizeHeight - 250 - 25 + 5 - 5))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ",getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_notice3", {}), " ", getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_notice2"), " ", getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20))
    self.bgLayer:addChild(menuDesc, 1)
    ------------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 265 - 25 - 20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acNhscTab1:eventHandler(handler, fn, idx, cel)
    local cellHeight = 136
    local acVo = acNhscVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.tlist
    elseif fn == "tableCellSizeForIndex" then
        if(acVo.tlist[idx + 1][1] == 2 and acVo.tlist[idx + 1][2] == 1)then --签到
            return CCSizeMake(G_VisibleSizeWidth - 20, 160)
        end
        return CCSizeMake(G_VisibleSizeWidth - 20, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, cellHeight - 5))
        if(acVo.tlist[idx + 1][1] == 2 and acVo.tlist[idx + 1][2] == 1)then --签到
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, cellHeight + 25 - 5))
        end
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local cfg = acVo["taskList"..acVo.tlist[idx + 1][1]][acVo.tlist[idx + 1][2]]
        local user = acVo.tlist[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, cellHeight - 5))
        itemBg:setPosition(0, 5)
        if(user[2] == 1 and user[1] == 2)then
            itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acNhsc_bg.png", CCRect(80, 45, 1, 1), function () end)
            itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, cellHeight + 25 - 5))
            itemBg:setPosition(0, 15)
        end
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local award = FormatItem(cfg.r, true, true)
        if(user[1] == 1)then
            local picIcon = G_getItemIcon(award[1], 80, true, self.layerNum)
            picIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            picIcon:setAnchorPoint(ccp(0, 0.5))
            backSprie:addChild(picIcon)
            picIcon:setPosition(ccp(20, cellHeight / 2))
            
            local descLb = GetTTFLabelWrap(getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_task_"..cfg.type,{FormatNumber(cfg.num)}), G_t4, CCSizeMake(450, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0, 0.5))
            descLb:setPosition(ccp(120, cellHeight / 2))
            backSprie:addChild(descLb)
            descLb:setFontSize(18)
        else
            if(user[2] == 2 or user[2] == 3)then
                local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
                titleBg:setPosition(0, cellHeight)
                titleBg:setAnchorPoint(ccp(0, 1))
                backSprie:addChild(titleBg)
            end
            
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            
            for j = 1, #award do
                local icon, iconScale = G_getItemIcon(award[j], 65, true, self.layerNum, checkTvScroll)
                if(user[2] == 1)then -- 签到
                    icon, iconScale = G_getItemIcon(award[j], 90, true, self.layerNum, checkTvScroll)
                end
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(15 + (j - 1) * 70, 50))
                backSprie:addChild(icon)
                if(user[2] == 1)then
                    icon:setPosition(ccp(15 + (j - 1) * 70 + 40, 75))
                end
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
            
            local btnType = 1 --1不可 2可 3已
            local descStr, subStr, btnStr = "", "", ""
            if(user[2] == 1)then -- 签到
                descStr = getlocal("activity_monthlysign_free_2")
                subStr = nil
                if(G_isToday(user[3]) == false)then -- 未签到
                    btnType = 2
                    btnStr = getlocal("signBtn")
                else
                    btnType = 3
                    btnStr = getlocal("activity_sdrl_tab1_signed_btn")
                end
            elseif(user[2] == 2)then -- 购买礼包
                descStr = getlocal("activity_v" .. acVo.appear .. "_nhsc_tab1_gift_box", {user[3], cfg.limit})
                subStr = getlocal("daily_award_tip_3", {cfg.num})
                btnStr = getlocal("buy")
                if(user[3] < cfg.limit)then
                    btnType = 2
                end
            elseif(user[2] == 3)then
                descStr = getlocal("activity_sdrl_tab1_task_3", {user[5], cfg.num})
                subStr = getlocal("activity_sdrl_tab1_task_3_sub", {cfg.limit - user[3]})
                btnStr = getlocal("daily_scene_get")
                if(user[4] > 0)then
                    btnType = 2
                end
            end
            
            if(user[1] == 2)then
                local descLb = GetTTFLabelWrap(descStr, G_t4, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
                descLb:setPosition(20, cellHeight - 20)
                descLb:setAnchorPoint(ccp(0, 0.5))
                backSprie:addChild(descLb)
                if(user[2] == 1)then
                    descLb:setPosition(60, cellHeight + 25 - 25 + 5)
                end
                
                if subStr then
                    local subLb = GetTTFLabel(subStr, 20)
                    subLb:setAnchorPoint(ccp(0.5, 0.5))
                    subLb:setPosition(ccp(510, 110))
                    backSprie:addChild(subLb)
                end
            end
            
            local function listBtnCallback()
                if checkTvScroll() == false then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                
                if(user[2] == 2)then
                    if playerVo.gems < cfg.num then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                        return
                    end
                    
                    local function goBuy(useNum)
                        local function touchBuy()
                            local function getRewardCallback(fn, serverdata)
                                local ret, sData = base:checkServerData(serverdata)
                                print_r(sData, "nhsc_treward")
                                if ret == true then
                                    acVo:updateData(sData.data.nhsc)
                                    FormatItem2(sData.data.nhsc.reward, true, true)
                                    playerVoApi:setGems(playerVoApi:getGems() - cfg.num * useNum)
                                    acNhscVoApi:daDian(user[2], useNum)
                                    self:updateUI()
                                end
                            end
                            socketHelper:nhsc_treward(idx + 1, useNum, getRewardCallback)
                        end

                        local totalCost = cfg.num * useNum
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{totalCost,useNum,getlocal("activity_nhsc_tab1_businessShip_gift")}),nil,self.layerNum+1)

                    end
                    local maxNum = math.min(cfg.limit - user[3], math.floor(playerVo.gems / cfg.num))
                    smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award[1], goBuy, maxNum, true, "activity_czzj_need_point", cfg.num)
                else
                    local function getRewardCallback(fn, serverdata)
                        local ret, sData = base:checkServerData(serverdata)
                        print_r(sData, "nhsc_treward")
                        if ret == true then
                            acVo:updateData(sData.data.nhsc)
                            FormatItem2(sData.data.nhsc.reward, true, true)
                            if(user[2] == 3)then
                                acNhscVoApi:daDian(user[2],user[4])
                            else
                                acNhscVoApi:daDian(user[2])
                            end
                            
                            self:updateUI()
                        end
                    end
                    socketHelper:nhsc_treward(idx + 1, nil, getRewardCallback)
                end
            end
            local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
            if(user[1] == 2 and user[2] == 1)then
                btnItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", listBtnCallback, nil, " ", G_t8)
            end
            local btnMenu = CCMenu:createWithItem(btnItem);
            if(user[1] == 2 and user[2] == 1)then
                btnMenu:setPosition(ccp(480, itemBg:getPositionY() + itemBg:getContentSize().height * 0.5))
            else
                btnItem:setScaleX(140 / btnItem:getContentSize().width)
                btnItem:setScaleY(63 / btnItem:getContentSize().height)
                btnMenu:setPosition(ccp(510, 60))
            end
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
            backSprie:addChild(btnMenu)
            
            local btnLabel = GetTTFLabel(btnStr, 25)
            btnLabel:setAnchorPoint(ccp(0.5, 0.5))
            if(user[1] == 2 and user[2] == 1)then
                btnLabel:setPosition(ccp(btnMenu:getPositionX(), btnMenu:getPositionY()))
            else
                btnLabel:setPosition(510, 60)
            end
            backSprie:addChild(btnLabel, 1)
            
            if(btnType == 2)then
                btnItem:setEnabled(true)
            else
                btnItem:setEnabled(false)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- local recordPoint = self.tv:getRecordPoint()
        -- print (recordPoint.y)
    end
end

function acNhscTab1:updateUI()
    self.tv:reloadData()
end

function acNhscTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
