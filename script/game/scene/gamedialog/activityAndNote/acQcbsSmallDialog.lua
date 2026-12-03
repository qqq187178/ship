acQcbsSmallDialog = smallDialog:new()

function acQcbsSmallDialog:showTradeListSmallDialog(layerNum)
    acQcbsSmallDialog:new():initTradeListSmallDialog(layerNum)
end

function acQcbsSmallDialog:initTradeListSmallDialog(layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    
    local sdw, sdh = 570, G_SH - 280
    local iconWidth, smallIconWidth, fontSize, titleFontSize, btnFontSize, btnScale = 65, 50, G_getLS(18, 18), G_getLS(24, 20), G_getLS(20, 18), 1

    local priority = -(self.layerNum - 1) * 20 - 4
    
    self.dialogLayer = CCLayer:create()
    
    -- self.bgLayer = G_getNewDialogBg(CCSizeMake(sdw, sdh), getlocal("activity_qcbs_tradeTitle"), G_getLS(35, 28), nil, self.layerNum, true, function ( ... )
    --     self:close()
    -- end)
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setContentSize(CCSizeMake(sdw,sdh))
    
    self:show()

    local titleLb = GetTTFLabelWrap(getlocal("activity_qcbs_tradeTitle"),22,CCSizeMake(sdw-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(sdw*0.5, sdh-25)
	self.bgLayer:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(sdw-closeBtnItem:getContentSize().width,sdh))
    self.bgLayer:addChild(closeBtn)

    --我的交换
    local function refreshMyTrade()
        local myTradeBg = tolua.cast(self.bgLayer:getChildByTag(1001), "CCScale9Sprite")
        if myTradeBg then
            myTradeBg:removeFromParentAndCleanup(true)
            myTradeBg = nil
        end

        local myTrade = acQcbsVoApi:getMyTrade()

        myTradeBg = G_addScale9Sp(self.bgLayer, ccp(sdw * 0.5, sdh - 72), "grayAlphaCommonBG.png", CCRect(0, 0, 0, 0), CCSizeMake(526, 215), {anchorCcp = ccp(0.5,1), tag = 1001})
        local myTradeTitleBg = G_addSp(myTradeBg, ccp(G_getW(myTradeBg) * 0.5, G_getH(myTradeBg)), "newUI_titleBkg3.png", {anchorCcp = ccp(0.5,1)})
        -- local myTradeTitleBg = G_addScale9Sp(myTradeBg, ccp(G_getW(myTradeBg) * 0.5, G_getH(myTradeBg)), "believerTitleBg.png", CCRect(195, 0, 2, 47), CCSizeMake(526, 47), {anchorCcp = ccp(0.5,1)})
        local myTradeTitleLb = G_addWrapLb(myTradeTitleBg, ccp(G_getW(myTradeTitleBg) * 0.5, G_getH(myTradeTitleBg) * 0.5), getlocal("activity_qcbs_myTrade"), titleFontSize, 180, {anchorCcp = ccp(0.5,0.5), lbType="center"})
        
        local vo = acQcbsVoApi:getAcVo()
        local str = getlocal("activity_qcbs_tradeDesc")
        if vo.appear > 1 then
            str = getlocal("activity_qcbs_tradeDesc_v" .. vo.appear)
        end
        local descLb = G_addWrapLb(myTradeBg, ccp(G_getW(myTradeBg) * 0.5, G_getH(myTradeBg) - 40),str, G_getLS(16, 16), 400, {anchorCcp = ccp(0.5,0.5), lbType="center", fColor = G_ColorGray2})

        if myTrade and next(myTrade) then
            local tradeBg = G_addScale9Sp(myTradeBg, ccp(G_getW(myTradeBg) * 0.5, 5), "bagItemBg2.png", CCRect(0, 0, 0, 0), CCSizeMake(500, 130), {anchorCcp = ccp(0.5,0)})
            tradeBg:setOpacity(0)
            local receiveFragId, costFragId = myTrade[4], myTrade[3]
            local receive,cost = {},{}
            receive.qcbs = {{}}
            cost.qcbs = {{}}
            receive.qcbs[1][""..myTrade[4]]=1
            receive.qcbs[1].index=1
            cost.qcbs[1][""..myTrade[3]]=1
            cost.qcbs[1].index=1
            local receiveFrag, costFrag = FormatItem(receive)[1],FormatItem(cost)[1]
            -- local receiveFrag, costFrag = getItemFromServer(string.format("active_qcbs_%s", receiveFragId), 1), getItemFromServer(string.format("active_qcbs_%s", costFragId), 1)

            local tradeArrowSp = G_addSp(tradeBg, ccp(160, 77), "ac_qcbs_trans.png", {anchorCcp = ccp(0.5,0.5), scale = 0.8})

            -- local receiveFragIcon = G_getItemIcon(receiveFrag,65)
            -- receiveFragIcon:setPosition(ccp(G_getPx(tradeArrowSp) - 95, G_getPy(tradeArrowSp)))
            -- receiveFragIcon:setAnchorPoint(ccp(0.5,0.5))
            -- tradeBg:addChild(receiveFragIcon)
            local receiveFragIcon = G_addItem(tradeBg,self.layerNum,ccp(G_getPx(tradeArrowSp) - 95, G_getPy(tradeArrowSp)),65,receiveFrag,{anchorCcp=ccp(0.5,0.5)})
            G_addSp(receiveFragIcon,ccp(receiveFragIcon:getContentSize().width+5,5),"ac_qcbs_djdi.png",{anchorCcp=ccp(1,0)})
            G_addLb(receiveFragIcon,ccp(receiveFragIcon:getContentSize().width-5,0),"+1",22,{anchorCcp=ccp(1,0),fColor=G_ColorGreen})

            G_addWrapLb(tradeBg, ccp(G_getPx(receiveFragIcon)+25, G_getPy(receiveFragIcon) + iconWidth * 0.5 + 20), getlocal("activity_qcbs_acquire"), 16, 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})
            --拥有
            G_addWrapLb(tradeBg, ccp(G_getPx(receiveFragIcon), G_getPy(receiveFragIcon) - iconWidth * 0.5 - 15), getlocal("emblem_infoOwn", {acQcbsVoApi:getFragNum(receiveFragId)}), 16, 125, {anchorCcp = ccp(0.5,1), lbType="center"})

            -- local costFragIcon = G_getItemIcon(costFrag,65)
            -- costFragIcon:setPosition(ccp(G_getPx(tradeArrowSp) + 95, G_getPy(tradeArrowSp)))
            -- costFragIcon:setAnchorPoint(ccp(0.5,0.5))
            -- tradeBg:addChild(costFragIcon)
            local costFragIcon = G_addItem(tradeBg,self.layerNum,ccp(G_getPx(tradeArrowSp) + 95, G_getPy(tradeArrowSp)),65,costFrag,{anchorCcp=ccp(0.5,0.5)})
            G_addSp(costFragIcon,ccp(costFragIcon:getContentSize().width+5,5),"ac_qcbs_djdi.png",{anchorCcp=ccp(1,0)})
            G_addLb(costFragIcon,ccp(costFragIcon:getContentSize().width-5,0),"-1",22,{anchorCcp=ccp(1,0),fColor=G_ColorRed})

            G_addWrapLb(tradeBg, ccp(G_getPx(costFragIcon)+25, G_getPy(costFragIcon) + iconWidth * 0.5 + 38), getlocal("activity_qcbs_cost"), 16, 125, {anchorCcp = ccp(0.5,1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})
            --拥有
            G_addWrapLb(tradeBg, ccp(G_getPx(costFragIcon), G_getPy(costFragIcon) - iconWidth * 0.5 - 15), getlocal("emblem_infoOwn", {acQcbsVoApi:getFragNum(costFragId)}), 16, 125, {anchorCcp = ccp(0.5,1), lbType="center"})

            local btnPos = ccp(G_getW(tradeBg) - 75, 52)
            if acQcbsVoApi:isHasTraded(myTrade) then
                descLb:setString(getlocal("activity_qcbs_tradePlayer", {myTrade[6] or ""}))
                --领取交换成功的碎片
                local getBtn, getMenu = G_createBotton(tradeBg, btnPos, {getlocal("daily_scene_get"), btnFontSize}, "newUI_btn1.png", "creatRoleBtn_Down.png", "newUI_btn1.png", function (...)

                    acQcbsVoApi:sendRequest("receive", {}, function ( ... )
                        refreshMyTrade()
                    end)

                end, btnScale, priority)
            else
                --取消交换
                local cancelBtn, cancelMenu = G_createBotton(tradeBg, btnPos, {getlocal("cancel"), btnFontSize}, "newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", function (...)

                    acQcbsVoApi:sendRequest("get", {}, function ( ... )
                        
                        local myTrade = acQcbsVoApi:getMyTrade()
                        if acQcbsVoApi:isHasTraded(myTrade) then
                            refreshMyTrade()
                            G_showTipsDialog(getlocal("activity_qcbs_tradeHasComplete"))
                        else
                            G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("activity_qcbs_canelTrade"), false, function ( ... )
                                acQcbsVoApi:sendRequest("cancel", {}, function (args)

                                    if args and args.ret == false then --如果取消失败，再次同步一下数据
                                        acQcbsVoApi:sendRequest("get", {}, function ( ... )
                                            local myTrade = acQcbsVoApi:getMyTrade()
                                            if acQcbsVoApi:isHasTraded(myTrade) then
                                                refreshMyTrade()
                                                G_showTipsDialog(getlocal("activity_qcbs_tradeHasComplete"))
                                            end
                                        end)
                                        do return end
                                    end

                                    refreshMyTrade()

                                end)
                            end, nil, nil, nil, nil, nil, nil, true, true)        
                        end
                        
                    end)

                end, btnScale, priority)
            end
        else
            local dealBtn, dealMenu = G_createBotton(myTradeBg, ccp(G_getW(myTradeBg) * 0.5, 74), {getlocal("activity_qcbs_iNeedTrade"), btnFontSize}, "newUI_btn1.png", "creatRoleBtn_Down.png", "newUI_btn1.png", function (...)

                if not acQcbsVoApi:hasFrag() then
                    local vo = acQcbsVoApi:getAcVo()
                    local str = getlocal("activity_qcbs_noFrag")
                    if vo.appear > 1 then
                        str = getlocal("activity_qcbs_noFrag_v" .. vo.appear)
                    end
                    G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), str, false, function ( ... )
                        
                        eventDispatcher:dispatchEvent("qcbs.jump", {tabIdx = 2})

                        self:close()

                    end, nil, nil, nil, nil, nil, nil, true, true)

                    do return end
                end
                
                --打开选择交换页面
                acQcbsVoApi:showTradeSelectConfirmSmallDialog(self.layerNum + 1, function ( ... )
                    
                    refreshMyTrade()

                end)

            end, 0.8, priority)
        end
    end

    refreshMyTrade()

    --军团其他成员交换
    local otherTradeBgHeight = sdh - 317
    local otherTradeBg = G_addScale9Sp(self.bgLayer, ccp(sdw * 0.5, sdh - 297), "grayAlphaCommonBG.png", CCRect(0, 0, 0, 0), CCSizeMake(526, otherTradeBgHeight), {anchorCcp = ccp(0.5,1), tag = 1002})
    local otherTradeTitleBg = G_addSp(otherTradeBg, ccp(G_getW(otherTradeBg) * 0.5, G_getH(otherTradeBg)), "newUI_titleBkg3.png", {anchorCcp = ccp(0.5,1)})
    -- local otherTradeTitleBg = G_addScale9Sp(otherTradeBg, ccp(G_getW(otherTradeBg) * 0.5, G_getH(otherTradeBg)), "acQcbs_titleBg.png", CCRect(195, 0, 2, 47), CCSizeMake(526, 47), {anchorCcp = ccp(0.5,1)})
    local otherTradeTitleLb = G_addWrapLb(otherTradeTitleBg, ccp(G_getW(otherTradeTitleBg) * 0.5, G_getH(otherTradeTitleBg) * 0.5), getlocal("activity_qcbs_otherTrade"), titleFontSize, 180, {anchorCcp = ccp(0.5,0.5), lbType="center"})
    
    self.otherTradeList = acQcbsVoApi:getTradeList()
    self.tradeNum = SizeOfTable(self.otherTradeList)

    local tvWidth, tvHeight, cellHeight = 526, otherTradeBgHeight - 55 - 5, 140
    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.tradeNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)
        local trade = self.otherTradeList[idx + 1]
        if not trade then
            do return end
        end
        local tradeBg = G_addScale9Sp(cell, ccp(tvWidth * 0.5, cellHeight - 4), "grayAlphaCommonBG.png", CCRect(0, 0, 0, 0), CCSizeMake(506, cellHeight), {anchorCcp = ccp(0.5,1)})
        -- tradeBg:setOpacity(0)
        local receiveFragId, costFragId = trade[3], trade[4]

        local receive,cost = {},{}
        receive.qcbs = {{}}
        cost.qcbs = {{}}
        receive.qcbs[1][""..trade[3]]=1
        receive.qcbs[1].index=1
        cost.qcbs[1][""..trade[4]]=1
        cost.qcbs[1].index=1
        local receiveFrag, costFrag = FormatItem(receive)[1],FormatItem(cost)[1]
        -- local receiveFrag, costFrag = getItemFromServer(string.format("active_qcbs_%s", receiveFragId), 1), getItemFromServer(string.format("active_qcbs_%s", costFragId), 1)
        local receiveFragNum, costFragNum = acQcbsVoApi:getFragNum(receiveFragId), acQcbsVoApi:getFragNum(costFragId)

        local tradeArrowSp = G_addSp(tradeBg, ccp(160, 62), "ac_qcbs_trans.png", {anchorCcp = ccp(0.5,0.5), scale = 1})

        -- local receiveFragIcon = G_getItemIcon(receiveFrag,iconWidth,true,self.layerNum,function ( ... )
        --     return true
        -- end)
        -- receiveFragIcon:setAnchorPoint(ccp(0.5,0.5))
        -- receiveFragIcon:setPosition(ccp(G_getPx(tradeArrowSp) - 95, G_getPy(tradeArrowSp)))
        -- tradeBg:addChild(receiveFragIcon)
        local receiveFragIcon = G_addItem(tradeBg,self.layerNum,ccp(G_getPx(tradeArrowSp) - 95, G_getPy(tradeArrowSp)),65,receiveFrag,{anchorCcp=ccp(0.5,0.5)})
        G_addSp(receiveFragIcon,ccp(receiveFragIcon:getContentSize().width+5,5),"ac_qcbs_djdi.png",{anchorCcp=ccp(1,0)})
        G_addLb(receiveFragIcon,ccp(receiveFragIcon:getContentSize().width-5,0),"+1",22,{anchorCcp=ccp(1,0),fColor=G_ColorGreen})
        -- local acquireNumLb = tolua.cast(receiveFragIcon:getChildByTag(102), "CCLabelTTF")
        -- acquireNumLb:setString("+"..receiveFrag.num)

        G_addWrapLb(tradeBg, ccp(G_getPx(receiveFragIcon)+25, G_getPy(receiveFragIcon) + iconWidth * 0.5 + 2), getlocal("activity_qcbs_acquire"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})
        --拥有
        local receiveFragNumLb = G_addWrapLb(tradeBg, ccp(G_getPx(receiveFragIcon), G_getPy(receiveFragIcon) - iconWidth * 0.5 - 2), getlocal("emblem_infoOwn", {receiveFragNum}), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,1), lbType="center"})

        -- local costFragIcon = G_getItemIcon(costFrag, iconWidth, true, self.layerNum, function ( ... )
        --     return true
        -- end)
        -- costFragIcon:setAnchorPoint(ccp(0.5,0.5))
        -- costFragIcon:setPosition(ccp(G_getPx(tradeArrowSp) + 95, G_getPy(tradeArrowSp)))
        -- tradeBg:addChild(costFragIcon)
        local costFragIcon = G_addItem(tradeBg,self.layerNum,ccp(G_getPx(tradeArrowSp) + 95, G_getPy(tradeArrowSp)),65,costFrag,{anchorCcp=ccp(0.5,0.5)})
        G_addSp(costFragIcon,ccp(costFragIcon:getContentSize().width+5,5),"ac_qcbs_djdi.png",{anchorCcp=ccp(1,0)})
        G_addLb(costFragIcon,ccp(costFragIcon:getContentSize().width-5,0),"-1",22,{anchorCcp=ccp(1,0),fColor=G_ColorRed})
        -- local costNumLb = tolua.cast(costFragIcon:getChildByTag(102), "CCLabelTTF")
        -- costNumLb:setString("-"..costFrag.num)
        -- costNumLb:setColor(G_ColorRed)

        G_addWrapLb(tradeBg, ccp(G_getPx(costFragIcon)+25, G_getPy(costFragIcon) + iconWidth * 0.5 + 2), getlocal("activity_qcbs_cost"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})
        --拥有
        local costFragNumLb = G_addWrapLb(tradeBg, ccp(G_getPx(costFragIcon), G_getPy(costFragIcon) - iconWidth * 0.5 - 2), getlocal("emblem_infoOwn", {costFragNum}), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,1), lbType="center"})

        local dealBtn, dealMenu = G_createBotton(tradeBg, ccp(G_getW(tradeBg) - 82, 52), {getlocal("activity_qcbs_trade"), btnFontSize}, "newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", function (...)
            
            acQcbsVoApi:showTradeConfirmSmallDialog(trade, function (args)

                local function refresh( ... )
                    self.otherTradeList = acQcbsVoApi:getTradeList()
                    self.tradeNum = SizeOfTable(self.otherTradeList)

                    if self.tv and tolua.cast(self.tv, "CCTableView") then
                        self.tv:reloadData()
                    end

                    if self.tradeNum <= 0 then
                        self.noTradeLb:setVisible(true)
                    else
                        self.noTradeLb:setVisible(false)
                    end
                end

                --交换失败了可能是因为交换信息已不存在，需要重新刷新交换列表
                if args and args.ret == false then
                    acQcbsVoApi:sendRequest("get", {}, function ( ... )
                        refresh()
                    end)
                else
                    refresh()
                end
                
            end, self.layerNum + 1)
            
        end, btnScale, -(self.layerNum - 1) * 20 - 2)

        if costFragNum < costFrag.num then
            costFragNumLb:setColor(G_ColorRed)
            dealBtn:setEnabled(false)
        end

        G_addWrapLb(tradeBg, ccp(G_getPx(dealMenu), 80), trade[2], G_getLS(18, 16), 130, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp((G_getW(otherTradeBg) - tvWidth) * 0.5, 5))
    self.tv:setMaxDisToBottomOrTop(80)
    otherTradeBg:addChild(self.tv, 2)

    self.noTradeLb = G_addWrapLb(otherTradeBg, getCenterPoint(otherTradeBg), getlocal("activity_qcbs_noTrade"), G_getLS(20, 18), 500, {anchorCcp = ccp(0.5,0.5), lbType="center", fColor = G_ColorGray2})

    if self.tradeNum <= 0 then
        self.noTradeLb:setVisible(true)
    else
        self.noTradeLb:setVisible(false)
    end

    -- G_addForbidForSmallDialog(self.dialogLayer, otherTradeBg, -(self.layerNum - 1) * 20 - 4, function ( ... ) end)
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    
    G_addScale9Sp(self.dialogLayer, ccp(G_SW/2,G_SH/2), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW,G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 255 * 0.8, touchNum = 1, layerNum = self.layerNum})
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function acQcbsSmallDialog:showTradeSelectConfirmSmallDialog(layerNum, callback)
    acQcbsSmallDialog:new():initTradeSelectConfirmSmallDialog(layerNum, callback)
