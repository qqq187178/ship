
-- 秘宝信息小界面
relicInfoSD=newSmallDialog:new()

function relicInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = 1

    return nc
end

function relicInfoSD:initOtherParams(params)
    if params and params.relicKey then
        self.defaultRelicKey = params.relicKey
    end
    if params and params.towerId then
        self.towerId = params.towerId
    end
end

function relicInfoSD:disposeOther()
    
end

function relicInfoSD:getSelectRelicKey()
    return self.relicKeyList[self.selectIdx]
end

function relicInfoSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local topBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-50), "relic_infoBkg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local function clickInfoHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        relicVoApi:showBackInfoSD(self.layerNum+1,self,self:getSelectRelicKey())
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(35, self.dialogHeight-85), 1, "",{touchNum=6,anchorCcp=ccp(0.5,0.5), childNum=1, clickHandler=clickInfoHandler})

    self.relicKeyList = relicVoApi:getTowerRelicList(self.towerId)

    if self.defaultRelicKey then
        for k,v in pairs(self.relicKeyList) do
            if v == self.defaultRelicKey then
                self.selectIdx = k
                do break end
            end
        end
    end

    self:initRelicList()

    self:refreshRelicDetail()

    -- self.addTableViewForbidSp = true -- 增加屏蔽层
    -- self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function relicInfoSD:initRelicList()

    if self:checkLayerValid() == false then
        do return end
    end

    self.relicSpTb = {}

    if G_isNull(self.listLayer) == true then

        self.listLayer = CCLayer:create()
        self.listLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        self.listLayer:setPosition(0,0)
        self.bgLayer:addChild(self.listLayer, 1)
        
        local listBgSp = G_addScale9Sp(self.listLayer, ccp(self.dialogWidth/2,self.dialogHeight-655), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-16, 130), {anchorCcp=ccp(0.5,1), childNum=1})

        G_addSp(listBgSp, ccp(12.5,G_getH(listBgSp)/2), "relic_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        local rightArrowSp = G_addSp(listBgSp, ccp(G_getW(listBgSp)-12.5,G_getH(listBgSp)/2), "relic_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        rightArrowSp:setFlipX(true)

        local cellWidth = 100
        local cellHeight = 100
        local cellNum = SizeOfTable(self.relicKeyList)
        local function showTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth, cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                
                local cellIdx = idx + 1
                local relicKey = self.relicKeyList[cellIdx]
                if relicKey then
                    local function clickHandler()
                        if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            self:selectRelicHandler(cellIdx)
                        end
                    end

                    local iconWidth = 80

                    local iconBgSp = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), relicVoApi:getRelicIconBgPic(relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                    iconBgSp:setScale(iconWidth/G_getW(iconBgSp))
                    self.relicSpTb[cellIdx] = iconBgSp

                    local touchSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), relicVoApi:getRelicIconBgPic(relicKey), {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
                    touchSp:setVisible(false)

                    local iconSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), relicVoApi:getRelicIconPic(relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                    local iconScale = math.min((iconWidth/iconBgSp:getScale())/G_getW(iconSp), (iconWidth/iconBgSp:getScale())/G_getH(iconSp))
                    iconSp:setScale(iconScale)

                    local selectSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), "relic_selectBorder.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, scale=1/iconBgSp:getScale(), tag=11})
                    selectSp:setVisible(self.selectIdx == cellIdx)

                    local status = relicVoApi:getRelicStatus(relicKey)
                    if status < 3 then -- 未获得
                        
                        G_addScale9Sp(iconBgSp, getCenterPoint(iconBgSp), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(iconBgSp), G_getH(iconBgSp)), {anchorCcp=ccp(0.5,0.5), childNum=2})

                        G_addSp(iconBgSp, ccp(G_getW(iconBgSp)-18,G_getH(iconBgSp)-18), "relic_fragment.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

                        if status == 1 or status == 2 then
                            local cfg = relicVoApi:getRelicCfg(relicKey)
                            local needNum = relicVoApi:getGradeUpNeedFragmentNum(relicKey, 1)
                            local curNum = relicVoApi:getPropNum(cfg.fId)
                            AddProgramTimer(iconBgSp,ccp(G_getW(iconBgSp)/2,13),111,222,getlocal("ac_redbagback_lb3",{curNum,needNum}),"relic_barBg2.png","relic_bar2.png",333,1/iconBgSp:getScale(),1/iconBgSp:getScale(),nil,nil,5)
                            local progress = tolua.cast(iconBgSp:getChildByTag(111), "CCProgressTimer")
                            if progress then
                                progress:setPercentage((curNum/needNum)*100)
                            end
                        end
                    else
                        local lvBgSp =  G_addSp(iconBgSp, ccp(G_getW(iconBgSp)-2,2), "relic_lvBg2.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=5})

                        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)-2, G_getH(lvBgSp)/2), G_LV()..relicVoApi:getRelicLevel(relicKey), G_getLS(20,16), 90, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
                    end
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end

        local hd=LuaEventHandler:createHandler(showTvCallBack)
        self.listTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_getW(listBgSp)-50,cellHeight),nil)
        self.listTv:setPosition(25,15)
        self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.listTv:setMaxDisToBottomOrTop(50)
        listBgSp:addChild(self.listTv)
    else
        local recordPoint=self.listTv:getRecordPoint()
        self.listTv:reloadData()
        self.listTv:recoverToRecordPoint(recordPoint)
    end
