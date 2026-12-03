acCzzjTab2 = {}

function acCzzjTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.timesLbs = {}
    self.arrowArr = {}
    return nc
end

function acCzzjTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end
function acCzzjTab2:updateUI()
    local acVo = acCzzjVoApi:getAcVo()

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gems / acVo.rechargeNum[#acVo.rechargeNum] * 100)


    for key, value in pairs(self.arrowArr) do
        local state = acCzzjVoApi:getRechargeState(key)
        local str = state == 1 and "ac_czzj_jj2.png" or "ac_czzj_jj1.png"
        G_changeSprite(value, str)
    end

    self.progressLb:setString(getlocal("activity_czzj_tab2_gems_num", {acVo.gems}))
    -- for i = 1, 3 do
    --     self.progressLb:setString(getlocal("activity_czzj_tab2_gems_num", {acVo.gems}))
    --     self.timesLbs[i]:setString(getlocal("activity_czzj_tab2_times", {acVo.buynum[i], acVo.shopList[i].limit}))

    --     if(acVo.shopList[i].limit - acVo.buynum[i] < 1)then
    --         self.timesLbs[i]:setColor(G_notOwnedColor)
    --     else
    --         self.timesLbs[i]:setColor(G_textColor)
    --     end
    -- end

    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            -- if self.parent ~= nil then
            --     self.parent:close()
            -- end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acCzzjTab2:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
     end

    local acVo = acCzzjVoApi:getAcVo()
    self.vo = acVo
    local yScreenPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yScreenPosOffset = 1136 - 960
    end

    local function bgClick(...)
    end
    -- local backSprite = CCSprite:createWithSpriteFrameName("acCzzj_upBg.png")
    -- backSprite:setAnchorPoint(ccp(0.5, 1))
    -- backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    -- self.bgLayer:addChild(backSprite)

    -- local acVo = acCzzjVoApi:getAcVo()
    -- local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    -- local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    -- messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    -- messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    -- self.bgLayer:addChild(messageLabel)
    
    -- local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_czzj_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    -- self.bgLayer:addChild(desTv)
    -- desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    -- desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setFontSize(20)
    -------------------------------------------------------------------
    local yPosOffset = 25 + yScreenPosOffset / 4

    -- local function bgClick( ... )
    --     -- body
    -- end
    -- local backSprite1=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),bgClick)
    -- backSprite1:setContentSize(CCSizeMake(580,210+yScreenPosOffset/4))
    -- backSprite1:setAnchorPoint(ccp(0.5,0.5))
    -- backSprite1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-400+30-yPosOffset))
    -- self.bgLayer:addChild(backSprite1)


    local backSprite1 = G_addSp(self.bgLayer,ccp(G_SW /2,G_SH - 475),"ac_czzj_zk_tf.png",{childNum = -1,anchorCcp = ccp(0.5,0)})

    local midDescLb = GetTTFLabelWrap(getlocal("activity_czzj_tab2_mid_desc"), G_getLS(20,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescLb,1)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 265))
    midDescLb:setColor(ccc3(255,227,122))

    G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 303),"ac_czzj_gem_fl.png",{anchorCcp = ccp(0.5,0.5)})

    local progressLb = GetTTFLabel(getlocal("activity_czzj_tab2_gems_num", {acVo.gems}), G_t5)
    progressLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(progressLb,1)
    progressLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 303))
    self.progressLb = progressLb

    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 350), 101, 102, " ", "ac_czzj_pro1.png", "ac_czzj_pro.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gems / acVo.rechargeNum[#acVo.rechargeNum] * 100)

    local barStartX = (G_VisibleSizeWidth - timerSprite:getContentSize().width)/2-5
    local width = timerSprite:getContentSize().width
    local progressTotal = acVo.rechargeNum[#acVo.rechargeNum]
    
    local arrow1Sp = CCSprite:createWithSpriteFrameName("ac_czzj_jj1.png")
    arrow1Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(arrow1Sp,5)
    arrow1Sp:setPosition(ccp(barStartX + (acVo.rechargeNum[1]/progressTotal)*width, G_VisibleSizeHeight -350))

    local arrow1Lb = GetTTFLabel(acVo.rechargeNum[1], 18)
    arrow1Lb:setAnchorPoint(ccp(0.5, 0.5))
    arrow1Lb:setColor(ccc3(255,227,122))
    self.bgLayer:addChild(arrow1Lb,1)
    arrow1Lb:setPosition(ccp(barStartX + (acVo.rechargeNum[1]/progressTotal)*width, G_VisibleSizeHeight -382))

    local arrow2Sp = CCSprite:createWithSpriteFrameName("ac_czzj_jj1.png")
    arrow2Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(arrow2Sp,5)
    arrow2Sp:setPosition(ccp(barStartX + ((acVo.rechargeNum[2])/progressTotal)*width, G_VisibleSizeHeight -350))

    local arrow2Lb = GetTTFLabel(acVo.rechargeNum[2], 18)
    arrow2Lb:setAnchorPoint(ccp(0.5, 0.5))
    arrow2Lb:setColor(ccc3(255,227,122))
    self.bgLayer:addChild(arrow2Lb)
    arrow2Lb:setPosition(ccp(barStartX + ((acVo.rechargeNum[2])/progressTotal)*width, G_VisibleSizeHeight -382))

    local arrow3Sp = CCSprite:createWithSpriteFrameName("ac_czzj_jj1.png")
    arrow3Sp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(arrow3Sp,5)
    arrow3Sp:setPosition(ccp(barStartX + ((acVo.rechargeNum[3])/progressTotal)*width, G_VisibleSizeHeight -350))

    local arrow3Lb = GetTTFLabel(acVo.rechargeNum[3], 18)
    arrow3Lb:setColor(ccc3(255,227,122))
    arrow3Lb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(arrow3Lb,1)
    arrow3Lb:setPosition(ccp(barStartX + ((acVo.rechargeNum[3])/progressTotal)*width, G_VisibleSizeHeight -382))
    self.arrowArr = {arrow1Sp,arrow2Sp,arrow3Sp}
    local function touch(tag, object)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum + 1)
    end
    local payBtn = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", touch, nil, getlocal("recharge"), 25, 0)
    payBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- payBtn:setScale(0.8)
    local payMenu = CCMenu:createWithItem(payBtn)
    payMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    payMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 432))
    self.bgLayer:addChild(payMenu,1)
    
    yPosOffset = 10+yPosOffset + yScreenPosOffset / 2

    -- local backSprite2=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),bgClick)
    -- backSprite2:setContentSize(CCSizeMake(580,420+yScreenPosOffset/4))
    -- backSprite2:setAnchorPoint(ccp(0.5,0.5))
    -- backSprite2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-720+35-yPosOffset))
    -- self.bgLayer:addChild(backSprite2)

    -- local startPoint = 120
    -- local interval = 200
    -- for i = 1, 3 do
    --     local rechargeDescLb = GetTTFLabelWrap(getlocal("activity_czzj_tab2_recharge_desc", {acVo.rechargeNum[i]}), 18,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    --     rechargeDescLb:setAnchorPoint(ccp(0.5, 0))
    --     self.bgLayer:addChild(rechargeDescLb)
    --     rechargeDescLb:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - 520 - yPosOffset-10))

    --     local originPriceDescLb = GetTTFLabel(getlocal("activity_czzj_tab2_origin_price"), G_t5)
    --     originPriceDescLb:setAnchorPoint(ccp(1, 0.5))
    --     self.bgLayer:addChild(originPriceDescLb)
    --     originPriceDescLb:setVisible(G_getLS(true,false))
    --     originPriceDescLb:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 710 - yPosOffset))

    --     local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    --     originGemsSp:setAnchorPoint(ccp(0, 0.5))
    --     self.bgLayer:addChild(originGemsSp)
    --     originGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 710 - yPosOffset))

    --     local originPriceLb = GetTTFLabel(acVo.shopList[i].showValue, G_t5)
    --     originPriceLb:setAnchorPoint(ccp(0, 0.5))
    --     self.bgLayer:addChild(originPriceLb)
    --     originPriceLb:setColor(G_notOwnedColor)
    --     originPriceLb:setPosition(ccp(startPoint + (i - 1) * interval + 32 - 20, G_VisibleSizeHeight - 710 - yPosOffset))

    --     CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --     CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --     spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
    --     spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
    --     CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    --     CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    --     local lineSp = CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
    --     lineSp:setAnchorPoint(ccp(0.5, 0.5))
    --     lineSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - 710 - yPosOffset))
    --     self.bgLayer:addChild(lineSp, 2)
    --     lineSp:setColor(G_ColorRed)
    --     lineSp:setScaleX((10 + originGemsSp:getContentSize().width + 10 + originPriceLb:getContentSize().width) / lineSp:getContentSize().width)
    --     -------------------------------------------------------------------
    --     local newPriceDescLb = GetTTFLabel(getlocal("activity_czzj_tab2_new_price"), G_t5)
    --     newPriceDescLb:setAnchorPoint(ccp(1, 0.5))
    --     self.bgLayer:addChild(newPriceDescLb)
    --     newPriceDescLb:setVisible(G_getLS(true,false))
    --     newPriceDescLb:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 745 - yPosOffset))
        
    --     local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    --     newGemsSp:setAnchorPoint(ccp(0, 0.5))
    --     self.bgLayer:addChild(newGemsSp)
    --     newGemsSp:setPosition(ccp(startPoint + (i - 1) * interval - 20, G_VisibleSizeHeight - 745 - yPosOffset))

    --     local newPriceLb = GetTTFLabel(acVo.shopList[i].price, 30)
    --     newPriceLb:setAnchorPoint(ccp(0, 0.5))
    --     self.bgLayer:addChild(newPriceLb)
    --     newPriceLb:setColor(G_ownedColor)
    --     newPriceLb:setPosition(ccp(startPoint + (i - 1) * interval + 32 - 20, G_VisibleSizeHeight - 745 - yPosOffset))
    --     -------------------------------------------------------------------
    --     local itemSp = G_getItemIcon(FormatItem(acVo.shopList[i].reward)[1], 140, true, self.layerNum + 1)
    --     itemSp:setAnchorPoint(ccp(0.5, 0.5))
    --     self.bgLayer:addChild(itemSp)
    --     itemSp:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - 610 - yPosOffset))
    --     itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)

    --     local timesLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {acVo.buynum[i], acVo.shopList[i].limit}), G_t5)
    --     timesLb:setAnchorPoint(ccp(0.5, 0.5))
    --     self.bgLayer:addChild(timesLb)
    --     timesLb:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - 790 - yPosOffset))
    --     self.timesLbs[i] = timesLb

    --     local function touch(tag, object)
    --         PlayEffect(audioCfg.mouseClick)
    --         local pid = "p"..FormatItem(acVo.shopList[i].reward)[1].id
    --         local prop2 = propCfg[pid]

    --         local function buyGems()
    --             G_closeAllCommonDialog()
    --             vipVoApi:showRechargeDialog(self.layerNum + 1)
    --         end

    --         -- 是否有权限购买
    --         if(acVo.gems < acVo.rechargeNum[i])then
    --             local num = acVo.rechargeNum[i] - acVo.gems
    --             local smallD = smallDialog:new()
    --             smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_czzj_tab2_gems_not_enough", {num}), nil, self.layerNum + 1)
    --             return
    --         end

    --         -- 是否有存货
    --         if(acVo.buynum[i] >= acVo.shopList[i].limit)then
    --             smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
    --             return
    --         end

    --         -- 钻石是否够用
    --         if playerVo.gems < acVo.shopList[i].price then
    --             local num = acVo.shopList[i].price - playerVo.gems
    --             local smallD = smallDialog:new()
    --             smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.shopList[i].price, playerVo.gems, num}), nil, self.layerNum + 1)
    --             return
    --         end

    --         local function duihuan(useNum)
    --             local function realSwitchSubTab(fn, data)
    --                 local ret, sData = base:checkServerData(data)
    --                 if ret == true and sData.data.czzj then
    --                     acCzzjVoApi:daDian(3 + i, useNum)
    --                     local acVo = acCzzjVoApi:getAcVo()
    --                     acVo:updateSpecialData(sData.data.czzj)
    --                     playerVoApi:setGems(playerVoApi:getGems() - useNum*acVo.shopList[i].price)

    --                     local award = FormatItem(sData.data.czzj.reward)
    --                     for k, v in pairs(award) do
    --                         local obj = v
    --                         G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
    --                     end
    --                     G_showRewardTip(award, true)
    --                     self:updateUI()
    --                 end
    --             end
    --             socketHelper:czzj_shop(i, useNum, realSwitchSubTab)
    --         end
    --         local maxNum = math.min(acVo.shopList[i].limit - acVo.buynum[i], math.floor(playerVo.gems / acVo.shopList[i].price))
    --         smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, FormatItem(acVo.shopList[i].reward)[1], duihuan, maxNum, true, "activity_czzj_need_point", acVo.shopList[i].price)
    --     end
    --     local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
    --     buyBtn:setAnchorPoint(ccp(0.5, 0.5))
    --     buyBtn:setScale(0.8)
    --     local buyMenu = CCMenu:createWithItem(buyBtn)
    --     buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    --     buyMenu:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - 835 - yPosOffset))
    --     self.bgLayer:addChild(buyMenu)
    -- end
    G_addSp_noPlist(self.bgLayer, "public/acCzzj/ac_czzj_zk_df.png", ccp(9,15), {anchorCcp=ccp(0,0)})
    
    self.shopData = acCzzjVoApi:getShopSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 480),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,480))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 1))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    self:updateUI()
