--[[
	新人礼包
]]

local crazytankNewJoinDialog = class("crazytankNewJoinDialog", smallDialog:new())

function crazytankNewJoinDialog:dispose()
    -- eventDispatcher:removeEventListener("user.pay.push",self.pushListener)
    base:removeFromNeedRefresh(self)

    if self.isNewCfg then
        G_rp("public/crazytank/acCrazytankFirst_v2", 1)
    else
        G_rp("public/crazytank/acCrazytankFirst", 1)
        G_rp("public/crazytank/acCrazytankFirst_smoke", 1)
        G_rp("public/crazytank/acCrazytankFirst_fire", 1, true)
    end
    G_rp("public/yellowFlicker",1,true)

    self.isNewCfg = nil
    crazytankVoApi:setCurChoseAwardIndexInTb()--清空记录 玩家再开板子从新去选
    crazytankVoApi:clearChoseAwardAnyTbByCloseDialog()
    crazytankVoApi:removeShowedDialog(self)
end

function crazytankNewJoinDialog:close()
    if self.clickBtnFlag then
        G_SyncData(function()
            self.super.close(self)
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
        end)
    else
        self.super.close(self)
    end
end

function crazytankNewJoinDialog:ctor(layerNum)
    self.clickBtnFlag = false
    crazytankVoApi:addShowedDialog(self)
    crazytankVoApi:setCurChoseAwardIndexInTb()--清空记录 玩家再开板子从新去选
    local isNewCfg = crazytankVoApi:isNewGiftCfg()
    self.isNewCfg = isNewCfg
    if self.isNewCfg then
        G_ap("public/crazytank/acCrazytankFirst_v2", 1)
    else
        G_ap("public/crazytank/acCrazytankFirst", 1)
        G_ap("public/crazytank/acCrazytankFirst_smoke", 1)
        G_ap("public/crazytank/acCrazytankFirst_fire", 1, true)
    end
    G_ap("public/yellowFlicker",1,true)

    self:refreshTv()

    G_setCache("CTNewJoinDialog"..G_getWeeTs(base.serverTime),"1")
    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum
    self.dialogLayer=CCLayer:create()
    self:show()
    local function touchLuaSpr()
        self:close()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:setOpacity(255 * 0.65)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    
    local bgSpStr = "acCrazytankFirst_bigbg.png"
    if self.isNewCfg then
        bgSpStr = "acCrazytankFirst_bigbg2.png"
    end
    
    local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/"..bgSpStr, ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5), 
                    { layerNum = self.layerNum, touchNum = 2 , anchorCcp = ccp(0.5, 0.5)})
    self.bg = bg
    G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, -50 ), getlocal("crazytank_first_close"), G_getLS(26, 22), G_getW(bg), 
            { lbType = "center" , anchorCcp = ccp(0.5, 1), fColor = G_ColorGray2})


    --图标

    local endRolePos = ccp(G_getW(bg) * 0.5, G_getH(bg) * 0.5 - 100 + 270  )
    local beginRolePos = ccp(endRolePos.x + 340, endRolePos.y + 400)
    local roleNode = CCNode:create()
    bg:addChild(roleNode)
    roleNode:setPosition(beginRolePos)

    local addPosy = 0
    local addLbPosx = 0
    local addLbPosy = 0
    local desStr = ""
    local useLbWidth = 0
    local lbColor = G_ColorWhite

    if not self.isNewCfg then
        local roleSp = G_addSp_noPlist(roleNode, "public/crazytank/acCrazytankFirst_role.png", 
                                ccp(0, 0), {anchorCcp = ccp(0.5, 0.5)})
        roleSp:setOpacity(0)

        do 
            local moveArr = CCArray:create()
            moveArr:addObject(CCMoveTo:create(0.85, ccp(endRolePos.x - 10, endRolePos.y - 10)))
            moveArr:addObject(CCMoveTo:create(0.15, endRolePos))
            roleNode:runAction(CCSequence:create(moveArr))
            roleSp:runAction(CCFadeIn:create(0.5))

            local smokeBg = G_addSp3(roleSp, ccp(G_getW(roleSp) - 100 , G_getH(roleSp) * 0.5 - 140 ), "acCrazytankFirst_smoke1.png", 
                                { rotate = 140, anchorCcp = ccp(0.5, 0.5)})
       
            local pzArr = CCArray:create()
            for kk = 1, 11 do
                local nameStr = "acCrazytankFirst_smoke"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.11)
            local smokeArr = CCArray:create()
            smokeArr:addObject(CCAnimate:create(animation))
            smokeArr:addObject(CCCallFunc:create(function()
                smokeBg:removeFromParentAndCleanup(true)
            end))        
            smokeBg:runAction(CCSequence:create(smokeArr))

        end

        addPosy =  G_getH(roleSp) * 0.5
        desStr = getlocal("crazytank_first_buytip")
        useLbWidth = 30
        addLbPosy = 9
        lbColor = ccc3(251, 225, 137)
    else
        addPosy =  -40
        desStr = getlocal("crazytank_first_buytip2")
        addLbPosx = 5
        addLbPosy = 7
        useLbWidth = -150
    end
    --定制
        local desBg = G_addSp3(bg, ccp(0, endRolePos.y + addPosy - 150), "acCrazytankFirst_infobg.png", {anchorCcp = ccp(0, 0)})
        G_addWrapLb2(desBg, ccp(25 + addLbPosx, G_getH(desBg) * 0.5 + addLbPosy), desStr, G_getLS(24, 22), G_getW(desBg) - useLbWidth , 
                { fColor = lbColor, bold = true, anchorCcp = ccp(0, 0.5)})

    self.selectedTabIndex = 1 --默认选第一个
    crazytankVoApi:setNewJoinSelectTabIndex(self.selectedTabIndex)
    --显示奖励
    local tvWidth = G_getW(bg)
    local cellSize = CCSizeMake(tvWidth, 300 )
    local tvSize = CCSizeMake(tvWidth, cellSize.height )
    self.tv = G_createTableView(tvSize,  1, cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, -20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bg:addChild(self.tv, 1)    


    --三个按钮
    local btnCellWidth = nil
    self.itemSpace = 3 --按钮间隔
    if SizeOfTable(self.giftList) == 3 then
        btnCellWidth = G_getW(bg)
    else
        local width = G_getW(bg) - (201 * 3 + self.itemSpace * 2)
        btnCellWidth = width + (201 * SizeOfTable(self.giftList) + self.itemSpace * (SizeOfTable(self.giftList) - 1) )
    end

    local btnCellSize = CCSizeMake(btnCellWidth, 120 )
    local btnTvSize = CCSizeMake(G_getW(bg), btnCellSize.height )
    self.btntv = G_createTableView(btnTvSize,  1, btnCellSize, handler(self, self.tabTableCellAtIndex), true)
    self.btntv:setAnchorPoint(ccp(0, 0))
    self.btntv:setPosition(0, G_getPy(self.tv) + tvSize.height - 30 )
    self.btntv:setMaxDisToBottomOrTop(0)
    self.btntv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 7)
    bg:addChild(self.btntv, 1)    
    if not self.isNewCfg then
        do
            local fireArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "acCrazytankFirst_fire"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                fireArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(fireArr)
            animation:setDelayPerUnit(0.1)


            local fireSp = G_addSp3(bg, ccp( G_getW(bg) * 0.5 , G_getPy(self.btntv) + 35 ), "acCrazytankFirst_fire1.png", { scale = 2, zorder = 0, anchorCcp = ccp(0.5, 0)})
            G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
            fireSp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        end
    end
    -- self.pushListener= function(event,data)
    --     crazytankVoApi:sockRequest("get", {}, function ()
    --         eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    --         eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
    --         eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox.equip"})

    --         local tipStr = getlocal("vip_tequanlibao_goumai_success")
    --         --飘字
    --         smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
    --                 tipStr, 28)
    --         self.rechargeId = nil
    --         self:refreshTv()
    --     end)
    -- end
    -- eventDispatcher:addEventListener("user.pay.push",self.pushListener) 
    base:addNeedRefresh(self)
