acAnniversary4Dialog = commonDialog:new()

function acAnniversary4Dialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.award = {}
    
    self.needSetList = true
    self.cellHeight = 67
    self.tvHeight = 200
    
    self.timesLbs = {}
    self.chooseSPs = {}
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary3.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- spriteController:addPlist("public/acTthq/acAnniversary4.plist")
    -- spriteController:addTexture("public/acTthq/acAnniversary4.pvr.ccz")

    spriteController:addPlist("public/newYearImages.plist")
    spriteController:addTexture("public/newYearImages.pvr.ccz")
    return nc;
end

function acAnniversary4Dialog:getYPos(s4, s5)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    do return s4 + yPosOffset / 2 end

    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acAnniversary4Dialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(130, 130))
    self.titleLabel:setColor(G_orangeBtnColor)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1), function()end)
    bigBg:setContentSize(CCSizeMake(610, 850))
    -- local bigBg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100, 100)))
    -- bigBg:setScaleY(850 / bigBg:getContentSize().height)
    self.bgLayer:addChild(bigBg)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem6("newYear_close.png",exitCallback)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - self:getYPos(130, 130)))
    self.bgLayer:addChild(exitMenu, 1)
    
    -- local logoSp = CCSprite:createWithSpriteFrameName("acAnniversary3_info1.png")
    -- logoSp:setAnchorPoint(ccp(0.5, 0.5))
    -- logoSp:setPosition(ccp(70, G_VisibleSizeHeight - self:getYPos(135, 135)))
    -- self.bgLayer:addChild(logoSp, 1)
        
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acTthq/acSznTopBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(170, 170))
    self.bgLayer:addChild(xxBkg)
    
    -------------------------------------------------------------------
    self.data = {
        {key = "hglx", name = "activity_hglx_title", desc = "activity_hglx_desc", icon = "newYear_enterBar1.png"},
        {key = "bbw", name = "ac_bbw_title", desc = "ac_bbw_desc", icon = "newYear_enterBar2.png"},
        {key = "jnbsd", name = "activity_jnbsd_title", desc = "activity_jnbsd_desc", icon = "newYear_enterBar3.png"},
        {key = "wwyf", name = "activity_wwyf_title", desc = "activity_wwyf_desc", icon = "newYear_enterBar4.png"},
        {key = "tthq", name = "ac_tthq_title", desc = "ac_tthq_desc", icon = "newYear_enterBar5.png"},
        -- {key = "sznczfl", name = "ac_sznczfl_title", desc = "ac_sznczfl_desc", icon = "newYear_enterBar2.png"},
        -- {key = "sqhx", name = "ac_sqhx_title", desc = "ac_sqhx_desc", icon = "newYear_enterBar3.png"},
    }
    
    -------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 50, 600), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(25 + 10, G_VisibleSizeHeight - self:getYPos(935, 935)))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    -- local hglxVo = activityVoApi:getActivityVo("hglx")
    -- if (hglxVo ~= nil and activityVoApi:isStart(hglxVo) and (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047")) then
    --     local function feedClkHandler(tag, object)
    --         local function sendFeedCallback()
    --             local function realSwitchSubTab(fn, data)
    --                 local ret, sData = base:checkServerData(data)
    --                 if ret == true and sData.data.hglxVo then
    --                     local acVo = acWwyfVoApi:getAcVo()
    --                     acVo:updateSpecialData(sData.data.hglxVo)
    --                     self:updateUI()
                        
    --                     local rewardTb = sData.data.reward
    --                     local rdTb = {}
    --                     for k, v in pairs(rewardTb) do
    --                         local rd = FormatItem(v)[1]
    --                         table.insert(rdTb, rd)
    --                         G_addPlayerAward(rd.type, rd.key, rd.id, tonumber(rd.num), nil, true)
    --                     end
    --                     G_showRewardTip(rdTb, true)
    --                 end
    --                 smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("shareSuccess"), 30)
    --             end
    --             if self.isFeed == 0 then
    --                 socketHelper:wwyf_fbreward(realSwitchSubTab)
    --             end
    --         end
            
    --         local function feedFun(fn, data)
    --             local ret, sData = base:checkServerData(data)
    --             if ret == true and sData.data then
    --                 self.isFeed = sData.data.fb or 0
    --                 local url = sData.data.url
                    
    --                 local function goFeed()
    --                     if G_curPlatName() == "0" then
    --                         sendFeedCallback()
    --                     elseif FBSdkHelper ~= nil and url then
    --                         local title = platFormCfg.feedTitle
    --                         if type(title) == type(table) then
    --                             title = title[G_getCurChoseLanguage()]
    --                         end
    --                         local content = ""
    --                         local gameUrl = url
    --                         local picUrl = serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1, 10000)
    --                         FBSdkHelper:postFeed(title, content, G_getIsMustHttps(gameUrl), G_getIsMustHttps(picUrl), sendFeedCallback)
    --                     end
    --                 end
    --                 if self.isFeed == 1 then
    --                     goFeed()
    --                 else
    --                     local vo = acWwyfVoApi:getAcVo()
    --                     local awardStr = ""
    --                     local atb = FormatItem(vo.fbreward, true, true)
    --                     for k, v in pairs(atb) do
    --                         awardStr = awardStr..v.name.." x"..v.num
                            
    --                         --德语的变态要求
    --                         if G_getCurChoseLanguage() == "de" then
    --                             if k == 1 then
    --                                 awardStr = awardStr..", "
    --                             elseif k == 2 then
    --                                 awardStr = awardStr.." und "
    --                             end
    --                         else
    --                             awardStr = awardStr.." "
    --                         end
    --                     end
    --                     local feedStr = getlocal("ac_beerfestival_lab15", {awardStr})
    --                     smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), goFeed, getlocal("dialog_title_prompt"), feedStr, nil, self.layerNum + 1, nil, nil, nil, getlocal("activity_heartOfIron_goto"), getlocal("cancel"))
    --                 end
    --             end
    --         end
    --         socketHelper:wwyf_fbURL(feedFun)
    --     end
    --     local feedBtn = GetButtonItem6("acAnniversary3_fb.png", feedClkHandler)
    --     feedBtn:setAnchorPoint(ccp(0, 0))
    --     local feedMenu = CCMenu:createWithItem(feedBtn)
    --     feedMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    --     feedMenu:setPosition(ccp(545, G_VisibleSizeHeight - self:getYPos(320, 320)))
    --     self.bgLayer:addChild(feedMenu)
    -- end
    
    self:updateUI()