end

function acCzzjTab2:eventHandler(handler,fn,idx,cel)
    -- local width = G_SW
    -- local height = 182
    -- local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.shopData)==nil)then
            return 0
        end
        return #self.shopData
    elseif fn=="tableCellSizeForIndex" then
        -- local num = math.ceil(SizeOfTable(self.shopData[idx + 1]) / 3)
        -- local top = 40 + 10
        -- local mid = (num - 1) * 20
        -- local cellH =  num * 177
        local height = self:getCellHeight(idx + 1)
        return  CCSizeMake(G_SW,height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local itemW1 = 148
        local midW1 = 20
        local sx = 75 + itemW1 / 2
        local cellData = self.shopData[idx + 1]
        local height = self:getCellHeight(idx + 1)
        if cellData then
            local str = getlocal("ac_czzj_cz_tips",{self.vo.rechargeNum[cellData[1].rechargeIndex]})
            local txtBg = G_addSp(cell,ccp(G_SW /2,height),"ac_czzj_cz_fl.png",{anchorCcp = ccp(0.5,1)})
            local txt = G_addWrapLb(txtBg,ccp(G_getW(txtBg) / 2,G_getH(txtBg) / 2),str,G_getLS(20,18),622,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
            
            -- local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,sx + itemW1 / 2,SizeOfTable(cellData))
            for key, value in pairs(cellData) do
                local xNum = key % 3
                if xNum == 0 then
                    xNum = 3
                end
                local x = sx + (xNum - 1) * (itemW1 + midW1)
                local yNum = math.ceil(key / 3)
                local y = height - 138.5 - (yNum - 1) * (177 + 20)
                local itemBg = G_addSp(cell, ccp(x,y), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 0.5)})
                local bW,bH = G_getW(itemBg),G_getH(itemBg)
                --奖励
                local rd = FormatItem(value.reward, nil, true)
                local icon = G_addItem(itemBg,self.layerNum,ccp(bW / 2, bH - 30),80,rd[1],{isShowNum = true,anchorCcp = ccp(0.5,1)})

                if rd[1] and rd[1].type == "p" then
                    G_showPropDetail2(rd[1].key,icon,nil,nil,self.layerNum,88,0)
                end

                -- 已经购买的次数
                local getLb = G_addLb(itemBg, ccp(bW / 2, 50),"", G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5), childNum=2})
               
                --购买按钮
                local function buyFunc(idx)
                    self:buyItem(idx)
                end
                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum + 1, ccp(bW / 2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {tag = value.sortIndex,touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                
                local itemIcon = G_addSp(buyItem, ccp(35, G_getH(buyItem) / 2), "IconGold.png", {anchorCcp=ccp(0.5, 0.5)})
                --原价
                local y_priceLb = G_addLb(buyItem, ccp(G_getPx(itemIcon) + 20, G_getH(buyItem) / 2),value.showValue, G_getLS(16,14), {fColor = ccc3(251,74,64),childNum=1})

                local priceLb = G_addLb(buyItem, ccp(G_getPx(y_priceLb) + G_getW(y_priceLb) + 7, G_getH(buyItem) / 2),value.price, G_getLS(18,16), {})
                
                local redLine = G_addSp(buyItem, ccp(G_getPx(y_priceLb) + G_getW(y_priceLb) / 2, G_getH(buyItem) / 2), "ac_czzj_xg.png", {anchorCcp = ccp(0.5,0.5)})

                --已售馨
                local ysx_lb = G_addLb(buyItem, ccp(G_getW(buyItem) / 2, G_getH(buyItem) / 2),getlocal("ac_yjqx_box_shop_tips"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5)})
                
                cellNode = {ysx_lb = ysx_lb,redLine = redLine,itemIcon = itemIcon,getLb = getLb,priceLb = priceLb,buyItem = buyItem,idx = value.index,y_priceLb = y_priceLb}
                
                self:updateCell(cellNode,value.index)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acCzzjTab2:getCellHeight(idx)
    local num = math.ceil(SizeOfTable(self.shopData[idx]) / 3)
    local top = 40 + 10
    local mid = num * 20
    local cellH =  num * 177
    local height = top + mid + cellH
    return height
end
--  1未售馨 2 已售馨 3未达到条件
function acCzzjTab2:updateCell(cell,idx)
    local getNum = self.vo.buynum[idx]
    local cellCfg = self.vo.shopList[idx]
    if cellCfg.limit then
        cell.getLb:setVisible(true)
        local str = cellCfg.limit - getNum
        cell.getLb:setString(str .. "/" .. cellCfg.limit)
        local state = acCzzjVoApi:checkShopListState(idx)
        cell.itemIcon:setVisible(state ~= 2)
        cell.priceLb:setVisible(state ~= 2)
        cell.y_priceLb:setVisible(state ~= 2)
        cell.redLine:setVisible(state ~= 2)
        cell.ysx_lb:setVisible(state == 2)
        cell.buyItem:setEnabled(state ~= 2)
    end
end

function acCzzjTab2:buyItem(idx)
    local cellCfg = self.vo.shopList[idx]
    local state = acCzzjVoApi:checkShopListState(idx)
    if state == 2 then  
    elseif state == 3 then 
        local str = getlocal("ac_czzj_cz_tips",{self.vo.rechargeNum[cellCfg.rechargeIndex]})
        G_showTipsDialog(getlocal(str))
    elseif state == 1 then 
        local cfg = self.vo.shopList[idx]
        local cost = {pic="IconGold.png",num=tonumber(cfg.price)}
        local rd = FormatItem(cfg.reward, nil, true)[1]
        local maxNum
        local haveGems = playerVoApi:getGems()
        local canNum = math.floor(haveGems / cfg.price)
        if cfg.limit then
            maxNum = cfg.limit - self.vo.buynum[idx]  
        else
            maxNum = canNum
        end
        maxNum = maxNum > canNum and canNum or maxNum
        if maxNum <= 0 then
            G_showTipsDialog(getlocal("noenough_prop1"))
            return 
        end
        local function confirmFunc(selectNum)
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.czzj then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acCzzjVoApi:updateData(sData.data.czzj)
                        FormatItem2(sData.data.czzj.reward, true, true)
                        self.shopData = acCzzjVoApi:getShopSortData()
                        self.tv:reloadData()
                        self:updateUI()
                        playerVoApi:setGems(playerVoApi:getGems()- cfg.price * selectNum)
                        -- self.parent:refreshRedPoint()
                    end
                end
            end
            socketHelper:czzj_shop(idx,selectNum,callback)
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = " "
        params.width = 540
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = confirmFunc
        params.dataTb.item = rd
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = maxNum
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = "IconGold.png", num = tonumber(cfg.price)}
        G_showSelectNumNewSD(params)
    end
end

function acCzzjTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