end

function acQcbsSmallDialog:initTradeSelectConfirmSmallDialog(layerNum, callback)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.isTouch = false

    -- spriteController:addPlist("public/veteranPlayerImage.plist")
    -- spriteController:addTexture("public/veteranPlayerImage.png")
    -- spriteController:addPlist("public/youhuaUI4.plist")
    -- spriteController:addTexture("public/youhuaUI4.png")

    local function close( ... )
        -- spriteController:removePlist("public/veteranPlayerImage.plist")
        -- spriteController:removeTexture("public/veteranPlayerImage.png")
        -- spriteController:removePlist("public/youhuaUI4.plist")
        -- spriteController:removeTexture("public/youhuaUI4.png")
        self:close()
    end
    
    self.dialogLayer = CCLayer:create()
    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:addChild(touchDialogBg,1);
    
    local sdw, sdh = 590, 570
    self.bgLayer = G_addScale9Sp(self.dialogLayer, ccp(G_SW * 0.5, G_SH * 0.5), "newUI_bkg2.png", CCRect(268, 50, 1, 1), CCSizeMake(sdw, sdh), {anchorCcp = ccp(0.5,0.5), zorder = 2})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    self:show()
    
    local closeBtn, closeMenu = G_createBotton(self.bgLayer, ccp(sdw + 5, sdh - 51), {}, "ac_common_close.png", "ac_common_close.png", "ac_common_close.png", function (...)

        close()
        
    end, 1, -(self.layerNum - 1) * 20 - 4)
    closeBtn:setAnchorPoint(ccp(1, 0))

    -- G_addScale9Sp(self.bgLayer, ccp(sdw * 0.5, sdh * 0.5), "rewardPanelBg2.png", CCRect(20, 20, 1, 1), CCSizeMake(570, 530), {anchorCcp = ccp(0.5,0.5)})

    local titleBg = G_addSp(self.bgLayer, ccp(sdw * 0.5, sdh - 48), "newUI_bkg10.png", {anchorCcp = ccp(0.5,1),childNum=0})
    -- local titleLb = G_addWrapLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("activity_qcbs_iNeedTrade"), G_getLS(20, 18), 200, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    -- local selectedAreaLayer = G_addNode(self.bgLayer, ccp(sdw * 0.5, sdh - 156), {anchorCcp = ccp(0.5,0.5), size = CCSizeMake(sdw, 100), tag = 2001})
    local selectedAreaLayer = CCNode:create()
    selectedAreaLayer:setPosition(0, sdh - 156)
    selectedAreaLayer:setAnchorPoint(ccp(0,0.5))
    selectedAreaLayer:setTag(2001)
    self.bgLayer:addChild(selectedAreaLayer)

    local fragAreaLayer = G_addScale9Sp(self.bgLayer, ccp(sdw * 0.5, 220), "grayAlphaCommonBG.png", CCRect(0, 0, 0, 0), CCSizeMake(548, 231), {anchorCcp = ccp(0.5,0.5)})
    local frag1 = G_addScale9Sp(fragAreaLayer, ccp(274,116), "ac_qcbs_selectRight.png", CCRect(100, 50, 20, 1), CCSizeMake(548, 250), {anchorCcp = ccp(0.5,0.5)})
    local frag2 = G_addScale9Sp(fragAreaLayer, ccp(274,116), "ac_qcbs_selectLeft.png", CCRect(100, 20, 1, 20), CCSizeMake(548, 250), {anchorCcp = ccp(0.5,0.5)})
    frag2:setVisible(false)
    -- local upArrowSp = G_addSp(self.bgLayer, ccp(158, G_getPy(fragAreaLayer) + G_getH(fragAreaLayer) * 0.5), "ac_qcbs_selected.png", {anchorCcp = ccp(0.5,0)})

    local fragSelectTb, fragListTb = {}, {}
    local selectType = 1
    local costFragNum, acquireFragNum = 1, 1

    local fragIconWidth, fspacex = 60, 25
    local frposx1, frposx2 = G_getCenterSx(G_getW(fragAreaLayer), fragIconWidth, 4, fspacex), G_getCenterSx(G_getW(fragAreaLayer), fragIconWidth, 3, fspacex)


    local receiveFragIcon, costFragIcon
    local targetAddBtn, costAddBtn
    local targetSelectKuangSp, costSelectKuangSp

    local function changeSelectTypeHandle(stype)
        if selectType == stype then
            do return end
        end
        selectType = stype

        -- G_setP(upArrowSp, ccp((selectType == 1) and 158 or (sdw - 158), G_getPy(upArrowSp)))

        self.tv:reloadData()

        if selectType == 1 then
            targetSelectKuangSp:setVisible(true)
            costSelectKuangSp:setVisible(false)    
        else
            targetSelectKuangSp:setVisible(false)
            costSelectKuangSp:setVisible(true)
        end
    end

    local tradeArrowSp = G_addSp(selectedAreaLayer, ccp(sdw * 0.5, G_getH(selectedAreaLayer) * 0.5), "ac_qcbs_trans.png", {anchorCcp = ccp(0.5,0.5), scale = 0.8})

    local acquireAreaSp = G_addSp(selectedAreaLayer, ccp(158, G_getH(selectedAreaLayer) * 0.5), "ac_qcbs_add.png", {anchorCcp = ccp(0.5,0.5), callFun = function ( ... )
     
        changeSelectTypeHandle(1)

    end, priority = -(self.layerNum - 1) * 20 - 3})

    G_addWrapLb(selectedAreaLayer, ccp(G_getPx(acquireAreaSp)+25, G_getPy(acquireAreaSp) + 50 + 2), getlocal("activity_qcbs_acquire"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})

    local costAreaSp = G_addSp(selectedAreaLayer, ccp(sdw - 158, G_getH(selectedAreaLayer) * 0.5), "ac_qcbs_add.png", {anchorCcp = ccp(0.5,0.5), callFun = function ( ... )
    
        changeSelectTypeHandle(2)

    end, priority = -(self.layerNum - 1) * 20 - 3})

    G_addWrapLb(selectedAreaLayer, ccp(G_getPx(costAreaSp)+25, G_getPy(costAreaSp) + 50 + 2), getlocal("activity_qcbs_cost"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})

    targetSelectKuangSp = G_addScale9Sp(selectedAreaLayer, ccp(G_getPx(acquireAreaSp), G_getPy(acquireAreaSp)), "ac_qcbs_selected.png", CCRect(17, 17, 1, 1), CCSizeMake(108, 108), {anchorCcp = ccp(0.5,0.5), zorder = 3})

    costSelectKuangSp = G_addScale9Sp(selectedAreaLayer, ccp(G_getPx(costAreaSp), G_getPy(costAreaSp)), "ac_qcbs_selected.png", CCRect(17, 17, 1, 1), CCSizeMake(108, 108), {anchorCcp = ccp(0.5,0.5), zorder = 3})
    costSelectKuangSp:setVisible(false)

    -- local fadeTime = 0.8

    -- targetAddBtn = G_addSp(acquireAreaSp, getCenterPoint(acquireAreaSp), "ac_qcbs_add.png", {anchorCcp = ccp(0.5,0.5), scale = 1.6})
    -- targetAddBtn:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeOut:create(fadeTime), CCFadeIn:create(fadeTime))))

    -- costAddBtn = G_addSp(costAreaSp, getCenterPoint(costAreaSp), "ac_qcbs_add.png", {anchorCcp = ccp(0.5,0.5), scale = 1.6})
    -- costAddBtn:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeOut:create(fadeTime), CCFadeIn:create(fadeTime))))

    local tvWidth, tvHeight = G_getW(fragAreaLayer), G_getH(fragAreaLayer)

    self.tv = G_createTableView(CCSizeMake(tvWidth, tvHeight), 1, function ()
        return CCSizeMake(tvWidth, tvHeight)
    end, function (cell, cellSize, idx, cellNum)
        local vo = acQcbsVoApi:getAcVo()
        local str = getlocal(string.format("activity_qcbs_myFrag%d", selectType))
        if vo.appear > 1 then
            str = getlocal(string.format("activity_qcbs_myFrag%d_v" ..vo.appear, selectType))
        end
        G_addWrapLb(cell, ccp(tvWidth * 0.5, tvHeight - 20), str, G_getLS(16, 16), 530, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

        for k = 1, 7 do
            local fragId
            local fragId = string.format("f%d", k)
            if vo.appear == 2 then
                fragId = string.format("f%d", k+7)
            end
            local fragNum = acQcbsVoApi:getFragNum(fragId)
            if fragSelectTb and fragSelectTb[2] and fragId == fragSelectTb[2][1] then
                fragNum = fragNum - fragSelectTb[2][2]
            end

            local isGray = false
            local anthorFragId
            if selectType == 1 then
                if fragSelectTb[2] then
                    anthorFragId = fragSelectTb[2][1]
                end
            else
                if fragSelectTb[1] then
                    anthorFragId = fragSelectTb[1][1]
                end
            end

            local fragIcon = acQcbsVoApi:getFragIcon(fragId, fragNum, fragIconWidth, false, isGray, function ( ... )
                if selectType == 0 then
                    do return end
                end
                if fragSelectTb[selectType] and fragSelectTb[selectType][1] == fragId then
                    do return end
                end
                local vo = acQcbsVoApi:getAcVo()
                if selectType == 2 then
                    local num = acQcbsVoApi:getFragNum(fragId)
                    if num <= 0 then
                        local str = getlocal("activity_qcbs_fragLack")
                        if vo.appear > 1 then
                            str = getlocal("activity_qcbs_fragLack_v" .. vo.appear)
                        end
                        G_showTipsDialog(str)
                        do return end
                    end
                end
                if anthorFragId == fragId then
                    local str = getlocal("activity_qcbs_sameFragTip")
                    if vo.appear > 1 then
                        str = getlocal("activity_qcbs_sameFragTip_v" .. vo.appear)
                    end
                    G_showTipsDialog(str)
                    do return end
                end

                local stype = selectType

                local refreshTv = true
                if selectType == 1 then
                    fragSelectTb[1] = {fragId, acquireFragNum}
                    if (not fragSelectTb[2]) or (not next(fragSelectTb[2])) then
                        changeSelectTypeHandle(2)
                        refreshTv = false
                    end
                else
                    fragSelectTb[2] = {fragId, costFragNum}
                    if (not fragSelectTb[1]) or (not next(fragSelectTb[1])) then
                        changeSelectTypeHandle(1)
                        refreshTv = false
                    end
                end

                if fragSelectTb[stype] then
                    local fragId, num = fragSelectTb[stype][1], fragSelectTb[stype][2]
                    -- local fragItem = getItemFromServer(string.format("active_qcbs_%s", fragId), num)

                    local item={}
                    item.qcbs = {{}}
                    item.qcbs[1][""..fragId]=num
                    item.qcbs[1].index=1
                    local fragItem = FormatItem(item)[1]
                    G_dayin(fragItem)
                    local tag = 3000 + stype
                    local fragIcon = tolua.cast(selectedAreaLayer:getChildByTag(tag), "LuaCCSprite")
                    if fragIcon then
                        fragIcon:removeFromParentAndCleanup(true)
                        fragIcon = nil
                    end
            
                    local fragIcon,fragScale,fragNumLb = G_addItem(selectedAreaLayer,self.layerNum,ccp(G_getPx(acquireAreaSp), G_getPy(acquireAreaSp)),100,fragItem,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
                    fragIcon:setTag(tag)
                    -- selectedAreaLayer:addChild(fragIcon, 3)

                    if stype == 1 then
                        fragIcon:setPosition(ccp(G_getPx(acquireAreaSp), G_getPy(acquireAreaSp)))
                    
                        -- local numLb = tolua.cast(fragIcon:getChildByTag(102), "CCLabelTTF")
                        local numLb = fragNumLb
                        numLb:setString("+"..acquireFragNum)
                        numLb:setColor(G_ColorGreen)
                        numLb:setPosition(fragIcon:getContentSize().width,0)
                        G_addSp(numLb,ccp(-15,0),"ac_qcbs_djdi.png",{childNum=-1})

                        targetSelectKuangSp:setVisible(false)   
                        frag1:setVisible(false) 
                        frag2:setVisible(true) 
                    else
                        fragIcon:setPosition(ccp(G_getPx(costAreaSp), G_getPy(costAreaSp)))
                    
                        -- local numLb = tolua.cast(fragIcon:getChildByTag(102), "CCLabelTTF")
                        local numLb = fragNumLb
                        numLb:setString("-"..costFragNum)
                        numLb:setColor(G_ColorRed)
                        numLb:setPosition(fragIcon:getContentSize().width,0)
                        G_addSp(numLb,ccp(-15,0),"ac_qcbs_djdi.png",{childNum=-1})

                        costSelectKuangSp:setVisible(false) 
                    end
                end

                if refreshTv then
                    self.tv:reloadData()    
                end

                if fragSelectTb and SizeOfTable(fragSelectTb) == 2 then
                    self.confirmBtn:setEnabled(true)
                else
                    self.confirmBtn:setEnabled(false)
                end

            end)
            fragIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)

            local numLb = tolua.cast(fragIcon:getChildByTag(102), "CCLabelTTF")
            if numLb then
                numLb:setPosition(fragIcon:getContentSize().width,-5)
                G_addSp(numLb,ccp(-15,0),"ac_qcbs_djdi.png",{childNum=-1})
                if (fragNum <= 0 and selectType == 2) then
                    numLb:setColor(G_ColorRed)
                end
                if fragId == anthorFragId then
                    numLb:setColor(G_ColorBlue)
                end
            end

            if k <= 4 then
                fragIcon:setPosition(ccp(frposx1 + (k - 1) * (fragIconWidth + fspacex), 152))    
            else
                fragIcon:setPosition(ccp(frposx2 + (k - 5) * (fragIconWidth + fspacex), 60))
            end
            cell:addChild(fragIcon)
        end        
    end)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 0))
    self.tv:setMaxDisToBottomOrTop(0)
    fragAreaLayer:addChild(self.tv, 2)
    
    --提交交换申请
    self.confirmBtn, self.confirmMenu = G_createBotton(self.bgLayer, ccp(sdw * 0.5, 55), {getlocal("confirm"), G_getLS(20, 18)}, "newUI_btn1.png", "creatRoleBtn_Down.png", "newUI_btn1.png", function (...)

        local costFragId, receiveFragId = fragSelectTb[2][1], fragSelectTb[1][1]
        acQcbsVoApi:sendRequest("launch", {s1 = costFragId, s2 = receiveFragId}, function ( ... )
            if callback then
                callback()
            end
            close()
        end)
    
    end, 0.7, -(self.layerNum - 1) * 20 - 4)

    self.confirmBtn:setEnabled(false)
    
    -- G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW,G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 0.8 * 255})
    
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function acQcbsSmallDialog:showTradeConfirmSmallDialog(trade, callback, layerNum)
    acQcbsSmallDialog:new():initTradeConfirmSmallDialog(trade, callback, layerNum)