end

function relicInfoSD:selectRelicHandler(cellIdx)
    if self.selectIdx == cellIdx then
        do return end
    end

    local oldSelectSp = tolua.cast(self.relicSpTb[self.selectIdx]:getChildByTag(11), "CCSprite")
    if oldSelectSp then
        oldSelectSp:setVisible(false)
    end
    self.selectIdx = cellIdx

    local newSelectSp = tolua.cast(self.relicSpTb[self.selectIdx]:getChildByTag(11), "CCSprite")
    if newSelectSp then
        newSelectSp:setVisible(true)
    end

    self:refreshRelicDetail()
end

function relicInfoSD:refreshRelicDetail()

     if self:checkLayerValid() == false then
        do return end
    end
    
    if G_isNull(self.infoLayer) == false then
        self.infoLayer:removeFromParentAndCleanup(true)
        self.infoLayer = nil
    end

    self.infoLayer = CCLayer:create()
    self.infoLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.infoLayer:setPosition(0,0)
    self.bgLayer:addChild(self.infoLayer, 1)

    local relicKey = self:getSelectRelicKey()

    local relicSp = G_addSp(self.infoLayer, ccp(self.dialogWidth/2,self.dialogHeight-200), relicVoApi:getRelicPic(relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local relicNameLb = G_addLb(self.infoLayer, ccp(self.dialogWidth/2, self.dialogHeight-335), relicVoApi:getRelicNameStr(relicKey).."+"..relicVoApi:getRelicGrade(relicKey), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", isBold=true, fColor=relicVoApi:getRelicColor(relicKey)})

    local status = relicVoApi:getRelicStatus(relicKey)

    local statusStr = status <= 2 and getlocal("superEquip_noHad") or G_LV()..relicVoApi:getRelicLevel(relicKey)
    local statusLb = G_addWrapLb(self.infoLayer, ccp(self.dialogWidth/2, G_getPy(relicNameLb)-G_getH(relicNameLb)/2-(G_isIOS()==true and 0 or -5)), statusStr, G_getLS(22,20), 450, {anchorCcp=ccp(0.5, 1),childNum=1, lbType="center", lbTypeV="top", fColor=G_ColorGray2})


    local function showAttHandler(showType)

        if G_isNull(self.infoLayer) == true then
            do return end
        end

        local attLayer = tolua.cast(self.infoLayer:getChildByTag(789), "CCLayer")

        if attLayer ~= nil then
            attLayer:removeFromParentAndCleanup(true)
            attLayer = nil
        end

        attLayer = CCLayer:create()
        attLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        attLayer:setPosition(0,0)
        attLayer:setTag(789)
        self.infoLayer:addChild(attLayer, 1)

        local attBgSp = G_addScale9Sp(attLayer, ccp(self.dialogWidth/2,self.dialogHeight-375), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-16, 270), {anchorCcp=ccp(0.5,1), childNum=1})
    
        local titleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)), "relic_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("relic_attTitle"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

        -- 拥有属性
        local ownAttBgSp = G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)-35), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBgSp)-20, 110), {anchorCcp=ccp(0.5,1), childNum=1})

        local ownTitleBgSp = G_addSp(ownAttBgSp, ccp(G_getW(ownAttBgSp)/2,G_getH(ownAttBgSp)), "relic_titleBg2.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addWrapLb(ownTitleBgSp, ccp(20, G_getH(ownTitleBgSp)/2), getlocal("tankAdventure_Lb1"), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5),childNum=1, lbType="left", lbTypeV="center", fColor=G_newGoldColor})

        local lv = showType == 1 and relicVoApi:getRelicLevel(relicKey) or relicVoApi:checkIsMaxLevel(relicKey)
        if lv == 0 then
            lv = 1
        end
        local posY1 = G_getH(ownAttBgSp)-65
        local ownAttTb = relicVoApi:getRelicOwnAtt(relicKey, lv)
        for k, v in pairs(ownAttTb) do
            local attNameLb = G_addWrapLb(ownAttBgSp, ccp(k%2==1 and 30 or 280, posY1), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), 90, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            local attValueLb = G_addLb(ownAttBgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb),G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

            if k%2 == 0 then
                posY1 = posY1 - 40
            end
        end

        -- 展示效果
        local showAttBgSp = G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,G_getPy(ownAttBgSp)-G_getH(ownAttBgSp)-6), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(ownAttBgSp), G_getH(ownAttBgSp)), {anchorCcp=ccp(0.5,1), childNum=1})

        local showTitleBgSp = G_addSp(showAttBgSp, ccp(G_getW(showAttBgSp)/2,G_getH(showAttBgSp)), "relic_titleBg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addWrapLb(showTitleBgSp, ccp(20, G_getH(showTitleBgSp)/2), getlocal("relic_attTitle2"), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5),childNum=1, lbType="left", lbTypeV="center", fColor=G_newColorBlue1})

        local posY2 = G_getH(showAttBgSp)-65
        local showAttTb = relicVoApi:getRelicShowAtt(relicKey, lv)
        for k, v in pairs(showAttTb) do
            local attNameLb = G_addWrapLb(showAttBgSp, ccp(k%2==1 and 30 or 280, posY2), v[1], G_getLS(20,16), 130, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            local attValueLb = G_addLb(showAttBgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb),G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], nil, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

            if k%2 == 0 then
                posY2 = posY2 - 40
            end
        end
    end

    local curShowType = 1
    showAttHandler(curShowType)

    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            if status < 2 then -- 前往获得 
                require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
                acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), nil, relicVoApi:getCfg("getActive"))
            elseif status == 2 then -- 合成
                local towerUnlock = relicVoApi:checkTowerUnlock(self.towerId)
                local saleFlag = relicVoApi:getRelicStatus(relicKey) > 2
                local function rCallBack()
                    G_showTipsDialog(getlocal("aw_stone_compose_result_1"))
                    relicVoApi:showGetSD(self.layerNum+1,self,relicKey,saleFlag)
                    self:initRelicList()
                    self:refreshRelicDetail()
                    local towerFlag = towerUnlock == false
                    eventDispatcher:dispatchEvent("relic.main.refresh",{towerFlag=towerFlag})
                end
                relicVoApi:requestGradeUp(rCallBack, relicKey, 1)
            elseif status == 3 then -- 保养
                relicVoApi:showLevelUpSD(self.layerNum, self, relicKey)
                self:close()
            end
        elseif tag == 12 then -- 修复
            relicVoApi:showGradeUpSD(self.layerNum, self, relicKey)
            self:close()
        elseif tag == 13 then -- 切换最大效果和当前效果
            curShowType = 3 - curShowType
            if G_isNull(self.switchEffLb) == false then
                self.switchEffLb:setString(getlocal("relic_showEff_"..(3-curShowType)))
            end
            showAttHandler(curShowType)
        end
    end

    local canClick = true
    local btnName1 = nil
    if status == 2 then
        btnName1 = getlocal("alienWeapon_compose")
    elseif status == 3 then
        btnName1 = getlocal("relic_levelUp")
    elseif status == 0 or status == 1 then
        btnName1 = getlocal("boatSkin_funcBtn1")
    elseif status == 4 then
        btnName1 = getlocal("alliance_lvmax")
        canClick = false
    end

    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    self.infoLayer:addChild(btnMenu, 10)

    -- 前往获得 or 合成 or 保养
    local btnItem1 = GetButtonItem6("newUI_btn4.png",btnHandler,btnName1,G_getLS(20,16))
    btnMenu:addChild(btnItem1)
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(self.dialogWidth/2, 60)
    btnItem1:setTag(11)
    btnItem1:setEnabled(canClick)

    -- 切换最大效果和当前效果
    local btnItem3 = GetButtonItem6("relic_switchEff"..(3-curShowType)..".png",btnHandler)
    btnMenu:addChild(btnItem3)
    btnItem3:setAnchorPoint(ccp(0.5,0.5))
    btnItem3:setPosition(490, self.dialogHeight-375-15)
    btnItem3:setTag(13)

    self.switchEffLb = G_addLb(btnItem3, ccp(G_getW(btnItem3)/2,0), getlocal("relic_showEff_"..(3-curShowType)), G_getLS(20,16), {anchorCcp=ccp(0.5,0), childNum=1, fColor=G_newYellowColor})

    if status > 2 then

        if relicVoApi:checkGradeIsMax(relicKey) == false then
            btnItem1:setPositionX(self.dialogWidth/2-100)

            -- 修复
            local btnItem2 = GetButtonItem6("newUI_btn6.png",btnHandler,getlocal("relic_upgrade"),G_getLS(20,16))
            btnMenu:addChild(btnItem2)
            btnItem2:setAnchorPoint(ccp(0.5,0.5))
            btnItem2:setPosition(self.dialogWidth/2+100, G_getPy(btnItem1))
            btnItem2:setTag(12)
        end

        local btnItem3 = nil
        local function displayHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                G_showTipsDialog(getlocal("relic_prompt2"))
                if G_isNull(btnItem3) == false then
                    btnItem3:setEnabled(false)
                    local lb = tolua.cast(btnItem3:getChildByTag(37), "CCLabelTTF")
                    if lb then
                        lb:setString(getlocal("relic_isDisplay"))
                    end
                end
                eventDispatcher:dispatchEvent("relic.main.refresh",{towerFlag=true})
            end
            relicVoApi:requestDisplay(rCallBack, relicKey)
        end

        local btnStr = relicVoApi:checkRelicIsDisplay(relicKey) == true and getlocal("relic_isDisplay") or getlocal("spread")
        -- 展示
        btnItem3 = GetButtonItem6("relic_btnDisplay.png",displayHandler,btnStr,G_getLS(20,16),37,100,1,nil,G_newGoldColor)
        btnMenu:addChild(btnItem3)
        btnItem3:setAnchorPoint(ccp(0.5,0.5))
        btnItem3:setPosition(self.dialogWidth-55, self.dialogHeight-90)
        btnItem3:setTag(13)
        if relicVoApi:checkRelicIsDisplay(relicKey) == true then
            btnItem3:setEnabled(false)
        end
    end
end



