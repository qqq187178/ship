--批量处理商品
local propBatchBusinessSmallDialog = class("propBatchBusinessSmallDialog", smallDialog:new())

function propBatchBusinessSmallDialog:showBuyDialog(targetItem, costItem, maxNum, callback, layerNum, extra)
    local sd = propBatchBusinessSmallDialog:create()
    sd:initBuyDialog(targetItem, costItem, maxNum, callback, layerNum, extra)
end

function propBatchBusinessSmallDialog:initBuyDialog(targetItem, costItem, maxNum, callback, layerNum, extra)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback = callback

    self.maxNum = maxNum
    self.buyNum = 1

    local extParams = extra or {}
    local isCrazyTank = extParams.isCrazyTank

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)

    local bgWidth, bgHeight = 550, 30
    local rIconSize, sliderHeight = 90, 42
    
    bgHeight = bgHeight + sliderHeight + 30 + 40 + 50 + 60

    self.boundaryLayer = CCNode:create()
    self.boundaryLayer:setContentSize(CCSizeMake(bgWidth, 0))
    
    local nameFontSize, descFontSize = G_getLS(22, 20), G_getLS(20, 18)
    local posy = 0

    local targetRewardSp
    local targetRewardNameStr, targetDescStr = "", ""

    local rewardTypeTb = G_getConfig('rewardForm.ctoserver')
    if targetItem.type and G_contains_key(rewardTypeTb, targetItem.type) then --符合前端奖励格式的都可以用G_getItemIcon2或G_getItemIcon来显示道具图标、名称、描述等信息
        targetRewardSp = G_getItemIcon2(targetItem, rIconSize, false, self.layerNum, nil, {anchorCcp = Anchor.MiddleCenter, priority = -(self.layerNum - 1) * 20 - 4})
        self.boundaryLayer:addChild(targetRewardSp)
        targetRewardNameStr, targetDescStr = targetItem.name, getlocal(targetItem.desc)
    else
        targetRewardSp = G_addSp_noTouch(self.boundaryLayer, ccp(0, 0), targetItem.pic, {anchorCcp = Anchor.MiddleCenter})
        targetRewardNameStr, targetDescStr = targetItem.name, targetItem.desc
    end

    targetRewardSp:setScale(rIconSize / G_getW(targetRewardSp))
    local rIconHeight = G_getH(targetRewardSp, true)
    targetRewardSp:setPosition(ccp(30 + rIconSize * 0.5, posy - rIconHeight * 0.5))

    --名称
    local targetRewardNameLb = G_addLb(self.boundaryLayer, ccp(0, 0), targetRewardNameStr, nameFontSize, {anchorCcp = Anchor.UpperLeft, fColor = G_ColorWhite})
    targetRewardNameLb:setPosition(ccp(G_getPx(targetRewardSp) + rIconSize * 0.5 + 10, G_getPy(targetRewardSp) + rIconHeight * 0.5))

    --描述
    local targetDescLb = G_addWrapLb(self.boundaryLayer, ccp(0, 0), getlocal(targetDescStr), descFontSize, bgWidth - G_getPx(targetRewardSp) - rIconSize * 0.5 - 40, {anchorCcp = Anchor.UpperLeft, hAlignment = kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop})
    targetDescLb:setPosition(ccp(G_getPx(targetRewardNameLb), G_getPy(targetRewardNameLb) - G_getH(targetRewardNameLb) - 10))

    local targetLbHeight = G_getH(targetRewardNameLb) + G_getH(targetDescLb) + 10
    if rIconHeight > targetLbHeight then
        posy = posy - rIconHeight
        bgHeight = bgHeight + rIconHeight
    else
        posy = posy - targetLbHeight
        bgHeight = bgHeight + targetLbHeight
    end

    posy = posy - 15

    --分隔线
    if isCrazyTank == true then
    else
        G_addScale9Sp(self.boundaryLayer, ccp(bgWidth * 0.5, posy), "modifiersLine2.png",CCRect(2, 0, 1, 2), CCSizeMake(bgWidth - 60, 2), {anchorCcp = Anchor.MiddleCenter})
    end
    posy = posy - 15
    
    local fontSize, costIconSize = G_getLS(22, 18), 50

    if extParams.costIconSize then
        costIconSize = extParams.costIconSize
    end

    --购买数量及消耗显示
    local buyNumTipLb = G_addLb(self.boundaryLayer, ccp(0, 0), getlocal("propInfoNum", {""}), fontSize, {anchorCcp = Anchor.MiddleLeft})
    local priceTipLb = G_addLb(self.boundaryLayer, ccp(0, 0), getlocal("ac_pfzm_totalprice", {""}), fontSize, {anchorCcp = Anchor.MiddleLeft})

    G_setP(buyNumTipLb, ccp(G_getLS(140, 80),  posy - G_getH(buyNumTipLb) * 0.5))
    G_setP(priceTipLb, ccp(G_getLS(bgWidth - 260, bgWidth - 200),  posy - G_getH(priceTipLb) * 0.5))

    local buyNumLb = G_addLb(self.boundaryLayer, ccp(0, 0), tostring(self.buyNum), fontSize, {anchorCcp = Anchor.MiddleLeft})
    local priceLb = G_addLb(self.boundaryLayer, ccp(0, 0), tostring(self.buyNum * costItem.price), fontSize, {anchorCcp = Anchor.MiddleLeft})
    local costSp = G_addSp_noTouch(self.boundaryLayer, ccp(0, 0), costItem.pic, {anchorCcp = Anchor.MiddleLeft})
    if G_getH(costSp) > costIconSize then
        costSp:setScale(costIconSize / G_getH(costSp))
    end

    local realW = G_getW(priceTipLb) + G_getW(priceLb) + G_getW(costSp, true)
    -- print("realW ===== ", realW)
    if realW > 260 then
        G_setP(priceTipLb, ccp(bgWidth - realW - 15, G_getPy(priceTipLb)))
    end

    G_setP(buyNumLb, ccp(G_getPx(buyNumTipLb) + G_getW(buyNumTipLb),  G_getPy(buyNumTipLb)))
    G_setP(priceLb, ccp(G_getPx(priceTipLb) + G_getW(priceTipLb),  G_getPy(priceTipLb)))
    G_setP(costSp, ccp(G_getPx(priceLb) + G_getW(priceLb),  G_getPy(priceLb)))

    self.buyNumLb, self.priceLb, self.costSp = buyNumLb, priceLb, costSp

    bgHeight = bgHeight + G_getH(buyNumTipLb)

    posy = posy - G_getH(buyNumTipLb) - 20

    local slider, ctrlSlider = G_addSlider(self.boundaryLayer, ccp(bgWidth * 0.5, posy - sliderHeight * 0.5), function (count)
        self.buyNum = count
        if self and self.buyNumLb and self.priceLb then
            self.buyNumLb:setString(tostring(self.buyNum))
            self.priceLb:setString(tostring(self.buyNum * costItem.price))
            G_setP(self.costSp, ccp(G_getPx(self.priceLb) + G_getW(self.priceLb),  G_getPy(self.priceLb)))
        end
    end, {isCrazyTank = isCrazyTank, anchorCcp = Anchor.MiddleCenter, minValue = 1, maxValue = maxNum, startValue = 1, priority = -(self.layerNum - 1) * 20 - 3, scale = 1})

    posy = posy - sliderHeight - 20 - 50

    local buyPic1,buyPic2,cancelBtn1,cancelBtn2,btnScale,btnFixX,btnLbColor = "newGreenBtn.png", "newGreenBtn_down.png","newGrayBtn.png", "newGrayBtn_Down.png",0.7,100,nil
    if isCrazyTank == true then
        buyPic1,buyPic2,cancelBtn1,cancelBtn2,btnScale,btnFixX,btnLbColor = "crazytank_newBtn2.png", "crazytank_newBtn2.png","crazytank_newBtn1.png", "crazytank_newBtn1.png",1,120,ccc3(0,0,0)
    end
    --确定购买
    local confirmBtn, confirmMenu = G_createBotton(self.boundaryLayer, ccp(bgWidth * 0.5 + btnFixX, posy), {extParams.confirmTitle or getlocal("buy"), fontSize,btnLbColor}, buyPic1, buyPic2, buyPic1, function (...)
        
        if callback then
            callback(self.buyNum)
        end
        self:close()
        
    end, btnScale, -(self.layerNum - 1) * 20 - 4)


    local cancelBtn, cancelMenu = G_createBotton(self.boundaryLayer, ccp(bgWidth * 0.5 - btnFixX, posy), {getlocal("cancel"), fontSize,btnLbColor}, cancelBtn1, cancelBtn2, cancelBtn1, function (...)

        self:close()
        
    end, btnScale, -(self.layerNum - 1) * 20 - 4)


    self.bgSize = CCSizeMake(bgWidth, bgHeight)
    if isCrazyTank == true then
        self.bgLayer,temp1,temp2 = G_CreateCrazytank_SmallDialog2(self.bgSize, function () end, self.layerNum)
        temp2:setPosition(ccp(9999,9999))
    else
        self.bgLayer = G_getNewDialogBg2(self.bgSize, self.layerNum)
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    self.boundaryLayer:setAnchorPoint(Anchor.UpperCenter)
    self.boundaryLayer:setPosition(ccp(bgWidth * 0.5, bgHeight - 30))
    self.bgLayer:addChild(self.boundaryLayer)

    self:show()

    G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        self:close()

    end, opacity = 0.8 * 255, priority = -(self.layerNum - 1) * 20 - 1})


    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