end

function acQcbsSmallDialog:initTradeConfirmSmallDialog(trade, callback, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.isTouch = false

    -- spriteController:addPlist("public/veteranPlayerImage.plist")
    -- spriteController:addTexture("public/veteranPlayerImage.png")

    local function close( ... )
        -- spriteController:removePlist("public/veteranPlayerImage.plist")
        -- spriteController:removeTexture("public/veteranPlayerImage.png")
        self:close()
    end
    
    self.dialogLayer = CCLayer:create()
    
    local sdw, sdh = 590, 330
    self.bgLayer = G_addScale9Sp(self.dialogLayer, ccp(G_SW * 0.5, G_SH * 0.5), "newUI_bkg2.png", CCRect(268, 50, 1, 1), CCSizeMake(sdw, sdh), {anchorCcp = ccp(0.5,0.5), zorder = 2})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    self:show()
    
    local closeBtn, closeMenu = G_createBotton(self.bgLayer, ccp(sdw + 5, sdh - 41), {}, "ac_common_close.png", "ac_common_close.png", "ac_common_close.png", function (...)

        close()
        
    end, 1, -(self.layerNum - 1) * 20 - 4)
    closeBtn:setAnchorPoint(ccp(1, 0))

    -- G_addScale9Sp(self.bgLayer, ccp(sdw * 0.5, sdh * 0.5), "rewardPanelBg2.png", CCRect(20, 20, 1, 1), CCSizeMake(570, 286), {anchorCcp = ccp(0.5,0.5)})

    -- local titleBg = G_addSp(self.bgLayer, ccp(sdw * 0.5, sdh - 48), "acQcbs_titleBg2.png", {anchorCcp = ccp(0.5,0.5)})
    local titleLb = G_addWrapLb(self.bgLayer, ccp(sdw * 0.5,sdh-30), getlocal("activity_qcbs_iNeedTrade"), G_getLS(20, 18), 200, {anchorCcp = ccp(0.5,0.5), lbType="center"}) 

    local selectedAreaLayer = CCNode:create()
    selectedAreaLayer:setAnchorPoint(ccp(0,0.5))
    selectedAreaLayer:setPosition(0,sdh-156)
    self.bgLayer:addChild(selectedAreaLayer)
    selectedAreaLayer:setTag(2001)
    -- local selectedAreaLayer = G_addNode(self.bgLayer, ccp(sdw * 0.5, sdh - 156), {anchorCcp = ccp(0.5,0.5), size = CCSizeMake(sdw, 100), tag = 2001})

    local applicantId = trade[1] --发起交换申请的uid
    local receiveFragId, costFragId = trade[3], trade[4]
    local receiveFragIcon, costFragIcon
    local targetAddBtn, costAddBtn

    local tradeArrowSp = G_addSp(selectedAreaLayer, ccp(sdw * 0.5, G_getH(selectedAreaLayer) * 0.5), "ac_qcbs_trans.png", {anchorCcp = ccp(0.5,0.5), scale = 0.8})

    local receive,cost = {},{}
    receive.qcbs = {{}}
    cost.qcbs = {{}}
    receive.qcbs[1][""..trade[3]]=1
    receive.qcbs[1].index=1
    cost.qcbs[1][""..trade[4]]=1
    cost.qcbs[1].index=1
    local receiveFrag, costFrag = FormatItem(receive)[1],FormatItem(cost)[1]
    -- local receiveFrag = getItemFromServer(string.format("active_qcbs_%s", receiveFragId), 1)

    local receiveFragIcon = G_getItemIcon(receiveFrag, 100, false, self.layerNum, function ( ... )
        return false
    end)
    receiveFragIcon:setAnchorPoint(ccp(0.5,0.5))
    receiveFragIcon:setPosition(ccp(158, G_getH(selectedAreaLayer) * 0.5))
    selectedAreaLayer:addChild(receiveFragIcon, 3)
    G_addWrapLb(selectedAreaLayer, ccp(G_getPx(receiveFragIcon)+25, G_getPy(receiveFragIcon) + 50 + 2), getlocal("activity_qcbs_acquire"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})


    -- local costFrag = getItemFromServer(string.format("active_qcbs_%s", costFragId), 1)

    local costFragIcon = G_getItemIcon(costFrag, 100, false, self.layerNum, function ( ... )
        return false
    end)
    costFragIcon:setAnchorPoint(ccp(0.5,0.5))
    costFragIcon:setPosition(ccp(sdw - 158, G_getH(selectedAreaLayer) * 0.5))
    selectedAreaLayer:addChild(costFragIcon, 3)

    G_addWrapLb(selectedAreaLayer, ccp(G_getPx(costFragIcon)+25, G_getPy(costFragIcon) + 50 + 2), getlocal("activity_qcbs_cost"), G_getLS(18, 16), 125, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom})   

    --交换
    local confirmBtn, confirmMenu = G_createBotton(self.bgLayer, ccp(sdw * 0.5, 78), {getlocal("confirm"), G_getLS(20, 18)}, "newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", function (...)
        
        local num = acQcbsVoApi:getFragNum(costFragId)
        if num < 1 then --数量不足
            do return end
        end

        local contentTb = {}
        contentTb[1] = getlocal("activity_qcbs_tradeSecondConfirmTip", {receiveFrag.name, costFrag.name})
        contentTb[2] = {G_ColorWhite, G_ColorGreen, G_ColorWhite, G_ColorRed, G_ColorWhite}
        G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), contentTb, false, function ( ... )
            acQcbsVoApi:sendRequest("accept", {luid = applicantId}, function (args)
                if callback then
                    callback(args)
                end
                close()
                G_dadian2(string.format("acQcbsa_%s", receiveFragId), 1)
                G_dadian2(string.format("acQcbsc_%s", costFragId), 1)
            end) 
        end, nil, nil, nil, nil, nil, nil, true, true)

    end, 0.7, -(self.layerNum - 1) * 20 - 4)
    
    -- G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW,G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 0.8 * 255})
    
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function acQcbsSmallDialog:showUncompleteTradeRewardSmallDialog(trade, callback, layerNum)
    acQcbsSmallDialog:new():initUncompleteTradeRewardSmallDialog(trade, callback, layerNum)
