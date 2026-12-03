acSjbDialog = commonDialog:new()

function acSjbDialog:new()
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
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSjb.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc;
end

function acSjbDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acSjbDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(108, 130))
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(64000, G_VisibleSizeHeight*100)
    touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    -- local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("acLjtscz_bg.png", CCRect(0, 71, 618, 12), function()end)
    -- bigBg:setContentSize(CCSizeMake(618, G_VisibleSizeHeight - self:getYPos(30 + 15, 65 + 70)))
    local bigBg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(78, 100)))
    bigBg:setScaleY((G_VisibleSizeHeight - self:getYPos(78 + 75, 100 + 130)) / bigBg:getContentSize().height)
    self.bgLayer:addChild(bigBg)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("acSjb_exit.png", "acSjb_exit.png", "acSjb_exit.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(1, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - self:getYPos(110, 130)))
    self.bgLayer:addChild(exitMenu, 1)
    
    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0, 0.5))
    logoSp:setPosition(ccp(0, G_VisibleSizeHeight - self:getYPos(95, 120)))
    self.bgLayer:addChild(logoSp, 1)
    
    -------------------------------------------------------------------
    self.data = {
        {key = "ljtscz", name = "activity_ljtscz_title", icon = "acSjb_icon1.png", dialog = acLjtsczDialog},
        {key = "ljczsjb", name = "activity_ljczsjb_title", icon = "acSjb_icon2.png", dialog = acLjczsjbDialog},
        {key = "oneshot", name = "activity_oneshot_title", icon = "acSjb_icon3.png"},
        {key = "worldcupexchange", name = "ac_wcx_title", icon = "acSjb_icon4.png"},
        {key = "wcguess", name = "ac_wcguess_title", icon = "acSjb_icon6.png"},
        {key = "wcguess", name = "ac_wcguess2_title", icon = "acSjb_icon7.png"},
        -- {name = "测试活动", icon = "acSjb_icon5.png", dialog = nil, vo = nil},
    }
    
    -------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - self:getYPos(150 + 90, 376 + 140 - 200)), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(40, self:getYPos(90, 140)))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    local worldcupexchangeVo = activityVoApi:getActivityVo("worldcupexchange")
    if (worldcupexchangeVo ~= nil and activityVoApi:isStart(worldcupexchangeVo) and (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="0")) then
        local function feedClkHandler(tag, object)
            local function sendFeedCallback()
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.worldcupexchange then
                        local acVo = acWCXVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.worldcupexchange)
                        self:updateUI()
                        
                        local rewardTb = sData.data.reward
                        local rdTb = {}
                        for k, v in pairs(rewardTb) do
                            local rd = FormatItem(v)[1]
                            table.insert(rdTb, rd)
                            G_addPlayerAward(rd.type, rd.key, rd.id, tonumber(rd.num), nil, true)
                        end
                        G_showRewardTip(rdTb, true)
                    end
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("shareSuccess"), 30)
                end
                if self.isFeed == 0 then
                    socketHelper:worldcupexchange_fbreward(realSwitchSubTab)
                end
            end
            
            local function feedFun(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    self.isFeed = sData.data.fb or 0
                    local url = sData.data.url
                    
                    local function goFeed()
                        if FBSdkHelper ~= nil and url then
                            local title = platFormCfg.feedTitle
                            if type(title) == type(table) then
                                title = title[G_getCurChoseLanguage()]
                            end
                            local content = ""
                            local gameUrl = url
                            local picUrl = serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1, 10000)
                            FBSdkHelper:postFeed(title, content, G_getIsMustHttps(gameUrl), G_getIsMustHttps(picUrl), sendFeedCallback)
                        end
                    end
                    if self.isFeed == 1 then
                        goFeed()
                    else
                        local vo = acWCXVoApi:getAcVo()
                        local awardStr = ""
                        local atb = FormatItem(vo.fbreward, true, true)
                        for k, v in pairs(atb) do
                            awardStr = awardStr..v.name.." x"..v.num

                            --德语的变态要求
                            if G_getCurChoseLanguage()=="de" then
                                if k==1 then
                                    awardStr=awardStr..", "
                                elseif k==2 then
                                    awardStr=awardStr.." und "    
                                end
                            else
                                awardStr=awardStr.." "
                            end
                        end
                        local feedStr = getlocal("ac_beerfestival_lab15", {awardStr})
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), goFeed, getlocal("dialog_title_prompt"), feedStr, nil, self.layerNum + 1, nil, nil, nil, getlocal("activity_heartOfIron_goto"), getlocal("cancel"))
                    end
                end
            end
            socketHelper:worldcupexchange_fbURL(feedFun)
        end
        local feedBtn = GetButtonItem6("acSjb_fb.png",feedClkHandler)
        feedBtn:setAnchorPoint(ccp(0, 0))
        local feedMenu = CCMenu:createWithItem(feedBtn)
        feedMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        feedMenu:setPosition(ccp(550, G_VisibleSizeHeight - self:getYPos(220, 240)))
        self.bgLayer:addChild(feedMenu)
    end
    
    self:updateUI()
end

function acSjbDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return #self.data
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 80, 142)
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
            
            if cellData.key == "oneshot" then
                acOneshotDialog:showDialog(self.layerNum + 1)
            elseif cellData.key == "worldcupexchange" then
                acWCXDialog:showDialog(self.layerNum + 1)
            elseif cellData.key == "wcguess" and cellData.name=="ac_wcguess_title" then
                acWcguessDialog:showDialog(self.layerNum + 1)
            elseif cellData.key == "wcguess" and cellData.name=="ac_wcguess2_title" then
                acWcguess2Dialog:showDialog(self.layerNum + 1)
            else
                self.openDialog = cellData.dialog:new()
                local vd = self.openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal(cellData.name), true, self.layerNum + 1);
                sceneGame:addChild(vd, self.layerNum + 1)
            end
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(cellData.icon, callback)
        backSprie:setPosition(ccp(0, 142 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        
        local descLb = GetTTFLabel(getlocal(cellData.name), G_t5)
        descLb:setPosition(560 - 60, 20)
        descLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(descLb)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acSjbDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

--显示面板,加效果 重写此方法，则moveTo完成后再加载数据
function acSjbDialog:show()
    
    -- self.bgLayer:setScaleY(100/self.bgLayer:getContentSize().height)
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                end
                -- mainUI:setHide()
                self:getDataByType() --只有Email使用这个方法
            end
        end
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    -- local scaleTo = CCScaleTo:create(0.15,1,1)
    -- local seq = CCSequence:createWithTwoActions(scaleTo,callFunc)
    self.bgLayer:runAction(seq)
end

function acSjbDialog:dispose()
    if self.bgLayer then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acSjb.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/acSjb.png")
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acSjbDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sjbleijitianshuchongzhi_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
