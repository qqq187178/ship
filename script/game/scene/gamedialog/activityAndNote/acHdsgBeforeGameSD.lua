-- 活动海钓时光 打窝钓鱼
acHdsgBeforeGameSD=newSmallDialog:new()

function acHdsgBeforeGameSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHdsgBeforeGameSD:disposeOther()
end

function acHdsgBeforeGameSD:initOtherParams(params)
    if params and params.selectPropList then
        self.selectPropList = params.selectPropList
    end
    if params and params.operateCb then
        self.operateCb = params.operateCb
    end
    if params and params.stageKey then
        self.stageKey = params.stageKey
    end
end

function acHdsgBeforeGameSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-110), getlocal("ac_hdsg_beforeGame_tips1"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-185), getlocal("ac_hdsg_beforeGame_tips2"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

    local propItem1 = acHdsgVoApi:getStageCostItem(self.stageKey)

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local hasNum = propItem1.type == "p" and bagVoApi:getItemNumId(propItem1.id) or acHdsgVoApi:getPropNum(propItem1.key)
        local needNum = propItem1.num
        if hasNum < needNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{propItem1.name}))
            do return end
        end
        local func = self.operateCb
        self:close()
        func(1)
    end

    -- 1倍钓鱼（不打窝）
    local btnItem1 = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("ac_hdsg_beforeGameBtn",{1}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)})
    btnItem1:setPosition(self.dialogWidth/2-120, 55)

    if propItem1 then
        local hasNum = propItem1.type == "p" and bagVoApi:getItemNumId(propItem1.id) or acHdsgVoApi:getPropNum(propItem1.key)
        local needNum = propItem1.num

        local propNumBgSp1 = G_addSp(btnItem1, ccp(G_getW(btnItem1)/2, G_getH(btnItem1)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(0,G_getH(propNumBgSp1)/2), 40, propItem1, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp1, ccp(G_getW(propNumBgSp1)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end
    end

    local refreshCostInfoHandler = nil
    local function initCostInfo()

        if self:checkLayerValid() == false then
            do return end
        end

        local node = tolua.cast(self.bgLayer:getChildByTag(77), "CCNode")
        if node ~= nil then
            node:removeFromParentAndCleanup(true)
            node = nil
        end

        node = CCNode:create()
        node:setTag(77)
        node:setPosition(5, 135)
        self.bgLayer:addChild(node, 1)

        local costInfoBgSp = G_addScale9Sp(node, ccp(0, 0), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-10, 150), {anchorCcp=ccp(0, 0), childNum=1})

        local times = self.tabIdx + 1 -- 倍数

        if self.selectPropList and #self.selectPropList > 0 then
            local propNum = #self.selectPropList
            local posXTb = G_getIconSequencePosx(2,140,G_getW(costInfoBgSp)/2,propNum)
            local cfg = acHdsgVoApi:getCfg("propList")
            local notEnoughProp = false
            for k, v in pairs(self.selectPropList) do
                local item = FormatItem(cfg[v].p, nil, true)[1]
                local iconSp, _, numLb = G_addItem(costInfoBgSp, self.layerNum, ccp(posXTb[k],G_getH(costInfoBgSp)-20), 80, item, {anchorCcp=ccp(0.5,1),touchNum=5,isShowNum=true,numSize=18,showFdj=true})

                local hasNum = bagVoApi:getItemNumId(item.id)
                local needNum = item.num * times
                numLb:setString(getlocal("ac_redbagback_lb3",{hasNum,needNum}))
                if hasNum < needNum then
                    notEnoughProp = true
                    numLb:setColor(G_ColorRedFlower)

                    local function showGetWay()
                        if not G_checkClickEnable() then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        local cfg = acHdsgVoApi:getCfg("propList")[v]
                        if cfg.l - acHdsgVoApi:getHelpPropBuyTimes(v) > 0 then
                            local function buyCallBack()
                                G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                                if refreshCostInfoHandler then
                                    refreshCostInfoHandler()
                                end
                                eventDispatcher:dispatchEvent("acHdsg.mainTab1.refresh")
                            end
                            acHdsgVoApi:showBuyHelpPropSD(self.layerNum+1, buyCallBack, v)
                        else
                            G_showTipsDialog(getlocal("activity_limitdiscount_upMax"))
                        end
                    end
                    local touchSp = G_addSp(iconSp, ccp(G_getW(iconSp)/2, G_getH(iconSp)/2), item.pic, {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(0.5,0.5), childNum=1})
                    touchSp:setVisible(false)
                else
                    numLb:setColor(G_ColorEquipGreen)
                end
            end

            local tipStr = notEnoughProp == true and getlocal("ac_hdsg_beforeGame_tips5",{times}) or getlocal("ac_hdsg_beforeGame_tips4",{times})
            G_addWrapLb(costInfoBgSp, ccp(G_getW(costInfoBgSp)/2, 5), tipStr, G_getLS(20,16), G_getW(costInfoBgSp)-20, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom", fColor=G_weakWarningColor})
        else
            G_addWrapLb(costInfoBgSp, ccp(G_getW(costInfoBgSp)/2, G_getH(costInfoBgSp)/2), getlocal("ac_hdsg_beforeGame_tips3"), G_getLS(20,16), G_getW(costInfoBgSp)-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
        end

        local function btnHandler2()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local hasNum = propItem1.type == "p" and bagVoApi:getItemNumId(propItem1.id) or acHdsgVoApi:getPropNum(propItem1.key)
            local needNum = propItem1.num * times
            if hasNum < needNum then
                G_showTipsDialog(getlocal("crazytank_material_notenough",{propItem1.name}))
                do return end
            end
            local func = self.operateCb
            self:close()
            func(times)
        end

        local btnItem2 = G_addBtn(costInfoBgSp, self.layerNum, ccp(0, 0), getlocal("ac_hdsg_beforeGameBtn",{times}), "newUI_btn4.png", "newUI_btn4.png", btnHandler2, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)})
        btnItem2:setPosition(G_getW(costInfoBgSp)/2+120, -80)

        if propItem1 then
            local hasNum = propItem1.type == "p" and bagVoApi:getItemNumId(propItem1.id) or acHdsgVoApi:getPropNum(propItem1.key)
            local needNum = propItem1.num * times

            local propNumBgSp1 = G_addSp(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

            local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(0,G_getH(propNumBgSp1)/2), 40, propItem1, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

            local numLb = G_addWrapLb(propNumBgSp1, ccp(G_getW(propNumBgSp1)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

            if hasNum >= needNum then
                numLb:setColor(G_ColorEquipGreen)
            else
                numLb:setColor(G_ColorRedFlower)
            end
        end
    end
    refreshCostInfoHandler = initCostInfo

    local function refreshCostInfo()
        initCostInfo()
    end

    local tabNum = 4
    self.tabIdx = 1
    local smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.tabIdx=tabIdx
                v.fontLb:setColor(G_ColorWhite)
            else
                v:setEnabled(true)
                v.fontLb:setColor(G_ColorGray2)
            end
        end
        refreshCostInfo()
    end

    local pic1,pic2="acHdsg_timesTab1.png","acHdsg_timesTab2.png"
    local posXTb = G_getIconSequencePosx(2,(self.dialogWidth-16)/tabNum,self.dialogWidth/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create(pic1, pic2, pic2)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],self.dialogHeight-245)
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=self.tabIdx)
        tabArray:addObject(tabItem)

        local fontLb = G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2, G_getH(tabItem)/2+5), "X"..(k+1), G_getLS(22,18), 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        tabItem.fontLb = fontLb

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(tabMenu, 2)

    onClickTab(self.tabIdx + 10)


end