end

function acQcbsSmallDialog:initUncompleteTradeRewardSmallDialog(trade, callback, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.isTouch = false

    local sdw, sdh = 590, 200

    self.dialogLayer = CCLayer:create()
    local vo = acQcbsVoApi:getAcVo()
    local str = getlocal("activity_qcbs_unComplete")
    if vo.appear > 1 then
        str = getlocal("activity_qcbs_unComplete_v" .. vo.appear)
    end
    local tipLb = GetTTFLabelWrap(str, G_getLS(24, 20), CCSizeMake(500, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    
    local iconWidth = 100
    sdh = sdh + G_getH(tipLb) + 30 + iconWidth

    self.bgLayer = G_getNewDialogBg(CCSizeMake(sdw, sdh), getlocal("activity_qcbs_trade"), G_getLS(28, 24), nil, self.layerNum, true, function ( ... )

        self:close()

    end)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:show()

    tipLb:setAnchorPoint(ccp(0.5, 1))
    tipLb:setPosition(ccp(sdw * 0.5, sdh - 66 - 15))
    self.bgLayer:addChild(tipLb)

    local receiveFragId
    if acQcbsVoApi:isHasTraded(trade) then
        receiveFragId = trade[4]
    else
        receiveFragId = trade[3]
    end

    local item={}
    item.qcbs = {{}}
    item.qcbs[1][""..receiveFragId]=1
    item.qcbs[1].index=1
    local uncompleteFrag= FormatItem(item)[1]
    -- local uncompleteFrag = getItemFromServer(string.format("active_qcbs_%s", receiveFragId), 1)
    local fragIcon = G_getItemIcon(uncompleteFrag, iconWidth, false, self.layerNum, function ( ... )
        return false
    end)
    fragIcon:setAnchorPoint(ccp(0.5,0.5))
    fragIcon:setPosition(ccp(sdw * 0.5, G_getPy(tipLb) - G_getH(tipLb) - 25 - iconWidth * 0.5))
    self.bgLayer:addChild(fragIcon)

    local getBtn, getMenu = G_createBotton(self.bgLayer, ccp(sdw * 0.5, 55), {getlocal("daily_scene_get"), G_getLS(20, 18)}, "newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", function (...)

        acQcbsVoApi:sendRequest("receive", {}, function (ret)
            if callback then
                callback()
            end
            self:close()
        end)
    
    end, 0.7, -(self.layerNum - 1) * 20 - 4)

    G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW,G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 0.8 * 255})
    
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function acQcbsSmallDialog:dispose()
end

return acQcbsSmallDialog