end

function acAnniversary4Dialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return #self.data
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 50, 140)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = self.data[idx + 1]
        local function callback(...)
            PlayEffect(audioCfg.mouseClick)
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            else
                return
            end
            local acVo = activityVoApi:getActivityVo(cellData.key)
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            if cellData.key == "hglx" then
                if base.hglx==1 then
                    acHglxDialog:showDialog(5)
                else
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_hglx_unOpen"), 30)
                end
            elseif cellData.key == "sqhx" then
                acSqhxDialog:showDialog(5)
            elseif cellData.key == "tthq" then
                activityVoApi:showTthqDialog(5,self)
            elseif cellData.key == "jnbsd" then
                activityVoApi:showJnbsdDialog(5)
            elseif cellData.key == "sznczfl" then
                acSznczflDialog:showDialog(5)
            elseif cellData.key == "wwyf" then
                activityVoApi:showWwyfDialog(5)
            elseif cellData.key == "bbw" and acBbwVoApi then
                acBbwVoApi:showDialog(5)
            end
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(cellData.icon, callback)
        backSprie:setPosition(ccp(0, 142 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        
        local titleLb = GetTTFLabel(getlocal(cellData.name), G_getLS(30,22))
        titleLb:setPosition(500, 90)
        titleLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(titleLb)
        
        local descLb = GetTTFLabel(getlocal(cellData.desc), G_getLS(20,16))
        descLb:setPosition(500, 60)
        descLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(descLb)

        local acVo = activityVoApi:getActivityVo(cellData.key)
        local color = G_notOwnedColor
        local timeLb = GetTTFLabel(getlocal("building_not_open"), 20)
        if(acVo)then
            timeLb = GetTTFLabel(activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt), 20)
            color = G_subTitleColor
        end
        timeLb:setPosition(500, 30)
        timeLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(timeLb)
        timeLb:setColor(color)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acAnniversary4Dialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acAnniversary4Dialog:hideMainUI()

end

function acAnniversary4Dialog:dispose()
    if self.bgLayer then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary3.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/acAnniversary3.png")
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    -- spriteController:removePlist("public/acTthq/acAnniversary4.plist")
    -- spriteController:removeTexture("public/acTthq/acAnniversary4.pvr.ccz")
    spriteController:removePlist("public/newYearImages.plist")
    spriteController:removeTexture("public/newYearImages.pvr.ccz")
end
