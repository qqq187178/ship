acJnbsdDialog = commonDialog:new()

function acJnbsdDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil

    self.moneyLbs={}
    
    -- spriteController:addPlist("public/acTthq/acTthqImage.plist")
    -- spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    -- spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    -- spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc;
    
end

function acJnbsdDialog:initTableView()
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
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1), function()end)
    bigBg:setContentSize(CCSizeMake(610, 840))
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100, 100)))
    self.bgLayer:addChild(bigBg)

    local acVo = activityVoApi:getActivityVo("jnbsd")
    local timeLb = nil
    if(acVo)then
        timeLb = GetTTFLabelWrap(activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt),20,CCSizeMake(450,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    end
    timeLb:setPosition(bigBg:getContentSize().width/2,bigBg:getPositionY()-80)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(timeLb,2)
    timeLb:setColor(G_orangeBtnColor)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem6("newYear_close.png",exitCallback)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - self:getYPos(130, 130)))
    self.bgLayer:addChild(exitMenu, 1)
    
    -- local logoSp = CCSprite:createWithSpriteFrameName("acAnniversary3_info1.png")
    -- logoSp:setAnchorPoint(ccp(0.5, 0.5))
    -- logoSp:setPosition(ccp(70, G_VisibleSizeHeight - self:getYPos(135, 135)))
    -- self.bgLayer:addChild(logoSp, 1)
    
    -------------------------------------------------------------------
    
    local function jnbsdRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "jnbsdRefreshCallback")
        if ret == true then
            local acVo = acJnbsdVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.jnbsd)
            self:initJnbsdDialog()
        end
    end
    socketHelper:jnbsd_refresh(jnbsdRefreshCallback)
end

function acJnbsdDialog:getYPos(s4, s5)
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

function acJnbsdDialog:initJnbsdDialog()
    if self.bgLayer == nil then
        do return end
    end

    self:initTableView1()

    local acVo = acJnbsdVoApi:getAcVo()
    
    for i = 1, 2 do
        local propData = {p = {}}
        propData.p[tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2]))] = 0
        local itemTb = FormatItem(propData)
        local item = itemTb[1]
        local goldSp = G_getItemIcon(item, 45, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(210 + (i - 1) * 210, self.tv:getPositionY()+565)
        self.bgLayer:addChild(goldSp)
        goldSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        
        local priceLb2 = GetTTFLabel(bagVoApi:getItemNumId(tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2]))), G_t5)
        priceLb2:setAnchorPoint(ccp(0, 0.5))
        priceLb2:setPosition(210 + (i - 1) * 210 + 10, self.tv:getPositionY()+565)
        self.bgLayer:addChild(priceLb2)
        self.moneyLbs[i] = priceLb2
    end
    
    self:updateUI()
end