end

--三个页签按钮
function crazytankNewJoinDialog:tabTableCellAtIndex(cell, cSize, idx, cellCount)
    local cellW, cellH = cSize.width, cSize.height
    local btnNum = SizeOfTable(self.giftList)

    local isize = 201
    local firstPosX = G_getCenterSx(cSize.width, isize, btnNum, self.itemSpace)


    for index = 1, btnNum do
        local info = self.giftList[index]
        local pic1 = nil
        if self.selectedTabIndex == index then
            pic1 = "acCrazytankFirst_btn" .. index ..  "_1.png"
        else
            pic1 = "acCrazytankFirst_btn" .. index ..  "_2.png"
        end
        
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * self.itemSpace - isize / 2
        
        local btn = G_createBotton(cell, ccp(px, cSize.height * 0.5), nil, pic1, pic1, pic1, function (...)
            if self.btntv and self.btntv:getIsScrolled() then
                return --滑动不让点
            end

            if self.selectedTabIndex == index then --点同一个按钮
                return 
            end
            self.selectedTabIndex = index
            crazytankVoApi:setNewJoinSelectTabIndex(index)
            self:refreshTv()
        end, 1, -(self.layerNum - 1) * 20 - 6, 5, nil, ccp(0.5, 0.5))

        --文字
        local strIndex = index
        if self.isNewCfg then
            strIndex = strIndex + 3
        end
        local btnStr = getlocal("crazytank_first_tab" .. strIndex )
        G_addWrapLb2(btn, ccp(10, G_getH(btn) * 0.5 - 6), btnStr, G_getLS(30, 25), G_getW(btn), 
                        { fColor = G_ColorBlack, anchorCcp = ccp(0,0.5)})

        if info.isBuy then
            local buySp = G_addSp3(btn, ccp(G_getW(btn)* 0.5, G_getH(btn) * 0.5 - 5 ), "crazytank_circle_flagbg.png",
                            {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(buySp, ccp(G_getW(buySp) * 0.5, G_getH(buySp) * 0.5), getlocal("hasBuy"), 20, 
                            { rotate = -23, bold = true, anchorCcp = ccp(0.5, 0.5)})
    
        end
    end
       
end

--奖励内容
function crazytankNewJoinDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local info = self.giftList[self.selectedTabIndex]
    self.rechargeId = nil

    local py = 65
    --提示
    -- local tipLb = G_addWrapLb2(cell, ccp(cSize.width * 0.5, py ), getlocal("crazytank_first_buytip"), G_getLS(22, 20), cSize.width * 0.8, 
    --                     { lbType = "center" , anchorCcp = ccp(0.5, 0)})
    -- py = py + G_getH(tipLb) + 40


    local chargeId = info.pid
    if G_isGermony() then
        chargeId = info.depid
    end
    local payNum = info.rmb
    local cost = info.gems
    local isMoneyPurchase = G_isMoneyPurchase(chargeId)
    if isMoneyPurchase then
        payStr = G_getRechargeMoney(payNum, chargeId)
    else 
        payStr = getlocal("warTale_lb7", {cost})
    end
    self.btnStr = payStr

    if info.isBuy then
        payStr = getlocal("hasBuy")
    end

    --购买的按钮
    local btn = G_createBotton(cell, ccp(cSize.width * 0.5, py), {payStr, G_getLS(30, 25), G_ColorBlack}, "acCrazytankFirst_buybtn.png", "acCrazytankFirst_buybtn.png", "acCrazytankFirst_buybtn.png", function (...)
        if crazytankVoApi:isHasLastLotteryEquip() then
            local tipStr = getlocal("crazytank_first_no_tip")
            --飘字
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)
            return
        end
     
        if self.isNewCfg and  not crazytankVoApi:getCurChoseAwardIndexInTb(crazytankVoApi:getNewJoinSelectTabIndex( )) then
            G_showTipsDialog(getlocal("crazytank_zbChoseBySelfErrorTip1"))
            do return end
        end

        self.clickBtnFlag = true
        
        if isMoneyPurchase then
            self:close()
            --去充值
            G_rechargeHandler(chargeId, payNum, nil, self.layerNum + 1)
            --需要来个冷却倒计时
            self:setPurchaseCooling(chargeId)            
        else 
            --金币不足弹充值金币
            chargeId = info.id
            local gems = playerVoApi:getGems()
            if cost > gems then
                GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
            else
                local descTb = {getlocal("jxcard_res_operateTip3", {cost}), {nil, G_ColorYellowPro2, nil}}
                local cmd = self.isNewCfg and "active.packbuy" or "active.buy"

                G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()
                    crazytankVoApi:sockRequest(cmd, {id = chargeId,t=self.choseAwardIndex}, function()
                        playerVoApi:setGems(playerVoApi:getGems() - cost)
                        local tipStr = getlocal("vip_tequanlibao_goumai_success")
                        --飘字
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                tipStr, 28)

                        crazytankVoApi:sockRequest("get", {}, function ()
                            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox.equip"})
                            self:refreshTv()
                        end)
                    end)   
                end)
            end
        end 
    end, 1, -(self.layerNum - 1) * 20 - 4, 5)
    self.btnBuy = btn

    if info.isBuy then
        btn:setEnabled(false)
    end
    local addPosx = 200
    if self.isNewCfg then
        addPosx = 130
    end
    --播放按钮
    local playBtn = G_createBotton(cell, ccp(cSize.width * 0.5 + addPosx, py), nil, "acCrazytankFirst_play.png", "acCrazytankFirst_play.png", "acCrazytankFirst_play.png", function (...)
        local choseType
        if self.isNewCfg then
            choseType = 1
        end
        local data = crazytankVoApi:getBattleDataInCrazytankNewJoinDialog(choseType)
        if not data then
            print " ====== e r r o r : battledata is nil ======"
            do return end
        end
        local d = G_Json.decode(data)
        d.data.report.p[1].t[1][1] = 35
        d.data.isPreview = true --是否是预览
        
        local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
        battleScene:getInstance():init(d.data, self.layerNum + 1)

    end, 1, -(self.layerNum - 1) * 20 - 4, 5)

    py = py + 50
    local height = cSize.height - py
    --奖励背景框
    local rewardBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, py) , "acCrazytankFirst_downbg.png", CCRect(8, 8, 1, 1),
                    CCSizeMake(600, height), {anchorCcp = ccp(0.5, 0)})

    local width = G_getW(rewardBg)
    local iconNum = SizeOfTable(info.rewardList)

    if self.isNewCfg then
        iconNum = iconNum + 1
        table.insert(info.rewardList,1,{})
    end

    local itemSpace = 10
    local isize = 100
    local firstPosX = G_getCenterSx(width, isize, iconNum, itemSpace)

    local py = G_getH(rewardBg) * 0.5
    local flickTb = info.fl or {} 
    for index, value in ipairs(info.rewardList) do
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
        if value and next(value) then
            local icon,iconScale
            local icon = G_getItemIcon2(value, isize, true, self.layerNum, function ( ... )
                if value.type == "ce" then
                    local eqlsit1 = crazytankVoApi:getCfg().eqlsit1
                    local eAttributes = G_clone(eqlsit1[value.key])
                    local lv = eAttributes.lv
                    local ra =  eAttributes.ra
                          eAttributes.lv = nil
                          eAttributes.ra = nil
                    local equip = crazytankVoApi:formatAEquip(value.key, lv, ra, eAttributes)

                    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                    crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true)
                else
                    return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
                end
            end, {isNumShow = false, priority = -(self.layerNum - 1) * 20 - 4})
            icon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(px, py)

            local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition( G_getW(icon) - 6, 6)
            rewardBg:addChild(icon)

            if value.type == "ce" then
                local level = crazytankVoApi:getCfg().eqlsit1[value.key].lv
                numLb:setString(getlocal("fightLevel", {level}))
            end

            icon:addChild(numLb,4)

            local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
            numBg:setAnchorPoint(ccp(1,0))
            numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
            numBg:setPosition(ccp(icon:getContentSize().width-5,5))
            numBg:setOpacity(150)
            icon:addChild(numBg,3)

            local indexChgNum = 0
            if self.isNewCfg then
                indexChgNum = -1
            end
            if flickTb[index + indexChgNum] == 1 then
                 local pW = G_getW(icon, true)
                 G_addRectFlicker2(icon, pW / 100 + 0.2, pW / 100 + 0.2, index, "y", nil, 10)
            end
        elseif self.isNewCfg and index == 1 then
            local isHasIt, awardData = crazytankVoApi:isBuyedInThisTabIndex(self.selectedTabIndex or 1)
            local choseIconSp,iconScale
            -- print("isHasIt-->>>",isHasIt)
            if isHasIt then
                choseIconSp = G_getItemIcon2(awardData, isize, true, self.layerNum, function ( ... )
                    if awardData.type == "ce" then
                        local eqlsit1 = crazytankVoApi:getCfg().eqlsit1
                        local eAttributes = G_clone(eqlsit1[awardData.key])
                        local lv = eAttributes.lv
                        local ra =  eAttributes.ra
                              eAttributes.lv = nil
                              eAttributes.ra = nil
                        local equip = crazytankVoApi:formatAEquip(awardData.key, lv, ra, eAttributes)

                        local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                        crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true)
                    else
                        return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, awardData, nil, nil, nil, nil, true)
                    end
                end, {isNumShow = false, priority = -(self.layerNum - 1) * 20 - 4})
                choseIconSp:setTouchPriority(-(self.layerNum-1) * 20 - 2)
                choseIconSp:setAnchorPoint(ccp(0.5, 0.5))
                choseIconSp:setPosition(px, py)

                local numLb=GetTTFLabel("x"..FormatNumber(awardData.num),20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition( G_getW(choseIconSp) - 6, 6)
                rewardBg:addChild(choseIconSp)

                if awardData.type == "ce" then
                    local level = crazytankVoApi:getCfg().eqlsit1[awardData.key].lv
                    numLb:setString(getlocal("fightLevel", {level}))
                end

                choseIconSp:addChild(numLb,4)

                local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                numBg:setAnchorPoint(ccp(1,0))
                numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
                numBg:setPosition(ccp(choseIconSp:getContentSize().width-5,5))
                numBg:setOpacity(150)
                choseIconSp:addChild(numBg,3)

                local pW = G_getW(choseIconSp, true)
                G_addRectFlicker2(choseIconSp, pW / 100 + 0.2, pW / 100 + 0.2, 1, "y", nil, 10)
            else
                self.realChoseIconSp = nil
                local choseAward = crazytankVoApi:getChoseAwardInNewGiftCfg()
                local priority = -(self.layerNum-1) * 20 - 3
                choseIconSp = G_addSp3(rewardBg,ccp(px,py),"crazytank_eqk.png",{childNum=4,anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum + 1, scale=100/78, clickWait=true,  priority = priority, callFun = function (...)
                        local function choseHandl( )
                           local choseAward = crazytankVoApi:getChoseAwardInNewGiftCfg()
                           self:refreshChoseIcon(choseIconSp,choseAward)
                        end

                        local poolIndx = info.pool
                        local choseAwardTb = self.choseAwardTb[poolIndx].prop
                        crazytankVoApi:openChoseAwardDialog(self.layerNum + 1,{choseAwardTb = choseAwardTb},choseHandl)
                    end,})
                self:refreshChoseIcon(choseIconSp,choseAward)
                local pW = G_getW(choseIconSp, true)
                G_addRectFlicker2(choseIconSp, pW / 100 - 0.05, pW / 100 - 0.05, 1, "y", nil, 10)
            end
        end
    end
    
    local downDescStr = "crazytank_newGiftDowTitle"..( ( self.isNewCfg and 3 or 0 ) + self.selectedTabIndex )
    G_addLb(cell,ccp(cSize.width * 0.5, py + 33),getlocal(downDescStr),G_getLS(20,14),{anchorCcp=ccp(0.5,0),fColor=G_ColorYellowPro})
end

function crazytankNewJoinDialog:refreshChoseIcon(choseIconSp,choseAward)
    if not choseIconSp then 
        do return end
    end

    if self.realChoseIconSp and tolua.cast(self.realChoseIconSp, "CCSprite") then
        self.realChoseIconSp:removeFromParentAndCleanup(true)
    end
    self.realChoseIconSp = nil

    if choseAward then
        -- print("choseAward---.idx--->>>",choseAward.index)
        self.choseAwardIndex = choseAward.index
        local isize = 78
        local iconSp = G_getItemIcon2(choseAward, isize, false)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(getCenterPoint(choseIconSp))
        choseIconSp:addChild(iconSp)

        local numLb=GetTTFLabel("x"..FormatNumber(choseAward.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition( G_getW(iconSp) - 6, 6)

        if choseAward.type == "ce" then
            local level = crazytankVoApi:getCfg().eqlsit1[choseAward.key].lv
            numLb:setString(getlocal("fightLevel", {level}))
        end
        numLb:setScale(78 / 100)
        iconSp:addChild(numLb,4)

        local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        numBg:setAnchorPoint(ccp(1,0))
        numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        numBg:setPosition(ccp(iconSp:getContentSize().width-5,5))
        numBg:setOpacity(150)
        iconSp:addChild(numBg,3)

        self.realChoseIconSp = iconSp

    else
        local plusSp = G_addSp3(choseIconSp,getCenterPoint(choseIconSp),"acCrazytankFirst_plusBtn.png",{anchorCcp=ccp(0.5,0.5)})
        self.realChoseIconSp = plusSp
    end
    
end

function crazytankNewJoinDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankNewJoin", rechargeId)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankNewJoinDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankNewJoin", rid)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            self.btnBuy:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.btnStr)
            self.btnBuy:setEnabled(true)
            --结束
            self.rechargeId = nil
        end
    end
end

function crazytankNewJoinDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end
end

function crazytankNewJoinDialog:refreshTv()
    self.giftList,_,self.choseAwardTb = crazytankVoApi:getFirstGiftData()

    if self.btntv then --刷新页面
        self.btntv:reloadData()
    end
    if self.tv then --刷新页面
        self.tv:reloadData()
    end
end


return crazytankNewJoinDialog