end

function propBatchBusinessSmallDialog:showBatchTroopsUpgradeDialog(useHandler, layerNum)
    propBatchBusinessSmallDialog:create():initBatchTroopsUpgradeDialog(useHandler, layerNum)
end

function propBatchBusinessSmallDialog:initBatchTroopsUpgradeDialog(useHandler, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true

    local targetMax = 100 --最大可选择的数量
    local propItem = getItemFromServer("props_p20", 0)
    local ownNum = bagVoApi:getItemNumId(propItem.id)
    propItem.num = ownNum
    local defaultNum = math.min(propItem.num, targetMax)

    local iconWidth = 60

    self.bgSize = CCSizeMake(550, 120)

    local tipFontSize, numFontSize = G_getLS(24, 20), G_getLS(20, 20)

    local tmpLb = GetTTFLabelWrap(getlocal("upgrade_command_tip"), tipFontSize, CCSizeMake(self.bgSize.width - 40, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)

    self.bgSize.height = self.bgSize.height + G_getH(tmpLb) + 15 + iconWidth + 120

    self.bgLayer = G_getNewDialogBg2(self.bgSize, self.layerNum, function ( ... ) end)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self:show()


    local tipLb = G_addWrapLb(self.bgLayer, ccp(20, self.bgSize.height - 30), getlocal("upgrade_command_tip"), tipFontSize, self.bgSize.width - 40, {anchorCcp = Anchor.UpperLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})

    
    local targetIconSp = G_getItemIcon2(propItem, iconWidth, false, self.layerNum, nil, {isNumShow = false})
    targetIconSp:setAnchorPoint(ccp(0, 0.5))
    targetIconSp:setPosition(25, G_getPy(tipLb) - G_getH(tipLb) - 15 - iconWidth * 0.5)
    self.bgLayer:addChild(targetIconSp)

    

    self.numPreLb = G_addLb(self.bgLayer, ccp(G_getPx(targetIconSp) + iconWidth + 5, G_getPy(targetIconSp)), getlocal("propInfoNum", {""}), numFontSize, {anchorCcp = Anchor.MiddleLeft})
    self.numLb = G_addLb(self.bgLayer, ccp(G_getPx(self.numPreLb) + G_getW(self.numPreLb), G_getPy(self.numPreLb)), propItem.num, numFontSize, {anchorCcp = Anchor.MiddleLeft})
    self.selectNumLb = G_addLb(self.bgLayer, ccp(G_getPx(self.numLb) + G_getW(self.numLb), G_getPy(self.numPreLb)), string.format("/%d", defaultNum), numFontSize, {anchorCcp = Anchor.MiddleLeft})
    if propItem.num < defaultNum or propItem.num < 1 then
        self.numLb:setColor(G_ColorRed)
    end


    -- G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width * 0.5, G_getPy(targetIconSp) - 130), "modifiersLine2.png",CCRect(2, 0, 1, 2), CCSizeMake(self.bgSize.width - 60, 2), {anchorCcp = Anchor.MiddleCenter})
    

    self.selectNum = defaultNum --当前选择的数量

    --兑换的物品
    local slider, ctrlslider = G_addSlider(self.bgLayer, ccp(self.bgSize.width * 0.5, 155), function (count)
        self.selectNum = count
        if self and self.numPreLb and self.numLb then
            self.selectNumLb:setString(string.format("/%d", self.selectNum))
            if propItem.num < self.selectNum or propItem.num < 1 then
                self.numLb:setColor(G_ColorRed)
            end
        end
    end, {anchorCcp = Anchor.MiddleCenter, minValue = 0, maxValue = targetMax, startValue = defaultNum, priority = -(self.layerNum - 1) * 20 - 3, scale = 1})

    local cancelBtn = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 - 120, 60), {getlocal("cancel"), 22}, "newGrayBtn.png", "newGrayBtn_Down.png", "newGrayBtn.png", function ( ... )
        
        self:close()

    end, 0.7, -(self.layerNum - 1) * 20 - 3)

    local confirmBtn = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 + 120, 60), {getlocal("use"), 22}, "newGreenBtn.png", "newGreenBtn_down.png", "newGreenBtn.png", function ( ... )

        if self.selectNum == 0 then
            G_showTipsDialog(getlocal("accessory_selectnull"))
            do return end
        end

        useHandler(self.selectNum)

        self:close()
        
    end, 0.7, -(self.layerNum - 1) * 20 - 3)


    G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp = Anchor.MiddleCenter, opacity = 0.8 * 255, priority = -(self.layerNum - 1) * 20 - 1})

    self.dialogLayer:setPosition(0,0)
    sceneGame:addChild(self.dialogLayer,self.layerNum)
end

return propBatchBusinessSmallDialog