function acJnbsdDialog:initTableView1()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 50, 540), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, G_VisibleSizeHeight - self:getYPos(925, 925)))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:rePosForbid()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/acTthq/acJnbsd_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,0))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2, self.tv:getPositionY()+588)
    self.bgLayer:addChild(jpgBgSp)


    local cfg={
    --展示涂装id
        showSkinId="s193",
        --战报
        report='{"badge":[[0,0,0,0,0,0],[0,0,0,0,0,0]],"r":1,"ocean":[1,1,1],"t":[[["a10082",150],["a10063",150],["a10113",150],{},{},{}],[["a20125",300],{},{},{},{},{}]],"se":[0,0],"d":{"fd":{},"guozai":[{},{}],"sequipSkill":[0,0],"stats":{"dmg":[379031,1512185],"loss":[450,43]},"boatskin":[{"a20125":"s193"},{}],"wdir":[[0,{}],[0,{}]],"d":[["65424-293"],["250621-50-0L","185645-84-0L","185645-84-0L"],["65250-286-l0"],["147204-269-l0"],["21808-266-l0"],["227526-0","168538-24-0L","168538-24-0L"],["18643-264-l0"],["42059-260-l0"],["18643-257"],["162836-0","162836-0"]],"aastren":[[0,0,0,0,0],[0,0,0,0,0]],"tds":[{},{}],"tender":[0,0],"com":["0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0","0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0,0-0-0-0-0-0"]},"h":[{},{}],"p":[["PLAYER2",45,1,1000],["PLAYER1",48,0,1000]]}',        
    }

    if cfg.report then
        local function logFun(tag,object)
            local report=G_Json.decode(cfg.report)
            local data={data={report=report},isAttacker=true,isReport=true}
            battleScene:initData(data)
        end
        local playItem = GetButtonItem("common_report_play.png", "common_report_playDown.png", "common_report_playDown.png", logFun,k)
        playItem:setAnchorPoint(ccp(0,0))
        local playBtn = CCMenu:createWithItem(playItem)
        playBtn:setPosition(jpgBgSp:getContentSize().width-60,10)
        playBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        jpgBgSp:addChild(playBtn)
    end
    local skinCfg = boatSkinVoApi:getSkinCfg(cfg.showSkinId)
    if skinCfg then
        local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,cfg.showSkinId,true)
        if showSkinFlag==true then
            self.plist = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
            local sprite=CCSprite:createWithSpriteFrameName(tankFrameName)
            sprite:setAnchorPoint(ccp(0.5,0.5))
            sprite:setScale(0.7)
            sprite:setPosition(450,jpgBgSp:getContentSize().height*0.5-10)
            jpgBgSp:addChild(sprite) --坦克本身
            self.effectPlist = boatSkinVoApi:addSkinEffect(nil,3,sprite,nil,nil,cfg.showSkinId)
        end
    end

    local skinAddAtt=boatSkinVoApi:getSkinAddAtt(cfg.showSkinId)
    if (#skinAddAtt)>0 then
        local rightBgHeight = 30
        for k,v in pairs(skinAddAtt) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(82,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            rightBgHeight = rightBgHeight + attNameLb:getContentSize().height + 5
        end
        
        local activeStr = getlocal("ac_jnbsd_boatSkin_name")
        local activeLbW = 310
        local activeLb = GetTTFLabelWrap(activeStr,G_getLS(22,16),CCSizeMake(activeLbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        activeLb:setAnchorPoint(ccp(0,0))
        activeLb:setPosition(10,10)
        jpgBgSp:addChild(activeLb)
        -- activeLb:setColor(G_PropertyColor23)

        local attPosY = jpgBgSp:getContentSize().height-50
        for k,v in pairs(skinAddAtt) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(0.5,1))
            attNameLb:setColor(ccc3(247,206,82))
            jpgBgSp:addChild(attNameLb)

            local attNameLb2 = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16))

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setColor(ccc3(252,255,178))
            jpgBgSp:addChild(attValueLb)

            if k==1 or k==3 or k==5 then
                attNameLb:setPosition(60,attPosY)
            elseif k==2 or k==4 or k==6 then
                attNameLb:setPosition(220,attPosY)
            end
            attValueLb:setPosition(attNameLb:getPositionX()+math.min(attNameLb2:getContentSize().width*0.5,attNameLb:getContentSize().width*0.5),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
            if k==2 or k==4 then
                attPosY = attPosY - attNameLb:getContentSize().height - 15
            end
        end
        activeLb:setPositionY(math.max(attPosY - activeLb:getContentSize().height,10))
    end
end

function acJnbsdDialog:eventHandler(handler, fn, idx, cel)
    local height = 140
    local acVo = acJnbsdVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.shopList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, height)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local cellData = acVo.shopList[idx + 1]

        local cellColor = cellData.color
        if cellColor>2 then
            cellColor = cellColor%2 + 1
        end

        local backSprie
        if cellColor == 1 then--黄色
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar5.png", CCRect(35, 58, 1, 1),function () end)
        else--红色
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar6.png", CCRect(35, 58, 1, 1),function () end)
        end
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,height-10))
        backSprie:setPosition(ccp(0, height / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        cell:addChild(backSprie)
        
        local descLb = GetTTFLabel(getlocal("activity_jnbsd_list_desc", {acVo.shop[idx + 1], cellData.limit}), G_t5)
        descLb:setPosition(25, backSprie:getContentSize().height - 20)
        descLb:setAnchorPoint(ccp(0, 0.5))
        if cellColor==1 then
            descLb:setColor(G_ColorWhite)
        else
            descLb:setColor(G_PropertyColor23)
        end
        backSprie:addChild(descLb)
        
        local award = FormatItem(cellData.r)

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(26 + (j - 1) * 95, 47))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local pricePosX = {backSprie:getContentSize().width-75, backSprie:getContentSize().width-170}
        local priceIdx = 0
        for i = 1, 2 do
            priceIdx = priceIdx + 1
            
            if(cellData["num"..i] > 0)then
                local propData = {p = {}}
                propData.p[tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2]))] = 0
                local itemTb = FormatItem(propData)
                local item = itemTb[1]
                local goldSp = G_getItemIcon(item, 30, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                goldSp:setAnchorPoint(ccp(1, 0.5))
                goldSp:setPosition(pricePosX[priceIdx], backSprie:getContentSize().height - 20)
                backSprie:addChild(goldSp)
                
                local priceLb2 = GetTTFLabel(FormatNumber(cellData["num"..i]), 20)
                priceLb2:setAnchorPoint(ccp(0, 0.5))
                priceLb2:setPosition(pricePosX[priceIdx]+5, backSprie:getContentSize().height - 20)
                backSprie:addChild(priceLb2)
                
                if(cellData.num1 <= 0 or cellData.num2 <= 0)then
                    goldSp:setPosition(pricePosX[1], backSprie:getContentSize().height - 20)
                    priceLb2:setPosition(pricePosX[1] + 5, backSprie:getContentSize().height - 20)
                end
                
                if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2]))) < cellData["num"..i] then
                    priceLb2:setColor(G_ColorRed)
                else
                    if cellColor==1 then
                        priceLb2:setColor(G_ColorWhite)
                    else
                        priceLb2:setColor(G_PropertyColor23)
                    end
                end
            end
        end
        
        local function getListRewardCallback(...)
            if checkTvScroll()==false then
                do return end
            end
            PlayEffect(audioCfg.mouseClick)
            
            -- 是否有存货
            if(acVo.shop[idx + 1] >= cellData.limit)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                return
            end
            
            local isEnough = true
            for i = 1, 2 do
                local goldNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2])))
                if(goldNum < cellData["num"..i])then
                    isEnough = false
                    break
                end
            end
            if(isEnough == false)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_jnbsd_gold_not_enough"), 28)
                return
            end

            local function jnbsdRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    acVo:updateSpecialData(sData.data.jnbsd)

                    -- 扣除消耗的币
                    for propIdx=1,2 do
                        if acVo.changeItem[propIdx] and cellData["num"..propIdx] then
                            bagVoApi:useItemNumId(tonumber(RemoveFirstChar(Split(acVo.changeItem[propIdx], "_")[2])),cellData["num"..propIdx])
                        end
                    end
                    
                    FormatItem2(sData.data.jnbsd.reward, true, true)
                    self:updateUI()

                    -- 兑换第几个道具  打点
                    G_dadian2("jnbsd_buyTimes_"..(idx+1),1)
                end
            end
            socketHelper:jnbsd_shop(idx + 1, 1, jnbsdRewardCallback)
        end
        
        local btnItem = GetButtonItem("newYear_btn_yellow.png", "newYear_btnDown_yellow.png", "newYear_btnDown_yellow.png", getListRewardCallback, nil, getlocal("code_gift"), G_getLS(22,16),102)
        btnItem:setAnchorPoint(ccp(1,0.5))
        btnItem:setPosition(backSprie:getContentSize().width-20, 47)
        local btnMenu = CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        backSprie:addChild(btnMenu)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acJnbsdDialog:updateUI()
    local acVo = acJnbsdVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    for i = 1, 2 do
        self.moneyLbs[i]:setString(bagVoApi:getItemNumId(tonumber(RemoveFirstChar(Split(acVo.changeItem[i], "_")[2]))))
    end
end

function acJnbsdDialog:hideMainUI()

end

function acJnbsdDialog:dispose()
    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end
    if self.effectPlist then
      spriteController:removePlist(self.effectPlist.plist)
      spriteController:removeTexture(self.effectPlist.png)
      self.effectPlist = nil
    end

    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    spriteController:removeTexture("public/acTthq/acJnbsd_topBg.jpg")

    -- spriteController:removePlist("public/acTthq/acTthqImage.plist")
    -- spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    -- spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    -- spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end

function acJnbsdDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sjbleijichongzhi_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
