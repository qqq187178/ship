-- 战争传记 礼包购买弹板
warTaleZGShopSD=newSmallDialog:new()

function warTaleZGShopSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function warTaleZGShopSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    local bgPath = "public/warTale/warTale_sdBg_M.png"
    if self:checkIsTW() == true then
        bgPath = "public/warTale/warTale_sdBg_XS.png"
    end
    G_rj(bgPath)
end


function warTaleZGShopSD:initContent()
    base:addNeedRefresh(self)
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgPath = "public/warTale/warTale_sdBg_M.png"
    if self:checkIsTW() == true then
        bgPath = "public/warTale/warTale_sdBg_XS.png"
    end
    local bgSp = G_addSp_noPlist(self.bgLayer, bgPath, ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1})
    self.bgSprite = bgSp
    local bgH = G_getH(bgSp)
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=9})
    -- 标题
    self.titleLb:setVisible(false)

    local itemBgY = self.bgH-45
    if self:checkIsTW() == true then
        itemBgY = self.bgH-60
    end

    local topItemBg = G_addScale9Sp(self.bgSprite, ccp(self.bgW/2, itemBgY), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(self.bgW-110, 125), {anchorCcp=ccp(0.5,1),childNum=5})

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height

    local newPosY = 50
    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
    
    local drawItem = FormatItem(cfg.cs)[1]
    local iconSizeTop=100
    local lbColor = ccc3(34, 43, 61)
    
    -- 道具图标
    local itemIcon = G_getItemIcon(drawItem, iconSizeTop, true, self.layerNum)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-7)
    itemIcon:setAnchorPoint(ccp(0, 0.5))
    itemIcon:setPosition(ccp(15, G_getH(topItemBg)/2))
    topItemBg:addChild(itemIcon, 1)

    -- 数量
    local itemNumLb = G_addLb(topItemBg, ccp(itemIcon:getPositionX()+iconSizeTop-5,itemIcon:getPositionY()-iconSizeTop/2+5), "x"..drawItem.num, 20, {anchorCcp = ccp(1, 0),childNum=1})
    -- 名字
    local nameLb = G_addLb(topItemBg, ccp(itemIcon:getPositionX()+iconSizeTop+20, itemIcon:getPositionY()+iconSizeTop/2-5), drawItem.name, G_getLS(20,18), {anchorCcp = ccp(0, 1),childNum=2,fColor=lbColor})
    -- 描述
    G_addWrapLb(topItemBg, ccp(nameLb:getPositionX(), nameLb:getPositionY()-G_getH(nameLb)-10), getlocal(drawItem.desc), G_getLS(18,16), 305,{anchorCcp = ccp(0, 1),childNum=2,fColor=lbColor})

    -- 价格
    local onePrice = propCfg[drawItem.key].gemCost
    local lbPosY = -23
    local priceFontSize = G_getLS(20,18)
    local numTipLb = G_addLb(topItemBg, ccp(50, lbPosY), getlocal("activity_qxtw_need"), priceFontSize, {anchorCcp = ccp(0, 0.5),childNum=2,fColor=lbColor})
    -- 购买数量
    local numLb = G_addLb(topItemBg, ccp(numTipLb:getPositionX()+G_getW(numTipLb)+5, lbPosY), "", priceFontSize, {anchorCcp = ccp(0, 0.5),childNum=2,fColor=lbColor})

    -- 总价
    local priceTipLb = G_addLb(topItemBg, ccp(G_getLS(300, 270), lbPosY), getlocal("warTale_lb14"), priceFontSize, {anchorCcp = ccp(0, 0.5),childNum=2,fColor=lbColor})
    local priceSp = G_addSp(topItemBg, ccp(priceTipLb:getPositionX()+G_getW(priceTipLb)+3, lbPosY), "IconGold.png", {anchorCcp=ccp(0, 0.5),childNum=1})
    local priceLb = G_addLb(topItemBg, ccp(priceSp:getPositionX()+G_getW(priceSp)+3, lbPosY), "", priceFontSize, {anchorCcp = ccp(0, 0.5),childNum=2,fColor=lbColor})
    
    -- 最大购买数量
    local sliderY = itemBgY - 197
    local maxNum = math.floor(playerVoApi:getGems()/onePrice)
    local limitNum = 200 -- 购买上限？？
    local tempTotal = 0
    local totalPriceTb = {}
    if maxNum > limitNum then
        maxNum = limitNum
    end
    if maxNum < 1 then
        maxNum = 1
    end

    local function sliderTouch(handler, object)
        local count=math.ceil(object:getValue())
        if count>0 then
            self.buyNum = count
            numLb:setString(count)
            priceLb:setString(count*onePrice)
            if playerVoApi:getGems() < onePrice*count then
                if self.tBtn then
                    -- self.tBtn:setEnabled(false)
                end
                priceLb:setColor(G_ColorRed)
            else
                if self.tBtn then
                    -- self.tBtn:setEnabled(true)
                end
                priceLb:setColor(lbColor)
            end
        end
    end
    local spBg=CCSprite:createWithSpriteFrameName("warTale_buyProBg.png")
    local spPr=CCSprite:createWithSpriteFrameName("warTale_buyPro.png")
    local spPr1=CCSprite:createWithSpriteFrameName("warTale_buyProBtn.png")

    local slider=LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-7)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)
    slider:setMaximumValue(maxNum)
    slider:setValue(1)
    slider:setPosition(self.bgW/2, sliderY)
    
    self.bgSprite:addChild(slider)
    numLb:setString(math.ceil(slider:getValue()))
    priceLb:setString(math.ceil(slider:getValue())*onePrice)

    local function touchAdd()
        slider:setValue(slider:getValue() + 1)
    end
    
    local function touchMinus()
        if slider:getValue() - 1 > 0 then
            slider:setValue(slider:getValue() - 1)
        end
    end

    local addSp = CCSprite:createWithSpriteFrameName("warTale_buyPlus.png")
    addSp:setAnchorPoint(ccp(0, 0.5))
    addSp:setPosition(slider:getPositionX()+slider:getContentSize().width/2+25, slider:getPositionY())
    self.bgSprite:addChild(addSp)

    local rect=CCSizeMake(50,45)
    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchAdd)
    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-7)
    addTouchBg:setContentSize(rect)
    addTouchBg:setAnchorPoint(ccp(0,0.5))
    addTouchBg:setOpacity(0)
    addTouchBg:setPosition(addSp:getPosition())
    self.bgSprite:addChild(addTouchBg)
   
    local minusSp = LuaCCSprite:createWithSpriteFrameName("warTale_buyMin.png", touchMinus)
    minusSp:setAnchorPoint(ccp(1, 0.5))
    minusSp:setPosition(slider:getPositionX()-slider:getContentSize().width/2-25, slider:getPositionY())
    minusSp:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgSprite:addChild(minusSp)

    local minusTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchMinus)
    minusTouchBg:setTouchPriority(-(self.layerNum-1)*20-7)
    minusTouchBg:setContentSize(rect)
    minusTouchBg:setAnchorPoint(ccp(1,0.5))
    minusTouchBg:setOpacity(0)
    minusTouchBg:setPosition(minusSp:getPosition())
    self.bgSprite:addChild(minusTouchBg)

    -- 购买按钮
    local function buy()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("resourceWar_lb23"), 30)
                warTaleVoApi:updateData(sData.data)
                if self.dataTb.callBack then
                    self.dataTb.callBack()
                end

                self:closeNew()
            end
        end	
        local function sureFunc()
            socketHelper:buyProc(RemoveFirstChar(drawItem.key),socketCallback,math.ceil(slider:getValue()))
        end
        if math.ceil(slider:getValue()) > 0 then
            if playerVoApi:getGems() < onePrice*math.ceil(slider:getValue()) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage9102"), 30)
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFunc, getlocal("dialog_title_prompt"), getlocal("warTale_lb21",{math.ceil(slider:getValue())*onePrice}), nil, self.layerNum + 1)
            end
        end
    end
    self.tBtn = G_addBtn(self.bgSprite, self.layerNum, ccp(self.bgW/2, sliderY-75), getlocal("buy"), "warTale_btn_lottery.png", "warTale_btn_lottery.png", buy, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=9})
    if playerVoApi:getGems() < onePrice*1 then
        -- self.tBtn:setEnabled(false)
    end

    -- 港台不加直购
    if self:checkIsTW() == true then
        do return end
    end

    -- 礼包列表
    local tvY = 50
    local tvH = self.bgH - tvY - 370
    self.buyBtnTb = {}
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgW, tvH),nil)
    self.tv:setPosition(ccp(0,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setMaxDisToBottomOrTop(100)
    bgSp:addChild(self.tv,2)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgSprite, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgSprite, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function warTaleZGShopSD:checkIsTW()
    local isTW = false
    if G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008"  or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" 
    or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        isTW = true
    end
    return isTW
end

function warTaleZGShopSD:eventHandler(handler,fn,idx,cel)
    local cellH = G_getLS(130, 150)
    if fn=="numberOfCellsInTableView" then
        return 3
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local giftIdx = idx + 1
        local cfg = warTaleVoApi:getCfg()
        local giftBgW = 460
        local giftBgH = cellH - 5
        local iconW = 70
        local price = cfg.pack[giftIdx].p[1] -- 档位
        local vipPN = cfg.pack[giftIdx].vipPoint[1] -- VIP点
        if G_isZhCNorZhTW() == false then 
            price = cfg.pack[giftIdx].p[2]
            vipPN = cfg.pack[giftIdx].vipPoint[2]
        end
        local moneyNum,mType = G_getMoneyName(price)
        local hasR = warTaleVoApi:checkHasRewardByGiftId(giftIdx)

        -- 背景
        local zgBg = G_addScale9Sp(cell, ccp(self.bgW/2, cellH), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(giftBgW, giftBgH), {anchorCcp=ccp(0.5,1),childNum=1,layerNum=self.layerNum, touchNum=3})
        -- 标题背景
        local titleBg1 = G_addSp(zgBg, ccp(0,G_getH(zgBg)), "warTale_zgTitleBg1.png", {anchorCcp=ccp(0, 1)})
        local titleStr
        if giftIdx == 1 or giftIdx == 2 then
            titleStr = getlocal("warTale_lb22", {moneyNum})
        else
            titleStr = getlocal("warTale_lb36")
        end
        G_addLb(titleBg1, ccp(5,G_getH(titleBg1)/2), titleStr, G_getLS(20,18), {anchorCcp = ccp(0, 0.5),childNum=2})
        
        -- vip点数
        if (hasR == false and (giftIdx == 1 or giftIdx == 2)) or (giftIdx == 3 and warTaleVoApi:getZKState() == 1) then
            local vipSp=G_addSp(zgBg, ccp(350, titleBg1:getPositionY()-G_getH(titleBg1)/2), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.4})
            local addVipLb=G_addLb(zgBg, ccp(G_getPx(vipSp)+40, vipSp:getPositionY()), vipPN, 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorBlack})
        end

        local drawProp = warTaleVoApi:getDrawPropInfo()
        for k, v in pairs(FormatItem(cfg.pack[giftIdx].r)) do

            local iconX = iconW/2+15+(iconW+5)*(k-1)
            -- 图标
            local itemIcon = G_getItemIcon(v, iconW, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
            itemIcon:setAnchorPoint(ccp(0.5,0.5))
            itemIcon:setPosition(ccp(iconX, G_getH(zgBg)-30-iconW/2))
            zgBg:addChild(itemIcon, 1)

            if v.key == drawProp.key then
                G_addOneEff(zgBg, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=0.7, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
    
            -- 数量
            local itemNum = G_addLb(zgBg, ccp(itemIcon:getPositionX()+iconW/2-5,itemIcon:getPositionY()-iconW/2+5), "x"..v.num, 20, {anchorCcp = ccp(1, 0),childNum=3}) 
        end
        -- 价格
        local function zgFunc(tag)
            local buyPrice = cfg.pack[tag].p[1]
            if G_isZhCNorZhTW() == false then 
                buyPrice = cfg.pack[tag].p[2]
            end

            local parStr=tostring(zgmatchCfg.warTale+buyPrice-1).."_"..tag
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    self:close()
                    G_closeAllCommonDialog()
                end
    
                G_testPay(parStr, callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(buyPrice,parStr,self.layerNum)
                self:close()
                G_closeAllCommonDialog()
            end
        end

        local function buyGift(tag, obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if tag == 1 or tag == 2 then
                local hasR = warTaleVoApi:checkHasRewardByGiftId(tag)
                if hasR == true then
                    local function socketCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            warTaleVoApi:updateData(sData.data)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            
                            if self.tv then
                                self.buyBtnTb = {}
                                self.tv:reloadData()
                            end

                            if self.dataTb.callBack then
                                self.dataTb.callBack()
                            end

                            G_dadian2("zzzj_gift"..tag, 1)
                        end
                    end	
                    socketHelper:warTaleGetGiftR(tag, socketCallback)
                else
                    zgFunc(tag)
                end
            else -- 周卡
                local function buyZK()
                    zgFunc(tag)
                end
                local function getReward()
                    local function socketCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            warTaleVoApi:updateData(sData.data)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            
                            if self.tv then
                                self.buyBtnTb = {}
                                self.tv:reloadData()
                            end

                            if self.dataTb.callBack then
                                self.dataTb.callBack()
                            end
                            G_dadian2("zzzj_gift3", 1)
                        end
                    end	
                    socketHelper:warTaleGetZK(socketCallback)
                end
                if warTaleVoApi:getZKState() == 1 then
                    buyZK()
                elseif warTaleVoApi:getZKState() == 2 then
                    getReward()
                end
            end

        end
        
        local btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if giftIdx == 3 then
            if warTaleVoApi:getZKState() == 1 then
            elseif warTaleVoApi:getZKState() == 2 then -- 领奖励
                btnStr = getlocal("daily_scene_get")
            else -- 已领取
                btnStr = getlocal("activity_hadReward")
            end
        else
            if hasR == true then
                btnStr = getlocal("daily_scene_get")
            end
        end
    
        local btnY = G_getH(zgBg)-30-iconW+5
        self.buyBtnTb[cfg.pack[giftIdx].p[1]] = G_addBtn(zgBg, self.layerNum, ccp(G_getW(zgBg)-65, btnY), btnStr, "warTale_sdbtn1.png", "warTale_sdbtn1.png", buyGift, {anchorCcp=ccp(0.5, 0),childNum=1,touchNum=5,tag=giftIdx})
        if giftIdx == 1 or giftIdx == 2 then
            G_addWrapLb(zgBg, ccp(G_getW(zgBg)-65, btnY+36), getlocal("ac_dlft_lb_giftBuyLimit",warTaleVoApi:getPackStatus(cfg.pack[giftIdx].p[1])), G_getLS(20,16), 120,{anchorCcp = ccp(0.5, 0),childNum=2,fColor = ccc3(45,39,31), lbType="center"})

            if warTaleVoApi:getPackStatus(cfg.pack[giftIdx].p[1])[2] <= warTaleVoApi:getPackStatus(cfg.pack[giftIdx].p[1])[1] and hasR == false then -- 买到次数达到上限并且没有可以领取的奖励
                self.buyBtnTb[cfg.pack[giftIdx].p[1]]:setEnabled(false)
            else
                self.buyBtnTb[cfg.pack[giftIdx].p[1]]:setEnabled(true)
            end
        end
        if giftIdx == 1 then
            G_addWrapLb(zgBg, ccp(15, G_getH(zgBg)-30-iconW-5), getlocal("warTale_lb29"), G_getLS(20,16), G_getW(zgBg)-20,{anchorCcp = ccp(0, 1),childNum=2,fColor = ccc3(45,39,31)})
        end

        if giftIdx == 2 then
            if warTaleVoApi:getPayPackageIsUnlocked() == false then
                local function showTips()
                    local temp,index = warTaleVoApi:getPayPackageIsUnlocked()
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb34", {getlocal("warTale_subName"..index)}), 30)
                end
                G_addScale9Sp(zgBg, getCenterPoint(zgBg), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_getW(zgBg), G_getH(zgBg)), {anchorCcp=ccp(0.5,0.5),childNum=5,callFun=showTips,layerNum=self.layerNum,touchNum=5})
                -- G_addSp(zgBg, getCenterPoint(zgBg), "warTale_iconLock.png", {anchorCcp=ccp(0.5,0.5),childNum=3})
            end        
        end

        if giftIdx == 3 then
            self.cdLb = G_addLb(zgBg, ccp(G_getW(zgBg)-65, 75), "", G_getLS(20,18), {anchorCcp = ccp(0.5, 0),childNum=2,fColor = ccc3(45,39,31)})
            if warTaleVoApi:getZKState() == 3 then
                self.buyBtnTb[cfg.pack[giftIdx].p[1]]:setEnabled(false)
            end
            G_addWrapLb(zgBg, ccp(15, G_getH(zgBg)-30-iconW-5), getlocal("warTale_lb37"), G_getLS(20,16), G_getW(zgBg)-20,{anchorCcp = ccp(0, 1),childNum=2,fColor = ccc3(45,39,31)})
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warTaleZGShopSD:tick()
    if self:checkIsTW() == true then
        do return end
    end
    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()
    if self.cdLb and warTaleVoApi:getZKState() ~= 1 and (vo.zkET > base.serverTime) then
        self.cdLb:setString(G_formatActiveDate(vo.zkET-base.serverTime))
    end
    if warTaleVoApi:getZKState() ~= 3 and self.buyBtnTb and self.buyBtnTb[cfg.pack[3].p[1]] then
        self.buyBtnTb[cfg.pack[3].p[1]]:setEnabled(true)
    end
end